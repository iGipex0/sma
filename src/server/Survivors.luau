-- Jugadores: corazones, caidas, objeto en la mano, velocidad y equipo comprado.
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config)
local Shop = require(Shared.Shop)
local World = require(script.Parent.World)
local Stations = require(script.Parent.Stations)
local Data = require(script.Parent.Data)

local Survivors = {}
local lastHurt: { [Player]: number } = {}
local reviveOffer: { [Player]: () -> () } = {}
local playing = false

local function gear(player: Player, slot: string): any
	local p = Data.get(player)
	local id = p and p.equipped[slot]
	return id and Shop.ById[id]
end
Survivors.gear = gear

function Survivors.maxHearts(player: Player): number
	local g = gear(player, "gear")
	return Config.Hearts + (g and g.hearts or 0)
end

function Survivors.refresh(player: Player)
	local c = player.Character
	local h: any = c and c:FindFirstChildOfClass("Humanoid")
	if not h then
		return
	end
	local g = gear(player, "gear")
	local speed = (if player:GetAttribute("Sprint") then Config.SprintSpeed else Config.WalkSpeed) + (g and g.speed or 0)
	local stuck = player:GetAttribute("Down") or player:GetAttribute("Tied")
	h.WalkSpeed = if stuck then 0 else speed
	h.UseJumpPower = false
	h.JumpHeight = if stuck then 0 else 6
	h.Sit = false
	local lantern = gear(player, "lantern")
	player:SetAttribute("LanternRange", lantern and lantern.range or 42)
	player:SetAttribute("LanternBrightness", lantern and lantern.brightness or 2)
end

function Survivors.isUp(player: Player): boolean
	return not player:GetAttribute("Down") and not player:GetAttribute("Tied") and World.root(player) ~= nil
end

function Survivors.up(): { Player }
	local out = {}
	for _, p in World.players() do
		if not p:GetAttribute("Down") and World.root(p) then
			table.insert(out, p)
		end
	end
	return out
end

function Survivors.item(player: Player): string?
	local i = player:GetAttribute("Item")
	return if i == "" then nil else i
end

local ITEM_LOOK = {
	food = { Vector3.new(1, 1.3, 1), Color3.fromRGB(206, 88, 62) }, water = { Vector3.new(0.9, 1.4, 0.9), Color3.fromRGB(110, 170, 190) },
	leash = { Vector3.new(0.3, 2, 0.3), Color3.fromRGB(206, 88, 62) }, brush = { Vector3.new(0.5, 0.5, 1.3), Color3.fromRGB(190, 146, 72) },
	report = { Vector3.new(1, 0.1, 1.4), Color3.fromRGB(232, 226, 206) }, fuelcan = { Vector3.new(1, 1.7, 1.5), Color3.fromRGB(190, 146, 72) },
	crate = { Vector3.new(2.4, 2.4, 2.4), Color3.fromRGB(122, 88, 60) }, rag = { Vector3.new(1, 0.3, 0.8), Color3.fromRGB(232, 224, 202) },
	doll = { Vector3.new(0.9, 1.8, 0.9), Color3.fromRGB(188, 142, 94) },
}

function Survivors.setItem(player: Player, item: string?)
	player:SetAttribute("Item", item or "")
	local c = player.Character
	local root = World.root(player)
	if not (c and root) then
		return
	end
	local old = c:FindFirstChild("CarriedItem")
	if old then
		old:Destroy()
	end
	local look = item and ITEM_LOOK[item]
	if look then
		local p: any = Instance.new("Part")
		p.Name = "CarriedItem"
		p.Size = look[1]
		p.Color = look[2]
		p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, true
		p.CFrame = root.CFrame * CFrame.new(1.1, 0, -1.6)
		p.Parent = c
		local w: any = Instance.new("WeldConstraint")
		w.Part0, w.Part1 = root, p
		w.Parent = p
	end
end

local function clearRevive(player: Player)
	local off = reviveOffer[player]
	if off then
		reviveOffer[player] = nil
		off()
	end
end

function Survivors.revive(player: Player, hearts: number?)
	clearRevive(player)
	player:SetAttribute("Down", false)
	player:SetAttribute("Hearts", math.min(hearts or 1, Survivors.maxHearts(player)))
	Survivors.refresh(player)
end

local function goDown(player: Player)
	player:SetAttribute("Down", true)
	Survivors.setItem(player, nil)
	Survivors.refresh(player)
	World.notify(player, "down", "bad")
	local root = World.root(player)
	if root then
		clearRevive(player)
		reviveOffer[player] = Stations.offerOn(root, {
			act = "revive", hold = Config.ReviveHold,
			callback = function(helper)
				if helper ~= player then
					Survivors.revive(player, 1)
				end
			end,
		})
	end
end

function Survivors.hurt(player: Player, enemyId: string?): boolean
	if not playing or player:GetAttribute("Down") then
		return false
	end
	local now = os.clock()
	if now - (lastHurt[player] or -99) < Config.HurtCooldown then
		return false
	end
	lastHurt[player] = now
	local hearts = (player:GetAttribute("Hearts") or 1) - 1
	player:SetAttribute("Hearts", hearts)
	World.effect(player, "scare", enemyId)
	if enemyId then
		World.notify(player, "struck", "bad", "@e_" .. enemyId)
	end
	if hearts <= 0 then
		goDown(player)
	end
	return true
end

function Survivors.setTied(player: Player, tied: boolean)
	player:SetAttribute("Tied", tied)
	Survivors.refresh(player)
end

function Survivors.restoreAll()
	for _, p in World.players() do
		p:SetAttribute("Tied", false)
		Survivors.setItem(p, nil)
		Survivors.revive(p, 99)
	end
end

function Survivors.setPlaying(on: boolean)
	playing = on
end

function Survivors.teleport(player: Player, position: Vector3)
	local c: any = player.Character
	if c and World.root(player) then
		c:PivotTo(CFrame.new(position + Vector3.new(0, 3.5, 0)))
	end
end

function Survivors.join(player: Player)
	player:SetAttribute("Down", false)
	player:SetAttribute("Tied", false)
	player:SetAttribute("Item", "")
	player:SetAttribute("Hearts", Survivors.maxHearts(player))
	local function onCharacter(c: any)
		local h = c:WaitForChild("Humanoid", 10)
		local root = c:WaitForChild("HumanoidRootPart", 10)
		if not (h and root) then
			return
		end
		clearRevive(player)
		player:SetAttribute("Tied", false)
		Survivors.setItem(player, nil)
		-- Reaparecer durante la partida: en casa, y sin saltarse el estado de caido
		if playing then
			task.wait(0.2)
			Survivors.teleport(player, World.spot("Inside"))
			if player:GetAttribute("Down") then
				goDown(player)
			end
		end
		Survivors.refresh(player)
		h.Died:Connect(function()
			clearRevive(player)
			if playing and not player:GetAttribute("Down") then
				local left = (player:GetAttribute("Hearts") or 1) - 1
				player:SetAttribute("Hearts", left)
				if left <= 0 then
					player:SetAttribute("Down", true)
				end
			end
		end)
	end
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then
		task.spawn(onCharacter, player.Character)
	end
end

function Survivors.leave(player: Player)
	clearRevive(player)
	lastHurt[player] = nil
end

-- Quien cae al agua vuelve al muelle.
function Survivors.watchSea()
	task.spawn(function()
		while true do
			task.wait(0.5)
			for _, p in World.players() do
				local r = World.root(p)
				if r and r.Position.Y < -4.5 then
					r.AssemblyLinearVelocity = Vector3.zero
					Survivors.teleport(p, if playing then World.spot("Yard") else World.spot("DogStart"))
				end
			end
		end
	end)
end

return Survivors
