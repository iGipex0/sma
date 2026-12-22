-- Avisos, sonidos, sustos, linterna, haz del faro y animacion del perro y las puertas.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ui = require(script.Parent:WaitForChild("Ui"))
local Config = require(ReplicatedStorage.Shared.Config)
local EnemyBuilder = require(ReplicatedStorage.Shared.EnemyBuilder)
EnemyBuilder.Models = require(ReplicatedStorage.Shared.Models)

local Effects = {}
local player = Players.LocalPlayer
local state = ReplicatedStorage:WaitForChild("State")
local gui, toasts, story, storyText, big, flash, face, faceCam
local shake = 0
local tone: any

function Effects.sound(name: string, position: Vector3?, looped: boolean?, volume: number?): any
	local id = Config.Sounds[name]
	if not id or id == "" then
		return nil
	end
	local s: any = Instance.new("Sound")
	s.SoundId = id
	s.Volume = volume or 0.7
	s.Looped = looped == true
	if position then
		local p: any = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
		p.Size = Vector3.one
		p.Position = position
		p.Parent = workspace
		s.RollOffMaxDistance = 220
		s.RollOffMinDistance = 18
		s.Parent = p
		Debris:AddItem(p, 20)
	else
		s.Parent = gui
		if not looped then
			Debris:AddItem(s, 20)
		end
	end
	s:Play()
	return s
end

local COLORS = { info = Ui.Foam, good = Ui.Sea, warn = Ui.Amber, bad = Ui.Coral, danger = Ui.Coral }
local storyId = 0

function Effects.notify(key: string, style: string, ...: any)
	local text = Ui.t(key, ...)
	if style == "story" then
		storyId += 1
		local mine = storyId
		storyText.Text = text
		story.Visible = true
		task.delay(9, function()
			if storyId == mine then
				story.Visible = false
			end
		end)
		return
	end
	if style == "code" then
		big.Text = text
		big.TextColor3 = Ui.Amber
		task.delay(5, function()
			if big.Text == text then
				big.Text = ""
			end
		end)
		return
	end
	local label = Ui.new("TextLabel", {
		Parent = toasts, LayoutOrder = math.floor(os.clock() * 10), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.15, BackgroundColor3 = Ui.Ink, Text = text, TextColor3 = COLORS[style] or Ui.Foam,
		TextSize = if style == "danger" then 21 else 18, Font = if style == "danger" then Ui.Bold else Ui.Body,
	}, { Ui.corner(8), Ui.pad(16, 10) })
	Debris:AddItem(label, if style == "danger" then 9 else 5)
	-- Nunca mas de cuatro a la vez
	local all = {}
	for _, c in toasts:GetChildren() do
		if c:IsA("TextLabel") then
			table.insert(all, c)
		end
	end
	if #all > 4 then
		table.sort(all, function(a, b)
			return a.LayoutOrder < b.LayoutOrder
		end)
		all[1]:Destroy()
	end
end

local handlers: { [string]: (...any) -> () } = {}
Effects.handlers = handlers
handlers.notify = Effects.notify
function handlers.sound(name, position)
	Effects.sound(name, position)
end
function handlers.scare(enemyId)
	shake = 1
	Effects.sound("scare", nil, false, 0.6)
	flash.BackgroundColor3 = Color3.fromRGB(120, 24, 18)
	flash.BackgroundTransparency = 0.35
	Ui.tween(flash, 1.1, { BackgroundTransparency = 1 })
	if enemyId and EnemyBuilder.can(enemyId) then
		face:ClearAllChildren()
		faceCam = Ui.new("Camera", { Parent = face, FieldOfView = 50 })
		face.CurrentCamera = faceCam
		local m = EnemyBuilder.build(enemyId)
		m.Parent = face
		local cf, size = m:GetBoundingBox()
		local reach = math.max(size.X, size.Y) * 0.95
		local head = cf.Position + Vector3.new(0, size.Y * 0.18, 0)
		faceCam.CFrame = CFrame.lookAt(head + Vector3.new(0.6, 0, -reach - size.Z / 2), head)
		face.Visible = true
		face.ImageTransparency = 0
		face.Size = UDim2.fromScale(0.7, 0.9)
		Ui.tween(face, 0.5, { Size = UDim2.fromScale(1.1, 1.35) })
		task.delay(0.5, function()
			Ui.tween(face, 0.35, { ImageTransparency = 1 })
			task.wait(0.4)
			face.Visible = false
		end)
	end
end
function handlers.knock()
	big.Text = Ui.t("knock")
	big.TextColor3 = Ui.Foam
	shake = math.max(shake, 0.25)
	task.delay(0.4, function()
		big.Text = ""
	end)
end
function handlers.still(seconds)
	big.Text = Ui.t("still")
	big.TextColor3 = Ui.Coral
	shake = math.max(shake, 0.4)
	task.delay(seconds, function()
		big.Text = ""
	end)
end
function handlers.flash()
	flash.BackgroundColor3 = Color3.fromRGB(255, 246, 220)
	flash.BackgroundTransparency = 0.2
	Ui.tween(flash, 0.9, { BackgroundTransparency = 1 })
end
function handlers.hearts(target)
	if not target then
		return
	end
	local b = Ui.new("BillboardGui", { Parent = target, Size = UDim2.fromOffset(60, 60), StudsOffset = Vector3.new(0, 2.4, 0), AlwaysOnTop = true })
	Ui.new("TextLabel", { Parent = b, Size = UDim2.fromScale(1, 1), Text = "♥", TextSize = 40, TextColor3 = Ui.Coral })
	Ui.tween(b, 1.2, { StudsOffset = Vector3.new(0, 5, 0) })
	Debris:AddItem(b, 1.2)
end
function handlers.ball(from, to)
	local ball: any = Instance.new("Part")
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.new(0.9, 0.9, 0.9)
	ball.Color = Ui.Coral
	ball.Anchored, ball.CanCollide = true, false
	ball.Position = from
	ball.Parent = workspace
	local t = 0
	local c
	c = RunService.Heartbeat:Connect(function(dt)
		t = math.min(1, t + dt / 0.9)
		ball.Position = from:Lerp(to, t) + Vector3.new(0, math.sin(t * math.pi) * 9 + 0.5, 0)
		if t >= 1 then
			c:Disconnect()
			Debris:AddItem(ball, 1.6)
		end
	end)
end

-- Linterna ------------------------------------------------------------------
local torchOn = true
local torch: any
function Effects.toggleTorch()
	torchOn = not torchOn
	Effects.sound("ui")
end

-- Animaciones procedurales ----------------------------------------------------
local base: { [any]: CFrame } = setmetatable({}, { __mode = "k" }) :: any
local function pose(model: any, joint: string, rot: CFrame)
	local root = model.PrimaryPart
	local m = root and root:FindFirstChild(joint)
	if m then
		base[m] = base[m] or m.C0
		m.C0 = (base[m] :: CFrame) * rot
	end
end
local seenBark: { [any]: number } = setmetatable({}, { __mode = "k" }) :: any
local barkUntil: { [any]: number } = setmetatable({}, { __mode = "k" }) :: any

local function animateDog(model: any, now: number)
	local root = model.PrimaryPart
	if not root then
		return
	end
	local v = root.AssemblyLinearVelocity
	local speed = Vector3.new(v.X, 0, v.Z).Magnitude
	local swing = math.clamp(speed / 16, 0, 1) * 0.75
	local phase = now * (6 + speed * 0.5)
	for i = 1, 4 do
		local side = if i == 1 or i == 4 then 1 else -1
		pose(model, "Hip" .. i, CFrame.Angles(math.sin(phase) * swing * side, 0, 0))
	end
	local mark = model:GetAttribute("Bark")
	if mark and seenBark[model] ~= mark then
		seenBark[model] = mark
		barkUntil[model] = now + 1.6
	end
	local barking = (barkUntil[model] or 0) > now
	local nod = if barking then -0.25 - math.abs(math.sin(now * 14)) * 0.35 else math.sin(now * 1.4) * 0.06
	pose(model, "Neck", CFrame.Angles(-nod, 0, 0))
	-- La imitacion no mueve la cola: es la pista de "El Otro Ladrido"
	local calm = (state:GetAttribute("Calm") or 50) / 100
	local wag = if model:GetAttribute("Fake") then 0 else math.sin(now * (5 + calm * 9)) * (0.25 + calm * 0.5)
	pose(model, "TailJoint", CFrame.Angles(0, wag, 0))
end

function Effects.start(send: (string, any?) -> ())
	gui = Ui.screen("Effects", 5)
	flash = Ui.new("Frame", { Parent = Ui.new("ScreenGui", { Name = "Flash", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 4, Parent = player.PlayerGui }), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
	face = Ui.new("ViewportFrame", { Parent = flash.Parent, Visible = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.7, 0.9), BackgroundTransparency = 1, Ambient = Color3.fromRGB(120, 130, 140), LightColor = Color3.fromRGB(255, 210, 160) })
	toasts = Ui.new("Frame", { Parent = gui, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 84), Size = UDim2.fromOffset(480, 300), BackgroundTransparency = 1 }, { Ui.list(6) })
	big = Ui.new("TextLabel", { Parent = gui, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(860, 120), Font = Ui.Title, TextSize = 52, Text = "", TextStrokeTransparency = 0.5 })
	story = Ui.new("Frame", { Parent = gui, Visible = false, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -76), Size = UDim2.fromOffset(620, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Color3.fromRGB(232, 224, 202) }, { Ui.corner(4), Ui.pad(24, 18) })
	storyText = Ui.new("TextLabel", { Parent = story, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Font = Ui.Title, TextSize = 20, TextColor3 = Ui.Ink })

	Effects.sound("sea", nil, true, 0.35)
	local nightSound = Effects.sound("night", nil, true, 0)
	state:GetAttributeChangedSignal("Phase"):Connect(function()
		if nightSound then
			Ui.tween(nightSound, 3, { Volume = if state:GetAttribute("Phase") == "night" then 0.45 else 0 })
		end
	end)
	-- El perro gime cuando le queda poca calma
	local lastWhine = -99
	state:GetAttributeChangedSignal("Calm"):Connect(function()
		if (state:GetAttribute("Calm") or 100) < 30 and os.clock() - lastWhine > 9 then
			lastWhine = os.clock()
			local dog: any = workspace:FindFirstChild("Dog")
			Effects.sound("whine", dog and dog.PrimaryPart and dog.PrimaryPart.Position)
		end
	end)
	tone = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")

	-- El servidor no se fia de la posicion de la luz: aqui se comprueba si esta a la vista
	local lookTimer = 0
	local function lookingAtLight(): boolean
		local m = workspace:FindFirstChild("Enemy_luz")
		local cam = workspace.CurrentCamera
		local char = player.Character
		if not (m and cam and char) then
			return false
		end
		local target = m:GetPivot().Position + Vector3.new(0, 7, 0)
		local dir = target - cam.CFrame.Position
		if dir.Magnitude < 1 or cam.CFrame.LookVector:Dot(dir.Unit) < math.cos(math.rad(26)) then
			return false
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local ignore: { any } = { char, m }
		for _, g in workspace.Map.House:GetChildren() do
			if g.Name == "Glass" then
				table.insert(ignore, g)
			end
		end
		params.FilterDescendantsInstances = ignore
		return workspace:Raycast(cam.CFrame.Position, dir, params) == nil
	end

	local map = workspace:WaitForChild("Map")
	RunService.RenderStepped:Connect(function(dt: number)
		local now = os.clock()
		local cam = workspace.CurrentCamera
		if shake > 0.01 and cam then
			cam.CFrame *= CFrame.Angles((math.random() - 0.5) * 0.05 * shake, (math.random() - 0.5) * 0.05 * shake, 0)
			shake *= 0.92
		end
		-- linterna
		local char = player.Character
		local head = char and char:FindFirstChild("Head")
		if head and (not torch or torch.Parent ~= head) then
			torch = Instance.new("SpotLight")
			torch.Face = Enum.NormalId.Front
			torch.Angle = 62
			torch.Color = Color3.fromRGB(255, 232, 196)
			torch.Shadows = true
			torch.Parent = head
		end
		if torch then
			torch.Enabled = torchOn
			torch.Range = player:GetAttribute("LanternRange") or 42
			torch.Brightness = player:GetAttribute("LanternBrightness") or 2
		end
		-- haz del faro
		local lit = state:GetAttribute("Lit")
		local strength = (state:GetAttribute("Fuel") or 0) / 100
		for i = 1, 2 do
			local beam = map.Tower:FindFirstChild("Beam" .. i)
			if beam then
				beam.Transparency = if lit then 0.96 - strength * 0.12 else 1
				beam.CFrame = CFrame.new(beam:GetAttribute("Pivot")) * CFrame.Angles(0, now * 0.7 + (i - 1) * math.pi, 0) * CFrame.new(77, 0, 0)
			end
		end
		-- puertas: se abren cuando alguien se acerca
		for _, d in map.Doors:GetChildren() do
			local closed: CFrame = d:GetAttribute("Closed")
			local near = false
			for _, p in Players:GetPlayers() do
				local r: any = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				near = near or (r ~= nil and (r.Position - closed.Position).Magnitude < 7)
			end
			local hinge = CFrame.new(-d.Size.X / 2, 0, 0)
			local open = closed * hinge * CFrame.Angles(0, math.rad(100), 0) * hinge:Inverse()
			d.CFrame = d.CFrame:Lerp(if near then open else closed, math.min(1, dt * 7))
			for _, p in d:GetChildren() do
				local offset = p:GetAttribute("Offset")
				if offset then
					p.CFrame = d.CFrame * offset
				end
			end
		end
		-- perros, incluidas las imitaciones
		for _, m in workspace:GetChildren() do
			if m.Name == "Dog" and m:IsA("Model") then
				animateDog(m, now)
			end
		end
		-- la calma del perro tine la imagen
		if tone and state:GetAttribute("Phase") == "night" then
			tone.Saturation = -0.08 - (1 - (state:GetAttribute("Calm") or 100) / 100) * 0.45
		elseif tone then
			tone.Saturation = -0.08
		end
		lookTimer += dt
		if lookTimer >= 0.2 then
			lookTimer = 0
			if state:GetAttribute("StrayLight") then
				send("look", lookingAtLight())
			end
		end
	end)
end

return Effects
