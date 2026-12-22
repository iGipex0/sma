"""Estructura y muebles de Dogwatch.  python casa.py CARPETA [id ...]
Medidas en studs, iguales a las del mapa del juego. El frente es -Y."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from taller import *
from enemigos import algas, percebes, sobre
R = random.uniform

def M():
    class m: pass
    m.mad = mat('#9a6b43', '#5f3f28', 2.2, .8, vetas=(6, 6, .7), bump=.5); m.madx = mat('#9a6b43', '#5f3f28', 2.2, .8, vetas=(.7, 6, 6), bump=.5); m.osc = mat('#5a3e2b', '#34231a', 2.2, .8, vetas=(.7, 6, 6), bump=.5); m.oscz = mat('#5a3e2b', '#34231a', 2.2, .8, vetas=(6, 6, .7), bump=.5)
    m.hie = mat('#4a5257', '#23292d', 3, .5, .7); m.lat = mat('#dca54c', '#7c5426', 2.5, .35, .9); m.cre = mat('#f0e6cc', '#c9b995', 1.4, .95); m.cal = mat('#efe7d2', '#cfc2a3', .8, .95, bump=.5); m.pie = mat('#9aa29c', '#5d6765', 1.6, .95, bump=.8); m.pieb = mat('#b0a793', '#77705f', 1.6, .95, bump=.8)
    m.ver = mat('#2f7f7d', '#184b4e', 2.5, .7); m.verz = mat('#2f7f7d', '#1c5254', 2.2, .75, vetas=(5, 5, .6)); m.cor = mat('#d8694c', '#94392a', 3, .8); m.piz = mat('#5a7076', '#33454b', 1.3, .85, bump=.6); m.piz2 = mat('#6b7f80', '#3f5257', 1.3, .85, bump=.6); m.tela = mat('#4f7f94', '#2f5264', 4, .95); m.neg = mat('#101416', ao=0); m.oxi = mat('#a4633c', '#43342e', 2.4, .85, .3, bump=.8); m.cue = mat('#c5a771', '#7c6440', 6, .95)
    m.ambar = mat('#ffc566', brillo=6); m.fuego = mat('#ff8a3c', brillo=6); m.vid = mat('#bfe0dc', '#8fb9b8', 1, .1, ao=.2)
    return m

def tablas(w, h, m, n, g=.14, junta=.03, vert=True):
    """Panel de tablas irregulares centrado en el origen, plano XZ."""
    for k in range(n):
        t = (w if vert else h) / n; q = -(w if vert else h) / 2 + t * (k + .5); caja((q, R(-.02, .02), R(-.03, .03)) if vert else (R(-.03, .03), R(-.02, .02), q), (t - junta, g, h) if vert else (w, g, t - junta), m, (0, 0, R(-.6, .6)), .035, 1)

def pata_torneada(x, y, z0, z1, r, m):
    h = z1 - z0; torno([(r * .5, z0), (r * .8, z0 + h * .06), (r * .5, z0 + h * .14), (r * .75, z0 + h * .4), (r, z0 + h * .7), (r * .6, z0 + h * .8), (r, z0 + h * .88), (r, z1)], m, 14); mover(PIEZAS[-1], (x, y, 0))

def estufa():
    m = M(); f = lambda a, z, r: (r, z)
    torno([(1.7, .9), (1.85, 1), (1.85, 1.2), (1.6, 1.35), (1.72, 2.2), (1.72, 3), (1.6, 3.8), (1.85, 3.95), (1.85, 4.15), (1.5, 4.3), (.9, 4.55), (.6, 4.6)], m.hie, 40)
    for k in range(4): a = TAU * (k + .5) / 4; x, y = math.cos(a), math.sin(a); tubo([(x * 1.4, y * 1.4, 1.05), (x * 1.95, y * 1.95, .8), (x * 1.75, y * 1.75, .3), (x * 2.05, y * 2.05, .06)], [.2, .19, .12, .15], m.hie, 9, 16)
    tubo([(0, 0, 4.5), (0, 0, 8), (0, .3, 8.7), (0, 1.3, 9.1), (0, 1.9, 9.15)], .5, m.hie, 18, 30)
    for z in (5.4, 7.4): torno([(.5, z), (.6, z + .04), (.6, z + .2), (.5, z + .24)], m.lat, 24)
    i = len(PIEZAS); torno([(.85, 0), (1.02, 0), (1.05, .12), (.95, .2), (.85, .16)], m.lat, 30, cerrado=True); torno([(.86, .04), (.001, .04)], m.fuego, 26)
    for k in range(-2, 3): x = k * .3; h = math.sqrt(max(0, .86 ** 2 - x * x)); tubo([(x, -h, .1), (x, h, .1)], .055, m.hie, 6)
    grupo(i, (0, -1.62, 2.55), (90, 0, 0)); torno([(.12, 0), (.2, .12), (.16, .3), (.001, .34)], m.lat, 12); mover(PIEZAS[-1], (1.2, -1.45, 2.6), (90, 0, 25)); caja((0, -1.75, 1.12), (2, 1, .12), m.hie)
    for k in range(18): a = TAU * k / 18; esfera((math.cos(a) * 1.86, math.sin(a) * 1.86, 4.05), .075, m.lat, 8)
    i = len(PIEZAS); torno([(.5, 0), (.62, .15), (.6, .5), (.35, .72), (.12, .76), (.1, .9), (.001, .92)], m.ver, 24); tubo([(.5, 0, .3), (.85, 0, .45), (1.0, 0, .75)], [.13, .09, .07], m.ver, 8, 10); tubo([(-.5, 0, .55), (-.3, 0, 1.25), (.3, 0, 1.25), (.5, 0, .55)], .05, m.lat, 6, 18); grupo(i, (.95, -.4, 4.28))
    caja((0, 0, .03), (5, 4.2, .1), m.pie, bisel=.04)
    for k in range(6): tubo([(2.3 + R(-.1, .3), R(-1, .9), .28 + (k // 3) * .36), (2.9 + R(-.1, .3), R(-1, .9) + .6, .28 + (k // 3) * .36)], .2, m.madx, 9)

def gramofono():
    m = M(); caja((0, 0, .15), (3, 3, .3), m.osc, bisel=.1); caja((0, 0, 1.25), (2.6, 2.6, 2), m.madx, bisel=.08); caja((0, 0, 2.35), (3, 3, .3), m.osc, bisel=.1)
    for s in (-1, 1): caja((s * .62, -1.33, 1.25), (1.05, .1, 1.5), m.osc, bisel=.05); esfera((s * .16, -1.45, 1.25), .08, m.lat, 10)
    torno([(1.2, 2.5), (1.22, 2.56), (1.2, 2.62), (.001, 2.62)], m.neg, 36); [torno([(q, 2.625), (q + .03, 2.64), (q + .06, 2.625)], mat('#2c3236', rugoso=.3), 36) for q in (.5, .7, .9, 1.05)]; torno([(.36, 2.63), (.36, 2.65), (.001, 2.65)], m.cor, 20)
    P = [(-1.1, 1.05, 2.5), (-1.15, 1.2, 3.5), (-.9, .9, 4.2), (-.3, .1, 4.5), (.4, -.8, 5)]; tubo(P[:4], [.14, .13, .16, .22], m.lat, 12, 24)
    i = len(PIEZAS); o = torno([(.2, 0), (.26, .5), (.42, 1.1), (.78, 1.7), (1.3, 2.1), (1.95, 2.3), (1.9, 2.36), (1.26, 2.18), (.72, 1.78), (.36, 1.15), (.2, .5)], m.lat, 72, lambda a, z, r: (r * (1 + .045 * abs(math.sin(a * 5)) * z), z)); grupo(i, (-.35, .15, 4.45), (52, 0, 35))
    tubo([(-1.1, 1.05, 2.9), (-.6, .4, 3), (-.25, -.3, 2.95), (-.2, -.45, 2.72)], [.09, .07, .07, .1], m.lat, 8, 16); torno([(.2, -.06), (.2, .06)], m.lat, 16); mover(PIEZAS[-1], (-.2, -.45, 2.85), (90, 0, 0)); tubo([(1.3, 0, 1.5), (1.9, 0, 1.5), (1.9, 0, 1.1), (2.25, 0, 1.1)], .07, m.hie, 7); esfera((2.3, 0, 1.1), .15, m.oscz, 10)

def cama_perro():
    m = M(); mim = mat('#b98d56', '#6f4d2b', 5, .9)
    for v in range(7):  # mimbre trenzado
        z = .15 + v * .2; tubo([(math.cos(a) * (2.65 + .05 * v + .07 * math.sin(a * 22 + v * math.pi)), math.sin(a) * (2.65 + .05 * v + .07 * math.sin(a * 22 + v * math.pi)), z - (.75 * v / 6 * max(0, -math.sin(a)) ** 5)) for a in np.linspace(0, TAU, 150)], .13, mim, 6)
    cuerda([(math.cos(a) * 2.98, math.sin(a) * 2.98, 1.5 - .75 * max(0, -math.sin(a)) ** 5) for a in np.linspace(0, TAU, 40)], .22, mim, 150, 34)
    o = torno([(2.5, .25), (2.6, .6), (2.35, .95), (1.4, .98), (.001, .86)], m.cre, 50); ruido(o, .1, 1.2)
    b = torno([(2.2, .95), (1.5, 1.08), (.001, 1.0)], m.cor, 50, lambda a, z, r: (r * (1 + .06 * math.sin(a * 3)), z)); ruido(b, .12, .9, 3); mover(b, (.3, .2, 0))
    i = len(PIEZAS); tubo([(-.5, 0, 0), (.5, 0, 0)], .14, m.cre, 10); [esfera((s * .55, q * .13, 0), .19, m.cre, 12) for s in (-1, 1) for q in (-1, 1)]; grupo(i, (-.9, -.9, 1.18), (0, 0, 30), 1.1)
    i = len(PIEZAS); masa([((0, 0, .35), (.35, .28, .35)), ((0, -.02, .85), (.3, .28, .28)), ((-.3, 0, .25), (.13, .15, .13)), ((.3, 0, .25), (.13, .15, .13))], m.tela, .05, 3, caras=900); [esfera((s * .11, -.28, .9), .045, m.neg, 8) for s in (-1, 1)]; grupo(i, (1.5, 1.2, 1.0), (-20, 0, -30), 1.1)

def cuencos():
    m = M()
    for s, c in ((-1, m.cor), (1, m.tela)):
        i = len(PIEZAS); torno([(1.05, 0), (1.1, .08), (.95, .5), (.9, .58), (.8, .55), (.7, .25), (.001, .2)], c, 40); torno([(.96, .3), (1.0, .38), (.94, .42)], m.cre, 40)
        if s < 0: [esfera((R(-.5, .5), R(-.5, .5), .42 + R(0, .15)), (.12, .12, .08), mat('#8a5a34', '#5a3820', 6), 8, (R(0, 90), 0, 0)) for _ in range(38)]
        else: torno([(.8, .46), (.001, .46)], mat('#a8dbe0', '#74b4c2', 1, .05, ao=0), 30)
        grupo(i, (s * 1.35, 0, 0))

def sofa():
    m = M()
    for x in (-4, 4):
        for y in (-1.5, 1.6): pata_torneada(x, y, 0, .75, .22, m.oscz)
    c = caja((0, .1, 1.05), (9.2, 3.9, .8), m.tela, bisel=.25, seg=4)
    for x in (-2.75, 0, 2.75): o = caja((x, -.25, 1.85), (2.68, 3.1, .95), m.tela, (0, 0, R(-1, 1)), .34, 5); ruido(o, .06, 1, x); o = caja((x, 1.35, 3.1), (2.6, 1.1, 2.2), m.tela, (-9, 0, R(-1, 1)), .4, 5); ruido(o, .07, 1, x + 5); [esfera((x + q * .6, .83, 3.2 + w * .45), .08, m.lat, 8) for q in (-1, 1) for w in (-1, 1)]
    tubo([(-4.3, 1.9, 1.4), (-4.2, 2, 3.7), (-2, 2.05, 4.35), (0, 2.05, 4.55), (2, 2.05, 4.35), (4.2, 2, 3.7), (4.3, 1.9, 1.4)], .3, m.osc, 10, 60)
    for s in (-1, 1): tubo([(s * 4.55, -1.8, 2.75), (s * 4.55, 1.8, 2.85)], .62, m.tela, 20, 10); caja((s * 4.55, 0, 1.75), (.95, 3.6, 1.7), m.tela, bisel=.2, seg=4); torno([(.62, 0), (.55, .1), (.001, .12)], m.osc, 24); mover(PIEZAS[-1], (s * 4.55, -1.8, 2.75), (90, 0, 0))
    o = caja((-2.9, -.7, 2.75), (1.6, .55, 1.6), m.cor, (-28, 12, 12), .26, 5); 
    n = 26; V = [(2.1 + 1.7 * i / 9, -1.95 - .05 * math.sin(i * 2) if j < 9 else (-1.95 + (j - 9) * .27 if j < 20 else .75), (1.2 + j * .14 if j < 9 else (2.42 + .04 * math.sin(i + j) if j < 20 else 2.42 + (j - 20) * .33))) for j in range(n) for i in range(10)]; v = malla(V, [(j * 10 + i, j * 10 + i + 1, j * 10 + i + 11, j * 10 + i + 10) for j in range(n - 1) for i in range(9)], m.cre); modif(v, 'SOLIDIFY', thickness=.1); [tubo([(2.1 + 1.7 * k / 13, -1.95, 1.2), (2.1 + 1.7 * k / 13 + R(-.05, .05), -2, .8)], [.05, .03], m.cor, 5) for k in range(14)]

def litera():
    m = M()
    for x in (-4, 4):
        for y in (-2, 2): pata_torneada(x, y, 0, 8.6, .32, m.oscz); esfera((x, y, 8.8), .34, m.oscz, 14)
    for z, col in ((1.7, m.ver), (6, m.cor)):
        for y in (-2, 2): caja((0, y, z), (7.8, .25, .7), m.osc, bisel=.08)
        for x in (-4, 4): caja((x, 0, z), (.25, 3.8, .7), m.osc); [caja((x, y, z + 1.1), (.16, .28, 1.6), m.oscz) for y in (-1.2, -.4, .4, 1.2)]; tubo([(x, -2, z + 1.8), (x, 0, z + 2.25), (x, 2, z + 1.8)], .17, m.osc, 8, 14)
        o = caja((0, 0, z + .55), (7.5, 3.6, .8), m.cre, bisel=.3, seg=4); o = caja((2.9, 0, z + 1.15), (1.5, 2.8, .6), m.cre, (0, -6, 2), .28, 5); ruido(o, .07, 1.3)
        n = 22; V = [(-3.85 + 5.4 * i / 23 + .08 * math.sin(j), -2.12 + 4.24 * j / (n - 1), z + 1.02 + .07 * math.sin(i * .9 + j * .5) + .05 * math.sin(j * 1.7) - (.75 * (1 - min(j, n - 1 - j) / 2) if min(j, n - 1 - j) < 2 else 0)) for j in range(n) for i in range(24)]; q = malla(V, [(j * 24 + i, j * 24 + i + 1, j * 24 + i + 25, j * 24 + i + 24) for j in range(n - 1) for i in range(23)], col); modif(q, 'SOLIDIFY', thickness=.12); tubo([(1.5, -2.1, z + .6), (1.5, -1.8, z + 1.15), (1.55, 0, z + 1.2), (1.5, 1.8, z + 1.15), (1.5, 2.1, z + .6)], .17, m.cre, 8, 30)
    for y in (-1, .1): tubo([(-3.2 + y, -2.75, 0), (-3.2 + y, -2.2, 6.9)], .13, m.oscz, 8)
    for k in range(6): z = .9 + k * 1.05; tubo([(-4.2, -2.75 + z * .08, z), (-3.1, -2.75 + z * .08, z)], .1, m.madx, 8)
    cuerda([(-2.5, 2.1, 5.4), (0, 2.2, 4.4), (2.5, 2.1, 5.4)], .09, m.cue, 60, 20)
    for k in range(5): t = (k + 1) / 6; x = -2.5 + 5 * t; z = 5.4 - 4 * t * (1 - t); malla([(x - .3, 2.1, z), (x + .3, 2.1, z), (x, 2.1, z - .65)], [(0, 1, 2)], (m.cor, m.ver, m.cre)[k % 3], False); modif(PIEZAS[-1], 'SOLIDIFY', thickness=.04)

def despensa():
    m = M(); caja((0, 1.3, 4), (6, .2, 7.6), m.osc); [caja((s * 2.95, 0, 4), (.3, 2.8, 7.8), m.oscz) for s in (-1, 1)]; caja((0, 0, .3), (6.4, 3, .6), m.osc, bisel=.12)
    tubo([(-3.1, -.9, 7.9), (-1.6, -.95, 8.15), (0, -.95, 8.7), (1.6, -.95, 8.15), (3.1, -.9, 7.9)], .22, m.osc, 9, 40); caja((0, .1, 7.9), (6.4, 2.9, .3), m.osc, bisel=.1); esfera((0, -.98, 8.45), (.4, .15, .3), m.lat, 14)
    for z in (1.9, 3.7, 5.6): caja((0, 0, z), (5.7, 2.6, .18), m.madx, bisel=.05); [caja((x, -1.32, z - .05), (.7, .05, .35), m.cre, (0, 0, 0), .02) for x in (-1.8, 0, 1.8)]
    cols = [mat(c, d, 2, .3) for c, d in (('#d9903a', '#8f5520'), ('#a83a3a', '#6a1f28'), ('#6d8f45', '#3d5a2c'), ('#e0c27a', '#a5843f'))]
    for f, z in enumerate((1.99, 3.79, 5.69)):
        x = -2.5
        while x < 2.4:
            t = random.randrange(4); r = R(.3, .42); y = R(-.6, .2); i = len(PIEZAS); c = random.choice(cols)
            if t < 2: h = R(.7, 1.05); torno([(r * .9, 0), (r, .08), (r, h * .8), (r * .75, h * .95), (r * .75, h)], c, 18); torno([(r * .82, h), (r * .85, h + .14), (.001, h + .16)], m.lat, 18)
            elif t == 2: torno([(r, 0), (r * 1.05, .04), (r * .98, .1), (r * .98, .8), (r * 1.05, .86), (r, .9), (.001, .88)], m.hie, 18); torno([(r + .005, .2), (r + .015, .22), (r + .015, .68), (r + .005, .7)], c, 18)
            else: h = R(1, 1.3); torno([(r * .8, 0), (r * .85, .1), (r * .85, h * .55), (r * .3, h * .8), (r * .28, h), (.001, h)], mat('#4f7a68', '#2b4d44', 2, .15), 16); torno([(r * .24, h), (r * .24, h + .15), (.001, h + .15)], m.cue, 10)
            grupo(i, (x + r, y, z)); x += r * 2 + R(.06, .25)
    o = masa([((-1.5, -.2, 1.2), (.75, .6, .65)), ((-1.45, -.2, 1.75), (.3, .28, .3))], m.cue, .08, 4, .03, 3, 1200); tubo([(-1.7, -.2, 1.62), (-1.45, -.5, 1.6), (-1.2, -.2, 1.62)], .05, m.cor, 6, 12); o = masa([((1.4, -.1, 1.1), (.9, .7, .5))], m.cre, .08, 4, .03, 3, 900); [esfera((.4 + q * .3, -.6, .8), .24, m.cor, 12) for q in range(2)]

def radio_():
    m = M(); caja((0, 0, 1.35), (4, 2, 2.6), m.madx, bisel=.3, seg=5); caja((0, -.98, 1.35), (3.5, .12, 2.15), m.osc, bisel=.05)
    torno([(.78, 0), (.88, .03), (.88, .12), (.78, .15)], m.lat, 36, cerrado=True); mover(PIEZAS[-1], (-.85, -1.03, 1.55), (90, 0, 0)); [caja((-.85, -1.08, 1.55 + z), (2 * math.sqrt(max(.01, .78 ** 2 - z * z)), .06, .07), m.lat, bisel=0) for z in np.linspace(-.65, .65, 8)]
    torno([(.62, 0), (.7, .03), (.66, .1), (.6, .03)], m.lat, 30, cerrado=True); mover(PIEZAS[-1], (.9, -1.03, 1.75), (90, 0, 0)); torno([(.6, 0), (.001, .01)], m.ambar, 24); mover(PIEZAS[-1], (.9, -1.05, 1.75), (90, 0, 0)); caja((1.05, -1.1, 1.9), (.5, .03, .05), m.neg, (0, -45, 0), 0)
    for x in (.35, .9, 1.45): torno([(.2, 0), (.22, .05), (.17, .22), (.001, .24)], m.neg, 16, lambda a, z, r: (r * (1 + .06 * (math.sin(a * 8) > 0)), z)); mover(PIEZAS[-1], (x, -1.04, .72), (90, 0, 0))
    for s in (-1, 1): caja((s * 1.6, 0, .05), (.4, 1.6, .16), m.hie)
    tubo([(1.7, .7, 2.6), (1.75, .75, 5.2)], [.05, .02], m.hie, 6); esfera((1.75, .75, 5.25), .08, m.lat, 8); i = len(PIEZAS); torno([(.75, 0), (.8, .1), (.3, .22), (.12, .3), (.1, 1.3), (.001, 1.3)], m.lat, 24); torno([(.42, -.3), (.46, 0), (.4, .3), (.001, .34)], m.hie, 24); mover(PIEZAS[-1], (0, -.1, 1.5), (90, 0, 0)); grupo(i, (3.2, -.4, 0)); caja((-3.2, -.3, .1), (1.6, 1.1, .2), m.osc); caja((-3.2, -.3, .4), (1.2, .16, .08), m.lat); tubo([(-3.8, -.3, .25), (-3.8, -.3, .42)], .08, m.lat, 8); torno([(.22, 0), (.18, .1), (.001, .12)], m.neg, 16); mover(PIEZAS[-1], (-2.65, -.3, .44))

def generador():
    m = M(); [caja((0, s * 1.3, .25), (6.2, .4, .5), m.hie) for s in (-1, 1)]
    for x in (-1, 1): caja((x * 2.4, 0, .5), (.4, 3, .3), m.hie)
    tubo([(-2.9, 0, 1.9), (-2.75, 0, 1.9), (.1, 0, 1.9), (.25, 0, 1.9)], [1.05, 1.3, 1.3, 1.05], m.cor, 36, 14)
    for k in range(9): x = -2.4 + k * .3; i = len(PIEZAS); torno([(1.28, 0), (1.44, .03), (1.44, .1), (1.28, .13)], m.cor, 36); grupo(i, (x, 0, 1.9), (0, 90, 0))
    caja((1.6, 0, 1.6), (2.3, 2, 2), m.ver, bisel=.18, seg=3); [caja((1.6, 0, 2.75 + k * .2), (1.7, 1.7, .1), m.hie, bisel=.03) for k in range(6)]; torno([(.5, 0), (.5, .6), (.3, .75), (.001, .75)], m.lat, 18); mover(PIEZAS[-1], (1.6, 0, 3.85))
    i = len(PIEZAS); torno([(1.15, 0), (1.35, 0), (1.35, .35), (1.15, .35)], m.hie, 40, cerrado=True); [tubo([(0, 0, .18), (math.cos(TAU * k / 5) * 1.2, math.sin(TAU * k / 5) * 1.2, .18)], .11, m.hie, 7) for k in range(5)]; torno([(.3, 0), (.3, .5), (.001, .52)], m.lat, 16); grupo(i, (2.95, 0, 1.75), (0, 90, 0))
    tubo([(1.2, .6, 3.2), (.6, 1.5, 3.4), (.2, 1.7, 4.4), (.2, 1.7, 5.4)], .2, m.oxi, 10, 24); i = len(PIEZAS); tubo([(-1.1, 0, 0), (1.1, 0, 0)], .62, m.cre, 24, 6); [torno([(.62, 0), (.66, .04), (.62, .08)], m.lat, 24) and mover(PIEZAS[-1], (x, 0, 0), (0, 90, 0)) for x in (-.7, .6)]; torno([(.2, 0), (.2, .2), (.001, .22)], m.lat, 12); mover(PIEZAS[-1], (.3, 0, .6)); grupo(i, (-1.4, 0, 4.1)); [tubo([(x, 0, 3), (x, 0, 3.6)], .12, m.hie, 7) for x in (-2, -.8)]
    caja((-1.3, -1.5, 2.1), (1.5, .3, 1.2), m.hie, bisel=.08); [(torno([(.22, 0), (.26, .06), (.22, .1), (.001, .06)], m.cre, 18), mover(PIEZAS[-1], (x, -1.66, 2.3), (90, 0, 0))) for x in (-1.65, -1)]; esfera((-1.3, -1.7, 1.8), .1, m.ambar, 10)
    tubo([(-2.9, -.9, 1.3), (-3.5, -1.4, .6), (-3.2, -2, .12), (-1.5, -2.3, .1), (.5, -2, .1)], .08, m.neg, 7, 40)

def campana():
    m = M()
    for s in (-1, 1): o = tubo([(s * 3.4, 0, 0), (s * 3.1, 0, 4), (s * 3, 0, 9)], [.5, .42, .38], m.oscz, 9, 14); ruido(o, .06, 1); tubo([(s * 3, 0, 6.6), (s * 2.3, 0, 7.7), (s * 1.3, 0, 8.6)], .22, m.oscz, 8, 10); [masa([((s * 3.4 + R(-.6, .6), R(-.6, .6), .15), (R(.4, .7), R(.4, .6), R(.25, .45)))], m.pie, .1, 2, .08, 1.5, 300) for _ in range(5)]
    caja((0, 0, 8.9), (7.6, .75, .7), m.osc, bisel=.14); 
    for s in (-1, 1): caja((s * 2.2, 0, 10.0), (5, 2.6, .16), m.piz, (0, s * 22, 0), .04); [caja((s * (.45 + q * .72), y * .62 - .95, 10.72 - q * .29), (.8, .58, .12), random.choice((m.piz, m.piz2)), (0, s * 22 + s * 5, R(-3, 3)), .03, 1) for q in range(6) for y in range(4)]
    torno([(.001, 2.75), (.45, 2.72), (.8, 2.5), (.98, 2), (1.05, 1.2), (1.3, .55), (1.75, .1), (1.72, 0), (1.5, .02), (1.1, .6), (.9, 1.3), (.8, 2), (.001, 2.4)], m.lat, 48); mover(PIEZAS[-1], (0, 0, 5.3)); [torno([(r, z), (r + .07, z + .05), (r, z + .1)], m.lat, 48) and mover(PIEZAS[-1], (0, 0, 5.3)) for r, z in ((1.03, 1.3), (1.44, .4), (.93, 2.1))]
    esfera((0, 0, 5.3), .32, m.hie, 14); tubo([(0, 0, 7.6), (0, 0, 5.3)], .08, m.hie, 7); torno([(.25, -.1), (.42, 0), (.25, .1)], m.hie, 18); mover(PIEZAS[-1], (0, 0, 8.25), (90, 0, 0)); cuerda([(0, 0, 5.1), (.1, -.1, 4), (0, -.1, 2.9)], .11, m.cue, 40, 10); esfera((0, -.1, 2.8), .22, m.cue, 10)
    i = len(PIEZAS); caja((0, 0, 0), (2.6, .15, .8), m.madx, bisel=.05); grupo(i, (3.05, -.5, 4.9), (0, 4, 0), .8)

def ancla_vieja():
    m = M(); tubo([(0, 0, 0), (0, 0, 8)], [.62, .42], m.oxi, 8, 24); torno([(.6, 0), (.9, 0), (.9, .32), (.6, .32)], m.oxi, 26, cerrado=True); mover(PIEZAS[-1], (0, .16, 8.7), (90, 0, 0)); o = tubo([(-3, 0, 7.1), (0, 0, 7.2), (3, 0, 7.1)], [.24, .42, .24], m.madx, 9, 20); [esfera((s * 3, 0, 7.1), .4, m.oxi, 12) for s in (-1, 1)]; [torno([(.4, 0), (.5, .05), (.5, .25), (.4, .3)], m.oxi, 18) and mover(PIEZAS[-1], (s * .9, 0, 7.18), (0, 90, 0)) for s in (-1, 1)]
    for s in (-1, 1): tubo([(0, 0, -.1), (s * 1.7, 0, .15), (s * 3, 0, 1.3), (s * 3.6, 0, 2.7)], [.66, .58, .44, .16], m.oxi, 10, 26); malla([(s * 2.6, -.85, 1.9), (s * 2.6, .85, 1.9), (s * 3.95, 0, 3.5), (s * 2.1, 0, 2.5)], [(0, 1, 2), (0, 2, 3), (1, 3, 2), (0, 3, 1)], m.oxi, False)
    for o in PIEZAS: ruido(o, .07, 1.8)
    for o in PIEZAS: mover(o, (0, 0, -.6), (0, 14, 0))
    percebes([((R(-.2, .3) + z * .25, -.5, z), (R(-.4, .4), -1, .1)) for z in [R(.4, 6) for _ in range(22)]], m.cre, m.neg, (.1, .26)); algas((1.7, 0, 6.4), 9, 2.6, mat('#5f7d45', '#2f4a30', 3), 1.8)
    masa([((R(-2.8, 2.8), R(-1.2, 1.2), .05), (R(.6, 1.2), R(.5, 1), R(.3, .6))) for _ in range(9)], m.pie, .14, 3, .12, 1.2, 2500); cuerda([(1.9, -.4, 7.6), (1.2, -.9, 5), (-1.2, -1.4, 2), (-2.8, -1.9, .35), (-3.6, -.8, .2)], .16, m.cue, 90, 20)
    for k in range(40): a = R(0, TAU); r = R(1.4, 4); x, y = math.cos(a) * r, math.sin(a) * r * .5; tubo([(x, y, 0), (x + R(-.1, .1), y, .5), (x + R(-.4, .4), y + R(-.2, .2), R(.7, 1.2))], [.05, .04, .006], mat('#7f9a55', '#4a6638', 4), 4, 5)

def bomba():
    m = M(); torno([(1.1, 0), (1.15, .15), (.7, .3), (.45, .5), (.42, 2.8), (.55, 2.95), (.62, 3.1), (.62, 4.2), (.7, 4.3), (.5, 4.6), (.2, 4.75), (.16, 5.1), (.001, 5.15)], m.ver, 30); [torno([(q, z), (q + .08, z + .05), (q, z + .12)], m.lat, 26) for q, z in ((.62, 3.3), (.62, 4), (.44, 1.6))]
    tubo([(0, -.5, 3.6), (0, -1.2, 3.75), (0, -1.6, 3.5), (0, -1.65, 3)], [.26, .24, .24, .3], m.ver, 14, 18); tubo([(0, -.1, 4.95), (0, 1.1, 5.35), (0, 2, 4.7), (0, 2.5, 3.4), (0, 2.7, 2.6)], [.1, .13, .12, .11, .17], m.hie, 10, 30); tubo([(0, .45, 4.3), (0, .7, 5.15)], .1, m.hie, 7)
    for k in range(14): a = TAU * k / 14; i = len(PIEZAS); caja((0, 0, .75), (.62, .14, 1.5 + R(-.05, .05)), m.mad, bisel=.04, seg=1); grupo(i, (math.sin(a) * 1.4, -2.2 - math.cos(a) * 1.4, 0), (0, 0, math.degrees(a)))
    [torno([(1.46, z), (1.52, z + .03), (1.52, z + .17), (1.46, z + .2)], m.hie, 40) and mover(PIEZAS[-1], (0, -2.2, 0)) for z in (.35, 1.05)]; torno([(1.38, 1.2), (.001, 1.2)], mat('#a8dbe0', '#74b4c2', 1, .05, ao=0), 30); mover(PIEZAS[-1], (0, -2.2, 0))
    masa([((math.cos(a) * 2.1, math.sin(a) * 1.3, .05), (R(.4, .7), R(.4, .6), R(.2, .35))) for a in np.linspace(0, TAU, 9)], m.pie, .1, 3, .06, 1.5, 1500)

def barca():
    m = M(); n = 25; tr = 9; S = []
    for k in range(n):
        t = k / (n - 1); y = 6.5 - 13 * t; w = 2.55 * (1 - max(0, (t - .45) / .55) ** 2.6) * (.78 + .22 * min(1, t * 4)); b = .3 + 1.5 * max(0, (t - .72) / .28) ** 2; h = 2.3 + .9 * t ** 3 + .25 * (1 - t) ** 3
        S.append([(w * math.sin(a) ** .7 if a > 0 else 0, y - (.5 * t ** 4 * math.sin(a)), b + (h - b) * (1 - math.cos(a))) for a in np.linspace(0, math.pi / 2, tr)])
    for s in (-1, 1): V = [(s * x, y, z) for q in S for x, y, z in q]; o = malla(V, [(k * tr + j, k * tr + j + 1, (k + 1) * tr + j + 1, (k + 1) * tr + j) for k in range(n - 1) for j in range(tr - 1)], m.ver); modif(o, 'SOLIDIFY', thickness=.16, offset=0); [tubo([(s * (q[j][0] + .05), q[j][1], q[j][2]) for q in S], .05, m.verz, 5) for j in (3, 5, 6)]; tubo([(s * q[-1][0], q[-1][1], q[-1][2]) for q in S], .16, m.madx, 8)
    malla([(-x, y, z) for x, y, z in S[0]] + [(x, y, z) for x, y, z in S[0][::-1]], [tuple(range(tr * 2))], m.mad, False); modif(PIEZAS[-1], 'SOLIDIFY', thickness=.18)
    for y in (4, .6, -2.8): caja((0, y, 1.75), (4.7 if y > -2 else 4.1, 1.1, .2), m.madx, bisel=.06)
    for y in np.linspace(5.6, -4.4, 12): tubo([(-2, y, 1.5), (-1.3, y, .72), (0, y, .5), (1.3, y, .72), (2, y, 1.5)], .1, m.oscz, 6, 14)
    for s in (-1, 1): tubo([(s * 1.1, 5.4, 2.15), (s * 1.6, -4, 2.35)], .11, m.madx, 8); caja((s * 1.66, -5, 2.38), (.75, 2.2, .1), m.madx, (0, 0, -s * 3), .05); tubo([(s * 2.45, .2, 2.3), (s * 2.5, .1, 2.8)], .07, m.lat, 6)
    cuerda([(0, -5.6, 2.8), (.5, -4.6, 1.6), (-.6, -4, 1.4), (.5, -3.6, 1.4), (0, -4.2, 1.55)], .12, m.cue, 60, 14); i = len(PIEZAS); torno([(.5, 0), (.55, .08), (.42, .3), (.42, 1), (.55, 1.1), (.3, 1.5), (.1, 1.6)], m.lat, 18); torno([(.36, .35), (.38, .65), (.36, .95)], m.ambar, 18); tubo([(-.45, 0, 1.1), (0, 0, 2.1), (.45, 0, 1.1)], .04, m.hie, 6, 16); grupo(i, (.4, 4, 1.85))

def caja_muelle():
    m = M()
    for q, rot in (((0, -1.6, 1.7), 0), ((0, 1.6, 1.7), 180), ((-1.6, 0, 1.7), -90), ((1.6, 0, 1.7), 90)): i = len(PIEZAS); tablas(3.2, 3.2, m.madx, 5, .14, .05, False); [caja((s * 1.42, -.13, 0), (.42, .14, 3.3), m.oscz, bisel=.04) for s in (-1, 1)]; caja((0, -.12, 0), (.36, .1, 3.9), m.oscz, (0, 42, 0), .03); [esfera((s * 1.42, -.22, z), .06, m.hie, 8) for s in (-1, 1) for z in (-1.3, 0, 1.3)]; grupo(i, q, (0, 0, rot))
    i = len(PIEZAS); tablas(3.4, 3.4, m.mad, 5, .16, .05); grupo(i, (0, 0, 3.4), (90, 0, 0)); cuerda([(-1.8, 0, .2), (-1.8, 0, 3.2), (-1.5, 0, 3.6), (1.5, 0, 3.6), (1.8, 0, 3.2), (1.8, 0, .2)], .13, m.cue, 90, 24); cuerda([(0, .1, 3.6), (-.7, -.5, 3.85), (-.3, -.9, 3.7), (.2, -.1, 3.75), (.7, -.7, 3.85), (.4, .4, 3.65)], .11, m.cue, 60, 14)
    i = len(PIEZAS); caja((0, 0, 0), (1.3, .05, .9), m.cre, bisel=.02); masa([((0, -.05, -.12), (.2, .05, .17))], m.cor, .03, 2, caras=300); [esfera((x, -.05, z), (.08, .04, .1), m.cor, 8) for x, z in ((-.24, .1), (-.09, .24), (.09, .24), (.24, .1))]; grupo(i, (.35, -1.86, 2.0), (0, -7, 0))

def baul():
    m = M(); 
    for q, w, rot in (((0, -1.15, .8), 3.4, 0), ((0, 1.15, .8), 3.4, 180), ((-1.65, 0, .8), 2.3, -90), ((1.65, 0, .8), 2.3, 90)): i = len(PIEZAS); tablas(w, 1.5, m.cor, 3, .14, .04, False); grupo(i, q, (0, 0, rot))
    i = len(PIEZAS)
    for k in range(7): a = math.pi * (k + .5) / 7; caja((0, -math.cos(a) * 1.15, math.sin(a) * .75), (3.4, .6, .14), m.cor, (math.degrees(math.atan2(math.cos(a) * .75, math.sin(a) * 1.15)), 0, 0), .04, 1)
    [tubo([(x, -math.cos(a) * 1.24, math.sin(a) * .84) for a in np.linspace(0, math.pi, 16)], .1, m.lat, 6, plano=.5) for x in (-1.35, 1.35)]; grupo(i, (0, 1.15, 1.6), (0, 0, 0)); grupo(i, (0, 0, 0)); 
    for o in PIEZAS[i:]: mover(o, (0, -1.15 - 1.15, -1.6)); mover(o, rot=(-58, 0, 0)); mover(o, (0, 1.15, 1.6))
    [caja((x, -1.27, .8), (.22, .08, 1.6), m.lat, bisel=.03) for x in (-1.35, 1.35)]; caja((0, -1.27, 1.25), (.6, .12, .6), m.lat, bisel=.08); caja((0, 0, .12), (3.7, 2.6, .24), m.osc)
    pe = mat('#e8d25a', '#b0982f', 4); esfera((-.8, -.2, 1.65), .55, pe, 20); tubo([(-.8 + .56 * math.cos(a), -.2 + .56 * math.sin(a), 1.65 + .16 * math.sin(2 * a)) for a in np.linspace(0, TAU, 30)], .035, m.cre, 5); i = len(PIEZAS); tubo([(-.7, 0, 0), (.7, 0, 0)], .16, m.cre, 10); [esfera((s * .75, q * .16, 0), .24, m.cre, 12) for s in (-1, 1) for q in (-1, 1)]; grupo(i, (.55, .1, 1.75), (0, -35, 20)); cuerda([(.2, -.5, 1.5), (.9, -.7, 1.8), (1.3, -1.1, 1.75), (1.5, -1.5, 1.1), (1.45, -1.6, .5)], .15, m.tela, 50, 8); torno([(.42, 0), (.55, .1), (.42, .2), (.36, .1)], m.ver, 24, cerrado=True); mover(PIEZAS[-1], (.2, .5, 1.6), (50, 20, 0))

def lente():
    """Lampara del faro: lente de anillos de cristal sobre maquinaria de laton."""
    m = M(); vi = mat('#cfeae2', brillo=1.6); torno([(2.4, 0), (2.5, .15), (2.2, .4), (1.5, .6), (1.3, 1.2), (1.5, 1.6), (2.3, 1.8), (2.4, 2), (2.2, 2.1)], m.lat, 48)
    [esfera((math.cos(TAU * k / 16) * 2.38, math.sin(TAU * k / 16) * 2.38, .1), .11, m.hie, 8) for k in range(16)]
    P = []
    for k in range(13): z = 2.2 + k * .33; c = abs(k - 6); r = 1.95 - .012 * c * c; P += [(r - .22, z), (r + (.2 if c > 1 else .28), z + (.06 if k > 6 else .26 if k < 6 else .16)), (r - .16, z + .32)]
    torno(P + [(1.2, 6.52), (1.2, 2.2)], vi, 40, cerrado=True); torno([(.75, 2.4), (1, 3), (1, 5.6), (.7, 6.3)], vi, 24)
    for k in range(8): a = TAU * (k + .5) / 8; x, y = math.cos(a), math.sin(a); tubo([(x * 2.2, y * 2.2, 2), (x * 2.28, y * 2.28, 4.3), (x * 2.15, y * 2.15, 6.6)], .1, m.lat, 7, 12)
    torno([(2.3, 6.5), (2.4, 6.6), (2.3, 6.8), (1.4, 7.2), (.5, 7.5), (.4, 7.9), (.6, 8), (.3, 8.3), (.001, 8.35)], m.lat, 48)
    for s in (-1, 1): torno([(1.5, 0), (1.65, .06), (1.5, .12), (1.38, .06)], m.lat, 40, cerrado=True); mover(PIEZAS[-1], (0, s * 1.98 + .06, 4.3), (90, 0, 0)); [torno([(q, 0), (q + .12, .12), (q + .16, 0)], vi, 36) and mover(PIEZAS[-1], (0, s * 2.05, 4.3), (-90 * s, 0, 0)) for q in (.25, .55, .85, 1.12)]; esfera((0, s * 2.08, 4.3), (.3, .16, .3), vi, 16)

def mecanismo():
    m = M(); caja((0, 0, .2), (3, 2.6, .4), m.pie, bisel=.08)
    for s in (-1, 1): tubo([(s * 1.1, 0, .3), (s * 1.0, 0, 2), (s * .85, 0, 4.2)], [.32, .22, .26], m.hie, 9, 12); tubo([(s * 1.05, -.95, .35), (s * 1.0, -.3, 1.6), (s * .97, 0, 2.6)], .14, m.hie, 7, 10)
    def engranaje(r, n, g, mt, loc, rot=(0, 90, 0)):
        i = len(PIEZAS); torno([(r * .78, 0), (r, 0), (r, g), (r * .78, g)], mt, n * 2, cerrado=True); [caja((math.cos(TAU * k / n) * (r + .06), math.sin(TAU * k / n) * (r + .06), g / 2), (.2, TAU * r / n * .5, g), mt, (0, 0, 360 * k / n), .03, 1) for k in range(n)]; [tubo([(0, 0, g / 2), (math.cos(TAU * k / 5) * r * .85, math.sin(TAU * k / 5) * r * .85, g / 2)], .08, mt, 6) for k in range(5)]; torno([(.24, -.08), (.24, g + .08), (.001, g + .1)], mt, 14); grupo(i, loc, rot)
    engranaje(1.25, 26, .2, m.lat, (-.35, 0, 3.6)); engranaje(.6, 13, .2, m.hie, (-.35, -.6, 1.95)); engranaje(.85, 18, .16, m.lat, (.3, .35, 2.2)); tubo([(-1, 0, 2.95), (1, 0, 2.95)], .45, m.madx, 20); cuerda([(-.75 + t * 1.5, math.cos(t * 60) * .52, 2.95 + math.sin(t * 60) * .52) for t in np.linspace(0, 1, 70)], .09, m.cue, 200, 50); tubo([(.5, .5, 2.95), (.5, .6, 1.4), (.5, .6, .9)], .07, m.cue, 6); torno([(.36, 0), (.4, .06), (.4, .7), (.15, .85), (.001, .86)], m.hie, 18); mover(PIEZAS[-1], (.5, .6, .42))
    i = len(PIEZAS); tubo([(0, 0, 0), (.45, 0, 0)], .15, m.hie, 10); tubo([(.45, 0, 0), (.5, -.7, .75), (.5, -1.05, 1.3)], [.14, .1, .13], m.lat, 9, 10); tubo([(.5, -1.05, 1.3), (1.3, -1.05, 1.3)], [.13, .19], m.oscz, 12, 8); grupo(i, (1.0, 0, 3.0)); torno([(.6, 0), (.66, .06), (.6, .16), (.54, .05), (.001, .05)], m.lat, 26); mover(PIEZAS[-1], (0, -.42, 4.5), (75, 0, 0)); torno([(.54, .06), (.001, .06)], m.cre, 24); mover(PIEZAS[-1], (0, -.42, 4.5), (75, 0, 0)); caja((0, 0, 4.25), (2, .5, .22), m.hie)

def farola():
    m = M(); torno([(.6, 0), (.65, .2), (.4, .4), (.28, .7), (.22, 1), (.17, 4), (.15, 7), (.24, 7.1), (.14, 7.3)], m.hie, 18, lambda a, z, r: (r * (1 + .05 * math.cos(a * 8)), z)); [torno([(r, z), (r + .08, z + .06), (r, z + .12)], m.lat, 18) for r, z in ((.24, 1.1), (.17, 4.5))]
    tubo([(0, 0, 7.2), (0, 0, 8.6), (0, -.7, 9.2), (0, -1.5, 9), (0, -1.6, 8.5)], .1, m.hie, 8, 30); tubo([(0, 0, 7.7), (0, -.5, 8.2), (0, -.9, 8.05), (0, -.75, 7.7), (0, -.5, 7.85)], .05, m.hie, 6, 24)
    i = len(PIEZAS); torno([(.2, .9), (.75, .55), (.78, .48), (.5, .5)], m.ver, 24); torno([(.4, .48), (.48, .1), (.42, -.3), (.001, -.42)], m.ambar, 20); [tubo([(math.cos(a) * .52, math.sin(a) * .52, .5), (math.cos(a) * .58, math.sin(a) * .58, .05), (math.cos(a) * .3, math.sin(a) * .3, -.5)], .035, m.hie, 5, 10) for a in np.linspace(0, TAU, 7)[:-1]]; torno([(.56, .05), (.6, .08), (.56, .11)], m.hie, 24); esfera((0, 0, -.52), .1, m.lat, 8); grupo(i, (0, -1.6, 7.7))

def ventana(x, y, z, rot, m, w=5, h=4.2, contra=True, vidrio=True):
    i = len(PIEZAS); caja((0, 0, -h / 2 - .2), (w + 1.2, 1.7, .4), m.pieb, bisel=.1); [caja((s * (w / 2 + .05), 0, 0), (.42, 1.25, h + .2), m.oscz, bisel=.06) for s in (-1, 1)]; caja((0, 0, h / 2 + .12), (w + .9, 1.3, .5), m.osc, bisel=.08); caja((0, -.1, 0), (.2, .25, h), m.oscz); caja((0, -.1, .35), (w, .25, .2), m.osc); vidrio and caja((0, .05, 0), (w, .08, h), m.vid, bisel=0)
    for k in range(7): a0 = math.radians(28 + k * 18); i2 = len(PIEZAS); caja((0, 0, 0), (.95, 1.35, .8), m.pieb, bisel=.1); grupo(i2, ((k - 3) * .92, 0, h / 2 + .78 + .28 * math.cos((k - 3) / 3 * 1.3)), (0, (k - 3) * 5, 0))
    if contra:
        for s in (-1, 1): i2 = len(PIEZAS); tablas(2.3, h, m.verz, 4, .14); [caja((0, -.12, q), (2.2, .1, .35), m.ver, bisel=.03) for q in (-1.3, 1.3)]; [caja((-s * .7, -.2, q), (1.0, .06, .14), m.hie, bisel=.02) for q in (-1.3, 1.3)]; grupo(i2, (s * (w / 2 + 1.45), -.68, 0), (0, 0, s * 5))
        i2 = len(PIEZAS); caja((0, 0, 0), (w - .4, .9, .7), m.madx, bisel=.06); fl = [m.cor, m.cre, mat('#e2b84a', '#b58a2c', 4)]
        for k in range(26): X = R(-w / 2 + .4, w / 2 - .4); Y = R(-.35, .3); H = R(.4, .85); tubo([(X, Y, .2), (X + R(-.1, .1), Y, H)], .035, mat('#5f8a4a', '#345a30', 3), 4); esfera((X, Y, H + .08), (.17, .17, .12), random.choice(fl), 8)
        grupo(i2, (0, -1.2, -h / 2 + .1))
    grupo(i, (x, y, z), (0, 0, rot))

def muros():
    """Fachada: encalado, sillares, zocalo de piedra, entramado, ventanas y puerta."""
    m = M(); b, H = .6, 12
    def seg(ax, fx, a, c, z0, z1):
        if c - a < .05 or z1 - z0 < .05: return
        caja(((a + c) / 2, fx, (z0 + z1) / 2) if ax == 'x' else (fx, (a + c) / 2, (z0 + z1) / 2), (c - a, 1, z1 - z0) if ax == 'x' else (1, c - a, z1 - z0), m.cal, bisel=0)
    def muro(ax, fx, a, c, hu):
        q = a
        for h0, h1, lo, hi in hu: seg(ax, fx, q, h0, b, b + H); seg(ax, fx, h0, h1, b, b + lo); seg(ax, fx, h0, h1, b + hi, b + H); q = h1
        seg(ax, fx, q, c, b, b + H)
    muro('x', -16, -24.5, 24.5, [(-20, -15, 3.6, 7.8), (-12, -7, 0, 8.4), (10, 15, 3.6, 7.8)]); muro('x', 16, -24.5, 24.5, [(-18, -13, 3.6, 7.8), (10, 15, 3.6, 7.8)]); muro('y', 24, -15.5, 15.5, [(-10, -6, 0, 8.4), (4, 9, 3.6, 7.8)]); muro('y', -24, -15.5, 15.5, [(-3, 3, 0, 8.4)])
    for s in (-1, 1):  # hastiales
        P = [(s * 24, -16.3, 12.6), (s * 24, 16.3, 12.6), (s * 24, 0, 22)]; V = [(x + q * .5, y, z) for q in (-1, 1) for x, y, z in P]; malla(V, [(0, 1, 2), (5, 4, 3), (0, 3, 4, 1), (1, 4, 5, 2), (2, 5, 3, 0)], m.cal, False)
        [caja((s * 24.55, y, 12.6 + (16.3 - abs(y)) * .288), (.25, .55, (16.3 - abs(y)) * .576), m.oscz) for y in (-10, -5, 5, 10)]; caja((s * 24.6, 0, 12.6), (.35, 32.4, .7), m.oscz); torno([(1.3, 0), (1.75, 0), (1.75, .5), (1.3, .5)], m.pieb, 24, cerrado=True); mover(PIEZAS[-1], (s * 24.35, 0, 16.6), (0, s * 90, 0)); torno([(1.35, .1), (.001, .1)], m.vid, 24); mover(PIEZAS[-1], (s * 24.35, 0, 16.6), (0, s * 90, 0))
    def piedra(x, y, z, w, d, h): caja((x, y, z), (w, d, h), random.choice((m.pie, m.pieb)), (0, 0, R(-2, 2)), .14, 1)
    for f in range(2):  # zocalo
        for s in (-1, 1):
            x = -24.6 + f * .9
            while x < 24.2:
                w = R(1.5, 2.7); 
                if s > 0 or not (-12.4 < x + w / 2 < -6.6): piedra(x + w / 2, s * 16.5, .55 + f * .95, w - .1, .8, .9)
                x += w
            y = -16.4 + f * .8
            while y < 16:
                w = R(1.5, 2.7); c = y + w / 2
                if not (s > 0 and -10.6 < c < -5.4) and not (s < 0 and abs(c) < 4): piedra(s * 24.5, c, .55 + f * .95, .8, w - .1, .9)
                y += w
    for sx in (-1, 1):
        for sy in (-1, 1): [piedra(sx * 24.2, sy * 16.2, 2.6 + k * 1.05, 2.2 if k % 2 else 1.4, 1.4 if k % 2 else 2.2, 1) for k in range(10)]
    for x, y, r in ((-17.5, -16, 0), (12.5, -16, 0), (-15.5, 16, 180), (12.5, 16, 180), (24, 6.5, 90)): ventana(x, y, 6.3, r, m, vidrio=False)  # el cristal lo pone el juego
    # portada
    for s in (-1, 1): [piedra(-9.5 + s * 3.05, -16.4, 1.1 + k * 1.0, .95 if k % 2 else 1.3, 1.2, .95) for k in range(8)]
    for k in range(9): a = math.radians(10 + k * 20); i = len(PIEZAS); caja((0, 0, 0), (1.05, 1.3, 1.1), m.pieb if k != 4 else m.pie, bisel=.12); grupo(i, (-9.5 - math.cos(a) * 3.1, -16.4, 8.85 + math.sin(a) * 1.15), (0, -(90 - math.degrees(a)) * .5, 0))
    for s in (-1, 1): o = tubo([(-9.5 + s * 4, -20.6, 0), (-9.5 + s * 3.95, -20.6, 9.3)], .32, m.oscz, 9, 10); tubo([(-9.5 + s * 3.95, -20.6, 6.6), (-9.5 + s * 3.2, -20.6, 8.2), (-9.5 + s * 1.6, -20.6, 9.2)], .2, m.oscz, 8, 12); caja((-9.5 + s * 3.95, -18.4, 9.6), (.45, 5, .45), m.oscz)
    caja((-9.5, -20.6, 9.5), (9, .5, .5), m.osc); [caja((-9.5, -17 - .95 * k, 11.7 - .52 * k), (9.8, 1.25, .14), m.piz if k % 2 else m.piz2, (29, 0, 0), .04) for k in range(5)]
    for k in range(3): caja((-9.5, -17.5 - k * 1.1, .42 - k * .16), (6.4 + k * .5, 1.5, .4), m.pie, bisel=.12)
    i = len(PIEZAS); torno([(.42, 0), (.48, .08), (.36, .25), (.36, .95), (.55, 1.05), (.15, 1.5), (.001, 1.55)], m.hie, 12); torno([(.38, .28), (.4, .6), (.38, .92)], m.ambar, 14); grupo(i, (-5.4, -17.6, 6.8), (0, 0, 0), 1.2); tubo([(-5.4, -16.6, 8.4), (-5.4, -17.3, 9.1), (-5.4, -17.6, 8.6)], .07, m.hie, 6, 12)
    ye = mat('#4f7d45', '#294a2c', 3, .9)  # hiedra
    for b0 in range(5):
        P = [(20 + R(-1, 1), -16.75, .5)]; [P.append((P[-1][0] + R(-1.1, .9), -16.75, P[-1][2] + R(1, 1.9))) for _ in range(6)]; tubo(P, [.1, .03], m.oscz, 5, 30)
        for q in curva(P, 46): d = Vector((R(-.7, .7), R(-.3, -.05), R(-.4, .4))); s = R(.22, .42); malla([(-s, 0, 0), (0, -.08, -s), (s, 0, 0), (0, -.08, s * 1.3)], [(0, 1, 2, 3)], ye, False); modif(PIEZAS[-1], 'SOLIDIFY', thickness=.05); mover(PIEZAS[-1], Vector(q) + d, (R(-30, 30), R(0, 180), R(-30, 30)))

def puerta():
    m = M(); i = len(PIEZAS); tablas(4.9, 8.2, m.verz, 6, .3); grupo(i, (0, 0, 4.15)); [caja((-.1, -.2, z), (4.4, .1, .42), m.hie, bisel=.03) for z in (1.6, 6.7)]; [esfera((x, -.26, z), .08, m.hie, 8) for z in (1.6, 6.7) for x in (-1.9, -.9, .1, 1.1, 1.9)]
    torno([(.72, 0), (.85, .06), (.72, .14), (.62, .06)], m.lat, 30, cerrado=True); mover(PIEZAS[-1], (0, -.17, 5.4), (90, 0, 0)); torno([(.68, .05), (.001, .05)], m.ambar, 24); mover(PIEZAS[-1], (0, -.17, 5.4), (90, 0, 0)); [caja((0, -.24, 5.4), (1.35 if k else .08, .06, .08 if k else 1.35), m.lat, bisel=0) for k in (0, 1)]
    torno([(.3, 0), (.36, .04), (.3, .1)], m.lat, 18); mover(PIEZAS[-1], (1.85, -.17, 4), (90, 0, 0)); torno([(.26, 0), (.33, .05), (.26, .1), (.2, .05)], m.lat, 22, cerrado=True); mover(PIEZAS[-1], (1.85, -.36, 3.72), (80, 0, 0)); i = len(PIEZAS); caja((0, 0, 0), (1.5, .08, 1.1), m.lat, bisel=.04); grupo(i, (0, -.18, .75)); masa([((0, -.24, .62), (.18, .05, .14))], m.osc, .03, 2, caras=200); [esfera((x, -.24, z), (.07, .04, .09), m.osc, 8) for x, z in ((-.2, .8), (-.07, .92), (.07, .92), (.2, .8))]

def tejado():
    m = M(); an = math.radians(30)
    for s in (-1, 1):
        i = len(PIEZAS); caja((0, 0, -.25), (52, 21.4, .3), m.osc, bisel=0)
        for f in range(13):
            x = -26.4 + (f % 2) * .9
            while x < 26.2: w = R(1.5, 2.1); caja((x + w / 2, -10.4 + f * 1.62 + R(-.12, .12), .12), (w - .08, 2.1, .17), m.piz if random.random() < .65 else m.piz2, (4, R(-1, 1), R(-1.5, 1.5)), .05, 1); x += w
        grupo(i, (0, 0, 0), (30, 0, 0)); grupo(i, (0, -9.2, 18.3)); 
        if s > 0: grupo(i, (0, 0, 0), (0, 0, 180))
    for k in range(28): tubo([(-26.2 + k * 1.93, 0, 23.75), (-24.1 + k * 1.93, 0, 23.85)], [.62, .7], m.cor, 10)
    for sx in (-1, 1):
        for s in (-1, 1): caja((sx * 26.2, s * 9.3, 18.2), (.35, 21.6, .9), m.osc, (-s * 30, 0, 0), .08); [tubo([(x, s * 16.3, 12.1), (x, s * 18.3, 11.6)], .2, m.oscz, 7) for x in np.linspace(-24, 24, 17)] if sx > 0 else None
    for f in range(12):  # chimenea de piedra
        for k in range(8): a = k // 2 * 90; i = len(PIEZAS); caja((0, 0, 0), (1.95, .8, .92), random.choice((m.pie, m.pieb)), bisel=.12, seg=1); q = (-1 if k % 2 else 1) * 1.0 + (.35 if f % 2 else -.35); grupo(i, (q * .9, -1.75, 0)); grupo(i, (-10, 10, 15.6 + f * .96), (0, 0, a))
    caja((-10, 10, 27.2), (5, 5, .5), m.pieb, bisel=.14); [(torno([(.75, 0), (.65, .3), (.6, 1.6), (.78, 1.7), (.7, 1.9), (.5, 1.85)], m.cor, 18), mover(PIEZAS[-1], (-10 + s * 1.05, 10, 27.4))) for s in (-1, 1)]

def torre():
    m = M(); H = 48; te = mat('#2f8583', '#1b5557', .8, .9, bump=.6)
    for k in range(6):
        z = .6 + k * 8; r = lambda q: 12.35 + 1.5 * math.exp(-q / 3.2)
        torno([(r(z), z)] + [(r(z + d), z + d) for d in (1.5, 3, 5, 6.5)] + [(r(z + 8), z + 8)], m.cal if k % 2 == 0 else te, 64, tapas=False); k == 0 and abrir(PIEZAS[-1], .2, 8.7); torno([(r(z + 8) - .1, z + 7.8), (r(z + 8) + .22, z + 7.9), (r(z + 8) + .22, z + 8.15), (r(z + 8) - .1, z + 8.25)], m.pieb, 64, tapas=False)
    for f in range(3):
        n = 34 - f; [ (lambda i, a: (caja((0, 0, 0), (2.3, .9, 1.02), random.choice((m.pie, m.pieb)), bisel=.14, seg=1), grupo(i, (math.sin(a) * (14.0 - f * .42), -math.cos(a) * (14.0 - f * .42), .6 + f * 1.04), (0, 0, math.degrees(a)))))(len(PIEZAS), TAU * (k + f * .5) / n) for k in range(n) if math.sin(TAU * (k + f * .5) / n) < .965]
    for a, z in ((-20, 14), (30, 25), (-35, 36)):  # ventanucos
        i = len(PIEZAS); caja((0, .3, 0), (1.5, 1, 2.8), m.neg, bisel=.05); [caja((s * .95, 0, 0), (.5, 1, 3), m.pieb, bisel=.1) for s in (-1, 1)]; caja((0, -.15, -1.65), (2.7, 1.3, .4), m.pieb, bisel=.1); [(lambda j, b: (caja((0, 0, 0), (.62, 1.05, .6), m.pieb, bisel=.08), grupo(j, (-math.cos(b) * .95, 0, 1.4 + math.sin(b) * .8), (0, -(90 - math.degrees(b)), 0))))(len(PIEZAS), math.radians(18 + q * 36)) for q in range(5)]; caja((0, -.12, 0), (.1, .1, 2.8), m.oscz); caja((0, -.12, 0), (1.5, .1, .1), m.osc); grupo(i, (0, -12.45, z)); grupo(i, rot=(0, 0, a))
    for k in range(24): a = TAU * k / 24; x, y = math.cos(a), math.sin(a); tubo([(x * 12.2, y * 12.2, 44.6), (x * 13.2, y * 13.2, 45.4), (x * 14, y * 14, 46.6), (x * 15.2, y * 15.2, 47.6)], [.3, .42, .4, .3], m.hie, 7, 12); esfera((x * 13.4, y * 13.4, 46.7), .3, m.hie, 8)
    torno([(12, 47.6), (15.7, 47.6), (15.9, 47.8), (15.9, 48.2), (15.7, 48.4), (12, 48.4)], m.hie, 64, cerrado=True)
    for z in (49.6, 50.9): torno([(15.4, z), (15.5, z + .08), (15.4, z + .16), (15.3, z + .08)], m.hie, 64, cerrado=True)
    torno([(15.35, 51.9), (15.55, 52), (15.5, 52.25), (15.3, 52.2)], m.lat, 64, cerrado=True)
    for k in range(48): a = TAU * k / 48; x, y = math.cos(a) * 15.4, math.sin(a) * 15.4; tubo([(x, y, 48.3), (x, y, 52)], .16 if k % 4 == 0 else .07, m.hie, 6); k % 4 == 0 and esfera((x, y, 52.5), .32, m.lat, 10)

def pasillo():
    """Galeria que une la casa con la torre."""
    m = M()
    for s in (-1, 1):
        caja((-29.4, s * 3.6, 5), (11, .6, 9.2), m.cal, bisel=0); [caja((x, s * 3.95, 5), (.45, .25, 9.2), m.oscz) for x in (-33.6, -29.4, -25.4)]; caja((-29.4, s * 3.95, 9.3), (11, .3, .5), m.osc)
        for f in range(2):
            x = -34.8 + f * .7
            while x < -25.2: w = min(R(1.4, 2.3), -24.6 - x); caja((x + w / 2, s * 4.05, .55 + f * .95), (w - .1, .7, .9), random.choice((m.pie, m.pieb)), (0, 0, R(-2, 2)), .13, 1); x += w
        for f in range(4):
            x = -35 + (f % 2) * .8
            while x < -25: w = min(R(1.4, 2), -24.5 - x); caja((x + w / 2, s * (4.5 - f * 1.22), 9.75 + f * .66), (w - .08, 1.75, .17), random.choice((m.piz, m.piz2)), (-s * 28, 0, R(-1.5, 1.5)), .05, 1); x += w
        ventana(-31.5, s * 3.9, 5.6, 0 if s < 0 else 180, m, 2.2, 3, False)
    tubo([(-35, 0, 12.15), (-24.6, 0, 12.15)], .45, m.cor, 10)

def linterna():
    """Sala de la lampara: acristalado en rombos, cupula de cobre y veleta."""
    m = M(); cob = mat('#d8694c', '#8b3c2d', .7, .5, .2, bump=.4); torno([(11.9, 48.4), (12, 48.5), (12, 49.4), (11.6, 49.5), (11.3, 48.5)], m.cre, 64, cerrado=True); torno([(11.4, 55.4), (12, 55.5), (12.3, 56), (11.4, 56.1)], m.hie, 64, cerrado=True)
    n = 16; q = lambda k, z: (math.cos(TAU * k / n) * 11.6, math.sin(TAU * k / n) * 11.6, z)
    for k in range(n): tubo([q(k, 49.3), q(k, 55.7)], .2, m.hie, 7); [tubo([q(k + (t if s else 1 - t), 49.4 + 6.1 * t) for t in np.linspace(0, 1, 6)], .08, m.hie, 5) for s in (0, 1)]
    pr = [(12.9, 55.8), (13.1, 56), (12.9, 56.4), (12.1, 57.3), (10.7, 59.2), (8.6, 61), (6, 62.4), (3.2, 63.3), (2.2, 63.5), (2.0, 64.6), (2.4, 64.8), (1.7, 65.6), (.6, 66.2), (.001, 66.3)]; torno(pr, cob, 64)
    for k in range(16): a = TAU * k / 16; tubo([(math.cos(a) * (r + .05), math.sin(a) * (r + .05), z + .06) for r, z in curva(np.array(pr[3:9]), 14)], .2, m.lat, 6)
    for k in range(32): a = TAU * k / 32; esfera((math.cos(a) * 13.05, math.sin(a) * 13.05, 56), .2, m.lat, 8)
    esfera((0, 0, 66.9), .9, m.lat, 20); tubo([(0, 0, 67.5), (0, 0, 73)], [.2, .1], m.hie, 8); [tubo([(-1.7 * c, -1.7 * s, 69.4), (1.7 * c, 1.7 * s, 69.4)], .09, m.hie, 6) for c, s in ((1, 0), (0, 1))]; [esfera((x * 1.75, y * 1.75, 69.4), .2, m.lat, 8) for x, y in ((1, 0), (-1, 0), (0, 1), (0, -1))]
    # veleta con forma de perro
    D = [(-2.0, 1.9), (-1.5, 1.35), (-1.35, .0), (-1.0, 0), (-.9, .75), (.6, .75), (.75, 0), (1.1, 0), (1.15, 1.2), (1.45, 1.75), (2.1, 1.85), (2.05, 2.2), (1.55, 2.4), (1.4, 2.85), (1.15, 2.45), (.95, 1.75), (-1.2, 1.7), (-1.75, 2.5)]; i = len(PIEZAS); malla([(x, 0, z) for x, z in D], [tuple(range(len(D)))], m.lat, False); modif(PIEZAS[-1], 'TRIANGULATE'); modif(PIEZAS[-1], 'SOLIDIFY', thickness=.18); tubo([(-3, 0, -.3), (3, 0, -.3)], .1, m.hie, 6); malla([(3, 0, .1), (3.8, 0, -.3), (3, 0, -.7)], [(0, 1, 2)], m.hie, False); modif(PIEZAS[-1], 'SOLIDIFY', thickness=.12); grupo(i, (0, 0, 72), (0, 0, -25), 1.25)

MUEBLES = {'estufa': estufa, 'gramofono': gramofono, 'cama_perro': cama_perro, 'cuencos': cuencos, 'sofa': sofa, 'litera': litera, 'despensa': despensa, 'radio': radio_, 'generador': generador, 'campana': campana, 'ancla_vieja': ancla_vieja, 'bomba': bomba, 'barca': barca, 'caja_muelle': caja_muelle, 'baul': baul, 'lente': lente, 'mecanismo': mecanismo, 'farola': farola, 'puerta': puerta}
EDIFICIO = {'pasillo': pasillo, 'muros': muros, 'tejado': tejado, 'torre': torre, 'linterna': linterna}

def conjunto(ruta, muestras=24):
    limpiar(); muros(); i = len(PIEZAS); puerta(); grupo(i, (-9.5, -16, .6)); tejado(); i = len(PIEZAS); torre(); linterna(); lente_i = len(PIEZAS); lente(); grupo(lente_i, (0, 0, 48.4)); grupo(i, (-46, 0, 0)); pasillo()
    for f, p in ((farola, (-3, -22, 0)), (bomba, (-18, -26, 0)), (campana, (20, -30, 0)), (baul, (4, -24, 0)), (barca, (30, -22, 0))): i = len(PIEZAS); f(); grupo(i, p)
    ob = list(PIEZAS); foto(ruta, 1200, 900, muestras, -24, .1, '#6fa5a3', 1.25, 1.12, ob, 1.25, '#6d8a5a')

if __name__ == '__main__':
    out = sys.argv[1]; os.makedirs(out, exist_ok=True); rapido = 'rapido' in sys.argv; T = {**MUEBLES, **EDIFICIO}
    for k in [a for a in sys.argv[2:] if a in T or a == 'conjunto'] or T:
        try:
            if k == 'conjunto': conjunto(f'{out}/conjunto.png', 6 if rapido else 28); print('conjunto ok', flush=True); continue
            limpiar(); T[k]()
            if not rapido: print(k, en_partes(k, out) if k in EDIFICIO else terminar(k, out, 1024, 19500)[1], 'triangulos', flush=True)
            foto(f'{out}/{k}_foto.png', *((480, 480, 10) if rapido else (800, 800, 40)), giro=-28 if k != 'despensa' else 20, alto=.3 if k not in EDIFICIO else .12); print(k, 'ok', flush=True)
        except Exception: import traceback; print(k, 'ERROR'); traceback.print_exc()
