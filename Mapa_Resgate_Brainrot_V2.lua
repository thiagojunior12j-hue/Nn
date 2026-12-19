--!strict
-- RESGATE OS BRAINROTS - MAPA V2
-- Script completo de construção do mapa.
-- Coloque em ServerScriptService como Script.
-- Gera 4 bases individuais, 4 biomas, praça, loja e NPC com ProximityPrompt.
-- Somente cenário e atribuição de spawn: não implementa economia nem resgate ainda.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local ROOT_NAME = "MapaResgateBrainrot"
local MAX_PLAYERS = 4
local rng = Random.new(240617)

local old = Workspace:FindFirstChild(ROOT_NAME)
if old then old:Destroy() end

local root = Instance.new("Folder")
root.Name = ROOT_NAME
root.Parent = Workspace

local function folder(name: string, parent: Instance?): Folder
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent or root
	return f
end

local function part(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material?,
	shape: Enum.PartType?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end

local function ball(parent: Instance, name: string, size: Vector3, pos: Vector3, color: Color3, material: Enum.Material?): Part
	return part(parent, name, size, CFrame.new(pos), color, material, Enum.PartType.Ball)
end

local function label(parent: Instance, name: string, text: string, cf: CFrame, size: Vector3)
	local board = part(parent, name, size, cf, Color3.fromRGB(42, 34, 29), Enum.Material.WoodPlanks)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.LightInfluence = 0
	gui.Parent = board
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = text
	t.TextColor3 = Color3.fromRGB(255, 244, 220)
	t.TextScaled = true
	t.Font = Enum.Font.GothamBlack
	t.Parent = gui
	return board
end

local function path(parent: Instance, name: string, a: Vector3, b: Vector3, width: number, color: Color3)
	local mid = (a + b) / 2
	local delta = b - a
	local p = part(parent, name, Vector3.new(width, 1, delta.Magnitude), CFrame.lookAt(mid, b), color, Enum.Material.Cobblestone)
	return p
end

local function nonPhysical(p: BasePart)
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
end

-- Iluminação geral: visual natural, sem excesso de luzes e efeitos.
Lighting.ClockTime = 14.2
Lighting.Brightness = 2.2
Lighting.Ambient = Color3.fromRGB(115, 119, 128)
Lighting.OutdoorAmbient = Color3.fromRGB(145, 148, 155)
Lighting.EnvironmentDiffuseScale = 0.45
Lighting.EnvironmentSpecularScale = 0.35

local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmosphere.Density = 0.22
atmosphere.Offset = 0.1
atmosphere.Color = Color3.fromRGB(205, 220, 235)
atmosphere.Decay = Color3.fromRGB(110, 125, 145)
atmosphere.Glare = 0.12
atmosphere.Haze = 1.2
atmosphere.Parent = Lighting

-- TERRENO BASE E ORGANIZAÇÃO
local terrainFolder = folder("00_Terreno")
part(terrainFolder, "IlhaPrincipal", Vector3.new(760, 12, 760), CFrame.new(0, -7, 0),
	Color3.fromRGB(75, 91, 66), Enum.Material.Ground)

-- PRAÇA CENTRAL
local hub = folder("01_PracaCentral")
part(hub, "PisoCircular", Vector3.new(112, 3, 112), CFrame.new(0, -0.5, 0),
	Color3.fromRGB(151, 143, 128), Enum.Material.Cobblestone, Enum.PartType.Cylinder)
part(hub, "AnelInterno", Vector3.new(58, 1, 58), CFrame.new(0, 1.5, 0),
	Color3.fromRGB(91, 124, 84), Enum.Material.Grass, Enum.PartType.Cylinder)
part(hub, "FonteBase", Vector3.new(15, 2, 15), CFrame.new(0, 2.8, 0),
	Color3.fromRGB(100, 112, 119), Enum.Material.Slate, Enum.PartType.Cylinder)
part(hub, "FonteAgua", Vector3.new(10, 1, 10), CFrame.new(0, 4.1, 0),
	Color3.fromRGB(65, 170, 205), Enum.Material.Glass, Enum.PartType.Cylinder)
part(hub, "FontePilar", Vector3.new(2, 5, 2), CFrame.new(0, 6.5, 0),
	Color3.fromRGB(190, 190, 180), Enum.Material.Marble, Enum.PartType.Cylinder)

-- Canteiros e bancos da praça
for i = 1, 8 do
	local angle = math.rad(i * 45)
	local x, z = math.cos(angle) * 43, math.sin(angle) * 43
	part(hub, "CanteiroBorda", Vector3.new(13, 1.5, 8),
		CFrame.new(x, 1, z) * CFrame.Angles(0, -angle, 0),
		Color3.fromRGB(102, 76, 52), Enum.Material.WoodPlanks)
	ball(hub, "ArbustoDecorativo", Vector3.new(8, 4, 6), Vector3.new(x, 3.4, z),
		Color3.fromRGB(54, 111, 58), Enum.Material.Grass)
end
label(hub, "PlacaCentral", "CENTRO DE RESGATE", CFrame.new(0, 9, -53), Vector3.new(35, 7, 1))

-- LOJA FÍSICA COM NPC
local shop = folder("02_LojaFisica")
local shopCenter = Vector3.new(0, 0, -79)
part(shop, "PisoLoja", Vector3.new(43, 2, 32), CFrame.new(shopCenter + Vector3.new(0, 1, 0)),
	Color3.fromRGB(107, 77, 52), Enum.Material.WoodPlanks)
part(shop, "ParedeFundo", Vector3.new(43, 18, 2), CFrame.new(shopCenter + Vector3.new(0, 10, -15)),
	Color3.fromRGB(133, 91, 57), Enum.Material.WoodPlanks)
part(shop, "ParedeEsquerda", Vector3.new(2, 18, 32), CFrame.new(shopCenter + Vector3.new(-20.5, 10, 0)),
	Color3.fromRGB(133, 91, 57), Enum.Material.WoodPlanks)
part(shop, "ParedeDireita", Vector3.new(2, 18, 32), CFrame.new(shopCenter + Vector3.new(20.5, 10, 0)),
	Color3.fromRGB(133, 91, 57), Enum.Material.WoodPlanks)
part(shop, "Telhado", Vector3.new(49, 3, 38), CFrame.new(shopCenter + Vector3.new(0, 20, 0)),
	Color3.fromRGB(70, 48, 38), Enum.Material.WoodPlanks)
part(shop, "VigaFrontal", Vector3.new(43, 2, 2), CFrame.new(shopCenter + Vector3.new(0, 17, 15)),
	Color3.fromRGB(76, 48, 33), Enum.Material.Wood)
label(shop, "LetreiroLoja", "MELHORIAS", CFrame.new(0, 14, -95), Vector3.new(25, 6, 1))
part(shop, "Balcao", Vector3.new(20, 4, 4), CFrame.new(0, 4, -76),
	Color3.fromRGB(83, 53, 34), Enum.Material.WoodPlanks)
part(shop, "Prateleira", Vector3.new(18, 1, 2), CFrame.new(0, 11, -92),
	Color3.fromRGB(95, 62, 39), Enum.Material.Wood)

local npc = Instance.new("Model")
npc.Name = "NPC_Vendedor"
npc.Parent = shop
local npcRoot = part(npc, "HumanoidRootPart", Vector3.new(2, 2, 1), CFrame.new(0, 5, -83),
	Color3.fromRGB(255, 255, 255), Enum.Material.SmoothPlastic)
npcRoot.Transparency = 1
nonPhysical(npcRoot)
local torso = part(npc, "Torso", Vector3.new(3.2, 4, 1.7), CFrame.new(0, 7, -83),
	Color3.fromRGB(42, 105, 164), Enum.Material.Fabric)
local head = ball(npc, "Head", Vector3.new(2.3, 2.3, 2.3), Vector3.new(0, 10.2, -83),
	Color3.fromRGB(235, 190, 150), Enum.Material.SmoothPlastic)
part(npc, "Hair", Vector3.new(2.4, 0.7, 2.4), CFrame.new(0, 11.2, -83),
	Color3.fromRGB(67, 42, 28), Enum.Material.SmoothPlastic)
for _, x in {-0.48, 0.48} do
	ball(npc, "Olho", Vector3.new(0.22, 0.28, 0.12), Vector3.new(x, 10.25, -81.88),
		Color3.fromRGB(25, 25, 25), Enum.Material.SmoothPlastic)
end
for _, x in {-1.15, 1.15} do
	part(npc, "Braco", Vector3.new(0.9, 3.4, 1), CFrame.new(x, 7.1, -83),
		Color3.fromRGB(235, 190, 150), Enum.Material.SmoothPlastic)
	part(npc, "Perna", Vector3.new(1.1, 3, 1.2), CFrame.new(x * 0.55, 3.5, -83),
		Color3.fromRGB(42, 43, 52), Enum.Material.SmoothPlastic)
end
local prompt = Instance.new("ProximityPrompt")
prompt.Name = "AbrirLojaPrompt"
prompt.ActionText = "Abrir loja"
prompt.ObjectText = "Vendedor de melhorias"
prompt.HoldDuration = 0
prompt.MaxActivationDistance = 12
prompt.RequiresLineOfSight = false
prompt.Parent = torso

-- CAMINHOS PRINCIPAIS PARA CADA BIOMA
local paths = folder("03_Caminhos")
path(paths, "CaminhoFloresta", Vector3.new(0, 0, -52), Vector3.new(0, 0, -184), 20, Color3.fromRGB(151, 125, 91))
path(paths, "CaminhoGelo", Vector3.new(52, 0, 0), Vector3.new(184, 0, 0), 20, Color3.fromRGB(151, 125, 91))
path(paths, "CaminhoVulcao", Vector3.new(0, 0, 52), Vector3.new(0, 0, 184), 20, Color3.fromRGB(151, 125, 91))
path(paths, "CaminhoDeserto", Vector3.new(-52, 0, 0), Vector3.new(-184, 0, 0), 20, Color3.fromRGB(151, 125, 91))

-- BIOMA 1: FLORESTA
local forest = folder("04_Bioma_Floresta")
part(forest, "SoloFloresta", Vector3.new(150, 5, 150), CFrame.new(0, -2, -260),
	Color3.fromRGB(70, 112, 58), Enum.Material.Grass)
-- Clareira e trilha de terra
part(forest, "TrilhaTerra", Vector3.new(16, 0.7, 125), CFrame.new(0, 0.7, -260),
	Color3.fromRGB(143, 103, 67), Enum.Material.Ground)
-- Árvore com tronco, raízes, galhos e copas sobrepostas; detalhes não colidem.
local function tree(x: number, z: number, scale: number)
	local model = folder("Arvore", forest)
	part(model, "Tronco", Vector3.new(3.8, 17, 3.8) * scale,
		CFrame.new(x, 8.5 * scale, z), Color3.fromRGB(91, 57, 34), Enum.Material.Wood, Enum.PartType.Cylinder)
	for j = 1, 4 do
		local angle = math.rad(j * 90 + 25)
		local rootPos = Vector3.new(x + math.cos(angle) * 2.2 * scale, 1.1 * scale, z + math.sin(angle) * 2.2 * scale)
		local rootPart = part(model, "Raiz", Vector3.new(1.5, 1.3, 5) * scale,
			CFrame.new(rootPos) * CFrame.Angles(0, -angle, math.rad(16)),
			Color3.fromRGB(99, 62, 36), Enum.Material.Wood)
		nonPhysical(rootPart)
	end
	for j = 1, 3 do
		local branch = part(model, "Galho", Vector3.new(1.2, 1.2, 7) * scale,
			CFrame.new(x + (j - 2) * 2 * scale, 10 * scale, z) * CFrame.Angles(0, 0, math.rad((j - 2) * 24)),
			Color3.fromRGB(91, 57, 34), Enum.Material.Wood)
		nonPhysical(branch)
	end
	local crownColors = {
		Color3.fromRGB(39, 105, 47), Color3.fromRGB(48, 125, 53),
		Color3.fromRGB(61, 139, 59), Color3.fromRGB(45, 116, 48)
	}
	for j = 1, 7 do
		local ox = rng:NextNumber(-5, 5) * scale
		local oz = rng:NextNumber(-4, 4) * scale
		local oy = rng:NextNumber(13, 18) * scale
		local size = rng:NextNumber(7, 10) * scale
		local leaf = ball(model, "CopaDensa", Vector3.new(size * 1.2, size, size),
			Vector3.new(x + ox, oy, z + oz), crownColors[rng:NextInteger(1, #crownColors)], Enum.Material.Grass)
		nonPhysical(leaf)
	end
end
for i = 1, 22 do
	local x = rng:NextNumber(-65, 65)
	local z = rng:NextNumber(-322, -198)
	if math.abs(x) > 13 then tree(x, z, rng:NextNumber(0.8, 1.15)) end
end
for i = 1, 30 do
	local x = rng:NextNumber(-69, 69)
	local z = rng:NextNumber(-329, -191)
	local size = rng:NextNumber(2, 5)
	local bush = ball(forest, "Moita", Vector3.new(size * 1.5, size, size),
		Vector3.new(x, 1, z), Color3.fromRGB(48, rng:NextInteger(95, 125), 43), Enum.Material.Grass)
	nonPhysical(bush)
end
for i = 1, 15 do
	local x, z = rng:NextNumber(-68, 68), rng:NextNumber(-325, -195)
	local rock = ball(forest, "PedraMusgosa", Vector3.new(rng:NextNumber(3, 8), rng:NextNumber(2, 5), rng:NextNumber(3, 7)),
		Vector3.new(x, 1, z), Color3.fromRGB(91, 100, 83), Enum.Material.Rock)
end
label(forest, "PlacaBioma", "FLORESTA", CFrame.new(0, 10, -181), Vector3.new(30, 7, 1))

-- BIOMA 2: MONTANHAS GELADAS
local ice = folder("05_Bioma_MontanhasGeladas")
part(ice, "PlanicieNevada", Vector3.new(150, 5, 150), CFrame.new(260, -2, 0),
	Color3.fromRGB(218, 232, 239), Enum.Material.Snow)
-- Montanhas em grupos, com faces rochosas e neve nos cumes.
local peaks = {
	{205, -38, 58, 86}, {260, -12, 70, 112}, {305, 38, 54, 83},
	{216, 48, 43, 67}, {302, -48, 38, 61}
}
for index, peak in ipairs(peaks) do
	local x, z, width, height = peak[1], peak[2], peak[3], peak[4]
	local rock = part(ice, "MassaMontanha", Vector3.new(width, height, width),
		CFrame.new(x, height / 2 - 1, z) * CFrame.Angles(0, math.rad(index * 19), 0),
		Color3.fromRGB(76, 96, 111), Enum.Material.Rock, Enum.PartType.Ball)
	local cap = part(ice, "CumeNevado", Vector3.new(width * 0.66, height * 0.45, width * 0.66),
		CFrame.new(x, height * 0.77, z) * CFrame.Angles(0, math.rad(index * 19), 0),
		Color3.fromRGB(239, 247, 250), Enum.Material.Snow, Enum.PartType.Ball)
	nonPhysical(cap)
end
-- Pinheiros baixos e pedras de gelo na entrada
for i = 1, 12 do
	local x = rng:NextNumber(190, 330)
	local z = rng:NextNumber(-68, 68)
	local trunk = part(ice, "PinheiroTronco", Vector3.new(1.8, 8, 1.8), CFrame.new(x, 4, z),
		Color3.fromRGB(89, 65, 47), Enum.Material.Wood, Enum.PartType.Cylinder)
	for layer = 1, 3 do
		local cone = part(ice, "CamadaPinheiro", Vector3.new(7 - layer, 5, 7 - layer),
			CFrame.new(x, 7 + layer * 2.3, z), Color3.fromRGB(43, 91, 88), Enum.Material.Grass, Enum.PartType.Ball)
		nonPhysical(cone)
	end
end
for i = 1, 18 do
	local crystal = part(ice, "CristalDeGelo", Vector3.new(2.5, rng:NextNumber(5, 11), 2.5),
		CFrame.new(rng:NextNumber(190, 330), 3, rng:NextNumber(-70, 70)) * CFrame.Angles(0, 0, math.rad(rng:NextNumber(-12, 12))),
		Color3.fromRGB(125, 218, 240), Enum.Material.Glass)
	crystal.Transparency = 0.18
	nonPhysical(crystal)
end
label(ice, "PlacaBioma", "MONTANHAS GELADAS", CFrame.new(260, 10, -82), Vector3.new(42, 7, 1))

-- BIOMA 3: VULCÃO
local volcano = folder("06_Bioma_Vulcao")
part(volcano, "PlanicieBasaltica", Vector3.new(150, 5, 150), CFrame.new(0, -2, 260),
	Color3.fromRGB(52, 48, 45), Enum.Material.Basalt)
-- Montanha cônica em camadas, não um bloco quadrado.
local volcanicLayers = {
	{128, 22, 0}, {108, 25, 13}, {88, 24, 27}, {68, 23, 41}, {49, 18, 54}
}
for i, layer in ipairs(volcanicLayers) do
	part(volcano, "EncostaVulcanica", Vector3.new(layer[1], layer[2], layer[1]),
		CFrame.new(0, layer[2] / 2 + layer[3], 260),
		i % 2 == 0 and Color3.fromRGB(61, 49, 43) or Color3.fromRGB(77, 57, 47),
		Enum.Material.Basalt, Enum.PartType.Cylinder)
end
-- Anel escuro da cratera e lago de lava recuado.
part(volcano, "BordaCratera", Vector3.new(48, 8, 48), CFrame.new(0, 66, 260),
	Color3.fromRGB(35, 31, 29), Enum.Material.Basalt, Enum.PartType.Cylinder)
local lava = part(volcano, "LagoDeLava", Vector3.new(34, 1.5, 34), CFrame.new(0, 70, 260),
	Color3.fromRGB(255, 79, 8), Enum.Material.Neon, Enum.PartType.Cylinder)
local lavaLight = Instance.new("PointLight")
lavaLight.Color = Color3.fromRGB(255, 83, 15)
lavaLight.Brightness = 2
lavaLight.Range = 34
lavaLight.Parent = lava
-- Fendas de lava escorrendo pela encosta.
for i = 1, 5 do
	local angle = math.rad(i * 72)
	local x, z = math.cos(angle) * 31, 260 + math.sin(angle) * 31
	local stream = part(volcano, "VeioDeLava", Vector3.new(4, 0.8, 33),
		CFrame.new(x, 13, z) * CFrame.Angles(0, -angle, math.rad(-12)),
		Color3.fromRGB(255, 91, 9), Enum.Material.Neon)
	nonPhysical(stream)
end
for i = 1, 28 do
	local rock = ball(volcano, "RochaVulcanica",
		Vector3.new(rng:NextNumber(3, 9), rng:NextNumber(2, 6), rng:NextNumber(3, 8)),
		Vector3.new(rng:NextNumber(-70, 70), 1, 260 + rng:NextNumber(-70, 70)),
		Color3.fromRGB(43, 39, 37), Enum.Material.Basalt)
end
label(volcano, "PlacaBioma", "VULCÃO", CFrame.new(0, 10, 177), Vector3.new(27, 7, 1))

-- BIOMA 4: DESERTO
local desert = folder("07_Bioma_Deserto")
part(desert, "SoloArenoso", Vector3.new(150, 5, 150), CFrame.new(-260, -2, 0),
	Color3.fromRGB(222, 184, 120), Enum.Material.Sand)
-- Dunas alongadas, com volumes ovais e tons variados.
for i = 1, 18 do
	local x = rng:NextNumber(-330, -190)
	local z = rng:NextNumber(-72, 72)
	local dune = ball(desert, "DunaDeAreia",
		Vector3.new(rng:NextNumber(24, 42), rng:NextNumber(8, 15), rng:NextNumber(18, 32)),
		Vector3.new(x, 0, z),
		i % 2 == 0 and Color3.fromRGB(232, 194, 130) or Color3.fromRGB(210, 166, 99),
		Enum.Material.Sand)
end
-- Arcos e paredões de arenito para dar silhueta ao bioma.
for i = 1, 8 do
	local x = rng:NextNumber(-330, -190)
	local z = rng:NextNumber(-65, 65)
	local h = rng:NextNumber(12, 24)
	part(desert, "PilarArenito", Vector3.new(rng:NextNumber(7, 13), h, rng:NextNumber(7, 13)),
		CFrame.new(x, h / 2, z), Color3.fromRGB(164, 104, 65), Enum.Material.Sandstone)
end
-- Oásis com margem de pedra, água e palmeiras detalhadas.
part(desert, "MargemOasis", Vector3.new(43, 2, 35), CFrame.new(-260, 1, 0),
	Color3.fromRGB(157, 117, 70), Enum.Material.Sandstone, Enum.PartType.Cylinder)
local oasis = part(desert, "LagoOasis", Vector3.new(33, 1, 26), CFrame.new(-260, 2.2, 0),
	Color3.fromRGB(43, 150, 194), Enum.Material.Glass, Enum.PartType.Cylinder)
oasis.Transparency = 0.18
for i = 1, 5 do
	local angle = math.rad(i * 72)
	local x, z = -260 + math.cos(angle) * 23, math.sin(angle) * 19
	part(desert, "TroncoPalmeira", Vector3.new(2.2, 14, 2.2), CFrame.new(x, 7, z),
		Color3.fromRGB(117, 78, 45), Enum.Material.Wood, Enum.PartType.Cylinder)
	for leaf = 1, 6 do
		local rot = math.rad(leaf * 60)
		local frond = part(desert, "FolhaPalmeira", Vector3.new(2.4, 0.8, 12),
			CFrame.new(x + math.cos(rot) * 3, 14, z + math.sin(rot) * 3) * CFrame.Angles(0, -rot, math.rad(12)),
			Color3.fromRGB(57, 119, 54), Enum.Material.Grass)
		nonPhysical(frond)
	end
end
label(desert, "PlacaBioma", "DESERTO", CFrame.new(-260, 10, -83), Vector3.new(27, 7, 1))

-- QUATRO BASES MULTINÍVEL, COM CERCADO E SLOTS
local basesFolder = folder("08_BasesDosJogadores")
local baseColors = {
	Color3.fromRGB(61, 151, 235),
	Color3.fromRGB(230, 91, 76),
	Color3.fromRGB(88, 185, 112),
	Color3.fromRGB(164, 111, 220)
}
local basePositions = {
	Vector3.new(-91, 0, -91),
	Vector3.new(91, 0, -91),
	Vector3.new(-91, 0, 91),
	Vector3.new(91, 0, 91)
}
local baseSpawns: { [number]: BasePart } = {}
local baseSlots: { [number]: Folder } = {}

local function makeBase(index: number)
	local center = basePositions[index]
	local accent = baseColors[index]
	local base = folder("Base_" .. index, basesFolder)
	base:SetAttribute("BaseId", index)
	base:SetAttribute("OwnerUserId", 0)

	-- Plataforma com borda reforçada
	part(base, "Fundacao", Vector3.new(66, 3, 62), CFrame.new(center + Vector3.new(0, 0, 0)),
		Color3.fromRGB(63, 66, 72), Enum.Material.Concrete)
	part(base, "PisoPrincipal", Vector3.new(62, 1, 58), CFrame.new(center + Vector3.new(0, 2, 0)),
		Color3.fromRGB(128, 130, 132), Enum.Material.Concrete)

	-- Estrutura traseira da base, com dois andares visuais
	part(base, "ParedeFundo", Vector3.new(62, 17, 2), CFrame.new(center + Vector3.new(0, 10, -29)),
		Color3.fromRGB(65, 68, 75), Enum.Material.Metal)
	part(base, "ColunaEsquerda", Vector3.new(3, 18, 3), CFrame.new(center + Vector3.new(-29, 10, -27)),
		accent, Enum.Material.Metal)
	part(base, "ColunaDireita", Vector3.new(3, 18, 3), CFrame.new(center + Vector3.new(29, 10, -27)),
		accent, Enum.Material.Metal)
	part(base, "VigaSuperior", Vector3.new(62, 2, 3), CFrame.new(center + Vector3.new(0, 19, -28)),
		accent, Enum.Material.Metal)

	-- Cercado externo: laterais e fundo; abertura frontal com portão.
	for _, data in {
		{"CercaEsquerda", Vector3.new(1.5, 7, 58), Vector3.new(-32, 6, 0)},
		{"CercaDireita", Vector3.new(1.5, 7, 58), Vector3.new(32, 6, 0)},
		{"CercaFundo", Vector3.new(64, 7, 1.5), Vector3.new(0, 6, 30)}
	} do
		part(base, data[1], data[2], CFrame.new(center + data[3]), accent, Enum.Material.Metal)
	end
	part(base, "PortaoFrontal", Vector3.new(15, 7, 1.5), CFrame.new(center + Vector3.new(0, 6, -30)),
		Color3.fromRGB(220, 190, 110), Enum.Material.Metal)

	-- Placa e iluminação da base
	label(base, "PlacaBase", "BASE " .. index, CFrame.new(center + Vector3.new(0, 17, -31)),
		Vector3.new(18, 5, 1))
	local lamp = part(base, "Luminaria", Vector3.new(2, 1, 2), CFrame.new(center + Vector3.new(0, 20, -25)),
		Color3.fromRGB(255, 232, 160), Enum.Material.Neon)
	nonPhysical(lamp)

	-- 8 plataformas de exposição no piso térreo.
	local slots = folder("Slots", base)
	baseSlots[index] = slots
	local slotIndex = 0
	for row = 1, 2 do
		for col = 1, 4 do
			slotIndex += 1
			local x = (col - 2.5) * 13
			local z = if row == 1 then -10 else 12
			local pad = part(slots, "Slot_" .. slotIndex, Vector3.new(10, 1, 11),
				CFrame.new(center + Vector3.new(x, 3, z)),
				Color3.fromRGB(83, 88, 94), Enum.Material.Metal)
			part(slots, "BordaSlot_" .. slotIndex, Vector3.new(10.4, 0.35, 0.5),
				CFrame.new(center + Vector3.new(x, 3.7, z - 5.3)), accent, Enum.Material.Neon)
			pad:SetAttribute("SlotNumber", slotIndex)
			pad:SetAttribute("Occupied", false)
		end
	end

	-- Segundo andar pronto para expansão; escada lateral de acesso.
	part(base, "PisoSegundoAndar", Vector3.new(48, 2, 22),
		CFrame.new(center + Vector3.new(0, 17, 14)), Color3.fromRGB(93, 98, 106), Enum.Material.Metal)
	part(base, "GuardaCorpoSuperior", Vector3.new(48, 2, 1),
		CFrame.new(center + Vector3.new(0, 19, 25)), accent, Enum.Material.Metal)
	for step = 1, 7 do
		part(base, "Degrau_" .. step, Vector3.new(12, 1, 4),
			CFrame.new(center + Vector3.new(22, 3 + step * 2, 19 - step * 4)),
			Color3.fromRGB(105, 109, 115), Enum.Material.Metal)
	end
	label(base, "PlacaExpansao", "ANDAR 2", CFrame.new(center + Vector3.new(0, 21, 25)),
		Vector3.new(16, 4, 1))

	-- Spawn neutro: o script teleporta o dono da base para este ponto.
	local spawn = part(base, "Spawn_Base_" .. index, Vector3.new(8, 1, 8),
		CFrame.new(center + Vector3.new(0, 3.5, -20)),
		accent, Enum.Material.Neon)
	spawn:SetAttribute("BaseSpawn", index)
	baseSpawns[index] = spawn

	return base
end

for i = 1, MAX_PLAYERS do
	makeBase(i)
end

-- ATRIBUIÇÃO DE BASE E SPAWN POR JOGADOR (sem depender de Teams/TeamColor).
local playerBase: { [Player]: number } = {}
local function freeBase(): number?
	for i = 1, MAX_PLAYERS do
		local owner = basesFolder:FindFirstChild("Base_" .. i)
		if owner and owner:GetAttribute("OwnerUserId") == 0 then
			return i
		end
	end
	return nil
end

local function sendToOwnBase(player: Player, character: Model)
	local index = playerBase[player]
	if not index then return end
	local spawn = baseSpawns[index]
	if not spawn then return end
	local rootPart = character:WaitForChild("HumanoidRootPart", 10)
	if rootPart and rootPart:IsA("BasePart") then
		character:PivotTo(spawn.CFrame + Vector3.new(0, 4, 0))
	end
end

local function setupPlayer(player: Player)
	if playerBase[player] then return end
	local index = freeBase()
	if not index then
		warn("Servidor cheio: não há base livre para " .. player.Name)
		return
	end
	playerBase[player] = index
	local base = basesFolder:FindFirstChild("Base_" .. index)
	if base then base:SetAttribute("OwnerUserId", player.UserId) end
	player:SetAttribute("BaseId", index)

	player.CharacterAdded:Connect(function(character)
		sendToOwnBase(player, character)
	end)
	if player.Character then
		task.defer(sendToOwnBase, player, player.Character)
	end
end

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(function(player)
	local index = playerBase[player]
	if index then
		local base = basesFolder:FindFirstChild("Base_" .. index)
		if base then base:SetAttribute("OwnerUserId", 0) end
		playerBase[player] = nil
	end
end)
for _, player in Players:GetPlayers() do
	task.defer(setupPlayer, player)
end

print("==============================================")
print("RESGATE OS BRAINROTS - MAPA V2 GERADO")
print("4 bases multinível, 8 slots por base e spawns próprios")
print("Praça central, loja com vendedor e 4 biomas detalhados")
print("Cenário ancorado e detalhes decorativos sem colisão")
print("==============================================")
