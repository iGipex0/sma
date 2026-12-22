-- Viste el mapa con las mallas de Blender. Los bloques originales quedan invisibles:
-- siguen haciendo de suelo, pared y punto de interaccion.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Models = require(Shared.Models)

local Decor = {}

local function at(x: number, y: number, z: number, degrees: number?): CFrame
	return CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(degrees or 0), 0)
end
local ONE = Vector3.one
local LAMP = Vector3.new(-46, 0, 0)

-- id del modelo -> donde va y que bloques sustituye
local plan: { any } = {
	{ id = "muros", at = { CFrame.new() }, hide = { House = { "Gable", "Mullion", "Sill" } }, outer = true },
	{ id = "tejado", at = { CFrame.new() }, hide = { House = { "Roof", "Chimney" } } },
	{ id = "pasillo", at = { CFrame.new() }, hide = { House = { "HallWall" } } },
	{ id = "torre", at = { CFrame.new(LAMP) }, hide = { Tower = { "Balcony", "Railing" } }, thin = true },
	{ id = "linterna", at = { CFrame.new(LAMP) }, hide = { Tower = { "Dome", "Finial", "Frame" } } },
	{ id = "lente", at = { at(-46, 48.6, 0) }, hide = { Tower = { "LampBase" }, Stations = { "Lamp" } }, mirror = "Lamp" },
	{ id = "mecanismo", at = { at(-47, 0.6, 8.6) }, hide = { Tower = { "CrankWheel" }, Stations = { "LampCrank" } } },
	{ id = "estufa", at = { at(-8, 0.6, -13.2, 180) }, hide = { Props = { "Fire", "Pipe" }, Stations = { "Stove" } } },
	{ id = "sofa", at = { at(-10, 0.6, 3.6) }, hide = { Props = { "Sofa", "SofaBack", "SofaArm" } } },
	{ id = "despensa", at = { at(-22.1, 0.6, 11, -90) }, hide = { Props = { "PantryShelf", "Can" }, Stations = { "Pantry" } } },
	{ id = "cama_perro", at = { at(-0.6, 0.6, -12, 180) }, hide = { Props = { "Cushion" }, Stations = { "DogBed" } } },
	{ id = "cuencos", at = { at(2, 0.6, 0, 90) }, scale = 1.1, hide = { Stations = { "FoodBowl", "WaterBowl" } } },
	{ id = "gramofono", at = { at(-21.3, 0.6, -12.6, 225) }, hide = { Props = { "Disc", "Horn" }, Stations = { "Gramophone" } } },
	{ id = "litera", at = { at(19, 0.6, -12.6, 180), at(19, 0.6, -2.9) }, hide = { Props = { "Bunk", "Mattress", "Blanket", "BunkPost" } } },
	{ id = "radio", at = { at(10.6, 3.6, 1.9, 180) }, scale = 0.85, hide = { Props = { "RadioGrille" }, Stations = { "Radio" } } },
	{ id = "generador", at = { at(48, 0.5, -7, 180) }, hide = { Props = { "GenTank" }, Stations = { "Generator" } } },
	{ id = "bomba", at = { at(-18, 0, 26, 90) }, hide = { Props = { "PumpArm", "Trough" }, Stations = { "WaterPump" } } },
	{ id = "baul", at = { at(4, 0, 24, 180) }, hide = { Stations = { "ToyBox" } } },
	{ id = "campana", at = { at(20, 0, 34, 180) }, hide = { Props = { "BellPost", "BellBeam", "BellLip" }, Stations = { "FogBell" } } },
	{ id = "ancla_vieja", at = { at(62, 0, 36) }, hide = { Props = { "AnchorStock", "AnchorFluke" }, Stations = { "OldAnchor" } } },
	{ id = "caja_muelle", at = { at(2.6, 0.4, 128) }, scale = 0.95, hide = { Stations = { "SupplyCrate" } } },
	{ id = "barca", at = { at(-10, -3.1, 118, 180) }, hide = { Props = { "Hull", "HullInside", "Bow" } } },
}
Decor.Plan = plan

local function hide(parent: any, name: string)
	for _, p in parent:GetChildren() do
		if p.Name == name then
			p.Transparency = 1
			p.CastShadow = false
		end
	end
end

function Decor.apply(map: any): number
	if Models.collect() == 0 then
		return 0
	end
	local home = Instance.new("Folder")
	home.Name = "Decor"
	home.Parent = map
	local done = 0
	for _, item in plan do
		if not Models.has(item.id) then
			continue
		end
		done += 1
		local pieces = {}
		for _, cf in item.at do
			for _, p in Models.place(item.id, cf, ONE * (item.scale or 1), home) do
				table.insert(pieces, p)
			end
		end
		for folder, names in item.hide do
			for _, name in names do
				hide(map[folder], name)
			end
		end
		if item.outer then -- las paredes interiores se quedan
			for _, p in map.House:GetChildren() do
				if p.Name == "Wall" and (math.abs(p.Position.X) > 23.5 or math.abs(p.Position.Z) > 15.5) then
					p.Transparency = 1
				end
			end
		end
		if item.thin then -- por dentro se siguen viendo; por fuera no deben asomar
			for _, p in map.Tower:GetChildren() do
				if p.Name == "TowerWall" then
					p.Size = Vector3.new(0.5, p.Size.Y, p.Size.Z)
					p.CFrame *= CFrame.new(-0.25, 0, 0)
				end
			end
		end
		if item.mirror then -- la lente se enciende y se apaga con el objeto de siempre
			local source = map.Stations[item.mirror]
			for _, p in pieces do
				if string.find(p.Name, "_Luz$") then
					local function copy()
						p.Material, p.Color = source.Material, source.Color
					end
					source:GetPropertyChangedSignal("Material"):Connect(copy)
					source:GetPropertyChangedSignal("Color"):Connect(copy)
					copy()
				end
			end
		end
	end
	if Models.has("pasillo") then -- el techo recto no debe asomar bajo la pizarra
		for _, p in map.House:GetChildren() do
			if p.Name == "HallRoof" then
				p.Size, p.CFrame = Vector3.new(11, 0.4, 6.8), CFrame.new(-29.4, 9.5, 0)
			end
		end
	end
	if Models.has("puerta") then -- las puertas las mueve cada cliente: la malla las sigue con "Offset"
		for _, name in { "Front", "Side" } do
			local door = map.Doors[name]
			local offset = CFrame.new(0, -door.Size.Y / 2, 0) * CFrame.Angles(0, math.pi, 0)
			door.Transparency = 1
			for _, p in Models.place("puerta", door.CFrame * offset, Vector3.new(door.Size.X / 5, 1, 1), door) do
				p:SetAttribute("Offset", door.CFrame:Inverse() * p.CFrame)
			end
		end
		done += 1
	end
	if Models.has("farola") then
		hide(map.Props, "LampPost")
		for i, spot in { at(-3, 0, 22, -90), at(6, 0, 74, 90), at(6, 0.4, 108, 90), at(34, 0, 12, 90) } do
			local bulb = map.HouseLights["Post" .. i]
			bulb.Transparency = 1
			for _, p in Models.place("farola", spot, ONE, home) do
				if p.Name == "farola_Luz" then
					p.Parent = map.HouseLights -- se apaga con el resto cuando se va la luz
					bulb.CFrame = CFrame.new(p.Position)
				end
			end
		end
		done += 1
	end
	return done
end

return Decor
