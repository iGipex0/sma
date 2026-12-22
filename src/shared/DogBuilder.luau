-- Perro articulado hecho con piezas. Mira hacia -Z.
local DogBuilder = {}

local V, CF, RGB = Vector3.new, CFrame.new, Color3.fromRGB

export type Breed = { id: string, coat: Color3, belly: Color3, mark: Color3, len: number, leg: number, ears: string, spots: boolean?, mask: boolean?, saddle: boolean? }

DogBuilder.Breeds = {
	{ id = "mutt", coat = RGB(176, 136, 94), belly = RGB(232, 216, 188), mark = RGB(120, 84, 58), len = 3.2, leg = 1.5, ears = "flop", mask = true },
	{ id = "shepherd", coat = RGB(158, 110, 66), belly = RGB(196, 156, 108), mark = RGB(40, 34, 34), len = 3.5, leg = 1.8, ears = "up", mask = true, saddle = true },
	{ id = "lab", coat = RGB(226, 190, 130), belly = RGB(240, 218, 176), mark = RGB(206, 164, 104), len = 3.4, leg = 1.6, ears = "flop" },
	{ id = "dalmatian", coat = RGB(240, 240, 236), belly = RGB(250, 250, 248), mark = RGB(34, 34, 38), len = 3.3, leg = 1.8, ears = "flop", spots = true },
	{ id = "husky", coat = RGB(106, 118, 130), belly = RGB(240, 242, 244), mark = RGB(240, 242, 244), len = 3.3, leg = 1.7, ears = "up", mask = true },
	{ id = "sausage", coat = RGB(120, 66, 40), belly = RGB(160, 98, 62), mark = RGB(72, 40, 28), len = 4.4, leg = 0.8, ears = "flop" },
} :: { Breed }

function DogBuilder.breed(id: string): Breed
	for _, b in DogBuilder.Breeds do
		if b.id == id then
			return b
		end
	end
	return DogBuilder.Breeds[1]
end

-- fake: imitacion para "El Otro Ladrido": ojos palidos y cola quieta.
function DogBuilder.build(breedId: string, collar: Color3?, fake: boolean?): any
	local b = DogBuilder.breed(breedId)
	local model: any = Instance.new("Model")
	model.Name = "Dog"

	local function piece(name: string, size: Vector3, cf: CFrame, color: Color3, material: any?): any
		local p: any = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.CFrame = cf
		p.Color = color
		p.Material = material or Enum.Material.Fabric
		p.CanCollide = false
		p.Massless = true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = model
		return p
	end
	local function weld(a: any, c: any)
		local w: any = Instance.new("Weld")
		w.Part0, w.Part1 = a, c
		w.C0 = a.CFrame:Inverse() * c.CFrame
		w.Parent = c
	end
	-- articulacion que gira alrededor de un punto
	local function motor(name: string, a: any, c: any, at: CFrame)
		local m: any = Instance.new("Motor6D")
		m.Name = name
		m.Part0, m.Part1 = a, c
		m.C0 = a.CFrame:Inverse() * at
		m.C1 = c.CFrame:Inverse() * at
		m.Parent = a
	end

	local y = b.leg + 0.8 -- altura del centro del cuerpo
	local half = b.len / 2
	local root = piece("HumanoidRootPart", V(1.6, 1.6, b.len), CF(0, y, 0), b.coat)
	root.Transparency = 1
	root.CanCollide = true
	root.Massless = false
	model.PrimaryPart = root

	local body = piece("Body", V(1.5, 1.5, b.len), CF(0, y, 0), b.coat)
	weld(root, body)
	weld(root, piece("Belly", V(1.3, 0.4, b.len - 0.5), CF(0, y - 0.65, 0), b.belly))
	weld(root, piece("Chest", V(1.3, 1.3, 0.4), CF(0, y - 0.05, -half - 0.05), b.belly))
	if b.saddle then
		weld(root, piece("Saddle", V(1.6, 0.8, b.len - 0.9), CF(0, y + 0.42, 0.2), b.mark))
	end
	if b.spots then
		for i, s in { { 0.76, 0.2, -1 }, { 0.76, -0.2, 0.5 }, { -0.76, 0.3, 0 }, { -0.76, -0.1, 1.1 }, { 0.3, 0.76, 0.7 }, { -0.2, 0.76, -0.6 } } do
			local side = math.abs(s[1]) > 0.7
			weld(root, piece("Spot" .. i, if side then V(0.06, 0.45, 0.5) else V(0.5, 0.06, 0.45), CF(s[1], y + s[2], s[3]), b.mark))
		end
	end

	local hy, hz = y + 1.15, -half - 0.65
	local head = piece("Head", V(1.45, 1.35, 1.35), CF(0, hy, hz), b.coat)
	motor("Neck", root, head, CF(0, y + 0.5, -half + 0.1))
	weld(head, piece("Snout", V(0.8, 0.65, 0.9), CF(0, hy - 0.28, hz - 1), if b.mask then b.mark else b.belly))
	weld(head, piece("Nose", V(0.36, 0.28, 0.2), CF(0, hy - 0.08, hz - 1.5), RGB(24, 22, 24), Enum.Material.SmoothPlastic))
	weld(head, piece("Tongue", V(0.4, 0.1, 0.5), CF(0, hy - 0.62, hz - 1.2), RGB(226, 120, 124), Enum.Material.SmoothPlastic))
	for _, s in { -1, 1 } do
		weld(head, piece("Eye", V(0.24, 0.3, 0.08), CF(s * 0.4, hy + 0.2, hz - 0.7), if fake then RGB(206, 220, 222) else RGB(26, 22, 22), Enum.Material.SmoothPlastic))
		if b.ears == "up" then
			weld(head, piece("Ear", V(0.42, 0.85, 0.22), CF(s * 0.48, hy + 1, hz + 0.1) * CFrame.Angles(0, 0, s * -0.14), b.mark))
		else
			weld(head, piece("Ear", V(0.24, 0.95, 0.6), CF(s * 0.8, hy + 0.1, hz + 0.1) * CFrame.Angles(0, 0, s * 0.18), b.mark))
		end
	end

	weld(root, piece("Collar", V(1.62, 0.32, 0.5), CF(0, y + 0.55, -half + 0.15) * CFrame.Angles(0.5, 0, 0), collar or RGB(56, 96, 104)))
	weld(root, piece("Tag", V(0.34, 0.34, 0.1), CF(0, y + 0.1, -half - 0.32), RGB(230, 186, 90), Enum.Material.Metal))

	for i, l in { { -0.5, -1 }, { 0.5, -1 }, { -0.5, 1 }, { 0.5, 1 } } do
		local z = l[2] * (half - 0.35)
		local leg = piece("Leg" .. i, V(0.46, b.leg + 0.3, 0.5), CF(l[1], (b.leg + 0.3) / 2, z), b.coat)
		motor("Hip" .. i, root, leg, CF(l[1], b.leg + 0.2, z))
		weld(leg, piece("Paw", V(0.5, 0.3, 0.66), CF(l[1], 0.15, z - 0.08), b.belly))
	end
	local tail = piece("Tail", V(0.34, 0.34, 1.5), CF(0, y + 0.9, half + 0.5) * CFrame.Angles(0.7, 0, 0), b.mark)
	motor("TailJoint", root, tail, CF(0, y + 0.45, half))

	model:SetAttribute("Fake", fake == true)
	model:SetAttribute("RootHeight", y)
	return model
end

return DogBuilder
