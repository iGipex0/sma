-- Interfaz durante la partida.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ui = require(script.Parent:WaitForChild("Ui"))
local Config = require(ReplicatedStorage.Shared.Config)

local Hud = {}
local player = Players.LocalPlayer
local state = ReplicatedStorage:WaitForChild("State")

function Hud.start(send: (string, any?) -> (), toggleTorch: () -> ())
	local gui = Ui.screen("Hud", 1)

	-- Reloj
	local top = Ui.new("Frame", { Parent = gui, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.fromOffset(280, 62), BackgroundTransparency = 1 })
	local phaseLabel = Ui.new("TextLabel", { Parent = top, Size = UDim2.new(1, 0, 0, 30), Font = Ui.Title, TextSize = 24 })
	local timer = Ui.new("TextLabel", { Parent = top, Position = UDim2.fromOffset(0, 32), Size = UDim2.new(1, 0, 0, 26), Font = Ui.Bold, TextSize = 22, TextColor3 = Ui.Amber })

	-- Itinerario
	local chores = Ui.new("Frame", { Parent = gui, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 64), Size = UDim2.fromOffset(280, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Ui.Ink, BackgroundTransparency = 0.25 }, { Ui.corner(8), Ui.pad(14, 12), Ui.list(6) })

	-- Medidores
	local left = Ui.new("Frame", { Parent = gui, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -14), Size = UDim2.fromOffset(240, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Ui.Ink, BackgroundTransparency = 0.25 }, { Ui.corner(8), Ui.pad(14, 12), Ui.list(8) })
	if UserInputService.TouchEnabled then -- en movil, lejos del joystick
		left.AnchorPoint = Vector2.zero
		left.Position = UDim2.fromOffset(14, 64)
	end
	local hearts = Ui.new("TextLabel", { Parent = left, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 26), TextSize = 26, TextColor3 = Ui.Coral, TextXAlignment = Enum.TextXAlignment.Left })
	local function gauge(order: number, key: string, color: Color3)
		local holder = Ui.new("Frame", { Parent = left, LayoutOrder = order, Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1 })
		Ui.new("TextLabel", { Parent = holder, Size = UDim2.new(0.6, 0, 0, 18), Text = Ui.t(key), TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left })
		local value = Ui.new("TextLabel", { Parent = holder, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.4, 0, 0, 18), TextSize = 16, Font = Ui.Bold, TextXAlignment = Enum.TextXAlignment.Right })
		local track = Ui.new("Frame", { Parent = holder, Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, 8), BackgroundColor3 = Ui.Line }, { Ui.corner(4) })
		local fill = Ui.new("Frame", { Parent = track, Size = UDim2.fromScale(1, 1), BackgroundColor3 = color }, { Ui.corner(4) })
		return function(n: number)
			value.Text = tostring(n)
			fill.BackgroundColor3 = if n < 30 then Ui.Coral else color
			Ui.tween(fill, 0.3, { Size = UDim2.fromScale(math.clamp(n / 100, 0, 1), 1) })
		end, holder
	end
	local setCalm = gauge(2, "calm", Ui.Sea)
	local setLight, lightHolder = gauge(3, "light", Ui.Amber)
	local info = Ui.new("TextLabel", { Parent = left, LayoutOrder = 4, Size = UDim2.new(1, 0, 0, 20), TextSize = 16, TextColor3 = Ui.Muted, TextXAlignment = Enum.TextXAlignment.Left })

	-- Botones (raton y tactil). Las teclas equivalentes estan en Main
	local bar = Ui.new("Frame", { Parent = gui, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.fromOffset(330, 44), BackgroundTransparency = 1 }, { Ui.list(8, true) })
	Ui.button({ Parent = bar, Text = Ui.t("whistle") .. " [Q]", TextSize = 16, Size = UDim2.fromOffset(104, 44) }, false, function() send("whistle") end)
	Ui.button({ Parent = bar, Text = Ui.t("torch") .. " [F]", TextSize = 16, Size = UDim2.fromOffset(110, 44) }, false, toggleTorch)
	local sprinting = false
	local sprint
	sprint = Ui.button({ Parent = bar, Text = Ui.t("sprint"), TextSize = 16, Size = UDim2.fromOffset(100, 44) }, false, function()
		sprinting = not sprinting
		sprint.TextColor3 = if sprinting then Ui.Amber else Ui.Foam
		send("sprint", sprinting)
	end)

	-- Forcejeo y revivir
	local pull = Ui.button({ Parent = gui, Visible = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.62), Size = UDim2.fromOffset(260, 92), Text = Ui.t("struggle"), TextSize = 38 }, true, function() send("struggle") end)
	local revive = Ui.button({ Parent = gui, Visible = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.62), Size = UDim2.fromOffset(280, 56), Text = Ui.t("revive_robux") }, true, function() send("robux", "revive") end)

	local function refresh()
		local phase = state:GetAttribute("Phase") or "lobby"
		local night = state:GetAttribute("Night") or 0
		local playing = phase == "evening" or phase == "night" or phase == "dawn"
		phaseLabel.Text = if phase == "evening" or phase == "night" then Ui.t("phase_" .. phase, tostring(night)) else Ui.t("phase_" .. phase)
		left.Visible, bar.Visible = playing, playing
		chores.Visible = phase == "evening"
		lightHolder.Visible = phase == "night"
		setCalm(state:GetAttribute("Calm") or 0)
		setLight(state:GetAttribute("Fuel") or 0)
		local h = math.max(0, player:GetAttribute("Hearts") or 0)
		hearts.Text = string.rep("♥ ", h) .. string.rep("♡ ", math.max(0, Config.Hearts - h))
		local item = player:GetAttribute("Item")
		info.Text = if item and item ~= "" then Ui.t("carrying", "@i_" .. item) else Ui.t("pages", tostring(state:GetAttribute("Pages") or 0))
		pull.Visible = player:GetAttribute("Tied") == true
		revive.Visible = playing and player:GetAttribute("Down") == true and Config.ProductRevive ~= 0
	end
	state.AttributeChanged:Connect(refresh)
	player.AttributeChanged:Connect(refresh)
	refresh()

	local function drawChores()
		for _, c in chores:GetChildren() do
			if c:IsA("TextLabel") then
				c:Destroy()
			end
		end
		local function row(order: number, text: string, color: Color3, bold: boolean?)
			Ui.new("TextLabel", { Parent = chores, LayoutOrder = order, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = text, TextColor3 = color, TextSize = if bold then 19 else 17, Font = if bold then Ui.Bold else Ui.Body, TextXAlignment = Enum.TextXAlignment.Left })
		end
		row(0, Ui.t("todo"), Ui.Foam, true)
		local list = HttpService:JSONDecode(state:GetAttribute("Chores") or "[]")
		local allDone = true
		for i, c in list do
			local count = if c.total > 1 and not c.done then ` {c.n}/{c.total}` else ""
			row(i, (if c.done then "✓  " else "○  ") .. Ui.t("c_" .. c.id) .. count, if c.done then Ui.Sea else Ui.Foam)
			allDone = allDone and c.done
		end
		row(99, "○  " .. Ui.t("light_lamp"), if allDone then Ui.Amber else Ui.Muted)
	end
	state:GetAttributeChangedSignal("Chores"):Connect(drawChores)
	drawChores()

	task.spawn(function()
		while true do
			local phase = state:GetAttribute("Phase")
			local left_ = (state:GetAttribute("PhaseEnds") or 0) - workspace:GetServerTimeNow()
			timer.Text = if (phase == "evening" or phase == "night") and left_ > 0 then string.format("%d:%02d", left_ // 60, left_ % 60) else ""
			task.wait(0.25)
		end
	end)
end

return Hud
