-- Azar de la partida. Logica pura, sin objetos de Roblox, para poder probarla sola.
local Schedule = {}

export type Rng = (number) -> number -- rng(n) devuelve un entero entre 1 y n

function Schedule.shuffle<T>(list: { T }, rng: Rng): { T }
	local out = table.clone(list)
	for i = #out, 2, -1 do
		local j = rng(i)
		out[i], out[j] = out[j], out[i]
	end
	return out
end

-- Reparte los 14 enemigos en 7 parejas: salen todos y ninguno se repite.
function Schedule.pairs(ids: { string }, nights: number, rng: Rng): { { string } }
	assert(#ids >= nights * 2, "Faltan enemigos para tantas noches")
	local bag = Schedule.shuffle(ids, rng)
	local out = {}
	for n = 1, nights do
		out[n] = { bag[n * 2 - 1], bag[n * 2] }
	end
	return out
end

-- Tareas del dia: las fijas y unas al azar, evitando repetir las de ayer si se puede.
function Schedule.chores(fixed: { string }, pool: { string }, count: number, yesterday: { string }, rng: Rng): { string }
	local fresh, stale = {}, {}
	for _, id in Schedule.shuffle(pool, rng) do
		table.insert(if table.find(yesterday, id) then stale else fresh, id)
	end
	local out = table.clone(fixed)
	for _, id in stale do
		table.insert(fresh, id)
	end
	for i = 1, math.min(count, #fresh) do
		table.insert(out, fresh[i])
	end
	return out
end

return Schedule
