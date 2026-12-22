-- Tienda de monedas. slot: solo se lleva puesto un objeto de cada tipo.
local items = {
	{ id = "collar_red", slot = "collar", price = 60, color = { 200, 62, 50 } },
	{ id = "collar_gold", slot = "collar", price = 180, color = { 236, 180, 70 } },
	{ id = "collar_tide", slot = "collar", price = 180, color = { 70, 190, 190 } },
	{ id = "lantern_brass", slot = "lantern", price = 120, range = 58, brightness = 2.6 },
	{ id = "lantern_storm", slot = "lantern", price = 320, range = 80, brightness = 3.4 },
	{ id = "toy_bone", slot = "toy", price = 150, pet = 4 }, -- mas calma al acariciar
	{ id = "toy_duck", slot = "toy", price = 340, pet = 8 },
	{ id = "boots", slot = "gear", price = 260, speed = 2 },
	{ id = "raincoat", slot = "gear", price = 400, hearts = 1 },
}
local byId = {}
for _, i in items do
	byId[i.id] = i
end
return { Items = items, ById = byId }
