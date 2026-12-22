-- Todos los numeros ajustables del juego estan aqui.
local Config = {
	Title = "DOGWATCH",
	Nights = 7,
	MaxPlayers = 4,

	-- Duraciones, en segundos
	LobbyCountdown = 5,
	EveningTime = 170,
	NightBase = 130,
	NightPerLevel = 6,
	DawnTime = 14,
	EndingTime = 22,
	BellWindow = 60, -- tiempo para tocar la campana y lograr el final secreto

	-- Jugadores
	Hearts = 3,
	WalkSpeed = 15,
	SprintSpeed = 22,
	HurtCooldown = 4,
	ReviveHold = 4,
	AllDownGrace = 14,
	FreeRetries = 2, -- repeticiones gratis de una noche perdida, por partida

	-- Perro
	CalmStart = 80,
	CalmDawnBonus = 25,
	PetCalm = 10,
	PetCooldown = 12,

	-- Faro
	FuelDrain = 0.75, -- por segundo
	CrankFuel = 40,
	DarkCalmDrain = 1.2, -- calma perdida por segundo con el faro apagado

	-- Enemigos
	FirstVisit = 9,
	GapMin = 20,
	GapMax = 30,
	OverlapFromNight = 4, -- antes de esta noche nunca atacan dos a la vez

	-- Monedas
	CoinsChore = 5,
	CoinsBanish = 8,
	CoinsNight = 25,
	CoinsEnding = { good = 150, secret = 300, bad = 20 },

	-- Robux: crea los articulos en el panel de Roblox y pega aqui su ID.
	-- Con 0 el boton aparece desactivado y no se puede comprar.
	GamePassVIP = 0, -- duplica las monedas ganadas
	ProductRevive = 0,
	ProductCoins = 0,
	ProductCoinsAmount = 500,

	DataStoreName = "Dogwatch_v1",
}

-- Sonidos. Sube los archivos de la carpeta audio/ a Roblox y pega aqui cada ID,
-- por ejemplo: bark = "rbxassetid://123456789". Vacio = sin sonido.
Config.Sounds = {
	sea = "", night = "", bark = "", whine = "", knock = "", bell = "", whistle = "",
	choir = "", scare = "", radio = "", gramophone = "", crank = "", ui = "", good = "", drag = "", rope = "",
}

return Config
