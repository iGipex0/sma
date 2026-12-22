-- El perro: seguir, ir a un sitio, quedarse, ladrar hacia el peligro, calma y vinculo.
local PathfindingService = game:GetService("PathfindingService")
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config)
local Shop = require(Shared.Shop)
local DogBuilder = require(Shared.DogBuilder)
local World = require(script.Parent.World)
local Stations = require(script.Parent.Stations)
local Survivors = require(script.Parent.Survivors)
local Data = require(script.Parent.Data)

local Dog = {}
Dog.Model = nil :: any
Dog.Calm = Config.CalmStart
Dog.Bond = 0

local mode, target, owner = "stay", nil :: Vector3?, nil :: Player?
local speed = 14
local generation = 0
local lastPet: { [Player]: number } = {}

function Dog.position(): Vector3
	return Dog.Model.PrimaryPart.Position
end

function Dog.addCalm(amount: number)
	Dog.Calm = math.clamp(Dog.Calm + amount, 0, 100)
	World.set("Calm", math.floor(Dog.Calm + 0.5))
end
function Dog.addBond(amount: number)
	Dog.Bond += amount
	World.set("Bond", Dog.Bond)
end

function Dog.follow(player: Player?)
	mode, owner, target, speed = "follow", player, nil, 17
end
function Dog.goTo(position: Vector3, s: number?)
	mode, owner, target, speed = "go", nil, position, s or 14
end
function Dog.stay()
	mode, owner, target = "stay", nil, nil
end
function Dog.place(position: Vector3)
	Dog.stay()
	Dog.Model:PivotTo(CFrame.new(position + Vector3.new(0, Dog.Model:GetAttribute("RootHeight") + 0.1, 0)))
end
function Dog.face(position: Vector3)
	local here = Dog.position()
	local flat = Vector3.new(position.X, here.Y, position.Z)
	if (flat - here).Magnitude > 0.5 then
		Dog.Model:PivotTo(CFrame.lookAt(here, flat))
	end
end

-- Ladra mirando hacia el lugar donde se resuelve el peligro.
function Dog.bark(position: Vector3?)
	if position and mode == "stay" then
		Dog.face(position)
	end
	Dog.Model:SetAttribute("Bark", os.clock())
	World.sound("bark", Dog.position())
end

local function think(gen: number)
	local humanoid = Dog.Model:FindFirstChildOfClass("Humanoid")
	local waypoints, index, plannedFor, plannedAt = {}, 1, nil :: Vector3?, 0
	local lastPos, stuck = Dog.position(), 0
	while gen == generation do
		task.wait(0.15)
		if gen ~= generation then
			return
		end
		local here = Dog.position()
		local goal, stopAt = target, 2.5
		if mode == "follow" then
			local r = owner and World.root(owner)
			goal, stopAt = r and r.Position, 6
		end
		local flat = goal and Vector3.new(goal.X - here.X, 0, goal.Z - here.Z).Magnitude
		if not goal or mode == "stay" or flat <= stopAt then
			humanoid:MoveTo(here)
			plannedFor, stuck, lastPos = nil, 0, here
			if mode == "go" then
				mode = "stay"
			end
			continue
		end
		humanoid.WalkSpeed = if mode == "follow" and flat > 22 then 25 else speed
		local now = os.clock()
		if not plannedFor or ((goal - plannedFor).Magnitude > 4 and now - plannedAt > 0.6) or now - plannedAt > 3 then
			plannedFor, plannedAt = goal, now
			local path = PathfindingService:CreatePath({ AgentRadius = 1.6, AgentHeight = 4, AgentCanJump = true })
			local ok = pcall(function()
				path:ComputeAsync(here, goal)
			end)
			if gen ~= generation then
				return
			end
			waypoints = if ok and path.Status == Enum.PathStatus.Success then path:GetWaypoints() else {}
			index = 2
		end
		local step = waypoints[index]
		while step and Vector3.new(step.Position.X - here.X, 0, step.Position.Z - here.Z).Magnitude < 2.4 do
			index += 1
			step = waypoints[index]
		end
		humanoid:MoveTo(if step then step.Position else goal)
		-- Atascado: salta y, si sigue igual, aparece cerca del destino
		if (here - lastPos).Magnitude < speed * 0.03 then
			stuck += 0.15
			if stuck > 3.5 then
				stuck = 0
				Dog.Model:PivotTo(CFrame.new(if step then step.Position + Vector3.new(0, 3, 0) else goal + Vector3.new(2.5, 1, 2.5)))
			elseif stuck > 1.2 then
				humanoid.Jump = true
			end
		else
			stuck = 0
		end
		lastPos = here
		if here.Y < -4.5 then
			Dog.Model:PivotTo(CFrame.new(World.spot("Yard") + Vector3.new(0, 4, 0)))
		end
	end
end

-- Botones que van sobre el perro. Se guardan para poder rehacerlos si cambia de raza.
function Dog.offer(o: any): () -> ()
	return Stations.offerOn(Dog.Model.PrimaryPart, o)
end

function Dog.pet(player: Player)
	local now = os.clock()
	if now - (lastPet[player] or -99) < Config.PetCooldown then
		return
	end
	lastPet[player] = now
	local toy = Survivors.gear(player, "toy")
	Dog.addCalm(Config.PetCalm + (toy and toy.pet or 0))
	Dog.addBond(1)
	World.effect(nil, "hearts", Dog.Model.PrimaryPart)
end

function Dog.spawn(breed: string, position: Vector3)
	generation += 1
	if Dog.Model then
		Dog.Model:Destroy()
	end
	-- El collar es el del primer jugador que lleve uno puesto
	local collar
	for _, p in World.players() do
		local profile = Data.get(p)
		local item = profile and profile.equipped.collar and Shop.ById[profile.equipped.collar]
		if item then
			collar = Color3.fromRGB(item.color[1], item.color[2], item.color[3])
			break
		end
	end
	local model = DogBuilder.build(breed, collar)
	local h: any = Instance.new("Humanoid")
	h.RigType = Enum.HumanoidRigType.R15
	h.RequiresNeck = false
	h.BreakJointsOnDeath = false
	h.HipHeight = model:GetAttribute("RootHeight") - 0.8
	h.MaxHealth = math.huge
	h.Health = math.huge
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	h.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	h.Parent = model
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CollisionGroup = "Dog"
		end
	end
	model.Parent = workspace
	Dog.Model = model
	Dog.place(position)
	pcall(function()
		model.PrimaryPart:SetNetworkOwner(nil)
	end)
	Dog.offer({ act = "pet", hold = 0.6, distance = 7, callback = Dog.pet })
	task.spawn(think, generation)
end

return Dog
