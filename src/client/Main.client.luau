-- Punto de entrada del cliente.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local toClient: any = ReplicatedStorage:WaitForChild("ToClient")
local fromClient: any = ReplicatedStorage:WaitForChild("FromClient")
local Ui = require(script.Parent:WaitForChild("Ui"))
local Hud = require(script.Parent:WaitForChild("Hud"))
local Menu = require(script.Parent:WaitForChild("Menu"))
local Effects = require(script.Parent:WaitForChild("Effects"))

local function send(name: string, value: any?)
	fromClient:FireServer(name, value)
end

Effects.start(send)
Hud.start(send, Effects.toggleTorch)
Menu.start(send)

toClient.OnClientEvent:Connect(function(name: string, ...: any)
	if name == "profile" then
		Menu.setProfile(...)
	elseif Effects.handlers[name] then
		Effects.handlers[name](...)
	end
end)
send("sync")

-- Traduce los botones de interaccion segun llegan
local function localize(prompt: any)
	if not prompt:IsA("ProximityPrompt") then
		return
	end
	local function apply()
		local act = prompt:GetAttribute("Act")
		if act then
			local symbol = prompt:GetAttribute("Symbol")
			prompt.ActionText = Ui.t("a_" .. act) .. (if symbol then " " .. symbol else "")
		end
	end
	apply()
	prompt:GetAttributeChangedSignal("Act"):Connect(apply)
end
workspace.DescendantAdded:Connect(localize)
for _, d in workspace:GetDescendants() do
	localize(d)
end

UserInputService.InputBegan:Connect(function(input, handled)
	if handled then
		return
	end
	if input.KeyCode == Enum.KeyCode.F then
		Effects.toggleTorch()
	elseif input.KeyCode == Enum.KeyCode.Q then
		send("whistle")
	elseif input.KeyCode == Enum.KeyCode.LeftShift then
		send("sprint", true)
	elseif input.KeyCode == Enum.KeyCode.Space then
		send("struggle")
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift then
		send("sprint", false)
	end
end)
