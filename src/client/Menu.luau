-- Muelle (elegir perro), tienda, bitacora y pantalla de final.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ui = require(script.Parent:WaitForChild("Ui"))
local Config = require(ReplicatedStorage.Shared.Config)
local Shop = require(ReplicatedStorage.Shared.Shop)
local Enemies = require(ReplicatedStorage.Shared.Enemies)
local DogBuilder = require(ReplicatedStorage.Shared.DogBuilder)

local Menu = {}
local player = Players.LocalPlayer
local state = ReplicatedStorage:WaitForChild("State")
local profile: any = { coins = 0, owned = {}, equipped = {}, log = {}, endings = {} }
local redraw: { () -> () } = {}

function Menu.setProfile(p: any)
	profile = p
	for _, fn in redraw do
		fn()
	end
end

local function clear(frame: any)
	for _, c in frame:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

function Menu.start(send: (string, any?) -> ())
	local gui = Ui.screen("Menu", 3)

	-- Ventana reutilizada por la tienda y la bitacora ------------------------------
	local window = Ui.new("Frame", { Parent = gui, Visible = false, ZIndex = 5, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(720, 520), BackgroundColor3 = Ui.Ink }, { Ui.corner(10), Ui.stroke() })
	local title = Ui.new("TextLabel", { Parent = window, Position = UDim2.fromOffset(28, 20), Size = UDim2.new(1, -330, 0, 36), Font = Ui.Title, TextSize = 28, TextXAlignment = Enum.TextXAlignment.Left })
	local side = Ui.new("TextLabel", { Parent = window, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -150, 0, 24), Size = UDim2.fromOffset(240, 30), TextColor3 = Ui.Amber, Font = Ui.Bold, TextXAlignment = Enum.TextXAlignment.Right })
	Ui.button({ Parent = window, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 18), Size = UDim2.fromOffset(110, 40), Text = Ui.t("close") }, false, function() window.Visible = false end)
	local scroll = Ui.new("ScrollingFrame", { Parent = window, Position = UDim2.fromOffset(20, 76), Size = UDim2.new(1, -40, 1, -96), BackgroundTransparency = 1, ScrollBarThickness = 6, ScrollBarImageColor3 = Ui.Line, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, { Ui.list(8), Ui.pad(4, 4) })
	local view = ""

	local function row(order: number, name: string, detail: string?, color: Color3): any
		local r = Ui.new("Frame", { Parent = scroll, LayoutOrder = order, Size = UDim2.new(1, -10, 0, if detail then 66 else 54), BackgroundColor3 = Ui.Panel }, { Ui.corner(8) })
		Ui.new("TextLabel", { Parent = r, Position = UDim2.fromOffset(16, if detail then 8 else 0), Size = UDim2.new(1, -200, 0, if detail then 24 else 54), Text = name, TextColor3 = color, Font = Ui.Bold, TextXAlignment = Enum.TextXAlignment.Left })
		if detail then
			Ui.new("TextLabel", { Parent = r, Position = UDim2.fromOffset(16, 32), Size = UDim2.new(1, -32, 0, 26), Text = detail, TextSize = 16, TextColor3 = Ui.Muted, TextXAlignment = Enum.TextXAlignment.Left })
		end
		return r
	end

	local function drawWindow()
		if not window.Visible then
			return
		end
		clear(scroll)
		if view == "shop" then
			title.Text = Ui.t("shop")
			side.Text = Ui.t("coins", tostring(profile.coins))
			for i, item in Shop.Items do
				local r = row(i, Ui.t("s_" .. item.id), nil, Ui.Foam)
				local owned = profile.owned[item.id]
				local on = profile.equipped[item.slot] == item.id
				Ui.button({ Parent = r, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(160, 38), TextSize = 16,
					Text = if on then Ui.t("equipped") elseif owned then Ui.t("equip") else `{Ui.t("buy")} · {item.price}` }, not owned and profile.coins >= item.price, function()
					send(if owned then "equip" else "buy", item.id)
				end)
			end
			for i, r in { { "vip", Ui.t("vip"), Config.GamePassVIP }, { "coins", Ui.t("coins_pack", tostring(Config.ProductCoinsAmount)), Config.ProductCoins } } do
				local f = row(100 + i, r[2], nil, Ui.Amber)
				local ready = r[3] ~= 0
				local owned = r[1] == "vip" and player:GetAttribute("VIP")
				Ui.button({ Parent = f, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(160, 38), TextSize = 16,
					Active = ready, Text = if owned then Ui.t("equipped") elseif ready then "Robux" else Ui.t("unavailable") }, false, function()
					if ready and not owned then
						send("robux", r[1])
					end
				end)
			end
		else
			title.Text = Ui.t("logbook")
			local n = 0
			for _ in profile.endings do
				n += 1
			end
			side.Text = Ui.t("endings_seen", tostring(n))
			for i, e in Enemies.List do
				local seen = profile.log[e.id]
				row(i, if seen then Ui.t("e_" .. e.id) else "· · ·", if seen then Ui.t("l_" .. e.id) else Ui.t("log_locked"), if seen then Ui.Foam else Ui.Muted)
			end
		end
	end
	table.insert(redraw, drawWindow)
	local function open(which: string)
		window.Visible = not (window.Visible and view == which)
		view = which
		scroll.CanvasPosition = Vector2.zero
		drawWindow()
	end

	local corner = Ui.new("Frame", { Parent = gui, Position = UDim2.fromOffset(14, 14), Size = UDim2.fromOffset(240, 40), BackgroundTransparency = 1 }, { Ui.list(8, true) })
	Ui.button({ Parent = corner, Text = Ui.t("logbook"), TextSize = 16, Size = UDim2.fromOffset(104, 40) }, false, function() open("log") end)
	Ui.button({ Parent = corner, Text = Ui.t("shop"), TextSize = 16, Size = UDim2.fromOffset(90, 40) }, false, function() open("shop") end)

	-- Muelle ---------------------------------------------------------------------------
	local lobby = Ui.new("Frame", { Parent = gui, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 26), Size = UDim2.fromOffset(400, 560), BackgroundColor3 = Ui.Ink, BackgroundTransparency = 0.08 }, { Ui.corner(10), Ui.stroke() })
	Ui.new("TextLabel", { Parent = lobby, Position = UDim2.fromOffset(24, 20), Size = UDim2.new(1, -48, 0, 44), Font = Ui.Title, TextSize = 38, Text = Config.Title, TextColor3 = Ui.Amber, TextXAlignment = Enum.TextXAlignment.Left })
	Ui.new("TextLabel", { Parent = lobby, Position = UDim2.fromOffset(24, 66), Size = UDim2.new(1, -48, 0, 24), Text = Ui.t("subtitle"), TextColor3 = Ui.Muted, TextXAlignment = Enum.TextXAlignment.Left })
	local preview = Ui.new("ViewportFrame", { Parent = lobby, Position = UDim2.fromOffset(24, 102), Size = UDim2.new(1, -48, 0, 170), BackgroundColor3 = Ui.Panel, Ambient = Color3.fromRGB(150, 160, 165), LightColor = Color3.fromRGB(255, 226, 180), LightDirection = Vector3.new(-1, -1, 0.6) }, { Ui.corner(8) })
	local cam = Ui.new("Camera", { Parent = preview, FieldOfView = 34 })
	preview.CurrentCamera = cam
	local pickLabel = Ui.new("TextLabel", { Parent = lobby, Position = UDim2.fromOffset(24, 282), Size = UDim2.new(1, -48, 0, 24), Font = Ui.Bold, TextXAlignment = Enum.TextXAlignment.Left })
	local grid = Ui.new("Frame", { Parent = lobby, Position = UDim2.fromOffset(24, 312), Size = UDim2.new(1, -48, 0, 92), BackgroundTransparency = 1 }, { Ui.new("UIGridLayout", { CellSize = UDim2.fromOffset(108, 42), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
	local breedButtons = {}
	for i, b in DogBuilder.Breeds do
		breedButtons[b.id] = Ui.button({ Parent = grid, LayoutOrder = i, Text = Ui.t("b_" .. b.id), TextSize = 16 }, false, function() send("breed", b.id) end)
	end
	local nameBox = Ui.new("TextBox", { Parent = lobby, Position = UDim2.fromOffset(24, 416), Size = UDim2.new(1, -48, 0, 46), BackgroundColor3 = Ui.Panel, PlaceholderText = Ui.t("dog_name"), PlaceholderColor3 = Ui.Muted, ClearTextOnFocus = false, Text = "" }, { Ui.corner(8), Ui.stroke() })
	nameBox.FocusLost:Connect(function()
		send("name", nameBox.Text)
	end)
	local go = Ui.button({ Parent = lobby, Position = UDim2.fromOffset(24, 482), Size = UDim2.new(1, -48, 0, 54), TextSize = 20 }, true, function()
		send("ready", not player:GetAttribute("Ready"))
	end)

	local shown = ""
	local model: any
	local function refresh()
		local phase = state:GetAttribute("Phase") or "lobby"
		lobby.Visible = phase == "lobby"
		local breed = state:GetAttribute("Breed") or "mutt"
		local host = state:GetAttribute("Host") == player.UserId
		pickLabel.Text = if host then Ui.t("choose_breed") else Ui.t("host_picks", state:GetAttribute("HostName") or "")
		for id, b in breedButtons do
			b.TextColor3 = if id == breed then Ui.Amber else Ui.Foam
			b.Active = host
		end
		nameBox.TextEditable = host
		if not nameBox:IsFocused() then
			nameBox.Text = state:GetAttribute("DogName") or ""
		end
		go.Text = if player:GetAttribute("Ready") then Ui.t("ready_wait") else Ui.t("ready")
		if breed ~= shown then
			shown = breed
			if model then
				model:Destroy()
			end
			model = DogBuilder.build(breed)
			model.Parent = preview
		end
	end
	RunService.RenderStepped:Connect(function()
		if lobby.Visible then
			local a = os.clock() * 0.5
			cam.CFrame = CFrame.lookAt(Vector3.new(math.sin(a) * 11, 4.6, -math.cos(a) * 11), Vector3.new(0, 2, 0))
		end
	end)

	-- Final ------------------------------------------------------------------------------
	local ending = Ui.new("Frame", { Parent = gui, Visible = false, ZIndex = 10, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(640, 260), BackgroundColor3 = Ui.Ink }, { Ui.corner(10), Ui.stroke(Ui.Amber) })
	local endTitle = Ui.new("TextLabel", { Parent = ending, Position = UDim2.fromOffset(36, 40), Size = UDim2.new(1, -72, 0, 54), Font = Ui.Title, TextSize = 42 })
	local endText = Ui.new("TextLabel", { Parent = ending, Position = UDim2.fromOffset(60, 112), Size = UDim2.new(1, -120, 0, 110), TextSize = 21 })
	local function refreshEnding()
		local kind = state:GetAttribute("Ending")
		ending.Visible = kind ~= nil and kind ~= ""
		if ending.Visible then
			endTitle.Text = Ui.t("ending_" .. kind)
			endTitle.TextColor3 = if kind == "bad" then Ui.Coral else Ui.Amber
			endText.Text = Ui.t(`ending_{kind}_t`, state:GetAttribute("DogName") or "")
		end
	end

	state.AttributeChanged:Connect(function()
		refresh()
		refreshEnding()
	end)
	player.AttributeChanged:Connect(refresh)
	refresh()
	refreshEnding()
end

return Menu
