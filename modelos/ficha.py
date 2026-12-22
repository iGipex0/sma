"""Lee los GLB, iguala nombre de malla y de nodo, y escribe src/shared/ModelInfo.luau con centro y tamano."""
import json, struct, glob, os, sys
raiz = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); L = []
for f in sorted(glob.glob(raiz + '/docs/modelos/*.glb')):
    b = open(f, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); resto = b[20 + n:]
    for nd in j['nodes']:
        me = j['meshes'][nd['mesh']]; assert not any(k in nd for k in ('translation', 'rotation', 'scale', 'matrix')) and len(me['primitives']) == 1, (f, nd); me['name'] = nd['name']
        p = me['primitives'][0]; a = j['accessors'][p['attributes']['POSITION']]; lo, hi = a['min'], a['max']; c = [(x + y) / 2 for x, y in zip(lo, hi)]; s = [max(.05, y - x) for x, y in zip(lo, hi)]
        luz = ''
        if nd['name'].endswith('_Luz'):
            q = j['materials'][p['material']]; k = q['pbrMetallicRoughness'].get('baseColorFactor', [1, 1, 1])[:3]; k = [round(255 * (12.92 * v if v <= .0031308 else 1.055 * v ** (1 / 2.4) - .055)) for v in k]; luz = f', light = Color3.fromRGB({k[0]}, {k[1]}, {k[2]})'
        L.append(f'\t{nd["name"]} = {{ center = Vector3.new({", ".join(f"{x:.3f}" for x in c)}), size = Vector3.new({", ".join(f"{x:.3f}" for x in s)}){luz} }},')
    d = json.dumps(j, separators=(',', ':')).encode(); d += b' ' * (-len(d) % 4)
    open(f, 'wb').write(b'glTF' + struct.pack('<II', 2, 20 + len(d) + len(resto)) + struct.pack('<I', len(d)) + b'JSON' + d + resto)
open(raiz + '/src/shared/ModelInfo.luau', 'w').write('-- Generado por modelos/ficha.py: centro y tamano de cada malla de Blender, en studs.\nreturn {\n' + '\n'.join(L) + '\n}\n'); print(len(L), 'mallas')
