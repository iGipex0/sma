-- Itinerario del dia: crea los botones de cada paso y publica la lista para la interfaz.
local HttpService = game:GetService("HttpService")
local Shared = game:GetService("ReplicatedStorage").Shared
local Chores = require(Shared.Chores)
local Config = require(Shared.Config)
local Schedule = require(Shared.Schedule)
local World = require(script.Parent.World)
local Stations = require(script.Parent.Stations)
local Survivors = require(script.Parent.Survivors)
local Dog = require(script.Parent.Dog)
local Data = require(script.Parent.Data)

local ChoreService = {}
local today: { any } = {}
local yesterday: { string } = {}
local running = false

local function publish()
	local out = {}
	for _, c in today do
		table.insert(out, { id = c.id, done = c.done, n = c.count, total = c.total })
	end
	World.set("Chores", HttpService:JSONEncode(out))
end

local function dogIsNear(player: Player): boolean
	local r = World.root(player)
	if r and (r.Position - Dog.position()).Magnitude < 20 then
		return true
	end
	World.notify(player, "dog_far", "warn")
	return false
end

local function resetShutters(open: boolean)
	for i = 1, 5 do
		World.station("Shutter" .. i).Transparency = if open then 1 else 0
	end
end

local startStep

local function finish(c: any, player: Player)
	c.done = true
	Dog.addBond(Chores.Defs[c.id].bond or 0)
	World.notify(nil, "chore_done", "good", "@c_" .. c.id)
	for _, p in World.players() do
		Data.addCoins(p, Config.CoinsChore)
	end
	if c.id == "walk" then
		Dog.goTo(World.station("DogBed").Position)
	end
	publish()
end

startStep = function(c: any, index: number)
	local step = Chores.Defs[c.id].steps[index]
	local spots = step.group or { step.at }
	local left = step.times or #spots
	c.total, c.count = left, 0
	publish()

	for _, name in spots do
		local release: (() -> ())?
		local offer = {
			act = step.act, hold = step.hold, needs = step.needs, gives = step.gives,
			callback = function(player: Player)
				if c.done or not running then
					return
				end
				if step.special == "dogNear" and not dogIsNear(player) then
					return
				end
				if step.special == "throw" then
					if not dogIsNear(player) or c.throwing then
						return
					end
					c.throwing = true
					local yard = World.spot("Yard")
					local land = yard + Vector3.new(World.rng(24) - 6, 0, World.rng(14) - 5)
					World.effect(nil, "ball", World.station("ToyBox").Position, land)
					Dog.goTo(land, 22)
					task.delay(2.2, function()
						c.throwing = false
						if running then
							Dog.follow(player)
						end
					end)
				end
				if step.needs then
					Survivors.setItem(player, nil)
				end
				if step.gives then
					Survivors.setItem(player, step.gives)
					if step.gives == "leash" then
						Dog.follow(player)
					end
					-- Si quien lo lleva se va o lo pierde, el objeto se puede volver a coger:
					-- el boton no se quita hasta acabar la tarea.
				end
				if string.sub(name, 1, 7) == "Shutter" then
					World.station(name).Transparency = 0
				end
				if name == "DOG" then
					Dog.addCalm(6)
					World.effect(nil, "hearts", Dog.Model.PrimaryPart)
				end
				if not step.times and not step.gives and release then
					release()
					c.releases[release] = nil
				end
				if c.step ~= index then
					return -- ya estaba hecho: solo se ha repuesto el objeto
				end
				left -= 1
				c.count += 1
				publish()
				if left <= 0 then
					if index == #Chores.Defs[c.id].steps then
						for r in c.releases do
							r()
						end
						c.releases = {}
						finish(c, player)
					else
						c.step = index + 1
						startStep(c, index + 1)
					end
				end
			end,
		}
		release = if name == "DOG" then Dog.offer(offer) else Stations.offer(name, offer)
		c.releases[release :: any] = true
	end
end

function ChoreService.start(night: number)
	ChoreService.stop()
	running = true
	resetShutters(true)
	local ids = Schedule.chores(Chores.Fixed, Chores.Pool, Chores.RandomPerDay[night] or 3, yesterday, World.rng)
	yesterday = ids
	today = {}
	for _, id in ids do
		table.insert(today, { id = id, done = false, step = 1, count = 0, total = 1, releases = {} })
	end
	for _, c in today do
		startStep(c, 1)
	end
end

function ChoreService.allDone(): boolean
	for _, c in today do
		if not c.done then
			return false
		end
	end
	return true
end

-- Cierra la tarde y devuelve las tareas que quedaron sin hacer.
function ChoreService.stop(): { string }
	running = false
	local missed = {}
	for _, c in today do
		if not c.done then
			table.insert(missed, c.id)
		end
		for r in c.releases do
			r()
		end
		c.releases = {}
	end
	return missed
end

function ChoreService.clear()
	ChoreService.stop()
	today = {}
	yesterday = {}
	resetShutters(true)
	publish()
end

return ChoreService
