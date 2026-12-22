-- Prueba el juego sin Studio:  lune run herramientas/probar.luau
-- Ejecuta el servidor y el cliente reales y juega partidas completas con bots.
local process = require("@lune/process")
local mode = process.args[1]
local withModels = mode and string.find(mode, "+modelos", 1, true) ~= nil
if withModels then mode = string.gsub(mode, "%+modelos$", "") end

if not mode then
	-- Cada prueba es independiente: se lanzan todas a la vez
	local task = require("@lune/task")
	local failed, pending = 0, 0
	for _, m in { "secreto", "bueno", "malo", "cuatro", "enemigos", "azar", "datos", "bueno+modelos", "malo+modelos", "enemigos+modelos" } do
		pending += 1
		task.spawn(function()
			local r = process.exec("lune", { "run", "herramientas/probar.luau", m })
			print((string.gsub(r.stdout, "\n$", "")))
			if not r.ok then
				failed += 1
				print(`[{m}] FALLO\n` .. string.sub(r.stderr, 1, 3000))
			end
			pending -= 1
		end)
	end
	while pending > 0 do
		task.wait(0.1)
	end
	print(if failed == 0 then "TODO CORRECTO" else `{failed} PRUEBAS FALLIDAS`)
	process.exit(if failed == 0 then 0 else 1)
end

local Mock = require("./mock")
local roblox = require("@lune/roblox")
local V3, CF = roblox.Vector3, roblox.CFrame
local data = Mock.data
Mock.seed = tonumber(process.args[2]) or 20261
if mode == "datos" then Mock.failLoads = true end
local S = Mock.services
Mock.folder("Shared", "src/shared", S.ReplicatedStorage)
local server = Mock.folder("Server", "src/server", S.ServerScriptService)
if withModels then
	-- Imita lo que deja el importador de Studio: un modelo por archivo, con sus mallas dentro y otra escala
	for id, names in Mock.require(S.ReplicatedStorage.Shared.Models).Groups do
		local file = Mock.Instance.new("Model")
		file.Name = id
		for i, name in names do
			local p = Mock.Instance.new("MeshPart")
			p.Name = if i == 1 then name .. "_Node" else name
			p.Size = V3.new(3, 3, 3)
			p.Parent = file
		end
		file.Parent = S.Workspace
	end
end

if mode == "azar" then
	local Schedule = Mock.require(S.ReplicatedStorage.Shared.Schedule)
	local ids = {}
	for _, e in Mock.require(S.ReplicatedStorage.Shared.Enemies).List do table.insert(ids, e.id) end
	local r = Mock.env.Random.new(5)
	local first = {}
	for _ = 1, 3000 do
		local plan, seen = Schedule.pairs(ids, 7, function(n) return r:NextInteger(1, n) end), {}
		for _, pair in plan do for _, id in pair do assert(not seen[id], "repetido") seen[id] = true end end
		for _, id in ids do assert(seen[id], "falta " .. id) end
		for _, id in plan[1] do first[id] = (first[id] or 0) + 1 end
	end
	local lo, hi = math.huge, 0
	for _, id in ids do lo, hi = math.min(lo, first[id] or 0), math.max(hi, first[id] or 0) end
	assert(lo > 330 and hi < 530, "reparto desigual")
	local T = Mock.require(S.ReplicatedStorage.Shared.Texts)
	local function need(k) assert(T.All[k] and #T.All[k] == 2, "Falta el texto " .. k) end
	for _, id in ids do need("e_" .. id) need("w_" .. id) need("l_" .. id) end
	for id, c in Mock.require(S.ReplicatedStorage.Shared.Chores).Defs do
		need("c_" .. id)
		for _, st in c.steps do need("a_" .. st.act) if st.gives then need("i_" .. st.gives) end end
	end
	for _, i in Mock.require(S.ReplicatedStorage.Shared.Shop).Items do need("s_" .. i.id) end
	for _, b in Mock.require(S.ReplicatedStorage.Shared.DogBuilder).Breeds do need("b_" .. b.id) end
	for k, v in T.All do
		local _, a = string.gsub(v[1], "%%s", "") local _, b = string.gsub(v[2], "%%s", "")
		assert(a == b, "Variables distintas en " .. k)
	end
	print(`[azar] 3000 partidas: 14 enemigos distintos en 7 parejas; en la noche 1 cada uno sale entre {lo} y {hi} veces. Textos completos.`)
	return
end

local names = if mode == "cuatro" then { "Ana", "Beto", "Cris", "Dani" } else { "Ana" }
local players = {}
for _, n in names do table.insert(players, Mock.addPlayer(n)) end
Mock.Local = players[1]
S.Players.LocalPlayer = players[1]

-- Bots -------------------------------------------------------------------------------
local good = mode ~= "malo" and mode ~= "enemigos" and mode ~= "datos"
local readPages = mode == "secreto"
local knocks, code, progress = 0, {}, 0
local sent = {}
Mock.onClient = function(_, name, a, style, ...)
	if name == "knock" then knocks += 1 end
	if name == "notify" then
		sent[a] = (sent[a] or 0) + 1
		if a == "code" then
			code, progress = {}, 0
			for s in string.gmatch((...), "%S+") do table.insert(code, s) end
		elseif a == "w_buzo" then knocks = 0 end
	end
end
local state
local function remote(p, ...) S.ReplicatedStorage.FromClient.OnServerEvent:Fire(p, ...) end
local function put(p, pos) p.Character.PrimaryPart.CFrame = CF.new(pos + V3.new(0, 3, 0)) end
local answered = 0
local function bot(p, index)
	while true do
		Mock.task.wait(0.4 + index * 0.05)
		if not p.Parent then return end
		local phase = state:GetAttribute("Phase")
		if phase == "lobby" then remote(p, "ready", true) continue end
		if p:GetAttribute("Tied") then remote(p, "struggle") remote(p, "struggle") continue end
		if not good or p:GetAttribute("Down") then continue end
		local item = p:GetAttribute("Item") or ""
		local best
		for _, d in S.Workspace:GetDescendants() do
			if data[d].class ~= "ProximityPrompt" then continue end
			local act = d:GetAttribute("Act")
			local station = d.Parent.Name
			local ok = false
			if act == "crank" then ok = state:GetAttribute("Fuel") < 60
			elseif act == "light" then ok = state:GetAttribute("AllDone") == true
			elseif act == "page" then ok = readPages
			elseif act == "pet" then
				local m = d.Parent.Parent
				ok = not m:GetAttribute("Fake") and (state:GetAttribute("Calm") < 70 or d.HoldDuration == 0.8)
			elseif act == "knock" then ok = knocks >= 2 and Mock.now - answered > 0.2 and phase == "night"
			elseif act == "dial" then ok = code[progress + 1] == d:GetAttribute("Symbol")
			elseif act == "take_food" or act == "take_leash" or act == "take_brush" or act == "read" or act == "take_fuel" or act == "lift" or act == "take_rag" then ok = item == "" and not p:GetAttribute("Took" .. act .. state:GetAttribute("Night"))
			elseif act == "pump" then ok = item == "" and not p:GetAttribute("Tookpump" .. state:GetAttribute("Night"))
			elseif act == "fill_bowl" then ok = item == (if station == "FoodBowl" then "food" else "water")
			elseif act == "brush" then ok = item == "brush" elseif act == "send" then ok = item == "report" elseif act == "pour" then ok = item == "fuelcan"
			elseif act == "store" then ok = item == "crate" elseif act == "polish" then ok = item == "rag" elseif act == "hang_leash" then ok = item == "leash"
			elseif act == "burn" then ok = item == "doll" elseif act == "rest" then ok = item == "leash"
			else ok = true end
			if ok and (not best or act == "burn" or act == "page") then best = d end
		end
		if best then
			local act = best:GetAttribute("Act")
			if act == "knock" then
				for _ = 1, knocks do best.Triggered:Fire(p) Mock.task.wait(0.25) end
				knocks = 0 answered = Mock.now
				continue
			end
			put(p, best.Parent.Position)
			if act == "rest" or act == "hang_leash" or act == "throw" then
				for _, m in S.Workspace:GetChildren() do if m.Name == "Dog" then m:PivotTo(CF.new(best.Parent.Position + V3.new(3, 2, 0))) end end
			end
			if act == "dial" then progress += 1 end
			if string.sub(act, 1, 4) == "take" or act == "pump" or act == "read" or act == "lift" then p:SetAttribute("Took" .. act .. state:GetAttribute("Night"), true) end
			Mock.task.wait(best.HoldDuration + 0.6) -- mantener pulsado y desplazarse
			if best.Parent then best.Triggered:Fire(p) end
		elseif phase == "night" then
			put(p, S.Workspace.Map.Spots.Outside.Position)
		end
	end
end

if mode == "enemigos" then
	-- Cada enemigo por separado: sin respuesta debe castigar o agotarse sin errores
	Mock.task.spawn(Mock.run(server.Main))
	state = S.ReplicatedStorage.State
	local Survivors = Mock.require(server.Survivors)
	local ES = Mock.require(server.EnemyService)
	local Dog = Mock.require(server.Dog)
	local finished = false
	Mock.task.spawn(function()
		Mock.task.wait(1)
		for _, e in Mock.require(S.ReplicatedStorage.Shared.Enemies).List do
			Survivors.setPlaying(true) Survivors.restoreAll() Dog.Calm = 80
			put(players[1], S.Workspace.Map.Spots.Inside.Position)
			Mock.task.wait(5)
			local before = #S.Workspace:GetChildren()
			local t = Mock.now
			if e.id == "luz" then ES.Looking[players[1]] = 0 end
			local ok = ES.visitNow(e.id, 1)
			local hurt = 3 - players[1]:GetAttribute("Hearts")
			print(string.format("[enemigos] %-14s %4.1f s  resuelto=%-5s corazones perdidos=%d calma=%d", e.id, Mock.now - t, tostring(ok), hurt, Dog.Calm))
			assert(#S.Workspace:GetChildren() == before, "deja restos en el mapa: " .. e.id)
		end
		finished = true
	end)
	while not finished do Mock.step(1 / 20) assert(Mock.now < 2000, "atascado") end
	assert(#Mock.warnings == 0, table.concat(Mock.warnings, "\n"))
	return
end

Mock.task.spawn(Mock.run(server.Main))
if withModels then
	local map = S.Workspace.Map
	local pieces = 0
	for _, d in map:GetDescendants() do if data[d].class == "MeshPart" then pieces += 1 end end
	assert(pieces > 45, "faltan mallas en el mapa")
	assert(map.Stations.Stove.Transparency == 1 and map.Stations.Stove.CanCollide ~= false, "el bloque debe quedar como colision")
	for _, item in Mock.require(server.Decor).Plan do
		for folder, list in item.hide do for _, n in list do assert(map[folder]:FindFirstChild(n), `no existe {folder}.{n}`) end end
	end
	print(`[modelos] {pieces} mallas colocadas en el mapa`)
end
state = S.ReplicatedStorage.State
local client = Mock.folder("Client", "src/client", players[1])
Mock.task.spawn(Mock.run(client.Main))
state:GetAttributeChangedSignal("Chores"):Connect(function()
	local done = true
	for _, c in S.HttpService:JSONDecode(state:GetAttribute("Chores")) do done = done and c.done end
	state:SetAttribute("AllDone", done)
end)
for i, p in players do Mock.task.spawn(bot, p, i) end
if mode == "cuatro" then
	-- uno se va a mitad de partida y otro reaparece
	Mock.task.delay(400, function()
		local p = players[4]
		S.Players.PlayerRemoving:Fire(p)
		p.Character:Destroy() p.Parent = nil
	end)
end
local expected = { secreto = "secret", bueno = "good", malo = "bad", cuatro = "good", datos = "bad" }
local minutes, result = 0, nil
while Mock.now < 60 * 75 do
	Mock.step(1 / 20)
	local e = state:GetAttribute("Ending")
	if e and e ~= "" then result = e break end
end
minutes = Mock.now / 60
for _ = 1, 20 * 40 do Mock.step(1 / 20) end -- vuelta al muelle
assert(state:GetAttribute("Phase") == "lobby" or state:GetAttribute("Phase") == "evening", "no vuelve al muelle: " .. tostring(state:GetAttribute("Phase")))
print(`[{mode}] final "{result}" en {string.format("%.1f", minutes)} min · noche {state:GetAttribute("Night")} · tareas {sent.chore_done or 0} · enemigos frenados {sent.banished or 0} · golpes {sent.struck or 0} · repeticiones {sent.retry or 0}`)
assert(result == expected[mode], `se esperaba {expected[mode]}`)
if mode == "datos" then
	assert(next(Mock.saved) == nil, "ha guardado pese a fallar la carga")
	print("[datos] Con el guardado caido se avisa y no se sobrescribe nada.")
else
	assert(#Mock.warnings == 0, table.concat(Mock.warnings, "\n"))
	assert(next(Mock.saved) ~= nil, "no ha guardado")
end
