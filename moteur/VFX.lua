-- Effects for the Director: in a shot, vfx = {{kind = "aura", actor = "Hero", col = "#59C8FF"}, ...}
-- Every effect is a pure function of shot time, drawn with pooled neon parts. No ParticleEmitter: takes are filmed at
-- 0.25x and sped up (an emitter would run four times too fast), and D.apply(t) must be able to show any instant.
-- Common fields: delay (seconds after the shot starts), dur (seconds; omitted = whole shot, or the effect's own life),
-- a place = actor (+ part = "Head" | "Right Arm"..., px/py/pz in part space, dx/dy/dz in world) or at = {x, y, z}.
-- Kinds: aura, halo, ring, shockwave, burst, glint, eyes, orb, beam, bolt, teleport, spot, speedlines, fall, glyphs,
-- gloom, dust, levitate, shake, punch, tint. More kinds in PackPlusVFX (flame, smoke, explode, firework, circle, shield...) and in the
-- packs of a series (ModuleScripts named Pack...VFX next to the Director). Details: guides/Effets.md.
local VFX = {}
local Lighting = game:GetService("Lighting")
local TAU = math.pi * 2
local HIDE = CFrame.new(0, -400, 0)
local NEON, SMOOTH = Enum.Material.Neon, Enum.Material.SmoothPlastic
local WHITE = Color3.new(1, 1, 1)
local folder
local pools, used = {}, {}
local FX = {}
VFX.FX = FX

local function C(c, d) if typeof(c) == "Color3" then return c end return Color3.fromHex(c or d or "#FFFFFF") end
local function clamp01(x) return math.clamp(x, 0, 1) end
local function easeOut(x) x = clamp01(x) return 1 - (1 - x) ^ 3 end
local function lerp(a, b, k) return a + (b - a) * k end
local function H(i, k) local x = math.sin(i * 127.1 + (k or 0) * 311.7) * 43758.5453 return x - math.floor(x) end   -- hash 0..1
local function V(t) return Vector3.new(t[1], t[2], t[3]) end

-- ===== pools
local MAKE = {}
local function base(name)
	local q = Instance.new("Part"); q.Name = name; q.Anchored = true; q.CanCollide = false; q.CanQuery = false; q.CanTouch = false
	q.CastShadow = false; q.TopSurface = Enum.SurfaceType.Smooth; q.BottomSurface = Enum.SurfaceType.Smooth
	return q
end
MAKE.Block = function() return base("Block") end
MAKE.Cyl = function() local q = base("Cyl"); q.Shape = Enum.PartType.Cylinder; return q end   -- axis = X
MAKE.Orb = function() local q = base("Orb"); local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Sphere; m.Parent = q; return q end   -- ellipsoid
MAKE.Glyph = function()
	local q = base("Glyph"); q.Size = Vector3.new(0.2, 0.2, 0.2); q.Transparency = 1
	local g = Instance.new("BillboardGui"); g.Name = "G"; g.LightInfluence = 0; g.Size = UDim2.fromScale(1, 1); g.Parent = q
	local l = Instance.new("TextLabel"); l.Name = "L"; l.BackgroundTransparency = 1; l.Size = UDim2.fromScale(1, 1); l.TextScaled = true
	l.Font = Enum.Font.GothamBlack; l.Parent = g
	local st = Instance.new("UIStroke"); st.Name = "St"; st.Thickness = 2; st.Parent = l
	return q
end
MAKE.Light = function()
	local q = base("Light"); q.Size = Vector3.new(0.2, 0.2, 0.2); q.Transparency = 1
	local p = Instance.new("PointLight"); p.Name = "P"; p.Shadows = false; p.Enabled = false; p.Parent = q
	local s = Instance.new("SpotLight"); s.Name = "S"; s.Face = Enum.NormalId.Front; s.Shadows = true; s.Enabled = false; s.Parent = q
	return q
end
MAKE.Shaft = function()   -- a tapered ribbon of light that faces the lens (Beam between two attachments)
	local q = base("Shaft"); q.Size = Vector3.new(0.2, 0.2, 0.2); q.Transparency = 1
	local a0 = Instance.new("Attachment"); a0.Name = "A0"; a0.Parent = q
	local a1 = Instance.new("Attachment"); a1.Name = "A1"; a1.Parent = q
	local b = Instance.new("Beam"); b.Name = "B"; b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = true; b.LightEmission = 1
	b.LightInfluence = 0; b.Segments = 1; b.Parent = q
	return q
end
MAKE.HL = function() local h = Instance.new("Highlight"); h.Name = "HL"; h.DepthMode = Enum.HighlightDepthMode.Occluded; return h end

local function take(kind)
	local n = (used[kind] or 0) + 1; used[kind] = n
	local p = pools[kind]; if not p then p = {}; pools[kind] = p end
	local q = p[n]
	if not q then q = MAKE[kind](); q.Parent = folder; p[n] = q end
	return q
end
local function put(kind, cf, size, col, tr, mat)
	local q = take(kind)
	q.Size = size; q.CFrame = cf; q.Color = col; q.Transparency = tr or 0; q.Material = mat or NEON
	return q
end
local function light(pos, col, bright, range)
	local q = take("Light"); q.CFrame = CFrame.new(pos)
	q.S.Enabled = false; q.P.Enabled = true; q.P.Color = col; q.P.Brightness = bright; q.P.Range = range
end
-- a point: {x, y, z}, or a table with at = {x, y, z}, or actor (+ part). dy0 = default height above the actor's root
-- (x scale; the root is 3 studs above the feet). Returns the position and the actor's scale.
local function where(e, c, dy0)
	if not e then return nil end
	if e[1] then return V(e), 1 end
	if e.at then return V(e.at) + Vector3.new(e.dx or 0, e.dy or 0, e.dz or 0), 1 end
	local a, r = c.A[e.actor], c.roots[e.actor]
	if not (a and r) then return nil end
	local sc = a.scale or 1
	if e.part then
		local p = a.m:FindFirstChild(e.part)
		if p then return (p.CFrame * CFrame.new((e.px or 0) * sc, (e.py or 0) * sc, (e.pz or 0) * sc)).Position + Vector3.new(e.dx or 0, e.dy or 0, e.dz or 0), sc end
	end
	return r.Position + Vector3.new(e.dx or 0, (e.dy or dy0 or 0) * sc, e.dz or 0), sc
end
-- a flat ring of n segments on the ground (gap = share of each segment left empty: dashes)
local function ring(center, r, w, n, col, tr, phase, gap, hgt)
	for i = 1, n do
		local a = (phase or 0) + i * TAU / n
		put("Block", CFrame.new(center + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)) * CFrame.Angles(0, -a, 0),
			Vector3.new(w, hgt or 0.06, TAU * r / n * (1 - (gap or 0))), col, tr)
	end
end

-- ===== effects: f(e, x, c, d) with x = seconds since the effect began, d = its life (math.huge if none)
-- c: lt, t (film time), roots, A, cam, cf, fwd, right, up (axes of the final portrait picture), hw, hh (half width and
-- half height of the frame per stud of depth), shot, rot (camera rolled 90 degrees for the take)

-- flames rising around an actor + streaks + ground ring + light + outline. col2 = hot core colour (default: col whitened)
FX.aura = function(e, x, c)
	local p, sc = where(e, c); if not p then return end
	local col = C(e.col, "#59C8FF"); local col2 = e.col2 and C(e.col2) or col:Lerp(WHITE, 0.4)
	local n, h, r, sp = e.n or 26, (e.h or 8) * sc, (e.r or 1.5) * sc, e.speed or 1
	local feet = e.actor and p - Vector3.new(0, 3 * sc, 0) or p
	local grow = easeOut(x / (e.rise or 0.4)) * (e.k or 1)
	for i = 1, n do
		local ph = (x * sp * (0.45 + 0.35 * H(i, 4)) + H(i)) % 1
		local a = H(i, 1) * TAU + x * 0.7
		local rr = r * (0.55 + 0.45 * H(i, 2)) * (1 - 0.5 * ph)
		local w = (0.22 + 0.45 * math.sin(math.pi * math.min(ph * 1.3 + 0.12, 1))) * sc * grow
		put("Orb", CFrame.new(feet + Vector3.new(math.cos(a) * rr + math.sin(x * 9 + i) * 0.12 * sc, (0.4 + ph * h) * grow, math.sin(a) * rr)),
			Vector3.new(w, w * 3.4, w), col2:Lerp(col, clamp01(ph * 1.8)), lerp(0.6, 1, ph ^ 0.7))
	end
	for i = 1, e.streaks or 10 do
		local ph = (x * sp * 1.6 * (0.6 + 0.4 * H(i, 7)) + H(i, 5)) % 1
		local a = H(i, 6) * TAU
		local rr = r * (0.7 + 0.5 * H(i, 8))
		put("Block", CFrame.new(feet + Vector3.new(math.cos(a) * rr, ph * h * 1.1 * grow, math.sin(a) * rr)),
			Vector3.new(0.07 * sc, 1.3 * sc * grow, 0.07 * sc), col2, lerp(0.2, 1, ph))
	end
	if e.ring ~= false then ring(feet + Vector3.new(0, 0.08, 0), r * 1.25 * grow, 0.16 * sc, 28, col, 0.25 + 0.2 * math.sin(x * 8), x * 0.9, 0.25) end
	if e.light ~= false then light(p, col, (e.bright or 1.5) * grow * (0.85 + 0.15 * math.sin(x * 11)), 14 * sc) end
	if e.outline ~= false and e.actor then
		local hl = take("HL"); hl.Adornee = c.A[e.actor].m
		hl.OutlineColor = col2; hl.FillColor = col; hl.FillTransparency = e.fill or 0.82; hl.OutlineTransparency = 0; hl.Enabled = true
	end
end
-- soft glow behind an actor, in the camera plane; rays = n adds a slow sunburst (shoujo / holy light)
FX.halo = function(e, x, c)
	local p, sc = where(e, c, 0.8); if not p then return end
	local col = C(e.col, "#FFE9A8")
	local r = (e.r or 2.2) * sc * easeOut(x / (e.grow or 0.3)) * (1 + 0.04 * math.sin(x * 5))
	local q = p + c.fwd * (e.back or 1.3)
	local cf = CFrame.lookAt(q, q + c.fwd)
	put("Orb", cf, Vector3.new(r, r, 0.08), WHITE, e.tr or 0.6)
	put("Orb", cf * CFrame.new(0, 0, -0.06), Vector3.new(r * 1.7, r * 1.7, 0.08), col, 0.78)
	put("Orb", cf * CFrame.new(0, 0, -0.12), Vector3.new(r * 2.5, r * 2.5, 0.08), col, 0.9)
	for i = 1, e.rays or 0 do
		local a = i * TAU / e.rays + x * (e.spin or 0.3)
		local dir = c.right * math.cos(a) + c.up * math.sin(a)
		local len = r * (1.6 + 0.8 * H(i))
		local m = q + dir * (len / 2) + c.fwd * 0.2
		put("Block", CFrame.lookAt(m, m + dir, -c.fwd), Vector3.new(len * 0.04, 0.02, len), col, 0.7)
	end
end
-- turning circle on the ground (power-up, domain, stage ring)
FX.ring = function(e, x, c)
	local p = where(e, c, -3); if not p then return end
	local col = C(e.col, "#59C8FF"); local spin = e.spin or 0.5
	local r = (e.r or 4) * easeOut(x / (e.grow or 0.3))
	local o = p + Vector3.new(0, e.y or 0.08, 0)
	ring(o, r, e.w or 0.14, 40, col, e.tr or 0.1, x * spin, 0.3)
	ring(o, r * 0.72, (e.w or 0.14) * 0.7, 24, col, 0.3, -x * spin * 1.6, 0.5)
	if e.spokes ~= false then
		for i = 1, 6 do
			local a = i * TAU / 6 + x * spin
			put("Block", CFrame.new(o + Vector3.new(math.cos(a), 0, math.sin(a)) * r * 0.86) * CFrame.Angles(0, -a, 0), Vector3.new(r * 0.28, 0.05, 0.06), col, 0.3)
		end
	end
	if e.light ~= false then light(p + Vector3.new(0, 1, 0), col, 2, r * 2 + 6) end
end
-- ring that races outward on the ground (landing, shout, power release)
FX.shockwave = function(e, x, c, d)
	local p = where(e, c, -3); if not p then return end
	local k = clamp01(x / d); local col = C(e.col); local o = p + Vector3.new(0, 0.1, 0)
	ring(o, (e.r or 12) * easeOut(k), (e.w or 0.5) * (1 - 0.5 * k), 36, col, lerp(0.05, 1, k ^ 1.5), 0, 0, 0.12)
	if e.double then ring(o, (e.r or 12) * easeOut(k) * 0.7, (e.w or 0.5) * 0.5, 30, col, lerp(0.2, 1, k), 0, 0, 0.1) end
end
-- impact star facing the lens (hit, clash, surprise)
FX.burst = function(e, x, c, d)
	local p = where(e, c); if not p then return end
	local k = clamp01(x / d); local col = C(e.col, "#FFF3B0"); local size = e.size or 4; local n = e.n or 12
	p -= c.fwd * 0.3
	for i = 1, n do
		local a = i * TAU / n + H(i) * 0.3
		local dir = c.right * math.cos(a) + c.up * math.sin(a)
		local len = size * (0.5 + 0.5 * H(i, 2)) * easeOut(k)
		local w = size * 0.05 * (1 - k)
		local q = p + dir * (len * 0.5 + size * 0.12)
		put("Block", CFrame.lookAt(q, q + dir, -c.fwd), Vector3.new(w, w, len), i % 2 == 0 and col or WHITE, k ^ 2)
	end
	local s = size * 0.5 * easeOut(k)
	put("Orb", CFrame.new(p), Vector3.new(s, s, s), WHITE, lerp(0.1, 1, k))
	light(p, col, (e.bright or 2.5) * (1 - k), size * 3)
end
-- four-point glint (glasses, blade, tooth, jewel)
FX.glint = function(e, x, c, d)
	local p = where(e, c); if not p then return end
	local k = math.sin(math.pi * clamp01(x / d)); local s = (e.size or 1.2) * k; local col = C(e.col)
	p -= c.fwd * (e.toward or 0.25)
	for i = 0, 3 do
		local a = (e.spin or 1.5) * x + i * math.pi / 4
		local dir = c.right * math.cos(a) + c.up * math.sin(a)
		local len = (i % 2 == 0) and s or s * 0.45
		put("Block", CFrame.lookAt(p, p + dir, -c.fwd), Vector3.new(len * 0.045, len * 0.045, len * 2), col, 0)
	end
	put("Orb", CFrame.new(p), Vector3.one * (s * 0.3), WHITE, 0)
	if e.light ~= false then light(p, col, 1.5 * k, 6) end
end
-- glowing eyes on an R6 head
FX.eyes = function(e, x, c)
	local a = c.A[e.actor]; if not (a and c.roots[e.actor]) then return end
	local head = a.m:FindFirstChild("Head"); if not head then return end
	local sc = a.scale or 1; local col = C(e.col, "#59C8FF")
	local s = (e.size or 0.17) * sc * (1 + 0.1 * math.sin(x * 10))
	for _, sx in {-1, 1} do
		local p = (head.CFrame * CFrame.new(sx * (e.dx or 0.21) * sc, (e.dy or 0.2) * sc, -(e.dz or 0.62) * sc)).Position
		put("Orb", CFrame.new(p), Vector3.one * s, WHITE, 0)
		put("Orb", CFrame.new(p), Vector3.one * (s * 2.2), col, 0.55)
	end
	if e.light ~= false then light((head.CFrame * CFrame.new(0, 0.2 * sc, -0.9 * sc)).Position, col, 1, 6) end
end
-- ball of energy (in a hand: part = "Right Arm", py = -1.2)
FX.orb = function(e, x, c)
	local p, sc = where(e, c); if not p then return end
	local col = C(e.col, "#59C8FF")
	local r = (e.r or 0.8) * sc * easeOut(x / (e.grow or 0.25)) * (1 + 0.06 * math.sin(x * 14))
	put("Orb", CFrame.new(p), Vector3.one * r, C(e.core), 0)
	put("Orb", CFrame.new(p), Vector3.one * (r * 1.7), col, 0.5)
	put("Orb", CFrame.new(p), Vector3.one * (r * 2.6), col, 0.85)
	for i = 1, e.sparks or 6 do
		local a = i * TAU / (e.sparks or 6) + x * (2 + H(i))
		local b = H(i, 3) * TAU + x * 1.3
		put("Orb", CFrame.new(p + Vector3.new(math.cos(a) * math.cos(b), math.sin(b), math.sin(a) * math.cos(b)) * (r * 1.9)), Vector3.one * (r * 0.22), WHITE, 0)
	end
	light(p, col, e.bright or 1.5, 8 + r * 5)
end
-- beam between two points: from / to = {x, y, z} or {actor = , part = , py = }
FX.beam = function(e, x, c)
	local a, b = where(e.from, c), where(e.to, c); if not (a and b) then return end
	local col = C(e.col, "#B36BFF"); local w = (e.w or 0.8) * (0.85 + 0.15 * math.sin(x * 40))
	b = a + (b - a) * easeOut(x / (e.grow or 0.15))
	local len = (b - a).Magnitude; if len < 0.05 then return end
	local cf = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
	put("Cyl", cf, Vector3.new(len, w * 0.4, w * 0.4), C(e.core), 0)
	put("Cyl", cf, Vector3.new(len, w, w), col, 0.45)
	put("Cyl", cf, Vector3.new(len, w * 1.9, w * 1.9), col, 0.82)
	put("Orb", CFrame.new(a), Vector3.one * (w * 1.6), col, 0.3); put("Orb", CFrame.new(b), Vector3.one * (w * 2.1), C(e.core), 0.2)
	light(a, col, e.bright or 1.5, 10); light(b, col, (e.bright or 1.5) * 1.3, 12)
end
-- lightning between two points, redrawn hz times a second
FX.bolt = function(e, x, c)
	local a, b = where(e.from, c), where(e.to, c); if not (a and b) then return end
	local col = C(e.col, "#CFE4FF"); local n = e.seg or 9; local w = e.w or 0.12
	local tick = math.floor(c.t * (e.hz or 18))
	if e.flicker ~= false and H(tick, 9) < 0.25 then return end
	local d = b - a; local side = d.Unit:Cross(c.fwd).Unit; local upv = side:Cross(d.Unit)
	local prev = a
	for i = 1, n do
		local q = a + d * (i / n)
		if i < n then
			local j = (e.jitter or 0.7) * math.sin(math.pi * i / n)
			q += side * ((H(i, tick) - 0.5) * 2 * j) + upv * ((H(i, tick + 5) - 0.5) * j)
		end
		local cf = CFrame.lookAt((prev + q) / 2, q); local len = (q - prev).Magnitude
		put("Block", cf, Vector3.new(w, w, len), WHITE, 0)
		put("Block", cf, Vector3.new(w * 3, w * 3, len), col, 0.6)
		prev = q
	end
	light(a + d / 2, col, e.bright or 2, 12)
end
-- column of light that closes on a point (teleport in or out: hide or show the actor in the shot at the same instant)
FX.teleport = function(e, x, c, d)
	local p = where(e, c, -3); if not p then return end
	local k = clamp01(x / d); local col = C(e.col, "#B9F3FF"); local h = e.h or 10
	local r = (e.r or 0.8) * (1 - easeOut(k)) + 0.04
	local cf = CFrame.new(p + Vector3.new(0, h / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	put("Cyl", cf, Vector3.new(h, r * 2, r * 2), WHITE, 0.3 + 0.6 * k)
	put("Cyl", cf, Vector3.new(h, r * 3.4, r * 3.4), col, 0.78 + 0.22 * k)
	ring(p + Vector3.new(0, 0.1, 0), 4 * easeOut(k), 0.25 * (1 - k) + 0.01, 28, col, k, 0, 0)
	for i = 1, 10 do
		local a = i * TAU / 10
		put("Block", CFrame.new(p + Vector3.new(math.cos(a) * 1.2, k * h * (0.4 + 0.6 * H(i)), math.sin(a) * 1.2)), Vector3.new(0.06, 0.9, 0.06), WHITE, k)
	end
	light(p + Vector3.new(0, 3, 0), col, (e.bright or 2) * (1 - k), 14)
end
-- follow spot: a cone of light from `from` (default: above and behind the lens side) to the actor's feet
FX.spot = function(e, x, c)
	local p = where(e, c, -3); if not p then return end
	local col = C(e.col, "#FFF4D0"); local r = e.r or 3.2
	local src = e.from and V(e.from) or (p + Vector3.new(4, 26, 6))
	local dir = p - src; local len = dir.Magnitude; dir = dir.Unit
	local sh = take("Shaft"); sh.CFrame = CFrame.new(src); sh.A1.WorldPosition = p
	sh.B.Enabled = true; sh.B.Color = ColorSequence.new(col); sh.B.Width0 = e.w0 or 0.8; sh.B.Width1 = r * 2
	sh.B.Transparency = NumberSequence.new(e.tr or 0.72, math.min(1, (e.tr or 0.72) + 0.2))
	put("Cyl", CFrame.new(p + Vector3.new(0, 0.06, 0)) * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(0.05, r * 2.1, r * 2.1), col, 0.82)
	local q = take("Light"); q.CFrame = CFrame.lookAt(src, p); q.P.Enabled = false
	q.S.Enabled = true; q.S.Color = col; q.S.Brightness = e.bright or 1.5; q.S.Range = math.min(len + 12, 60); q.S.Angle = math.deg(math.atan(r / len)) * 2 + 6
end
-- anime focus lines around the frame, redrawn hz times a second. depth = studs in front of the lens (2 = over everything
-- farther than 2 studs; more than the actor's distance = behind the actor). sx, sy = centre in the frame (-1..1)
FX.speedlines = function(e, x, c)
	local d = e.depth or 2; local col = C(e.col); local n = e.n or 44
	local o = c.cf.Position + c.fwd * d + c.right * ((e.sx or 0) * c.hw * d) + c.up * ((e.sy or 0) * c.hh * d)
	local R = c.hh * d
	local tick = math.floor(c.t * (e.hz or 12))
	for i = 1, n do
		local a = (i + H(i, tick) * 0.8) * TAU / n
		local dir = c.right * math.cos(a) + c.up * math.sin(a)
		local r0 = (e.inner or 0.45) + 0.35 * H(i, tick + 1)
		local q = o + dir * ((r0 + 1.5) / 2 * R)
		put("Block", CFrame.lookAt(q, q + dir, -c.fwd), Vector3.new(R * (0.004 + 0.018 * H(i, tick + 2)), 0.002, (1.5 - r0) * R), col, e.tr or 0.1)
	end
end
-- things that fall (or rise) through a box in front of the lens: preset = snow, sakura, petals, leaves, confetti, money,
-- rain, embers, fireflies, dust, bubbles. box = {w, h, d} studs, at = its centre (default: dist studs in front of the
-- shot's camera), n, speed, sway, size (factor), col, wind = {x, z}
local FALL = {
	snow = {shape = "Orb", col = {"#FFFFFF", "#EAF4FF"}, size = {0.085, 0.085, 0.085}, var = 1.0, speed = 1.6, sway = 0.5, spin = 0, tr = 0.15},
	sakura = {shape = "Block", col = {"#FFB3D1", "#FF8DB8", "#FFD0E2"}, size = {0.24, 0.02, 0.18}, var = 0.5, speed = 1.4, sway = 0.9, spin = 2.2},
	petals = {shape = "Block", col = {"#D8122F", "#B00D25", "#F03A52"}, size = {0.34, 0.02, 0.28}, var = 0.5, speed = 1.3, sway = 0.8, spin = 2.0},
	leaves = {shape = "Block", col = {"#D9772B", "#C24D1E", "#E0A53A"}, size = {0.42, 0.02, 0.26}, var = 0.5, speed = 1.8, sway = 1.1, spin = 2.6},
	confetti = {shape = "Block", col = {"#FF4B5C", "#FFD23F", "#3EC1D3", "#7BE495", "#B36BFF"}, size = {0.22, 0.02, 0.14}, var = 0.4, speed = 2.4, sway = 0.6, spin = 5},
	money = {shape = "Block", col = {"#6FB56B", "#86C784"}, size = {0.9, 0.02, 0.42}, var = 0.1, speed = 2.0, sway = 0.9, spin = 2.4},
	rain = {shape = "Block", col = {"#BFD6F2"}, size = {0.035, 1.5, 0.035}, var = 0.4, speed = 26, sway = 0, spin = 0, tr = 0.45, neon = true},
	embers = {shape = "Orb", col = {"#FF8A2B", "#FFC14D", "#FF5A1F"}, size = {0.1, 0.1, 0.1}, var = 1, speed = -1.6, sway = 0.6, spin = 0},
	fireflies = {shape = "Orb", col = {"#E6FF7A", "#C8FF5A"}, size = {0.12, 0.12, 0.12}, var = 0.5, speed = -0.15, sway = 1.6, spin = 0, blink = true},
	dust = {shape = "Orb", col = {"#FFF4D6"}, size = {0.05, 0.05, 0.05}, var = 1, speed = 0.12, sway = 0.5, spin = 0, tr = 0.4},
	bubbles = {shape = "Orb", col = {"#CFEFFF", "#FFFFFF"}, size = {0.3, 0.3, 0.3}, var = 1, speed = -1.0, sway = 0.5, spin = 0, tr = 0.6},
}
VFX.FALL = FALL
FX.fall = function(e, x, c)
	local P = FALL[e.preset or "snow"]
	local box = e.box or {9, 12, 8}
	local ctr
	if e.at then ctr = V(e.at) else
		local f, l = V(c.shot.cam.from), V(c.shot.cam.look)
		ctr = f + (l - f).Unit * (e.dist or (box[3] / 2 + 1.5))
	end
	local hh = box[2]; local top = ctr.Y + hh / 2
	local sp, sway, wind = e.speed or P.speed, e.sway or P.sway, e.wind or {0, 0}
	local mat = (P.shape == "Orb" or P.neon or e.neon) and NEON or SMOOTH
	local tt = c.t   -- film time: the fall continues across the cuts of a scene
	for i = 1, e.n or 120 do
		local y = (tt * sp * (0.7 + 0.6 * H(i, 3)) + H(i, 4) * hh) % hh
		local px = (H(i, 1) - 0.5) * box[1] + math.sin(tt * (0.6 + H(i, 5)) + i) * sway + wind[1] * (y / hh)
		local pz = (H(i, 2) - 0.5) * box[3] + math.cos(tt * (0.5 + H(i, 6)) + i * 2) * sway * 0.6 + wind[2] * (y / hh)
		local sz = V(P.size) * ((e.size or 1) * (1 + (H(i, 7) - 0.5) * P.var))
		local rot = P.spin ~= 0 and CFrame.Angles(tt * P.spin * (0.5 + H(i, 8)) + i, tt * P.spin * 0.7 * H(i, 9) + i * 2, i) or CFrame.new()
		local tr = e.tr or P.tr or 0
		if P.blink then tr = 1 - 0.9 * clamp01(math.sin(tt * (1.2 + H(i, 10)) + i * 3)) ^ 2 end
		local pos = Vector3.new(ctr.X + px, top - y, ctr.Z + pz)
		if (pos - c.cf.Position).Magnitude > (e.near or 2.5) then   -- nothing right against the lens
			put(P.shape, CFrame.new(pos) * rot, sz, C(e.col or P.col[1 + i % #P.col]), tr, mat)
		end
	end
end
-- symbols that rise from an actor's head and fade (text = "♥" or a list), or float around the actor (float = true)
FX.glyphs = function(e, x, c)
	if e.actor and not e.part and not e.root then e = setmetatable({part = "Head", py = e.py or 1.1}, {__index = e}) end   -- follows the head (bows, seats)
	local p, sc = where(e, c, 1.6); if not p then return end
	local col = C(e.col, "#FF5C8A"); local n = e.n or 5
	for i = 1, n do
		local ph = (x / (e.life or 1.4) + i / n) % 1
		local off, s
		if e.float then
			local a = i * TAU / n + x * 0.5
			off = c.right * (math.cos(a) * (e.spread or 1.6)) + c.up * (math.sin(a) * (e.spread or 1.6) * 1.2) - c.fwd * 0.5
			s = 0.75 + 0.25 * math.sin(x * 3 + i * 2)
		else
			off = c.right * ((H(i, 1) - 0.5) * 2 * (e.spread or 0.9) + math.sin(x * 2 + i) * 0.15) + Vector3.new(0, ph * (e.rise or 1.6), 0) - c.fwd * 0.4
			s = 0.5 + 0.6 * math.sin(math.pi * ph)
		end
		local q = take("Glyph"); q.CFrame = CFrame.new(p + off * sc)
		s *= (e.size or 0.6) * sc
		q.G.Size = UDim2.fromScale(s, s)
		local l = q.G.L
		local txt = type(e.text) == "table" and e.text[1 + i % #e.text] or e.text or "♥"
		if l.Text ~= txt then l.Text = txt end
		local tr = e.float and 0 or clamp01((ph - 0.7) / 0.3)
		l.TextColor3 = col; l.TextTransparency = tr; l.St.Color = C(e.stroke); l.St.Transparency = tr
		l.Rotation = (c.rot and 90 or 0) + (e.float and math.sin(x * 2 + i) * 12 or 0)
	end
end
-- manga gloom: dark lines hanging over the head and a cold cast on the actor (sulking, despair)
FX.gloom = function(e, x, c)
	if e.actor and not e.part and not e.root then e = setmetatable({part = "Head", py = e.py or 1.0}, {__index = e}) end
	local p, sc = where(e, c, 1.5); if not p then return end
	local col = C(e.col, "#2B2440"); local g = easeOut(x / 0.4); local n = e.n or 9
	p -= c.fwd * 0.6
	for i = 1, n do
		local off = ((i - 1) / math.max(n - 1, 1) - 0.5) * 2 * (e.w or 1.3) * sc
		local len = (0.5 + 0.6 * H(i, 2)) * sc * g
		local q = p + c.right * off + Vector3.new(0, (1.25 + 0.06 * math.sin(x * 2 + i)) * sc - len / 2, 0)
		put("Block", CFrame.lookAt(q, q + c.fwd), Vector3.new(0.07 * sc, len, 0.02), col, 0.15, SMOOTH)
	end
	if e.cast ~= false and e.actor then
		local hl = take("HL"); hl.Adornee = c.A[e.actor].m
		hl.FillColor = col; hl.FillTransparency = 1 - 0.45 * g; hl.OutlineTransparency = 1; hl.Enabled = true
	end
end
-- puff of dust spreading on the ground (landing, fall, skid)
FX.dust = function(e, x, c, d)
	local p = where(e, c, -3); if not p then return end
	local k = clamp01(x / d); local col = C(e.col, "#CDBFA8"); local n = e.n or 12
	for i = 1, n do
		local a = i * TAU / n + H(i)
		local r = (e.r or 3) * easeOut(k) * (0.6 + 0.4 * H(i, 2))
		local s = (0.5 + 1.1 * k) * (0.7 + 0.6 * H(i, 3)) * (e.size or 1)
		put("Orb", CFrame.new(p + Vector3.new(math.cos(a) * r, 0.25 + k * 0.9 * H(i, 4), math.sin(a) * r)), Vector3.one * s, col, lerp(0.35, 1, k), SMOOTH)
	end
end
-- debris held in the air around a point (psychic power)
FX.levitate = function(e, x, c)
	local p = where(e, c, -3); if not p then return end
	local col = C(e.col, "#8B8F98"); local g = easeOut(x / (e.rise or 0.8)); local n = e.n or 8
	for i = 1, n do
		local a = i * TAU / n + x * (e.spin or 0.25) + H(i)
		local r = (e.r or 3) * (0.6 + 0.5 * H(i, 2))
		local y = (e.h or 3.5) * (0.3 + 0.7 * H(i, 3)) * g + math.sin(x * 1.4 + i) * 0.18
		local s = (0.3 + 0.6 * H(i, 4)) * (e.size or 1)
		put("Block", CFrame.new(p + Vector3.new(math.cos(a) * r, y, math.sin(a) * r)) * CFrame.Angles(x * 0.6 + i, x * 0.4 + i * 2, i),
			Vector3.new(s, s * (0.6 + 0.6 * H(i, 5)), s * (0.7 + 0.5 * H(i, 6))), col, 0, e.neon and NEON or Enum.Material.Slate)
	end
end
-- camera: shake (amp studs, hz), punch (zoom = -0.14: a 14 % kick in), tint (col, k, bright, contrast, sat). hold = true keeps
-- them at full strength for the whole shot instead of fading out.
FX.shake = function(e, x, c, d)
	local a = (e.amp or 0.25) * (e.hold and 1 or (1 - clamp01(x / d))); local hz = e.hz or 31
	c.cam.CFrame *= CFrame.new(math.sin(x * hz) * a, math.sin(x * hz * 1.37 + 1.3) * a, 0)
end
FX.punch = function(e, x, c, d)
	c.cam.FieldOfView *= 1 + (e.zoom or -0.14) * (e.hold and 1 or (1 - clamp01(x / d)) ^ 2)
end
FX.tint = function(e, x, c, d)
	local cc = Lighting:FindFirstChild("ColorCorrection"); if not cc then return end
	local k = (e.k or 0.7) * (e.hold and 1 or (1 - clamp01(x / d)))
	cc.TintColor = cc.TintColor:Lerp(C(e.col), k)
	cc.Brightness += (e.bright or 0) * k; cc.Contrast += (e.contrast or 0) * k; cc.Saturation += (e.sat or 0) * k
end

-- ===== frame
local LIFE = {shockwave = 0.6, burst = 0.3, glint = 0.4, teleport = 0.4, dust = 0.7, shake = 0.4, punch = 0.3, tint = 0.25}
-- a series' own effects live in a module named Pack<Name>VFX next to this one (see guides/Effets.md):
-- return function(D) local VFX = require(script.Parent.VFX); local a = VFX.api; VFX.FX.mine = function(e, x, c, d) ... end; VFX.LIFE.mine = 0.8 end
VFX.api = {put = put, take = take, light = light, where = where, ring = ring, C = C, H = H, V = V, clamp01 = clamp01, easeOut = easeOut, lerp = lerp, MAKE = MAKE, base = base, HIDE = HIDE, NEON = NEON, SMOOTH = SMOOTH}
VFX.LIFE = LIFE
local function ensure()
	if folder and folder.Parent then return end
	folder = Instance.new("Folder"); folder.Name = "VFX"; folder.Parent = workspace:FindFirstChild("FaciCinematicStage") or workspace
	pools = {}
end
local function sweep()
	for kind, p in pools do
		for i = (used[kind] or 0) + 1, #p do
			local q = p[i]
			if kind == "HL" then if q.Enabled then q.Enabled = false; q.Adornee = nil end
			elseif kind == "Light" then if q.P.Enabled or q.S.Enabled then q.P.Enabled = false; q.S.Enabled = false end
			elseif kind == "Shaft" then if q.B.Enabled then q.B.Enabled = false end
			elseif q.CFrame ~= HIDE then q.CFrame = HIDE end
		end
	end
end
-- called by the Director at the end of D.apply (after the camera is placed); also usable alone with a hand-made context
function VFX.apply(D, s, c)
	if not s.vfx and not (folder and folder.Parent) then return c.pos, c.look, c.fov end
	ensure()
	table.clear(used)
	local cam = workspace.CurrentCamera
	local cf = cam.CFrame
	c.cam, c.cf, c.fwd, c.shot, c.rot = cam, cf, cf.LookVector, s, D.ROTATE
	c.right = D.ROTATE and -cf.UpVector or cf.RightVector
	c.up = D.ROTATE and cf.RightVector or cf.UpVector
	local th = math.tan(math.rad(cam.FieldOfView) / 2)
	c.hw = D.ROTATE and th or th * 9 / 16
	c.hh = D.ROTATE and th * 16 / 9 or th
	for _, e in s.vfx or {} do
		local x = c.lt - (e.delay or 0)
		local d = e.dur or (not e.hold and LIFE[e.kind]) or nil
		if x >= 0 and (not d or x <= d) then
			local f = FX[e.kind]
			if f then f(e, x, c, d or math.huge) else warn("VFX: unknown kind " .. tostring(e.kind)) end
		end
	end
	sweep()
	return cam.CFrame.Position, c.look, cam.FieldOfView
end
function VFX.clear()
	table.clear(used)
	if folder and folder.Parent then sweep() end
end
function VFX.kinds() local t = {}; for k in FX do table.insert(t, k) end; table.sort(t); return t end

return VFX
