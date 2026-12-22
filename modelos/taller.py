"""Herramientas de modelado para Dogwatch sobre Blender (modulo bpy).
Unidades: 1 = 1 stud. En Blender los modelos miran hacia -Y y Z es arriba."""
import bpy, bmesh, math, random
import numpy as np
from mathutils import Vector, Matrix, noise

TAU = math.tau
PIEZAS = []

def limpiar():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    PIEZAS.clear(); random.seed(7)

def lin(h):
    h = h.lstrip('#'); f = lambda c: c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4
    return tuple(f(int(h[i:i + 2], 16) / 255) for i in (0, 2, 4)) + (1,)

def mat(a, b=None, escala=3., rugoso=.8, metal=0., brillo=0., ao=.75, bump=.25, vetas=None):
    """Material pintado: dos tonos mezclados por ruido, oscurecido en los huecos."""
    clave = f'{a}{b}{escala}{rugoso}{metal}{brillo}{ao}{vetas}'
    if clave in bpy.data.materials: return bpy.data.materials[clave]
    m = bpy.data.materials.new(clave); m.use_nodes = True
    nt = m.node_tree; N = nt.nodes; L = nt.links.new; p = N['Principled BSDF']
    p.inputs['Roughness'].default_value = rugoso; p.inputs['Metallic'].default_value = metal
    if brillo:
        p.inputs['Base Color'].default_value = lin(a); p.inputs['Emission Color'].default_value = lin(a); p.inputs['Emission Strength'].default_value = brillo * .28; m['neon'] = 1; return m
    co = N.new('ShaderNodeTexCoord'); mp = N.new('ShaderNodeMapping'); L(co.outputs['Object'], mp.inputs[0])
    if vetas: mp.inputs['Scale'].default_value = vetas
    no = N.new('ShaderNodeTexNoise'); no.inputs['Scale'].default_value = escala; no.inputs['Detail'].default_value = 7; no.inputs['Roughness'].default_value = .62; L(mp.outputs[0], no.inputs['Vector'])
    r = N.new('ShaderNodeValToRGB'); r.color_ramp.elements[0].position = .36; r.color_ramp.elements[1].position = .64
    r.color_ramp.elements[0].color = lin(b or a); r.color_ramp.elements[1].color = lin(a); L(no.outputs['Fac'] if 'Fac' in no.outputs else no.outputs[0], r.inputs[0])
    A = N.new('ShaderNodeAmbientOcclusion'); A.inputs['Distance'].default_value = .9; A.samples = 8
    g = N.new('ShaderNodeMath'); g.operation = 'POWER'; g.inputs[1].default_value = 1.4; L(A.outputs['AO'], g.inputs[0])
    mr = N.new('ShaderNodeMapRange'); mr.inputs['To Min'].default_value = 1 - ao; L(g.outputs[0], mr.inputs['Value'])
    mx = N.new('ShaderNodeMix'); mx.data_type = 'RGBA'; mx.blend_type = 'MULTIPLY'; mx.inputs['Factor'].default_value = 1
    L(r.outputs[0], mx.inputs['A']); L(mr.outputs[0], mx.inputs['B']); L(mx.outputs['Result'], p.inputs['Base Color'])
    if bump:
        bu = N.new('ShaderNodeBump'); bu.inputs['Strength'].default_value = bump; bu.inputs['Distance'].default_value = .08; L(no.outputs[0], bu.inputs['Height']); L(bu.outputs[0], p.inputs['Normal'])
    return m

def malla(v, f, m, suave=True, nombre='p'):
    me = bpy.data.meshes.new(nombre); me.from_pydata([tuple(map(float, x)) for x in v], [], f); me.validate(); me.update()
    o = bpy.data.objects.new(nombre, me); bpy.context.collection.objects.link(o)
    me.materials.append(m)
    b = bmesh.new(); b.from_mesh(me); bmesh.ops.recalc_face_normals(b, faces=b.faces); b.to_mesh(me); b.free()
    for p in me.polygons: p.use_smooth = suave
    PIEZAS.append(o); return o

def modif(o, tipo, **k):
    d = o.modifiers.new(tipo, tipo)
    for a, b in k.items(): setattr(d, a, b)
    dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); o.modifiers.clear(); s = o.data.polygons[0].use_smooth if len(o.data.polygons) else True
    mt = list(o.data.materials); o.data = me
    if not me.materials:
        for x in mt: me.materials.append(x)
    return o

def mover(o, loc=(0, 0, 0), rot=(0, 0, 0), esc=1):
    e = esc if hasattr(esc, '__len__') else (esc,) * 3
    M = Matrix.Translation(loc) @ Matrix.Rotation(math.radians(rot[2]), 4, 'Z') @ Matrix.Rotation(math.radians(rot[1]), 4, 'Y') @ Matrix.Rotation(math.radians(rot[0]), 4, 'X') @ Matrix.Diagonal((*e, 1))
    o.data.transform(M)
    if e[0] * e[1] * e[2] < 0: o.data.flip_normals()
    return o

def ruido(o, fuerza=.1, escala=1., semilla=0, eje=None):
    me = o.data; nn = [v.normal.copy() for v in me.vertices]
    for v, n in zip(me.vertices, nn):
        d = noise.fractal(v.co * escala + Vector((semilla * 7.3, semilla * 3.1, 0)), 1., 2., 4) * fuerza
        v.co += (Vector(eje) if eje else n) * d
    me.update(); return o

def curva(pts, n=24):
    """Catmull-Rom por los puntos dados."""
    P = np.array(pts, float); P = np.vstack([2 * P[0] - P[1], P, 2 * P[-1] - P[-2]]); out = []
    for t in np.linspace(0, len(P) - 3 - 1e-6, n):
        i = int(t); u = t - i; a, b, c, d = P[i:i + 4]
        out.append(.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u ** 3))
    return np.array(out)

def tubo(pts, r, m, lados=10, n=None, tapa=True, plano=1., nombre='p'):
    """Barrido redondo. r: numero o lista de radios. plano aplasta la seccion."""
    P = curva(pts, n) if n else np.array(pts, float); K = len(P)
    R = np.interp(np.linspace(0, 1, K), np.linspace(0, 1, len(r)), r) if hasattr(r, '__len__') else np.full(K, r)
    T = np.gradient(P, axis=0); T /= np.linalg.norm(T, axis=1)[:, None] + 1e-9
    u = np.cross(T[0], [0, 0, 1.]); u = u if np.linalg.norm(u) > .1 else np.cross(T[0], [0, 1., 0]); V = []
    for i in range(K):
        u = u - T[i] * np.dot(u, T[i]); u /= np.linalg.norm(u) + 1e-9; w = np.cross(T[i], u)
        for j in range(lados):
            a = TAU * j / lados; V.append(P[i] + R[i] * (math.cos(a) * u + math.sin(a) * plano * w))
    F = [(i * lados + j, i * lados + (j + 1) % lados, (i + 1) * lados + (j + 1) % lados, (i + 1) * lados + j) for i in range(K - 1) for j in range(lados)]
    if tapa: F += [tuple(range(lados))[::-1], tuple(range((K - 1) * lados, K * lados))]
    return malla(V, F, m, nombre=nombre)

def torno(perfil, m, lados=32, fn=None, suave=True, cerrado=False, tapas=True):
    """Revolucion alrededor de Z. perfil: [(radio, z)]. fn(angulo, z, r) -> (r, z) deforma."""
    V = []; K = len(perfil)
    if K == 2 and perfil[1][0] <= .001 and abs(perfil[0][1] - perfil[1][1]) < .06:  # disco plano de una sola cara, mirando a +Z
        q, z = perfil[0]; o = malla([(q * math.cos(TAU * j / lados), q * math.sin(TAU * j / lados), z) for j in range(lados)], [tuple(range(lados))], m, False)
        if o.data.polygons[0].normal.z < 0: o.data.flip_normals()
        return o
    for r, z in perfil:
        for j in range(lados):
            a = TAU * j / lados; q, h = fn(a, z, r) if fn else (r, z); V.append((q * math.cos(a), q * math.sin(a), h))
    F = [(i * lados + j, i * lados + (j + 1) % lados, (i + 1) * lados + (j + 1) % lados, (i + 1) * lados + j) for i in range(K - 1 + cerrado) for j in range(lados)]
    F = [tuple(x % (K * lados) for x in f) for f in F]
    if not cerrado and tapas:
        if perfil[0][0] > .001: F.append(tuple(range(lados))[::-1])
        if perfil[-1][0] > .001: F.append(tuple(range((K - 1) * lados, K * lados)))
    o = malla(V, F, m, suave)
    if not tapas and sum((p.normal.x * p.center.x + p.normal.y * p.center.y) * p.area for p in o.data.polygons) < 0: o.data.flip_normals()
    return o

def abrir(o, ancho, alto):
    """Quita las caras de una pared curva alrededor de +X (la entrada a la torre)."""
    b = bmesh.new(); b.from_mesh(o.data); q = [f for f in b.faces if abs(math.atan2(f.calc_center_median().y, f.calc_center_median().x)) < ancho and f.calc_center_median().z < alto]
    bmesh.ops.delete(b, geom=q, context='FACES'); b.to_mesh(o.data); b.free(); return len(q)

def esfera(loc, r, m, seg=20, rot=(0, 0, 0)):
    k = seg // 2; o = torno([(max(.0005, math.sin(math.pi * i / k)), -math.cos(math.pi * i / k)) for i in range(k + 1)], m, seg)
    return mover(o, loc, rot, r)

def caja(loc, t, m, rot=(0, 0, 0), bisel=.06, seg=2):
    x, y, z = (a / 2 for a in t)
    o = malla([(-x, -y, -z), (x, -y, -z), (x, y, -z), (-x, y, -z), (-x, -y, z), (x, -y, z), (x, y, z), (-x, y, z)], [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], m, False)
    if bisel: modif(o, 'BEVEL', width=min(bisel, min(t) * .45), segments=seg, limit_method='NONE')
    return mover(o, loc, rot)

def masa(bolas, m, voxel=.12, suave=6, dis=.0, esc=1., caras=9000, tubos=()):
    """Une esferas y tubos en una sola masa organica continua."""
    ini = len(PIEZAS)
    for b in bolas: esfera(b[0], b[1], m, 20, b[2] if len(b) > 2 else (0, 0, 0))
    for t in tubos: tubo(t[0], t[1], m, 12, 14)
    o = unir(PIEZAS[ini:]); modif(o, 'REMESH', mode='VOXEL', voxel_size=voxel); modif(o, 'SMOOTH', factor=.6, iterations=suave)
    for p in o.data.polygons: p.use_smooth = True
    if dis: ruido(o, dis, esc)
    n = len(o.data.polygons) * 2
    if n > caras: modif(o, 'DECIMATE', ratio=caras / n)
    for p in o.data.polygons: p.use_smooth = True
    return o

def unir(obs):
    obs = list(obs); bpy.ops.object.select_all(action='DESELECT')
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
    if len(obs) > 1: bpy.ops.object.join()
    for o in obs[1:]: PIEZAS.remove(o)
    return obs[0]

def grupo(ini, loc=(0, 0, 0), rot=(0, 0, 0), esc=1):
    """Mueve todas las piezas creadas desde la posicion ini."""
    for o in PIEZAS[ini:]: mover(o, loc, rot, esc)

def copiar(o, loc=(0, 0, 0), rot=(0, 0, 0), esc=1):
    c = o.copy(); c.data = o.data.copy(); bpy.context.collection.objects.link(c); PIEZAS.append(c); return mover(c, loc, rot, esc)

def cuerda(pts, r, m, n=60, vueltas=10, cabos=3, lados=6):
    """Cuerda trenzada de varios cabos alrededor de una curva."""
    P = curva(pts, n); T = np.gradient(P, axis=0); T /= np.linalg.norm(T, axis=1)[:, None] + 1e-9; u = np.cross(T[0], [.13, .2, 1.]); U = []
    for t in T: u = u - t * np.dot(u, t); u /= np.linalg.norm(u) + 1e-9; U.append((u, np.cross(t, u)))
    R = r if hasattr(r, '__len__') else [r, r]; R = np.interp(np.linspace(0, 1, n), np.linspace(0, 1, len(R)), R)
    for c in range(cabos):
        Q = [P[i] + R[i] * .52 * (math.cos(TAU * (c / cabos + vueltas * i / n)) * U[i][0] + math.sin(TAU * (c / cabos + vueltas * i / n)) * U[i][1]) for i in range(n)]
        tubo(Q, [x * .56 for x in R], m, lados)

def mano(loc, m, rot=(0, 0, 0), esc=1., garra=.7, dedos=4, lado=1):
    i = len(PIEZAS); masa([((0, 0, -.18), (.3, .16, .34))], m, .07, 2, caras=400)
    for k in range(dedos):
        x = (k - (dedos - 1) / 2) * .17; L = .95 - abs(k - 1.4) * .13
        tubo([(x, 0, -.35), (x * 1.5, -.1, -.35 - L * .4), (x * 1.6, -.1 - garra * .25, -.35 - L * .75), (x * 1.5, -.1 - garra * .6, -.35 - L)], [.09, .085, .07, .02], m, 7, 9)
    tubo([(lado * .22, 0, -.1), (lado * .45, -.12, -.3), (lado * .46, -.3, -.55)], [.09, .08, .02], m, 7, 7); grupo(i, loc, rot, esc)

# Salida -------------------------------------------------------------------------
def terminar(nombre, carpeta, textura=1024, caras=18000, girar=True):
    """Une, crea UV, hornea la pintura en una textura y exporta GLB (cuerpo + partes luminosas)."""
    neon = [o for o in PIEZAS if o.data.materials[0].get('neon')]; cuerpo = [o for o in PIEZAS if o not in neon]; sal = []
    for lista, nom in ((cuerpo, nombre), (neon, nombre + '_Luz')):
        if not lista: continue
        o = unir(lista); o.name = nom; n = sum(len(p.vertices) - 2 for p in o.data.polygons)
        if n > caras: modif(o, 'DECIMATE', ratio=caras / n)
        o.data.name = nom; sal.append(o)
    o = sal[0]; bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=.004); bpy.ops.object.mode_set(mode='OBJECT')
    im = bpy.data.images.new(nombre, textura, textura)
    for m in o.data.materials:
        t = m.node_tree.nodes.new('ShaderNodeTexImage'); t.image = im; m.node_tree.nodes.active = t
        for l in list(m.node_tree.links):  # el metal no hornea color difuso
            if l.to_socket.name == 'Metallic': m.node_tree.links.remove(l)
        P = m.node_tree.nodes['Principled BSDF']; m['metal'] = P.inputs['Metallic'].default_value; P.inputs['Metallic'].default_value = 0
    sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = 4; sc.render.bake.use_pass_direct = sc.render.bake.use_pass_indirect = False; sc.render.bake.margin = 6
    bpy.ops.object.bake(type='DIFFUSE'); im.filepath_raw = f'{carpeta}/{nombre}.png'; im.file_format = 'PNG'; im.save()
    mb = bpy.data.materials.new(nombre + '_mat'); mb.use_nodes = True; t = mb.node_tree.nodes.new('ShaderNodeTexImage'); t.image = im
    P = mb.node_tree.nodes['Principled BSDF']; mb.node_tree.links.new(t.outputs[0], P.inputs['Base Color']); P.inputs['Roughness'].default_value = .75
    o.data.materials.clear(); o.data.materials.append(mb)
    for p in o.data.polygons: p.material_index = 0
    tri = sum(len(p.vertices) - 2 for x in sal for p in x.data.polygons)
    for x in sal: girar and x.data.transform(Matrix.Rotation(math.pi, 4, 'Z'))  # el juego mira hacia -Z
    bpy.ops.object.select_all(action='DESELECT')
    for x in sal: x.select_set(True)
    bpy.ops.export_scene.gltf(filepath=f'{carpeta}/{nombre}.glb', use_selection=True, export_yup=True, export_image_format='JPEG', export_jpeg_quality=88)
    for x in sal: girar and x.data.transform(Matrix.Rotation(math.pi, 4, 'Z'))
    return sal, tri

def en_partes(nombre, carpeta, textura=1024, caras=18500):
    """Edificios grandes: reparte las piezas en varias mallas para no simplificarlas. Devuelve [(nombre, triangulos)]."""
    dg = bpy.context.evaluated_depsgraph_get(); grupos = [[]]; n = 0; todas = list(PIEZAS)
    for o in todas:
        k = sum(len(p.vertices) - 2 for p in o.evaluated_get(dg).data.polygons)
        if n + k > caras and grupos[-1]: grupos.append([]); n = 0
        grupos[-1].append(o); n += k
    sal = []; obs = []
    for i, g in enumerate(grupos, 1):
        PIEZAS[:] = g; nom = nombre if len(grupos) == 1 else f'{nombre}_{i}'; o, t = terminar(nom, carpeta, textura, 19500, False); sal.append((nom, t)); obs += o
    PIEZAS[:] = obs; return sal

def foto(ruta, w=640, h=800, muestras=40, giro=28, alto=.16, fondo='#24474b', luz=1., zoom=1., obs=None, peana=1.18, suelo='#7e9a92'):
    sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = muestras; sc.cycles.use_denoising = True; sc.cycles.max_bounces = 4; sc.render.resolution_x, sc.render.resolution_y = w, h; sc.view_settings.view_transform = 'AgX'
    obs = obs or [o for o in sc.objects if o.type == 'MESH']; C = np.array([o.matrix_world @ v.co for o in obs for v in o.data.vertices]); lo, hi = C.min(0), C.max(0); c = Vector((lo + hi) / 2); s = hi - lo
    W = bpy.data.worlds.new('w'); sc.world = W; W.use_nodes = True; b = W.node_tree.nodes['Background']; b.inputs[0].default_value = lin(fondo); b.inputs[1].default_value = .8
    p = bpy.data.meshes.new('suelo'); R = max(s[0], s[1]) * .5 * peana; H = R * .09; n = 96; A = [(math.cos(TAU * i / n), math.sin(TAU * i / n)) for i in range(n)]
    V = [(c.x + x * R * q, c.y + y * R * q, lo[2] - .01 - h) for q, h in ((1, 0), (1.03, H * .3), (1.03, H)) for x, y in A]; p.from_pydata(V, [], [tuple(range(n))] + [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for k in (0, 1) for i in range(n)]); so = bpy.data.objects.new('suelo', p); sc.collection.objects.link(so); p.materials.append(mat(suelo, ao=0, bump=0))
    g = math.radians(giro); cam = bpy.data.cameras.new('c'); cam.lens = 60; co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co
    fv = 2 * math.atan(18 / 60); asp = w / h; ancho = math.hypot(s[0], s[1]) * .92; d = max(s[2] / (2 * math.tan(fv / 2 * min(1, 1 / asp))), ancho / (2 * math.tan(fv / 2 * min(1, asp)))) * 1.12 / zoom + max(s[0], s[1]) * .3
    co.location = c + Vector((math.sin(g) * d, -math.cos(g) * d, d * alto)); co.rotation_euler = (c - co.location).to_track_quat('-Z', 'Y').to_euler()
    k = max(s) / 8
    for ang, el, E, col, sz in ((-40, 1.1, 2100, '#ffe2b8', 4), (75, .5, 700, '#9fd8dc', 6), (170, 1., 1700, '#8fd6e0', 3)):
        l = bpy.data.lights.new('l', 'AREA'); l.energy = E * k * k * luz; l.size = sz * k; l.color = lin(col)[:3]; q = bpy.data.objects.new('l', l); sc.collection.objects.link(q); a = math.radians(ang) + g
        q.location = c + Vector((math.sin(a), -math.cos(a), el)) * 11 * k; q.rotation_euler = (c - q.location).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = ruta; sc.render.image_settings.file_format = 'PNG'; bpy.ops.render.render(write_still=True)
