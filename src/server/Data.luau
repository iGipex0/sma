-- Progreso guardado. Si la carga falla, la sesion NO se guarda, para no borrar datos buenos.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local World = require(script.Parent.World)

local Data = {}
local profiles: { [Player]: any } = {}
local canSave: { [Player]: boolean } = {}
local store: any = nil

local function fresh()
	return { coins = 0, owned = {}, equipped = {}, log = {}, endings = {}, best = 0, receipts = {} }
end

local function try(times: number, fn: () -> any): (boolean, any)
	local ok, result
	for i = 1, times do
		ok, result = pcall(fn)
		if ok then
			return true, result
		end
		task.wait(i)
	end
	return false, result
end

function Data.sync(player: Player)
	local p = profiles[player]
	if p then
		World.effect(player, "profile", { coins = p.coins, owned = p.owned, equipped = p.equipped, log = p.log, endings = p.endings, best = p.best })
	end
end

function Data.load(player: Player)
	local profile = fresh()
	local ok, saved = false, nil
	if store then
		ok, saved = try(3, function()
			return store:GetAsync("p" .. player.UserId)
		end)
	end
	if ok and type(saved) == "table" then
		for k, v in saved do
			profile[k] = v
		end
	end
	if player.Parent ~= Players then
		return
	end
	profiles[player] = profile
	canSave[player] = ok
	if store and not ok then
		warn("[Dogwatch] No se pudo cargar a", player.Name, saved)
		World.notify(player, "save_fail", "warn")
	end
	Data.sync(player)
end

function Data.get(player: Player): any
	return profiles[player]
end

function Data.save(player: Player): boolean
	local p = profiles[player]
	if not (p and store and canSave[player]) then
		return false
	end
	local ok, err = try(3, function()
		store:UpdateAsync("p" .. player.UserId, function()
			return p
		end)
		return true
	end)
	if not ok then
		warn("[Dogwatch] No se pudo guardar a", player.Name, err)
	end
	return ok
end

function Data.addCoins(player: Player, amount: number)
	local p = profiles[player]
	if p then
		if amount > 0 and player:GetAttribute("VIP") then
			amount *= 2
		end
		p.coins += amount
		Data.sync(player)
	end
end

-- Para compras: no se duplica con el VIP.
function Data.addRaw(player: Player, amount: number)
	local p = profiles[player]
	if p then
		p.coins += amount
		Data.sync(player)
	end
end

function Data.discover(player: Player, enemyId: string)
	local p = profiles[player]
	if p and not p.log[enemyId] then
		p.log[enemyId] = true
		Data.sync(player)
	end
end

function Data.init()
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(Config.DataStoreName)
	end)
	if ok then
		store = result
	else
		warn("[Dogwatch] Sin DataStore: el progreso no se guardara.", result)
	end
	task.spawn(function()
		while true do
			task.wait(120)
			for _, player in Players:GetPlayers() do
				task.spawn(Data.save, player)
			end
		end
	end)
	game:BindToClose(function()
		if RunService:IsStudio() then
			task.wait(1)
			return
		end
		local pending = 0
		for _, player in Players:GetPlayers() do
			pending += 1
			task.spawn(function()
				Data.save(player)
				pending -= 1
			end)
		end
		while pending > 0 do
			task.wait()
		end
	end)
end

function Data.release(player: Player)
	Data.save(player)
	profiles[player] = nil
	canSave[player] = nil
end

return Data
