-- Textos en espanol e ingles: { es, en }. Usa %s para los valores variables.
local T: { [string]: { string } } = {
	subtitle = { "Guardia de perro", "Someone has to stay awake" },
	intro = { "El farero Anselmo salió a remar y no volvió. Su perro sigue aquí. Cuidadlo siete noches y no dejéis que se apague el faro.", "Anselmo the keeper rowed out and never came back. His dog is still here. Look after it for seven nights and keep the light burning." },
	choose_breed = { "Elige a tu perro", "Choose your dog" },
	dog_name = { "Nombre del perro", "Dog's name" },
	ready = { "Empezar guardia", "Start the watch" },
	ready_wait = { "Listo. Esperando al resto", "Ready. Waiting for the others" },
	host_picks = { "%s elige al perro", "%s is choosing the dog" },
	shop = { "Tienda", "Shop" }, logbook = { "Bitácora", "Logbook" }, close = { "Cerrar", "Close" },
	buy = { "Comprar", "Buy" }, equip = { "Poner", "Equip" }, equipped = { "Puesto", "Equipped" },
	coins = { "%s monedas", "%s coins" }, unavailable = { "No disponible", "Unavailable" },
	vip = { "Farero VIP: monedas x2", "VIP keeper: 2x coins" }, coins_pack = { "Bolsa de %s monedas", "Bag of %s coins" },
	revive_robux = { "Levantarme ahora", "Get back up now" },
	log_locked = { "Aún no lo has visto", "Not seen yet" },
	endings_seen = { "Finales vistos: %s de 3", "Endings seen: %s of 3" },

	phase_lobby = { "Muelle", "The pier" }, phase_evening = { "Día %s · Tarde", "Day %s · Evening" },
	phase_night = { "Noche %s de 7", "Night %s of 7" }, phase_dawn = { "Amanecer", "Dawn" }, phase_ending = { "Fin de la guardia", "End of watch" },
	calm = { "Calma", "Calm" }, light = { "Faro", "Light" }, carrying = { "Llevas: %s", "Carrying: %s" }, pages = { "Páginas %s/7", "Pages %s/7" },
	todo = { "Itinerario de hoy", "Today's rounds" }, light_lamp = { "Encender el faro (empieza la noche)", "Light the lamp (starts the night)" },
	whistle = { "Silbar", "Whistle" }, torch = { "Linterna", "Torch" }, sprint = { "Correr", "Sprint" }, struggle = { "¡Tira!", "Pull!" },

	need_item = { "Te falta: %s", "You need: %s" }, hands_full = { "Tienes las manos ocupadas", "Your hands are full" },
	dog_far = { "Tu perro está lejos. Silba para llamarlo", "Your dog is too far away. Whistle for it" },
	chore_done = { "Hecho: %s", "Done: %s" }, chores_missed = { "Tareas sin hacer: %s. El perro está nervioso", "Rounds missed: %s. The dog is uneasy" },
	page_found = { "Página %s de 7 del diario de Anselmo", "Page %s of 7 from Anselmo's diary" },
	lamp_out = { "El faro se ha apagado. Dale cuerda en la base de la torre", "The light is out. Wind it at the foot of the tower" },
	lamp_low = { "Queda poca luz en el faro", "The light is running low" },
	night_start = { "Aviso a navegantes: esta noche, %s y %s", "Shipping notice: tonight, %s and %s" },
	banished = { "%s se retira", "%s retreats" }, struck = { "%s te ha alcanzado", "%s got you" },
	down = { "Has caído. Un compañero puede levantarte", "You're down. A teammate can help you up" },
	all_down = { "Nadie sigue en pie", "No one is left standing" }, dog_gone = { "%s ha huido hacia el mar", "%s has fled into the sea" },
	retry = { "Repetís la noche. Oportunidades restantes: %s", "Repeating the night. Chances left: %s" },
	survived = { "Noche %s superada. +%s monedas", "Night %s survived. +%s coins" },
	bell_hint = { "Tenéis las siete páginas. Tocad la campana de niebla", "You have all seven pages. Ring the fog bell" },
	knock = { "TOC", "KNOCK" }, still = { "¡QUIETOS!", "FREEZE!" }, still_soon = { "Algo pesado se acerca. Prepárate para no moverte", "Something heavy is coming. Get ready to stop moving" },
	code = { "La radio repite: %s", "The radio repeats: %s" }, not_that = { "Ese no es tu perro", "That is not your dog" },
	not_configured = { "Este artículo aún no está configurado", "This item isn't set up yet" }, poor = { "No tienes monedas suficientes", "Not enough coins" },
	save_fail = { "No se ha podido cargar tu progreso. Esta sesión no se guardará", "Your progress couldn't be loaded. This session won't be saved" },

	ending_good = { "El relevo", "The relief" },
	ending_good_t = { "Llega la barca de relevo. %s salta a bordo contigo y no mira atrás.", "The relief boat arrives. %s jumps aboard with you and doesn't look back." },
	ending_bad = { "La isla a oscuras", "The dark island" },
	ending_bad_t = { "El faro se apaga. Por la mañana, la barca solo encuentra una correa.", "The light goes out. In the morning, the boat finds only a leash." },
	ending_secret = { "Volver a casa", "Coming home" },
	ending_secret_t = { "Siete toques en la niebla. Una barca vieja responde, y %s reconoce a quien rema.", "Seven tolls in the fog. An old boat answers, and %s knows who is rowing." },

	-- Objetos
	i_food = { "pienso", "dog food" }, i_water = { "jarra de agua", "water jug" }, i_leash = { "correa", "leash" }, i_brush = { "cepillo", "brush" },
	i_report = { "parte del tiempo", "weather report" }, i_fuelcan = { "bidón", "fuel can" }, i_crate = { "caja", "crate" }, i_rag = { "trapo", "rag" }, i_doll = { "muñeco de corcho", "cork doll" },

	-- Tareas
	c_feed = { "Dar de comer al perro", "Feed the dog" }, c_water = { "Bombear agua fresca", "Pump fresh water" }, c_walk = { "Pasearlo hasta el ancla vieja", "Walk it to the old anchor" },
	c_brush = { "Cepillarlo", "Brush it" }, c_fetch = { "Lanzarle la pelota", "Play fetch" }, c_weather = { "Enviar el parte del tiempo", "Send the weather report" },
	c_fuel = { "Llenar el generador", "Refuel the generator" }, c_crate = { "Traer la caja del muelle", "Bring the crate from the pier" }, c_wood = { "Leña para la estufa", "Wood for the stove" },
	c_shutters = { "Cerrar las contraventanas", "Close the shutters" }, c_lens = { "Limpiar la lente del faro", "Polish the lighthouse lens" }, c_mounds = { "Tapar los hoyos del perro", "Fill in the dog's holes" },

	-- Acciones de los botones
	a_take_food = { "Coger pienso", "Take food" }, a_fill_bowl = { "Llenar cuenco", "Fill bowl" }, a_pump = { "Bombear", "Pump" }, a_take_leash = { "Coger correa", "Take leash" },
	a_rest = { "Descansar juntos", "Rest together" }, a_hang_leash = { "Colgar correa", "Hang leash" }, a_take_brush = { "Coger cepillo", "Take brush" }, a_brush = { "Cepillar", "Brush" },
	a_throw = { "Lanzar pelota", "Throw ball" }, a_read = { "Leer barómetro", "Read barometer" }, a_send = { "Enviar parte", "Send report" }, a_take_fuel = { "Coger bidón", "Take fuel can" },
	a_pour = { "Verter", "Pour" }, a_lift = { "Levantar caja", "Lift crate" }, a_store = { "Guardar", "Store" }, a_chop = { "Recoger leña", "Gather wood" }, a_stoke = { "Avivar fuego", "Stoke fire" },
	a_close = { "Cerrar", "Close" }, a_take_rag = { "Coger trapo", "Take rag" }, a_polish = { "Limpiar lente", "Polish lens" }, a_fill_hole = { "Tapar hoyo", "Fill hole" },
	a_light = { "Encender el faro", "Light the lamp" }, a_crank = { "Dar cuerda al faro", "Wind the light" }, a_pet = { "Acariciar", "Pet" }, a_page = { "Leer página", "Read page" }, a_revive = { "Levantar", "Help up" },
	a_mop = { "Secar charco", "Mop puddle" }, a_knock = { "Devolver golpe", "Knock back" }, a_hug = { "Abrazar al perro", "Hug the dog" }, a_ring = { "Tocar campana", "Ring bell" },
	a_scrape = { "Raspar percebes", "Scrape barnacles" }, a_dial = { "Pulsar", "Press" }, a_grab = { "Agarrar muñeco", "Grab doll" }, a_burn = { "Quemar", "Burn" },
	a_wind = { "Poner música", "Play music" }, a_untie = { "Desatar", "Untie" }, a_flash = { "Destello", "Flash" },

	-- Enemigos: nombre, aviso (que hacer) y descripcion de la bitacora
	e_salitre = { "Doña Salitre", "Mother Brine" }, w_salitre = { "Hay charcos dentro de casa. Sécalos antes de que se levante", "Puddles inside the house. Mop them up before she rises" },
	l_salitre = { "Entra gota a gota. Seca los tres charcos.", "She comes in drop by drop. Mop all three puddles." },
	e_buzo = { "El Buzo Hueco", "The Hollow Diver" }, w_buzo = { "Llaman a la puerta. Cuenta los golpes y devuelve los mismos", "Someone is knocking. Count, then knock back the same number" },
	l_buzo = { "No hay nadie dentro del traje. Devuélvele el mismo número de golpes.", "No one is in the suit. Return the same number of knocks." },
	e_contramaestre = { "El Contramaestre", "The Bosun" }, w_contramaestre = { "Un silbato llama a tu perro. Abrázalo antes de que salga", "A whistle is calling your dog. Hug it before it leaves" },
	l_contramaestre = { "Quiere tripulación. Abraza al perro hasta que calle el silbato.", "He wants a crew. Hug the dog until the whistle stops." },
	e_gaviotas = { "Las Gaviotas Ciegas", "The Blind Gulls" }, w_gaviotas = { "Se están comiendo la luz. Toca tres veces la campana de niebla", "They are eating the light. Ring the fog bell three times" },
	l_gaviotas = { "Devoran la luz del faro. Tres campanadas las dispersan.", "They devour the light. Three tolls scatter them." },
	e_percebe = { "La Costra", "The Crust" }, w_percebe = { "Algo crece sobre el generador. Ve al cobertizo y ráspalo", "Something is growing on the generator. Go to the shed and scrape it off" },
	l_percebe = { "Crece donde hay calor y corta la luz. Ráspala del generador.", "It grows on warmth and cuts the power. Scrape it off the generator." },
	e_red = { "La Red Viva", "The Living Net" }, w_red = { "Algo cuelga del techo: %s. Sal de ahí y no vuelvas a entrar", "Something hangs from the ceiling: %s. Get out and stay out" },
	l_red = { "Cae sobre una habitación. Sal y espera a que se recoja.", "It drops on one room. Leave and wait for it to lift." },
	e_papel = { "El Telegrafista de Papel", "The Paper Telegraphist" }, w_papel = { "Repite el código en los tres botones de la radio", "Repeat the code on the three radio buttons" },
	l_papel = { "Transmite desde 1931. Responde con su mismo código.", "He has been transmitting since 1931. Answer with his own code." },
	e_luz = { "La Luz Ajena", "The Stray Light" }, w_luz = { "Hay otra luz ahí fuera. No la mires", "There is another light out there. Don't look at it" },
	l_luz = { "No es un barco. Si la miras, se acerca. Aparta la vista.", "It is not a ship. If you look, it comes closer. Look away." },
	e_ancla = { "El Arrastrado", "The Dragged One" }, w_ancla = { "Oye los pasos. Cuando pase cerca, no te muevas", "It hears footsteps. When it passes, don't move" },
	l_ancla = { "Da vueltas a la casa con su ancla. Quédate quieto cuando pase.", "It circles the house with its anchor. Stand still when it passes." },
	e_corcho = { "Corchito", "Corky" }, w_corcho = { "Un muñeco va hacia la cama del perro. Agárralo y quémalo en la estufa", "A doll is heading for the dog's bed. Grab it and burn it in the stove" },
	l_corcho = { "Siempre flota de vuelta. Agárralo y échalo a la estufa.", "It always floats back. Grab it and put it in the stove." },
	e_ladrido = { "El Otro Ladrido", "The Other Bark" }, w_ladrido = { "Hay tres perros. Acaricia al tuyo: es el que mueve la cola", "There are three dogs. Pet yours: it's the one wagging its tail" },
	l_ladrido = { "Copia el pelo y la voz, pero no sabe mover la cola.", "It copies fur and voice, but it can't wag its tail." },
	e_coro = { "El Coro Hundido", "The Sunken Choir" }, w_coro = { "Su canto aterra al perro. Tápalo con el gramófono", "Their song terrifies the dog. Drown it out with the gramophone" },
	l_coro = { "Cantan desde la orilla. El gramófono los tapa.", "They sing from the shore. The gramophone drowns them out." },
	e_cuerda = { "Nudo Corredizo", "Slipknot" }, w_cuerda = { "¡La cuerda ha atrapado a %s! Tira o desátalo", "The rope has caught %s! Pull free or untie them" },
	l_cuerda = { "Atrapa a uno. Tira con fuerza o desata a tu compañero.", "It catches one of you. Pull hard or untie your teammate." },
	e_apagador = { "El Apagador", "The Snuffer" }, w_apagador = { "Trepa por la torre hacia la lámpara. Sube y ciégalo con un destello", "It's climbing toward the lamp. Go up and blind it with a flash" },
	l_apagador = { "Trepa por fuera de la torre. Deslúmbralo desde la lámpara.", "It climbs the outside of the tower. Dazzle it from the lamp." },

	z_Living = { "el salón", "the living room" }, z_Bedroom = { "el dormitorio", "the bedroom" }, z_Radio = { "la sala de radio", "the radio room" },

	-- Diario de Anselmo
	p1 = { "El perro apareció en el muelle una noche de niebla. No traía collar, solo sal en el lomo.", "The dog turned up on the pier one foggy night. No collar, only salt on its back." },
	p2 = { "Mira al mar cada tarde a la misma hora. Creo que cuenta las olas.", "It looks at the sea at the same hour every evening. I think it counts the waves." },
	p3 = { "Lo que sube a la isla no viene por mí. Viene por la luz.", "What climbs onto the island isn't here for me. It's here for the light." },
	p4 = { "Mientras el faro gire, ellos dudan. Mientras el perro esté tranquilo, yo también.", "While the light turns, they hesitate. While the dog is calm, so am I." },
	p5 = { "He oído mi propia voz fuera. El perro no fue hacia ella. Sabe distinguir.", "I heard my own voice outside. The dog didn't go to it. It can tell." },
	p6 = { "Salgo en la barca a buscar el ancla que los ata aquí.", "I'm taking the boat out to find the anchor that ties them here." },
	p7 = { "Si me pierdo en la niebla, tocad la campana al amanecer. Él sabrá que soy yo.", "If I get lost in the fog, ring the bell at dawn. He'll know it's me." },

	-- Razas y tienda
	b_shepherd = { "Pastor", "Shepherd" }, b_lab = { "Labrador", "Labrador" }, b_dalmatian = { "Dálmata", "Dalmatian" }, b_husky = { "Husky", "Husky" }, b_sausage = { "Salchicha", "Dachshund" }, b_mutt = { "Mestizo", "Mutt" },
	s_collar_red = { "Collar rojo", "Red collar" }, s_collar_gold = { "Collar dorado", "Gold collar" }, s_collar_tide = { "Collar marea", "Tide collar" },
	s_lantern_brass = { "Linterna de latón: más alcance", "Brass torch: longer range" }, s_lantern_storm = { "Linterna de tormenta: alcance máximo", "Storm torch: longest range" },
	s_toy_bone = { "Hueso: las caricias calman más", "Bone: petting calms more" }, s_toy_duck = { "Pato de goma: calma aún más", "Rubber duck: calms even more" },
	s_boots = { "Botas: corres más", "Boots: move faster" }, s_raincoat = { "Impermeable: +1 corazón", "Raincoat: +1 heart" },
}

local Texts = { All = T }

function Texts.get(lang: string, key: string, ...: any): string
	local entry = T[key]
	if not entry then
		return key
	end
	local text = if lang == "es" then entry[1] else entry[2]
	if select("#", ...) > 0 then
		return string.format(text, ...)
	end
	return text
end

return Texts
