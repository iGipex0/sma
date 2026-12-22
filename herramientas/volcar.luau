-- Vuelca a JSON el mapa ya vestido con las mallas, para revisarlo en imagenes sin Studio.
--   lune run herramientas/volcar.luau salida.json
local Mock = require("./mock")
local roblox = require("@lune/roblox")
local S, data = Mock.services, Mock.data
Mock.folder("Shared", "src/shared", S.ReplicatedStorage)
local server = Mock.folder("Server", "src/server", S.ServerScriptService)
for _, names in Mock.require(S.ReplicatedStorage.Shared.Models).Groups do
	for _, name in names do
		local p = Mock.Instance.new("MeshPart")
		p.Name = name
		p.Parent = S.Workspace
	end
end
local World = Mock.require(server.World)
local EnemyBuilder = Mock.require(S.ReplicatedStorage.Shared.EnemyBuilder)
local C = roblox.CFrame
for id, cf in { percebe = C.new(48, 0.5, -7) * C.Angles(0, math.pi, 0), red = C.new(14, 5.4, 8), apagador = C.new(-46, 20, 14), corcho = C.new(0, 0.6, 8), buzo = C.new(-9.5, 0, 24) * C.Angles(0, 0, 0), coro = C.lookAt(roblox.Vector3.new(-20, -2.6, 92), roblox.Vector3.new(0, -2.6, 0)) } do
	local m = EnemyBuilder.build(id)
	m:PivotTo(cf)
	m.Parent = World.Map
end
local out = {}
for _, d in World.Map:GetDescendants() do
	local class = data[d].class
	if (class == "Part" or class == "WedgePart" or class == "MeshPart") and (d.Transparency or 0) < 1 then
		local shape = if class == "MeshPart" then "m" elseif class == "WedgePart" then "w" elseif not d.Shape then "b" elseif d.Shape.Name == "Ball" then "s" elseif d.Shape.Name == "Cylinder" then "c" else "b"
		local s, c = d.Size, d.Color or roblox.Color3.new(1, 1, 1)
		table.insert(out, { d.Name, shape, { s.X, s.Y, s.Z }, { d.CFrame:GetComponents() }, string.format("#%02x%02x%02x", c.R * 255, c.G * 255, c.B * 255), d.Transparency or 0, if d.Material and d.Material.Name == "Neon" then 1 else 0 })
	end
end
require("@lune/fs").writeFile(require("@lune/process").args[1], require("@lune/serde").encode("json", out))
print(#out, "piezas")
