-- Décor de départ · Chambre au coucher du soleil · kit facirobloxskills
-- Colle ce fichier dans execute_luau, en Edit. Il (re)construit Workspace.Decors.Chambre, applique la lumière
-- du lieu pour l'aperçu et renvoie un résumé avec les vues caméra en coordonnées absolues.
-- set = "sunset"   (Config.sets : clock 17.6, ambiant #4A3038, grade sunset : lumière orange par la fenêtre, lampes chaudes)
-- ORIGINE : sol, au centre de la chambre. Fenêtre et ville vers -z, lit contre le mur -x, bureau et armoire contre le mur +x.
-- Murs amovibles : hide = {"Decors.Chambre.MurFond"} pour reculer la caméra, {"Decors.Chambre.Plafond"} pour un plan en plongée.
-- VUES (relatives à ORIGINE) : large depuis la porte, moyen au bureau (acteur vers {6.5, 0, -3}), gros plan devant la fenêtre (acteur vers {2, 0, -5.5}).
-- À adapter à l'univers : TEXTES (affiches, calendrier, porte), couleurs (COULEURS), objets du personnage sur le bureau et les étagères.
local ORIGINE = CFrame.new(0, 0, 600)
local NOM = "Chambre"
local SET = "sunset"
local TEXTES = {affiches = {"STARLIGHT TOUR", "GAME NIGHT", "SUMMER"}, porte = "KEEP OUT", calendrier = "DECEMBER"}
local COULEURS = {mur = Color3.fromRGB(214, 206, 226), sol = Color3.fromRGB(170, 124, 84), couette = Color3.fromRGB(110, 140, 200), tapis = Color3.fromRGB(206, 150, 170)}
local VUES = {
	large = {from = Vector3.new(0, 8.5, 8.3), look = Vector3.new(0.5, 4, -9)},
	moyen = {from = Vector3.new(1, 5.2, 1.5), look = Vector3.new(7, 4.2, -3.5)},
	gros_plan = {from = Vector3.new(2, 4.6, 0.5), look = Vector3.new(2, 4.4, -5.5)},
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
local seed = Random.new(31)
local H = 16.5
local LIVRES = {rgb(180, 50, 60), rgb(50, 90, 160), rgb(230, 200, 90), rgb(60, 130, 90), rgb(240, 236, 226), rgb(120, 70, 140), rgb(40, 40, 44)}
local function etagere(x0, z0, z1, y, parent)   -- une rangée de livres le long de z
	local z = z0
	while z < z1 do
		local e = seed:NextNumber(0.25, 0.5)
		local h = seed:NextNumber(0.9, 1.4)
		part("Livre", Vector3.new(1, h, e - 0.03), CFrame.new(x0, y + h / 2, z + e / 2) * ang(seed:NextNumber() < 0.1 and 12 or 0, 0, 0), LIVRES[seed:NextInteger(1, #LIVRES)], M.SmoothPlastic, parent)
		z += e
	end
end

-- ===== sol, plafond, plinthes
local sol = group("Sol")
part("Parquet", Vector3.new(20, 1, 18), CFrame.new(0, -0.5, 0), COULEURS.sol, M.WoodPlanks, sol)
part("Bordure", Vector3.new(9.6, 0.05, 6.6), CFrame.new(0.5, 0.025, -1), COULEURS.tapis:Lerp(Color3.new(0, 0, 0), 0.35), M.Carpet, sol)
part("Tapis", Vector3.new(9, 0.07, 6), CFrame.new(0.5, 0.035, -1), COULEURS.tapis, M.Carpet, sol)
for _, w in {{0, -8.93, 20, 0.15}, {0, 8.93, 20, 0.15}} do part("Plinthe", Vector3.new(w[3], 0.7, w[4]), CFrame.new(w[1], 0.35, w[2]), rgb(240, 236, 228), M.Wood, sol) end
for _, x in {-9.93, 9.93} do part("Plinthe", Vector3.new(0.15, 0.7, 18), CFrame.new(x, 0.35, 0), rgb(240, 236, 228), M.Wood, sol) end
local plafond = group("Plafond")
part("Dalle", Vector3.new(20, 1, 18), CFrame.new(0, H + 0.5, 0), rgb(244, 240, 236), M.Plaster, plafond)
part("Corniche", Vector3.new(20, 0.4, 0.4), CFrame.new(0, H - 0.2, -8.8), rgb(240, 236, 228), M.Plaster, plafond)
part("Corniche", Vector3.new(20, 0.4, 0.4), CFrame.new(0, H - 0.2, 8.8), rgb(240, 236, 228), M.Plaster, plafond)
part("Plafonnier", Vector3.new(2.4, 2.4, 2.4), CFrame.new(0, H, 0), rgb(250, 246, 236), M.Glass, plafond, BALL).Transparency = 0.2

-- ===== mur de la fenêtre (-z) et la ville au couchant
local av = group("MurFenetre")
part("MurG", Vector3.new(8, H, 1), CFrame.new(-6, H / 2, -9.5), COULEURS.mur, M.Plaster, av)
part("MurD", Vector3.new(4, H, 1), CFrame.new(8, H / 2, -9.5), COULEURS.mur, M.Plaster, av)
part("Allege", Vector3.new(8, 4, 1), CFrame.new(2, 2, -9.5), COULEURS.mur, M.Plaster, av)
part("Imposte", Vector3.new(8, H - 12, 1), CFrame.new(2, 12 + (H - 12) / 2, -9.5), COULEURS.mur, M.Plaster, av)
local vitre = part("Vitre", Vector3.new(8, 8, 0.1), CFrame.new(2, 8, -9.6), rgb(255, 220, 190), M.Glass, av)
vitre.Transparency = 0.85; vitre.CastShadow = false
for _, x in {-2, 2, 6} do part("Montant", Vector3.new(0.3, 8, 0.4), CFrame.new(x, 8, -9.45), rgb(244, 240, 232), M.Wood, av) end
for _, y in {4, 8.6, 12} do part("Traverse", Vector3.new(8.3, 0.3, 0.4), CFrame.new(2, y, -9.45), rgb(244, 240, 232), M.Wood, av) end
part("Appui", Vector3.new(8.8, 0.25, 1.2), CFrame.new(2, 4.1, -8.6), rgb(244, 240, 232), M.Wood, av)
local jour = part("Jour", Vector3.new(7.6, 7.6, 0.05), CFrame.new(2, 8, -9.2), rgb(0, 0, 0), M.SmoothPlastic, av)
jour.Transparency = 1; jour.CastShadow = false
light("SurfaceLight", jour, {Face = Enum.NormalId.Back, Brightness = 1.6, Range = 12, Angle = 110, Color = rgb(255, 172, 112), Shadows = true})
part("Tringle", Vector3.new(11, 0.15, 0.15), CFrame.new(2, 12.8, -8.6), rgb(60, 50, 44), M.Metal, av, CYL)
for _, d in {-1, 1} do
	local r = part("Rideau", Vector3.new(1.8, 9.6, 0.35), CFrame.new(2 + d * 4.6, 8, -8.5), rgb(236, 214, 170), M.Fabric, av)
	r.CFrame = r.CFrame * ang(0, d * 6, 0)
	part("Embrasse", Vector3.new(1.9, 0.25, 0.45), CFrame.new(2 + d * 4.6, 6.5, -8.45), rgb(180, 120, 90), M.Fabric, av)
end
part("Pot", Vector3.new(0.8, 0.8, 0.8), CFrame.new(-0.8, 4.6, -8.7), rgb(200, 110, 80), M.Slate, av)
part("Plante", Vector3.new(1.1, 1.3, 1.1), CFrame.new(-0.8, 5.5, -8.7), rgb(80, 130, 70), M.LeafyGrass, av, BALL)
part("Cactus", Vector3.new(0.4, 0.9, 0.4), CFrame.new(4.8, 4.7, -8.7), rgb(90, 140, 80), M.Grass, av)
part("Photo", Vector3.new(0.7, 0.9, 0.1), CFrame.new(3.6, 4.7, -8.9) * ang(-10, 0, 0), rgb(240, 236, 228), M.Wood, av)
local ville = group("Ville")
part("Sol", Vector3.new(300, 1, 300), CFrame.new(0, -30.5, -160), rgb(60, 56, 60), M.Asphalt, ville)
for i = 1, 16 do
	local bx = seed:NextNumber(-90, 90)
	local bz = -40 - seed:NextNumber(0, 100)
	local w, d = seed:NextNumber(10, 22), seed:NextNumber(10, 18)
	local top = seed:NextNumber(-12, 26) + (bz < -90 and 20 or 0)
	local hgt = top + 30
	part("Immeuble", Vector3.new(w, hgt, d), CFrame.new(bx, -30 + hgt / 2, bz), ({rgb(120, 96, 100), rgb(150, 120, 110), rgb(96, 90, 110), rgb(170, 140, 120)})[i % 4 + 1], M.Concrete, ville)
	for k = 1, 5 do
		local lit = seed:NextNumber() < 0.5
		local f = part("Fenetre", Vector3.new(1.6, 1.8, 0.2), CFrame.new(bx + seed:NextNumber(-w / 2 + 1, w / 2 - 1), seed:NextNumber(-26, top - 2), bz + d / 2 + 0.05),
			lit and rgb(255, 196, 120) or rgb(70, 60, 80), lit and M.Neon or M.Glass, ville)
		if lit then f.Transparency = 0.3 end
	end
	if i % 3 == 0 then part("Citerne", Vector3.new(3, 2.4, 2.4), CFrame.new(bx, top + 1.5, bz) * ang(0, 0, 90), rgb(110, 90, 80), M.Metal, ville, CYL) end
	if i % 4 == 1 then part("Antenne", Vector3.new(0.2, 6, 0.2), CFrame.new(bx + 2, top + 3, bz), rgb(60, 60, 60), M.Metal, ville) end
	if i % 5 == 2 then part("Balise", Vector3.new(0.6, 0.6, 0.6), CFrame.new(bx + 2, top + 6.3, bz), rgb(255, 50, 50), M.Neon, ville, BALL) end
end

-- ===== mur du lit (-x) : lit, affiches
local g = group("MurLit")
part("Mur", Vector3.new(1, H, 18), CFrame.new(-10.5, H / 2, 0), COULEURS.mur, M.Plaster, g)
local lit = group("Lit", g)
part("Cadre", Vector3.new(5.4, 1.2, 9), CFrame.new(-7.3, 0.6, 4.4), rgb(150, 110, 76), M.Wood, lit)
part("Matelas", Vector3.new(5, 0.9, 8.6), CFrame.new(-7.3, 1.65, 4.4), rgb(244, 242, 236), M.Fabric, lit)
part("Couette", Vector3.new(5.3, 0.4, 5.8), CFrame.new(-7.3, 2.3, 2.9) * ang(0, 0, 1), COULEURS.couette, M.Fabric, lit)
part("Retour", Vector3.new(5.3, 0.45, 0.7), CFrame.new(-7.3, 2.45, 5.95), COULEURS.couette:Lerp(Color3.new(1, 1, 1), 0.5), M.Fabric, lit)
part("Pan", Vector3.new(0.3, 1.8, 5.8), CFrame.new(-4.55, 1.5, 2.9), COULEURS.couette, M.Fabric, lit)
part("Oreiller", Vector3.new(3.4, 0.7, 1.6), CFrame.new(-7.3, 2.45, 7.6) * ang(-8, 0, 0), rgb(250, 248, 244), M.Fabric, lit)
part("Coussin", Vector3.new(1.4, 1.2, 0.5), CFrame.new(-8.4, 2.8, 6.9) * ang(-20, 10, 0), rgb(240, 190, 90), M.Fabric, lit)
part("TeteLit", Vector3.new(5.6, 4.4, 0.4), CFrame.new(-7.3, 2.2, 8.75), rgb(130, 94, 64), M.WoodPlanks, lit)
part("Peluche", Vector3.new(1.1, 1.1, 1.1), CFrame.new(-5.9, 2.65, 6.6), rgb(200, 160, 120), M.Fabric, lit, BALL)
part("TetePeluche", Vector3.new(0.8, 0.8, 0.8), CFrame.new(-5.9, 3.5, 6.6), rgb(200, 160, 120), M.Fabric, lit, BALL)
for _, dx in {-0.3, 0.3} do part("Oreille", Vector3.new(0.3, 0.3, 0.3), CFrame.new(-5.9 + dx, 3.9, 6.6), rgb(180, 140, 100), M.Fabric, lit, BALL) end
part("Manga", Vector3.new(1.2, 0.15, 1.6), CFrame.new(-6.5, 2.58, 1.5) * ang(0, 25, 0), rgb(240, 236, 226), M.SmoothPlastic, lit)
local couleursAffiches = {rgb(40, 30, 90), rgb(200, 60, 60), rgb(250, 170, 60)}
for i, titre in TEXTES.affiches do
	local z = ({0.2, 3.4, 6.6})[i]
	part("Cadre", Vector3.new(0.12, 3.4, 2.6), CFrame.new(-9.94, 8.6 + (i == 2 and 0.6 or 0), z), rgb(30, 30, 34), M.Wood, g)
	local a = part("Affiche", Vector3.new(0.05, 3.1, 2.3), CFrame.new(-9.86, 8.6 + (i == 2 and 0.6 or 0), z), couleursAffiches[i], M.SmoothPlastic, g)
	text(a, Enum.NormalId.Right, titre, rgb(255, 250, 240), {bg = couleursAffiches[i], font = Enum.Font.FredokaOne})
end
part("Etagere", Vector3.new(1.2, 0.15, 4), CFrame.new(-9.4, 12, 2), rgb(150, 110, 76), M.Wood, g)
etagere(-9.4, 0.2, 3.6, 12.08, g)

-- ===== mur du fond (+z), amovible : table de nuit, porte, guirlande, horloge
local fond = group("MurFond")
part("Mur", Vector3.new(20, H, 1), CFrame.new(0, H / 2, 9.5), COULEURS.mur, M.Plaster, fond)
local chevet = group("Chevet", fond)
part("Meuble", Vector3.new(2, 2.4, 1.8), CFrame.new(-3.4, 1.2, 7.9), rgb(150, 110, 76), M.Wood, chevet)
part("Tiroir", Vector3.new(1.7, 0.08, 0.05), CFrame.new(-3.4, 1.6, 6.98), rgb(90, 66, 44), M.Wood, chevet)
part("Pied", Vector3.new(0.5, 0.5, 0.5), CFrame.new(-3.4, 2.65, 7.9) * ang(0, 0, 90), rgb(220, 210, 190), M.Marble, chevet, CYL)
part("Tige", Vector3.new(1, 0.12, 0.12), CFrame.new(-3.4, 3.3, 7.9) * ang(0, 0, 90), rgb(180, 160, 120), M.Metal, chevet, CYL)
local abat = part("AbatJour", Vector3.new(1, 1.3, 1.3), CFrame.new(-3.4, 4.1, 7.9) * ang(0, 0, 90), rgb(255, 226, 180), M.Fabric, chevet, CYL)
abat.Transparency = 0.15; abat.CastShadow = false
light("PointLight", abat, {Brightness = 0.8, Range = 12, Color = rgb(255, 190, 130), Shadows = true})
part("Telephone", Vector3.new(0.5, 0.06, 0.9), CFrame.new(-2.9, 2.43, 7.4) * ang(0, 20, 0), rgb(30, 30, 34), M.Glass, chevet)
part("Verre", Vector3.new(0.6, 0.35, 0.35), CFrame.new(-4, 2.7, 7.4) * ang(0, 0, 90), rgb(210, 230, 240), M.Glass, chevet, CYL).Transparency = 0.5
part("Chambranle", Vector3.new(4, 8.2, 0.3), CFrame.new(3.8, 4.1, 8.95), rgb(244, 240, 232), M.Wood, fond)
part("Porte", Vector3.new(3.4, 7.8, 0.25), CFrame.new(3.8, 3.9, 8.8), rgb(236, 230, 220), M.WoodPlanks, fond)
part("Poignee", Vector3.new(0.5, 0.15, 0.3), CFrame.new(5, 3.8, 8.6), rgb(190, 170, 110), M.Metal, fond)
local panneau = part("Panneau", Vector3.new(1.8, 0.9, 0.05), CFrame.new(3.8, 6, 8.66), rgb(250, 240, 210), M.SmoothPlastic, fond)
text(panneau, Enum.NormalId.Front, TEXTES.porte, rgb(200, 40, 60), {font = Enum.Font.FredokaOne})
part("Peignoir", Vector3.new(1.2, 3.2, 0.5), CFrame.new(2.6, 5.4, 8.55), rgb(120, 170, 200), M.Fabric, fond)
part("Horloge", Vector3.new(0.15, 1.6, 1.6), CFrame.new(-0.6, 10.5, 8.95) * ang(0, 90, 0), rgb(250, 248, 240), M.SmoothPlastic, fond, CYL)
part("Aiguille", Vector3.new(0.06, 0.55, 0.04), CFrame.new(-0.55, 10.7, 8.85) * ang(0, 0, 60), rgb(20, 20, 20), M.SmoothPlastic, fond)
local cal = part("Calendrier", Vector3.new(1.6, 2.2, 0.05), CFrame.new(-1.2, 6.8, 8.97), rgb(250, 250, 246), M.SmoothPlastic, fond)
local gc = text(cal, Enum.NormalId.Front, TEXTES.calendrier, rgb(200, 40, 40))
gc:FindFirstChildOfClass("TextLabel").Size = UDim2.fromScale(1, 0.25)
for r = 1, 4 do part("Semaine", Vector3.new(1.3, 0.03, 0.02), CFrame.new(-1.2, 7.3 - r * 0.35, 8.93), rgb(160, 160, 170), M.SmoothPlastic, fond) end
local guirlande = group("Guirlande", fond)
part("Fil", Vector3.new(11.5, 0.05, 0.05), CFrame.new(-4, 12.4, 8.9), rgb(40, 40, 40), M.SmoothPlastic, guirlande)
for i = 0, 14 do
	local x = -9.5 + i * 0.8
	part("Ampoule", Vector3.new(0.28, 0.28, 0.28), CFrame.new(x, 12.25 - math.sin(i / 14 * math.pi * 3) ^ 2 * 0.45, 8.85), rgb(255, 214, 150), M.Neon, guirlande, BALL)
end
for _, x in {-7, -1} do
	local p = part("Halo", Vector3.new(0.2, 0.2, 0.2), CFrame.new(x, 12, 8.3), rgb(0, 0, 0), M.SmoothPlastic, guirlande)
	p.Transparency = 1
	light("PointLight", p, {Brightness = 0.35, Range = 10, Color = rgb(255, 205, 140), Shadows = false})
end

-- ===== mur du bureau (+x) : bureau, chaise, étagères, armoire
local d = group("MurBureau")
part("Mur", Vector3.new(1, H, 18), CFrame.new(10.5, H / 2, 0), COULEURS.mur, M.Plaster, d)
local bureau = group("Bureau", d)
part("Plateau", Vector3.new(3, 0.2, 6.6), CFrame.new(8.5, 3.1, -3), rgb(196, 160, 112), M.WoodPlanks, bureau)
part("Caisson", Vector3.new(2.6, 2.9, 1.6), CFrame.new(8.6, 1.45, -5.4), rgb(240, 236, 228), M.Wood, bureau)
for y = 0.7, 2.3, 0.8 do part("Tiroir", Vector3.new(0.05, 0.06, 1.3), CFrame.new(7.28, y, -5.4), rgb(150, 140, 130), M.Wood, bureau) end
part("Pied", Vector3.new(2.6, 3, 0.15), CFrame.new(8.6, 1.5, 0.1), rgb(240, 236, 228), M.Wood, bureau)
part("Base", Vector3.new(1.4, 0.08, 1), CFrame.new(8.3, 3.24, -2.8), rgb(60, 62, 70), M.Metal, bureau)
part("Ecran", Vector3.new(0.06, 1.0, 1.4), CFrame.new(8.95, 3.75, -2.8) * ang(0, 0, -12), rgb(60, 62, 70), M.Metal, bureau)
local dalle = part("Dalle", Vector3.new(0.03, 0.85, 1.25), CFrame.new(8.9, 3.76, -2.8) * ang(0, 0, -12), rgb(150, 190, 255), M.Neon, bureau)
dalle.Transparency = 0.25
light("SurfaceLight", dalle, {Face = Enum.NormalId.Left, Brightness = 0.6, Range = 6, Angle = 90, Color = rgb(170, 200, 255), Shadows = false})
part("Socle", Vector3.new(0.8, 0.2, 0.8), CFrame.new(9.4, 3.3, -5.5), rgb(40, 40, 44), M.Metal, bureau)
part("Bras", Vector3.new(0.15, 2.2, 0.15), CFrame.new(9.2, 4.4, -5.3) * ang(0, 0, 20), rgb(40, 40, 44), M.Metal, bureau)
local tete = part("Tete", Vector3.new(0.9, 0.45, 0.9), CFrame.new(8.6, 5.4, -5.1) * ang(0, 0, 15), rgb(40, 40, 44), M.Metal, bureau)
light("SpotLight", tete, {Face = Enum.NormalId.Bottom, Brightness = 0.9, Range = 10, Angle = 70, Color = rgb(255, 214, 160), Shadows = true})
for k, c in {rgb(180, 50, 60), rgb(50, 90, 160), rgb(240, 236, 226)} do part("Cahier", Vector3.new(1.3, 0.18, 1.7), CFrame.new(8.4, 3.11 + k * 0.18, -0.9) * ang(0, k * 9, 0), c, M.SmoothPlastic, bureau) end
part("Pot", Vector3.new(0.7, 0.45, 0.45), CFrame.new(9.5, 3.55, -1.6) * ang(0, 0, 90), rgb(80, 160, 170), M.SmoothPlastic, bureau, CYL)
for k = -1, 1 do part("Crayon", Vector3.new(0.06, 0.8, 0.06), CFrame.new(9.5 + k * 0.08, 3.95, -1.6) * ang(k * 8, 0, k * 6), ({rgb(240, 200, 40), rgb(220, 60, 60), rgb(40, 40, 44)})[k + 2], M.Wood, bureau) end
part("Tasse", Vector3.new(0.55, 0.5, 0.5), CFrame.new(7.6, 3.48, -4.4) * ang(0, 0, 90), rgb(250, 250, 246), M.SmoothPlastic, bureau, CYL)
for i = 0, 5 do part("PostIt", Vector3.new(0.03, 0.55, 0.55), CFrame.new(9.97, 5.4 + (i % 2) * 0.7, -4.6 + math.floor(i / 2) * 0.8) * ang(seed:NextNumber(-8, 8), 0, 0), ({rgb(255, 236, 120), rgb(255, 170, 200), rgb(150, 220, 250)})[i % 3 + 1], M.SmoothPlastic, bureau) end
local chaise = group("Chaise", d)
part("Assise", Vector3.new(2, 0.3, 2), CFrame.new(6.3, 2.1, -3), rgb(60, 60, 70), M.Fabric, chaise)
part("Dossier", Vector3.new(0.25, 2.4, 1.9), CFrame.new(5.3, 3.5, -3) * ang(0, 0, -6), rgb(60, 60, 70), M.Fabric, chaise)
part("Colonne", Vector3.new(1.6, 0.25, 0.25), CFrame.new(6.3, 1.1, -3) * ang(0, 0, 90), rgb(40, 40, 44), M.Metal, chaise, CYL)
for a = 0, 1 do part("Pied", Vector3.new(2.2, 0.15, 0.2), CFrame.new(6.3, 0.2, -3) * ang(0, a * 90 + 45, 0), rgb(40, 40, 44), M.Metal, chaise) end
part("SweatJete", Vector3.new(0.5, 1.8, 2.1), CFrame.new(5.05, 3.6, -3) * ang(0, 0, -8), rgb(170, 60, 70), M.Fabric, chaise)
for _, y in {7.2, 9.4} do
	part("Planche", Vector3.new(1.4, 0.15, 6), CFrame.new(9.3, y, -3), rgb(150, 110, 76), M.Wood, d)
	for _, z in {-5.6, -0.4} do part("Equerre", Vector3.new(0.6, 0.6, 0.1), CFrame.new(9.7, y - 0.35, z), rgb(60, 60, 60), M.Metal, d) end
end
etagere(9.3, -5.8, -2.2, 7.28, d)
etagere(9.3, -2.6, 0, 9.48, d)
part("Figurine", Vector3.new(0.6, 0.6, 0.6), CFrame.new(9.2, 7.6, -1.4), rgb(250, 120, 160), M.SmoothPlastic, d, BALL)
part("Trophee", Vector3.new(0.5, 1.1, 0.5), CFrame.new(9.2, 7.85, -0.7), rgb(230, 190, 60), M.Metal, d)
part("PotPlante", Vector3.new(0.7, 0.7, 0.7), CFrame.new(9.2, 9.82, -4.5), rgb(230, 220, 200), M.Slate, d)
part("Lierre", Vector3.new(1.2, 1, 1.2), CFrame.new(9.2, 10.5, -4.5), rgb(70, 120, 66), M.LeafyGrass, d, BALL)
for k = 0, 3 do part("Feuille", Vector3.new(0.3, 1.2, 0.4), CFrame.new(9.0, 9.4 - k * 0.35, -4.9 + k * 0.15) * ang(k * 10, 0, 15), rgb(70, 120, 66), M.LeafyGrass, d) end
local armoire = group("Armoire", d)
part("Corps", Vector3.new(2.8, 9.4, 5), CFrame.new(8.6, 4.7, 5.6), rgb(226, 214, 196), M.Wood, armoire)
part("Joint", Vector3.new(0.05, 9, 0.06), CFrame.new(7.18, 4.7, 5.6), rgb(150, 140, 126), M.Wood, armoire)
for _, dz in {-0.4, 0.4} do part("Poignee", Vector3.new(0.15, 1, 0.12), CFrame.new(7.12, 5, 5.6 + dz), rgb(180, 170, 140), M.Metal, armoire) end
part("Boite", Vector3.new(2, 1.2, 2.2), CFrame.new(8.6, 10, 4.6) * ang(0, 8, 0), rgb(176, 136, 90), M.Cardboard, armoire)
part("Valise", Vector3.new(2.2, 1, 1.8), CFrame.new(8.7, 9.9, 6.8), rgb(60, 80, 110), M.Leather, armoire)
-- au sol : sac, baskets, panier à linge, vêtement
part("Sac", Vector3.new(1.3, 1.7, 0.9), CFrame.new(6.6, 0.85, 1.4) * ang(0, 20, -8), rgb(40, 50, 90), M.Fabric, d)
for _, dz in {0, 0.7} do part("Basket", Vector3.new(1.2, 0.5, 0.55), CFrame.new(2.3, 0.25, 7.4 + dz) * ang(0, 10, 0), rgb(240, 240, 240), M.Leather, d) end
part("Panier", Vector3.new(1.8, 1.6, 1.6), CFrame.new(5.8, 0.8, 7.6) * ang(0, 0, 90), rgb(210, 190, 150), M.Fabric, d, CYL)
part("Linge", Vector3.new(1.4, 0.4, 1.4), CFrame.new(5.8, 1.7, 7.6), rgb(200, 90, 90), M.Fabric, d)
part("TShirt", Vector3.new(2, 0.08, 1.6), CFrame.new(-2.5, 0.1, 2.6) * ang(0, 30, 0), rgb(240, 240, 236), M.Fabric, d)

-- ===== débouchage : sans ombre, près de la fenêtre, pour les visages à contre-jour
local deb = part("Debouchage", Vector3.new(0.2, 0.2, 0.2), CFrame.new(2, 6.5, -1.5), rgb(0, 0, 0), M.SmoothPlastic, root)
deb.Transparency = 1
light("PointLight", deb, {Brightness = 0.3, Range = 12, Color = rgb(255, 226, 200), Shadows = false})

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
