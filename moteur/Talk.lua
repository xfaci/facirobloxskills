-- Talk: the characters move their mouth on the real voice and blink. Nothing is uploaded: the mouth of the moment is painted in memory (EditableImage)
-- over the face of the pack, on a patch in the skin colour that hides the face's own mouth (or eyes). Pure function of the film time, like the rest.
-- local talk = require(Talk)({data = require(Mouths), track = require(Lips), roles = Config.roles})
-- talk.look(actor, face, t, lt, dur, o) -> mouth shape or nil, eyes shut or nil   (o = the actor in the shot: talk = false, blink = false switch them off)
-- talk.rect(face, shape, shut, skin) -> {x, y, w, h, pixels}: what to write on the actor's 512 px picture
return function(o)
	local ES = game:GetService("EncodingService")
	local data, track, T = o.data, o.track or {}, {}
	local by = {}   -- rig name -> role of script.json (who). Without an entry, a rig plays the role that has its name
	for role, list in o.roles or {} do for _, a in (type(list) == "table" and list or {list}) do by[a] = role end end
	local art, alpha, scaled, rects, plan = {}, {}, {}, {}, {}
	local function raw(s) return ES:DecompressBuffer(ES:Base64Decode(buffer.fromstring(s)), Enum.CompressionAlgorithm.Zstd) end
	local function shape(a, t)   -- the mouth of this actor now, nil when silent
		local who = by[a] or a
		for _, l in track do
			if t >= l[1] and t < l[2] and l[3] == who then
				local s = l[4][2]
				for i = 1, #l[4], 2 do if l[4][i] <= t then s = l[4][i + 1] else break end end
				return s
			end
		end
		return nil
	end
	local function shut(a, t, lt, dur)   -- a blink of 0.1 s every 2.2 to 4.8 s, never on a cut
		local p = plan[a]
		if not p then
			local seed = 7
			for i = 1, #a do seed = seed * 31 % 9973 + a:byte(i) end
			local R, x = Random.new(seed), 0
			p = {}
			while x < 600 do x += 2.2 + 2.6 * R:NextNumber(); table.insert(p, x) end
			plan[a] = p
		end
		for _, x in p do
			if x > t then return false end
			if t < x + 0.1 then return lt - (t - x) > 0.2 and dur - lt + (t - x) > 0.25 end
		end
		return false
	end
	function T.look(a, face, t, lt, dur, act)
		local f = face and data.faces[face]
		if not f then return nil, nil end
		local m = act.talk ~= false and f.shapes and shape(a, t) or nil
		if m and not f.shapes[m] then m = nil end
		local b = f.lid and act.blink ~= false and shut(a, t, lt, dur) or nil
		return m, b or nil
	end
	-- our drawing at the size this face needs: bilinear, on premultiplied colours (no dark fringe)
	local function draw(name, w, h)
		local key = name .. "/" .. w .. "x" .. h
		if scaled[key] then return scaled[key] end
		local a = art[name]
		if not a then local d = data.art[name]; a = {d[1], d[2], raw(d[3])}; art[name] = a end
		local sw, sh, src = a[1], a[2], a[3]
		local out = buffer.create(w * h * 4)
		for y = 0, h - 1 do
			local v = math.clamp((y + 0.5) * sh / h - 0.5, 0, sh - 1)
			local y0 = math.floor(v); local y1 = math.min(y0 + 1, sh - 1); local fy = v - y0
			for x = 0, w - 1 do
				local u = math.clamp((x + 0.5) * sw / w - 0.5, 0, sw - 1)
				local x0 = math.floor(u); local x1 = math.min(x0 + 1, sw - 1); local fx = u - x0
				local r, g, b, al = 0, 0, 0, 0
				for k = 1, 4 do
					local i = ((k > 2 and y1 or y0) * sw + (k % 2 == 0 and x1 or x0)) * 4
					local wt = (k > 2 and fy or 1 - fy) * (k % 2 == 0 and fx or 1 - fx)
					local pa = buffer.readu8(src, i + 3) * wt
					if pa > 0 then r += buffer.readu8(src, i) * pa; g += buffer.readu8(src, i + 1) * pa; b += buffer.readu8(src, i + 2) * pa; al += pa end
				end
				if al > 0.5 then
					local j = (y * w + x) * 4
					buffer.writeu8(out, j, math.round(r / al)); buffer.writeu8(out, j + 1, math.round(g / al)); buffer.writeu8(out, j + 2, math.round(b / al)); buffer.writeu8(out, j + 3, math.round(al))
				end
			end
		end
		scaled[key] = out
		return out
	end
	function T.rect(face, m, b, skin)
		local key = face .. "/" .. (m or "-") .. (b and "/shut/" or "/open/") .. skin:ToHex()
		if rects[key] then return rects[key] end
		local f = data.faces[face]
		local layers = {}   -- {patch, drawing name, x, y, w, h, key}: the eyes first, the mouth on top
		if b and f.lid then table.insert(layers, {f.eyes, f.lid[1], f.lid[2], f.lid[3], f.lid[4], f.lid[5], "/eyes"}) end
		if m and f.shapes[m] then local s = f.shapes[m]; table.insert(layers, {f.mouth, f.mood .. "_" .. m, s[1], s[2], s[3], s[4], "/mouth"}) end
		if #layers == 0 then return nil end
		local S = data.size
		local x0, y0, x1, y1 = S, S, 0, 0
		for _, l in layers do
			local p = l[1]
			x0 = math.min(x0, p[1], l[3]); y0 = math.min(y0, p[2], l[4])
			x1 = math.max(x1, p[1] + p[3], l[3] + l[5]); y1 = math.max(y1, p[2] + p[4], l[4] + l[6])
		end
		x0, y0, x1, y1 = math.max(x0, 0), math.max(y0, 0), math.min(x1, S), math.min(y1, S)
		local w, h = x1 - x0, y1 - y0
		local out = buffer.create(w * h * 4)
		local sr, sg, sb = math.round(skin.R * 255), math.round(skin.G * 255), math.round(skin.B * 255)
		for _, l in layers do
			local p = l[1]
			local pk = face .. l[7]
			if not alpha[pk] then alpha[pk] = raw(p[5]) end
			local pa = alpha[pk]
			for y = 0, p[4] - 1 do
				local oy = p[2] + y - y0
				if oy >= 0 and oy < h then
					for x = 0, p[3] - 1 do
						local a = buffer.readu8(pa, y * p[3] + x)
						local ox = p[1] + x - x0
						if a > 0 and ox >= 0 and ox < w then
							local j = (oy * w + ox) * 4
							if a >= buffer.readu8(out, j + 3) then buffer.writeu8(out, j, sr); buffer.writeu8(out, j + 1, sg); buffer.writeu8(out, j + 2, sb); buffer.writeu8(out, j + 3, a) end
						end
					end
				end
			end
			local dw, dh = l[5], l[6]
			local src = draw(l[2], dw, dh)
			for y = 0, dh - 1 do
				local oy = l[4] + y - y0
				if oy >= 0 and oy < h then
					for x = 0, dw - 1 do
						local i = (y * dw + x) * 4
						local a = buffer.readu8(src, i + 3)
						local ox = l[3] + x - x0
						if a > 0 and ox >= 0 and ox < w then
							local j = (oy * w + ox) * 4
							local da = buffer.readu8(out, j + 3)
							if a == 255 or da == 0 then buffer.writeu32(out, j, buffer.readu32(src, i))
							else
								local k = a / 255; local kd = da / 255 * (1 - k); local oa = k + kd
								for c = 0, 2 do buffer.writeu8(out, j + c, math.round((buffer.readu8(src, i + c) * k + buffer.readu8(out, j + c) * kd) / oa)) end
								buffer.writeu8(out, j + 3, math.round(oa * 255))
							end
						end
					end
				end
			end
		end
		local r = {x0, y0, w, h, out}
		rects[key] = r
		return r
	end
	return T
end
