-- Tienda de monedas y compras con Robux.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config)
local Shop = require(Shared.Shop)
local World = require(script.Parent.World)
local Data = require(script.Parent.Data)
local Survivors = require(script.Parent.Survivors)

local ShopService = {}

function ShopService.buy(player: Player, id: any)
	local item = Shop.ById[id]
	local p = Data.get(player)
	if not (item and p) or p.owned[id] then
		return
	end
	if p.coins < item.price then
		World.notify(player, "poor", "warn")
		return
	end
	p.coins -= item.price
	p.owned[id] = true
	p.equipped[item.slot] = id
	Survivors.refresh(player)
	Data.sync(player)
end

function ShopService.equip(player: Player, id: any)
	local item = Shop.ById[id]
	local p = Data.get(player)
	if item and p and p.owned[id] then
		p.equipped[item.slot] = if p.equipped[item.slot] == id then nil else id
		Survivors.refresh(player)
		Data.sync(player)
	end
end

function ShopService.robux(player: Player, what: any)
	local id = if what == "vip" then Config.GamePassVIP elseif what == "revive" then Config.ProductRevive elseif what == "coins" then Config.ProductCoins else 0
	if id == 0 then
		World.notify(player, "not_configured", "warn")
	elseif what == "vip" then
		MarketplaceService:PromptGamePassPurchase(player, id)
	else
		MarketplaceService:PromptProductPurchase(player, id)
	end
end

function ShopService.checkVIP(player: Player)
	if Config.GamePassVIP == 0 then
		return
	end
	local ok, owns = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, Config.GamePassVIP)
	end)
	player:SetAttribute("VIP", ok and owns)
end

function ShopService.init()
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: any, passId, bought)
		if bought and passId == Config.GamePassVIP then
			player:SetAttribute("VIP", true)
		end
	end)
	-- Roblox repite el recibo hasta que se confirma: se apunta cada compra para no entregarla dos veces.
	MarketplaceService.ProcessReceipt = function(info: any)
		local player = Players:GetPlayerByUserId(info.PlayerId)
		local p = player and Data.get(player)
		if not (player and p) then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		local key = tostring(info.PurchaseId)
		if not table.find(p.receipts, key) then
			if info.ProductId == Config.ProductRevive then
				Survivors.revive(player, 2)
			elseif info.ProductId == Config.ProductCoins then
				Data.addRaw(player, Config.ProductCoinsAmount)
			else
				return Enum.ProductPurchaseDecision.NotProcessedYet
			end
			table.insert(p.receipts, key)
			if #p.receipts > 50 then
				table.remove(p.receipts, 1)
			end
		end
		-- Solo se confirma si ha quedado guardada; si no, Roblox lo reintentara.
		if Data.save(player) then
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
end

return ShopService
