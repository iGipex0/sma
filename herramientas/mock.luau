-- Un "Roblox" falso y minimo para ejecutar el juego fuera de Studio, con tiempo virtual.
local roblox = require("@lune/roblox")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
local fs = require("@lune/fs")

local Mock = { now = 0, warnings = {}, frame = {} }
local db = roblox.getReflectionDatabase()
local V3, CF = roblox.Vector3, roblox.CFrame

-- Planificador ----------------------------------------------------------------
local queue = {}
local function push(at, thread, ...)
	table.insert(queue, { at = at, n = #queue, thread = thread, args = table.pack(...) })
end
local function resume(thread, ...)
	if coroutine.status(thread) ~= "suspended" then return end
	local ok, err = coroutine.resume(thread, ...)
	if not ok then
		error(`\n[ERROR EN EL JUEGO] {err}\n{debug.traceback(thread)}`, 0)
	end
end
local task_ = {}
function task_.wait(t)
	local started = Mock.now
	push(Mock.now + math.max(t or 0, 1 / 60), coroutine.running())
	coroutine.yield()
	return Mock.now - started
end
function task_.spawn(f, ...)
	local th = if type(f) == "thread" then f else coroutine.create(f)
	resume(th, ...)
	return th
end
function task_.delay(t, f, ...)
	local th = coroutine.create(f)
	push(Mock.now + math.max(t, 1 / 60), th, ...)
	return th
end
task_.defer = function(f, ...) return task_.delay(0, f, ...) end
Mock.task = task_

function Mock.step(dt)
	Mock.now += dt
	for _, f in Mock.frame do f(dt) end
	local due, rest = {}, {}
	for _, j in queue do table.insert(if j.at <= Mock.now then due else rest, j) end
	queue = rest
	table.sort(due, function(a, b) return if a.at == b.at then a.n < b.n else a.at < b.at end)
	for _, j in due do resume(j.thread, table.unpack(j.args, 1, j.args.n)) end
end

local function Signal()
	local s = { list = {} }
	function s:Connect(f)
		local c = { f = f, Connected = true }
		function c.Disconnect() c.Connected = false; local i = table.find(s.list, c); if i then table.remove(s.list, i) end end
		table.insert(s.list, c)
		return c
	end
	s.Once = s.Connect
	function s:Fire(...) for _, c in table.clone(s.list) do if c.Connected then task_.spawn(c.f, ...) end end end
	function s:Wait() local th = coroutine.running(); local c; c = s:Connect(function(...) c.Disconnect(); resume(th, ...) end); return coroutine.yield() end
	return s
end
Mock.Signal = Signal

-- Instancias ---------------------------------------------------------------------
local EVENTS = {}
for _, e in { "Triggered", "Activated", "FocusLost", "Died", "CharacterAdded", "PlayerAdded", "PlayerRemoving", "OnServerEvent", "OnClientEvent", "Heartbeat", "RenderStepped", "Stepped", "InputBegan", "InputEnded", "AttributeChanged", "DescendantAdded", "ChildAdded", "Changed", "PromptGamePassPurchaseFinished", "Completed" } do EVENTS[e] = true end

local data = setmetatable({}, { __mode = "k" })
local I = {}
local function classProp(class, name)
	local c = class
	while c do
		local info = db:GetClass(c)
		if not info then return nil end
		if info.Properties[name] then return info.Properties[name] end
		c = info.Superclass
	end
	return nil
end
local function isA(class, want)
	local c = class
	while c do
		if c == want then return true end
		local info = db:GetClass(c)
		c = info and info.Superclass
	end
	return want == "Instance"
end
local EXTRA = { LocalPlayer = true, CurrentCamera = true, ProcessReceipt = true, Character = true, DisplayName = true, UserId = true, PrimaryPart = true, Position = true, AssemblyLinearVelocity = true }
local meta = {}
local M = {}
function meta.__index(self, k)
	local d = data[self]
	if k == "Name" then return d.name end
	if k == "ClassName" then return d.class end
	if k == "Parent" then return d.parent end
	if M[k] then return M[k] end
	if EVENTS[k] then d.signals[k] = d.signals[k] or Signal(); return d.signals[k] end
	if d.methods and d.methods[k] then return d.methods[k] end
	if k == "Position" and d.props.CFrame then return d.props.CFrame.Position end
	if d.props[k] ~= nil then return d.props[k] end
	for _, c in d.children do if data[c].name == k then return c end end
	if classProp(d.class, k) or EXTRA[k] then
		local c = d.class
		while c do
			local info = db:GetClass(c)
			local def = info.DefaultProperties[k]
			if def ~= nil then return def end
			c = info.Superclass
		end
		if k == "AssemblyLinearVelocity" then return V3.zero end
		return nil
	end
	error(`'{k}' no existe en {d.class} "{d.name}"`, 2)
end
local function attach(self, parent)
	local d = data[self]
	if d.parent then
		local list = data[d.parent].children
		local i = table.find(list, self)
		if i then table.remove(list, i) end
	end
	d.parent = parent
	if parent then
		assert(data[parent], "Parent no es una instancia")
		table.insert(data[parent].children, self)
		local a = parent
		while a do
			local s = data[a].signals.DescendantAdded
			if s then
				s:Fire(self)
				for _, x in self:GetDescendants() do s:Fire(x) end
			end
			a = data[a].parent
		end
	end
end
function meta.__newindex(self, k, v)
	local d = data[self]
	if d.destroyed and k == "Parent" and v ~= nil then error("Parent bloqueado: instancia destruida", 2) end
	if k == "Name" then d.name = v return end
	if k == "Parent" then attach(self, v) return end
	if k == "Position" and isA(d.class, "BasePart") then d.props.CFrame = CF.new(v) * (d.props.CFrame and d.props.CFrame.Rotation or CF.new()) return end
	local info = classProp(d.class, k)
	if not info and not EXTRA[k] then error(`La propiedad '{k}' no existe en {d.class}`, 2) end
	local old = d.props[k]
	if v ~= nil and info then
		local dt = info.Datatype
		local got = typeof(v)
		if string.sub(dt, 1, 5) == "Enum." then
			if got ~= "EnumItem" or string.sub(tostring(v), 1, #dt + 1) ~= dt .. "." then error(`{d.class}.{k} espera {dt} y recibe {tostring(v)}`, 2) end
		elseif (dt == "String" or dt == "Bool") and got ~= (if dt == "String" then "string" else "boolean") then
			error(`{d.class}.{k} espera {dt} y recibe {got}`, 2)
		elseif (dt == "Vector3" or dt == "CFrame" or dt == "Color3" or dt == "UDim2" or dt == "UDim" or dt == "Vector2") and got ~= dt then
			error(`{d.class}.{k} espera {dt} y recibe {got}`, 2)
		elseif (string.find(dt, "Int") or string.find(dt, "Float")) and got ~= "number" then
			error(`{d.class}.{k} espera un numero y recibe {got}`, 2)
		end
	end
	d.props[k] = v
	if old ~= v and d.propSignals and d.propSignals[k] then d.propSignals[k]:Fire() end
	if isA(d.class, "Model") or k ~= "CFrame" then return end
	-- las piezas soldadas siguen a la raiz
	if old and d.name == "HumanoidRootPart" and d.parent then
		local delta = v * old:Inverse()
		for _, x in d.parent:GetDescendants() do
			if x ~= self and data[x].props.CFrame and isA(data[x].class, "BasePart") then data[x].props.CFrame = delta * data[x].props.CFrame end
		end
	end
end
meta.__tostring = function(self) return data[self].name end

function I.new(class)
	assert(db:GetClass(class), `La clase {class} no existe`)
	local o = setmetatable({}, meta)
	data[o] = { class = class, name = class, children = {}, props = {}, attrs = {}, signals = {}, attrSignals = {} }
	if isA(class, "BasePart") then data[o].props.CFrame = CF.new(); data[o].props.Size = V3.new(4, 1.2, 2) end
	return o
end
Mock.Instance = I
Mock.data = data

function M.IsA(s, c) return isA(data[s].class, c) end
function M.GetChildren(s) return table.clone(data[s].children) end
function M.GetDescendants(s)
	local out = {}
	local function go(x) for _, c in data[x].children do table.insert(out, c) go(c) end end
	go(s)
	return out
end
function M.FindFirstChild(s, n) for _, c in data[s].children do if data[c].name == n then return c end end return nil end
function M.FindFirstChildOfClass(s, n) for _, c in data[s].children do if data[c].class == n then return c end end return nil end
function M.WaitForChild(s, n) return M.FindFirstChild(s, n) or error(`WaitForChild sin resultado: {n} en {data[s].name}`, 2) end
function M.ClearAllChildren(s) for _, c in table.clone(data[s].children) do c:Destroy() end end
function M.Destroy(s)
	local d = data[s]
	if d.destroyed then return end
	for _, c in table.clone(d.children) do c:Destroy() end
	attach(s, nil)
	d.destroyed = true
end
function M.GetAttribute(s, k) return data[s].attrs[k] end
function M.SetAttribute(s, k, v)
	local d = data[s]
	assert(v == nil or table.find({ "string", "number", "boolean", "Vector3", "CFrame", "Color3" }, typeof(v)), `Atributo {k} de tipo no valido: {typeof(v)}`)
	if d.attrs[k] == v then return end
	d.attrs[k] = v
	if d.signals.AttributeChanged then d.signals.AttributeChanged:Fire(k) end
	if d.attrSignals[k] then d.attrSignals[k]:Fire() end
end
function M.GetAttributeChangedSignal(s, k) local d = data[s]; d.attrSignals[k] = d.attrSignals[k] or Signal(); return d.attrSignals[k] end
function M.GetPropertyChangedSignal(s, k) local d = data[s]; d.propSignals = d.propSignals or {}; d.propSignals[k] = d.propSignals[k] or Signal(); return d.propSignals[k] end
function M.Clone(s)
	local d = data[s]
	local c = I.new(d.class)
	data[c].name, data[c].props, data[c].attrs = d.name, table.clone(d.props), table.clone(d.attrs)
	for _, x in d.children do x:Clone().Parent = c end
	return c
end
function M.GetPivot(s) return s.PrimaryPart.CFrame end
function M.PivotTo(s, cf)
	local root = s.PrimaryPart
	if data[root].name == "HumanoidRootPart" then root.CFrame = cf return end
	local delta = cf * root.CFrame:Inverse()
	for _, x in s:GetDescendants() do if isA(data[x].class, "BasePart") then data[x].props.CFrame = delta * data[x].props.CFrame end end
end
function M.GetBoundingBox(s) return s:GetPivot(), V3.new(5, 8, 5) end
function M.Play() end
function M.IsFocused() return false end
function M.SetNetworkOwner(s) assert(not s.Anchored, "SetNetworkOwner en pieza anclada") end
function M.MoveTo(s, pos) data[s].goal = pos end
function M.Raycast() return nil end
function M.GetServerTimeNow() return Mock.now end
function M.FireClient(s, player, ...) assert(data[player], "FireClient sin jugador"); if player == Mock.Local then s.OnClientEvent:Fire(...) end; if Mock.onClient then Mock.onClient(player, ...) end end
function M.FireAllClients(s, ...) s.OnClientEvent:Fire(...); if Mock.onClient then Mock.onClient(nil, ...) end end
function M.FireServer(s, ...) s.OnServerEvent:Fire(Mock.Local, ...) end

-- Servicios ------------------------------------------------------------------------
local game = I.new("DataModel")
local services = {}
local function service(name, methods)
	local s = I.new(name)
	data[s].methods = methods
	s.Parent = game
	services[name] = s
	return s
end
Mock.game = game
data[game].methods = { GetService = function(_, n) return services[n] or error("Servicio no simulado: " .. n) end, BindToClose = function() end }
local workspace_ = service("Workspace")
local cam = I.new("Camera") cam.CFrame = CF.new(0, 5, 0) data[cam].props.ViewportSize = roblox.Vector2.new(1280, 720) cam.Parent = workspace_
data[workspace_].props.CurrentCamera = cam
local lighting = service("Lighting") lighting.ClockTime = 14
I.new("ColorCorrectionEffect").Parent = lighting
service("ServerStorage") service("ReplicatedStorage") service("ServerScriptService") service("StarterPlayer") service("SoundService")
service("RunService", { IsStudio = function() return true end })
service("Players", { GetPlayers = function() local o = {} for _, c in data[services.Players].children do table.insert(o, c) end return o end, GetPlayerByUserId = function(_, id) for _, p in data[services.Players].children do if p.UserId == id then return p end end return nil end })
service("Debris", { AddItem = function(_, i, t) task_.delay(t, function() i:Destroy() end) end })
service("TweenService", { Create = function(_, o, _, goal) for k, v in goal do o[k] = v end return { Play = function() end } end })
service("PhysicsService", { RegisterCollisionGroup = function() end, CollisionGroupSetCollidable = function() end })
service("HttpService", { JSONEncode = function(_, v) return serde.encode("json", v) end, JSONDecode = function(_, v) return serde.decode("json", v) end })
service("PathfindingService", { CreatePath = function() return { ComputeAsync = function() task_.wait(0.05) end, Status = roblox.Enum.PathStatus.NoPath } end })
service("TextService", { FilterStringAsync = function(_, t) return { GetNonChatStringForBroadcastAsync = function() return t end } end })
service("MarketplaceService", { UserOwnsGamePassAsync = function() return true end, PromptGamePassPurchase = function() end, PromptProductPurchase = function() end })
service("LocalizationService") data[services.LocalizationService].props.RobloxLocaleId = "es-es"
service("UserInputService")
Mock.saved = {}
Mock.failLoads = false
service("DataStoreService", { GetDataStore = function() return {
	GetAsync = function(_, k) if Mock.failLoads then error("caido") end return Mock.saved[k] and serde.decode("json", Mock.saved[k]) end,
	UpdateAsync = function(_, k, f) Mock.saved[k] = serde.encode("json", f(nil)) end,
} end })
Mock.services = services
local rng = nil
local function random(seed)
	local s = seed or Mock.seed or 1
	local r = {}
	local function n() s = (s * 48271) % 2147483647 return s / 2147483647 end
	function r.NextInteger(_, a, b) return a + math.floor(n() * (b - a + 1)) end
	function r.NextNumber(_, a, b) return a + n() * (b - a) end
	return r
end

-- Carga de scripts --------------------------------------------------------------------
local cache = {}
local env = {
	game = game, workspace = workspace_, Instance = I, task = task_, Random = { new = random },
	warn = function(...) local t = {} for _, x in { ... } do table.insert(t, tostring(x)) end table.insert(Mock.warnings, table.concat(t, " ")) end,
	RaycastParams = { new = function() return {} end },
	TweenInfo = { new = function() return {} end },
}
for _, k in { "Vector3", "Vector2", "CFrame", "Color3", "UDim", "UDim2", "Enum" } do env[k] = roblox[k] end
env.os = { clock = function() return Mock.now end, time = os.time }
Mock.env = env
local function run(script)
	local d = data[script]
	local e = table.clone(env)
	e.script, e.require = script, Mock.require
	return luau.load(d.source, { debugName = d.path, environment = e, codegenEnabled = false })
end
function Mock.require(m)
	if cache[m] == nil then cache[m] = { run(m)() } end
	return cache[m][1]
end
Mock.run = run
function Mock.folder(name, dir, parent)
	local f = I.new("Folder") f.Name = name
	for _, file in fs.readDir(dir) do
		local base = string.gsub(file, "%.luau$", "")
		local class = if string.find(base, "%.server$") then "Script" elseif string.find(base, "%.client$") then "LocalScript" else "ModuleScript"
		local s = I.new(class)
		s.Name = (string.gsub(string.gsub(base, "%.server$", ""), "%.client$", ""))
		data[s].source, data[s].path = fs.readFile(`{dir}/{file}`), `{dir}/{file}`
		s.Parent = f
	end
	f.Parent = parent
	return f
end

local nextId = 100
function Mock.addPlayer(name)
	nextId += 1
	local p = I.new("Player") p.Name = name
	data[p].props.UserId, data[p].props.DisplayName = nextId, name
	I.new("PlayerGui").Parent = p
	local c = I.new("Model") c.Name = name
	local root = I.new("Part") root.Name = "HumanoidRootPart" root.Parent = c
	local head = I.new("Part") head.Name = "Head" head.Parent = c
	I.new("Humanoid").Parent = c
	c.PrimaryPart = root
	c.Parent = workspace_
	data[p].props.Character = c
	p.Parent = services.Players
	return p
end
-- Los Humanoid caminan en linea recta
table.insert(Mock.frame, function(dt)
	for _, m in data[workspace_].children do
		local h = data[m].class == "Model" and M.FindFirstChildOfClass(m, "Humanoid")
		local goal = h and data[h].goal
		if goal then
			local root = m.PrimaryPart
			local d = V3.new(goal.X - root.Position.X, 0, goal.Z - root.Position.Z)
			if d.Magnitude > 0.3 then root.CFrame = CF.new(d.Unit * math.min(d.Magnitude, h.WalkSpeed * dt)) * root.CFrame end
		end
	end
	services.RunService.Heartbeat:Fire(dt)
	services.RunService.RenderStepped:Fire(dt)
end)
return Mock
