-- Aspecto de los 14 enemigos. Cada pieza: { forma, tamano, posicion, color, material, rotacion, transparencia }
-- Origen en el suelo, mirando hacia -Z.
local EnemyBuilder = {}

local V, RGB = Vector3.new, Color3.fromRGB
local M = Enum.Material

local salt, brass, dark, bone = RGB(214, 226, 226), RGB(168, 126, 62), RGB(26, 30, 36), RGB(220, 210, 184)
local rust, rope, paper, cork = RGB(116, 66, 44), RGB(170, 142, 96), RGB(232, 226, 206), RGB(188, 142, 94)
local cold = RGB(150, 230, 225)

local S: { [string]: { any } } = {
	salitre = { -- figura de sal que se deshace por abajo
		{ "cyl", V(1, 5, 5), V(0, 0.4, 0), salt, M.Salt }, { "cyl", V(3.4, 3, 3), V(0, 2.2, 0), salt, M.Salt }, { "cyl", V(2.4, 2, 2), V(0, 4.8, 0), salt, M.Salt },
		{ "ball", V(2, 2, 2), V(0, 6.8, 0), salt, M.Salt }, { "box", V(0.5, 3.8, 0.5), V(-1.6, 4, -0.8), salt, M.Salt, V(35, 0, -12) }, { "box", V(0.5, 3.8, 0.5), V(1.6, 4, -0.8), salt, M.Salt, V(35, 0, 12) },
		{ "ball", V(0.5, 0.5, 0.5), V(-0.42, 6.9, -0.85), dark, M.Neon }, { "ball", V(0.5, 0.5, 0.5), V(0.42, 6.9, -0.85), dark, M.Neon }, { "box", V(2.6, 3, 0.4), V(0, 6, 0.8), RGB(180, 204, 206), M.Salt },
	},
	buzo = { -- traje de buzo vacio
		{ "box", V(3, 3.4, 2), V(0, 4.4, 0), RGB(96, 88, 70), M.Fabric }, { "ball", V(3, 3, 3), V(0, 7.5, 0), brass, M.Metal }, { "cyl", V(0.5, 1.8, 1.8), V(0, 7.5, -1.35), dark, M.Glass, V(0, 90, 0) },
		{ "cyl", V(0.6, 3, 3), V(0, 6.2, 0), brass, M.Metal, V(0, 0, 90) }, { "box", V(1.2, 3.6, 1.4), V(-0.85, 1.8, 0), RGB(84, 78, 62), M.Fabric }, { "box", V(1.2, 3.6, 1.4), V(0.85, 1.8, 0), RGB(84, 78, 62), M.Fabric },
		{ "box", V(1.4, 0.8, 2.2), V(-0.85, 0.4, -0.3), dark, M.Metal }, { "box", V(1.4, 0.8, 2.2), V(0.85, 0.4, -0.3), dark, M.Metal }, { "box", V(1, 3.4, 1), V(-2, 4.4, 0), RGB(84, 78, 62), M.Fabric }, { "box", V(1, 3.4, 1), V(2, 4.6, -0.8), RGB(84, 78, 62), M.Fabric, V(50, 0, 0) },
		{ "cyl", V(5, 0.5, 0.5), V(1.2, 8, 2.2), dark, M.Fabric, V(0, 60, 40) },
	},
	contramaestre = { -- abrigo sin cabeza con silbato
		{ "box", V(2.8, 4.6, 1.6), V(0, 4.6, 0), RGB(34, 48, 66), M.Fabric }, { "box", V(3.4, 2.2, 2), V(0, 1.7, 0), RGB(28, 40, 56), M.Fabric }, { "box", V(2.4, 0.9, 1.8), V(0, 7.2, 0.1), RGB(28, 40, 56), M.Fabric },
		{ "cyl", V(0.5, 2.6, 2.6), V(0, 9, 0), RGB(30, 34, 42), M.Fabric, V(0, 0, 80) }, { "box", V(0.8, 3.8, 0.8), V(-1.9, 4.6, 0), RGB(34, 48, 66), M.Fabric }, { "box", V(0.8, 3.4, 0.8), V(1.5, 6, -1.2), RGB(34, 48, 66), M.Fabric, V(110, 0, -14) },
		{ "cyl", V(0.9, 0.5, 0.5), V(0.7, 7.9, -1.9), brass, M.Metal, V(0, 90, 0) }, { "ball", V(0.3, 0.3, 0.3), V(0, 5.6, -0.85), brass, M.Metal }, { "ball", V(0.3, 0.3, 0.3), V(0, 4.6, -0.85), brass, M.Metal },
	},
	gaviotas = { -- una sola: el servidor crea la bandada
		{ "ball", V(1.6, 1.6, 1.6), V(0, 0, 0), bone, M.Fabric }, { "box", V(1, 0.9, 2), V(0, 0, 0.8), bone, M.Fabric }, { "box", V(4, 0.2, 1.3), V(-2.2, 0.4, 0.2), RGB(150, 154, 156), M.Fabric, V(0, 0, -16) }, { "box", V(4, 0.2, 1.3), V(2.2, 0.4, 0.2), RGB(150, 154, 156), M.Fabric, V(0, 0, 16) },
		{ "box", V(0.4, 0.4, 1.3), V(0, -0.1, -1.2), RGB(210, 130, 50) }, { "box", V(1.5, 0.35, 0.5), V(0, 0.3, -0.6), dark, M.Fabric },
	},
	percebe = {
		{ "ball", V(4, 4, 4), V(-1.6, 3.4, 1), RGB(120, 124, 116), M.Slate }, { "ball", V(3.2, 3.2, 3.2), V(1.8, 4, 1.2), RGB(132, 134, 124), M.Slate }, { "cyl", V(1.8, 1.4, 1.4), V(-1.8, 5.6, 0.6), bone, M.Slate, V(0, 0, 100) }, { "cyl", V(1.6, 1.2, 1.2), V(1.4, 5.8, 0.6), bone, M.Slate, V(0, 0, 70) },
		{ "cyl", V(1.4, 1.6, 1.6), V(0, 3.2, -1), bone, M.Slate, V(0, 90, 0) }, { "ball", V(0.9, 0.9, 0.9), V(0, 3.2, -1.7), cold, M.Neon }, { "ball", V(0.6, 0.6, 0.6), V(-2.2, 3.8, -0.9), cold, M.Neon }, { "ball", V(0.6, 0.6, 0.6), V(2.1, 4.6, -0.4), cold, M.Neon },
	},
	red = {
		{ "box", V(11, 0.2, 0.25), V(0, 0, -4), rope, M.Fabric }, { "box", V(11, 0.2, 0.25), V(0, -0.5, -1.4), rope, M.Fabric }, { "box", V(11, 0.2, 0.25), V(0, -0.5, 1.4), rope, M.Fabric }, { "box", V(11, 0.2, 0.25), V(0, 0, 4), rope, M.Fabric },
		{ "box", V(0.25, 0.2, 10), V(-4.5, 0, 0), rope, M.Fabric }, { "box", V(0.25, 0.2, 10), V(-1.5, -0.4, 0), rope, M.Fabric }, { "box", V(0.25, 0.2, 10), V(1.5, -0.4, 0), rope, M.Fabric }, { "box", V(0.25, 0.2, 10), V(4.5, 0, 0), rope, M.Fabric },
		{ "ball", V(2.2, 2.2, 2.2), V(0, -1.2, 0), dark, M.Fabric }, { "ball", V(0.5, 0.5, 0.5), V(-0.5, -1.7, -0.8), cold, M.Neon }, { "ball", V(0.5, 0.5, 0.5), V(0.5, -1.7, -0.8), cold, M.Neon },
	},
	papel = { -- silueta plegada con cintas de telegrafo
		{ "box", V(2.8, 4.2, 0.12), V(0, 4.4, 0), paper }, { "box", V(1.9, 2.1, 0.12), V(0, 7.6, -0.1), paper, nil, V(0, 0, 5) }, { "box", V(0.7, 3.8, 0.12), V(-1.8, 4.4, -0.3), paper, nil, V(16, 0, -14) }, { "box", V(0.7, 3.8, 0.12), V(1.8, 4.4, -0.3), paper, nil, V(16, 0, 14) },
		{ "box", V(0.9, 2.6, 0.12), V(-0.7, 1.3, 0), paper }, { "box", V(0.9, 2.6, 0.12), V(0.7, 1.3, 0), paper }, { "box", V(0.7, 0.12, 0.05), V(-0.4, 7.9, -0.2), dark }, { "box", V(0.18, 0.18, 0.05), V(0.45, 7.9, -0.2), dark }, { "box", V(1, 0.12, 0.05), V(0, 7.1, -0.2), dark },
		{ "box", V(0.4, 7, 0.06), V(1.2, 4, 0.5), RGB(214, 200, 160), nil, V(10, 30, 30) }, { "box", V(0.4, 6, 0.06), V(-1.3, 4, 0.5), RGB(214, 200, 160), nil, V(-8, -20, -34) },
	},
	luz = { { "ball", V(2, 2, 2), V(0, 7, 0), cold, M.Neon }, { "ball", V(4.4, 4.4, 4.4), V(0, 7, 0), cold, M.ForceField, nil, 0.5 }, { "box", V(0.5, 7, 0.5), V(0, 3.4, 0.6), dark, M.Fabric }, { "box", V(2.4, 5.6, 0.5), V(0, 3, 1), dark, M.Fabric, nil, 0.35 } },
	ancla = { -- encorvado bajo un ancla
		{ "box", V(3, 2.4, 4), V(0, 4.6, 0), RGB(58, 66, 62), M.Fabric, V(-18, 0, 0) }, { "ball", V(1.8, 1.8, 1.8), V(0, 4.2, -2.6), RGB(74, 82, 76), M.Slate }, { "box", V(0.9, 5, 0.9), V(-1.6, 2.4, -1.6), RGB(58, 66, 62), M.Fabric }, { "box", V(0.9, 5, 0.9), V(1.6, 2.4, -1.6), RGB(58, 66, 62), M.Fabric },
		{ "box", V(1, 3.8, 1), V(-1, 1.9, 1.4), RGB(50, 58, 54), M.Fabric }, { "box", V(1, 3.8, 1), V(1, 1.9, 1.4), RGB(50, 58, 54), M.Fabric }, { "box", V(0.8, 0.8, 8), V(0, 6.4, 1.6), rust, M.CorrodedMetal, V(12, 0, 0) }, { "box", V(5.4, 0.8, 0.8), V(0, 7, -1.4), rust, M.CorrodedMetal },
		{ "box", V(3.4, 0.9, 0.9), V(-1.5, 5.6, 5), rust, M.CorrodedMetal, V(0, -30, 0) }, { "box", V(3.4, 0.9, 0.9), V(1.5, 5.6, 5), rust, M.CorrodedMetal, V(0, 30, 0) }, { "box", V(1.2, 0.2, 0.1), V(0, 4.2, -3.5), cold, M.Neon },
	},
	corcho = {
		{ "cyl", V(1.3, 1, 1), V(0, 1.1, 0), cork, M.Sandstone, V(0, 0, 90) }, { "ball", V(1.1, 1.1, 1.1), V(0, 2.2, 0), cork, M.Sandstone }, { "cyl", V(0.3, 1.2, 1.2), V(0, 2.75, 0), RGB(200, 78, 60), M.Fabric, V(0, 0, 90) }, { "box", V(0.12, 1.1, 0.12), V(-0.7, 1.1, 0), dark, nil, V(0, 0, -30) }, { "box", V(0.12, 1.1, 0.12), V(0.7, 1.1, 0), dark, nil, V(0, 0, 30) },
		{ "box", V(0.12, 0.6, 0.12), V(-0.25, 0.3, 0), dark }, { "box", V(0.12, 0.6, 0.12), V(0.25, 0.3, 0), dark }, { "ball", V(0.24, 0.24, 0.24), V(-0.24, 2.3, -0.48), dark }, { "ball", V(0.24, 0.24, 0.24), V(0.24, 2.3, -0.48), dark }, { "box", V(0.6, 0.08, 0.05), V(0, 1.95, -0.52), RGB(150, 40, 36) },
	},
	coro = {
		{ "cyl", V(5, 2.4, 2.4), V(0, 2, 0), RGB(54, 84, 86), M.Fabric, V(0, 0, 90) }, { "ball", V(1.9, 1.9, 1.9), V(0, 5.3, 0), RGB(168, 196, 190), M.Slate }, { "ball", V(0.9, 0.9, 0.9), V(0, 4.9, -0.7), dark, M.Neon }, { "box", V(0.3, 0.12, 0.1), V(-0.4, 5.6, -0.86), dark }, { "box", V(0.3, 0.12, 0.1), V(0.4, 5.6, -0.86), dark },
		{ "box", V(0.3, 3.4, 0.15), V(-0.9, 4, 0.3), RGB(50, 96, 74), M.Grass, V(0, 0, -8) }, { "box", V(0.3, 3.8, 0.15), V(0.9, 3.8, 0.2), RGB(50, 96, 74), M.Grass, V(0, 0, 8) },
	},
	cuerda = {
		{ "cyl", V(0.5, 4, 4), V(0, 1.2, 0), rope, M.Fabric, V(0, 0, 84) }, { "cyl", V(0.5, 3.8, 3.8), V(0, 2.2, 0), rope, M.Fabric, V(0, 0, 96) }, { "cyl", V(0.5, 3.6, 3.6), V(0, 3.2, 0), rope, M.Fabric, V(0, 0, 86) }, { "ball", V(1.3, 1.3, 1.3), V(0, 4, -1.8), rope, M.Fabric }, { "cyl", V(9, 0.5, 0.5), V(0, 8, -1.8), rope, M.Fabric, V(0, 0, 90) },
	},
	apagador = { -- larguirucho con un apagavelas por cabeza
		{ "box", V(1.6, 4.4, 1.2), V(0, 4.6, 0), RGB(44, 40, 48), M.Fabric }, { "cyl", V(0.8, 3.2, 3.2), V(0, 7.6, 0), brass, M.Metal, V(0, 0, 90) }, { "cyl", V(0.9, 2.2, 2.2), V(0, 8.4, 0), brass, M.Metal, V(0, 0, 90) }, { "cyl", V(0.9, 1.1, 1.1), V(0, 9.2, 0), brass, M.Metal, V(0, 0, 90) },
		{ "box", V(0.5, 5.6, 0.5), V(-1.8, 7, -0.8), RGB(44, 40, 48), M.Fabric, V(24, 0, 24) }, { "box", V(0.5, 5.6, 0.5), V(1.8, 5.8, -0.8), RGB(44, 40, 48), M.Fabric, V(24, 0, -34) }, { "box", V(0.5, 5, 0.5), V(-0.8, 1.6, -0.4), RGB(44, 40, 48), M.Fabric, V(14, 0, -12) }, { "box", V(0.5, 5, 0.5), V(0.8, 1.2, -0.4), RGB(44, 40, 48), M.Fabric, V(20, 0, 14) },
		{ "ball", V(0.5, 0.5, 0.5), V(-0.5, 6.9, -0.7), RGB(255, 170, 70), M.Neon }, { "ball", V(0.5, 0.5, 0.5), V(0.5, 6.9, -0.7), RGB(255, 170, 70), M.Neon },
	},
}
EnemyBuilder.Specs = S

-- Mallas de Blender (modulo Models). Si no estan importadas se usan los bloques de arriba.
EnemyBuilder.Models = nil :: any
local SCALE: { [string]: number } = { gaviotas = 0.75, corcho = 0.7, percebe = 0.9 }

function EnemyBuilder.detailed(id: string): boolean
	return EnemyBuilder.Models ~= nil and EnemyBuilder.Models.has(id)
end
function EnemyBuilder.can(id: string): boolean
	return S[id] ~= nil or EnemyBuilder.detailed(id)
end

function EnemyBuilder.build(id: string): any
	local detailed = EnemyBuilder.detailed(id)
	local spec = if detailed then {} else assert(S[id], "Enemigo sin aspecto: " .. id)
	local model: any = Instance.new("Model")
	model.Name = "Enemy_" .. id
	local root: any = Instance.new("Part")
	root.Name = "Root"
	root.Size = V(1, 1, 1)
	root.CFrame = CFrame.new()
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.Parent = model
	model.PrimaryPart = root
	if detailed then
		EnemyBuilder.Models.place(id, CFrame.new(), Vector3.one * (SCALE[id] or 1), model)
	end
	for i, s in spec do
		local p: any = Instance.new("Part")
		p.Name = "P" .. i
		if s[1] ~= "box" then
			p.Shape = if s[1] == "cyl" then Enum.PartType.Cylinder else Enum.PartType.Ball
		end
		p.Size = s[2]
		local r = s[6]
		p.CFrame = CFrame.new(s[3]) * (if r then CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z)) else CFrame.new())
		p.Color = s[4]
		p.Material = s[5] or M.SmoothPlastic
		p.Transparency = s[7] or 0
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.Parent = model
	end
	if id == "luz" or id == "coro" or id == "salitre" or id == "apagador" then
		local l: any = Instance.new("PointLight")
		l.Color = if id == "apagador" then RGB(255, 170, 70) else cold
		l.Range = if id == "luz" then 26 else 10
		l.Brightness = if id == "luz" then 2.4 else 0.8
		l.Parent = model:FindFirstChild("P1") or model:FindFirstChild(id .. "_Luz") or model:FindFirstChild(id) or root
	end
	return model
end

return EnemyBuilder
