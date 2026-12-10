-- Décor de départ · Salle de classe de jour · kit facirobloxskills
-- Colle ce fichier dans execute_luau, en Edit. Il (re)construit Workspace.Decors.SalleClasse, applique la lumière
-- du lieu pour l'aperçu et renvoie un résumé avec les vues caméra en coordonnées absolues.
-- set = "indoor"   (Config.sets : clock 10, ambiant #34302E, grade indoor : le jour entre par les fenêtres)
-- ORIGINE : sol, au centre de la classe. Tableau vers -z, fenêtres vers +x, couloir vers -x, casiers vers +z.
-- Mur amovible : hide = {"Decors.SalleClasse.MurFond"} pour reculer la caméra derrière la dernière rangée.
-- VUES (relatives à ORIGINE) : large depuis le fond, moyen sur l'estrade, gros plan près des fenêtres (acteur vers {11.5, 0, 0}).
-- À adapter à l'univers : TEXTES (tableau, devise, classe), couleurs (COULEURS), uniformes des sacs, objets signature.
local ORIGINE = CFrame.new(0, 0, 200)
local NOM = "SalleClasse"
local SET = "indoor"
local TEXTES = {tableau = "QUIZ ON FRIDAY\npages 42 - 45", coin = "DUTY: ROW 3", devise = "EFFORT · RESPECT · FRIENDSHIP", classe = "2-B", emploi = "TIMETABLE"}
local COULEURS = {mur = Color3.fromRGB(232, 224, 204), soubassement = Color3.fromRGB(112, 140, 128), sol = Color3.fromRGB(156, 116, 76)}
local VUES = {
	large = {from = Vector3.new(-10, 10, 14.5), look = Vector3.new(2, 4, -12)},
	moyen = {from = Vector3.new(2, 5.2, 2), look = Vector3.new(0, 4.6, -9)},
	gros_plan = {from = Vector3.new(11.5, 4.6, 6), look = Vector3.new(11.5, 4.4, 0)},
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
local seed = Random.new(11)
local H = 16.5   -- hauteur sous plafond : 11,5 studs au-dessus d'un acteur debout

-- ===== sol et plafond
local sol = group("Sol")
part("Parquet", Vector3.new(28, 1, 32), CFrame.new(0, -0.5, 0), COULEURS.sol, M.WoodPlanks, sol)
part("Estrade", Vector3.new(26, 0.6, 5), CFrame.new(0, 0.3, -13.5), rgb(128, 92, 60), M.WoodPlanks, sol)
part("NezEstrade", Vector3.new(26, 0.62, 0.2), CFrame.new(0, 0.31, -10.95), rgb(80, 80, 84), M.Metal, sol)
local plafond = group("Plafond")
part("Dalle", Vector3.new(28, 1, 32), CFrame.new(0, H + 0.5, 0), rgb(236, 234, 228), M.Plaster, plafond)
for z = -12, 12, 4 do part("JointX", Vector3.new(28, 0.06, 0.12), CFrame.new(0, H - 0.03, z), rgb(200, 198, 192), M.Metal, plafond) end
for x = -10, 10, 5 do part("JointZ", Vector3.new(0.12, 0.06, 32), CFrame.new(x, H - 0.03, 0), rgb(200, 198, 192), M.Metal, plafond) end
for _, x in {-6.5, 6.5} do
	for _, z in {-9, 0, 9} do
		part("Boitier", Vector3.new(1.4, 0.3, 6), CFrame.new(x, H - 0.15, z), rgb(240, 240, 236), M.Metal, plafond)
		local tube = part("Tube", Vector3.new(0.35, 0.15, 5.6), CFrame.new(x, H - 0.38, z), rgb(255, 248, 236), M.Neon, plafond)
		tube.Transparency = 0.25
		light("PointLight", tube, {Brightness = 0.5, Range = 18, Color = rgb(255, 244, 228), Shadows = true})
	end
end
part("Clim", Vector3.new(3, 0.5, 3), CFrame.new(0, H - 0.25, 4), rgb(236, 236, 232), M.Metal, plafond)
for i = -1, 1, 2 do part("Grille", Vector3.new(2.4, 0.05, 0.4), CFrame.new(0, H - 0.52, 4 + i * 1.1), rgb(150, 150, 150), M.DiamondPlate, plafond) end
part("Projecteur", Vector3.new(1.6, 0.6, 1.4), CFrame.new(0, H - 1.6, -4), rgb(230, 230, 228), M.SmoothPlastic, plafond)
part("Potence", Vector3.new(0.2, 1.2, 0.2), CFrame.new(0, H - 0.7, -4), rgb(80, 80, 84), M.Metal, plafond)
part("Detecteur", Vector3.new(0.2, 0.7, 0.7), CFrame.new(-4, H - 0.1, 10) * ang(0, 0, 90), rgb(240, 240, 240), M.SmoothPlastic, plafond, CYL)

-- ===== mur du tableau (-z)
local av = group("MurTableau")
part("Mur", Vector3.new(28, H, 1), CFrame.new(0, H / 2, -16.5), COULEURS.mur, M.Plaster, av)
part("Soubassement", Vector3.new(28, 3.6, 0.2), CFrame.new(0, 1.8, -15.9), COULEURS.soubassement, M.Wood, av)
part("Cimaise", Vector3.new(28, 0.25, 0.3), CFrame.new(0, 3.7, -15.85), rgb(90, 70, 52), M.Wood, av)
part("Cadre", Vector3.new(16.4, 6.4, 0.3), CFrame.new(0, 8, -15.85), rgb(170, 172, 176), M.Metal, av)
local tableau = part("Tableau", Vector3.new(15.8, 5.8, 0.1), CFrame.new(0, 8, -15.65), rgb(38, 70, 54), M.Slate, av)
local craie = part("Ecriture", Vector3.new(8, 2.2, 0.05), CFrame.new(-3, 8.9, -15.58), rgb(0, 0, 0), M.SmoothPlastic, av)
craie.Transparency = 1; text(craie, Enum.NormalId.Back, TEXTES.tableau, rgb(236, 236, 226), {font = Enum.Font.PatrickHand})
local coin = part("Coin", Vector3.new(3.4, 0.8, 0.05), CFrame.new(5.6, 10.2, -15.58), rgb(0, 0, 0), M.SmoothPlastic, av)
coin.Transparency = 1; text(coin, Enum.NormalId.Back, TEXTES.coin, rgb(255, 214, 150), {font = Enum.Font.PatrickHand})
for i = 0, 3 do part("Trait", Vector3.new(seed:NextNumber(1.5, 3.5), 0.06, 0.03), CFrame.new(2.4 + seed:NextNumber(0, 2), 6.2 + i * 0.45, -15.59), rgb(220, 220, 210), M.SmoothPlastic, av) end
part("Rebord", Vector3.new(15.8, 0.2, 0.6), CFrame.new(0, 5.05, -15.45), rgb(170, 172, 176), M.Metal, av)
for i, c in {rgb(245, 245, 240), rgb(240, 200, 60), rgb(230, 90, 90)} do part("Craie", Vector3.new(0.5, 0.1, 0.1), CFrame.new(-5 + i * 0.7, 5.2, -15.35), c, M.SmoothPlastic, av) end
part("Brosse", Vector3.new(1, 0.35, 0.45), CFrame.new(3.5, 5.32, -15.4), rgb(60, 50, 90), M.Fabric, av)
part("Horloge", Vector3.new(0.2, 1.8, 1.8), CFrame.new(0, 13.2, -15.9) * ang(0, 90, 0), rgb(250, 250, 246), M.SmoothPlastic, av, CYL)
part("Contour", Vector3.new(0.15, 2, 2), CFrame.new(0, 13.2, -15.96) * ang(0, 90, 0), rgb(40, 40, 44), M.Metal, av, CYL)
part("Aiguille", Vector3.new(0.08, 0.7, 0.04), CFrame.new(0.15, 13.35, -15.78) * ang(0, 0, -40), rgb(20, 20, 20), M.SmoothPlastic, av)
part("Aiguille", Vector3.new(0.08, 0.5, 0.04), CFrame.new(-0.1, 13.35, -15.78) * ang(0, 0, 30), rgb(20, 20, 20), M.SmoothPlastic, av)
local devise = part("Devise", Vector3.new(8, 1.2, 0.1), CFrame.new(-8, 13.2, -15.92), rgb(250, 246, 236), M.SmoothPlastic, av)
text(devise, Enum.NormalId.Back, TEXTES.devise, rgb(60, 50, 40), {font = Enum.Font.Merriweather})
part("Enceinte", Vector3.new(1.6, 1.1, 0.8), CFrame.new(9, 13.6, -15.6), rgb(220, 216, 206), M.Wood, av)
part("Grille", Vector3.new(1.2, 0.7, 0.05), CFrame.new(9, 13.6, -15.18), rgb(60, 60, 60), M.Fabric, av)
local emploi = part("Emploi", Vector3.new(3, 4, 0.05), CFrame.new(11, 8, -15.95), rgb(252, 252, 248), M.SmoothPlastic, av)
local g = text(emploi, Enum.NormalId.Back, TEXTES.emploi, rgb(40, 40, 40))
g:FindFirstChildOfClass("TextLabel").Size = UDim2.fromScale(1, 0.15)
for r = 1, 5 do part("Ligne", Vector3.new(2.6, 0.04, 0.02), CFrame.new(11, 9.4 - r * 0.6, -15.91), rgb(120, 140, 200), M.SmoothPlastic, av) end
-- l'estrade : bureau du professeur et pupitre
local prof = group("BureauProf", av)
part("Plateau", Vector3.new(6, 0.25, 3), CFrame.new(-6.5, 3.7, -13), rgb(120, 86, 56), M.Wood, prof)
part("Facade", Vector3.new(6, 3, 0.2), CFrame.new(-6.5, 2.1, -11.6), rgb(100, 72, 48), M.Wood, prof)
for _, dx in {-2.9, 2.9} do part("Cote", Vector3.new(0.2, 3, 2.8), CFrame.new(-6.5 + dx, 2.1, -13), rgb(100, 72, 48), M.Wood, prof) end
for k, c in {rgb(170, 40, 40), rgb(40, 80, 160), rgb(220, 200, 120)} do part("Livre", Vector3.new(1.4, 0.25, 1.9), CFrame.new(-8.2, 3.7 + k * 0.25, -13) * ang(0, k * 7, 0), c, M.SmoothPlastic, prof) end
part("Copies", Vector3.new(1.8, 0.3, 2.4), CFrame.new(-6, 3.95, -13.2) * ang(0, -8, 0), rgb(245, 245, 238), M.SmoothPlastic, prof)
part("Tasse", Vector3.new(0.5, 0.45, 0.45), CFrame.new(-4.2, 4.05, -12.6) * ang(0, 0, 90), rgb(250, 250, 250), M.SmoothPlastic, prof, CYL)
part("Pupitre", Vector3.new(2.2, 3.9, 1.6), CFrame.new(1.5, 2.55, -13), rgb(110, 80, 52), M.Wood, av)
part("Lutrin", Vector3.new(2.4, 0.2, 1.8), CFrame.new(1.5, 4.6, -13) * ang(-15, 0, 0), rgb(130, 96, 62), M.Wood, av)

-- ===== mur des fenêtres (+x) et la cour derrière
local fen = group("Fenetres")
part("Allege", Vector3.new(1, 3.5, 32), CFrame.new(14.5, 1.75, 0), COULEURS.mur, M.Plaster, fen)
part("Linteau", Vector3.new(1, H - 12, 32), CFrame.new(14.5, 12 + (H - 12) / 2, 0), COULEURS.mur, M.Plaster, fen)
part("SoubassementF", Vector3.new(0.2, 3.5, 32), CFrame.new(13.9, 1.75, 0), COULEURS.soubassement, M.Wood, fen)
for _, z in {-15, -5, 5, 15} do part("Trumeau", Vector3.new(1, 8.5, 2), CFrame.new(14.5, 7.75, z), COULEURS.mur, M.Plaster, fen) end
for _, zc in {-10, 0, 10} do
	for _, d in {-2, 2} do
		local v = part("Vitre", Vector3.new(0.1, 8.4, 4), CFrame.new(14.3 + (d > 0 and 0.15 or 0), 7.75, zc + d), rgb(220, 235, 245), M.Glass, fen)
		v.Transparency = 0.8; v.CastShadow = false
		part("Montant", Vector3.new(0.3, 8.5, 0.2), CFrame.new(14.3, 7.75, zc + d * 2 - (d > 0 and 0.1 or -0.1)), rgb(190, 192, 196), M.Metal, fen)
	end
	part("Traverse", Vector3.new(0.3, 0.2, 8), CFrame.new(14.3, 7.75, zc), rgb(190, 192, 196), M.Metal, fen)
	part("Meneau", Vector3.new(0.35, 8.5, 0.2), CFrame.new(14.35, 7.75, zc), rgb(190, 192, 196), M.Metal, fen)
	part("Appui", Vector3.new(1.2, 0.2, 8.4), CFrame.new(13.6, 3.6, zc), rgb(200, 196, 186), M.Marble, fen)
	local jour = part("Jour", Vector3.new(0.05, 8, 7.6), CFrame.new(14.1, 7.75, zc), rgb(0, 0, 0), M.SmoothPlastic, fen)
	jour.Transparency = 1; jour.CastShadow = false
	light("SurfaceLight", jour, {Face = Enum.NormalId.Left, Brightness = 1.6, Range = 12, Angle = 110, Color = rgb(255, 246, 230), Shadows = true})
	for _, d in {-1, 1} do
		local rideau = part("Rideau", Vector3.new(0.3, 9.5, 1.6), CFrame.new(13.5, 7.6, zc + d * 4.6), rgb(236, 226, 196), M.Fabric, fen)
		rideau.CFrame = rideau.CFrame * ang(0, d * 8, 0)
	end
end
part("Tringle", Vector3.new(0.15, 0.15, 31), CFrame.new(13.4, 12.6, 0), rgb(120, 120, 124), M.Metal, fen)
part("Plante", Vector3.new(1.6, 1.6, 1.6), CFrame.new(13.4, 4.6, -10), rgb(70, 120, 66), M.LeafyGrass, fen, BALL)
part("Pot", Vector3.new(1, 1, 1), CFrame.new(13.4, 4.1, -10), rgb(170, 90, 60), M.Slate, fen)
part("Aquarium", Vector3.new(1.2, 1.2, 2.2), CFrame.new(13.4, 4.3, 10), rgb(150, 200, 230), M.Glass, fen).Transparency = 0.5
local cour = group("Cour")
part("SolCour", Vector3.new(90, 1, 160), CFrame.new(60, -0.6, 0), rgb(176, 160, 132), M.Ground, cour)
part("Allee", Vector3.new(6, 0.1, 160), CFrame.new(22, -0.05, 0), rgb(150, 150, 146), M.Pavement, cour)
for z = -40, 40, 16 do
	local x = 30 + seed:NextNumber(-3, 3)
	part("Tronc", Vector3.new(9, 1.2, 1.2), CFrame.new(x, 4.5, z) * ang(0, 0, 90), rgb(96, 70, 50), M.Wood, cour, CYL)
	for k = 1, 3 do part("Feuillage", Vector3.new(7, 7, 7) * seed:NextNumber(0.8, 1.2), CFrame.new(x + seed:NextNumber(-2, 2), 10 + seed:NextNumber(-1, 2), z + seed:NextNumber(-2, 2)), rgb(80, 140 + k * 10, 70), M.LeafyGrass, cour, BALL) end
end
part("Grillage", Vector3.new(0.2, 5, 160), CFrame.new(46, 2.5, 0), rgb(120, 130, 120), M.DiamondPlate, cour).Transparency = 0.5
local batiment = group("BatimentFace", cour)
part("Facade", Vector3.new(4, 36, 160), CFrame.new(70, 18, 0), rgb(222, 214, 196), M.Concrete, batiment)
for y = 6, 30, 8 do
	part("Bandeau", Vector3.new(0.4, 0.6, 160), CFrame.new(67.8, y - 2.4, 0), rgb(190, 180, 160), M.Concrete, batiment)
	for z = -60, 60, 10 do part("Fenetre", Vector3.new(0.2, 4, 7), CFrame.new(67.9, y + 1, z), rgb(70, 100, 120), M.Glass, batiment) end
end

-- ===== mur du couloir (-x) : portes, porte-manteaux, extincteur
local co = group("MurCouloir")
part("Mur1", Vector3.new(1, H, 2), CFrame.new(-14.5, H / 2, -15), COULEURS.mur, M.Plaster, co)
part("Mur2", Vector3.new(1, H, 18), CFrame.new(-14.5, H / 2, -1), COULEURS.mur, M.Plaster, co)
part("Mur3", Vector3.new(1, H, 4), CFrame.new(-14.5, H / 2, 14), COULEURS.mur, M.Plaster, co)
for _, zc in {-12, 10} do part("Imposte", Vector3.new(1, H - 8, 4), CFrame.new(-14.5, 8 + (H - 8) / 2, zc), COULEURS.mur, M.Plaster, co) end
part("SoubassementC", Vector3.new(0.2, 3.6, 18), CFrame.new(-13.9, 1.8, -1), COULEURS.soubassement, M.Wood, co)
local porte = part("PorteAvant", Vector3.new(0.2, 8, 4), CFrame.new(-14.1, 4, -12), rgb(150, 116, 80), M.Wood, co)
part("Hublot", Vector3.new(0.22, 2.4, 1.4), CFrame.new(-14.1, 5.6, -11.6), rgb(200, 220, 230), M.Glass, co).Transparency = 0.4
part("Poignee", Vector3.new(0.3, 0.8, 0.2), CFrame.new(-13.9, 4, -10.4), rgb(180, 180, 176), M.Metal, co)
part("PorteArriere", Vector3.new(0.2, 8, 4), CFrame.new(-13.85, 4, 6.4), rgb(150, 116, 80), M.Wood, co)   -- ouverte, glissée devant le mur
local plaque = part("Plaque", Vector3.new(0.1, 1, 2.4), CFrame.new(-13.95, 9, -12), rgb(250, 250, 246), M.SmoothPlastic, co)
text(plaque, Enum.NormalId.Right, TEXTES.classe, rgb(40, 40, 40))
for z = -6, 4, 1.6 do
	part("Patere", Vector3.new(0.5, 0.15, 0.15), CFrame.new(-13.75, 6.5, z), rgb(170, 170, 170), M.Metal, co)
	if seed:NextNumber() < 0.6 then part("Sac", Vector3.new(0.6, 1.6, 1.2), CFrame.new(-13.6, 5.6, z), ({rgb(40, 50, 90), rgb(120, 40, 40), rgb(60, 60, 64)})[seed:NextInteger(1, 3)], M.Fabric, co) end
end
part("Extincteur", Vector3.new(1.6, 0.6, 0.6), CFrame.new(-13.6, 1.2, 2) * ang(0, 0, 90), rgb(200, 30, 30), M.Metal, co, CYL)
part("Panneau", Vector3.new(0.1, 1.2, 4), CFrame.new(-13.95, 10, 2), rgb(244, 240, 230), M.SmoothPlastic, co)
-- couloir vu par les portes
part("SolCouloir", Vector3.new(10, 1, 40), CFrame.new(-20, -0.5, 0), rgb(190, 186, 176), M.CeramicTiles, co)
part("MurCouloirFond", Vector3.new(1, H, 40), CFrame.new(-25.5, H / 2, 0), rgb(214, 206, 186), M.Plaster, co)
part("PlafondCouloir", Vector3.new(10, 1, 40), CFrame.new(-20, H + 0.5, 0), rgb(236, 234, 228), M.Plaster, co)
for z = -16, 16, 2.2 do part("Casier", Vector3.new(1.6, 7, 2), CFrame.new(-24.2, 3.5, z), rgb(110, 130, 150), M.Metal, co) end
for _, z in {-12, 10} do
	local t = part("TubeCouloir", Vector3.new(1, 0.2, 5), CFrame.new(-20, H - 0.2, z), rgb(255, 248, 236), M.Neon, co)
	t.Transparency = 0.25
	light("PointLight", t, {Brightness = 0.5, Range = 14, Color = rgb(255, 244, 228), Shadows = false})
end

-- ===== mur du fond (+z), amovible : casiers, tableau d'affichage, coin ménage
local fond = group("MurFond")
part("Mur", Vector3.new(28, H, 1), CFrame.new(0, H / 2, 16.5), COULEURS.mur, M.Plaster, fond)
for y = 0.1, 4.6, 1.5 do part("Etagere", Vector3.new(20, 0.15, 1.6), CFrame.new(-3, y, 15.2), rgb(150, 112, 74), M.Wood, fond) end
for x = -13, 7, 2.5 do part("Cloison", Vector3.new(0.15, 4.5, 1.6), CFrame.new(x, 2.35, 15.2), rgb(140, 104, 68), M.Wood, fond) end
for x = -11.75, 5.75, 2.5 do
	for y = 0.9, 3.9, 1.5 do
		if seed:NextNumber() < 0.7 then
			part("Affaire", Vector3.new(1.8, 1.1, 1.2), CFrame.new(x + seed:NextNumber(-0.2, 0.2), y, 15.3),
				({rgb(40, 50, 90), rgb(130, 40, 40), rgb(70, 70, 76), rgb(230, 220, 200), rgb(60, 110, 80)})[seed:NextInteger(1, 5)], M.Fabric, fond)
		end
	end
end
part("Liege", Vector3.new(12, 4.4, 0.15), CFrame.new(-4, 9, 15.92), rgb(176, 130, 86), M.Cardboard, fond)
part("CadreLiege", Vector3.new(12.4, 4.8, 0.1), CFrame.new(-4, 9, 15.98), rgb(120, 86, 56), M.Wood, fond)
for i = 1, 9 do
	local c = ({rgb(250, 250, 244), rgb(255, 236, 140), rgb(170, 220, 250), rgb(255, 190, 200)})[seed:NextInteger(1, 4)]
	local y = 9 + seed:NextNumber(-1.1, 1.1)
	part("Feuille", Vector3.new(1.4, 1.8, 0.04), CFrame.new(-9 + i * 1.1, y, 15.82) * ang(0, 0, seed:NextNumber(-8, 8)), c, M.SmoothPlastic, fond)
	part("Punaise", Vector3.new(0.12, 0.12, 0.12), CFrame.new(-9 + i * 1.1, y + 0.75, 15.78), rgb(220, 40, 40), M.SmoothPlastic, fond, BALL)
end
part("Balai", Vector3.new(0.15, 6, 0.15), CFrame.new(12.9, 3, 15.3) * ang(-8, 0, 0), rgb(150, 120, 80), M.Wood, fond)
part("Brosse", Vector3.new(1.4, 0.6, 0.4), CFrame.new(12.9, 0.3, 15.7), rgb(200, 170, 90), M.Fabric, fond)
part("Seau", Vector3.new(1.2, 1.2, 1.2), CFrame.new(11.4, 0.6, 14.8) * ang(0, 0, 90), rgb(60, 110, 200), M.Plastic, fond, CYL)
for i, c in {rgb(40, 110, 60), rgb(40, 80, 160)} do
	part("Poubelle", Vector3.new(1.4, 2.2, 1.4), CFrame.new(6.6 + i * 1.6, 1.1, 15.1), c, M.Plastic, fond)
	part("Couvercle", Vector3.new(1.5, 0.2, 1.5), CFrame.new(6.6 + i * 1.6, 2.3, 15.1), c:Lerp(Color3.new(0, 0, 0), 0.2), M.Plastic, fond)
end

-- ===== pupitres des élèves : 5 colonnes, 4 rangées
local tables = group("Pupitres")
local couleursSacs = {rgb(30, 40, 80), rgb(110, 30, 30), rgb(50, 50, 54), rgb(200, 160, 60), rgb(60, 100, 70)}
for ci, x in {-9.5, -5, -0.5, 4, 8.5} do
	for ri, z in {-7, -2, 3, 8} do
		local d = group(string.format("Pupitre_%d_%d", ri, ci), tables)
		part("Plateau", Vector3.new(2.6, 0.2, 1.9), CFrame.new(x, 2.6, z), rgb(196, 160, 112), M.WoodPlanks, d)
		part("Casier", Vector3.new(2.4, 0.5, 1.6), CFrame.new(x, 2.2, z - 0.05), rgb(120, 124, 130), M.Metal, d)
		for _, dx in {-1.15, 1.15} do part("Pied", Vector3.new(0.12, 2.5, 1.6), CFrame.new(x + dx, 1.25, z), rgb(110, 114, 120), M.Metal, d) end
		part("Assise", Vector3.new(1.8, 0.2, 1.6), CFrame.new(x, 1.6, z + 1.7), rgb(176, 136, 90), M.Wood, d)
		part("Dossier", Vector3.new(1.8, 1.3, 0.15), CFrame.new(x, 2.6, z + 2.45), rgb(176, 136, 90), M.Wood, d)
		for _, dx in {-0.85, 0.85} do part("PiedChaise", Vector3.new(0.1, 1.6, 1.5), CFrame.new(x + dx, 0.8, z + 1.7), rgb(110, 114, 120), M.Metal, d) end
		local r = seed:NextNumber()
		if r < 0.45 then part("Sac", Vector3.new(0.5, 1.3, 1.2), CFrame.new(x + 1.45, 1.8, z), couleursSacs[seed:NextInteger(1, 5)], M.Fabric, d) end
		if r > 0.3 then part("Cahier", Vector3.new(1.1, 0.06, 1.4), CFrame.new(x + seed:NextNumber(-0.5, 0.5), 2.73, z) * ang(0, seed:NextNumber(-20, 20), 0), ({rgb(250, 250, 244), rgb(120, 170, 220), rgb(240, 190, 80)})[seed:NextInteger(1, 3)], M.SmoothPlastic, d) end
		if r > 0.7 then part("Trousse", Vector3.new(0.9, 0.3, 0.35), CFrame.new(x - 0.7, 2.85, z - 0.5), rgb(220, 120, 150), M.Fabric, d) end
	end
end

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
