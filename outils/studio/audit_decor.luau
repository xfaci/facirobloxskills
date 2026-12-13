-- Audit d'un décor et de l'éclairage, en Edit, sans rien modifier.
-- Colle ce fichier dans execute_luau, puis :
--   return _G.FACI_AUDIT("Decors.Ruelle")   -- chemin du décor sous Workspace
--   return _G.FACI_AUDIT()                  -- éclairage et réglages de Config seulement
-- Il donne des chiffres et des alertes. Un décor peut passer l'audit et rester vide à l'image : relis-le aussi plan par plan.
-- Note les chiffres avant et après l'étape finition : ils disent ce qu'elle a vraiment ajouté.
local Lighting = game:GetService("Lighting")
local RS = game:GetService("ReplicatedStorage")

local function find(path)
	local p = workspace
	for name in string.gmatch(path, "[^%.]+") do p = p and p:FindFirstChild(name) end
	return p
end

local function lum(c) return 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B end

local SEUILS = {pieces = 80, uni = 0.7, couleurs = 8, lampe = 2, hauteur = 14, ambiant = 0.5, neon = 4}

_G.FACI_AUDIT = function(path)
	local root = nil
	if path then
		root = find(path)
		if not root then return "Introuvable sous Workspace : " .. path end
	end
	local lines, alerts = {}, {}
	local function say(s) table.insert(lines, s) end
	local function warn(s) table.insert(alerts, "! " .. s) end

	-- 1. Service Lighting
	local tech = "?"
	pcall(function() tech = Lighting.Technology.Name end)
	say(string.format("Lighting · Technology %s · ClockTime %.1f · Brightness %.2f · Ambient #%s · OutdoorAmbient #%s",
		tech, Lighting.ClockTime, Lighting.Brightness, Lighting.Ambient:ToHex(), Lighting.OutdoorAmbient:ToHex()))
	if tech == "?" then
		-- un script ne peut ni lire ni changer Technology : les places créées par le kit l'ont déjà en Future
		table.insert(alerts, "? Technology illisible par script : dans Explorer → Lighting → Properties, vérifie qu'il vaut Future (sinon les lampes ne font pas d'ombres). Le créateur le règle à la main.")
	elseif tech ~= "Future" then
		warn("Technology vaut " .. tech .. " : passe-le à Future dans les Properties de Lighting, sinon les lampes ne font pas d'ombres.")
	end
	local fx = {}
	for _, cls in {"Atmosphere", "BloomEffect", "ColorCorrectionEffect", "Sky"} do
		table.insert(fx, cls .. (Lighting:FindFirstChildOfClass(cls) and " oui" or " non"))
	end
	say("Effets · " .. table.concat(fx, " · ") .. " (le Director crée les trois premiers au tournage)")

	-- 2. Réglages de lumière de chaque lieu (Config.sets)
	local cin = RS:FindFirstChild("Cinematic")
	local ok, cfg = false, nil
	if cin and cin:FindFirstChild("Config") then ok, cfg = pcall(require, cin.Config) end
	if ok and type(cfg) == "table" and type(cfg.sets) == "table" then
		for name, s in cfg.sets do
			local amb = Color3.fromHex(s.amb or "#0B0F22")
			say(string.format("Set %s · clock %s · bright %s · amb %s (luminance %.2f) · grade %s",
				name, tostring(s.clock), tostring(s.bright), s.amb or "?", lum(amb), s.grade or "default"))
			if lum(amb) > SEUILS.ambiant then
				warn("Set " .. name .. " : ambiant très clair, l'image sera plate. Baisse-le et laisse les lampes du décor éclairer (intérieur : vers #34302E).")
			end
		end
	end

	-- 3. Le décor lui-même
	if root then
		local parts, nColors, plainArea, totalArea = 0, 0, 0, 0
		local mats, colors = {}, {}
		local lights, shadowed, tooBright, neonOpaque, texts, images = 0, 0, 0, 0, 0, 0
		local minY, maxY = math.huge, -math.huge
		local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
		for _, d in root:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 0.95 then
				parts += 1
				local s = d.Size
				local face = math.max(s.X * s.Y, s.Y * s.Z, s.X * s.Z)
				totalArea += face
				local m = d.Material
				mats[m.Name] = (mats[m.Name] or 0) + 1
				if m == Enum.Material.SmoothPlastic or m == Enum.Material.Plastic then plainArea += face end
				local key = d.Color:ToHex()
				if not colors[key] then colors[key] = true; nColors += 1 end
				if m == Enum.Material.Neon and d.Transparency < 0.3 and face > SEUILS.neon then neonOpaque += 1 end
				local p, r = d.Position, s.Magnitude / 2
				minY, maxY = math.min(minY, p.Y - s.Y / 2), math.max(maxY, p.Y + s.Y / 2)
				minX, maxX = math.min(minX, p.X - r), math.max(maxX, p.X + r)
				minZ, maxZ = math.min(minZ, p.Z - r), math.max(maxZ, p.Z + r)
			elseif d:IsA("Light") then
				lights += 1
				if d.Shadows then shadowed += 1 end
				if d.Brightness > SEUILS.lampe then tooBright += 1 end
			elseif d:IsA("TextLabel") or d:IsA("TextButton") then
				if d:FindFirstAncestorOfClass("SurfaceGui") or d:FindFirstAncestorOfClass("BillboardGui") then texts += 1 end
			elseif d:IsA("Decal") or d:IsA("Texture") or d:IsA("ImageLabel") then
				images += 1
			end
		end
		local list = {}
		for name, n in mats do table.insert(list, {name, n}) end
		table.sort(list, function(a, b) return a[2] > b[2] end)
		local top = {}
		for i = 1, math.min(6, #list) do table.insert(top, list[i][1] .. " " .. list[i][2]) end
		local share = totalArea > 0 and plainArea / totalArea or 0
		local height = parts > 0 and maxY - minY or 0
		say(string.format("Décor %s · %d pièces visibles · environ %.0f × %.0f × %.0f studs", path, parts,
			parts > 0 and maxX - minX or 0, height, parts > 0 and maxZ - minZ or 0))
		say(string.format("Matières · %s · %.0f %% de la surface en Plastic ou SmoothPlastic · %d couleurs", table.concat(top, ", "), share * 100, nColors))
		say(string.format("Lumières · %d sources dont %d avec ombres · %d écritures · %d images ou décals", lights, shadowed, texts, images))

		if parts < SEUILS.pieces then
			warn(string.format("Décor pauvre : %d pièces. Un petit coin bien habillé en compte déjà plus de 120 (gros meubles, objets moyens, petit désordre).", parts))
		end
		if share > SEUILS.uni then
			warn(string.format("%.0f %% de la surface en plastique uni : donne une matière aux grandes surfaces (Concrete, Brick, WoodPlanks, Metal, Fabric…).", share * 100))
		end
		if nColors < SEUILS.couleurs then
			warn(string.format("Seulement %d couleurs : varie les teintes d'un même mur (plinthe, bande, taches) et ajoute un accent.", nColors))
		end
		if lights == 0 then
			warn("Aucune lampe dans le décor : la lumière n'est qu'ambiante, les visages restent plats. Donne au lieu ses sources visibles (plafonnier, néon, fenêtre, lampadaire, écran) avec une PointLight, SpotLight ou SurfaceLight.")
		elseif shadowed == 0 then
			warn("Aucune lampe n'a d'ombres : active Shadows sur les deux ou trois sources principales.")
		end
		if tooBright > 0 then
			warn(string.format("%d lampes au-dessus de Brightness %d : risque de brûler les visages. Des plafonniers de gymnase à 1,5 brûlaient tout, 0,45 suffisait.", tooBright, SEUILS.lampe))
		end
		if neonOpaque > 0 then
			warn(string.format("%d grandes pièces en Neon opaque : elles risquent de virer au blanc et de déborder. Transparence vers 0,6–0,7, ou Bloom plus bas sur ces plans.", neonOpaque))
		end
		if texts == 0 then
			warn("Aucune écriture : une enseigne, une plaque, une affiche ou une étiquette lisible fait reconnaître le lieu en une seconde.")
		end
		if height < SEUILS.hauteur then
			warn(string.format("Le décor ne monte qu'à %.1f studs : si rien ne monte derrière lui, le cadre 9:16 montrera du vide au-dessus. Monte les murs, ajoute étages, câbles, enseignes ou plafond.", height))
		end
	end

	if #alerts == 0 then table.insert(alerts, "Aucune alerte. Relis le décor plan par plan.") end
	return table.concat(lines, "\n") .. "\n" .. table.concat(alerts, "\n")
end
return "audit_decor chargé : return _G.FACI_AUDIT(\"Chemin.Du.Decor\")"
