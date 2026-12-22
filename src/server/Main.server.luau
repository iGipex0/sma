-- Punto de entrada del servidor.
local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")
local TextService = game:GetService("TextService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local DogBuilder = require(Shared.DogBuilder)
local World = require(script.Parent.World)
local Stations = require(script.Parent.Stations)
local Survivors = require(script.Parent.Survivors)
local Data = require(script.Parent.Data)
local Dog = require(script.Parent.Dog)
local ShopService = require(script.Parent.ShopService)
local EnemyService = require(script.Parent.EnemyService)
local GameLoop = require(script.Parent.GameLoop)

-- El perro no empuja a los jugadores
PhysicsService:RegisterCollisionGroup("Dog")
PhysicsService:RegisterCollisionGroup("Players")
PhysicsService:CollisionGroupSetCollidable("Dog", "Players", false)

Stations.init(Survivors)
Data.init()
ShopService.init()
Survivors.watchSea()
World.set("Breed", "mutt")
World.set("DogName", "Trasgo")

-- El jugador que lleva mas tiempo en el servidor elige el perro
local order: { Player } = {}
local function updateHost()
	World.set("Host", if order[1] then order[1].UserId else 0)
	World.set("HostName", if order[1] then order[1].DisplayName else "")
end

local function onPlayer(player: Player)
	if table.find(order, player) then
		return
	end
	table.insert(order, player)
	updateHost()
	player:SetAttribute("Ready", false)
	local function group(c: any)
		for _, d in c:GetDescendants() do
			if d:IsA("BasePart") then
				d.CollisionGroup = "Players"
			end
		end
		c.DescendantAdded:Connect(function(d: any)
			if d:IsA("BasePart") then
				d.CollisionGroup = "Players"
			end
		end)
	end
	player.CharacterAdded:Connect(group)
	if player.Character then
		group(player.Character)
	end
	Survivors.join(player)
	ShopService.checkVIP(player)
	Data.load(player)
	Survivors.refresh(player)
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in Players:GetPlayers() do
	task.spawn(onPlayer, p)
end
Players.PlayerRemoving:Connect(function(player)
	local i = table.find(order, player)
	if i then
		table.remove(order, i)
	end
	updateHost()
	EnemyService.Looking[player] = nil
	Survivors.leave(player)
	Data.release(player)
end)

local actions: { [string]: (Player, any) -> () } = {}

function actions.sync(player)
	Data.sync(player)
end
function actions.ready(player, on)
	if World.get("Phase") == "lobby" then
		player:SetAttribute("Ready", on == true)
	end
end
function actions.breed(player, id)
	if order[1] == player and World.get("Phase") == "lobby" and type(id) == "string" and DogBuilder.breed(id).id == id and World.get("Breed") ~= id then
		World.set("Breed", id)
		Dog.spawn(id, World.spot("DogStart"))
	end
end
function actions.name(player, text)
	if order[1] ~= player or World.get("Phase") ~= "lobby" or type(text) ~= "string" then
		return
	end
	text = string.gsub(string.sub(text, 1, 60), "%s+", " ")
	if utf8.len(text) == nil or #text < 1 or text == " " then
		return
	end
	text = string.sub(text, 1, (utf8.offset(text, 17) or #text + 1) - 1)
	-- Roblox obliga a filtrar cualquier texto escrito por un jugador
	local ok, clean = pcall(function()
		return TextService:FilterStringAsync(text, player.UserId):GetNonChatStringForBroadcastAsync()
	end)
	if ok then
		World.set("DogName", clean)
	end
end
function actions.buy(player, id)
	ShopService.buy(player, id)
end
function actions.equip(player, id)
	ShopService.equip(player, id)
end
function actions.robux(player, what)
	ShopService.robux(player, what)
end
function actions.sprint(player, on)
	player:SetAttribute("Sprint", on == true)
	Survivors.refresh(player)
end
function actions.whistle(player)
	if Survivors.isUp(player) and World.get("Phase") ~= "night" then
		World.sound("whistle", World.root(player).Position)
		Dog.follow(player)
	end
end
function actions.struggle(player)
	if player:GetAttribute("Tied") then
		player:SetAttribute("Struggle", (player:GetAttribute("Struggle") or 0) + 1)
	end
end
function actions.look(player, looking)
	if World.get("StrayLight") then
		local now = EnemyService.Looking[player] or 0
		EnemyService.Looking[player] = if looking == true then now + 0.2 else math.max(0, now - 0.3)
	end
end

-- Limite de mensajes por segundo y jugador
local budget: { [Player]: { number } } = {}
World.FromClient.OnServerEvent:Connect(function(player: Player, name: any, value: any)
	local now = os.clock()
	local b = budget[player] or { now, 0 }
	if now - b[1] > 1 then
		b = { now, 0 }
	end
	b[2] += 1
	budget[player] = b
	local action = type(name) == "string" and actions[name]
	if b[2] <= 25 and action then
		action(player, value)
	end
end)
Players.PlayerRemoving:Connect(function(player)
	budget[player] = nil
end)

GameLoop.run()
