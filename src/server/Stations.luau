-- Botones de interaccion. offer() crea un ProximityPrompt y devuelve una funcion para quitarlo.
-- Varios botones pueden convivir en el mismo objeto: cada uno usa una tecla distinta.
local World = require(script.Parent.World)

local Stations = {}

export type Offer = { act: string, hold: number?, distance: number?, needs: string?, gives: string?, symbol: string?, callback: (Player) -> () }

local KEYS = { Enum.KeyCode.E, Enum.KeyCode.R, Enum.KeyCode.G, Enum.KeyCode.T }
local Survivors: any -- se asigna al iniciar para evitar una dependencia circular

function Stations.init(survivors: any)
	Survivors = survivors
end

function Stations.offerOn(target: any, o: Offer): () -> ()
	local used = {}
	for _, c in target:GetChildren() do
		if c:IsA("ProximityPrompt") then
			used[c.KeyboardKeyCode] = true
		end
	end
	local prompt: any = Instance.new("ProximityPrompt")
	for i, key in KEYS do
		if not used[key] then
			prompt.KeyboardKeyCode = key
			prompt.UIOffset = Vector2.new(0, (i - 1) * -76)
			break
		end
	end
	prompt.Name = "Prompt"
	prompt.HoldDuration = o.hold or 0
	prompt.MaxActivationDistance = o.distance or 9
	prompt.RequiresLineOfSight = false
	prompt.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
	prompt:SetAttribute("Act", o.act)
	prompt:SetAttribute("Symbol", o.symbol)
	prompt.Parent = target

	prompt.Triggered:Connect(function(player: Player)
		if not Survivors.isUp(player) then
			return
		end
		local item = Survivors.item(player)
		if o.needs and item ~= o.needs then
			World.notify(player, "need_item", "warn", "@i_" .. o.needs)
			return
		end
		if o.gives and item and item ~= o.gives then
			World.notify(player, "hands_full", "warn")
			return
		end
		o.callback(player)
	end)
	return function()
		prompt:Destroy()
	end
end

function Stations.offer(name: string, o: Offer): () -> ()
	return Stations.offerOn(World.station(name), o)
end

return Stations
