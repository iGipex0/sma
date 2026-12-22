-- Acceso al mapa, al estado compartido con los clientes y a los mensajes de red.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local MapBuilder = require(Shared.MapBuilder)
local EnemyBuilder = require(Shared.EnemyBuilder)
local Models = require(Shared.Models)

local World = {}

local function make(class: string, name: string): any
	local i: any = Instance.new(class)
	i.Name = name
	i.Parent = ReplicatedStorage
	return i
end

-- Los clientes leen el estado de la partida en los atributos de esta carpeta.
local state = make("Folder", "State")
local toClient = make("RemoteEvent", "ToClient")
World.FromClient = make("RemoteEvent", "FromClient")

World.Map = (workspace:FindFirstChild("Map") or MapBuilder.build(workspace)) :: any
World.Rng = Random.new()
require(script.Parent.Decor).apply(World.Map)
EnemyBuilder.Models = Models

function World.rng(n: number): number
	return World.Rng:NextInteger(1, n)
end
function World.set(key: string, value: any)
	state:SetAttribute(key, value)
end
function World.get(key: string): any
	return state:GetAttribute(key)
end
function World.station(name: string): any
	return World.Map.Stations:FindFirstChild(name) or error("Falta la estacion " .. name)
end
function World.spot(name: string): Vector3
	local p = World.Map.Spots:FindFirstChild(name) or error("Falta el punto " .. name)
	return p.Position
end

-- Avisos. Se envian claves de texto; cada cliente las muestra en su idioma.
-- Un argumento con "@" delante es a su vez una clave que se traduce.
function World.notify(player: Player?, key: string, style: string?, ...: any)
	if player then
		toClient:FireClient(player, "notify", key, style or "info", ...)
	else
		toClient:FireAllClients("notify", key, style or "info", ...)
	end
end
function World.effect(player: Player?, name: string, ...: any)
	if player then
		toClient:FireClient(player, name, ...)
	else
		toClient:FireAllClients(name, ...)
	end
end
function World.sound(name: string, position: Vector3?)
	toClient:FireAllClients("sound", name, position)
end

function World.root(player: Player): any
	local c = player.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end
function World.inZone(position: Vector3, zone: string): boolean
	local z = World.Map.Zones[zone]
	local d = position - z.Position
	return math.abs(d.X) <= z.Size.X / 2 and math.abs(d.Y) <= z.Size.Y / 2 and math.abs(d.Z) <= z.Size.Z / 2
end

function World.setPower(on: boolean)
	World.set("Power", on)
	for _, bulb in World.Map.HouseLights:GetChildren() do
		bulb.Material = if on then Enum.Material.Neon else Enum.Material.Glass
		for _, l in bulb:GetChildren() do
			if l:IsA("Light") then
				l.Enabled = on
			end
		end
	end
end

function World.nearest(position: Vector3, list: { Player }): Player?
	local best, dist = nil, math.huge
	for _, p in list do
		local r = World.root(p)
		if r then
			local d = (r.Position - position).Magnitude
			if d < dist then
				best, dist = p, d
			end
		end
	end
	return best
end

function World.players(): { Player }
	return Players:GetPlayers()
end

return World
