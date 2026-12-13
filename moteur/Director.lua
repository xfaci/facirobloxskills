-- Deterministic: apply(t) poses actors, props, lights and camera for time t (seconds on the voice timeline).
local D = {}
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Timing = require(script.Parent.Timing)
local Faces = require(script.Parent.Faces)
D.Timing = Timing
D.END = Timing.duration

local TAU = math.pi * 2
local HIDE = CFrame.new(0, -400, 0)
local function clamp01(x) return math.clamp(x, 0, 1) end
local function easeOut(x) x = clamp01(x) return 1 - (1 - x) ^ 3 end
local function smooth(x) x = clamp01(x) return x * x * (3 - 2 * x) end
local function lerp(a, b, x) return a + (b - a) * x end
local function v3(t) return Vector3.new(t[1], t[2], t[3]) end
D.easeOut, D.smooth, D.lerp, D.clamp01 = easeOut, smooth, lerp, clamp01

function D.W(line, word) return Timing.lines[line][3][word or 1] - 0.04 end

-- ===== poses (radians): rs/ls shoulders (+rs, -ls = forward), rh/lh hips (+rh, -lh = forward),
-- yaw/pitch neck (pitch + = look down), lean root (+ = forward), bob = vertical offset
local P = {}
P.stand = function() return {} end
P.walk = function(lt, o)
	local p = TAU * (o.hz or 1.7) * lt; local a = o.amp or 0.45
	return {rh = a * math.sin(p), lh = a * math.sin(p), rs = -0.8 * a * math.sin(p), ls = -0.8 * a * math.sin(p),
		lean = o.lean or 0.05, bob = 0.06 * math.abs(math.sin(p))}
end
P.run = function(lt, o) local w = P.walk(lt, {hz = 2.6, amp = 0.75, lean = 0.18}); w.bob = 0.14 * math.abs(math.sin(TAU * 2.6 * lt)); return w end
P.carry = function(lt, o) local w = P.walk(lt, o); w.rs = 1.45; w.ls = -1.45; return w end
P.carry_stand = function() return {rs = 1.45, ls = -1.45} end
P.walk_bag = function(lt, o) local w = P.walk(lt, o); w.rs = 0.15; w.pitch = 0.15; return w end  -- right hand holds a bag
P.reach = function(lt) return {rs = 1.15 + 0.1 * math.sin(TAU * 0.8 * lt)} end
P.pay = function(lt) return {rs = 1.2 + 0.08 * math.sin(TAU * 1.2 * lt), pitch = 0.2} end
P.scan = function(lt) return {rs = 0.85 + 0.35 * math.sin(TAU * 1.4 * lt), ls = -0.45} end
local LEG = 1.47
P.sit = function() return {rh = LEG, lh = -LEG} end
P.sit_down = function() return {rh = 1.57, lh = -1.57, pitch = 0.35, lean = 0.12} end
P.sit_count = function(lt) return {rh = 1.57, lh = -1.57, rs = 0.9 + 0.08 * math.sin(TAU * 2.2 * lt), ls = -0.9, pitch = 0.35} end
P.sit_hands = function() return {rh = LEG, lh = -LEG, rs = 1.55, ls = -1.55, pitch = 0.22} end
P.sit_floor = function() return {rh = 1.57, lh = -1.57, rs = 0.25, ls = -0.25} end
P.slump = function() return {rh = 1.3, lh = -1.3, rs = 0.1, ls = -0.1, pitch = 0.45, lean = 0.3} end
P.arm_over = function() return {rs = 1.35, rsx = 0.25, pitch = 0.1} end
P.shove = function(lt) local k = easeOut(lt / 0.18) return {rs = 1.55 * k, ls = -1.55 * k, lean = 0.2 * k} end
P.hurt = function(lt) return {rs = 0.35, ls = -0.35, lean = -0.12, pitch = -0.1} end
P.phone = function(lt) return {rs = 1.55 + 0.05 * math.sin(TAU * 0.9 * lt), rsx = -0.15, pitch = -0.05} end
P.hug = function() return {rs = 1.25, ls = -1.25, rsx = -0.55, lsx = 0.55, pitch = 0.1} end
P.fist = function(lt) return {rs = lerp(0.2, 0.75, easeOut(lt / 0.3)), pitch = 0.25} end
P.fists = function(lt) return {rs = 1.1 + 0.05 * math.sin(TAU * 3 * lt), ls = -1.1, rsx = -0.35, lsx = 0.35, lean = 0.08} end
P.guard = function(lt) return {rs = 1.25, ls = -0.9, rsx = -0.2, lsx = 0.3, lean = 0.1, bob = 0.03 * math.sin(TAU * 2 * lt)} end
P.punch = function(lt) local k = easeOut(lt / 0.15) return {rs = lerp(0.9, 1.6, k), ls = -0.9, lean = 0.2 * k} end
P.catch = function(lt) return {rs = 1.45, ls = -0.3, lean = -0.02} end
P.sing = function(lt) return {rs = 1.15, rsx = -0.2, ls = -0.25 - 0.25 * math.sin(TAU * 0.5 * lt), pitch = -0.08} end
P.hold_up = function() return {rs = 1.2, ls = -1.2, pitch = 0.3} end
P.hand_face = function(lt) return {rs = lerp(0.2, 2.35, easeOut(lt / 0.35)), pitch = 0.05} end
P.cheer = function(lt) return {rs = 2.6 + 0.15 * math.sin(TAU * 2 * lt), ls = -0.2} end
P.hold_high = function(lt) return {rs = 2.85, ls = -2.85, rsx = 0.25, lsx = -0.25, pitch = -0.15} end
-- right arm straight up holding a prop by its base (where = "hand_up"), left fist low
P.raise_trophy = function(lt) return {rs = 2.95, rsx = 0.12, ls = -0.35, lsx = -0.1, pitch = -0.1} end   -- raised arm: rsx > 0 moves it OUT
-- one fist pumping on the OUTER side (cheer_r: right arm, for someone on screen-left facing camera; cheer_l: mirrored)
P.cheer_r = function(lt) return {rs = 2.75 + 0.25 * math.sin(TAU * 2.5 * lt), rsx = -0.05, ls = -0.25, pitch = -0.08} end
P.cheer_l = function(lt) return {ls = -(2.75 + 0.25 * math.sin(TAU * 2.5 * lt)), lsx = -0.05, rs = 0.25, pitch = -0.08} end
-- both arms up in a V, pumping
P.hooray = function(lt) local b = 0.12 * math.sin(TAU * 2.5 * lt) return {rs = 2.7 + b, ls = -(2.7 - b), rsx = 0.35, lsx = 0.35, pitch = -0.08} end
P.sit_back = function() return {rh = LEG, lh = -LEG, rs = 0.15, ls = -0.15, lean = -0.1, pitch = -0.05} end
P.offer = function(lt) return {rs = 1.35, rsx = -0.05, pitch = 0.2} end   -- hands something forward
P.drop = function(lt) return {rs = lerp(1.2, 0.9, easeOut(lt / 0.3)), rsx = -0.25, pitch = 0.1} end   -- lets go of the hanky
P.cute = function(lt) return {rs = -0.25, ls = 0.25, rsx = 0.1, lsx = -0.1, pitch = -0.06, bob = 0.02 * math.sin(TAU * 1.2 * lt)} end   -- hands behind the back

P.cradle = function(lt) return {rs = 1.15, ls = -1.15, rsx = 0.55, lsx = 0.55, pitch = 0.32} end   -- a baby in both arms (prop where = "cradle")
P.sit_cradle = function(lt) return {rh = LEG, lh = -LEG, rs = 1.15, ls = -1.15, rsx = 0.55, lsx = 0.55, pitch = 0.32} end
P.hug_baby = function(lt) local b = 0.05 * math.sin(TAU * 1.5 * lt)   -- rocking the baby against her
	return {rh = LEG, lh = -LEG, rs = 1.25 + b, ls = -1.25 - b, rsx = 0.75, lsx = 0.75, pitch = 0.4, lean = 0.12} end
P.pat_face = function(lt) return {rs = 2.6 + 0.1 * math.sin(TAU * 4 * lt), rsx = -0.45, ls = -0.2, pitch = -0.08} end
P.sit_pat_face = function(lt) return {rh = LEG, lh = -LEG, rs = 2.6 + 0.1 * math.sin(TAU * 4 * lt), rsx = -0.45, ls = -1.15, lsx = 0.55, pitch = -0.08} end
P.kneel_write = function(lt) return {rh = 1.57, lh = -1.57, rs = 1.25 + 0.06 * math.abs(math.sin(TAU * 3 * lt)), rsx = 0.2, ls = -1.05, lsx = 0.3, pitch = 0.55, lean = 0.3} end
P.kneel = function(lt) return {rh = 1.57, lh = -1.57, rs = 0.9, ls = -0.9, rsx = 0.3, lsx = 0.3, pitch = 0.1} end   -- hands resting on the table
P.kneel_taste = function(lt) return {rh = 1.57, lh = -1.57, rs = 0.825, rsx = 1.76, ls = -0.9, lsx = 0.3, pitch = -0.05} end   -- right hand at the mouth
P.sneak = function(lt, o) local w = P.walk(lt, {hz = o.hz or 1.3, amp = 0.35, lean = 0.28}); w.rs = 0.5; w.ls = -0.5; w.rsx = -0.2; w.lsx = -0.2; w.pitch = -0.1; return w end
P.read_note = function(lt) return {rs = 1.35, ls = -1.35, rsx = 0.35, lsx = 0.35, pitch = 0.25} end   -- the cloth held in front of the face (prop where = "chest")
P.hold_note_up = function(lt) return {rs = 2.1, rsx = 0.1, ls = -0.15, pitch = -0.05} end
P.shrug = function(lt) return {rs = 0.6, ls = -0.6, rsx = -0.5, lsx = -0.5, pitch = 0.05} end

P.lean_over = function(lt) return {rs = 1.0, ls = -1.0, rsx = -0.15, lsx = 0.15, lean = 0.32, pitch = -0.22} end
P.whisper_lean = function(lt) return {rs = 2.2, rsx = 0.55, ls = -0.6, lean = 0.38, pitch = 0.05} end   -- leaning down to her ear, hand by the mouth
P.fan_hold = function(lt) return {rs = 0.75, rsx = 0.3, ls = -0.15, pitch = -0.05} end   -- open fan by the right shoulder, face clear (prop Fan in the right hand)
P.fan_flick = function(lt, o)   -- fan at the chest, then one flick out at o.at0 (shoo)
	local x = math.clamp((lt - (o.at0 or 0.4)) / 0.16, 0, 1)
	local back = math.clamp((lt - (o.at0 or 0.4) - 0.35) / 0.3, 0, 1)
	return {rs = 0.75 + 0.6 * x - 0.3 * back, rsx = 0.3 + 0.8 * x - 0.4 * back, ls = -0.15, pitch = -0.08}
end
P.offer_both = function(lt) return {rs = 1.3, ls = -1.3, rsx = -0.22, lsx = 0.22, pitch = 0.2} end   -- a gift held out flat on both hands (prop where = "chest")
P.arms_crossed = function(lt) return {rs = 1.05, ls = -1.05, rsx = -0.95, lsx = 0.95, pitch = -0.1, lean = -0.04} end
P.eat = function(lt) return {rs = 0.825, rsx = 1.76, ls = -0.15, pitch = -0.05} end   -- standing, right hand at the mouth (as kneel_taste)
P.hug_pillar = function(lt) local b = 0.04 * math.sin(TAU * 1.2 * lt)
	return {rs = 1.45 + b, ls = -1.45 - b, rsx = -0.32, lsx = 0.32, lean = 0.08, pitch = 0.08} end
P.laugh_seated = function(lt) local sh = 0.07 * math.sin(TAU * 5 * lt)   -- shaking with laughter, a hand at the eye
	return {rh = LEG, lh = -LEG, rs = 2.45, rsx = -0.55, ls = -0.6, lsx = 0.2, pitch = -0.22 + sh, lean = -0.08 + sh * 0.5} end
P.sleeve_up = function(lt)   -- rolling up the left sleeve: left forearm forward, right hand pulling along it
	return {ls = -1.4, lsx = 0.25, rs = 1.15 + 0.12 * math.sin(TAU * 2.2 * lt), rsx = -0.75, pitch = 0.18} end
P.grind = function(lt) return {rs = 1.3 + 0.12 * math.sin(TAU * 2.5 * lt), rsx = -0.3 + 0.14 * math.cos(TAU * 2.5 * lt), ls = -1.25, lsx = 0.4, pitch = 0.45} end
P.stir = function(lt) return {rs = 1.3 + 0.1 * math.sin(TAU * 2 * lt), rsx = -0.1 + 0.16 * math.cos(TAU * 2 * lt), ls = -0.35, pitch = 0.4} end
P.pour = function(lt) return {rs = 1.45, ls = -1.45, rsx = -0.25, lsx = 0.25, pitch = 0.45} end
P.reach_high = function(lt) return {rs = 1.62 + 0.06 * math.sin(TAU * 1.6 * lt), rsx = -0.1, ls = -0.2, pitch = -0.05} end
P.glide = function(lt, o) local w = P.walk(lt, {hz = o.hz or 1.6, amp = 0.12, lean = 0.02})   -- the dreamy ladies: tiny steps, hands together in front
	w.rs, w.ls, w.rsx, w.lsx, w.pitch = 0.6, -0.6, -0.5, 0.5, -0.05; return w end
P.speed_walk = function(lt, o) local w = P.walk(lt, {hz = 2.8, amp = 0.6, lean = 0.14}); w.pitch = 0.05; return w end
P.show_arm = function(lt) return {ls = -1.65, lsx = 0.1, rs = 0.95, rsx = -0.65, pitch = 0.08} end   -- the bandaged left forearm held out
P.lean_away = function(lt) return {lean = -0.24, rs = 0.55, ls = -0.55, rsx = 0.35, lsx = -0.35, pitch = -0.12} end
P.kneel_look = function(lt) return {rh = 1.57, lh = -1.57, rs = 0.55, ls = -0.55, rsx = -0.2, lsx = 0.2, pitch = 0.35, lean = 0.18} end
P.kneel_cup = function(lt) return {rh = 1.57, lh = -1.57, rs = 1.2, ls = -1.2, rsx = -0.45, lsx = 0.45, pitch = 0.18} end   -- the mushroom cupped at the chest
P.carry_stiff = function(lt) return {rs = 1.45, ls = -1.45, pitch = -0.05} end   -- carrying the soup pot; with fall.stiff she tips over like a plank
D.Poses = P

-- ===== props: a pool built in setup, placed per shot (s.props = {{kind, actor, where} | {kind, at, rot}})
local Config = require(script.Parent.Config)
local PROP_DEFS = Config.parts
local MODEL_PROPS = Config.models
local PROP_EXTRA = {}

local function mkpart(parent, name, size, cf, col, mat, shape)
	local q = Instance.new("Part"); q.Name = name; q.Size = size; q.CFrame = cf; q.Color = Color3.fromHex(col)
	q.Material = mat or Enum.Material.SmoothPlastic; q.Anchored = true; q.CanCollide = false; q.CastShadow = true
	if shape then q.Shape = shape end
	q.Parent = parent; return q
end

-- ===== setup: clone actors into workspace.FaciCinematicStage
local A, pool, stage, bubbles, sparks = {}, {}, nil, {}, {}
local state = {}
local function baseJoints(m)
	local t = m.Torso
	for _, j in {t["Right Shoulder"], t["Left Shoulder"], t["Right Hip"], t["Left Hip"], t.Neck, m.HumanoidRootPart.RootJoint} do
		j:SetAttribute("BaseC0", j.C0)
	end
end
function D.setup()
	local back = script.Parent:WaitForChild("Backstage")
	local existing = workspace:FindFirstChild("FaciCinematicStage")
	A = {}
	if back then
		if existing then existing:Destroy() end
		stage = Instance.new("Folder"); stage.Name = "FaciCinematicStage"
		for _, s in back.Cast:GetChildren() do
			if s:IsA("Model") and s:FindFirstChild("HumanoidRootPart") then
				local m = s:Clone()
				m.PrimaryPart = m.HumanoidRootPart; m.HumanoidRootPart.Anchored = true
				local head = m:FindFirstChild("Head")
				if head and not head:FindFirstChild("face") then
					local face = Instance.new("Decal")
					face.Name = "face"
					face.Face = Enum.NormalId.Front
					face.Texture = m:GetAttribute("DefaultFace") or Faces.neutral
					face.Parent = head
				end
				local hum = m:FindFirstChildOfClass("Humanoid")
				if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
				baseJoints(m)
				m:PivotTo(HIDE)
				m.Parent = stage
			end
		end
		local pf = Instance.new("Folder"); pf.Name = "Props"; pf.Parent = stage
		for kind, d in PROP_DEFS do
			for i = 1, d.n do
				local q = mkpart(pf, kind .. i, v3(d.size), HIDE, d.col, d.neon and Enum.Material.Neon or (d.glass and Enum.Material.Glass or (d.mat and Enum.Material[d.mat] or nil)),
					d.cyl and Enum.PartType.Cylinder or (d.ball and Enum.PartType.Ball or nil))
				if d.neon then q.CastShadow = false end
				if d.transp then q.Transparency = d.transp; q.CastShadow = false end
				for _, e in PROP_EXTRA[kind] or {} do
					local c = mkpart(q, e[1], v3(e[2]), HIDE, e[4], e[5] and Enum.Material[e[5]] or nil, e[6] and Enum.PartType[e[6]] or nil)
					c:SetAttribute("Off", e[3])
				end
			end
		end
		for kind, n in MODEL_PROPS do
			local src = back:FindFirstChild("Props") and back.Props:FindFirstChild(kind)
			if src then
				for i = 1, n do
					local c = src:Clone(); c.Name = kind .. i
					for _, p in c:GetDescendants() do if p:IsA("BasePart") then p.Anchored = true; p.CanCollide = false end end
					c:PivotTo(HIDE); c.Parent = pf
				end
			end
		end
		local bf = Instance.new("Folder"); bf.Name = "Bubbles"; bf.Parent = stage
		for i = 1, 8 do
			local q = mkpart(bf, "Bubble" .. string.format("%02d", i), Vector3.new(0.2, 0.2, 0.2), HIDE, "#FFFFFF")
			q.Transparency = 1; q.CastShadow = false
			local bb = Instance.new("BillboardGui"); bb.Name = "G"; bb.Size = UDim2.fromScale(3.2, 1.8); bb.LightInfluence = 0; bb.Parent = q
			-- holder: rotated 90° when the camera is rolled for portrait takes (D.ROTATE), so the bubble reads upright in the final video
			local g = Instance.new("Frame"); g.Name = "R"; g.BackgroundTransparency = 1; g.AnchorPoint = Vector2.new(0.5, 0.5)
			g.Position = UDim2.fromScale(0.5, 0.5); g.Size = UDim2.fromScale(1, 1); g.Parent = bb
			local fr = Instance.new("Frame"); fr.Name = "Frame"; fr.Size = UDim2.fromScale(1, 0.78); fr.BackgroundColor3 = Color3.new(1, 1, 1); fr.Parent = g
			local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0.5, 0); c.Parent = fr
			local st = Instance.new("UIStroke"); st.Thickness = 3; st.Color = Color3.fromHex("#222222"); st.Parent = fr
			local lb = Instance.new("TextLabel"); lb.Name = "L"; lb.Size = UDim2.fromScale(0.86, 0.8); lb.Position = UDim2.fromScale(0.07, 0.1)
			lb.BackgroundTransparency = 1; lb.Font = Enum.Font.FredokaOne; lb.TextScaled = true; lb.TextColor3 = Color3.fromHex("#222222"); lb.Text = ""; lb.Parent = fr
			for _, d in {{0.3, 0.8, 0.12}, {0.22, 0.93, 0.07}} do
				local dot = Instance.new("Frame"); dot.Size = UDim2.fromScale(d[3], d[3] * 1.8); dot.Position = UDim2.fromScale(d[1], d[2])
				dot.BackgroundColor3 = Color3.new(1, 1, 1); dot.Parent = g
				local dc = Instance.new("UICorner"); dc.CornerRadius = UDim.new(0.5, 0); dc.Parent = dot
				st:Clone().Parent = dot
			end
		end
		-- sparkles: billboard 4-point stars (s.sparkles)
		local sf = Instance.new("Folder"); sf.Name = "Sparks"; sf.Parent = stage
		for i = 1, 40 do
			local q = mkpart(sf, "Spark" .. string.format("%02d", i), Vector3.new(0.1, 0.1, 0.1), HIDE, "#FFFFFF")
			q.Transparency = 1; q.CastShadow = false
			local bb = Instance.new("BillboardGui"); bb.Name = "G"; bb.Size = UDim2.fromScale(0.7, 0.7); bb.LightInfluence = 0; bb.Parent = q
			for _, d in {{1, 0.14}, {0.14, 1}} do
				local fr = Instance.new("Frame"); fr.AnchorPoint = Vector2.new(0.5, 0.5); fr.Position = UDim2.fromScale(0.5, 0.5)
				fr.Size = UDim2.fromScale(d[1], d[2]); fr.BackgroundColor3 = Color3.fromHex("#FFF3B8"); fr.BorderSizePixel = 0; fr.Parent = bb
				local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0.5, 0); c.Parent = fr
			end
			local dm = Instance.new("Frame"); dm.AnchorPoint = Vector2.new(0.5, 0.5); dm.Position = UDim2.fromScale(0.5, 0.5)
			dm.Size = UDim2.fromScale(0.32, 0.32); dm.Rotation = 45; dm.BackgroundColor3 = Color3.new(1, 1, 1); dm.BorderSizePixel = 0; dm.Parent = bb
		end
		-- open mouth drawn over the facepack face (o.mouth): a flat dark ellipse in front of the head
		local mf = Instance.new("Folder"); mf.Name = "Mouths"; mf.Parent = stage
		for _, m in stage:GetChildren() do
			if m:IsA("Model") and m:FindFirstChild("Head") then
				local q = mkpart(mf, m.Name, Vector3.new(0.24, 0.17, 0.06), HIDE, "#2A1414")
				q.CastShadow = false
				local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = q
			end
		end
		stage.Parent = workspace
	else
		stage = existing
	end
	local i = 0
	for _, m in stage:GetChildren() do
		if m:IsA("Model") and m:FindFirstChild("HumanoidRootPart") and m:FindFirstChild("Torso") then
			i += 1
			local t = m.Torso
			local mot = {rs = t["Right Shoulder"], ls = t["Left Shoulder"], rh = t["Right Hip"], lh = t["Left Hip"],
				neck = t.Neck, root = m.HumanoidRootPart.RootJoint}
			local c0 = {}; for k, j in mot do c0[k] = j:GetAttribute("BaseC0") or j.C0 end
			if not m.PrimaryPart then m.PrimaryPart = m.HumanoidRootPart end
			A[m.Name] = {m = m, mot = mot, c0 = c0, face = m.Head:FindFirstChild("face"), defaultFace = m:GetAttribute("DefaultFace") or (m.Head:FindFirstChild("face") and m.Head.face.Texture), scale = m:GetScale(), ph = i * 1.7, hidden = false,
				mouth = stage:FindFirstChild("Mouths") and stage.Mouths:FindFirstChild(m.Name)}
		end
	end
	pool = {}
	for _, q in stage.Props:GetChildren() do
		local kind = q.Name:match("^(.-)%d+$")
		pool[kind] = pool[kind] or {}
		table.insert(pool[kind], q)
	end
	for _, list in pool do table.sort(list, function(a, b) return tonumber(a.Name:match("(%d+)$")) < tonumber(b.Name:match("(%d+)$")) end) end
	bubbles = {}
	for _, q in stage.Bubbles:GetChildren() do table.insert(bubbles, q) end
	table.sort(bubbles, function(a, b) return a.Name < b.Name end)
	sparks = {}
	if stage:FindFirstChild("Sparks") then for _, q in stage.Sparks:GetChildren() do table.insert(sparks, q) end end
	table.sort(sparks, function(a, b) return a.Name < b.Name end)
	state = {}
	-- the grades drive these three: a blank place has none of them, so a set's grade would only half apply
	for name, kind in {ColorCorrection = "ColorCorrectionEffect", Bloom = "BloomEffect", Atmosphere = "Atmosphere"} do
		if not Lighting:FindFirstChild(name) then local fx = Instance.new(kind); fx.Name = name; fx.Parent = Lighting end
	end
	local pre = {}
	for _, id in Faces do local d = Instance.new("Decal"); d.Texture = id; table.insert(pre, d) end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(pre) end)
	D.ready = true
end

-- ===== actors
local function rigCF(a, rootCF)
	local mot = a.mot
	local torso = rootCF * mot.root.C0 * mot.root.C1:Inverse()
	local rarm = torso * mot.rs.C0 * mot.rs.C1:Inverse()
	return torso, rarm
end
local function placeActor(a, o, lt, dur, t)
	local s = a.scale
	local fn = P[o.pose or "stand"] or P.stand
	local plt = math.max(lt - (o.delay or 0), 0)
	if o.freezeAt then plt = math.min(plt, o.freezeAt) end   -- the pose stops moving (frozen mid-step)
	local ang = fn(plt, o)
	local fk = 0   -- fall progress: o.fall = {at = shot seconds, dur, ang = degrees (+ backward, - forward), stiff}
	if o.fall and lt >= (o.fall.at or 0) then fk = easeOut((lt - (o.fall.at or 0)) / (o.fall.dur or 0.4)) end
	if fk > 0 and (o.fall.ang or 85) > 0 and not o.fall.stiff then   -- fainting: arms fly out, head drops back
		ang.rsx = (ang.rsx or 0) - 1.0 * fk; ang.lsx = (ang.lsx or 0) + 1.0 * fk; ang.pitch = (ang.pitch or 0) - 0.3 * fk
	end
	if o.leg and o.seat and ang.rh then ang.rh, ang.lh = o.leg, -o.leg end
	if o.seat and ang.rh then   -- legs hang from the torso: when it leans, keep the thighs at the same angle to the floor
		local lean = (ang.lean or 0) + (o.lean or 0)
		ang.rh, ang.lh = ang.rh + lean, ang.lh - lean
	end
	local m0 = o.moveAt or 0
	local k = o.to and smooth((lt - m0) / math.max(dur - m0, 0.01)) or 0
	if o.to and o.linear then k = clamp01((lt - m0) / math.max(dur - m0, 0.01)) end
	local base = v3(o.at); if o.to then base = base:Lerp(v3(o.to), k) end
	local yawDeg = o.yaw or 0   -- o.yawTo: the body turns from o.yaw to o.yawTo (starts at o.yawAt, lasts o.yawDur)
	if o.yawTo then yawDeg = lerp(yawDeg, o.yawTo, smooth((lt - (o.yawAt or 0)) / (o.yawDur or 0.4))) end
	local yaw = math.rad(yawDeg)
	local rootCF
	if o.lie then
		-- lying on the back; yaw 0 → head toward +Z (yaw 180 → head toward -Z)
		rootCF = CFrame.new(base.X, base.Y + 0.5 * s, base.Z) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(math.rad(90), 0, 0)
	elseif o.prone then
		-- lying face down; yaw 0 → head toward -Z
		rootCF = CFrame.new(base.X, base.Y + 0.5 * s, base.Z) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(math.rad(-90), 0, 0)
	elseif o.fall then
		-- tips over around the feet (+ backward, - forward), lifted so the body ends lying on the floor
		local a = math.rad(o.fall.ang or 85) * fk
		rootCF = CFrame.new(base.X, base.Y, base.Z) * CFrame.Angles(0, yaw, 0) * CFrame.new(0, 0.5 * s * math.abs(math.sin(a)), 0)
			* CFrame.Angles(a, 0, 0) * CFrame.new(0, 3 * s, 0)
	else
		local h = o.seat and (o.seat + 1.5 * s) or (base.Y + 3 * s)   -- seated: hips on the seat top (R6 legs are 1 stud thick)
		rootCF = CFrame.new(base.X, h + (ang.bob or 0) * s, base.Z) * CFrame.Angles(0, yaw, 0)
	end
	a.m:PivotTo(rootCF)
	local idle = o.idle ~= false and not o.lie
	local ph = a.ph
	local iy = idle and math.rad(4) * math.sin(TAU * 0.55 * t + ph) or 0
	local ip = idle and math.rad(2.5) * math.sin(TAU * 0.8 * t + ph * 1.3) or 0
	local il = idle and math.rad(1.5) * math.sin(TAU * 0.33 * t + ph * 0.7) or 0
	local ia = idle and math.rad(3) * math.sin(TAU * 0.5 * t + ph * 2.1) or 0
	local ir = idle and math.rad(1.2) * math.sin(TAU * 0.27 * t + ph) or 0
	local lookNow = o.look or 0
	if o.turnTo then lookNow = lerp(lookNow, o.turnTo, smooth((lt - (o.turnAt or 0)) / (o.turnDur or 0.35))) end
	local m, c = a.mot, a.c0
	m.rs.C0 = c.rs * CFrame.Angles(ang.rsx or 0, 0, (ang.rs or 0) + ia)
	m.ls.C0 = c.ls * CFrame.Angles(ang.lsx or 0, 0, (ang.ls or 0) - ia)
	local sp, sl = ang.spread or 0, ang.splay or 0
	m.rh.C0 = c.rh * CFrame.Angles(-sp, -sl, ang.rh or 0)
	m.lh.C0 = c.lh * CFrame.Angles(-sp, sl, ang.lh or 0)
	m.neck.C0 = c.neck * CFrame.Angles((ang.pitch or 0) + (o.pitch or 0) + ip, 0, (ang.yaw or 0) + math.rad(lookNow) + iy)
	m.root.C0 = c.root * CFrame.Angles((ang.lean or 0) + (o.lean or 0) + il, 0, ir)
	local f = o.face
	if o.faces then for _, fa in o.faces do if t >= fa[1] then f = fa[2] end end end
	local texture = (f and Faces[f]) or a.defaultFace
	if texture and a.face and a.face.Texture ~= texture then a.face.Texture = texture end
	if a.mouth then
		if o.mouth then
			local torso = rootCF * m.root.C0 * m.root.C1:Inverse()
			local head = torso * m.neck.C0 * m.neck.C1:Inverse()
			local k = type(o.mouth) == "number" and o.mouth or 1
			a.mouth.Size = Vector3.new(0.24 * k, 0.17 * k, 0.06) * s
			a.mouth.CFrame = head * CFrame.new(0, (o.mouthY or -0.24) * s, -0.6 * s)
		elseif a.mouth.CFrame ~= HIDE then a.mouth.CFrame = HIDE end
	end
	a.hidden = false
	return rootCF
end

-- ===== camera (handheld drift, vertical FOV)
local function camApply(c, lt, dur, t)
	local k = smooth(lt / dur)
	local pos, look = v3(c.from), v3(c.look)
	if c.to then pos = pos:Lerp(v3(c.to), k) end
	if c.lookTo then look = look:Lerp(v3(c.lookTo), k) end
	local amp = (c.still and 0 or 1) * (0.02 + 0.006 * (look - pos).Magnitude)
	pos += Vector3.new(math.sin(TAU * 0.37 * t + 0.4) * amp, math.sin(TAU * 0.29 * t + 1.1) * amp * 0.7, math.sin(TAU * 0.23 * t + 2) * amp * 0.5)
	look += Vector3.new(math.sin(TAU * 0.31 * t + 2.3), math.sin(TAU * 0.41 * t + 0.2) * 0.6, 0) * amp * 1.4
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	local f = c.fov or 50
	if D.ROTATE then f = math.deg(2 * math.atan(math.tan(math.rad(f) / 2) * 9 / 16)) end
	cam.FieldOfView = f
	cam.CFrame = CFrame.lookAt(pos, look) * (D.ROTATE and CFrame.Angles(0, 0, math.pi / 2) or CFrame.new())
	return pos, look, cam.FieldOfView
end

local SETS = Config.sets
local function setLight(path, on)
	local p = workspace
	for name in path:gmatch("[^%.]+") do p = p and p:FindFirstChild(name) end
	if p then for _, l in p:GetDescendants() do if l:IsA("Light") then l.Enabled = on end end
		if p:IsA("Light") then p.Enabled = on end end
end
D.setLight = setLight
-- colour grade per set (ColorCorrection / Bloom / Atmosphere); sets without one get the place's own values
local GRADES = {
	default = {cc = {Color3.new(1, 1, 1), 0, 0, 0}, bloom = {0.4, 24, 1.5}, atm = {0.3, Color3.fromRGB(199, 199, 199), Color3.fromRGB(106, 112, 125), 0, 0}},
	cold = {cc = {Color3.fromRGB(205, 215, 255), -0.04, 0.3, -0.75}, bloom = {0.3, 24, 1.8}, atm = {0.3, Color3.fromRGB(199, 199, 199), Color3.fromRGB(106, 112, 125), 0, 0}},
	flare = {cc = {Color3.fromRGB(255, 240, 248), -0.04, 0.08, 0.12}, bloom = {0.9, 40, 1.6}, atm = {0.3, Color3.fromRGB(230, 215, 235), Color3.fromRGB(106, 112, 125), 0.4, 0}},
	chill = {cc = {Color3.fromRGB(205, 228, 255), 0.02, 0.1, -0.35}, bloom = {0.5, 24, 1.5}, atm = {0.3, Color3.fromRGB(210, 225, 240), Color3.fromRGB(106, 112, 125), 0.2, 0}},
	flare_in = {cc = {Color3.fromRGB(255, 240, 248), -0.08, 0.08, 0.12}, bloom = {0.45, 32, 2.0}, atm = {0.3, Color3.fromRGB(230, 215, 235), Color3.fromRGB(106, 112, 125), 0.4, 0}},
	dim = {cc = {Color3.fromRGB(215, 205, 240), -0.22, 0.2, -0.25}, bloom = {0.3, 24, 2.0}, atm = {0.3, Color3.fromRGB(199, 199, 199), Color3.fromRGB(106, 112, 125), 0, 0}},   -- the whisper: dark, violet, desaturated (exposure alone barely shows in Studio)
	-- outdoor daytime: light blue haze, the horizon stays bright (a dark decay turns it navy behind day shots)
	day = {cc = {Color3.new(1, 1, 1), 0, 0.08, 0.1}, bloom = {0.3, 24, 2.2}, atm = {0.3, Color3.fromRGB(200, 216, 232), Color3.fromRGB(140, 165, 200), 1.0, 0}},
	-- indoors lit by its own lamps: slightly warm, a bit of contrast, little bloom (ceiling panels must not glow)
	indoor = {cc = {Color3.fromRGB(255, 246, 236), 0, 0.14, 0}, bloom = {0.25, 20, 2.4}, atm = {0.3, Color3.fromRGB(199, 199, 199), Color3.fromRGB(106, 112, 125), 0, 0}},
	-- late afternoon: orange-pink, more contrast, orange haze with a glare toward the sun
	sunset = {cc = {Color3.fromRGB(255, 214, 180), 0, 0.15, 0.15}, bloom = {0.6, 30, 1.3}, atm = {0.22, Color3.fromRGB(255, 160, 110), Color3.fromRGB(150, 70, 90), 1.0, 0.5}},
}
D.GRADES = GRADES
local function applyGrade(g)
	local cc, bl, at = Lighting:FindFirstChild("ColorCorrection"), Lighting:FindFirstChild("Bloom"), Lighting:FindFirstChild("Atmosphere")
	if cc then cc.TintColor, cc.Brightness, cc.Contrast, cc.Saturation = g.cc[1], g.cc[2], g.cc[3], g.cc[4] end
	if bl then bl.Intensity, bl.Size, bl.Threshold = g.bloom[1], g.bloom[2], g.bloom[3] end
	if at then at.Density, at.Color, at.Decay, at.Haze, at.Glare = g.atm[1], g.atm[2], g.atm[3], g.atm[4], g.atm[5] end
end
-- back to the place's own look (after an Edit preview)
function D.reset()
	if D.VFX then D.VFX.clear() end
	applyGrade(GRADES.default)
	for _, x in state.hidden or {} do x.LocalTransparencyModifier = 0 end
	state = {}
end

function D.loadShots()
	local shots = require(script.Parent.Shots)(D)
	assert(D.END > 0 and #shots > 0, "Add your episode's Timing and Shots before previewing")
	assert(shots[1].t == 0, "The first shot must start at zero")
	for i, shot in shots do
		assert(shot.t < D.END and (i == 1 or shot.t > shots[i-1].t), "Invalid shot boundary: " .. i)
		assert(shot.cam and shot.cam.from and shot.cam.look, "Camera missing in shot " .. i)
		for name, actor in shot.actors or {} do
			assert(script.Parent.Backstage.Cast:FindFirstChild(name), "Missing cast member: " .. name)
			assert(P[actor.pose or "stand"], "Unknown pose: " .. tostring(actor.pose))
		end
	end
	return shots
end

function D.shotIndex(t)
	local idx = 1
	for i, s in D.shots do if t >= s.t then idx = i end end
	return idx
end

local function placeProps(s, roots, lt, dur)
	local used = {}
	for _, pr in s.props or {} do
		local list = pool[pr.kind]
		used[pr.kind] = (used[pr.kind] or 0) + 1
		local q = list and list[used[pr.kind]]
		if q then
			local cf
			if pr.actor and roots[pr.actor] then
				local torso, rarm = rigCF(A[pr.actor], roots[pr.actor])
				local sc = A[pr.actor].scale
				if pr.where == "back" then cf = torso * CFrame.new(0, 0.1 * sc, 0.85 * sc)
				elseif pr.where == "chest" then cf = torso * CFrame.new(0, (pr.dy or -0.2) * sc, (pr.dz or -1.0) * sc) * CFrame.Angles(math.rad(pr.tiltX or 0), math.rad(pr.rot or 0), 0)
				elseif pr.where == "cradle" then   -- a baby lying in both arms (pose cradle / sit_cradle / hug_baby): along X, face out
					cf = torso * CFrame.new((pr.dx or 0) * sc, (pr.dy or -0.55) * sc, (pr.dz or -0.95) * sc) * CFrame.Angles(math.rad(pr.tiltX or 0), math.rad(pr.rot or 0), math.rad(pr.roll or 0))
				elseif pr.where == "up" then cf = torso * CFrame.new(1.7 * sc, 3.2 * sc, -1.3 * sc) * CFrame.Angles(math.rad(-90), math.pi / 2, 0)   -- raised next to the head (pose "sit_cheer"), text facing out   -- held in front of the chest, text facing out
				elseif pr.where == "overhead" then cf = torso * CFrame.new(0, 7.0 * sc, 0)
				elseif pr.where == "hand_up" then   -- upright, its base resting on the right hand of a raised arm
					cf = CFrame.new((rarm * CFrame.new(0, -1.05 * sc, 0)).Position) * torso.Rotation * CFrame.new(0, 0.15 * sc, 0)
				elseif pr.where == "mouth" then   -- standing on the right hand, tilted 25° toward the face: with pose "sip" the straw meets the mouth
					local hand = (rarm * CFrame.new(0, -1.0 * sc, 0)).Position
					cf = CFrame.new(hand) * torso.Rotation * CFrame.Angles(math.rad(25), 0, 0) * CFrame.new(0, 0.395 * sc, 0)
				elseif pr.where == "high" then cf = torso * CFrame.new(0, 2.25 * sc, -0.2 * sc)   -- trophy base in both hands above the head (pose "hold_high"), cup above
				elseif pr.where == "face" then
					local mt = A[pr.actor].mot
					local head = torso * mt.neck.C0 * mt.neck.C1:Inverse()
					cf = head * CFrame.new((pr.dx or 0) * sc, (pr.dy or 0.1) * sc, (pr.dz or -0.6) * sc) * CFrame.Angles(math.rad(pr.tiltX or 0), math.rad(pr.rot or 0), math.rad(pr.roll or 0))
				elseif pr.where == "hang" then
					local hand = (rarm * CFrame.new(0, -1.0 * sc, 0)).Position
					local _, ry = torso:ToOrientation()
					cf = CFrame.new(hand) * CFrame.Angles(0, ry + math.pi / 2, 0) * CFrame.new(0, -0.62, 0)
				else cf = rarm * CFrame.new(0, -1.1 * sc, -0.35 * sc) * CFrame.Angles(math.rad(pr.tilt or -90), 0, 0) end
			elseif pr.at then

				local mt = math.clamp(lt - (pr.delay or 0), 0, pr.dur or dur)
				local k0 = mt / (pr.dur or dur)
				local k = pr.ease == "linear" and k0 or (pr.ease == "out" and easeOut(k0) or smooth(k0))
				local p = v3(pr.at); if pr.to then p = p:Lerp(v3(pr.to), k) end   -- pr.dur: the move ends before the shot does
				if pr.arc then p += Vector3.new(0, pr.arc * 4 * k0 * (1 - k0), 0) end
				local sw = pr.sway and math.sin(TAU * 0.9 * lt) or 0   -- pr.sway: side-to-side float (handkerchief)
				if pr.sway then p += Vector3.new(sw * pr.sway, 0, 0) end
				cf = CFrame.new(p) * CFrame.Angles(0, math.rad((pr.rot or 0) + (pr.spin or 0) * lt), pr.cylUp and math.rad(90) or 0)   -- spin: deg per shot-second
					* CFrame.Angles(0, 0, sw * 0.45) * CFrame.Angles(math.rad((pr.tiltX or 0) + (pr.tumble or 0) * mt), 0, 0)
				if pr.billboard then cf = CFrame.lookAt(p, v3(s.cam.from)) end
			end
			if (pr.show and lt < pr.show) or (pr.hideAt and lt >= pr.hideAt) then cf = nil end
			if q:IsA("Model") then
				if q:GetPivot() ~= (cf or HIDE) then q:PivotTo(cf or HIDE) end

				for _, c in q:GetDescendants() do
					if c:IsA("BasePart") then
						local want, orig = pr.paint and pr.paint[c.Name], c:GetAttribute("Col0")
						if want then
							if not orig then c:SetAttribute("Col0", c.Color) end
							c.Color = Color3.fromHex(want)
						elseif orig and c.Color ~= orig then c.Color = orig end
					end
				end
				local e = q:FindFirstChildWhichIsA("ParticleEmitter", true)
				if e then e.Rate = (cf and pr.rate and lt >= (pr.from or 0) and lt < (pr.till or 1e9)) and pr.rate or 0 end
			else
			q.CFrame = cf or HIDE
			for _, c in q:GetChildren() do if c:IsA("BasePart") then c.CFrame = q.CFrame * (c:GetAttribute("Off") or CFrame.new()) end end
			end
		end
	end
	for kind, list in pool do
		for i, q in list do
			if i > (used[kind] or 0) then
				if q:IsA("Model") then
					if q:GetPivot() ~= HIDE then q:PivotTo(HIDE) end
					local e = q:FindFirstChildWhichIsA("ParticleEmitter", true); if e then e.Rate = 0 end
				elseif q.CFrame ~= HIDE then
					q.CFrame = HIDE
					for _, c in q:GetChildren() do if c:IsA("BasePart") then c.CFrame = HIDE end end
				end
			end
		end
	end
end

function D.apply(t)
	if not D.ready then D.setup() end
	if not D.shots then D.shots = D.loadShots() end
	local idx = D.shotIndex(t)
	local s = D.shots[idx]
	local tEnd = D.shots[idx + 1] and D.shots[idx + 1].t or D.END
	local start = math.max(s.t, 0)
	local dur, lt = math.max(tEnd - start, 0.1), t - start
	local L = assert(SETS[s.set or "default"], "Unknown lighting set")
	if Lighting.ClockTime ~= L.clock then Lighting.ClockTime = L.clock end
	if Lighting.Brightness ~= L.bright then Lighting.Brightness = L.bright end
	Lighting.ExposureCompensation = L.exposure or 0
	Lighting.Ambient = Color3.fromHex(L.amb or "#0B0F22")
	Lighting.OutdoorAmbient = Color3.fromHex(L.out or "#141A36")
	if state.lights ~= idx then
		state.lights = idx
		for path, on in s.lights or {} do setLight(path, on) end
		-- parts hidden in this shot ("Path.To.Part" or "Path.To.Parent/ChildName" = every child with that name)
		for _, x in state.hidden or {} do x.LocalTransparencyModifier = 0 end
		state.hidden = {}
		for _, path in s.hide or {} do
			local pth, nm = path:match("^(.-)/(.+)$"); pth = pth or path
			local p = workspace
			for name in pth:gmatch("[^%.]+") do p = p and p:FindFirstChild(name) end
			if p then
				for _, x in (nm and p:GetChildren() or (p:IsA("BasePart") and {p} or p:GetDescendants())) do   -- a model: all its parts
					if x:IsA("BasePart") and (not nm or x.Name == nm) then x.LocalTransparencyModifier = 1; table.insert(state.hidden, x) end
				end
			end
		end
	end
	applyGrade(GRADES[L.grade or "default"])
	local roots = {}
	for name, a in A do
		local o = s.actors and s.actors[name]
		if o then roots[name] = placeActor(a, o, lt, dur, t)
		elseif not a.hidden then
			a.m:PivotTo(HIDE); if a.mouth then a.mouth.CFrame = HIDE end
			a.hidden = true
		end
	end
	placeProps(s, roots, lt, dur)
	local camPos = camApply(s.cam, lt, dur, t)   -- (applied again at the end)
	local used = 0
	for _, b in s.bubbles or {} do
		if lt >= (b.delay or 0) then
			used += 1
			local q = bubbles[used]
			if q then
				local p
				if b.actor and roots[b.actor] then p = roots[b.actor].Position + Vector3.new(b.dx or 0.9, (b.dy or 3.0) * A[b.actor].scale, b.dz or 0)
				else p = v3(b.at) end
				-- depth bias: 1.2 studs toward the lens, shrunk to match (same place and size on screen),
				-- so the bubble is drawn in front of the sparkles (they sit 0.6 studs toward the lens)
				local toP = p - camPos
				local kd = math.max(toP.Magnitude - 1.2, toP.Magnitude * 0.5) / toP.Magnitude
				p = camPos + toP * kd
				local pop = 0.6 + 0.4 * easeOut((lt - (b.delay or 0)) / 0.18)
				q.CFrame = CFrame.new(p)
				local w = (b.w or 3.2) * kd
				local bw, bh = w * pop, w * 0.56 * pop
				local R = q.G.R
				if D.ROTATE then
					q.G.Size = UDim2.fromScale(bh, bw)
					R.Size = UDim2.fromScale(bw / bh, bh / bw); R.Rotation = 90
				else
					q.G.Size = UDim2.fromScale(bw, bh)
					R.Size = UDim2.fromScale(1, 1); R.Rotation = 0
				end
				local txt = b.text or ""
				for _, e in b.seq or {} do if lt >= e[1] then txt = e[2] end end
				if R.Frame.L.Text ~= txt then R.Frame.L.Text = txt end
			end
		end
	end
	for i = used + 1, #bubbles do if bubbles[i].CFrame ~= HIDE then bubbles[i].CFrame = HIDE end end
	-- sparkles: {actor | at, n, r = ring radius, dy = height above the root (x scale), h = vertical spread, rise, size, spin, hz}
	local si = 0
	for _, g in s.sparkles or {} do
		local c
		if g.actor and roots[g.actor] then c = roots[g.actor].Position + Vector3.new(0, (g.dy or 1.6) * A[g.actor].scale, 0)
		elseif g.at then c = v3(g.at) end
		if c and g.drift then c += v3(g.drift) * math.max(lt - (g.delay or 0), 0) end
		if c and lt >= (g.delay or 0) then
			for i = 1, g.n or 8 do
				si += 1
				local q = sparks[si]
				if q then
					local a = i * 2.39996 + (g.spin or 0.5) * t
					local rise = (g.rise or 0) * ((lt * 0.6 + i * 0.37) % 1.6)
					if g.flat then   -- ring around the vertical axis (crosses the face from the front)
						local r = (g.r or 1.6) * (0.55 + 0.45 * math.abs(math.sin(i * 1.7)))
						q.CFrame = CFrame.new(c + Vector3.new(math.cos(a) * r, (g.h or 1.4) * math.sin(i * 3.1) + rise, math.sin(a) * r))
					else   -- default: a halo in the camera plane around the head, a little toward the lens, never over the face
						local fwd = (v3(s.cam.look) - v3(s.cam.from)).Unit
						local rt = fwd:Cross(Vector3.yAxis).Unit
						local upv = rt:Cross(fwd).Unit
						local r = (g.r or 1.6) * (0.7 + 0.3 * math.abs(math.sin(i * 1.7)))
						q.CFrame = CFrame.new(c + rt * math.cos(a) * r + upv * (math.sin(a) * r * 1.15 + rise) - fwd * 0.6)
					end
					local sz = (g.size or 0.7) * (0.35 + 0.65 * math.abs(math.sin(TAU * (g.hz or 1.3) * t + i * 1.9)))
					q.G.Size = UDim2.fromScale(sz, sz)
				end
			end
		end
	end
	for i = si + 1, #sparks do if sparks[i].CFrame ~= HIDE then sparks[i].CFrame = HIDE end end
	if s.fx then s.fx(lt, t, dur) end
	local pos, look, fov = camApply(s.cam, lt, dur, t)
	-- effects of the shot (VFX module): last, they follow the posed actors and the final camera
	if D.VFX then pos, look, fov = D.VFX.apply(D, s, {lt = lt, t = t, dur = dur, idx = idx, roots = roots, A = A, pos = pos, look = look, fov = fov}) end
	return idx, pos, look, fov
end

-- ===== realtime playback with a per-shot light warm-up (lead black, white flash at -1.0 s)
local HttpService = game:GetService("HttpService")
function D.plan(hold, first, last, speed, longHold)
	speed = speed or 1; longHold = longHold or hold
	if not D.shots then D.shots = D.loadShots() end
	assert(first >= 1 and last >= first and last <= #D.shots and speed > 0 and hold >= 0 and longHold >= 0, "Invalid take range, speed or hold")
	local segs, rec = {}, 0
	for i = first, last do
		local s0 = math.max(D.shots[i].t, 0)
		local s1 = D.shots[i + 1] and D.shots[i + 1].t or D.END
		local h = (i > first and D.shots[i].set ~= D.shots[i - 1].set) and longHold or hold
		table.insert(segs, {shot = i, rec = rec, hold = h, film0 = s0, dur = s1 - s0})
		rec += h + (s1 - s0) / speed
	end
	return segs, rec
end
function D.play(lead, opts)
	opts = opts or {}
	assert(not D.playing, "Playback is already running")
	-- keepStage: film the actors already on stage, their textures loaded by D.preload / D.warm (a rebuild reloads faces and clothes on camera)
	if not (opts.keepStage and D.ready and D.shots and workspace:FindFirstChild("FaciCinematicStage")) then D.shots = D.loadShots(); D.setup() end
	local hold = opts.hold or 0
	local speed = opts.speed or 1
	local segs, total = D.plan(hold, opts.first or 1, opts.last or #D.shots, speed, opts.longHold)
	D.ROTATE = opts.rotate or false
	lead = lead or 3
	local slate = Instance.new("Part"); slate.Name = "Slate"; slate.Anchored = true; slate.CanCollide = false; slate.CastShadow = false
	slate.Size = Vector3.new(40, 40, 0.1); slate.Color = Color3.new(0, 0, 0); slate.Material = Enum.Material.SmoothPlastic
	slate.Parent = workspace
	local t0 = os.clock() + lead
	D.playing, D.done = true, false
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local r = os.clock() - t0
		local film = segs[1].film0
		if r >= 0 then
			for _, sg in segs do
				if r < sg.rec + sg.hold + sg.dur / speed then film = sg.film0 + math.max(r - sg.rec - sg.hold, 0) * speed; break end
				film = sg.film0 + sg.dur - 0.002   -- after the last shot, never the next shot's first frame
			end
		end
		D.apply(math.min(film, D.END))
		if r < 0 then
			local white = r > -1.0 and r < -0.7   -- 0.3 s: Studio can drop ~0.5 s of frames when play starts
			applyGrade(GRADES.default)   -- the slate fills the frame: a tinted first shot must not colour the sync flash
			slate.Color = white and Color3.new(1, 1, 1) or Color3.new(0, 0, 0)
			slate.Material = white and Enum.Material.Neon or Enum.Material.SmoothPlastic
			slate.CFrame = workspace.CurrentCamera.CFrame * CFrame.new(0, 0, -0.6)
		elseif slate.Parent then
			slate.Parent = nil
		end
		if r > total + 0.5 or not D.playing then conn:Disconnect(); slate:Destroy(); D.done = true; D.playing = false; D.ROTATE = false end
	end)
	return HttpService:JSONEncode({lead = lead, hold = hold, speed = speed, rotate = D.ROTATE, total = total, segs = segs})
end
function D.takes(hold, maxRec, speed, longHold)
	if not D.shots then D.shots = D.loadShots() end
	local res, first = {}, 1
	while first <= #D.shots do
		local last = first
		while last + 1 <= #D.shots and select(2, D.plan(hold, first, last + 1, speed, longHold)) <= maxRec do last += 1 end
		local _, rec = D.plan(hold, first, last, speed, longHold)
		table.insert(res, {first = first, last = last, rec = rec})
		first = last + 1
	end
	return res
end
function D.stop() D.playing = false end

-- Before the takes, on the client: load every texture and SurfaceGui text, then show each shot once.
-- Textures that arrive during a take ruin it (grey actors, white hair, blank signs on the first frame).
function D.preload()
	D.setup(); D.shots = D.loadShots()
	local list = {workspace, script.Parent}
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
	for _, s in D.shots do
		D.apply(math.max(s.t, 0) + 0.05); task.wait(0.15)
		D.apply(math.max(s.t, 0) + 0.3); task.wait(0.1)
	end
	return #D.shots
end
-- Right before a take: show the start, middle and end of shots first..last twice, so they are drawn at least once.
function D.warm(first, last)
	if not (D.ready and D.shots) then D.preload() end
	for _ = 1, 2 do
		for i = first, last do
			local t0 = math.max(D.shots[i].t, 0)
			local t1 = D.shots[i + 1] and D.shots[i + 1].t or D.END
			D.apply(t0 + 0.02); task.wait(0.25)
			D.apply((t0 + t1) / 2); task.wait(0.25)
			D.apply(t1 - 0.02); task.wait(0.2)
		end
	end
	return "warm " .. first .. "-" .. last
end

-- the effects library sits next to this Director; a place made before it existed simply runs without effects
local vfx = script.Parent:FindFirstChild("VFX")
if vfx then D.VFX = require(vfx) end

return D
