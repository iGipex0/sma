-- Mallas hechas en Blender. Tras importarlas en Studio, el servidor las reconoce por su nombre
-- y las guarda en ReplicatedStorage.Modelos. Si falta alguna, el juego usa la version de bloques.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Info: { [string]: any } = require(script.Parent.ModelInfo) :: any

local Models = {}

local groups: { [string]: { string } } = {} -- "muros" -> muros_1, muros_2, muros_3, muros_3_Luz
for name in Info do
	local id = string.gsub(string.gsub(name, "_Luz$", ""), "_%d+$", "")
	groups[id] = groups[id] or {}
	table.insert(groups[id], name)
end
Models.Groups = groups

local function known(part: any): string?
	local i = part
	for _ = 1, 3 do -- el importador puede poner el nombre en la malla o en el modelo que la contiene
		if not i or i == workspace then
			return nil
		end
		local name = string.gsub(string.gsub(i.Name, "%.glb$", ""), "_Node$", "")
		if Info[name] then
			return name
		end
		i = i.Parent
	end
	return nil
end

-- Solo en el servidor: recoge lo importado, este donde este.
function Models.collect(): number
	local home: any = ReplicatedStorage:FindFirstChild("Modelos")
	if not home then
		home = Instance.new("Folder")
		home.Name = "Modelos"
		home.Parent = ReplicatedStorage
	end
	local found, total = {}, 0
	for _, place in { home, workspace, ReplicatedStorage, game:GetService("ServerStorage") } :: { any } do
		for _, d in place:GetDescendants() do
			if d:IsA("MeshPart") and d.Parent then
				local name = known(d)
				if name and found[name] then
					if found[name] ~= d then
						d.Parent = nil -- importada dos veces: sobra
					end
				elseif name then
					found[name] = d
					total += 1
					d.Name = name
					d.Anchored = true
					d.Parent = home
				end
			end
		end
	end
	return total
end

function Models.has(id: string): boolean
	local home: any = ReplicatedStorage:FindFirstChild("Modelos")
	if not home or not groups[id] then
		return false
	end
	for _, name in groups[id] do
		if not home:FindFirstChild(name) then
			return false
		end
	end
	return true
end

-- Coloca copias con su origen en "at". Son solo aspecto: no chocan ni bloquean rayos.
function Models.place(id: string, at: CFrame, scale: Vector3, parent: any): { any }
	local home: any = ReplicatedStorage:FindFirstChild("Modelos")
	local out = {}
	for _, name in groups[id] do
		local info = Info[name]
		local p = home:FindFirstChild(name):Clone()
		p.Size = info.size * scale
		p.CFrame = at * CFrame.new(info.center * scale)
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
		if info.light then
			p.Material = Enum.Material.Neon
			p.Color = info.light
			p.CastShadow = false
		end
		p.Parent = parent
		table.insert(out, p)
	end
	return out
end

return Models
