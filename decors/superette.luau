-- Décor de départ · Supérette de quartier · kit facirobloxskills
-- Colle ce fichier dans execute_luau, en Edit. Il (re)construit Workspace.Decors.Superette, applique la lumière
-- du lieu pour l'aperçu et renvoie un résumé avec les vues caméra en coordonnées absolues.
-- set = "indoor"   (Config.sets : clock 10, ambiant #34302E, grade indoor : tubes au plafond, rue de jour derrière la vitrine)
-- ORIGINE : sol, au centre du magasin. Vitrine et rue vers -z, frigos vers -x, caisse vers +x, réserve vers +z.
-- Mur amovible : hide = {"Decors.Superette.MurFond"} pour reculer la caméra au fond du magasin.
-- VUES (relatives à ORIGINE) : large depuis le fond, moyen à la caisse (client vers {8.5, 0, -6}), gros plan dans un rayon (acteur vers {-5, 0, -2}).
-- À adapter à l'univers : TEXTES (enseigne, rayons, menu), couleurs de marque (COULEURS), produits signature.
local ORIGINE = CFrame.new(0, 0, 400)
local NOM = "Superette"
local SET = "indoor"
local TEXTES = {enseigne = "MART 24", boissons = "COLD DRINKS", rayons = {"SNACKS", "NOODLES", "DAILY"}, menu = "HOT FOOD · COFFEE", merci = "THANK YOU!", reserve = "STAFF ONLY", promo = "2 FOR 1"}
local COULEURS = {marque = Color3.fromRGB(0, 150, 110), accent = Color3.fromRGB(255, 120, 30), mur = Color3.fromRGB(236, 236, 230)}
local VUES = {
	large = {from = Vector3.new(13, 10, 12), look = Vector3.new(-6, 4, -12)},
	moyen = {from = Vector3.new(7.2, 5.2, 1), look = Vector3.new(10.5, 4.5, -6)},
	gros_plan = {from = Vector3.new(-5, 4.6, 4), look = Vector3.new(-5, 4.4, -2)},
}

-- ===== outils communs aux décors du kit
local M = Enum.Material
local root = Instance.new("Model"); root.Name = NOM
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function group(name, parent) local m = Instance.new("Model"); m.Name = name; m.Parent = parent or root; return m end
local function part(name, size, cf, color, mat, parent, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Size = size; p.CFrame = ORIGINE * cf; p.Color = color; p.Material = mat or M.SmoothPlastic
	p.Anchored = true; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent or root
	return p
end
local function text(p, face, txt, color, opts)
	opts = opts or {}
	local g = Instance.new("SurfaceGui"); g.Face = face; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 80; g.LightInfluence = opts.glow and 0 or 1; g.Brightness = opts.glow and 2 or 1; g.Parent = p
	local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = opts.bg and 0 or 1
	if opts.bg then l.BackgroundColor3 = opts.bg end
	l.Text = txt; l.TextColor3 = color; l.TextScaled = true; l.Font = opts.font or Enum.Font.GothamBlack; l.Parent = g
	return g
end
local function light(kind, p, props) local l = Instance.new(kind); for k, v in props do l[k] = v end; l.Parent = p; return l end
local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball
local function ang(x, y, z) return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0)) end
local seed = Random.new(23)
local H = 16.5
local PRODUITS = {rgb(220, 50, 50), rgb(250, 200, 40), rgb(40, 110, 200), rgb(60, 170, 90), rgb(240, 240, 236), rgb(240, 130, 40), rgb(150, 70, 160), rgb(40, 40, 44)}
local function produit() return PRODUITS[seed:NextInteger(1, #PRODUITS)] end

-- ===== sol, plafond, tubes
local sol = group("Sol")
part("Carrelage", Vector3.new(32, 1, 28), CFrame.new(0, -0.5, 0), rgb(226, 226, 220), M.CeramicTiles, sol)
part("Tapis", Vector3.new(5, 0.06, 3), CFrame.new(-10, 0.03, -12), rgb(40, 44, 50), M.Fabric, sol)
part("BandeSol", Vector3.new(32, 0.04, 0.6), CFrame.new(0, 0.02, -10), COULEURS.marque, M.SmoothPlastic, sol)
local plafond = group("Plafond")
part("Dalle", Vector3.new(32, 1, 28), CFrame.new(0, H + 0.5, 0), rgb(240, 240, 236), M.Plaster, plafond)
for _, x in {-11, -5, 1, 7, 13} do
	part("Rail", Vector3.new(0.9, 0.2, 24), CFrame.new(x, H - 0.1, 0), rgb(230, 230, 228), M.Metal, plafond)
	local tube = part("Tube", Vector3.new(0.4, 0.18, 23.6), CFrame.new(x, H - 0.3, 0), rgb(236, 246, 255), M.Neon, plafond)
	tube.Transparency = 0.25
	for _, z in {-6, 6} do
		local p = part("Source", Vector3.new(0.2, 0.2, 0.2), CFrame.new(x, H - 0.6, z), rgb(0, 0, 0), M.SmoothPlastic, plafond)
		p.Transparency = 1
		light("PointLight", p, {Brightness = 0.45, Range = 18, Color = rgb(236, 244, 255), Shadows = true})
	end
end
part("Camera", Vector3.new(0.9, 0.9, 0.9), CFrame.new(14.5, H - 0.6, -12.5), rgb(30, 30, 34), M.Glass, plafond, BALL)
part("Miroir", Vector3.new(0.3, 2.4, 2.4), CFrame.new(-15.5, H - 3, 13.5) * ang(0, 45, 0), rgb(200, 210, 220), M.Glass, plafond, CYL).Reflectance = 0.5
for i, nom in TEXTES.rayons do
	local x = ({-8, -2, 4})[i]
	local pancarte = part("Pancarte", Vector3.new(0.2, 1.4, 5), CFrame.new(x, H - 3.2, 2), COULEURS.marque, M.SmoothPlastic, plafond)
	for _, f in {Enum.NormalId.Left, Enum.NormalId.Right} do text(pancarte, f, nom, rgb(255, 255, 255)) end
	for _, dz in {-2, 2} do part("Fil", Vector3.new(0.04, 2.4, 0.04), CFrame.new(x, H - 1.3, 2 + dz), rgb(60, 60, 60), M.Metal, plafond) end
end

-- ===== vitrine (-z) et la rue
local av = group("Vitrine")
part("Soubassement", Vector3.new(32, 1.2, 0.8), CFrame.new(0, 0.6, -14), rgb(60, 64, 70), M.Metal, av)
part("Bandeau", Vector3.new(32, H - 11, 1), CFrame.new(0, 11 + (H - 11) / 2, -14.1), COULEURS.mur, M.Plaster, av)
part("BandeMarque", Vector3.new(32, 0.8, 0.2), CFrame.new(0, 11.6, -13.55), COULEURS.marque, M.SmoothPlastic, av)
part("BandeAccent", Vector3.new(32, 0.3, 0.22), CFrame.new(0, 11.05, -13.55), COULEURS.accent, M.SmoothPlastic, av)
for x = -16, 16, 4 do part("Montant", Vector3.new(0.35, 10, 0.5), CFrame.new(x, 6, -14), rgb(60, 64, 70), M.Metal, av) end
local verre = part("Vitre", Vector3.new(32, 9.8, 0.1), CFrame.new(0, 6.1, -14.1), rgb(220, 236, 245), M.Glass, av)
verre.Transparency = 0.82; verre.CastShadow = false
local jour = part("Jour", Vector3.new(30, 9, 0.05), CFrame.new(0, 6.1, -13.9), rgb(0, 0, 0), M.SmoothPlastic, av)
jour.Transparency = 1; jour.CastShadow = false
light("SurfaceLight", jour, {Face = Enum.NormalId.Back, Brightness = 1.2, Range = 12, Angle = 110, Color = rgb(255, 248, 236), Shadows = true})
for _, dx in {-1, 1} do part("PorteVitree", Vector3.new(2, 9, 0.12), CFrame.new(-10 + dx * 1.1, 5.7, -13.75), rgb(210, 230, 240), M.Glass, av).Transparency = 0.7 end
local horaires = part("Horaires", Vector3.new(1.6, 1, 0.05), CFrame.new(-7.5, 6, -13.98), rgb(250, 250, 246), M.SmoothPlastic, av)
text(horaires, Enum.NormalId.Back, "OPEN 24H", rgb(30, 30, 30))
local promo = part("Affiche", Vector3.new(3, 4, 0.05), CFrame.new(6, 6.5, -13.98), COULEURS.accent, M.SmoothPlastic, av)
text(promo, Enum.NormalId.Back, TEXTES.promo, rgb(255, 255, 255))
part("ATM", Vector3.new(2.4, 6, 2), CFrame.new(-14, 3, -11.5), rgb(70, 74, 82), M.Metal, av)
part("EcranATM", Vector3.new(1.4, 1, 0.05), CFrame.new(-14, 4.4, -10.48) * ang(-10, 0, 0), rgb(120, 200, 255), M.Neon, av)
for k = 0, 3 do part("Panier", Vector3.new(2, 0.9, 1.4), CFrame.new(-6.5, 0.45 + k * 0.5, -12.4), rgb(210, 40, 40), M.Plastic, av) end
part("PanneauSol", Vector3.new(1.4, 2.2, 0.1), CFrame.new(-3, 1.1, -11.5) * ang(-12, 20, 0), rgb(255, 214, 0), M.Plastic, av)
local rue = group("Rue")
part("Trottoir", Vector3.new(120, 0.5, 8), CFrame.new(0, 0.25, -19), rgb(150, 148, 142), M.Pavement, rue)
part("Chaussee", Vector3.new(160, 1, 18), CFrame.new(0, -0.5, -32), rgb(52, 52, 56), M.Asphalt, rue)
for x = -60, 60, 12 do part("Marquage", Vector3.new(5, 0.05, 0.4), CFrame.new(x, 0.03, -32), rgb(240, 240, 230), M.SmoothPlastic, rue) end
part("TrottoirFace", Vector3.new(160, 0.5, 6), CFrame.new(0, 0.25, -44), rgb(150, 148, 142), M.Pavement, rue)
local enseigne = part("Enseigne", Vector3.new(14, 3, 0.4), CFrame.new(0, 13.8, -14.75), COULEURS.marque, M.SmoothPlastic, rue)
text(enseigne, Enum.NormalId.Front, TEXTES.enseigne, rgb(255, 255, 255), {glow = true})
for i = 0, 5 do
	local bx = -50 + i * 20
	local h = seed:NextNumber(24, 40)
	part("Immeuble", Vector3.new(18, h, 10), CFrame.new(bx, h / 2, -52), ({rgb(200, 180, 150), rgb(170, 176, 186), rgb(214, 200, 186), rgb(150, 120, 100)})[i % 4 + 1], M.Concrete, rue)
	part("Boutique", Vector3.new(14, 5, 0.2), CFrame.new(bx, 3, -46.95), rgb(80, 110, 130), M.Glass, rue)
	part("Store", Vector3.new(15, 0.3, 2.4), CFrame.new(bx, 6.2, -46) * ang(18, 0, 0), ({COULEURS.accent, rgb(60, 120, 180), rgb(200, 60, 60)})[i % 3 + 1], M.Fabric, rue)
	for y = 10, h - 4, 6 do for k = -1, 1 do part("Fenetre", Vector3.new(3, 3, 0.2), CFrame.new(bx + k * 5.5, y, -46.95), rgb(90, 120, 140), M.Glass, rue) end end
end
part("Lampadaire", Vector3.new(12, 0.4, 0.4), CFrame.new(6, 6, -22) * ang(0, 0, 90), rgb(60, 64, 70), M.Metal, rue, CYL)
part("Tete", Vector3.new(1.4, 0.4, 2.4), CFrame.new(6, 12, -23), rgb(60, 64, 70), M.Metal, rue)
local velo = group("Velo", rue)
for _, dx in {-1.3, 1.3} do part("Roue", Vector3.new(0.15, 2, 2), CFrame.new(-4 + dx, 1, -17) * ang(0, 90, 0), rgb(30, 30, 30), M.Rubber, velo, CYL) end
part("Cadre", Vector3.new(2.6, 0.15, 0.15), CFrame.new(-4, 1.6, -17), rgb(200, 40, 60), M.Metal, velo)
part("Selle", Vector3.new(0.8, 0.2, 0.4), CFrame.new(-4.6, 2.3, -17), rgb(30, 30, 30), M.Leather, velo)
part("Guidon", Vector3.new(0.15, 0.15, 1.4), CFrame.new(-2.9, 2.4, -17), rgb(60, 60, 60), M.Metal, velo)

-- ===== frigos à boissons (-x)
local fr = group("Frigos")
local fondFrigo = part("Bandeau", Vector3.new(1, 1.6, 26), CFrame.new(-15.3, 10.6, 0), COULEURS.marque, M.SmoothPlastic, fr)
text(fondFrigo, Enum.NormalId.Right, TEXTES.boissons, rgb(255, 255, 255), {glow = true})
part("MurG", Vector3.new(1, H, 28), CFrame.new(-16.5, H / 2, 0), COULEURS.mur, M.Plaster, fr)
for i = 0, 4 do
	local z = -9 + i * 4.4
	local u = group("Frigo" .. (i + 1), fr)
	part("Caisse", Vector3.new(2.2, 9.6, 4.2), CFrame.new(-15, 4.8, z), rgb(56, 60, 66), M.Metal, u)
	part("FondBlanc", Vector3.new(0.1, 8.4, 3.8), CFrame.new(-13.85, 4.9, z), rgb(240, 244, 248), M.SmoothPlastic, u)
	for _, dz in {-2.05, 2.05} do part("Joue", Vector3.new(1.1, 9.6, 0.15), CFrame.new(-13.35, 4.8, z + dz), rgb(56, 60, 66), M.Metal, u) end
	part("Socle", Vector3.new(1.1, 1, 4.2), CFrame.new(-13.35, 0.5, z), rgb(56, 60, 66), M.Metal, u)
	part("Chapeau", Vector3.new(1.1, 0.5, 4.2), CFrame.new(-13.35, 9.35, z), rgb(56, 60, 66), M.Metal, u)
	local p = part("Froid", Vector3.new(0.2, 0.2, 3.4), CFrame.new(-13.5, 9, z), rgb(220, 236, 255), M.Neon, u)
	light("PointLight", p, {Brightness = 0.6, Range = 7, Color = rgb(220, 236, 255), Shadows = false})
	for s = 0, 3 do
		local y = 1.4 + s * 2
		part("Clayette", Vector3.new(1.2, 0.08, 3.8), CFrame.new(-13.3, y, z), rgb(200, 200, 204), M.Metal, u)
		for b = 0, 4 do
			part("Bouteille", Vector3.new(1.1, 0.4, 0.4), CFrame.new(-13.1, y + 0.6, z - 1.5 + b * 0.75) * ang(0, 0, 90), produit(), M.Glass, u, CYL)
		end
	end
	local porte = part("Porte", Vector3.new(0.1, 8.8, 4), CFrame.new(-12.85, 4.9, z), rgb(220, 236, 245), M.Glass, u)
	porte.Transparency = 0.75; porte.CastShadow = false
	part("Poignee", Vector3.new(0.2, 2.4, 0.15), CFrame.new(-12.7, 5, z + 1.7), rgb(180, 180, 184), M.Metal, u)
end

-- ===== gondoles (3 rayons)
local rayons = group("Rayons")
for gi, x in {-8, -2, 4} do
	local g = group("Gondole" .. gi, rayons)
	part("Socle", Vector3.new(2.6, 0.6, 14), CFrame.new(x, 0.3, -1), rgb(60, 64, 70), M.Metal, g)
	part("Panneau", Vector3.new(0.2, 6.2, 14), CFrame.new(x, 3.6, -1), rgb(200, 202, 206), M.DiamondPlate, g)
	for _, side in {-1, 1} do
		for lv = 0, 2 do
			local y = 1.3 + lv * 1.7
			part("Tablette", Vector3.new(1.2, 0.1, 14), CFrame.new(x + side * 0.7, y, -1), rgb(220, 222, 226), M.Metal, g)
			part("Etiquettes", Vector3.new(0.05, 0.25, 14), CFrame.new(x + side * 1.32, y - 0.05, -1), rgb(255, 230, 90), M.SmoothPlastic, g)
			local z = -7.6
			while z < 5.6 do
				local w = seed:NextNumber(0.9, 1.8)
				local h = seed:NextNumber(0.7, 1.4)
				part("Produit", Vector3.new(1, h, w - 0.1), CFrame.new(x + side * 0.72, y + 0.05 + h / 2, z + w / 2), produit(), M.SmoothPlastic, g)
				z += w
			end
		end
	end
	local tete = part("TeteGondole", Vector3.new(2.6, 6.8, 0.3), CFrame.new(x, 3.4, -8.15), COULEURS.accent, M.SmoothPlastic, g)
	text(tete, Enum.NormalId.Front, TEXTES.promo, rgb(255, 255, 255))
	for k = 0, 2 do part("Pile", Vector3.new(0.9, 0.7, 0.9), CFrame.new(x - 0.8 + k * 0.8, 0.95, -9), produit(), M.Cardboard, g) end
end

-- ===== caisse (+x)
local ca = group("Caisse")
part("MurD", Vector3.new(1, H, 28), CFrame.new(16.5, H / 2, 0), COULEURS.mur, M.Plaster, ca)
part("Comptoir", Vector3.new(3, 3.6, 9), CFrame.new(11, 1.8, -5.5), rgb(120, 86, 56), M.WoodPlanks, ca)
part("Plan", Vector3.new(3.4, 0.2, 9.4), CFrame.new(11, 3.7, -5.5), rgb(210, 210, 206), M.Marble, ca)
part("FaceMarque", Vector3.new(0.1, 1, 9), CFrame.new(9.45, 2.6, -5.5), COULEURS.marque, M.SmoothPlastic, ca)
part("Caisse", Vector3.new(1.2, 0.8, 1.2), CFrame.new(11.4, 4.2, -7.5), rgb(40, 40, 44), M.Metal, ca)
local ecran = part("Ecran", Vector3.new(0.08, 0.9, 1.2), CFrame.new(10.75, 4.9, -7.5) * ang(0, 0, -15), rgb(140, 210, 255), M.Neon, ca)
ecran.Transparency = 0.2
part("Terminal", Vector3.new(0.4, 0.15, 0.6), CFrame.new(10.2, 3.9, -6.4) * ang(0, 0, 20), rgb(30, 30, 30), M.SmoothPlastic, ca)
local vitrine = part("Rotissoire", Vector3.new(1.6, 1.4, 2.4), CFrame.new(11, 4.5, -3), rgb(255, 210, 150), M.Glass, ca)
vitrine.Transparency = 0.5
local chaud = part("Chaleur", Vector3.new(1.2, 0.1, 2), CFrame.new(11, 5.1, -3), rgb(255, 150, 60), M.Neon, ca)
light("PointLight", chaud, {Brightness = 0.5, Range = 6, Color = rgb(255, 170, 90), Shadows = false})
for k = 0, 3 do part("Brochette", Vector3.new(1.4, 0.2, 0.2), CFrame.new(11, 4.1 + (k % 2) * 0.3, -3.8 + k * 0.5), rgb(170, 100, 50), M.SmoothPlastic, ca) end
part("Presentoir", Vector3.new(1.4, 1.6, 2), CFrame.new(9.2, 4.5, -9), rgb(220, 220, 224), M.Metal, ca)
for k = 0, 5 do part("Bonbon", Vector3.new(0.6, 0.35, 0.5), CFrame.new(8.9, 4.0 + (k % 3) * 0.5, -9.6 + math.floor(k / 3) * 1.1), produit(), M.SmoothPlastic, ca) end
-- mur arrière de caisse : étagère de petits produits, café, menu lumineux
part("Arriere", Vector3.new(1.2, 3.6, 12), CFrame.new(15.4, 1.8, -5), rgb(110, 80, 52), M.Wood, ca)
for row = 0, 3 do
	part("Etagere", Vector3.new(1, 0.1, 9), CFrame.new(15.4, 4.6 + row * 1.1, -6.5), rgb(90, 66, 44), M.Wood, ca)
	for k = 0, 7 do part("Boite", Vector3.new(0.6, 0.8, 0.9), CFrame.new(15.3, 5.05 + row * 1.1, -10.3 + k * 1.15), produit(), M.SmoothPlastic, ca) end
end
part("Cafetiere", Vector3.new(1.2, 1.8, 1.2), CFrame.new(15.2, 4.5, -0.6), rgb(40, 40, 44), M.Metal, ca)
part("Gobelets", Vector3.new(0.5, 1.2, 0.5), CFrame.new(15.2, 4.2, 0.5) * ang(0, 0, 90), rgb(240, 240, 236), M.SmoothPlastic, ca, CYL)
local menu = part("Menu", Vector3.new(0.3, 2, 8), CFrame.new(15.85, 10.6, -5), rgb(30, 30, 34), M.SmoothPlastic, ca)
text(menu, Enum.NormalId.Left, TEXTES.menu, rgb(255, 230, 180), {glow = true})
light("SurfaceLight", menu, {Face = Enum.NormalId.Left, Brightness = 0.6, Range = 8, Angle = 90, Color = rgb(255, 220, 170), Shadows = false})
local merci = part("Merci", Vector3.new(0.2, 1, 4), CFrame.new(15.9, 8.6, 4), rgb(250, 250, 246), M.SmoothPlastic, ca)
text(merci, Enum.NormalId.Left, TEXTES.merci, COULEURS.marque)

-- ===== fond (+z), amovible : réserve, étagères de produits ménagers
local fond = group("MurFond")
part("Mur", Vector3.new(32, H, 1), CFrame.new(0, H / 2, 14.5), COULEURS.mur, M.Plaster, fond)
part("Porte", Vector3.new(4, 8, 0.2), CFrame.new(11, 4, 13.9), rgb(180, 184, 190), M.Metal, fond)
local plaque = part("Plaque", Vector3.new(2.4, 0.7, 0.05), CFrame.new(11, 6.8, 13.77), rgb(250, 250, 246), M.SmoothPlastic, fond)
text(plaque, Enum.NormalId.Front, TEXTES.reserve, rgb(200, 30, 30))
part("Hublot", Vector3.new(1, 1.4, 0.22), CFrame.new(11, 5.2, 13.9), rgb(200, 220, 230), M.Glass, fond).Transparency = 0.4
part("FondEtageres", Vector3.new(18, 7.4, 0.3), CFrame.new(-4, 3.7, 13.85), rgb(200, 202, 206), M.DiamondPlate, fond)
for _, dx in {-9, 9} do part("Montant", Vector3.new(0.2, 7.4, 1.6), CFrame.new(-4 + dx, 3.7, 13.2), rgb(150, 152, 156), M.Metal, fond) end
for lv = 0, 3 do
	part("Tablette", Vector3.new(18, 0.1, 1.6), CFrame.new(-4, 0.65 + lv * 1.7, 13.2), rgb(220, 222, 226), M.Metal, fond)
	local x0 = -12.6
	while x0 < 4.4 do
		local w = seed:NextNumber(0.8, 1.6)
		local h = seed:NextNumber(0.8, 1.3)
		part("Produit", Vector3.new(w - 0.1, h, 1), CFrame.new(x0 + w / 2, 0.7 + lv * 1.7 + h / 2, 13.1), produit(), M.SmoothPlastic, fond)
		x0 += w
	end
end
part("Cartons", Vector3.new(3, 2.4, 2.4), CFrame.new(13.5, 1.2, 11.5) * ang(0, 12, 0), rgb(176, 136, 90), M.Cardboard, fond)
part("Carton", Vector3.new(2, 1.6, 1.6), CFrame.new(13.2, 3.2, 11.6) * ang(0, -8, 0), rgb(186, 146, 98), M.Cardboard, fond)
part("Diable", Vector3.new(0.2, 4, 1.6), CFrame.new(7.5, 2, 12.8) * ang(-10, 0, 0), rgb(200, 40, 40), M.Metal, fond)

-- ===== construction, aperçu de la lumière, résumé
local function apercu(name)
	local cin = game:GetService("ReplicatedStorage"):FindFirstChild("Cinematic")
	local okC, cfg = false, nil
	if cin and cin:FindFirstChild("Config") then okC, cfg = pcall(require, cin.Config) end
	local L = okC and type(cfg) == "table" and cfg.sets and cfg.sets[name]
	if not L then return "réglage « " .. name .. " » absent de Config.sets : lumière non appliquée" end
	local Lighting = game:GetService("Lighting")
	Lighting.ClockTime = L.clock; Lighting.Brightness = L.bright; Lighting.ExposureCompensation = L.exposure or 0
	Lighting.Ambient = Color3.fromHex(L.amb or "#0B0F22"); Lighting.OutdoorAmbient = Color3.fromHex(L.out or "#141A36")
	for n, kind in {ColorCorrection = "ColorCorrectionEffect", Bloom = "BloomEffect", Atmosphere = "Atmosphere"} do
		if not Lighting:FindFirstChild(n) then local fx = Instance.new(kind); fx.Name = n; fx.Parent = Lighting end
	end
	local okD, D = pcall(require, cin.Director)
	local gr = okD and type(D) == "table" and D.GRADES and D.GRADES[L.grade or "default"]
	if gr then
		local cc, bl, at = Lighting.ColorCorrection, Lighting.Bloom, Lighting.Atmosphere
		cc.TintColor, cc.Brightness, cc.Contrast, cc.Saturation = gr.cc[1], gr.cc[2], gr.cc[3], gr.cc[4]
		bl.Intensity, bl.Size, bl.Threshold = gr.bloom[1], gr.bloom[2], gr.bloom[3]
		at.Density, at.Color, at.Decay, at.Haze, at.Glare = gr.atm[1], gr.atm[2], gr.atm[3], gr.atm[4], gr.atm[5]
	end
	return "lumière « " .. name .. " » appliquée pour l'aperçu"
end
local decors = workspace:FindFirstChild("Decors") or Instance.new("Folder")
decors.Name = "Decors"; decors.Parent = workspace
local old = decors:FindFirstChild(NOM); if old then old:Destroy() end
root.Parent = decors
local n, l, t = 0, 0, 0
for _, x in root:GetDescendants() do
	if x:IsA("BasePart") then n += 1 elseif x:IsA("Light") then l += 1 elseif x:IsA("SurfaceGui") then t += 1 end
end
local vues = {}
for k, v in VUES do
	local f, lk = ORIGINE * v.from, ORIGINE * v.look
	table.insert(vues, string.format("%s : from {%.1f, %.1f, %.1f} look {%.1f, %.1f, %.1f}", k, f.X, f.Y, f.Z, lk.X, lk.Y, lk.Z))
end
table.sort(vues)
return string.format("Decors.%s construit : %d pièces, %d lumières, %d écritures. %s.\n%s", NOM, n, l, t, apercu(SET), table.concat(vues, "\n"))
