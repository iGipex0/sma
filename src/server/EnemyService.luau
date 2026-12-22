-- Comportamiento de los 14 enemigos.
-- Cada funcion de Behaviors es una "visita": devuelve true si los jugadores la resuelven.
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config)
local Enemies = require(Shared.Enemies)
local EnemyBuilder = require(Shared.EnemyBuilder)
local DogBuilder = require(Shared.DogBuilder)
local World = require(script.Parent.World)
local Stations = require(script.Parent.Stations)
local Survivors = require(script.Parent.Survivors)
local Dog = require(script.Parent.Dog)
local Data = require(script.Parent.Data)

local EnemyService = {}
EnemyService.Looking = {} :: { [Player]: number } -- segundos mirando La Luz Ajena
local session = 0
local active = 0
local GROUND = CFrame.new

local Visit = {}
Visit.__index = Visit

function Visit:alive(): boolean
	return self.session == session
end
-- Espera t segundos. Devuelve false si la noche ha terminado.
function Visit:wait(t: number): boolean
	task.wait(t)
	return self:alive()
end
-- Espera hasta que check() sea cierto o se acabe el tiempo.
function Visit:untilDone(time: number, check: () -> boolean, tick: ((number) -> ())?): boolean
	local left = time
	while left > 0 and self:alive() do
		if check() then
			return true
		end
		task.wait(0.2)
		left -= 0.2
		if tick then
			tick(0.2)
		end
	end
	return check()
end
function Visit:onEnd(fn: () -> ())
	table.insert(self.cleanup, fn)
end
function Visit:offer(target: any, o: any): () -> ()
	local release = if typeof(target) == "string" then Stations.offer(target, o) else Stations.offerOn(target, o)
	self:onEnd(release)
	return release
end
function Visit:model(cf: CFrame, id: string?): any
	local m = EnemyBuilder.build(id or self.id)
	m:PivotTo(cf)
	m.Parent = workspace
	self:onEnd(function()
		m:Destroy()
	end)
	return m
end
-- Movimiento a saltos, como un muneco animado fotograma a fotograma.
function Visit:walk(m: any, to: Vector3, seconds: number): boolean
	local from = m:GetPivot().Position
	local steps = math.max(1, math.floor(seconds / 0.12))
	local look = Vector3.new(to.X, from.Y, to.Z)
	for i = 1, steps do
		local pos = from:Lerp(to, i / steps)
		local sway = CFrame.Angles(0, 0, math.sin(i * 1.1) * 0.05)
		if (look - from).Magnitude > 0.1 then
			m:PivotTo(CFrame.lookAt(pos, pos + (look - from)) * sway)
		else
			m:PivotTo(GROUND(pos))
		end
		if not self:wait(0.12) then
			return false
		end
	end
	return true
end
function Visit:hurtNear(position: Vector3)
	local p = World.nearest(position, Survivors.up())
	if p then
		Survivors.hurt(p, self.id)
	end
end
function Visit:finish()
	for _, fn in self.cleanup do
		fn()
	end
	self.cleanup = {}
end

local function house(): { Player }
	local out = {}
	for _, p in Survivors.up() do
		local pos = World.root(p).Position
		if World.inZone(pos, "Living") or World.inZone(pos, "Bedroom") or World.inZone(pos, "Radio") then
			table.insert(out, p)
		end
	end
	return out
end

local Behaviors: { [string]: (any, number) -> boolean } = {}
EnemyService.Behaviors = Behaviors

function Behaviors.salitre(v, time)
	local spots, left = {}, 3
	for i = 1, 8 do
		spots[i] = i
	end
	for i = 1, 3 do
		local n = table.remove(spots, World.rng(#spots)) :: number
		local pos = World.spot("Puddle" .. n)
		local p: any = Instance.new("Part")
		p.Name = "Puddle"
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(0.12, 4.4, 4.4)
		p.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2)
		p.Anchored, p.CanCollide = true, false
		p.Color, p.Material = Color3.fromRGB(150, 200, 205), Enum.Material.Glass
		p.Parent = workspace
		v:onEnd(function()
			p:Destroy()
		end)
		v:offer(p, { act = "mop", hold = 1.2, callback = function()
			left -= 1
			p:Destroy()
		end })
	end
	if v:untilDone(time, function() return left <= 0 end) then
		return true
	end
	local victims = house()
	local prey = victims[1]
	local at = if prey then World.root(prey).Position else World.spot("Inside")
	v:model(GROUND(at.X + 3, 0.6, at.Z))
	Dog.addCalm(-15)
	if prey then
		Survivors.hurt(prey, v.id)
	end
	v:wait(1.6)
	return false
end

function Behaviors.buzo(v, time)
	local out = World.spot("Outside")
	local m = v:model(CFrame.lookAt(Vector3.new(out.X, 0, 40), Vector3.new(out.X, 0, 0)))
	if not v:walk(m, Vector3.new(out.X, 0, 18.5), 3) then
		return false
	end
	local wanted, given, last = World.rng(4) + 1, 0, 0
	local function play()
		for _ = 1, wanted do
			World.sound("knock", World.station("FrontDoor").Position)
			World.effect(nil, "knock")
			if not v:wait(0.75) then
				return
			end
		end
	end
	play()
	v:offer("FrontDoor", { act = "knock", callback = function()
		given += 1
		last = os.clock()
		World.sound("knock", World.station("FrontDoor").Position)
	end })
	local repeated = false
	local left = time
	-- Se da por terminada la respuesta tras 2,5 s sin golpes
	while left > 0 and v:alive() do
		if given > 0 and os.clock() - last > 2.5 then
			break
		end
		if given == 0 and not repeated and left < time * 0.6 then
			repeated = true
			play()
		end
		task.wait(0.2)
		left -= 0.2
	end
	if not v:alive() then
		return false
	end
	if given == wanted then
		v:walk(m, Vector3.new(out.X, 0, 44), 2.5)
		return true
	end
	v:walk(m, World.spot("Inside"), 1)
	Dog.addCalm(-10)
	v:hurtNear(World.spot("Inside"))
	v:wait(1.5)
	return false
end

function Behaviors.contramaestre(v, time)
	local out = World.spot("PathEnd")
	v:model(CFrame.lookAt(out, World.spot("Outside")))
	World.sound("whistle", out)
	Dog.goTo(out, 4.2)
	local hugged = false
	v:offer(Dog.Model.PrimaryPart, { act = "hug", hold = 2.2, distance = 8, callback = function()
		hugged = true
	end })
	local since = 0
	local lost = false
	v:untilDone(time, function()
		lost = (Dog.position() - out).Magnitude < 9
		return hugged or lost
	end, function(dt)
		since += dt
		if since >= 5 then
			since = 0
			World.sound("whistle", out)
			Dog.goTo(out, 4.2)
		end
	end)
	Dog.goTo(World.station("DogBed").Position, 16)
	if hugged then
		return true
	end
	if v:alive() then
		Dog.addCalm(if lost then -35 else -18)
	end
	return false
end

function Behaviors.gaviotas(v, time)
	local top = World.station("Lamp").Position
	local birds, tolls, t = {}, 0, 0
	for i = 1, 5 do
		birds[i] = v:model(GROUND(top + Vector3.new(0, 4, 0)))
	end
	v:offer("FogBell", { act = "ring", hold = 0.5, callback = function()
		tolls += 1
		World.sound("bell", World.station("FogBell").Position)
	end })
	return v:untilDone(time, function() return tolls >= 3 end, function(dt)
		t += dt
		EnemyService.drain(3 * dt)
		for i, b in birds do
			local a = t * 1.6 + i * math.pi * 0.4
			local pos = top + Vector3.new(math.cos(a) * 17, math.sin(t * 2 + i) * 3, math.sin(a) * 17)
			b:PivotTo(CFrame.lookAt(pos, pos + Vector3.new(-math.sin(a), 0, math.cos(a))))
		end
	end)
end

function Behaviors.percebe(v, time)
	local gen = World.station("Generator")
	v:model(CFrame.new(gen.Position.X, 0.5, gen.Position.Z) * CFrame.Angles(0, math.pi, 0))
	World.setPower(false)
	v:onEnd(function()
		World.setPower(true)
	end)
	local done = false
	v:offer("Generator", { act = "scrape", hold = 3.5, distance = 11, callback = function()
		done = true
	end })
	local ok = v:untilDone(time, function() return done end, function(dt)
		Dog.addCalm(-0.8 * dt)
	end)
	if not ok and v:alive() then
		Dog.addCalm(-12)
	end
	return ok
end

local ROOMS = { "Living", "Bedroom", "Radio" }
local function busiestRoom(): string
	local best, count = ROOMS[World.rng(3)], 0
	for _, z in ROOMS do
		local n = 0
		for _, p in Survivors.up() do
			if World.inZone(World.root(p).Position, z) then
				n += 1
			end
		end
		if n > count then
			best, count = z, n
		end
	end
	return best
end

function Behaviors.red(v, time)
	local room: string = v.room
	local zone = World.Map.Zones[room]
	local c = zone.Position
	local m = v:model(GROUND(c.X, 11.8, c.Z))
	if not v:wait(math.max(6, time)) then
		return false
	end
	-- la malla de Blender cuelga mas que la de bloques
	v:walk(m, Vector3.new(c.X, if EnemyBuilder.detailed("red") then 5.4 else 2.4, c.Z), 0.4)
	local caught = false
	local hit: { [Player]: boolean } = {} -- como mucho un golpe por jugador
	v:untilDone(7, function() return false end, function()
		for _, p in Survivors.up() do
			if not hit[p] and World.inZone(World.root(p).Position, room) and Survivors.hurt(p, v.id) then
				hit[p] = true
				caught = true
			end
		end
	end)
	return not caught
end

local SYMBOLS = { "▲", "●", "■" }
EnemyService.Symbols = SYMBOLS
function Behaviors.papel(v, time)
	local inside = World.spot("RadioInside")
	local m = v:model(CFrame.lookAt(inside + Vector3.new(6, 0, 3), World.station("Radio").Position * Vector3.new(1, 0, 1)))
	local code, progress = {}, 0
	for i = 1, 3 do
		code[i] = World.rng(3)
	end
	local shown = `{SYMBOLS[code[1]]} {SYMBOLS[code[2]]} {SYMBOLS[code[3]]}`
	local function transmit()
		World.sound("radio", World.station("Radio").Position)
		World.notify(nil, "code", "code", shown)
	end
	transmit()
	for i = 1, 3 do
		v:offer("Dial" .. i, { act = "dial", symbol = SYMBOLS[i], distance = 6, callback = function()
			if code[progress + 1] == i then
				progress += 1
			else
				progress = 0
				Dog.addCalm(-4)
				transmit()
			end
		end })
	end
	local since = 0
	local ok = v:untilDone(time, function() return progress >= 3 end, function(dt)
		since += dt
		if since > 8 then
			since = 0
			transmit()
		end
	end)
	if not ok and v:alive() then
		Dog.addCalm(-10)
		local prey = World.nearest(inside, house())
		if prey then
			v:walk(m, World.root(prey).Position * Vector3.new(1, 0, 1) + Vector3.new(0, 0.6, 2), 0.7)
			Survivors.hurt(prey, v.id)
			v:wait(1.2)
		end
	end
	return ok
end

function Behaviors.luz(v, time)
	local m = v:model(GROUND(-30, 0, 34))
	table.clear(EnemyService.Looking)
	World.set("StrayLight", true)
	v:onEnd(function()
		World.set("StrayLight", false)
	end)
	local t, caught = 0, false
	v:untilDone(time, function() return false end, function(dt)
		t += dt
		local a = 1.2 + t * 0.32
		local pos = Vector3.new(math.cos(a) * 36, 0, math.sin(a) * 30)
		for player, seconds in EnemyService.Looking do
			local r = World.root(player)
			if r then
				local flat = Vector3.new(r.Position.X, 0, r.Position.Z)
				pos = pos:Lerp(flat, math.clamp(seconds / 2.6, 0, 0.8))
				if seconds > 2.6 then
					EnemyService.Looking[player] = nil
					caught = Survivors.hurt(player, v.id) or caught
				end
			end
		end
		m:PivotTo(CFrame.lookAt(pos, Vector3.new(0, 0, 0.01)))
	end)
	return not caught
end

function Behaviors.ancla(v, _time)
	local m = v:model(GROUND(0, 0, 40))
	local caught = false
	for round = 1, 3 do
		World.notify(nil, "still_soon", "warn")
		World.sound("drag", Vector3.new(0, 2, 26))
		local a = round * 2.1
		if not v:walk(m, Vector3.new(math.cos(a) * 34, 0, math.sin(a) * 27), 3.2) then
			return false
		end
		World.effect(nil, "still", 3.4)
		if not v:wait(0.9) then
			return false
		end
		v:untilDone(2.5, function() return false end, function()
			for _, p in Survivors.up() do
				local vel = World.root(p).AssemblyLinearVelocity
				if Vector3.new(vel.X, 0, vel.Z).Magnitude > 3 and Survivors.hurt(p, v.id) then
					caught = true
				end
			end
		end)
		if not v:wait(2) then
			return false
		end
	end
	return not caught
end

function Behaviors.corcho(v, time)
	local bed = World.station("DogBed").Position
	local m = v:model(CFrame.lookAt(World.spot("Doll1"), Vector3.new(bed.X, 0.6, bed.Z)))
	local carrier: Player? = nil
	local burned = false
	v:offer(m.PrimaryPart, { act = "grab", hold = 0.4, gives = "doll", callback = function(player)
		if not carrier then
			carrier = player
			Survivors.setItem(player, "doll")
			m:PivotTo(GROUND(0, -60, 0))
		end
	end })
	v:offer("Stove", { act = "burn", hold = 0.8, needs = "doll", callback = function(player)
		burned = true
		Survivors.setItem(player, nil)
	end })
	v:onEnd(function()
		if carrier and Survivors.item(carrier) == "doll" then
			Survivors.setItem(carrier, nil)
		end
	end)
	local hop, since = 1, 0
	local arrived = false
	v:untilDone(time, function() return burned or arrived or carrier ~= nil end, function(dt)
		since += dt
		if since >= time / 5 then
			since = 0
			hop += 1
			if hop > 4 then
				arrived = true
			else
				m:PivotTo(CFrame.lookAt(World.spot("Doll" .. hop), Vector3.new(bed.X, 0.6, bed.Z)))
			end
		end
	end)
	if carrier then
		v:untilDone(15, function() return burned end)
		if not burned and v:alive() then
			Survivors.hurt(carrier, v.id)
		end
	elseif v:alive() then
		Dog.addCalm(-28)
	end
	return burned
end

function Behaviors.ladrido(v, time)
	local order = { 1, 2, 3 }
	local real = World.rng(3)
	local answer: string? = nil
	Dog.place(World.spot("Fake" .. real))
	for _, i in order do
		local target
		if i == real then
			target = Dog.Model.PrimaryPart
		else
			local fake = DogBuilder.build(World.get("Breed") or "mutt", nil, true)
			fake.PrimaryPart.Anchored = true
			for _, d in fake:GetDescendants() do
				if d:IsA("BasePart") then
					d.CanCollide = false
				end
			end
			fake:PivotTo(CFrame.new(World.spot("Fake" .. i) + Vector3.new(0, fake:GetAttribute("RootHeight"), 0)))
			fake.Parent = workspace
			v:onEnd(function()
				fake:Destroy()
			end)
			target = fake.PrimaryPart
		end
		v:offer(target, { act = "pet", hold = 0.8, distance = 6, callback = function(player)
			if i == real then
				answer = "real"
			elseif Survivors.hurt(player, v.id) then
				World.notify(player, "not_that", "bad")
			end
		end })
	end
	World.sound("bark", World.spot("Fake2"))
	local ok = v:untilDone(time, function() return answer == "real" end)
	if not ok and v:alive() then
		Dog.addCalm(-20)
		if EnemyBuilder.detailed("ladrido") then -- enseña su verdadera forma antes de irse
			v:model(CFrame.lookAt(World.spot("Fake" .. (real % 3 + 1)), World.spot("Inside")))
			v:wait(1.6)
		end
	end
	return ok
end

function Behaviors.coro(v, time)
	-- el modelo de Blender ya trae a las tres cantantes juntas
	for i = if EnemyBuilder.detailed("coro") then 3 else 1, 3 do
		local p = World.spot(if EnemyBuilder.detailed("coro") then "Choir2" else "Choir" .. i)
		v:model(CFrame.lookAt(p, Vector3.new(0, p.Y, 0)))
	end
	World.sound("choir", World.spot("Choir2"))
	local playing = false
	v:offer("Gramophone", { act = "wind", hold = 2.5, callback = function()
		playing = true
		World.sound("gramophone", World.station("Gramophone").Position)
	end })
	return v:untilDone(time, function() return playing end, function(dt)
		Dog.addCalm(-1.9 * dt)
	end)
end

function Behaviors.cuerda(v, time)
	local victim: Player? = v.victim
	if not victim or not World.root(victim) then
		return true
	end
	local pos = World.root(victim).Position
	v:model(GROUND(pos.X, pos.Y - 3, pos.Z))
	World.sound("rope", pos)
	Survivors.setTied(victim, true)
	victim:SetAttribute("Struggle", 0)
	v:onEnd(function()
		if victim.Parent then
			Survivors.setTied(victim, false)
		end
	end)
	local untied = false
	v:offer(World.root(victim), { act = "untie", hold = 1.6, callback = function(helper)
		if helper ~= victim then
			untied = true
		end
	end })
	local ok = v:untilDone(time, function()
		return untied or victim.Parent == nil or (victim:GetAttribute("Struggle") or 0) >= 16
	end)
	if not ok and v:alive() then
		Survivors.hurt(victim, v.id)
	end
	return ok
end

function Behaviors.apagador(v, time)
	local c = World.spot("TowerCenter")
	local m = v:model(GROUND(c.X, 0, c.Z + 14))
	local flashed = false
	v:offer("Lamp", { act = "flash", hold = 1, distance = 12, callback = function()
		flashed = true
		World.effect(nil, "flash")
	end })
	local t = 0
	local ok = v:untilDone(time, function() return flashed end, function(dt)
		t += dt
		local k = math.clamp(t / time, 0, 1)
		local a = math.pi / 2 + k * 2.5
		local pos = Vector3.new(c.X + math.cos(a) * 14, math.floor(k * 26) / 26 * 48, c.Z + math.sin(a) * 14)
		m:PivotTo(CFrame.lookAt(pos, Vector3.new(c.X, pos.Y, c.Z)))
	end)
	if not ok and v:alive() then
		EnemyService.drain(100)
		Dog.addCalm(-10)
	end
	return ok
end

EnemyService.drain = function(_amount: number) end -- lo asigna GameLoop

-- Tiempo de reaccion segun noche, jugadores y estado del faro.
function EnemyService.timeFor(id: string, night: number, players: number, lit: boolean): number
	local t = Enemies.ById[id].time * (1 - 0.035 * (night - 1))
	if players <= 1 then
		t *= 1.2
	end
	if not lit then
		t *= 0.7
	end
	return t
end

function EnemyService.visit(id: string, night: number, current: number): boolean
	local v: any = setmetatable({ id = id, session = current, cleanup = {} }, Visit)
	local up = Survivors.up()
	if #up == 0 then
		return false
	end
	-- Aviso traducible y ladrido hacia el lugar del peligro
	local def = Enemies.ById[id]
	if id == "red" then
		v.room = busiestRoom()
		World.notify(nil, "w_red", "danger", "@z_" .. v.room)
		Dog.bark(World.Map.Zones[v.room].Position)
	elseif id == "cuerda" then
		v.victim = up[World.rng(#up)]
		World.notify(nil, "w_cuerda", "danger", v.victim.DisplayName)
		Dog.bark(World.root(v.victim).Position)
	else
		World.notify(nil, "w_" .. id, "danger")
		Dog.bark(World.station(def.at).Position)
	end
	for _, p in World.players() do
		Data.discover(p, id)
	end
	active += 1
	local time = EnemyService.timeFor(id, night, #up, (World.get("Fuel") or 0) > 0)
	local ok, result = pcall(Behaviors[id], v, time)
	active -= 1
	v:finish()
	if not ok then
		warn("[Dogwatch] Error en el enemigo", id, result)
		return false
	end
	if result and current == session then
		World.notify(nil, "banished", "good", "@e_" .. id)
		for _, p in World.players() do
			Data.addCoins(p, Config.CoinsBanish)
		end
	end
	return result
end

-- Lanza un enemigo al momento, fuera de la noche. Util para probarlo.
function EnemyService.visitNow(id: string, night: number): boolean
	return EnemyService.visit(id, night, session)
end

function EnemyService.start(pair: { string }, night: number)
	session += 1
	local current = session
	local shrink = 1 - 0.05 * (night - 1)
	for i, id in pair do
		task.spawn(function()
			task.wait(Config.FirstVisit + (i - 1) * 20)
			while current == session do
				-- En las primeras noches no se solapan
				while night < Config.OverlapFromNight and active > 0 and current == session do
					task.wait(0.5)
				end
				if current ~= session then
					return
				end
				EnemyService.visit(id, night, current)
				task.wait(World.Rng:NextNumber(Config.GapMin, Config.GapMax) * shrink)
			end
		end)
	end
end

function EnemyService.stop()
	session += 1
end

return EnemyService
