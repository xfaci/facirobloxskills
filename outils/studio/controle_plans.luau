-- Contrôle automatique des plans, en Edit : tête hors du cadre 9:16, visage caché (par le décor, un autre
-- acteur ou son propre bras), caméra dans un objet, corps dans le décor ou dans un autre acteur.
-- Colle ce fichier dans execute_luau, puis :
--   return _G.FACI_PREP()                     -- copie Cinematic et pose la scène, renvoie le nombre de plans
--   return _G.FACI_CHECK(1, 20)               -- plans 1 à 20, à 15 % et 85 % de chaque plan, et au milieu si la caméra bouge
--   return _G.FACI_CHECK(1, 20, {0.1, 0.5, 0.9})  -- plus fin, pour les gestes qui se croisent
--   return _G.FACI_CAMERA()                   -- mesure les mouvements de caméra : part de plans qui bougent, plans fixes
--                                                d'affilée, cadrages répétés, réglages inconnus
--   _G.FACI_D.apply(t)                        -- pose l'instant t (en secondes) pour une capture : le cadre 9:16
--                                                est la bande verticale centrale du viewport, large de 9/16 de sa hauteur
--   return _G.FACI_JOUE(4, 6)                 -- joue les plans 4 à 6 à vitesse réelle, pour que le créateur les regarde dans Studio
--   return _G.FACI_ESSAI({cam = …, actors = …, vfx = …}, 2)  -- joue 2 s d'un plan libre, avant d'avoir écrit Shots : essai d'effet ou de lumière
--   return _G.FACI_CLEAN()                    -- range tout : à lancer avant de sauvegarder la place
-- Le contrôle ne remplace pas la planche début, milieu, fin de chaque plan : il trouve vite les erreurs grossières.
local RS = game:GetService("ReplicatedStorage")
local STAGE = "FaciCinematicStage"

local function charge()
	if _G.FACI_D and _G.FACI_D.reset then pcall(_G.FACI_D.reset) end   -- la lumière, les lampes et les fenêtres de la place, avant que la nouvelle copie les lise
	if _G.FACI_D and _G.FACI_D.free then pcall(_G.FACI_D.free) end   -- les bouches peintes en mémoire par la copie précédente
	local old = RS:FindFirstChild("FaciPreview"); if old then old:Destroy() end
	local f = RS.Cinematic:Clone(); f.Name = "FaciPreview"; f.Parent = RS   -- une copie : require ne garde pas l'ancienne version
	local D = require(f.Director)
	D.ROTATE = false   -- caméra droite : les captures se lisent sans les tourner
	D.setup()
	_G.FACI_D = D
	return D
end
local function joue(D, t0, t1)
	local debut = os.clock()
	repeat
		local t = t0 + os.clock() - debut
		D.apply(math.min(t, t1 - 0.01)); task.wait()
	until t >= t1
end

_G.FACI_PREP = function()
	local D = charge()
	D.shots = D.loadShots()
	return #D.shots
end

_G.FACI_JOUE = function(a, b)
	local D = assert(_G.FACI_D, "Lance d'abord _G.FACI_PREP()")
	a = math.clamp(a or 1, 1, #D.shots); b = math.clamp(b or a, a, #D.shots)
	local fin = D.shots[b + 1]
	joue(D, math.max(D.shots[a].t, 0), fin and fin.t or D.END)
	return "plans " .. a .. " à " .. b .. " joués"
end

_G.FACI_ESSAI = function(plan, duree)
	local D = charge()
	plan.t = 0
	D.shots, D.END = {plan}, duree or 2
	joue(D, 0, D.END)
	return "essai joué : " .. D.END .. " s"
end

_G.FACI_CLEAN = function()
	local D = _G.FACI_D
	if D and D.reset then pcall(D.reset) end
	if D and D.free then pcall(D.free) end
	local st = workspace:FindFirstChild(STAGE); if st then st:Destroy() end
	local p = RS:FindFirstChild("FaciPreview"); if p then p:Destroy() end
	_G.FACI_D = nil
	return "rangé"
end

local BODY = {"Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg"}
local SEAT = {"seat", "chair", "bench", "stool", "sofa", "couch", "crate", "bed", "desk"}
local function seatLike(n)
	n = n:lower()
	for _, w in SEAT do if n:find(w) then return true end end
	return false
end
local function visible(p) return p.Transparency < 0.8 and p.LocalTransparencyModifier < 0.5 end

-- Les instants à regarder dans un plan : le milieu aussi si la caméra bouge, jamais pendant un filé.
local function instants(c, dur, fracs)
	local bouge = c.to or c.lookTo or c.orbit or c.dolly or c.follow or c.track
	local r = {}
	for _, fr in fracs or (bouge and {0.15, 0.5, 0.85} or {0.15, 0.85}) do
		local x = fr * dur
		if c.whip then x = math.max(x, math.min(0.2, dur * 0.6)) end
		if c.whipOut then x = math.min(x, math.max(dur - 0.14, dur * 0.4)) end
		table.insert(r, x)
	end
	return r
end

local function angle(u, v) return math.deg(math.acos(math.clamp(u.Unit:Dot(v.Unit), -1, 1))) end

-- Mesure chaque plan sans la dérive de la caméra à l'épaule : ce qui compte est ce qu'on voit bouger, pas ce qui est écrit.
_G.FACI_CAMERA = function(a, b)
	local D = assert(_G.FACI_D, "Lance d'abord _G.FACI_PREP()")
	local cam = workspace.CurrentCamera
	a, b = math.max(a or 1, 1), math.min(b or #D.shots, #D.shots)
	local res, bougent, fixes, avant = {}, 0, 0, nil
	D.HANDHELD = 0
	for k = a, b do
		local s, nx = D.shots[k], D.shots[k + 1]
		local t0, t1 = math.max(s.t, 0), nx and nx.t or D.END
		local c, notes = s.cam, {}
		for champ in c do if not D.CAM_FIELDS[champ] then table.insert(notes, "réglage inconnu « " .. champ .. " », sans effet") end end
		local function vue(t)
			local _, _, look = D.apply(t)
			local cf = cam.CFrame
			local _, _, z = cf:ToOrientation()
			return {cf = cf, d = (look - cf.Position).Magnitude, fov = cam.FieldOfView, z = math.deg(z)}
		end
		local vues = {}
		for i, x in {0.01, (t1 - t0) / 2, t1 - t0 - 0.01} do vues[i] = vue(t0 + x) end
		local v1 = vues[1]
		local trajet, pano, zoom, roulis = 0, 0, 0, 0
		for i = 2, 3 do
			local v = vues[i]
			trajet = math.max(trajet, (v.cf.Position - v1.cf.Position).Magnitude / v1.d * 100)
			pano = math.max(pano, angle(v.cf.LookVector, v1.cf.LookVector))
			zoom = math.max(zoom, math.abs(v.fov / v1.fov - 1) * 100)
			roulis = math.max(roulis, math.abs(v.z - v1.z))
		end
		local accent = false
		for _, e in s.vfx or {} do if e.kind == "shake" or e.kind == "punch" then accent = true end end
		local vif = trajet >= 5 or pano >= 3 or zoom >= 5 or roulis >= 3 or accent
		if vif then bougent += 1; fixes = 0 else fixes += 1 end
		if fixes == 3 then table.insert(notes, "troisième plan fixe d'affilée") elseif fixes > 3 then table.insert(notes, "toujours fixe") end
		for _, champ in {"to", "lookTo", "fovTo", "dolly", "orbit", "follow", "track"} do
			if c[champ] and not vif then table.insert(notes, "« " .. champ .. " » demandé, mais le cadre ne bouge presque pas"); break end
		end
		if avant and (v1.cf.Position - avant.cf.Position).Magnitude / v1.d < 0.15 and angle(v1.cf.LookVector, avant.cf.LookVector) < 10
			and math.abs(v1.fov / avant.fov - 1) < 0.12 then
			table.insert(notes, "même cadrage que la fin du plan précédent")
		end
		avant = vues[3]
		if #notes > 0 then table.insert(res, string.format("#%d (t=%.2f) : %s", k, s.t, table.concat(notes, " ; "))) end
		if k % 10 == 0 then task.wait() end
	end
	D.HANDHELD = 1
	local n = math.max(b - a + 1, 1)
	table.insert(res, 1, string.format("%d plans sur %d bougent (%d %%)", bougent, n, math.round(100 * bougent / n)))
	return table.concat(res, "\n")
end

_G.FACI_CHECK = function(a, b, fracs)
	local D = assert(_G.FACI_D, "Lance d'abord _G.FACI_PREP()")
	local cam = workspace.CurrentCamera
	local stage = workspace:FindFirstChild(STAGE)
	b = math.min(b or #D.shots, #D.shots)
	local skipFolders = {}
	for _, n in {"Bubbles", "Sparks", "Mouths", "Props"} do
		local f = stage:FindFirstChild(n); if f then table.insert(skipFolders, f) end
	end
	local res = {}
	for k = a, b do
		local s, nx = D.shots[k], D.shots[k + 1]
		local t0 = math.max(s.t, 0)
		local t1 = nx and nx.t or D.END
		local issues, seen = {}, {}
		local function add(x) if not seen[x] then seen[x] = true; table.insert(issues, x) end end
		for _, x in instants(s.cam, t1 - t0, fracs) do
			D.apply(t0 + x)
			local vp = cam.ViewportSize
			-- demi-largeur du cadre 9:16 dans le viewport : bande centrale droite, ou couchée si la caméra est tournée de 90°
			local half = D.ROTATE and vp.Y * 8 / 9 or vp.Y * 9 / 32
			local from = cam.CFrame.Position
			-- la caméra elle-même dans un objet ou un corps
			local near = OverlapParams.new(); near.FilterType = Enum.RaycastFilterType.Exclude
			near.FilterDescendantsInstances = skipFolders
			for _, h in workspace:GetPartBoundsInRadius(from, 0.4, near) do
				if visible(h) and not h:IsA("Terrain") then
					local who = h:FindFirstAncestorOfClass("Model")
					add("caméra dans " .. (who and who.Name .. "." or "") .. h.Name)
				end
			end
			for name, spec in s.actors or {} do
				local m = stage:FindFirstChild(name)
				if m and m:FindFirstChild("Head") then
					local hp = m.Head.Position
					local v, on = cam:WorldToViewportPoint(hp)
					local inside = on and v.Z > 0 and math.abs(v.X - vp.X / 2) < half * 0.94 and v.Y > vp.Y * 0.04 and v.Y < vp.Y * 0.96
					if not inside then
						add(name .. " : tête hors du cadre")
					else
						-- ce qui se trouve entre la caméra et le visage
						local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude
						local ex = {m}
						for _, f in skipFolders do table.insert(ex, f) end
						params.FilterDescendantsInstances = ex
						for _ = 1, 6 do
							local r = workspace:Raycast(from, hp - from, params)
							if not r then break end
							if not visible(r.Instance) then
								table.insert(ex, r.Instance); params.FilterDescendantsInstances = ex
							else
								local who = r.Instance:FindFirstAncestorOfClass("Model")
								add(name .. " : visage caché par " .. (who and who.Name .. "." or "") .. r.Instance.Name)
								break
							end
						end
						-- son propre bras devant le visage
						local arms = {}
						for _, n in {"Left Arm", "Right Arm"} do local p = m:FindFirstChild(n); if p then table.insert(arms, p) end end
						local only = RaycastParams.new(); only.FilterType = Enum.RaycastFilterType.Include
						only.FilterDescendantsInstances = arms
						local toFace = hp + (from - hp).Unit * 0.45   -- devant du visage
						if #arms > 0 and workspace:Raycast(from, toFace - from, only) then add(name .. " : bras devant le visage") end
					end
					-- corps dans le décor, un meuble ou un autre acteur
					local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Exclude
					local ex = {m}
					for _, f in skipFolders do table.insert(ex, f) end
					op.FilterDescendantsInstances = ex
					local seated = tostring(spec.pose or ""):find("sit") ~= nil
					for _, bn in BODY do
						local part = m:FindFirstChild(bn)
						if part then
							for _, h in workspace:GetPartsInPart(part, op) do
								if visible(h) and not h:IsA("Terrain") then
									local who = h:FindFirstAncestorOfClass("Model")
									local wn = who and who.Name or "?"
									local floorish = h.Position.Y + h.Size.Y / 2 < part.Position.Y - part.Size.Y / 2 + 0.12 and h.Size.Y < 3
									local seat = seated and (seatLike(h.Name) or seatLike(wn) or h.Position.Y + h.Size.Y / 2 < part.Position.Y + 0.3)
									local other = who and who.Parent == stage
									if not floorish and not seat and not (other and wn < name) then
										add(name .. " : " .. bn .. " dans " .. wn .. "." .. h.Name)
									end
								end
							end
						end
					end
				end
			end
		end
		if #issues > 0 then table.insert(res, string.format("#%d (t=%.2f) : %s", k, s.t, table.concat(issues, " ; "))) end
		task.wait()
	end
	return #res == 0 and "propre" or table.concat(res, "\n")
end
return "controle_plans chargé : _G.FACI_PREP(), _G.FACI_CHECK(premier, dernier), _G.FACI_CAMERA(), _G.FACI_CLEAN()"
