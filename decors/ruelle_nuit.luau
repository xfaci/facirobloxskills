-- Décor de départ · Ruelle de nuit · kit facirobloxskills
-- Colle ce fichier dans execute_luau, en Edit. Il (re)construit Workspace.Decors.RuelleNuit, applique la lumière
-- du lieu pour l'aperçu et renvoie un résumé avec les vues caméra en coordonnées absolues.
-- set = "night"   (Config.sets : clock 22, ambiant #343B56, grade cold)
-- ORIGINE : sol de la ruelle, au milieu. La ruelle file vers -z, la rue et la ville sont au fond.
-- VUES (relatives à ORIGINE) : large, moyen, gros plan près du distributeur (acteur vers {2, 0, 2}).
-- À adapter à l'univers : TEXTES, couleurs des murs (COULEURS), objets signature. Garde les sources de lumière.
local ORIGINE = CFrame.new(0, 0, 0)
local NOM = "RuelleNuit"
local SET = "night"
local TEXTES = {enseigne = "BAR 24", porte = "STAFF ONLY", panneau = "NO PARKING", boutique = "NOODLES", distributeur = "DRINKS"}
local COULEURS = {gauche = Color3.fromRGB(104, 62, 50), droite = Color3.fromRGB(122, 118, 110), neon = Color3.fromRGB(255, 70, 150)}
local VUES = {
	large = {from = Vector3.new(0, 6, 28), look = Vector3.new(0, 6, -12)},
	moyen = {from = Vector3.new(-2.5, 5, 14), look = Vector3.new(1.5, 4.5, 0)},
	gros_plan = {from = Vector3.new(0.6, 4.6, 8), look = Vector3.new(2, 4.4, 2)},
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
local seed = Random.new(7)

-- ===== sol
local sol = group("Sol")
part("Asphalte", Vector3.new(16, 1, 56), CFrame.new(0, -0.5, 5), rgb(48, 48, 52), M.Asphalt, sol)
part("Rue", Vector3.new(140, 1, 16), CFrame.new(0, -0.5, -31), rgb(38, 38, 42), M.Asphalt, sol)
part("Trottoir", Vector3.new(140, 0.5, 4), CFrame.new(0, 0.25, -21), rgb(112, 110, 106), M.Concrete, sol)
part("TrottoirFace", Vector3.new(140, 0.5, 4), CFrame.new(0, 0.25, -41), rgb(112, 110, 106), M.Concrete, sol)
part("SolLointain", Vector3.new(260, 1, 140), CFrame.new(0, -0.6, -112), rgb(30, 30, 34), M.Asphalt, sol)
for i = -3, 3 do part("Marquage", Vector3.new(4, 0.05, 0.4), CFrame.new(i * 10, 0.03, -31), rgb(210, 200, 150), M.SmoothPlastic, sol) end
part("Caniveau", Vector3.new(1.2, 0.06, 44), CFrame.new(0, 0.02, 0), rgb(36, 36, 40), M.Concrete, sol)
for z = -18, 18, 6 do part("Grille", Vector3.new(1, 0.08, 1.6), CFrame.new(0, 0.05, z), rgb(60, 62, 66), M.DiamondPlate, sol) end
part("Plaque", Vector3.new(0.1, 2.4, 2.4), CFrame.new(-3, 0.04, 10) * ang(0, 0, 90), rgb(58, 56, 54), M.DiamondPlate, sol, CYL)
for _, f in {{-4, 4, 3.5, 2.2}, {3, -6, 2.4, 3.2}, {-1, 15, 3, 1.6}} do
	local f1 = part("Flaque", Vector3.new(f[3], 0.04, f[4]), CFrame.new(f[1], 0.03, f[2]), rgb(28, 34, 52), M.Glass, sol)
	f1.Reflectance = 0.35; f1.Transparency = 0.2
end

-- ===== murs
local murs = group("Murs")
part("MurGauche", Vector3.new(2, 36, 46), CFrame.new(-9, 18, 0), COULEURS.gauche, M.Brick, murs)
part("MurDroit", Vector3.new(2, 36, 46), CFrame.new(9, 18, 0), COULEURS.droite, M.Concrete, murs)
part("PlintheG", Vector3.new(0.3, 1.4, 46), CFrame.new(-7.85, 0.7, 0), rgb(60, 44, 40), M.Concrete, murs)
part("PlintheD", Vector3.new(0.3, 1.4, 46), CFrame.new(7.85, 0.7, 0), rgb(84, 82, 78), M.Concrete, murs)
part("BandeD", Vector3.new(0.15, 0.8, 46), CFrame.new(7.93, 9.5, 0), rgb(150, 70, 60), M.SmoothPlastic, murs)
for _, z in {-14, 6} do part("Corniche", Vector3.new(0.6, 0.5, 46), CFrame.new(-7.7, z == -14 and 11.5 or 23.5, 0), rgb(80, 52, 44), M.Concrete, murs) end
for i = 1, 7 do   -- traces d'humidité sur le mur droit
	part("Tache", Vector3.new(0.05, seed:NextNumber(2, 6), seed:NextNumber(1, 3)), CFrame.new(7.97, seed:NextNumber(2, 8), seed:NextNumber(-20, 20)), rgb(98, 96, 90), M.Concrete, murs)
end

-- fenêtres des étages, quelques-unes allumées
local fen = group("Fenetres")
for _, side in {-1, 1} do
	for y = 13, 31, 6 do
		for z = -18, 18, 7 do
			local x = side * 7.95
			part("Cadre", Vector3.new(0.2, 3.4, 2.6), CFrame.new(x, y, z), rgb(40, 40, 44), M.Metal, fen)
			local lit = seed:NextNumber() < 0.3
			local v = part(lit and "VitreAllumee" or "Vitre", Vector3.new(0.12, 3, 2.2), CFrame.new(x - side * 0.08, y, z),
				lit and rgb(255, 196, 120) or rgb(26, 30, 42), lit and M.Neon or M.Glass, fen)
			v.Transparency = lit and 0.45 or 0.1
			if lit and y == 19 then light("SurfaceLight", v, {Face = side < 0 and Enum.NormalId.Right or Enum.NormalId.Left, Brightness = 0.5, Range = 10, Angle = 90, Color = rgb(255, 190, 120), Shadows = false}) end
			part("Appui", Vector3.new(0.5, 0.25, 2.8), CFrame.new(x - side * 0.2, y - 1.8, z), rgb(70, 70, 74), M.Concrete, fen)
		end
	end
end

-- ===== mur gauche : porte de service, lampe, tuyaux, climatiseurs, escalier de secours, enseigne
local g = group("Gauche")
part("Encadrement", Vector3.new(0.3, 7.6, 4.6), CFrame.new(-7.9, 3.8, 4), rgb(50, 50, 54), M.Metal, g)
local porte = part("Porte", Vector3.new(0.3, 7, 4), CFrame.new(-7.75, 3.5, 4), rgb(70, 84, 92), M.Metal, g)
text(part("Plaque", Vector3.new(0.1, 0.6, 2), CFrame.new(-7.55, 5.6, 4), rgb(230, 230, 225), M.SmoothPlastic, g), Enum.NormalId.Right, TEXTES.porte, rgb(30, 30, 30))
part("Poignee", Vector3.new(0.3, 0.2, 0.8), CFrame.new(-7.5, 3.3, 5.4), rgb(180, 180, 176), M.Metal, g)
part("Marche", Vector3.new(2, 0.5, 5), CFrame.new(-7, 0.25, 4), rgb(96, 94, 90), M.Concrete, g)
part("Lampe", Vector3.new(1, 0.6, 1.2), CFrame.new(-7.4, 8.6, 4), rgb(40, 40, 44), M.Metal, g)
local bulbe = part("Ampoule", Vector3.new(0.5, 0.3, 0.7), CFrame.new(-7.2, 8.2, 4), rgb(255, 210, 150), M.Neon, g)
light("SpotLight", bulbe, {Face = Enum.NormalId.Bottom, Brightness = 1.3, Range = 16, Angle = 80, Color = rgb(255, 196, 130), Shadows = true})
for _, z in {-6.5, 13} do
	part("Tuyau", Vector3.new(30, 0.6, 0.6), CFrame.new(-7.6, 15, z) * ang(0, 0, 90), rgb(88, 92, 96), M.Metal, g, CYL)
	for y = 3, 27, 6 do part("Collier", Vector3.new(0.3, 0.8, 0.8), CFrame.new(-7.6, y, z) * ang(0, 0, 90), rgb(60, 60, 64), M.Metal, g, CYL) end
end
part("TuyauH", Vector3.new(19.5, 0.4, 0.4), CFrame.new(-7.6, 26, 3.25) * ang(0, 90, 0), rgb(88, 92, 96), M.Metal, g, CYL)
for _, c in {{11, -2}, {17, 9}, {23, -11}} do
	part("Clim", Vector3.new(1.6, 2.2, 3), CFrame.new(-7.2, c[1], c[2]), rgb(200, 200, 196), M.Metal, g)
	part("Ventilateur", Vector3.new(0.1, 1.6, 1.6), CFrame.new(-6.38, c[1], c[2]), rgb(70, 72, 76), M.DiamondPlate, g, CYL)
	part("Support", Vector3.new(1.8, 0.2, 3.2), CFrame.new(-7.2, c[1] - 1.2, c[2]), rgb(60, 60, 62), M.Metal, g)
end
local esc = group("EscalierSecours", g)
part("Palier", Vector3.new(3.2, 0.2, 9), CFrame.new(-6.4, 12.2, -5.5), rgb(52, 52, 56), M.DiamondPlate, esc)
for z = -9.8, -1.2, 1.4 do part("Barreau", Vector3.new(0.12, 3, 0.12), CFrame.new(-4.85, 13.7, z), rgb(52, 52, 56), M.Metal, esc) end
part("Rampe", Vector3.new(0.15, 0.15, 9), CFrame.new(-4.85, 15.2, -5.5), rgb(52, 52, 56), M.Metal, esc)
part("RampeBasse", Vector3.new(0.1, 0.1, 9), CFrame.new(-4.85, 13.6, -5.5), rgb(52, 52, 56), M.Metal, esc)
for _, z in {-9.6, -8.4} do part("Montant", Vector3.new(0.15, 6, 0.15), CFrame.new(-5.2, 9, z), rgb(52, 52, 56), M.Metal, esc) end
for y = 6.5, 11.5, 0.8 do part("Echelon", Vector3.new(0.1, 0.1, 1.2), CFrame.new(-5.2, y, -9), rgb(52, 52, 56), M.Metal, esc) end
-- enseigne verticale au néon : l'accent de couleur du lieu
local ens = group("Enseigne", g)
local boite = part("Caisson", Vector3.new(2.4, 8, 0.6), CFrame.new(-6.5, 15, -13), rgb(24, 22, 28), M.Metal, ens)
for _, f in {Enum.NormalId.Front, Enum.NormalId.Back} do text(boite, f, TEXTES.enseigne, COULEURS.neon, {glow = true, font = Enum.Font.Arcade}) end
for _, dy in {-4.05, 4.05} do part("Neon", Vector3.new(2.5, 0.12, 0.7), CFrame.new(-6.5, 15 + dy, -13), COULEURS.neon, M.Neon, ens) end
for _, dx in {-1.25, 1.25} do part("Neon", Vector3.new(0.12, 8.1, 0.7), CFrame.new(-6.5 + dx, 15, -13), COULEURS.neon, M.Neon, ens) end
part("Potence", Vector3.new(2.8, 0.3, 0.3), CFrame.new(-6.6, 19.3, -13), rgb(40, 40, 44), M.Metal, ens)
light("PointLight", boite, {Brightness = 1, Range = 14, Color = COULEURS.neon, Shadows = true})

-- ===== mur droit : distributeurs (lumière principale), poubelles, cartons, casiers, compteurs, panneau
local d = group("Droite")
for i, z in {-4.6, -1.8} do
	local m = group("Distributeur" .. i, d)
	part("Caisse", Vector3.new(2.4, 6.6, 2.6), CFrame.new(6.6, 3.3, z), i == 1 and rgb(196, 40, 46) or rgb(30, 90, 170), M.SmoothPlastic, m)
	local fondLum = part("FondLumineux", Vector3.new(0.1, 3.4, 2.1), CFrame.new(5.37, 4.2, z), rgb(215, 235, 255), M.Neon, m)
	fondLum.Transparency = 0.35
	light("SurfaceLight", fondLum, {Face = Enum.NormalId.Left, Brightness = 1.6, Range = 12, Angle = 110, Color = rgb(215, 235, 255), Shadows = true})
	for row = 0, 2 do for col = 0, 4 do
		part("Canette", Vector3.new(0.55, 0.28, 0.28), CFrame.new(5.18, 3.0 + row * 1.05, z - 0.8 + col * 0.4) * ang(0, 0, 90),
			({rgb(220, 60, 50), rgb(250, 200, 40), rgb(60, 160, 80), rgb(240, 240, 240), rgb(40, 100, 200)})[col + 1], M.SmoothPlastic, m, CYL)
		part("Bouton", Vector3.new(0.06, 0.08, 0.14), CFrame.new(4.95, 2.72 + row * 1.05, z - 0.8 + col * 0.4), rgb(255, 80, 60), M.Neon, m)
	end end
	local vitre = part("Vitre", Vector3.new(0.06, 3.5, 2.2), CFrame.new(4.99, 4.2, z), rgb(230, 240, 255), M.Glass, m)
	vitre.Transparency = 0.75; vitre.CastShadow = false
	for _, dz in {-1.12, 1.12} do part("Montant", Vector3.new(0.5, 3.6, 0.1), CFrame.new(5.17, 4.2, z + dz), rgb(40, 40, 44), M.Metal, m) end
	text(part("Bandeau", Vector3.new(0.1, 0.6, 2.2), CFrame.new(5.37, 6.25, z), rgb(250, 250, 250), M.SmoothPlastic, m), Enum.NormalId.Left, TEXTES.distributeur, rgb(30, 30, 30))
	part("Fente", Vector3.new(0.08, 0.6, 0.3), CFrame.new(5.36, 2.2, z + 0.85), rgb(30, 30, 30), M.Metal, m)
	part("Bac", Vector3.new(0.3, 0.6, 1.6), CFrame.new(5.3, 0.9, z), rgb(20, 20, 22), M.Metal, m)
end
for i, z in {6, 10.5} do
	local b = group("Benne" .. i, d)
	part("Cuve", Vector3.new(3, 3.6, 4), CFrame.new(6.2, 1.9, z), rgb(38, 86, 58), M.Metal, b)
	part("Couvercle", Vector3.new(3.2, 0.25, 4.2), CFrame.new(6.0, 3.9, z) * ang(0, 0, i == 1 and 8 or 0), rgb(30, 64, 44), M.Metal, b)
	for _, dz in {-1.6, 1.6} do part("Roue", Vector3.new(0.3, 0.5, 0.5), CFrame.new(4.6, 0.25, z + dz), rgb(20, 20, 20), M.Rubber, b, CYL) end
end
for k = 1, 5 do part("Sac", Vector3.new(1.4, 1.2, 1.3), CFrame.new(4.6 + seed:NextNumber(-0.4, 0.4), 0.6, 8 + k * 0.9), rgb(22, 22, 24), M.Plastic, d, BALL) end
for k = 0, 4 do
	part("Carton", Vector3.new(2.2, 1.8, 1.8), CFrame.new(6.4 - (k % 2) * 0.3, 0.9 + math.floor(k / 2) * 1.8, 15 + (k % 2) * 2) * ang(0, seed:NextNumber(-15, 15), 0), rgb(176, 136, 90), M.Cardboard, d)
end
part("CartonPlie", Vector3.new(3, 2.6, 0.12), CFrame.new(7.4, 1.3, 18.5) * ang(-12, -15, 0), rgb(160, 122, 80), M.Cardboard, d)
for k = 0, 1 do
	part("Casier", Vector3.new(2, 1, 1.45), CFrame.new(3.8, 0.5 + k, -9), rgb(220, 170, 30), M.Plastic, d)
	for j = 0, 3 do part("Bouteille", Vector3.new(0.9, 0.36, 0.36), CFrame.new(3.4 + j * 0.3, 1.1 + k, -9) * ang(0, 0, 90), rgb(110, 60, 20), M.Glass, d, CYL) end
end
part("Compteurs", Vector3.new(0.4, 1.4, 3), CFrame.new(7.75, 5.4, -10), rgb(170, 170, 166), M.Metal, d)
for j = 0, 2 do part("Cadran", Vector3.new(0.06, 0.5, 0.5), CFrame.new(7.52, 5.5, -11 + j), rgb(230, 230, 220), M.Glass, d) end
part("Gaine", Vector3.new(0.3, 22, 0.3), CFrame.new(7.75, 17, -11.8), rgb(60, 60, 60), M.Metal, d)
local panneau = part("Panneau", Vector3.new(0.1, 1.6, 1.6), CFrame.new(7.85, 7.4, 1), rgb(255, 255, 255), M.SmoothPlastic, d)
text(panneau, Enum.NormalId.Left, TEXTES.panneau, rgb(200, 30, 30))
local balcon = group("Balcon", d)
part("Dalle", Vector3.new(2.4, 0.3, 6), CFrame.new(6.8, 13, 12), rgb(120, 118, 112), M.Concrete, balcon)
part("GardeCorps", Vector3.new(0.1, 1.8, 6), CFrame.new(5.65, 14, 12), rgb(52, 52, 56), M.Metal, balcon).Transparency = 0.4
for z = 10, 14, 2 do
	part("Pot", Vector3.new(0.8, 0.8, 0.8), CFrame.new(6.6, 13.55, z), rgb(150, 80, 50), M.Slate, balcon)
	part("Plante", Vector3.new(1.2, 1.2, 1.2), CFrame.new(6.6, 14.4, z), rgb(60, 110, 60), M.Grass, balcon, BALL)
end

-- ===== au-dessus des têtes : câbles et guirlande
local h = group("Cables")
for k, y in {17, 18.5, 20.5, 22, 24} do
	part("Cable", Vector3.new(16, 0.12, 0.12), CFrame.new(0, y, -16 + k * 6) * ang(0, (k % 2) * 8, seed:NextNumber(-3, 3)), rgb(20, 20, 20), M.Plastic, h, CYL)
end
for i = 0, 6 do
	part("Ampoule", Vector3.new(0.35, 0.35, 0.35), CFrame.new(-6 + i * 2, 16.6 - math.abs(i - 3) * 0.12, -4), rgb(255, 214, 150), M.Neon, h, BALL)
end
light("PointLight", part("Point", Vector3.new(0.2, 0.2, 0.2), CFrame.new(0, 16.4, -4), rgb(0, 0, 0), M.SmoothPlastic, h),
	{Brightness = 0.6, Range = 18, Color = rgb(255, 210, 150), Shadows = false}).Parent.Transparency = 1

-- ===== premier plan : cônes et potelet près de la caméra
local pp = group("PremierPlan")
for _, x in {4.6, 5.6} do
	part("Cone", Vector3.new(1, 1.6, 1), CFrame.new(x, 0.8, 18), rgb(240, 110, 30), M.Plastic, pp)
	part("Bande", Vector3.new(1.02, 0.3, 1.02), CFrame.new(x, 1.0, 18), rgb(240, 240, 240), M.SmoothPlastic, pp)
end
part("Potelet", Vector3.new(4, 0.4, 0.4), CFrame.new(-5.5, 2, 20) * ang(0, 0, 90), rgb(60, 62, 66), M.Metal, pp, CYL)
part("Miroir", Vector3.new(0.2, 1.6, 1.6), CFrame.new(-5.5, 4.8, 20) * ang(0, 70, 0), rgb(240, 120, 30), M.Metal, pp, CYL)

-- ===== au fond : façade d'en face, boutique allumée, lampadaire (contre-lumière), ville
local fond = group("Fond")
part("Facade", Vector3.new(90, 26, 2), CFrame.new(0, 13, -44), rgb(84, 78, 74), M.Concrete, fond)
local vitrine = part("Vitrine", Vector3.new(14, 5, 0.2), CFrame.new(4, 3.5, -42.9), rgb(255, 214, 160), M.Neon, fond)
vitrine.Transparency = 0.5
light("SurfaceLight", vitrine, {Face = Enum.NormalId.Back, Brightness = 1.2, Range = 16, Angle = 120, Color = rgb(255, 205, 150), Shadows = false})
part("Store", Vector3.new(15, 0.3, 3), CFrame.new(4, 6.6, -41.6) * ang(-18, 0, 0), rgb(170, 40, 40), M.Fabric, fond)
text(part("NomBoutique", Vector3.new(10, 1.6, 0.2), CFrame.new(4, 8.2, -42.9), rgb(30, 28, 26), M.SmoothPlastic, fond), Enum.NormalId.Back, TEXTES.boutique, rgb(255, 230, 190), {glow = true})
for x = -30, 30, 7 do
	for y = 12, 22, 5 do
		if math.abs(x - 4) > 5 or y > 12 then
			local w = part("Fenetre", Vector3.new(2.4, 2.8, 0.15), CFrame.new(x, y, -42.95), seed:NextNumber() < 0.35 and rgb(255, 200, 130) or rgb(30, 34, 44), M.Glass, fond)
			if w.Color.R > 0.5 then w.Material = M.Neon; w.Transparency = 0.5 end
		end
	end
end
local lamp = group("Lampadaire", fond)
part("Mat", Vector3.new(12, 0.4, 0.4), CFrame.new(-9, 6, -24) * ang(0, 0, 90), rgb(50, 54, 58), M.Metal, lamp, CYL)
part("Bras", Vector3.new(0.3, 0.3, 3), CFrame.new(-9, 11.9, -25.4), rgb(50, 54, 58), M.Metal, lamp)
local tete = part("Tete", Vector3.new(1.4, 0.4, 1), CFrame.new(-9, 11.7, -26.8), rgb(235, 240, 255), M.Neon, lamp)
light("SpotLight", tete, {Face = Enum.NormalId.Bottom, Brightness = 1.5, Range = 24, Angle = 100, Color = rgb(225, 232, 255), Shadows = true})
local ville = group("Ville", fond)
for i = -4, 4 do
	local hgt = seed:NextNumber(40, 90)
	local bx = i * 22 + seed:NextNumber(-4, 4)
	local z = -70 - seed:NextNumber(0, 30)
	part("Immeuble", Vector3.new(18, hgt, 16), CFrame.new(bx, hgt / 2, z), rgb(26, 28, 38), M.Concrete, ville)
	for k = 1, 6 do
		part("Lumiere", Vector3.new(1.2, 1.6, 0.2), CFrame.new(bx + seed:NextNumber(-7, 7), seed:NextNumber(8, hgt - 4), z + 8.05), rgb(255, 210, 140), M.Neon, ville)
	end
	part("Balise", Vector3.new(0.6, 0.6, 0.6), CFrame.new(bx, hgt + 0.4, z), rgb(255, 40, 40), M.Neon, ville, BALL)
end

-- ===== débouchage : lune froide, sans ombre, sur la zone de jeu
light("PointLight", part("Lune", Vector3.new(0.2, 0.2, 0.2), CFrame.new(0, 12, 10), rgb(0, 0, 0), M.SmoothPlastic, root),
	{Brightness = 0.35, Range = 30, Color = rgb(150, 170, 230), Shadows = false}).Parent.Transparency = 1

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
