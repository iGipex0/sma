-- Itinerario diario. Cada tarea es una cadena de pasos en "estaciones" del mapa.
--   at = una estacion | group = varias (hay que visitarlas todas)
--   gives / needs = objeto que se recoge o se gasta
--   special = logica propia en ChoreService
return {
	Fixed = { "feed", "water" },
	Pool = { "walk", "brush", "fetch", "weather", "fuel", "crate", "wood", "shutters", "lens", "mounds" },
	-- cuantas tareas al azar se suman cada dia
	RandomPerDay = { 2, 2, 3, 3, 3, 4, 4 },
	Defs = {
		feed = { bond = 2, steps = { { at = "Pantry", act = "take_food", gives = "food" }, { at = "FoodBowl", act = "fill_bowl", needs = "food" } } },
		water = { bond = 2, steps = { { at = "WaterPump", act = "pump", hold = 2, gives = "water" }, { at = "WaterBowl", act = "fill_bowl", needs = "water" } } },
		walk = { bond = 3, steps = { { at = "LeashHook", act = "take_leash", gives = "leash" }, { at = "OldAnchor", act = "rest", hold = 2, special = "dogNear" }, { at = "LeashHook", act = "hang_leash", needs = "leash", special = "dogNear" } } },
		brush = { bond = 3, steps = { { at = "BrushShelf", act = "take_brush", gives = "brush" }, { at = "DOG", act = "brush", hold = 3, needs = "brush" } } },
		fetch = { bond = 3, steps = { { at = "ToyBox", act = "throw", times = 3, special = "throw" } } },
		weather = { steps = { { at = "Barometer", act = "read", hold = 1.5, gives = "report" }, { at = "Radio", act = "send", hold = 2, needs = "report" } } },
		fuel = { steps = { { at = "FuelRack", act = "take_fuel", gives = "fuelcan" }, { at = "Generator", act = "pour", hold = 2.5, needs = "fuelcan" } } },
		crate = { steps = { { at = "SupplyCrate", act = "lift", hold = 1, gives = "crate" }, { at = "Pantry", act = "store", needs = "crate" } } },
		wood = { steps = { { group = { "Log1", "Log2", "Log3" }, act = "chop", hold = 1 }, { at = "Stove", act = "stoke", hold = 1 } } },
		shutters = { steps = { { group = { "Shutter1", "Shutter2", "Shutter3", "Shutter4", "Shutter5" }, act = "close", hold = 0.8 } } },
		lens = { steps = { { at = "BrushShelf", act = "take_rag", gives = "rag" }, { at = "Lamp", act = "polish", hold = 3, needs = "rag" } } },
		mounds = { bond = 1, steps = { { group = { "Mound1", "Mound2", "Mound3" }, act = "fill_hole", hold = 1.5 } } },
	},
}
