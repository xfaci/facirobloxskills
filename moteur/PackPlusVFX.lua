-- More effects for the Director, on top of VFX.lua: vfx = {{kind = "flame", at = {x, y, z}}, {kind = "fill", actor = "Hero"}, ...}
-- Same rules: every effect is a pure function of shot time, drawn with pooled parts. No ParticleEmitter, no tween, no wait.
-- Common fields (delay, dur, hold, actor / part / at, px py pz, dx dy dz): see VFX.lua.
-- Fire and air: flame, smoke, steam, cold, incense, haze, explode
-- Sky and light: firework, skylanterns, shootingstar, godray, fill
-- Water: ripple, splash, pour
-- Mood: petalburst, sparkle, ghost, moths, poison, frost
-- Clues: clue, link, trail
-- Transition: brush
-- Magic and fights: circle, slash, strike, shield, dissolve, heal
-- Details: guides/Effets.md.
return function(_D)
	local VFX = require(script.Parent.VFX)
	local a = VFX.api
	local put, take, light, where, ring = a.put, a.take, a.light, a.where, a.ring
	local C, H, V, clamp01, easeOut, lerp = a.C, a.H, a.V, a.clamp01, a.easeOut, a.lerp
	local FX, LIFE, MAKE, NEON, SMOOTH = VFX.FX, VFX.LIFE, a.MAKE, a.NEON, a.SMOOTH
	local TAU, PI, SQ3 = math.pi * 2, math.pi, math.sqrt(3)
	local v3, UP, ONE, WHITE = Vector3.new, Vector3.yAxis, Vector3.one, Color3.new(1, 1, 1)
	local sin, cos, sqrt = math.sin, math.cos, math.sqrt
	local SIDES = {-1, 1}

	-- one more pooled shape, for the series packs: put("Wedge", cf, size, col, tr, mat)
	MAKE.Wedge = MAKE.Wedge or function()
		local q = Instance.new("WedgePart"); q.Name = "Wedge"; q.Anchored = true; q.CanCollide = false; q.CanQuery = false; q.CanTouch = false
		q.CastShadow = false; q.TopSurface = Enum.SurfaceType.Smooth; q.BottomSurface = Enum.SurfaceType.Smooth
		return q
	end

	---------------------------------------------------------------- drawing tools
	local function span(d, life) return d < math.huge and d or life end   -- length of a one-shot effect: dur, else its own life
	-- a square bar from p to q
	local function bar(p, q, th, col, tr, mat)
		local dv = q - p; local len = dv.Magnitude; if len < 1e-3 or th <= 0 then return end
		local up = math.abs(dv.Y) > 0.99 * len and Vector3.xAxis or UP
		put("Block", CFrame.lookAt((p + q) / 2, q, up), v3(th, th, len), col, tr, mat)
	end
	local function face(c, p) return CFrame.lookAt(p, p - c.fwd, c.up) end   -- flat things turned to the lens
	-- four-pointed star turned to the lens
	local function star(c, p, r, col, tr, spin)
		if r < 0.02 then return end
		local f = face(c, p) * CFrame.Angles(0, 0, spin or 0)
		put("Orb", f, v3(r * 0.22, r * 2, 0.03), col, tr); put("Orb", f, v3(r * 2, r * 0.22, 0.03), col, tr); put("Orb", f, v3(r * 0.6, r * 0.6, 0.04), WHITE, tr)
	end
	-- text on a pooled billboard q (w x h studs), upright in the final portrait picture
	local function label(c, q, txt, w, h, col, stroke, rot)
		local l = q.G.L; local m = math.max(w, h)
		q.G.Size = UDim2.fromScale(c.rot and m or w, c.rot and m or h)
		if l.Text ~= txt then l.Text = txt end
		l.TextColor3 = col; l.TextTransparency = 0; l.St.Color = C(stroke); l.St.Transparency = 0; l.Rotation = (c.rot and 90 or 0) + (rot or 0)
	end
	-- two unit vectors across a direction: u is level, v points up when n is level
	local function across(n)
		local u = (math.abs(n.Y) > 0.95 and Vector3.xAxis or UP):Cross(n).Unit
		return u, n:Cross(u).Unit
	end
	-- which way a flat thing looks: at a point (to), along dir = {x, y, z}, at the sky (flat = true), else at the lens
	local function facing(e, p, c)
		local n
		if e.to then local b = where(e.to, c); if b and (b - p).Magnitude > 0.01 then n = (b - p).Unit end end
		if not n and e.dir then n = V(e.dir).Unit end
		if not n and e.flat then n = UP end
		if not n then return -c.fwd, c.right, c.up end
		local u, v = across(n); return n, u, v
	end
	-- 1, then down to 0 over the last t seconds of an effect that has a dur
	local function closing(x, d, t) if d == math.huge then return 1 end return clamp01((d - x) / (t or 0.25)) end
	-- a ring of cnt strokes in the plane (u, v) around o. gap = share of each stroke left empty
	local function loop(o, n, u, v, r, w, cnt, col, tr, phase, gap)
		local seg = TAU * r / cnt * (1 - (gap or 0))
		for i = 1, cnt do
			local an = (phase or 0) + i * TAU / cnt
			local q = o + (u * cos(an) + v * sin(an)) * r
			put("Block", CFrame.lookAt(q, q + (v * cos(an) - u * sin(an)), n), v3(w, 0.03, seg), col, tr)
		end
	end
	-- the sides of a polygon with k corners; step = 2 draws a star (6 corners: two triangles, 5: a pentagram)
	local function poly(o, n, u, v, r, k, step, w, col, tr, phase)
		for i = 1, k do
			local a0 = (phase or 0) + i * TAU / k; local a1 = a0 + step * TAU / k
			local p = o + (u * cos(a0) + v * sin(a0)) * r; local q = o + (u * cos(a1) + v * sin(a1)) * r
			put("Block", CFrame.lookAt((p + q) / 2, q, n), v3(w, 0.03, (q - p).Magnitude), col, tr)
		end
	end

	---------------------------------------------------------------- fire and air
	local TEAR = {{0.02, 0.17}, {0.12, 0.23}, {0.24, 0.2}, {0.36, 0.14}, {0.47, 0.09}, {0.56, 0.05}}   -- height and width of each slice of a candle flame
	local HEART = {{0.06, 0.1}, {0.14, 0.12}, {0.24, 0.08}}
	-- a flame on a wick, a torch or a brazier. s = size (1 = candle, 0.5 high; above 1.5: tongues of fire, 4 = brazier), col, col2 (core),
	-- cols = {...} + every = seconds (fire that changes colour), out = seconds after which it is blown out (a thread of smoke follows), light = false
	FX.flame = function(e, x, c)
		local p = where(e, c); if not p then return end
		local s = e.s or 1
		if e.out and x > e.out then
			local y = x - e.out; local grey = C(e.smoke, "#B9B4AE")
			for i = 1, 8 do
				local k = y * 0.9 - i * 0.09
				if k > 0 and k < 1.6 then
					put("Orb", CFrame.new(p + v3(sin(k * 5 + i) * 0.12 * k, k * 1.4, cos(k * 4) * 0.08 * k) * s), v3(0.1, 0.22, 0.1) * (s * (1 + k)), grey, lerp(0.45, 1, clamp01(k / 1.6)), SMOOTH)
				end
			end
			return
		end
		local col = C(e.col, "#FF8A2A")
		if e.cols then
			local ev = e.every or 0.8; local i = math.floor(x / ev); local k = clamp01((x / ev - i) / 0.25)
			col = C(e.cols[(i - 1) % #e.cols + 1]):Lerp(C(e.cols[i % #e.cols + 1]), i == 0 and 1 or k)
		end
		local core = e.col2 and C(e.col2) or col:Lerp(WHITE, 0.55)
		local grow = easeOut(x / (e.rise or 0.15))
		if s <= 1.5 then   -- one teardrop that leans and stretches
			local up = 1 + 0.1 * sin(x * 15) + 0.05 * sin(x * 23)
			for i, q in TEAR do
				local l = q[1] * q[1] * sin(x * 9 + i * 0.5) * 0.35
				put("Orb", CFrame.new(p + v3(l, q[1] * up + 0.04, l * 0.4) * (s * grow)), v3(q[2], 0.26 - i * 0.015, q[2]) * (s * grow), col, 0.25)
			end
			for _, q in HEART do
				put("Orb", CFrame.new(p + v3(0, q[1] * up + 0.03, 0) * (s * grow) - c.fwd * (0.07 * s)), v3(q[2], 0.17, q[2]) * (s * grow), core, 0.05)
			end
		else   -- tongues that rise and thin out
			local sp = s * 0.3
			for i = 1, e.n or 18 do
				local ph = (x * (1.5 + H(i, 1)) / sqrt(s) + H(i, 2)) % 1
				local w = 0.34 * s * (1 - ph) ^ 0.8 * grow; local shut = 1 - ph * 0.8
				put("Orb", CFrame.new(p + v3((H(i, 3) - 0.5) * sp * shut + sin(x * 11 + i) * 0.03 * s, (0.06 + ph * 0.72) * s * grow, (H(i, 4) - 0.5) * sp * shut)),
					v3(w, w * 1.7, w), core:Lerp(col, clamp01(ph * 2.4)), 0.1 + ph * 0.5)
			end
		end
		if e.light ~= false then
			light(p + v3(0, 0.5 * s, 0), col, (e.bright or (s > 1.5 and 0.9 or 0.4)) * grow * (0.9 + 0.1 * sin(x * 13) * sin(x * 7.3)), e.range or (7 + 3 * s))
		end
	end
	-- a column of smoke. h, w, col (base), col2 (top), speed, n, tr, wind = studs of drift at the top, full = false (it builds up from the base)
	FX.smoke = function(e, x, c)
		local p = where(e, c); if not p then return end
		local h, w, sp, col, col2 = e.h or 8, e.w or 1.2, e.speed or 0.28, C(e.col, "#4A4542"), C(e.col2, "#A39D98")
		for i = 1, e.n or 36 do
			local ph = (x * sp * (0.8 + 0.4 * H(i, 1)) + H(i)) % 1
			if e.full ~= false or x * sp * 1.2 > ph then
				local an = H(i, 2) * TAU + x * 0.5; local rr = w * (0.2 + ph * 0.8) * H(i, 3); local s = w * (0.8 + 1.9 * ph) * (0.7 + 0.5 * H(i, 4))
				put("Orb", CFrame.new(p + v3(cos(an) * rr + ph * ph * (e.wind or 0.8), ph * h, sin(an) * rr)), v3(s, s * 0.9, s), col:Lerp(col2, ph), lerp(e.tr or 0.68, 1, ph ^ 1.4), SMOOTH)
			end
		end
	end
	-- white steam above a bowl, a pot or a bath. w, d (size of the surface), h, n, tr, speed, col. Wider than 3 studs: round puffs instead of wisps
	FX.steam = function(e, x, c)
		local p, sc = where(e, c); if not p then return end
		local w, dd, h, col = (e.w or 0.6) * sc, (e.d or e.w or 0.6) * sc, (e.h or 2) * sc, C(e.col, "#F4F8FA")
		if math.max(w, dd) > 3 then   -- a bath, a hot spring: puffs that drift and melt
			for i = 1, e.n or 40 do
				local ph = (x * (e.speed or 0.12) * (0.7 + 0.6 * H(i, 1)) + H(i)) % 1; local r = (1.5 + 2.6 * ph) * (0.6 + 0.7 * H(i, 4)) * sc
				put("Orb", CFrame.new(p + v3((H(i, 2) - 0.5) * w + sin(x * 0.5 + i) * 0.5, ph * h, (H(i, 3) - 0.5) * dd)), v3(r * 1.3, r * 0.8, r), col, 1 - (1 - (e.tr or 0.86)) * sin(PI * ph), SMOOTH)
			end
			return
		end
		local n = e.n or 4; local big = math.max(w, dd) ^ 0.6 * 0.42
		for i = 1, n do   -- wisps: chains of soft ellipsoids that wave and climb
			local ph = (x * (e.speed or 0.3) * (0.75 + 0.5 * H(i, 1)) + i / n + H(i) * 0.2) % 1
			local bx, bz = (H(i, 2) - 0.5) * w, (H(i, 3) - 0.5) * dd
			for j = 0, 9 do
				local k = ph * 1.5 - j * 0.055
				if k > 0 and k < 1 then
					local belly = sin(PI * (j + 1) / 11); local r = big * (0.5 + 0.9 * k) * (0.6 + 0.5 * belly)
					put("Orb", CFrame.new(p + v3(bx + sin(k * 8 + i * 2 - x) * 0.16 * h * k, k * h, bz + cos(k * 6 + i) * 0.1 * h * k)), v3(r, h * 0.13, r), col, 1 - (1 - (e.tr or 0.72)) * sin(PI * k) * belly, SMOOTH)
				end
			end
		end
	end
	-- cold vapour that falls and spreads, with a few ice glints (ice, a freezer, a chilling presence). r, h, n, col
	local ICE = C("#E9F7FF")
	FX.cold = function(e, x, c)
		local p, sc = where(e, c); if not p then return end
		local r, h, col = (e.r or 1.2) * sc, (e.h or 1.4) * sc, C(e.col, "#DDF1FF")
		for i = 1, e.n or 14 do
			local ph = (x * 0.3 * (0.7 + 0.6 * H(i, 1)) + H(i)) % 1; local an = H(i, 2) * TAU
			local s = (0.25 + 0.5 * ph) * sc * (0.7 + 0.6 * H(i, 3)) * math.max(1, r * 0.5)
			put("Orb", CFrame.new(p + v3(cos(an) * r * ph, -h * ph ^ 0.6, sin(an) * r * ph)), v3(s * 1.5, s * 0.7, s * 1.5), col, 1 - 0.4 * sin(PI * ph), SMOOTH)
			if i % 3 == 0 then
				star(c, p + v3(cos(an + 1) * r * 0.8, (H(i, 5) - 0.2) * h, sin(an + 1) * r * 0.8), 0.14 * sc * math.abs(sin(x * 3 + i)), ICE, 0.15)
			end
		end
	end
	-- one curling ribbon of smoke (incense stick, cigarette, hot cup). h, amp, col, th
	FX.incense = function(e, x, c)
		local p = where(e, c); if not p then return end
		local h, amp, th, col = e.h or 3.5, e.amp or 0.35, e.th or 0.05, C(e.col, "#D9D6E4")
		local prev
		for i = 0, 26 do
			local k = i / 26; local am = amp * k ^ 1.3
			local q = p + v3(sin(k * 7 - x * 2.1) * am + sin(k * 13 - x * 3.2) * am * 0.3, k * h, cos(k * 6 - x * 1.7) * am)
			if prev then bar(prev, q, th * (1 + k * 2), col, lerp(0.35, 0.97, k ^ 1.5), SMOOTH) end
			prev = q
		end
	end
	-- fine dust and a thin haze hanging in the air of a room. The place = the centre of the box. size = {x, y, z}, n (motes), k = density from 0 to 1
	-- (k2 = the density reached after dur2 seconds: the air fills up), veils = sheets of haze across the depth of the box, tr (of one sheet), col
	FX.haze = function(e, x, c)
		local p = where(e, c); if not p then return end
		local sz, col = e.size and V(e.size) or v3(16, 9, 12), C(e.col, "#FFF6EC")
		local k = e.k2 and lerp(e.k or 0.2, e.k2, clamp01(x / (e.dur2 or 2))) or e.k or 1
		for i = 1, e.n or 60 do
			if H(i, 9) < k then   -- motes that drift and sink, and come back in on the other side of the box
				local q = v3((H(i, 1) + x * 0.011 * (H(i, 4) - 0.5)) % 1 - 0.5, (H(i, 2) - x * 0.02 * (0.5 + H(i, 5))) % 1 - 0.5, (H(i, 3) + x * 0.012 * (H(i, 6) - 0.5)) % 1 - 0.5)
				local s = 0.05 + 0.08 * H(i, 7)
				put("Orb", CFrame.new(p + q * sz), v3(s, s, s), col, 0.15 + 0.4 * H(i, 8), SMOOTH)
			end
		end
		local n = e.veils or 7
		for i = 1, n do   -- the haze: sheets wider than the picture, one behind the other, so what is far fades more
			put("Block", face(c, p + c.fwd * (((i - 0.5) / n - 0.5) * sz.Z * 0.9)), v3(120, 120, 0.02), col, 1 - (1 - (e.tr or 0.925)) * k, SMOOTH)
		end
	end
	-- an explosion: flash, fireball that turns to smoke, flying planks, ground ring, light. r, col, n, planks. Life 1.8 s.
	-- Add {kind = "shake"} and {kind = "tint"} at the same delay
	local HOT, SOOT, PLANK, EMBER, DUSTRING, BLAST = C("#FFE9A0"), C("#3A302C"), C("#5A3A26"), C("#FF9A3A"), C("#FFE3B0"), C("#FFB25A")
	FX.explode = function(e, x, c, d)
		local p = where(e, c); if not p then return end
		local r, col = e.r or 10, C(e.col, "#FF7A1E")
		local k = clamp01(x / span(d, 1.8)); local g = easeOut(k * 2.2)
		if x < 0.16 then put("Orb", CFrame.new(p), v3(r, r, r) * (0.6 + x * 5), WHITE, x * 4) end
		for i = 1, e.n or 34 do
			local dir = v3(H(i, 1) - 0.5, H(i, 2) * 0.75 - 0.15, H(i, 3) - 0.5).Unit; local s = r * (0.28 + 0.3 * H(i, 4)) * (0.4 + g)
			local heat = clamp01(k * 2.4 + H(i, 5) * 0.4 - 0.2)
			put("Orb", CFrame.new(p + dir * (r * g * (0.35 + 0.65 * H(i, 6))) + v3(0, r * 0.7 * k * k, 0)), v3(s, s, s),
				heat < 0.5 and HOT:Lerp(col, heat * 2) or col:Lerp(SOOT, heat * 2 - 1), lerp(0.05, 1, clamp01((k - 0.25) / 0.75) ^ 1.2), heat < 0.62 and NEON or SMOOTH)
		end
		for i = 1, e.planks or 16 do
			local dir = v3(H(i, 21) - 0.5, 0.35 + H(i, 22) * 0.7, H(i, 23) - 0.5).Unit; local t = x * 1.1
			local q = p + dir * (r * 2.6 * t * (0.6 + 0.6 * H(i, 24))) - v3(0, 16 * t * t, 0)
			put("Block", CFrame.new(q) * CFrame.Angles(x * 9 * H(i, 25), x * 8 * H(i, 26), i), v3(0.3, 0.16, 1.2 + 1.8 * H(i, 27)), i % 3 == 0 and EMBER or PLANK, clamp01(k * 1.6 - 0.6), i % 3 == 0 and NEON or SMOOTH)
		end
		ring(p + v3(0, -r * 0.2, 0), r * 2.2 * easeOut(k * 2), 0.7, 30, DUSTRING, clamp01(k * 2), 0, 0.1)
		light(p, BLAST, 4 * (1 - k) ^ 2, 50)
	end
	LIFE.explode = 1.8

	---------------------------------------------------------------- sky and light
	-- a rocket climbs from the place and bursts h studs above. h, r, col, col2 or cols = {...}, n, up (seconds of climb), life (of the burst),
	-- every = seconds (it loops: new height, colour and place each time, within spread studs), light = false
	local ROCKET = C("#FFE6A8")
	FX.firework = function(e, x, c)
		local p0 = where(e, c); if not p0 then return end
		local ev = e.every or 99; local it = math.floor(x / ev); local y = x - it * ev
		local cols = e.cols or {e.col or "#FF5A4A", e.col2 or "#FFD25A"}
		local h, r, up, spread = (e.h or 60) * (0.85 + 0.3 * H(it, 5)), e.r or 18, e.up or 0.7, e.spread or 0
		local p = p0 + v3((H(it, 1) - 0.5) * spread, 0, (H(it, 2) - 0.5) * spread * 0.4)
		if y < up then   -- the rocket and its tail
			local k = easeOut(y / up)
			for i = 0, 5 do
				put("Orb", CFrame.new(p + v3(sin((k - i * 0.03) * 20) * 0.3, h * (k - i * 0.035), 0)), v3(0.5, 1.6, 0.5) * (1 - i * 0.13), ROCKET, i * 0.15)
			end
			return
		end
		local k = (y - up) / (e.life or 1.6); if k > 1 then return end
		local n = e.n or 46; local top, g, g0 = p + v3(0, h, 0), easeOut(k * 1.4), easeOut(math.max(0, k * 1.4 - 0.22))
		local col, colIn = C(cols[it % #cols + 1]), C(cols[(it + 1) % #cols + 1])
		local tr = clamp01(k * 1.25 - 0.2) ^ 1.5; local sz = r * 0.045 * (1 - k * 0.5); local drop = v3(0, 7 * k * k, 0)
		for i = 1, n do   -- sparks spread evenly on a sphere, one in three on a smaller shell
			local u = 2 * (i - 0.5) / n - 1; local an = i * 2.39996; local s = sqrt(1 - u * u)
			local dir = v3(cos(an) * s, u, sin(an) * s); local shell = i % 3 == 0 and 0.55 or 1
			local q = top + dir * (r * g * shell) - drop
			bar(top + dir * (r * g0 * shell) - drop * 0.7, q, r * 0.018, shell < 1 and colIn or col, tr)
			put("Orb", CFrame.new(q), v3(sz, sz, sz), WHITE:Lerp(col, 0.35), tr)
		end
		if e.light ~= false then light(top, col, 2.5 * (1 - k), 60) end
	end
	-- paper lanterns rising into the night. size = {x, z} of the area centred on the place, h, n, s, speed, col
	local CANDLE = C("#FFD98A")
	FX.skylanterns = function(e, x, c)
		local p = where(e, c); if not p then return end
		local sx, sz = e.size and e.size[1] or 60, e.size and e.size[2] or 40; local h, col = e.h or 50, C(e.col, "#E8752E")
		for i = 1, e.n or 26 do
			local ph = (x * (e.speed or 0.035) * (0.7 + 0.6 * H(i, 1)) + H(i, 2)) % 1; local s = (e.s or 1) * (0.7 + 0.6 * H(i, 5))
			local q = p + v3((H(i, 3) - 0.5) * sx + sin(x * 0.6 + i) * 1.2, ph * h, (H(i, 4) - 0.5) * sz)
			local fade = 0.5 * clamp01(ph * 4 - 3)   -- they dim near the top
			put("Cyl", CFrame.new(q) * CFrame.Angles(0, 0, PI / 2 + sin(x + i) * 0.06), v3(1.5, 1.2, 1.2) * s, col, 0.08 + fade)
			put("Orb", CFrame.new(q - v3(0, 0.45 * s, 0)), v3(0.8, 0.7, 0.8) * s, CANDLE, 0.1 + fade)
		end
	end
	-- a shooting star. from, to = {x, y, z} in the world; without them it crosses the top of the frame, depth studs in front of the lens. th, col. Life 0.7 s
	FX.shootingstar = function(e, x, c, d)
		local k = clamp01(x / span(d, 0.7)); local far = e.depth or 200
		local o = c.cf.Position + c.fwd * far
		local p0 = e.from and V(e.from) or o - c.right * (0.9 * c.hw * far) + c.up * (0.9 * c.hh * far)
		local p1 = e.to and V(e.to) or o + c.right * (0.5 * c.hw * far) + c.up * (0.5 * c.hh * far)
		local p, q = p0:Lerp(p1, easeOut(k)), p0:Lerp(p1, easeOut(math.max(0, k - 0.22)))
		local th = e.th or 0.6
		bar(q, p, th, C(e.col, "#EAF2FF"), 0.1 + 0.8 * k); star(c, p, th * 4 * (1 - k * 0.6), WHITE, 0.1 + 0.8 * k)
	end
	LIFE.shootingstar = 0.7
	-- sun shafts through a window. from = {x, y, z} (window), to = {x, y, z} (floor), w = width of the row, n, col, tr, rise, motes = dust in the light
	FX.godray = function(e, x, c)
		if not (e.from and e.to) then return end
		local p, q = V(e.from), V(e.to); local side = (q - p):Cross(UP); side = side.Magnitude > 0.01 and side.Unit or Vector3.xAxis
		local n, w, col = e.n or 4, e.w or 5, C(e.col, "#FFEBC0"); local g = clamp01(x / (e.rise or 0.3))
		for i = 1, n do
			local o = side * ((i - (n + 1) / 2) / n * w)
			local s = take("Shaft"); s.CFrame = CFrame.new(p + o); s.A0.Position = Vector3.zero; s.A1.WorldPosition = q + o * 1.25
			local t = 1 - (1 - (e.tr or 0.8)) * g * (0.85 + 0.15 * sin(x * 0.8 + i * 2))
			s.B.Enabled = true; s.B.Color = ColorSequence.new(col); s.B.Width0 = w / n * 0.8; s.B.Width1 = w / n * 1.35
			s.B.Transparency = NumberSequence.new(t, math.min(1, t + 0.14))
		end
		for i = 1, e.motes or 18 do
			local k = (H(i, 1) + x * 0.02) % 1; local s = 0.04 + 0.05 * H(i, 4)
			local r = p:Lerp(q, k) + side * ((H(i, 2) - 0.5) * w) + v3(0, sin(x * 0.7 + i) * 0.3, (H(i, 3) - 0.5) * 0.8)
			put("Orb", CFrame.new(r), v3(s, s, s), col, 0.3 + 0.4 * math.abs(sin(x + i)))
		end
	end
	-- a lamp the audience never sees: it lights a face or a corner of the set. col, bright, range,
	-- toward = studs toward the lens (default 3 on an actor: in front of the face, not inside the head; 0 at a fixed point)
	FX.fill = function(e, x, c)
		local p = where(e, c, 1.5); if not p then return end
		light(p - c.fwd * (e.toward or (e.actor and not e.at and 3 or 0)), C(e.col, "#FFE2BC"), e.bright or 2, e.range or 14)
	end

	---------------------------------------------------------------- water
	-- rings that widen on water. r, n, every = seconds for one ring to cross, col
	FX.ripple = function(e, x, c)
		local p = where(e, c); if not p then return end
		local n, col = e.n or 3, C(e.col, "#EAFBFF")
		for i = 0, n - 1 do
			local k = (x / (e.every or 1.6) + i / n) % 1
			ring(p + v3(0, 0.03, 0), 0.2 + (e.r or 2.5) * k, 0.07, 26, col, lerp(0.25, 1, k), 0, 0, 0.03)
		end
	end
	-- drops thrown up and a ring on the surface. r, h, n, col. Life 0.8 s
	FX.splash = function(e, x, c, d)
		local p = where(e, c); if not p then return end
		local k = clamp01(x / span(d, 0.8)); local r, h, col = e.r or 1.6, e.h or 2.6, C(e.col, "#CFEFFA")
		for i = 1, e.n or 20 do
			local an = H(i, 1) * TAU; local out = r * (0.4 + 0.6 * H(i, 2)) * k; local s = (0.1 + 0.16 * H(i, 3)) * (1 - k * 0.6) * math.max(1, r * 0.5)
			put("Orb", CFrame.new(p + v3(cos(an) * out, h * (0.5 + 0.5 * H(i, 4)) * 4 * k * (1 - k), sin(an) * out)), v3(s, s * 1.5, s), col, 0.15 + 0.6 * k, SMOOTH)
		end
		ring(p + v3(0, 0.04, 0), r * 1.3 * easeOut(k), 0.1, 24, col, k, 0, 0, 0.03)
	end
	LIFE.splash = 0.8
	-- a stream poured from one point down to another (teapot, bottle, tap). from, to = {x, y, z} or {actor = , part = , py = }, col, th
	FX.pour = function(e, x, c)
		local p, q = where(e.from, c), where(e.to, c); if not (p and q) then return end
		local col, th = C(e.col, "#C98A3E"), e.th or 0.12
		local g = clamp01(x / 0.18); local prev = p
		for i = 1, 8 do
			local k = i / 8
			if k <= g then
				local r = v3(lerp(p.X, q.X, k ^ 0.6), lerp(p.Y, q.Y, k), lerp(p.Z, q.Z, k ^ 0.6))
				bar(prev, r, th * (1 - 0.35 * k) * (1 + 0.1 * sin(x * 30 + i)), col, 0.1, SMOOTH); prev = r
			end
		end
		if g >= 1 then   -- droplets where it lands
			for i = 1, 4 do
				local ph = (x * 3 + i / 4) % 1; local s = 0.08 * (1 - ph)
				put("Orb", CFrame.new(q + v3((H(i, 1) - 0.5) * 0.5 * ph, 0.35 * ph * (1 - ph) * 4, (H(i, 2) - 0.5) * 0.5 * ph)), v3(s, s, s), col, 0.2, SMOOTH)
			end
		end
	end

	---------------------------------------------------------------- mood
	-- petals thrown out from the place, in the plane of the picture, then falling. r, n, col. Life 1.4 s
	FX.petalburst = function(e, x, c, d)
		local p, sc = where(e, c); if not p then return end
		local k = clamp01(x / span(d, 1.4)); local g = easeOut(k * 1.6); local col = C(e.col, "#F58FB8")
		for i = 1, e.n or 40 do
			local an = i * 2.39996; local rr = (e.r or 5) * sc * (0.35 + 0.65 * H(i, 1)) * g
			put("Orb", CFrame.new(p + c.right * (cos(an) * rr) + c.up * (sin(an) * rr - 2.2 * k * k * sc) - c.fwd * ((H(i, 2) - 0.4) * 3)) * CFrame.Angles(x * 5 + i, x * 4, i),
				v3(0.4, 0.07, 0.28) * sc, i % 4 == 0 and WHITE or col, clamp01(k * 1.8 - 0.8), SMOOTH)
		end
	end
	LIFE.petalburst = 1.4
	-- stars that pop and fade all around someone or something, each time at a new spot (a dazzling entrance, a crush, a thing made clean and shiny).
	-- box = {w, h, d} around the place, n, size, life (of one star), col, sweep = true (one slanted gleam crosses the box) + sweepAt, sweepDur,
	-- light = false, bright
	FX.sparkle = function(e, x, c, d)
		local p, sc = where(e, c); if not p then return end
		local col, box = C(e.col), e.box or {4.5, 6, 3}
		local life = e.life or 0.55; local per = life * 2.2   -- a star rests a little longer than it shines
		local env = clamp01(x / 0.15) * closing(x, d)
		for i = 1, e.n or 14 do
			local t = x + H(i, 1) * per; local cyc = math.floor(t / per); local y = t % per
			if y < life then
				local q = p + v3((H(i, cyc * 3 + 2) - 0.5) * box[1], (H(i, cyc * 3 + 3) - 0.5) * box[2], (H(i, cyc * 3 + 4) - 0.5) * box[3]) * sc - c.fwd * 0.3
				star(c, q, (e.size or 0.5) * sc * sin(PI * y / life) * (0.6 + 0.8 * H(i)) * env, col, 0, y * 3)
			end
		end
		if e.sweep then
			local k = (x - (e.sweepAt or 0.2)) / (e.sweepDur or 0.7)
			if k > 0 and k < 1 then   -- in front of the box, so the body never hides it
				local q = p + c.right * (lerp(-box[1], box[1], k) * 0.6 * sc) - c.fwd * (box[3] * 0.5 * sc + 0.1)
				local f = CFrame.lookAt(q, q + (c.up + c.right * 0.35).Unit, -c.fwd)
				put("Block", f, v3(0.5 * sc, 0.02, box[2] * 1.3 * sc), WHITE, 0.6); put("Block", f, v3(0.12 * sc, 0.03, box[2] * 1.3 * sc), WHITE, 0.15)
			end
		end
		if e.light ~= false then light(p, col, (e.bright or 0.8) * env, 8) end
	end
	-- a white ghost: a floating figure of cloth with long dark hair, no actor needed. The place = the ground under it. yaw (degrees), s, sway, tr,
	-- col, hair, dance = true (it spins, arms raised), light = false
	local MOONLIGHT = C("#CFE0FF")
	FX.ghost = function(e, x, c)
		local p = where(e, c); if not p then return end
		local s, col, hair = e.s or 1, C(e.col, "#F2F6FF"), C(e.hair, "#2A2F45"); local g = clamp01(x / 0.6)
		local t = 1 - (1 - (e.tr or 0.35)) * g   -- it fades in
		local f = CFrame.new(p + v3(sin(x * 0.9) * (e.sway or 0.4), 0.35 + sin(x * 1.6) * 0.25, 0))
			* CFrame.Angles(0, math.rad(e.yaw or 0) + (e.dance and x * 1.5 or sin(x * 0.7) * 0.25), sin(x * 1.1) * 0.05)
		put("Orb", f * CFrame.new(0, 4.6 * s, 0), v3(1.15, 1.25, 1.15) * s, col, t, SMOOTH)   -- head, hair, bust
		put("Orb", f * CFrame.new(0, 4.4 * s, 0.28 * s), v3(1.35, 2.6, 0.9) * s, hair, t, SMOOTH)
		put("Orb", f * CFrame.new(0, 3.1 * s, 0), v3(1.5, 2.2, 1) * s, col, t, SMOOTH)
		for i = 1, 9 do   -- the robe: nine veils that wave
			local an = i * TAU / 9; local w = sin(x * 2.4 + i * 1.3) * 0.16
			put("Orb", f * CFrame.new(cos(an) * 0.62 * s, (1.35 + w) * s, sin(an) * 0.5 * s) * CFrame.Angles(sin(an) * 0.28, 0, -cos(an) * 0.28 + w), v3(0.85, 3.1, 0.6) * s, col, t + (1 - t) * 0.25, SMOOTH)
		end
		for _, m in SIDES do   -- the sleeves: two long ribbons
			local lift = e.dance and (0.9 + 0.5 * sin(x * 1.5 + m)) or 0.25 + 0.15 * sin(x * 1.2 + m)
			local prev = (f * CFrame.new(m * 0.7 * s, 3.8 * s, 0)).Position
			for i = 1, 14 do
				local k = i / 14
				local q = (f * CFrame.new(m * (0.7 + k * 2.6) * s, (3.8 + lift * 1.4 * k - k * k * 1.3 + sin(x * 2.6 - k * 6 + m) * 0.35 * k) * s, sin(x * 1.9 - k * 5) * 0.6 * k * s)).Position
				bar(prev, q, lerp(0.42, 0.24, k) * s, col, t + (1 - t) * 0.5 * k, SMOOTH); prev = q
			end
		end
		if e.light ~= false then light(p + v3(0, 3 * s, 0), MOONLIGHT, 0.8 * g, 16) end
	end
	-- pale moths circling the place. n, r, s, col, gather = true (they come from far away in gatherDur seconds), light = false, lcol
	local MOTH, MAUVE = C("#8A8672"), C("#A07A8C")
	FX.moths = function(e, x, c)
		local p, sc = where(e, c); if not p then return end
		local col, s0 = C(e.col, "#7E9C92"), e.s or 1; local col2 = col:Lerp(MAUVE, 0.4)
		local k = e.gather and (1 - easeOut(x / (e.gatherDur or 2.2))) or 0   -- 1 = still far away
		for i = 1, e.n or 18 do
			local r = (e.r or 3) * sc * (0.5 + 0.7 * H(i, 1)) + k * 22 * (0.6 + H(i, 2))
			local an = H(i, 3) * TAU + x * (0.5 + 0.5 * H(i, 4)) * (i % 2 == 0 and 1 or -1)
			local y = (H(i, 5) - 0.35) * 4.5 * sc + sin(x * 2 + i) * 0.35 + k * 8 * H(i, 6)
			local s = s0 * (0.5 + 0.35 * H(i, 7)); local flap = sin(x * 16 + i * 2) * 0.9
			local f = CFrame.new(p + v3(cos(an) * r, y, sin(an) * r)) * CFrame.Angles(0, -an + (i % 2 == 0 and PI or 0), 0) * CFrame.Angles(0.5, 0, 0)
			put("Orb", f, v3(0.1, 0.1, 0.5) * s, MOTH, 0)
			for _, m in SIDES do   -- two wings on each side
				local wf = f * CFrame.Angles(0, 0, m * flap)
				put("Orb", wf * CFrame.new(m * 0.34 * s, 0, -0.06 * s), v3(0.68, 0.03, 0.5) * s, col, 0.15)
				put("Orb", wf * CFrame.new(m * 0.24 * s, 0, 0.3 * s), v3(0.34, 0.03, 0.62) * s, col2, 0.2)
			end
		end
		if e.light ~= false then light(p + v3(0, 1, 0), C(e.lcol, "#DDF3E4"), 0.5 * (1 - k), 16) end
	end
	-- poison: violet bubbles that climb and burst in a thin mist. r, h, n, col, skull = true (a skull floats above)
	local ACID = C("#C9F26A")
	FX.poison = function(e, x, c)
		local p, sc = where(e, c, -1); if not p then return end
		local r, h, col = (e.r or 0.8) * sc, (e.h or 3) * sc, C(e.col, "#8E4AC9"); local col2 = col:Lerp(ACID, 0.7)
		for i = 1, e.n or 16 do
			local ph = (x * 0.5 * (0.6 + 0.7 * H(i, 1)) + H(i)) % 1; local an = H(i, 2) * TAU; local pop = ph > 0.93
			local s = (0.12 + 0.26 * H(i, 3)) * sc * math.min(1, ph * 5) * (pop and 1.5 or 1); local out = r * (0.5 + ph * 0.6)
			local q = p + v3(cos(an) * out + sin(x * 3 + i) * 0.08, ph * h, sin(an) * out)
			put("Orb", CFrame.new(q), v3(s, s, s), i % 4 == 0 and col2 or col, pop and 0.8 or 0.3)
			put("Orb", CFrame.new(q - c.fwd * (s * 0.4) + c.up * (s * 0.2) - c.right * (s * 0.18)), v3(s, s, s) * 0.22, WHITE, pop and 1 or 0.1)   -- its highlight
		end
		for i = 1, 6 do
			local s = (1 + 0.4 * H(i, 7)) * r * 1.6
			put("Orb", CFrame.new(p + v3(sin(x * 0.6 + i) * r * 0.6, h * i / 8, cos(x * 0.5 + i * 2) * r * 0.6)), v3(s, s * 0.6, s), col, 0.86, SMOOTH)
		end
		if e.skull then
			local g = take("Glyph"); g.CFrame = CFrame.new(p + v3(0, h + 0.8 * sc + sin(x * 3) * 0.1, 0))
			local s = 1.6 * sc * easeOut(x / 0.2); label(c, g, "☠", s, s, col:Lerp(WHITE, 0.2), "#1E1030", sin(x * 4) * 6)
		end
	end
	-- frost flowers that grow one after the other on a surface: on the ground by default, wall = true: facing the lens. r, n, s, col
	FX.frost = function(e, x, c)
		local p = where(e, c); if not p then return end
		local f = e.wall and face(c, p) or CFrame.new(p) * CFrame.Angles(PI / 2, 0, 0); local col = C(e.col, "#E6F6FF")   -- the flowers lie in f's XY plane, -Z is off the surface
		for i = 1, e.n or 9 do
			local an, rr = H(i, 1) * TAU, (e.r or 2) * sqrt(H(i, 2)); local g = easeOut((x - 0.07 * i) / 0.5) * (0.35 + 0.4 * H(i, 3)) * (e.s or 1)
			if g > 0 then
				for m = 0, 2 do   -- three crossed needles, each on its own layer (no flicker), with two barbs
					local b = f * CFrame.new(cos(an) * rr, sin(an) * rr, -0.03 - i * 0.006 - m * 0.002) * CFrame.Angles(0, 0, m * PI / 3 + i)
					put("Block", b, v3(0.05, g * 2, 0.02), col, 0.15)
					for _, s in SIDES do put("Block", b * CFrame.new(0.12 * g, s * g * 0.62, -0.001) * CFrame.Angles(0, 0, -s * 0.9), v3(0.04, g * 0.45, 0.02), col, 0.2) end
				end
			end
		end
	end

	---------------------------------------------------------------- clues
	-- a clue is spotted: a broken ring closes on the spot, facing the lens, then pulses. r, col, th, label = text above it, ls = text height
	FX.clue = function(e, x, c)
		local p = where(e, c); if not p then return end
		local g = easeOut(x / 0.3); local r = (e.r or 0.8) * (1 + 1.8 * (1 - g)) * (1 + 0.06 * sin(x * 6)); local col = C(e.col, "#FFD45A")
		local q = p - c.fwd * 0.3
		for i = 1, 28 do
			if i % 7 ~= 0 then
				local an = i * TAU / 28 + x * 0.6
				put("Block", CFrame.fromMatrix(q + (c.right * cos(an) + c.up * sin(an)) * r, c.right, c.up) * CFrame.Angles(0, 0, an), v3(0.07, TAU * r / 28 * 0.9, 0.03) * (e.th or 1), col, 1 - g)
			end
		end
		for i = 0, 3 do   -- four ticks outside the ring
			local an = i * TAU / 4 + PI / 4; local u = c.right * cos(an) + c.up * sin(an)
			bar(q + u * (r * 1.12), q + u * (r * 1.4), 0.07, col, 1 - g)
		end
		if e.label and x > 0.2 then
			local b = take("Glyph"); local h = e.ls or 0.7
			b.CFrame = CFrame.new(q + c.up * (r * 1.4 + h * 0.6))
			label(c, b, e.label, h * math.max(1, (utf8.len(e.label) or 1) * 0.85), h, col, "#2A1A10")
		end
	end
	-- threads drawn from one point to the next (clues on a board, a bond between two people). pts = list of points, each {x, y, z} or
	-- {actor = , part = }, each = seconds per thread, col, th, s = size of the knots
	FX.link = function(e, x, c)
		local pts = e.pts; if not pts then return end
		local each, col, s = e.each or 0.25, C(e.col, "#E23B3B"), 0.22 * (e.s or 1)
		local prev
		for i = 1, #pts do
			local p = where(pts[i], c); if not p then return end
			local k = clamp01((x - (i - 2) * each) / each)
			if i == 1 or k > 0 then put("Orb", CFrame.new(p), v3(s, s, s), col, 0) end
			if prev and k > 0 then bar(prev, prev:Lerp(p, easeOut(k)), e.th or 0.06, col, 0) end
			prev = p
		end
	end
	-- marks that appear one by one along a path on the ground. pts = {{x, y, z}, ...}, n, every = seconds between two marks,
	-- shape = "dot" | "paw" | "foot", col, s, tr, neon = true
	FX.trail = function(e, x, c)
		local pts = e.pts; if not pts or #pts < 2 then return end
		local n, s0, col, tr, mat = e.n or 12, e.s or 1, C(e.col, "#6A4A36"), e.tr or 0.1, e.neon and NEON or SMOOTH
		local total, seg = 0, {}
		for i = 2, #pts do local len = (V(pts[i]) - V(pts[i - 1])).Magnitude; seg[i] = len; total += len end
		local off = (e.shape == "paw" or e.shape == "foot") and 0.35 * s0 or 0   -- steps alternate left and right
		for i = 1, n do
			local age = x - (i - 1) * (e.every or 0.08)
			if age > 0 then
				local u = (i - 0.5) / n * total; local j = 2
				while j < #pts and u > seg[j] do u -= seg[j]; j += 1 end
				if seg[j] > 1e-3 then
					local p0 = V(pts[j - 1]); local dir = (V(pts[j]) - p0).Unit
					local p = p0 + dir * u + dir:Cross(UP) * (i % 2 == 0 and off or -off)
					local s = s0 * (1 + 0.5 * math.max(0, 1 - age / 0.2)); local f = CFrame.lookAt(p, p + dir)   -- each mark pops in
					if e.shape == "paw" then
						put("Orb", f, v3(0.42, 0.05, 0.36) * s, col, tr, mat)
						for m = -1, 1 do put("Orb", f * CFrame.new(m * 0.2 * s, 0, (-0.32 + math.abs(m) * 0.08) * s), v3(0.16, 0.05, 0.2) * s, col, tr, mat) end
					elseif e.shape == "foot" then
						put("Orb", f, v3(0.36, 0.05, 0.7) * s, col, tr, mat); put("Orb", f * CFrame.new(0, 0, 0.5 * s), v3(0.3, 0.05, 0.32) * s, col, tr, mat)
					else
						put("Orb", f, v3(0.24, 0.05, 0.24) * s, col, tr, mat)
					end
				end
			end
		end
	end

	---------------------------------------------------------------- transition
	-- a brush stroke that sweeps across the whole picture, to go from one shot to the next. The frame is fully covered around the middle of its life:
	-- end a shot on the first half (delay = the shot's length - 0.25) and start the next one on the second half (delay = -0.25).
	-- col, dir = 1 (left to right) | -1, neon = true (a colour that ignores the light of the place). Life 0.5 s
	FX.brush = function(e, x, c, d)
		local k = clamp01(x / span(d, 0.5)); local z = 1.2; local w, h = c.hw * z, c.hh * z
		local f = CFrame.fromMatrix(c.cf.Position + c.fwd * z, c.right, c.up, -c.fwd)   -- the picture plane, 1.2 studs in front of the lens
		local s, col, mat = e.dir or 1, C(e.col, "#14110F"), e.neon and NEON or SMOOTH
		local x0, x1 = -1.4 + clamp01(k * 2.1) * 2.8, -1.4 + clamp01((k - 0.524) * 2.1) * 2.8   -- head and tail of the stroke; -1 and 1 = the edges of the frame
		for i = 1, 11 do   -- eleven bristles, each with its own lead and a round tip
			local y = (i - 6) / 5.2 * h * 1.05; local j = (H(i, 1) - 0.5) * 0.45
			local p, q = math.clamp(x1 + j, -1.3, 1.3), math.clamp(x0 + j * 0.6, -1.3, 1.3)
			if q - p > 0.01 then
				put("Block", f * CFrame.new(s * (p + q) / 2 * w, y, 0) * CFrame.Angles(0, 0, 0.05 * s), v3((q - p) * w, h * 0.235, 0.004), col, 0, mat)
				put("Orb", f * CFrame.new(s * q * w, y, 0), v3(w * 0.4, h * 0.22, 0.005), col, 0, mat)
			end
		end
	end
	LIFE.brush = 0.5

	---------------------------------------------------------------- magic and fights
	-- the drawn circle: two rims, a band of rune strokes, a star, a small inner wheel
	local function drawCircle(o, n, u, v, r, col, col2, x, tr, sides, spin, lite)
		if r < 0.03 then return end
		local w = math.max(0.03, r * 0.024); local ph = x * spin
		loop(o, n, u, v, r, w, lite and 20 or 48, col, tr, ph)
		if lite then
			loop(o, n, u, v, r * 0.62, w * 0.8, 14, col, tr, -ph * 1.5, 0.35)
			poly(o, n, u, v, r * 0.62, 3, 1, w * 0.8, col2, tr, ph)
			return
		end
		loop(o, n, u, v, r * 0.94, w * 0.5, 48, col, tr, ph)
		for i = 1, 40 do
			if H(i, 5) > 0.22 then
				local an = -ph * 0.6 + i * TAU / 40
				local dir = u * cos(an) + v * sin(an)
				local q = o + dir * (r * 0.85)
				put("Block", CFrame.lookAt(q, q + dir, n), v3(w * 0.7, 0.03, r * (0.045 + 0.075 * H(i, 3))), col2, tr)
			end
		end
		loop(o, n, u, v, r * 0.76, w * 0.8, 40, col, tr, -ph * 0.6)
		poly(o, n, u, v, r * 0.76, sides, sides >= 5 and 2 or 1, w * 0.8, col2, tr, ph * 0.8)
		if sides == 4 then poly(o, n, u, v, r * 0.76, 4, 1, w * 0.8, col2, tr, ph * 0.8 + PI / 4) end
		loop(o, n, u, v, r * 0.38, w * 0.7, 28, col, tr, ph * 1.4, 0.3)
		poly(o, n, u, v, r * 0.38, 3, 1, w * 0.6, col2, tr, -ph * 1.2)
		put("Orb", CFrame.new(o), ONE * (r * 0.1), WHITE, tr)
	end
	-- magic circle. It looks at `to` (a point), along dir = {x, y, z}, at the sky (flat = true: on the ground under an actor), else at the lens.
	-- r, col, col2 (runes and star), sides (6: hexagram, 5: pentagram, 4, 3), spin, grow, fade, tr, ahead (studs along its axis),
	-- stack = n circles in a row + gap, lite = true (small and cheap), light = false, bright
	FX.circle = function(e, x, c, d)
		local p, sc = where(e, c, e.flat and -2.92 or 0); if not p then return end
		local n, u, v = facing(e, p, c)
		local col = C(e.col, "#DCEBFF"); local col2 = e.col2 and C(e.col2) or col:Lerp(WHITE, 0.6)
		local k = easeOut(x / (e.grow or 0.3)) * closing(x, d, e.fade)
		local tr = lerp(1, e.tr or 0.05, clamp01(k * 1.5))
		p += n * ((e.ahead or 0) * sc)
		local r = (e.r or 2.2) * sc * (0.3 + 0.7 * k)
		for j = 0, (e.stack or 1) - 1 do
			drawCircle(p + n * (j * (e.gap or 0.9) * sc), n, u, v, r * (1 - 0.24 * j), col, col2, x + j * 0.7, tr, e.sides or 6, (e.spin or 0.7) * (j % 2 == 0 and 1 or -1), e.lite)
		end
		if e.light ~= false then light(p + n * 0.6, col, (e.bright or 1.2) * k, r * 2.5 + 6) end
	end
	-- the crescent a blade leaves in the air (sword, axe, claws). It faces the lens (or `to` / dir / flat). angle (degrees), r, sweep (degrees), w,
	-- life (of one cut), cut (seconds to draw it), count + every (several cuts, each at its own angle), toward, col, light = false
	FX.slash = function(e, x, c)
		local p, sc = where(e, c); if not p then return end
		local col = C(e.col, "#BFDCFF")
		local n, u, v = facing(e, p, c)
		p += n * (e.toward or 0.4)
		local life = e.life or 0.4; local r = (e.r or 4) * sc; local sweep = math.rad(e.sweep or 150); local seg = 22
		for j = 0, (e.count or 1) - 1 do
			local y = x - j * (e.every or 0.09)
			if y >= 0 and y <= life then
				local k = y / life
				local tilt = math.rad((e.angle or 35) + (j > 0 and (H(j, 1) - 0.5) * 150 or 0))
				local uu = u * cos(tilt) + v * sin(tilt); local vv = v * cos(tilt) - u * sin(tilt)
				local head = easeOut(y / (e.cut or 0.1))
				local o = p - vv * (r * 0.75)
				for i = 1, seg do
					local s = (i - 0.5) / seg
					if s <= head then
						local an = PI / 2 + (0.5 - s) * sweep
						local out = uu * cos(an) + vv * sin(an)
						local wdt = (e.w or 0.55) * sc * sin(PI * s) ^ 0.6 * (1 - k) ^ 0.7
						if wdt > 0.01 then
							local q = o + out * r; local tan = vv * cos(an) - uu * sin(an)
							put("Block", CFrame.lookAt(q, q + tan, n), v3(wdt, 0.03, r * sweep / seg * 1.08), WHITE, k ^ 1.5)
							put("Block", CFrame.lookAt(q - out * (wdt * 0.6), q - out * (wdt * 0.6) + tan, n), v3(wdt * 2.2, 0.02, r * sweep / seg * 1.08), col, lerp(0.5, 1, k))
						end
					end
				end
			end
		end
		if e.light ~= false and x < 0.3 then light(p, col, 2 * (1 - x / 0.3), 12) end
	end
	-- lightning that falls from the sky on the place (an actor: at the feet): a jagged bolt and its branches, redrawn hz times a second for `flash`
	-- seconds, then a column that stays in the eye; a flash and arcs on the ground, a burst of light. h, lean / lean2 (studs the top is off along
	-- X and Z), w, jitter, size (of the flash on the ground), reach (of the arcs), col, bright, light = false. Life 0.8 s.
	-- Add {kind = "shake"} and {kind = "tint"} at the same delay
	FX.strike = function(e, x, c, d)
		local p = where(e, c, -3); if not p then return end
		local col, h, life, hot = C(e.col, "#CFE0FF"), e.h or 70, span(d, 0.8), e.flash or 0.28
		local k = clamp01(x / life)
		local top = p + v3(e.lean or 6, h, e.lean2 or -4)
		local axis = (top - p).Unit; local side = axis:Cross(c.fwd); side = side.Magnitude > 0.01 and side.Unit or c.right
		local dep = side:Cross(axis)
		if x < hot then
			local tick = math.floor(x * (e.hz or 24)); local n, w, jit = 16, e.w or 0.3, e.jitter or 3.2
			local prev = top
			for i = 1, n do
				local q = top:Lerp(p, i / n)
				if i < n then
					local j = jit * sin(PI * i / n) ^ 0.6
					q += side * ((H(i, tick) - 0.5) * 2 * j) + dep * ((H(i, tick + 3) - 0.5) * j)
				end
				bar(prev, q, w, WHITE, 0); bar(prev, q, w * 2.6, col, 0.6); bar(prev, q, w * 5.5, col, 0.9)
				if i % 4 == 2 then   -- a branch
					local bq = q
					for s = 1, 3 do
						local nq = bq + side * ((H(i + s, tick + 7) - 0.5) * jit * 2.8) + dep * ((H(i + s, tick + 9) - 0.5) * jit * 1.25) - v3(0, h / n * 1.3, 0)
						bar(bq, nq, w * 0.45, WHITE, 0.1); bar(bq, nq, w * 1.6, col, 0.7); bq = nq
					end
				end
				prev = q
			end
		else   -- the afterimage: a straight column that thins out
			local f = 1 - clamp01((x - hot) / math.max(life - hot, 0.01))
			bar(top, p, 0.35 * f, WHITE, lerp(1, 0.3, f)); bar(top, p, 1.3 * f, col, lerp(1, 0.78, f))
		end
		local s = (e.size or 5) * (0.4 + 0.6 * easeOut(k * 3)); local o = p + v3(0, 0.5, 0)
		put("Orb", CFrame.new(o), ONE * s, WHITE, lerp(0.35, 1, k ^ 0.6)); put("Orb", CFrame.new(o), ONE * (s * 1.6), col, lerp(0.78, 1, k ^ 0.6))
		local tick, step = math.floor(x * 20), (e.reach or 10) / 4 * (0.6 + 0.4 * easeOut(k * 2))
		for i = 1, 7 do   -- arcs that run on the ground, four segments each
			local an = i * TAU / 7 + H(i, 1); local prev = p + v3(0, 0.15, 0)
			for g = 1, 4 do
				local a2 = an + (H(g, tick + i) - 0.5) * 0.7
				local q = p + v3(cos(a2) * g * step, 0.15, sin(a2) * g * step)
				bar(prev, q, 0.1 * (1 - k), WHITE, k); prev = q
			end
		end
		if e.light ~= false then light(p + v3(0, 4, 0), col, (e.bright or 4) * (1 - k) ^ 2, 45) end
	end
	LIFE.strike = 0.8
	-- one cell of the honeycomb: six sides and a faint pane (three crossed slabs)
	local function hexcell(o, n, u, v, side, col, tr, pane, w)
		for i = 0, 5 do
			local a0, a1 = i * TAU / 6, (i + 1) * TAU / 6
			local p = o + (u * cos(a0) + v * sin(a0)) * side; local q = o + (u * cos(a1) + v * sin(a1)) * side
			put("Block", CFrame.lookAt((p + q) / 2, q, n), v3(w, 0.04, side), col, tr)
		end
		if pane < 1 then
			for i = 0, 2 do
				local an = i * TAU / 6
				put("Block", CFrame.lookAt(o, o + (v * cos(an) - u * sin(an)), n), v3(side, 0.02, side * SQ3), col, pane)
			end
		end
	end
	-- where and when a blow lands on the shield: a number (seconds, random spot) or {t = seconds, u = , v = } with u, v from -1 to 1
	local function blow(ht, i, R)
		local t0, hu, hv = ht, nil, nil
		if type(ht) == "table" then t0, hu, hv = ht.t or 0, ht.u, ht.v end
		return t0, (hu or (H(i, 1) - 0.5) * 1.2) * R * 0.7, (hv or (H(i, 2) - 0.5) * 1.2) * R * 0.7
	end
	-- a wall of hexagons that opens from its centre in front of the place, toward `to` (the threat), dir, or the lens. r, cell, ahead, curve,
	-- grow, lag, col, hits = {0.4, 0.9, {t = 1.3, u = 0.4, v = -0.2}} (moments when something strikes it), light = false
	FX.shield = function(e, x, c, d)
		local p, sc = where(e, c); if not p then return end
		local xo = x - (e.lag or 0); if xo < 0 then return end
		local n, u, v = facing(e, p, c)
		p += n * ((e.ahead or 2.2) * sc)
		local R, side = (e.r or 4.5) * sc, (e.cell or 0.8) * sc
		local col = C(e.col, "#8FD0FF"); local N = math.ceil(R / (side * 1.5))
		local grow, curve, env = e.grow or 0.35, e.curve or 0.035, closing(x, d, 0.25)
		local hits = e.hits or {}
		for q = -N, N do
			for r = -N, N do
				local cx, cy = side * 1.5 * q, side * SQ3 * (r + q / 2)
				local dist = sqrt(cx * cx + cy * cy)
				local k = dist <= R and clamp01((xo - dist / R * grow) / 0.18) * env or 0
				if k > 0 then
					local flash = 0   -- a white wave runs out from each blow
					for hi, ht in hits do
						local t0, hu, hv = blow(ht, hi, R); local y = x - t0
						if y >= 0 and y < 0.5 then
							local dd = sqrt((cx - hu) ^ 2 + (cy - hv) ^ 2)
							flash = math.max(flash, math.max(0, 1 - math.abs(dd - y / 0.5 * R * 1.3) / (side * 1.6)) * (1 - y / 0.5))
						end
					end
					local wave = 0.5 + 0.5 * sin(x * 3.2 - dist * 0.9)
					local rim = clamp01((R - dist) / (side * 2.5))
					hexcell(p + u * cx + v * cy - n * (dist * dist * curve), n, u, v, side * 0.93 * easeOut(k), col:Lerp(WHITE, math.max(flash, 0.25 * wave)),
						lerp(lerp(0.75, 0.2, rim), 0, flash), lerp(lerp(0.97, 0.86 - 0.05 * wave, rim), 0.4, flash), 0.05 * sc + 0.05 * flash)
				end
			end
		end
		for hi, ht in hits do   -- the blow itself
			local t0, hu, hv = blow(ht, hi, R); local y = x - t0
			if y >= 0 and y < 0.18 then star(c, p + u * hu + v * hv + n * 0.3, 2.4 * sc * (1 - y / 0.18), WHITE, 0.1, hi) end
		end
		if e.light ~= false then light(p + n, col, 1.2 * env, R * 2 + 4) end
	end
	-- a body that goes to dust from the feet up: dark flecks and glowing embers leave it, a shadow takes it. Give it dur (2 s is right) and
	-- leave the actor out of the next shot. n, col, glow, wind = {x, z}, shade = false, light = false, life (length without dur)
	FX.dissolve = function(e, x, c, d)
		local p, sc = where(e, c); if not p then return end
		local kk = x / (d < math.huge and d or (e.life or 2)); local k = clamp01(kk)
		local col, glow = C(e.col, "#1A0F24"), C(e.glow, "#9A4CFF")
		local feet = p - v3(0, 3 * sc, 0); local wind = e.wind or {0.8, 0}
		for i = 1, e.n or 110 do
			local born = H(i, 1) * 0.75
			local y = (kk - born) / 0.35
			if y > 0 and y < 1 then
				local start = feet + v3((H(i, 2) - 0.5) * 2 * sc, born / 0.75 * 5 * sc, (H(i, 3) - 0.5) * 1.2 * sc)
				local drift = v3((H(i, 4) - 0.5) * 3 + wind[1] * y * 2, 2.2 + 3 * H(i, 5), (H(i, 7) - 0.5) * 2 + wind[2] * y * 2) * (y * sc)
				local ember = i % 4 == 0
				put("Block", CFrame.new(start + drift) * CFrame.Angles(x * 3 + i, x * 2 + i * 2, i), ONE * ((0.14 + 0.26 * H(i, 8)) * sc * (1 - y) + 0.01), ember and glow or col, y ^ 2, ember and NEON or SMOOTH)
			end
		end
		if e.actor and c.A[e.actor] and e.shade ~= false then
			local hl = take("HL"); hl.Adornee = c.A[e.actor].m; hl.FillColor = col; hl.OutlineColor = glow
			hl.FillTransparency = lerp(1, 0.05, clamp01(k * 1.6)); hl.OutlineTransparency = lerp(1, 0.2, clamp01(k * 3)); hl.Enabled = true
		end
		if e.light ~= false then light(p, glow, 1.2 * sin(PI * k), 10 * sc) end
	end
	-- a soft light that heals or blesses someone: a shaft from above, two rings at the feet, motes that rise, a glow on the body, a few stars and
	-- an outline. With at = a point on the ground. col ("#FFE9A8": a holy light), r, grow, n, rise, stars, pillar = false, h (where the shaft
	-- starts), w0 / w1 (its width at the top and at the feet), tr, outline = false, light = false, bright. With dur, it fades over the last 0.4 s
	FX.heal = function(e, x, c, d)
		local p, sc = where(e, c); if not p then return end
		local col = C(e.col, "#BFFFD0")
		local feet = e.actor and not e.at and p - v3(0, 3 * sc, 0) or p; local mid = feet + v3(0, 3 * sc, 0)
		local g, env = easeOut(x / (e.grow or 0.5)), closing(x, d, 0.4); local ge = g * env
		local r = (e.r or 2.6) * sc
		if e.pillar ~= false then
			local tr = e.tr or 0.55
			local sh = take("Shaft"); sh.CFrame = CFrame.new(feet + v3(0, e.h or 26, 0)); sh.A0.Position = Vector3.zero; sh.A1.WorldPosition = feet
			sh.B.Enabled = true; sh.B.Color = ColorSequence.new(col); sh.B.Width0 = (e.w0 or 2.2) * sc; sh.B.Width1 = (e.w1 or 4.6) * sc * g
			sh.B.Transparency = NumberSequence.new(lerp(1, tr, ge), lerp(1, math.min(1, tr + 0.2), ge))
		end
		ring(feet + v3(0, 0.08, 0), r * g, 0.1, 36, col, lerp(1, 0.15, env), x * 0.4, 0.2)
		ring(feet + v3(0, 0.08, 0), r * g * 0.8, 0.05, 24, WHITE, lerp(1, 0.3, env), -x * 0.6, 0.5)
		for i = 1, e.n or 30 do   -- motes: a white heart in a soft shell
			local ph = (x * 0.32 * (0.6 + 0.8 * H(i, 1)) + H(i, 2)) % 1
			local an = H(i, 3) * TAU + x * 0.3; local rr = r * (0.2 + 0.8 * H(i, 4))
			local s = (0.09 + 0.1 * H(i, 5)) * sc * sin(PI * ph) * ge
			if s > 0.01 then
				local q = feet + v3(cos(an) * rr, ph * (e.rise or 7) * sc, sin(an) * rr)
				put("Orb", CFrame.new(q), ONE * s, WHITE, 0); put("Orb", CFrame.new(q), ONE * (s * 2.4), col, 0.6)
			end
		end
		put("Orb", CFrame.new(mid), v3(3.2, 6.4, 3.2) * (sc * g), col, lerp(1, 0.9, env * (0.8 + 0.2 * sin(x * 3))))
		for i = 1, e.stars or 6 do   -- they twinkle in front of the body
			local y = (x * 0.9 + H(i, 6)) % 1
			star(c, mid + c.right * ((H(i, 7) - 0.5) * 2.4 * sc) + v3(0, (H(i, 8) - 0.5) * 4 * sc, 0) - c.fwd, 0.45 * sc * sin(PI * y) * ge, col, 0.05, y * 2)
		end
		if e.actor and c.A[e.actor] and e.outline ~= false then
			local hl = take("HL"); hl.Adornee = c.A[e.actor].m; hl.FillColor = col; hl.OutlineColor = col
			hl.FillTransparency = lerp(1, 0.92, ge); hl.OutlineTransparency = lerp(1, 0.35, ge); hl.Enabled = true
		end
		if e.light ~= false then light(mid + v3(0, 2, 0), col, (e.bright or 2.2) * ge, 16 * sc) end
	end
end
