-- Los 14 enemigos. "at" es el lugar donde se resuelve: el perro mira hacia alli al ladrar.
-- "time" son los segundos para reaccionar en la noche 1.
local list = {
	{ id = "salitre", at = "Rug", time = 28 },
	{ id = "buzo", at = "FrontDoor", time = 24 },
	{ id = "contramaestre", at = "FrontDoor", time = 24 },
	{ id = "gaviotas", at = "FogBell", time = 34 },
	{ id = "percebe", at = "Generator", time = 38 },
	{ id = "red", at = "Rug", time = 10 },
	{ id = "papel", at = "Dial2", time = 30 },
	{ id = "luz", at = "FrontDoor", time = 16 },
	{ id = "ancla", at = "Rug", time = 22 },
	{ id = "corcho", at = "Stove", time = 34 },
	{ id = "ladrido", at = "DogBed", time = 22 },
	{ id = "coro", at = "Gramophone", time = 26 },
	{ id = "cuerda", at = "Rug", time = 12 },
	{ id = "apagador", at = "Lamp", time = 36 },
}
local byId = {}
for _, e in list do
	byId[e.id] = e
end
return { List = list, ById = byId }
