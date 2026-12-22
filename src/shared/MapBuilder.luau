-- Construye la isla, la casa y el faro solo con piezas basicas.
-- Se ejecuta al compilar (el mapa ya viene dentro del .rbxlx) o al iniciar el servidor si falta.
local MapBuilder = {}

local V, CF, RGB = Vector3.new, CFrame.new, Color3.fromRGB
local M = Enum.Material
local rad = math.rad

local C = {
	grass = RGB(86, 108, 84), sand = RGB(178, 164, 134), rock = RGB(88, 94, 98), sea = RGB(24, 52, 64),
	plaster = RGB(222, 214, 196), wood = RGB(122, 88, 60), darkwood = RGB(78, 56, 42), roof = RGB(52, 72, 78),
	teal = RGB(38, 104, 108), cream = RGB(232, 224, 202), brass = RGB(190, 146, 72), iron = RGB(52, 56, 60),
	amber = RGB(255, 200, 110), coral = RGB(206, 88, 62), cloth = RGB(60, 88, 110), white = RGB(236, 236, 230),
}
MapBuilder.Colors = C

-- Generador pseudoaleatorio propio: la isla sale siempre igual.
local seed = 7
local function rnd(a: number, b: number): number
	seed = (seed * 16807) % 2147483647
	return a + (b - a) * (seed / 2147483647)
end

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: any?, props: { [string]: any }?): any
	local class = if props and props.Class then props.Class else "Part"
	local p: any = Instance.new(class)
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or M.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if props then
		for k, v in props do
			if k ~= "Class" then
				p[k] = v
			end
		end
	end
	p.Parent = parent
	return p
end

local CYL = { Shape = Enum.PartType.Cylinder }
local BALL = { Shape = Enum.PartType.Ball }
local UP = CFrame.Angles(0, 0, rad(90)) -- pone de pie un cilindro

local function disc(parent, name, radius, height, topCenter: Vector3, color, material)
	return part(parent, name, V(height, radius * 2, radius * 2), CF(topCenter - V(0, height / 2, 0)) * UP, color, material, CYL)
end

local function folder(parent: Instance, name: string): any
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

local function light(p: any, class: string, color: Color3, range: number, brightness: number): any
	local l: any = Instance.new(class)
	l.Color = color
	l.Range = range
	l.Brightness = brightness
	l.Parent = p
	return l
end

-- Pared con huecos. axis "x": corre a lo largo de X en z = fixed. axis "z": al reves.
local function wall(parent, axis: string, fixed: number, from: number, to: number, height: number, openings: { { number } }, color, material)
	local base = 0.6
	local function seg(a: number, b: number, y0: number, y1: number)
		if b - a < 0.05 or y1 - y0 < 0.05 then
			return
		end
		local mid, len = (a + b) / 2, b - a
		local size = if axis == "x" then V(len, y1 - y0, 1) else V(1, y1 - y0, len)
		local pos = if axis == "x" then V(mid, (y0 + y1) / 2, fixed) else V(fixed, (y0 + y1) / 2, mid)
		part(parent, "Wall", size, CF(pos), color, material)
	end
	local cursor = from
	for _, o in openings do
		seg(cursor, o[1], base, base + height)
		seg(o[1], o[2], base, base + o[3]) -- antepecho
		seg(o[1], o[2], base + o[4], base + height) -- dintel
		cursor = o[2]
	end
	seg(cursor, to, base, base + height)
end

function MapBuilder.build(parent: Instance): any
	seed = 7
	local map: any = Instance.new("Model")
	map.Name = "Map"
	local ground, house, tower, props = folder(map, "Ground"), folder(map, "House"), folder(map, "Tower"), folder(map, "Props")
	local stations, zones, lights, doors, spots = folder(map, "Stations"), folder(map, "Zones"), folder(map, "HouseLights"), folder(map, "Doors"), folder(map, "Spots")

	local function station(name: string, size: Vector3, cf: CFrame, color, material, extra)
		return part(stations, name, size, cf, color, material, extra)
	end
	local function spot(name: string, x: number, y: number, z: number)
		part(spots, name, V(1, 1, 1), CF(x, y, z), C.white, nil, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false })
	end

	-- ISLA ---------------------------------------------------------------
	part(ground, "Sea", V(2000, 1, 2000), CF(0, -3.5, 0), C.sea, M.Glass, { CanCollide = false, Transparency = 0.12, Reflectance = 0.08 })
	part(ground, "SeaBed", V(2000, 2, 2000), CF(0, -16, 0), RGB(14, 28, 36), M.Slate)
	for i, d in { { 0, 0, 84 }, { 46, 6, 58 }, { -46, 8, 54 } } do
		disc(ground, "Rock", d[3] + 12, 12, V(d[1], -2.6 - i * 0.03, d[2]), C.rock, M.Slate)
		disc(ground, "Sand", d[3] + 7, 6, V(d[1], -1.3 - i * 0.03, d[2]), C.sand, M.Sand)
		disc(ground, "Grass", d[3], 4, V(d[1], 0.05 - i * 0.03, d[2]), C.grass, M.Grass)
	end
	for i = 0, 9 do -- camino de tablas de la puerta al muelle
		part(ground, "Plank", V(6, 0.3, 4.6), CF(-9.5 + i * 1.05, 0.12, 21 + i * 6) * CFrame.Angles(0, rad(rnd(-5, 5)), 0), C.darkwood, M.WoodPlanks)
	end
	for i = 0, 9 do -- muelle
		part(ground, "Pier", V(12, 0.8, 5.6), CF(0, 0, 80 + i * 6), C.wood, M.WoodPlanks)
		for _, s in { -1, 1 } do
			part(ground, "Post", V(9, 1, 1), CF(s * 5.5, -3, 80 + i * 6) * UP, C.darkwood, M.Wood, CYL)
		end
	end
	for i = 1, 34 do -- rocas de la orilla
		local a = i / 34 * math.pi * 2
		local s = rnd(4, 11)
		if math.abs(math.cos(a) * 92) > 14 or math.sin(a) < 0 then
			local ex = if math.abs(math.cos(a)) > 0.5 then 104 else 92
			part(props, "ShoreRock", V(s, s * rnd(0.5, 0.9), s * rnd(0.7, 1.2)), CF(math.cos(a) * ex, -2, math.sin(a) * 92) * CFrame.Angles(rnd(0, 0.5), rnd(0, 6), rnd(0, 0.5)), C.rock, M.Slate)
		end
	end
	for _, t in { { -70, -22 }, { -58, -36 }, { 74, -26 }, { 62, -38 }, { 84, 14 }, { -78, 26 }, { 38, 60 }, { -36, 62 }, { -4, -66 }, { 28, -62 } } do
		local h = rnd(9, 14) -- pinos torcidos por el viento
		local base = CF(t[1], 0, t[2]) * CFrame.Angles(0, rnd(0, 6), rad(rnd(4, 11)))
		part(props, "Trunk", V(h, 1.3, 1.3), base * CF(0, h / 2, 0) * UP, C.darkwood, M.Wood, CYL)
		for k = 0, 2 do
			part(props, "Leaves", V(2.4, 9 - k * 2.4, 9 - k * 2.4), base * CF(0, h * 0.62 + k * 2.5, 0) * UP, RGB(44, 72 + k * 8, 62), M.Grass, CYL)
		end
	end
	for i = 0, 12 do -- valla
		local x = -38 + i * 6
		if x < -14 or x > 2 then
			part(props, "Fence", V(0.6, 3.6, 0.6), CF(x, 1.8, 42), C.darkwood, M.Wood)
			part(props, "Rail", V(6, 0.4, 0.3), CF(x + 3, 2.8, 42), C.wood, M.Wood)
		end
	end

	-- CASA ---------------------------------------------------------------
	part(house, "Floor", V(48, 0.6, 32), CF(0, 0.3, 0), C.wood, M.WoodPlanks)
	local pl = M.Plaster
	wall(house, "x", 16, -24.5, 24.5, 12, { { -20, -15, 3.6, 7.8 }, { -12, -7, 0, 8.4 }, { 10, 15, 3.6, 7.8 } }, C.plaster, pl)
	wall(house, "x", -16, -24.5, 24.5, 12, { { -18, -13, 3.6, 7.8 }, { 10, 15, 3.6, 7.8 } }, C.plaster, pl)
	wall(house, "z", 24, -15.5, 15.5, 12, { { -9, -4, 3.6, 7.8 }, { 6, 10, 0, 8.4 } }, C.plaster, pl)
	wall(house, "z", -24, -15.5, 15.5, 12, { { -3, 3, 0, 8.4 } }, C.plaster, pl)
	wall(house, "z", 4, -15.5, 15.5, 12, { { -8, -4, 0, 8.4 }, { 6, 10, 0, 8.4 } }, C.plaster, pl)
	wall(house, "x", 0, 4.5, 23.5, 12, {}, C.plaster, pl)
	part(house, "Ceiling", V(49, 0.6, 33), CF(0, 12.9, 0), C.darkwood, M.WoodPlanks)
	for _, s in { -1, 1 } do -- tejado a dos aguas
		part(house, "Roof", V(53, 0.9, 21.6), CF(0, 18.4, s * 9.2) * CFrame.Angles(s * rad(30), 0, 0), C.roof, M.Slate)
		for _, x in { -24, 24 } do
			part(house, "Gable", V(1, 9.4, 16.4), CF(x, 17.9, s * 8.2) * CFrame.Angles(0, if s == 1 then math.pi else 0, 0), C.plaster, pl, { Class = "WedgePart" })
		end
	end
	part(house, "Chimney", V(4, 13, 4), CF(-10, 20, -10), C.rock, M.Brick)

	-- ventanas y contraventanas
	for i, w in { { -17.5, 16, 0 }, { 12.5, 16, 0 }, { -15.5, -16, 180 }, { 12.5, -16, 180 }, { 24, -6.5, 90 } } do
		local cf = CF(w[1], 6.3, w[2]) * CFrame.Angles(0, rad(w[3]), 0)
		part(house, "Glass", V(5, 4.2, 0.2), cf, RGB(150, 190, 200), M.Glass, { Transparency = 0.65 })
		part(house, "Mullion", V(0.3, 4.2, 0.4), cf, C.darkwood, M.Wood)
		part(house, "Sill", V(5.8, 0.4, 1.7), cf * CF(0, -2.3, 0), C.darkwood, M.Wood)
		station("Shutter" .. i, V(5.4, 4.6, 0.3), cf * CF(0, 0, 0.75), C.teal, M.WoodPlanks, { Transparency = 1, CanCollide = false })
	end

	local function door(name: string, w: number, cf: CFrame, color)
		local d = part(doors, name, V(w, 8.3, 0.4), cf, color, M.WoodPlanks, { CanCollide = false })
		d:SetAttribute("Closed", cf)
	end
	door("Front", 5, CF(-9.5, 4.75, 16), C.teal)
	door("Side", 4, CF(24, 4.75, 8) * CFrame.Angles(0, rad(90), 0), C.teal)
	door("Bedroom", 4, CF(4, 4.75, -6) * CFrame.Angles(0, rad(90), 0), C.wood)
	door("Radio", 4, CF(4, 4.75, 8) * CFrame.Angles(0, rad(90), 0), C.wood)
	station("FrontDoor", V(1, 2, 0.4), CF(-13, 5, 15.3), C.brass, M.Metal)

	for i, l in { { -14, -4 }, { -2, 9 }, { 14, -8 }, { 14, 8 } } do
		local b = part(lights, "Bulb" .. i, V(1.2, 1.2, 1.2), CF(l[1], 11, l[2]), C.amber, M.Neon, BALL)
		part(house, "Cord", V(1.2, 0.2, 0.2), CF(l[1], 12, l[2]) * UP, C.iron, M.Metal, CYL)
		light(b, "PointLight", C.amber, 27, 1.5).Shadows = true
	end

	-- muebles del salon
	station("Rug", V(12, 0.1, 9), CF(-10, 0.66, -3), C.coral, M.Fabric)
	part(props, "Sofa", V(9, 2, 3.6), CF(-10, 1.7, 3.6), C.cloth, M.Fabric)
	part(props, "SofaBack", V(9, 2.6, 1), CF(-10, 3.6, 5), C.cloth, M.Fabric)
	for _, s in { -1, 1 } do
		part(props, "SofaArm", V(1, 3, 3.8), CF(-10 + s * 4.6, 2.1, 3.7), RGB(50, 74, 94), M.Fabric)
	end
	station("Stove", V(5, 5, 3.6), CF(-8, 3.1, -13.4), C.iron, M.Metal)
	local fire = part(props, "Fire", V(2.6, 1.6, 0.2), CF(-8, 2.6, -11.55), RGB(255, 140, 60), M.Neon)
	light(fire, "PointLight", RGB(255, 150, 80), 14, 1.2)
	part(props, "Pipe", V(8, 1.4, 1.4), CF(-8, 9, -14.2) * UP, C.iron, M.Metal, CYL)
	station("Pantry", V(3, 8, 6), CF(-22, 4.6, 11), C.darkwood, M.WoodPlanks)
	for k = 0, 2 do
		part(props, "PantryShelf", V(0.3, 0.3, 5.4), CF(-20.4, 2.6 + k * 2.2, 11), C.wood, M.Wood)
		for j = -1, 1 do
			part(props, "Can", V(1.1, 0.9, 0.9), CF(-20.2, 3.3 + k * 2.2, 11 + j * 1.6) * UP, if (k + j) % 2 == 0 then C.coral else C.brass, M.Metal, CYL)
		end
	end
	station("DogBed", V(1, 6, 6), CF(-0.6, 1.1, -12) * UP, C.teal, M.Fabric, CYL)
	part(props, "Cushion", V(1, 4.6, 4.6), CF(-0.6, 1.25, -12) * UP, C.cream, M.Fabric, CYL)
	station("FoodBowl", V(0.7, 1.8, 1.8), CF(2, 0.95, -1.5) * UP, C.coral, M.Metal, CYL)
	station("WaterBowl", V(0.7, 1.8, 1.8), CF(2, 0.95, 1.5) * UP, C.cloth, M.Metal, CYL)
	station("Gramophone", V(3, 3, 3), CF(-21.5, 2.1, -12.5), C.darkwood, M.Wood)
	part(props, "Disc", V(0.2, 2.4, 2.4), CF(-21.5, 3.7, -12.5) * UP, RGB(26, 26, 30), M.SmoothPlastic, CYL)
	for k = 0, 4 do -- bocina
		part(props, "Horn", V(0.7, 0.8 + k * 0.7, 0.8 + k * 0.7), CF(-22 + k * 0.42, 4.7 + k * 0.5, -13.2 + k * 0.42) * CFrame.Angles(0, rad(-45), 0) * CFrame.Angles(0, 0, rad(45)), C.brass, M.Metal, CYL)
	end
	station("LeashHook", V(1.6, 0.5, 0.5), CF(-4.6, 5.6, 15.3), C.brass, M.Metal)
	part(props, "LeashStrap", V(0.3, 3, 0.2), CF(-4.6, 4, 15.3), C.coral, M.Fabric)
	station("BrushShelf", V(4, 0.4, 1.4), CF(0.4, 5, 14.8), C.darkwood, M.Wood)
	part(props, "Brush", V(1.2, 0.5, 0.6), CF(-0.4, 5.45, 14.8), C.brass, M.Wood)
	part(props, "Rag", V(1.1, 0.3, 0.9), CF(1.2, 5.35, 14.8), C.cream, M.Fabric)

	-- dormitorio
	for _, z in { -12.6, -2.9 } do
		for _, y in { 2, 6.4 } do
			part(props, "Bunk", V(8, 0.6, 4), CF(19, y, z), C.darkwood, M.Wood)
			part(props, "Mattress", V(7.6, 0.7, 3.6), CF(19, y + 0.6, z), C.cream, M.Fabric)
			part(props, "Blanket", V(5, 0.3, 3.8), CF(17.9, y + 1, z), if y < 3 then C.teal else C.coral, M.Fabric)
		end
		for _, x in { 15.2, 22.8 } do
			for _, s in { -1, 1 } do
				part(props, "BunkPost", V(0.5, 8, 0.5), CF(x, 4.6, z + s * 1.9), C.darkwood, M.Wood)
			end
		end
	end
	part(props, "Wardrobe", V(5, 8, 2.6), CF(7.4, 4.6, -14), C.wood, M.WoodPlanks)

	-- sala de radio
	part(props, "RadioDesk", V(14, 3, 3), CF(14, 2.1, 2.2), C.darkwood, M.WoodPlanks)
	station("Radio", V(4, 3, 2), CF(9.4, 5.1, 1.9), C.iron, M.Metal)
	part(props, "RadioGrille", V(1.8, 1.8, 0.1), CF(8.7, 5.1, 2.95), C.brass, M.DiamondPlate)
	for i, c in { C.coral, C.brass, C.cloth } do
		station("Dial" .. i, V(1.6, 1.6, 0.6), CF(11.8 + i * 2.4, 5, 1), c, M.Neon)
	end
	station("Barometer", V(0.5, 3, 3), CF(23.2, 6.4, 3) , C.brass, M.Metal, CYL)
	part(props, "Chart", V(7, 4.6, 0.1), CF(17, 7, 15.4), C.cream, M.SmoothPlastic)
	for i = 1, 4 do
		part(props, "ChartIsland", V(rnd(0.6, 1.6), rnd(0.5, 1.2), 0.1), CF(14.4 + i * 1.1, rnd(5.8, 8.2), 15.33), C.teal)
	end
	part(props, "Stool", V(2, 2.2, 2.2), CF(14, 1.6, 6) * UP, C.wood, M.Wood, CYL)

	-- PASILLO Y TORRE ------------------------------------------------------
	part(house, "HallFloor", V(11, 0.6, 7), CF(-29.4, 0.3, 0), C.wood, M.WoodPlanks)
	for _, s in { -1, 1 } do
		part(house, "HallWall", V(10.6, 9, 1), CF(-29.2, 5.1, s * 3.5), C.plaster, pl)
	end
	part(house, "HallRoof", V(11, 0.8, 9), CF(-29.4, 10, 0), C.roof, M.Slate)

	local TX, R, H = -46, 12, 48
	local center = V(TX, 0, 0)
	disc(tower, "TowerFloor", R, 1, center + V(0, 0.62, 0), C.rock, M.Slate)
	local pw = 2 * (R + 0.5) * math.tan(math.pi / 16) + 0.1
	for i = 0, 15 do
		local rot = CF(center) * CFrame.Angles(0, i * math.pi / 8, 0)
		for b = 0, 5 do
			if not (i == 0 and b == 0) then
				part(tower, "TowerWall", V(1, 8, pw), rot * CF(R, 0.6 + b * 8 + 4, 0), if b % 2 == 0 then C.cream else C.teal, M.Brick)
			end
		end
		part(tower, "Glass", V(0.3, 7, pw), rot * CF(R - 0.6, H + 4.4, 0), RGB(170, 205, 210), M.Glass, { Transparency = 0.7 })
		part(tower, "Frame", V(0.6, 7, 0.5), CF(center) * CFrame.Angles(0, (i + 0.5) * math.pi / 8, 0) * CF(R - 0.4, H + 4.4, 0), C.iron, M.Metal)
		part(tower, "Balcony", V(3.4, 0.6, pw + 1.4), rot * CF(R + 2, H + 0.3, 0), C.iron, M.DiamondPlate)
		part(tower, "Railing", V(0.3, 0.3, pw + 1.4), rot * CF(R + 3.5, H + 3.4, 0), C.iron, M.Metal)
	end
	part(tower, "Pillar", V(H + 0.6, 3, 3), CF(center + V(0, H / 2 + 0.3, 0)) * UP, C.iron, M.Metal, CYL)
	for i = 1, 40 do -- escalera de caracol: dos vueltas
		local cf = CF(center) * CFrame.Angles(0, rad(30 + i * 18), 0)
		part(tower, "Step", V(10, 0.5, 3.9), cf * CF(6.4, 0.6 + i * 1.2 - 0.25, 0), C.iron, M.DiamondPlate)
	end
	for i = 0, 19 do -- suelo de la sala de la lampara, con hueco para subir
		local a = 30 + i * 18
		if not (i >= 14 and i <= 19) then
			part(tower, "TopFloor", V(11, 0.5, 4.2), CF(center) * CFrame.Angles(0, rad(a), 0) * CF(6.4, H + 0.35, 0), C.wood, M.WoodPlanks)
		end
	end
	disc(tower, "TopHub", 3, 0.5, center + V(0, H + 0.72, 0), C.iron, M.Metal)
	for k = 0, 5 do -- cupula
		disc(tower, "Dome", R + 1 - k * 2.3, 1.5, center + V(0, H + 9.4 + k * 1.45, 0), C.coral, M.Metal)
	end
	disc(tower, "Finial", 0.6, 4, center + V(0, H + 21, 0), C.brass, M.Metal)
	station("Lamp", V(4, 3.4, 3.4), CF(center + V(0, H + 4.4, 0)) * UP, RGB(120, 118, 100), M.Glass, CYL)
	disc(tower, "LampBase", 2.2, 1.8, center + V(0, H + 2.4, 0), C.brass, M.Metal)
	for i = 0, 1 do
		local b = part(tower, "Beam" .. (i + 1), V(150, 7, 7), CF(center + V(0, H + 4.4, 0)) * CFrame.Angles(0, i * math.pi, 0) * CF(77, 0, 0), RGB(255, 236, 190), M.Neon, { Shape = Enum.PartType.Cylinder, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
		b:SetAttribute("Pivot", center + V(0, H + 4.4, 0))
	end
	-- El mecanismo queda lejos del arranque de la escalera
	station("LampCrank", V(2.4, 4, 2.4), CF(TX - 1, 2.6, 8.6), C.brass, M.Metal)
	part(tower, "CrankWheel", V(0.5, 3, 3), CF(TX - 1, 5, 8.6) * CFrame.Angles(0, rad(90), 0), C.iron, M.Metal, CYL)
	for i, y in { 6, 22, 38 } do
		local b = part(lights, "TowerBulb" .. i, V(1, 1, 1), CF(TX, y, 0) * CF(0, 0, 2), C.amber, M.Neon, BALL)
		light(b, "PointLight", C.amber, 22, 1.2)
	end

	-- COBERTIZO -------------------------------------------------------------
	local sx, sz = 46, -4
	part(house, "ShedFloor", V(14, 0.5, 14), CF(sx, 0.25, sz), C.rock, M.Concrete)
	part(house, "ShedN", V(14, 9, 0.8), CF(sx, 4.9, sz - 6.6), C.wood, M.WoodPlanks)
	part(house, "ShedS", V(14, 9, 0.8), CF(sx, 4.9, sz + 6.6), C.wood, M.WoodPlanks)
	part(house, "ShedE", V(0.8, 9, 14), CF(sx + 6.6, 4.9, sz), C.wood, M.WoodPlanks)
	part(house, "ShedW1", V(0.8, 9, 4), CF(sx - 6.6, 4.9, sz - 4.6), C.wood, M.WoodPlanks)
	part(house, "ShedW2", V(0.8, 9, 4), CF(sx - 6.6, 4.9, sz + 4.6), C.wood, M.WoodPlanks)
	part(house, "ShedRoof", V(16, 0.7, 16), CF(sx, 10, sz) * CFrame.Angles(0, 0, rad(7)), C.roof, M.CorrodedMetal)
	station("Generator", V(6, 4, 4), CF(sx + 2, 2.6, sz - 3), C.coral, M.Metal)
	part(props, "GenTank", V(5, 2, 2), CF(sx + 2, 5.4, sz - 3), C.iron, M.Metal, CYL)
	station("FuelRack", V(4, 2.4, 1.6), CF(sx + 2, 1.7, sz + 5), C.brass, M.Metal)
	local shedBulb = part(lights, "ShedBulb", V(0.9, 0.9, 0.9), CF(sx - 2, 8.6, sz), C.amber, M.Neon, BALL)
	light(shedBulb, "PointLight", C.amber, 20, 1.2)

	-- EXTERIOR ----------------------------------------------------------------
	station("WaterPump", V(1.6, 5, 1.6), CF(-18, 2.5, 26), C.teal, M.Metal)
	part(props, "PumpArm", V(3.4, 0.5, 0.5), CF(-16.4, 4.8, 26) * CFrame.Angles(0, 0, rad(-20)), C.iron, M.Metal)
	part(props, "Trough", V(4, 1.4, 2.4), CF(-21, 0.7, 26), C.darkwood, M.WoodPlanks)
	station("ToyBox", V(3.4, 2.2, 2.4), CF(4, 1.1, 24), C.coral, M.WoodPlanks)
	for _, s in { -1, 1 } do
		part(props, "BellPost", V(0.8, 9, 0.8), CF(20 + s * 3, 4.5, 34), C.darkwood, M.Wood)
	end
	part(props, "BellBeam", V(7.6, 0.8, 1), CF(20, 9.2, 34), C.darkwood, M.Wood)
	station("FogBell", V(3, 3, 3), CF(20, 6.8, 34) * UP, C.brass, M.Metal, CYL)
	part(props, "BellLip", V(0.6, 3.8, 3.8), CF(20, 5.3, 34) * UP, C.brass, M.Metal, CYL)
	station("OldAnchor", V(1, 9, 1), CF(62, 4, 36) * CFrame.Angles(0, 0, rad(16)), C.iron, M.CorrodedMetal)
	part(props, "AnchorStock", V(5, 0.8, 0.8), CF(61, 7.4, 36) * CFrame.Angles(0, 0, rad(16)), C.iron, M.CorrodedMetal)
	for _, s in { -1, 1 } do
		part(props, "AnchorFluke", V(4.4, 1, 1), CF(63 + s * 1.9, 0.9, 36) * CFrame.Angles(0, 0, rad(16 + s * 32)), C.iron, M.CorrodedMetal)
	end
	for i, l in { { -34, 36 }, { 34, -34 }, { -66, 26 } } do
		station("Log" .. i, V(5, 1.6, 1.6), CF(l[1], 0.8, l[2]) * CFrame.Angles(0, i * 1.1, 0), C.wood, M.Wood, CYL)
	end
	for i, l in { { -20, -36 }, { 10, -46 }, { 70, 12 } } do
		station("Mound" .. i, V(3.4, 1.2, 3.4), CF(l[1], 0.2, l[2]), RGB(96, 74, 54), M.Ground, { Shape = Enum.PartType.Ball, Size = V(2.6, 2.6, 2.6), CanCollide = false })
	end
	station("SupplyCrate", V(3.4, 3.4, 3.4), CF(2.6, 2.1, 128), C.wood, M.WoodPlanks)
	part(props, "Hull", V(5, 2.4, 13), CF(-10, -2.2, 118), C.teal, M.WoodPlanks)
	part(props, "HullInside", V(4, 0.4, 11.6), CF(-10, -0.95, 118), C.darkwood, M.WoodPlanks)
	part(props, "Bow", V(5, 2.4, 3), CF(-10, -2.2, 126) * CFrame.Angles(0, math.pi, 0), C.teal, M.WoodPlanks, { Class = "WedgePart" })
	for i, l in { { -3, 22 }, { 6, 74 }, { 6, 108 }, { 34, 12 } } do -- farolas de exterior
		part(props, "LampPost", V(8, 0.5, 0.5), CF(l[1], 4, l[2]) * UP, C.iron, M.Metal, CYL)
		local b = part(lights, "Post" .. i, V(1.3, 1.6, 1.3), CF(l[1], 8.4, l[2]), C.amber, M.Neon)
		light(b, "PointLight", C.amber, 24, 1.1)
	end

	-- PAGINAS DEL DIARIO: invisibles hasta que toca su dia
	for i, p in { { 2.4, 1.75, 11.5 }, { 7.4, 9, -14 }, { 40.8, 0.8, 1 }, { 60, 0.15, 39 }, { -10, 3.02, 2.9 }, { -52, 48.75, 4 }, { -4.4, 0.5, 131 } } do
		station("Page" .. i, V(1.1, 0.1, 1.5), CF(p[1], p[2], p[3]) * CFrame.Angles(0, i, 0), C.cream, M.SmoothPlastic, { Transparency = 1, CanCollide = false })
	end
	part(props, "PageBox", V(2, 1.1, 2), CF(2.4, 1.15, 11.5), C.darkwood, M.Wood)

	-- ZONAS (para saber quien esta en cada sala)
	local function zone(name: string, a: Vector3, b: Vector3)
		part(zones, name, b - a, CF((a + b) / 2), C.white, nil, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false })
	end
	zone("Living", V(-24, 0, -16), V(4, 12.6, 16))
	zone("Bedroom", V(4, 0, -16), V(24, 12.6, 0))
	zone("Radio", V(4, 0, 0), V(24, 12.6, 16))

	-- PUNTOS DE REFERENCIA
	for i, s in { { -18, -4 }, { -3, 10 }, { -4, -6 }, { 9, -6 }, { 12, 9 }, { -17, 12 }, { 20, 11 }, { -13, -9 } } do
		spot("Puddle" .. i, s[1], 0.7, s[2])
	end
	for i, s in { { 20, 12 }, { 8, 8 }, { 0, 8 }, { 0, -5 } } do
		spot("Doll" .. i, s[1], 0.6, s[2])
	end
	for i, s in { { -16, -9 }, { -3, -6 }, { -3, 9 } } do
		spot("Fake" .. i, s[1], 0.6, s[2])
	end
	for i, s in { { -30, 88 }, { -20, 92 }, { -40, 84 } } do
		spot("Choir" .. i, s[1], -2.6, s[2])
	end
	spot("Outside", -9.5, 0.1, 22)
	spot("PathEnd", -4, 0.1, 54)
	spot("Inside", -9.5, 0.6, 9)
	spot("RadioInside", 13, 0.6, 9)
	spot("Yard", 8, 0.1, 30)
	spot("TowerCenter", TX, 0.6, 0)
	spot("DogStart", 3, 0.5, 92)

	for i, x in { -3.5, 3.5 } do
		for j, z in { 98, 106 } do
			local s: any = Instance.new("SpawnLocation")
			s.Name = "Spawn" .. ((i - 1) * 2 + j)
			s.Anchored = true
			s.Size = V(4, 0.4, 4)
			s.CFrame = CF(x, 0.6, z)
			s.Transparency = 1
			s.CanCollide = false
			s.Neutral = true
			s.Duration = 0
			s.Parent = map
		end
	end

	map.Parent = parent
	return map
end

return MapBuilder
