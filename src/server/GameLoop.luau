-- La partida: muelle -> (tarde -> noche -> amanecer) x7 -> final -> muelle.
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config)
local Enemies = require(Shared.Enemies)
local Schedule = require(Shared.Schedule)
local World = require(script.Parent.World)
local Stations = require(script.Parent.Stations)
local Survivors = require(script.Parent.Survivors)
local Dog = require(script.Parent.Dog)
local ChoreService = require(script.Parent.ChoreService)
local EnemyService = require(script.Parent.EnemyService)
local Data = require(script.Parent.Data)

local GameLoop = {}
local fuel, lit, warnedLow, warnedOut = 0, false, false, false
local pages = 0
local plan: { { string } } = {}
GameLoop.Plan = function()
	return plan
end

local function setFuel(value: number)
	fuel = math.clamp(value, 0, 100)
	World.set("Fuel", math.ceil(fuel))
	local on = lit and fuel > 0
	World.set("Lit", on)
	local lamp = World.station("Lamp")
	lamp.Material = if on then Enum.Material.Neon else Enum.Material.Glass
	lamp.Color = if on then Color3.fromRGB(255, 226, 160) else Color3.fromRGB(120, 118, 100)
end
EnemyService.drain = function(amount: number)
	setFuel(fuel - amount)
end

local function phase(name: string, night: number, seconds: number)
	World.set("Night", night)
	World.set("PhaseEnds", workspace:GetServerTimeNow() + seconds)
	World.set("Phase", name)
end

local function sky(clock: number, seconds: number, ambient: Color3, brightness: number)
	local from = Lighting.ClockTime
	if clock < from then
		Lighting.ClockTime = from - 24
	end
	TweenService:Create(Lighting, TweenInfo.new(seconds, Enum.EasingStyle.Linear), { ClockTime = clock, OutdoorAmbient = ambient, Brightness = brightness }):Play()
end
local DUSK, DARK, DAWN = Color3.fromRGB(92, 88, 104), Color3.fromRGB(26, 34, 48), Color3.fromRGB(128, 122, 118)

-- Corre un reloj de fase. Termina antes si stop() devuelve algo.
local function clock(seconds: number, stop: (number) -> any): any
	local left = seconds
	while left > 0 do
		local result = stop(0.25)
		if result then
			return result
		end
		task.wait(0.25)
		left -= 0.25
	end
	return nil
end

local function lobby()
	phase("lobby", 0, 0)
	Survivors.setPlaying(false)
	ChoreService.clear()
	lit = false
	setFuel(0)
	pages = 0
	World.set("Pages", 0)
	World.setPower(true)
	Lighting.ClockTime = 17.2
	Lighting.OutdoorAmbient = DUSK
	Lighting.Brightness = 2
	for _, p in World.players() do
		p:SetAttribute("Ready", false)
		Survivors.teleport(p, World.spot("DogStart") + Vector3.new(-3, 0, 6))
	end
	Survivors.restoreAll()
	Dog.spawn(World.get("Breed") or "mutt", World.spot("DogStart"))
	-- Todos listos durante unos segundos seguidos
	local ready = 0
	while ready < Config.LobbyCountdown do
		task.wait(0.5)
		local list = World.players()
		local all = #list > 0
		for _, p in list do
			all = all and p:GetAttribute("Ready") == true
		end
		ready = if all then ready + 0.5 else 0
	end
end

local function evening(night: number)
	phase("evening", night, Config.EveningTime)
	sky(19.2, Config.EveningTime, DUSK, 1.4)
	lit = false
	warnedLow, warnedOut = false, false
	setFuel(0)
	ChoreService.start(night)
	local started = false
	local offPage: (() -> ())?
	local page = World.station("Page" .. night)
	page.Transparency = 0
	offPage = Stations.offerOn(page, { act = "page", hold = 0.5, distance = 9, callback = function()
		if offPage then
			offPage()
			offPage = nil
		end
		page.Transparency = 1
		pages += 1
		World.set("Pages", pages)
		World.notify(nil, "page_found", "good", tostring(night))
		World.notify(nil, "p" .. night, "story")
	end })
	-- El faro se enciende con la manivela al pie de la torre
	local offLamp = Stations.offer("LampCrank", { act = "light", hold = 1.5, callback = function()
		started = true
	end })
	clock(Config.EveningTime, function()
		return started
	end)
	offLamp()
	if offPage then
		offPage()
	end
	page.Transparency = 1
	local missed = ChoreService.stop()
	for _, p in World.players() do
		Survivors.setItem(p, nil)
	end
	for _, id in missed do
		Dog.addCalm(if id == "feed" or id == "water" then -15 else -7)
	end
	if #missed > 0 then
		World.notify(nil, "chores_missed", "warn", tostring(#missed))
	end
	lit = true
	setFuel(if started then 100 else 50)
end

-- Devuelve nil si se supera, o el motivo de la derrota.
local function night(n: number): string?
	local length = Config.NightBase + Config.NightPerLevel * n
	phase("night", n, length)
	sky(24, 6, DARK, 0.4)
	Dog.goTo(World.station("DogBed").Position)
	World.notify(nil, "night_start", "danger", "@e_" .. plan[n][1], "@e_" .. plan[n][2])
	local offCrank = Stations.offer("LampCrank", { act = "crank", hold = 2, callback = function()
		World.sound("crank", World.station("LampCrank").Position)
		warnedLow, warnedOut = false, false
		setFuel(fuel + Config.CrankFuel)
	end })
	EnemyService.start(plan[n], n)
	local downFor = 0
	local result = clock(length, function(dt)
		setFuel(fuel - Config.FuelDrain * dt)
		if fuel <= 0 then
			Dog.addCalm(-Config.DarkCalmDrain * dt)
			if not warnedOut then
				warnedOut = true
				World.notify(nil, "lamp_out", "bad")
			end
		elseif fuel < 28 and not warnedLow then
			warnedLow = true
			World.notify(nil, "lamp_low", "warn")
		end
		if Dog.Calm <= 0 then
			return "dog"
		end
		if #Survivors.up() == 0 then
			if downFor == 0 then
				World.notify(nil, "all_down", "bad")
			end
			downFor += dt
			if downFor >= Config.AllDownGrace or #World.players() == 0 then
				return "down"
			end
		else
			downFor = 0
		end
		return nil
	end)
	EnemyService.stop()
	offCrank()
	if result == "dog" then
		World.notify(nil, "dog_gone", "bad", World.get("DogName"))
	end
	return result
end

local function dawn(n: number)
	phase("dawn", n, Config.DawnTime)
	sky(6.6, 6, DAWN, 1.8)
	World.sound("good")
	lit = false
	setFuel(0)
	Dog.addCalm(Config.CalmDawnBonus)
	Survivors.restoreAll()
	local coins = Config.CoinsNight + n * 5
	for _, p in World.players() do
		Data.addCoins(p, coins)
		local profile = Data.get(p)
		if profile then
			profile.best = math.max(profile.best, n)
		end
	end
	World.notify(nil, "survived", "good", tostring(n), tostring(coins))
	-- El silencio del final de noche deja que terminen las visitas en curso
	task.wait(Config.DawnTime)
	sky(17.2, 3, DUSK, 2)
	task.wait(3)
end

local function bellChoice(): boolean
	if pages < Config.Nights then
		return false
	end
	phase("dawn", Config.Nights, Config.BellWindow)
	sky(6.8, 4, DAWN, 1.8)
	World.notify(nil, "bell_hint", "story")
	local tolls = 0
	local off = Stations.offer("FogBell", { act = "ring", hold = 0.5, callback = function()
		tolls += 1
		World.sound("bell", World.station("FogBell").Position)
	end })
	clock(Config.BellWindow, function()
		return tolls >= 7
	end)
	off()
	return tolls >= 7
end

local function ending(kind: string)
	phase("ending", World.get("Night"), Config.EndingTime)
	World.set("Ending", kind)
	Survivors.restoreAll()
	Survivors.setPlaying(false)
	if kind ~= "bad" then
		World.sound("good")
	end
	for _, p in World.players() do
		local profile = Data.get(p)
		if profile then
			profile.endings[kind] = true
			Data.addCoins(p, Config.CoinsEnding[kind])
			task.spawn(Data.save, p)
		end
	end
	task.wait(Config.EndingTime)
	World.set("Ending", "")
end

function GameLoop.playRun(): string
	local ids = {}
	for _, e in Enemies.List do
		table.insert(ids, e.id)
	end
	plan = Schedule.pairs(ids, Config.Nights, World.rng)
	Dog.Bond = 0
	Dog.Calm = Config.CalmStart
	Dog.addCalm(0)
	Dog.addBond(0)
	Survivors.setPlaying(true)
	Survivors.restoreAll()
	local retries = Config.FreeRetries
	World.notify(nil, "intro", "story")
	Dog.goTo(World.spot("Yard"))
	for n = 1, Config.Nights do
		evening(n)
		while true do
			local lost = night(n)
			if not lost then
				break
			end
			if retries <= 0 or #World.players() == 0 then
				return "bad"
			end
			retries -= 1
			task.wait(3)
			Survivors.restoreAll()
			Dog.Calm = 60
			Dog.addCalm(0)
			Dog.place(World.station("DogBed").Position)
			lit = true
			warnedLow, warnedOut = false, false
			setFuel(100)
			World.notify(nil, "retry", "warn", tostring(retries))
		end
		dawn(n)
	end
	return if bellChoice() then "secret" else "good"
end

function GameLoop.run()
	while true do
		lobby()
		ending(GameLoop.playRun())
	end
end

return GameLoop
