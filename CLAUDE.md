# Dogwatch · Guardia de Perro: traspaso

Juego de terror leve para Roblox (1 a 4 jugadores, 7 noches). Diseño original: no copiar nombres, personajes ni aspecto de otros juegos. Hablar en español con el usuario. `README.md` explica el juego y cómo compilarlo.

## Tarea pendiente: montarlo en Roblox Studio (Windows)

Todo está escrito y compilado. **Nunca se ha abierto en Studio.** El usuario ya aprobó los modelos y quiere que Claude lo monte en su PC, no solo recibir instrucciones.

1. Abrir `Dogwatch.rbxlx` con Roblox Studio. El mapa (de bloques) y los scripts ya están dentro.
2. Importar los 43 `.glb` de `docs/modelos/`: **File > Import 3D**, seleccionarlos todos, unidad **Studs**, **Import**. Las texturas van dentro de cada archivo.
3. No mover ni renombrar lo importado, aunque salga amontonado. Al pulsar **Play**, `src/shared/Models.luau` lo reconoce por el nombre, lo lleva a `ReplicatedStorage.Modelos` y `src/server/Decor.luau` lo coloca y oculta los bloques sustituidos, que siguen como colisión.
4. Guardar el archivo **con Play parado**: así conserva las mallas importadas.
5. Jugar y revisar la lista de abajo.

Si hay una herramienta para controlar Studio (servidor MCP de Roblox Studio o control del ordenador), usarla. Si no, guiar al usuario en los pasos 2 a 4. Importar sube las mallas a la cuenta de Roblox del usuario: avisarle antes. No publicar la experiencia sin que lo pida.

Para saber qué mallas faltan, en la barra de comandos de Studio (con Play parado). Busca el nombre en la malla; si el importador lo puso solo en el modelo que la contiene, saldrá como falta aunque el juego sí la encuentre:

```lua
local info, seen = require(game.ReplicatedStorage.Shared.ModelInfo), {}
for _, place in {workspace, game.ReplicatedStorage} do for _, d in place:GetDescendants() do if d:IsA("MeshPart") then seen[(d.Name:gsub("_Node$", ""))] = true end end end
for name in info do if not seen[name] then print("FALTA", name) end end
```

Son 62 mallas en 43 archivos: las `_Luz` son las partes que brillan.

## Qué revisar en Studio (sin comprobar)

- **Orientación.** `Models.place` fija tamaño y posición desde `ModelInfo.luau` y supone que el importador no gira las mallas. Si salen giradas, corregirlo ahí una sola vez.
- **Nombres** que el importador da a las mallas (`known()` en `Models.luau` acepta `_Node`, `.glb` y el nombre del modelo que las contiene).
- Físicas, camino del perro (puertas y escalera de caracol), luces, sonido, botones de interacción, dificultad y rendimiento en móvil.
- Que la lámpara, las farolas y las puertas nuevas se enciendan, apaguen y abran con el juego.

## Lo que falta poner

- IDs de los 16 sonidos de `audio/` en `Config.Sounds`. Sin ellos el juego va en silencio.
- IDs de Robux en `Config` (`GamePassVIP`, `ProductRevive`, `ProductCoins`).
- Máximo de 4 jugadores en la configuración de la experiencia.

## Limitaciones conocidas

- Los enemigos son figuras fijas: se mueven enteros, sin esqueleto ni animación.
- Siguen hechos de bloques: los perros (`DogBuilder.luau`), suelos, tabiques, alfombra, mesa de la radio, armario, cobertizo, árboles y muelle.
- El metal se ve pintado, sin brillo metálico.

## Carpetas

| Ruta | Contenido |
|---|---|
| `Dogwatch.rbxlx` | El juego listo para abrir |
| `src/` | Código Luau: `shared`, `server`, `client` |
| `docs/modelos/` | Los 43 `.glb`, miniaturas y visor (`index.html`) |
| `docs/*.jpg` | Láminas de los modelos aprobados |
| `modelos/` | Scripts de Blender que generan los modelos (`enemigos.py`, `casa.py`, `taller.py`) y `ficha.py` |
| `audio/` | 16 sonidos originales en WAV |
| `herramientas/` | Compilar (`compilar.luau`) y pruebas con bots (`probar.luau`) |

Si se cambia algo en `src/`, hay que recompilar con Rojo y Lune (ver `README.md`). Eso crea un `Dogwatch.rbxlx` nuevo **sin las mallas importadas**: con el juego ya montado en Studio, es mejor editar los scripts allí o sincronizarlos con Rojo.
