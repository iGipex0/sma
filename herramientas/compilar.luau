-- Genera Dogwatch.rbxlx, listo para abrir en Roblox Studio.
--   rojo build default.project.json -o build/base.rbxlx && lune run herramientas/compilar.luau
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local env = {}
for _, k in { "Instance", "Vector3", "Vector2", "CFrame", "Color3", "Enum", "UDim2" } do
	env[k] = roblox[k]
end
local MapBuilder = luau.load(fs.readFile("src/shared/MapBuilder.luau"), { debugName = "MapBuilder", environment = env })()
local place = roblox.deserializePlace(fs.readFile("build/base.rbxlx"))
local map = MapBuilder.build(place:GetService("Workspace"))
fs.writeFile("Dogwatch.rbxlx", roblox.serializePlace(place, true))

-- Visor 3D: las mismas piezas del juego, en una pagina web
local function module(name)
	return luau.load(fs.readFile(`src/shared/{name}.luau`), { debugName = name, environment = env })()
end
local function round(n)
	return math.round(n * 1000) / 1000
end
-- pieza: [nombre, forma, color, transparencia, neon, tamano x3, matriz x12]
local function dump(model)
	local out = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and (d.Transparency < 1 or string.find(d.Name, "^Beam")) then
			local shape = if d.ClassName == "WedgePart" then "w" elseif d.ClassName == "Part" and d.Shape.Name == "Ball" then "s" elseif d.ClassName == "Part" and d.Shape.Name == "Cylinder" then "c" else "b"
			local p = { d.Name, shape, string.format("#%02x%02x%02x", d.Color.R * 255, d.Color.G * 255, d.Color.B * 255), round(d.Transparency), if d.Material.Name == "Neon" then 1 else 0, round(d.Size.X), round(d.Size.Y), round(d.Size.Z) }
			for _, n in { d.CFrame:GetComponents() } do
				table.insert(p, round(n))
			end
			table.insert(out, p)
		end
	end
	return out
end
local Texts, Dogs, Foes = module("Texts").All, module("DogBuilder"), module("EnemyBuilder")
local data = { map = dump(map), foes = {}, dogs = {} }
for _, e in module("Enemies").List do
	local model = if Foes.Specs[e.id] then Foes.build(e.id) else Dogs.build("mutt", nil, true)
	table.insert(data.foes, { name = Texts["e_" .. e.id][1], text = Texts["l_" .. e.id][1], parts = dump(model) })
end
for _, b in Dogs.Breeds do
	table.insert(data.dogs, { name = Texts["b_" .. b.id][1], parts = dump(Dogs.build(b.id)) })
end
local html = fs.readFile("herramientas/visor.html")
local a, b = string.find(html, "/*DATOS*/", 1, true)
fs.writeFile("docs/visor.html", string.sub(html, 1, a - 1) .. require("@lune/serde").encode("json", data) .. string.sub(html, b + 1))
print(`Dogwatch.rbxlx y docs/visor.html creados ({#data.map} piezas visibles)`)
