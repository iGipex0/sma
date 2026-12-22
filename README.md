# Dogwatch · Guardia de Perro

Juego de terror leve para Roblox, de 1 a 4 jugadores. Sois los fareros suplentes de una isla y cuidáis al perro del farero desaparecido durante siete noches.

## Abrirlo en Roblox Studio

Studio solo funciona en ordenador (Windows o Mac).

1. Descarga `Dogwatch.rbxlx` y ábrelo con Roblox Studio. El mapa y todos los scripts ya están colocados.
2. Pulsa **Play** para probarlo.
3. Publícalo con **File > Publish to Roblox**.
4. En la configuración de la experiencia, pon **4 jugadores** como máximo por servidor.
5. Activa el acceso de Studio a los servicios de API (**Security**) si quieres probar el guardado desde Studio.

## Poner los modelos 3D

Sin este paso el juego funciona, pero con las figuras de bloques.

1. Descomprime `Modelos_Dogwatch.zip` (son los 43 archivos `.glb` de `docs/modelos/`).
2. En Studio, abre **File > Import 3D** y selecciona los 43 archivos a la vez.
3. Deja la unidad en **Studs** y pulsa **Import**. Aparecerán amontonados: es normal, no hay que colocarlos.
4. Pulsa **Play**. El juego los reconoce por su nombre, pone cada uno en su sitio y oculta los bloques que sustituye.
5. Guarda el archivo para conservarlos.

No cambies el nombre de las mallas. El sitio de cada mueble está en `src/server/Decor.luau`. Para rehacer un modelo: `modelos/enemigos.py` o `modelos/casa.py` (Blender como módulo de Python) y después `modelos/ficha.py`.

## Lo que falta poner a mano

Todo se rellena en `ReplicatedStorage > Shared > Config`.

- **Sonidos.** Sube los 16 archivos de `audio/` a Roblox y pega cada ID en `Config.Sounds`, con la forma `rbxassetid://123`. Sin ID, el juego funciona en silencio.
- **Robux.** Crea un pase (VIP, monedas x2) y dos productos (revivir y bolsa de monedas) y pega sus números en `GamePassVIP`, `ProductRevive` y `ProductCoins`. Con `0` no se pueden comprar.

## Cómo se juega

- **Tarde:** comida, agua y de 2 a 4 tareas al azar. Se enciende el faro con la manivela al pie de la torre y empieza la noche.
- **Noche:** salen 2 enemigos. Hay que frenarlos, dar cuerda al faro y mantener tranquilo al perro, que ladra hacia el peligro.
- **Se pierde** si el perro se queda sin calma o si caen todos. Hay 2 repeticiones gratis por partida.
- **Controles:** `Mayús` correr, `F` linterna, `Q` silbar al perro, `Espacio` forcejear. En móvil hay botones.

| Final | Cómo se consigue |
|---|---|
| El relevo (bueno) | Superar las 7 noches |
| La isla a oscuras (malo) | Perder una noche sin repeticiones |
| Volver a casa (secreto) | Encontrar las 7 páginas (una por día) y tocar 7 veces la campana en el último amanecer |

### Los 14 enemigos

Cada partida los reparte al azar en 7 parejas, sin repetir ninguno.

| Enemigo | Cómo se frena |
|---|---|
| Doña Salitre | Secar los tres charcos de la casa |
| El Buzo Hueco | Devolver en la puerta el mismo número de golpes |
| El Contramaestre | Abrazar al perro antes de que salga |
| Las Gaviotas Ciegas | Tocar tres veces la campana de niebla |
| La Costra | Raspar el generador del cobertizo |
| La Red Viva | Salir de la habitación que avisa |
| El Telegrafista de Papel | Repetir el código en los botones de la radio |
| La Luz Ajena | No mirarla |
| El Arrastrado | Quedarse quieto cuando pasa |
| Corchito | Agarrar el muñeco y quemarlo en la estufa |
| El Otro Ladrido | Acariciar al perro que mueve la cola |
| El Coro Hundido | Poner el gramófono |
| Nudo Corredizo | Tirar, o que un compañero desate |
| El Apagador | Subir y cegarlo desde la lámpara |

## Cambiar cosas

| Quiero cambiar | Archivo |
|---|---|
| Duración, corazones, monedas, dificultad | `src/shared/Config.luau` |
| Textos en español e inglés | `src/shared/Texts.luau` |
| Tareas diarias | `src/shared/Chores.luau` |
| Tienda | `src/shared/Shop.luau` |
| Razas de perro | `src/shared/DogBuilder.luau` |
| Aspecto y comportamiento de enemigos | `src/shared/EnemyBuilder.luau`, `src/server/EnemyService.luau` |
| Isla, casa y torre | A mano en Studio, o `src/shared/MapBuilder.luau` |

Si mueves objetos en Studio, no cambies el nombre de lo que hay en `Map > Stations`, `Spots`, `Zones` y `Doors`: el juego los busca por nombre.

## Compilar y probar sin Studio

Con [Rojo](https://rojo.space) y [Lune](https://lune-org.github.io/docs) instalados:

```
mkdir -p build
rojo build default.project.json -o build/base.rbxlx
lune run herramientas/compilar.luau   # crea Dogwatch.rbxlx y docs/visor.html
lune run herramientas/probar.luau     # juega partidas completas con bots
```

Las pruebas usan un Roblox simulado. No comprueban físicas, caminos del perro, luces ni sonido: eso hay que verlo en Studio.

`docs/visor.html` permite ver la isla, los enemigos y los perros en 3D desde el navegador.
