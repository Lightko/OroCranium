"""Run with portable Blender. Normalise the University of Dundee tooth models into specimen GLBs.

Each specimen is joined into one object, its texture colours baked into vertex colours, centred,
scaled to a common height, simplified when heavy, and exported to app/assets/specimens/<id>.glb.
The specimen list with Russian titles and short descriptions is written to specimens.json.
"""
import bpy
import json
import pathlib
from mathutils import Matrix, Vector

ROOT = pathlib.Path(__file__).resolve().parents[1]
SRC = ROOT / 'assets/source/dundee/models'
OUT = ROOT / 'app/assets/specimens'
OUT.mkdir(parents=True, exist_ok=True)
HEIGHT = 2.4
MAX_TRIS = 90000

# Sketchfab title, id, group, FDI, Russian title, description (draft for instructor review)
SPECIMENS = [
    ('Maxillary Left Central Incisor', 'u21', 'permanent', '21', 'Верхний центральный резец',
     'Самый широкий резец. Коронка лопатообразная, режущий край прямой. Один конический корень.'),
    ('Maxillary Lateral Incisor', 'u22', 'permanent', '22', 'Верхний боковой резец',
     'Меньше центрального, режущие углы закруглены. Один корень. Часто встречаются аномалии: шиловидная форма или отсутствие зуба.'),
    ('Maxillary Canine', 'u23', 'permanent', '23', 'Верхний клык',
     'Самый длинный корень в зубном ряду. Режущий край образует один бугорок с двумя скатами. Участвует в клыковом ведении нижней челюсти.'),
    ('Maxillary First Premolar', 'u24', 'permanent', '24', 'Верхний первый премоляр',
     'Два бугорка — щёчный и нёбный. Обычно два корня (щёчный и нёбный) или раздвоенный корень.'),
    ('Maxillary Second Premolar', 'u25', 'permanent', '25', 'Верхний второй премоляр',
     'Щёчный и нёбный бугорки почти одинаковы. Как правило, один корень.'),
    ('Maxillary First Molar', 'u26', 'permanent', '26', 'Верхний первый моляр',
     'Четыре бугорка, самый крупный — мезиально-нёбный. Три корня: два щёчных и нёбный.'),
    ('Maxillary First Molar with Cusp of Carabelli', 'u26c', 'permanent', '26', 'Верхний первый моляр — бугорок Карабелли',
     'Вариант строения: дополнительный бугорок Карабелли на нёбной поверхности мезиально-нёбного бугорка.'),
    ('Maxillary First Molar with Two Root Canals', 'u26m', 'permanent', '26', 'Верхний первый моляр — два канала',
     'Вариант строения с двумя каналами в мезиально-щёчном корне; учитывается при эндодонтическом лечении.'),
    ('Maxillary Second Molar', 'u27', 'permanent', '27', 'Верхний второй моляр',
     'Меньше первого моляра; дистально-нёбный бугорок уменьшен или отсутствует. Три корня, часто сближенные.'),
    ('Maxillary Third Molar', 'u28', 'permanent', '28', 'Верхний третий моляр',
     'Зуб мудрости. Форма очень вариабельна: бугорки и корни нередко сливаются.'),
    ('Mandibular Left Central Incisor', 'l31', 'permanent', '31', 'Нижний центральный резец',
     'Самый маленький зуб постоянного прикуса. Узкая коронка, прямой режущий край, один уплощённый корень.'),
    ('Mandibular Left Lateral Incisor', 'l32', 'permanent', '32', 'Нижний боковой резец',
     'Немного крупнее центрального. Один корень, уплощённый в мезиодистальном направлении.'),
    ('Mandibular Left Canine', 'l33', 'permanent', '33', 'Нижний клык',
     'Меньше и уже верхнего клыка. Один длинный корень, иногда раздвоенный.'),
    ('Mandibular First Premolar', 'l34', 'permanent', '34', 'Нижний первый премоляр',
     'Крупный щёчный и маленький язычный бугорок. Один корень.'),
    ('Mandibular Left Second Premolar', 'l35', 'permanent', '35', 'Нижний второй премоляр',
     'Два или три бугорка — язычный бугорок может быть разделён. Один корень.'),
    ('Mandibular First Molar', 'l36', 'permanent', '36', 'Нижний первый моляр',
     'Пять бугорков: три щёчных и два язычных. Два корня — мезиальный и дистальный.'),
    ('Mandibular Second Molar', 'l37', 'permanent', '37', 'Нижний второй моляр',
     'Четыре бугорка, фиссуры образуют крест. Два корня, более сближенные, чем у первого моляра.'),
    ('Primary upper left central incisor (FDI 61)', 'p61', 'primary', '61', 'Временный верхний центральный резец',
     'Коронка шире своей высоты; корень длинный относительно коронки.'),
    ('Primary upper left lateral incisor (FDI 62)', 'p62', 'primary', '62', 'Временный верхний боковой резец',
     'Меньше и уже временного центрального резца.'),
    ('Primary upper left canine (FDI 63)', 'p63', 'primary', '63', 'Временный верхний клык',
     'Острый бугорок, длинный корень.'),
    ('Primary upper left first molar (FDI 64)', 'p64', 'primary', '64', 'Временный верхний первый моляр',
     'Обычно три бугорка; три тонких, широко расходящихся корня.'),
    ('Primary upper left second molar (FDI 65)', 'p65', 'primary', '65', 'Временный верхний второй моляр',
     'По форме напоминает постоянный первый моляр, может иметь бугорок Карабелли. Три корня.'),
    ('Primary lower left central incisor (FDI 71)', 'p71', 'primary', '71', 'Временный нижний центральный резец',
     'Самый маленький временный зуб.'),
    ('Primary lower left lateral Incisor (FDI 72)', 'p72', 'primary', '72', 'Временный нижний боковой резец',
     'Немного крупнее временного центрального резца.'),
    ('Primary lower left canine (FDI 73)', 'p73', 'primary', '73', 'Временный нижний клык',
     'Коронка уже, чем у временного верхнего клыка.'),
    ('Primary lower left first molar (FDI 74)', 'p74', 'primary', '74', 'Временный нижний первый моляр',
     'Своеобразная форма с выраженным мезиальным пришеечным валиком. Два корня.'),
    ('Primary lower left second molar (FDI 75)', 'p75', 'primary', '75', 'Временный нижний второй моляр',
     'Пять бугорков, напоминает постоянный первый моляр. Два широко расходящихся корня — между ними лежит зачаток постоянного зуба.'),
    ('Permanent Dentition', 'set', 'set', '', 'Постоянный зубной ряд',
     'Полный постоянный прикус верхней и нижней челюсти.'),
    ('Maxilla and Palatine', 'maxilla', 'set', '', 'Верхняя челюсть и нёбная кость',
     'Верхняя челюсть и нёбные кости с зубами верхнего ряда.'),
]


def bake_texture_colours(obj):
    """Copy each face corner's base-colour texture sample into a colour attribute; drop textures."""
    import numpy as np
    me = obj.data
    uv = me.uv_layers.active
    cols = np.ones((len(me.loops), 4), dtype=np.float32)
    cache = {}
    for slot, mat in enumerate(me.materials):
        image, tint = None, (1, 1, 1, 1)
        if mat and mat.use_nodes:
            bsdf = next((n for n in mat.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None)
            if bsdf:
                tint = tuple(bsdf.inputs['Base Color'].default_value)
                # Walk everything feeding Base Color (mix nodes, vertex-colour multiplies) to its image.
                stack = [l.from_node for l in bsdf.inputs['Base Color'].links]
                seen = set()
                while stack and image is None:
                    node = stack.pop(0)
                    if node.name in seen:
                        continue
                    seen.add(node.name)
                    if node.type == 'TEX_IMAGE' and node.image is not None:
                        image = node.image
                    for socket in node.inputs:
                        stack.extend(l.from_node for l in socket.links)
        loops = [li for p in me.polygons if p.material_index == slot for li in p.loop_indices]
        if not loops:
            continue
        if image is None or uv is None:
            cols[loops] = tint
            continue
        if image.name not in cache:
            # Reading 4K pixels directly crashes Blender here; a 1024 px copy is plenty for colour.
            if max(image.size) > 1024:
                factor = 1024 / max(image.size)
                image.scale(max(1, int(image.size[0] * factor)), max(1, int(image.size[1] * factor)))
            w, h = image.size
            px = np.empty(w * h * 4, dtype=np.float32)
            image.pixels.foreach_get(px)
            cache[image.name] = (px.reshape(h, w, 4), w, h)
        px, w, h = cache[image.name]
        uvs = np.empty(len(me.loops) * 2, dtype=np.float32)
        uv.data.foreach_get('uv', uvs)
        uvs = uvs.reshape(-1, 2)[loops] % 1.0
        x = np.clip((uvs[:, 0] * (w - 1)).astype(int), 0, w - 1)
        y = np.clip((uvs[:, 1] * (h - 1)).astype(int), 0, h - 1)
        cols[loops] = px[y, x]
    cols[:, 3] = 1.0
    # Created last: adding a layer reallocates mesh data and invalidates the UV reference above.
    attr = me.color_attributes.new('Col', 'FLOAT_COLOR', 'CORNER')
    attr.data.foreach_set('color', cols.ravel())
    me.color_attributes.active_color = attr
    mat = bpy.data.materials.new('specimen')
    me.materials.clear()
    me.materials.append(mat)


def context(obj, objs):
    return bpy.context.temp_override(object=obj, active_object=obj, selected_objects=objs,
                                     selected_editable_objects=objs)


import sys
only = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
folders = {(d / 'name.txt').read_text(encoding='utf-8'): d for d in SRC.iterdir() if (d / 'name.txt').exists()}
listing = ROOT / 'app/assets/specimens.json'
previous = {e['id']: e for e in json.loads(listing.read_text(encoding='utf-8'))} if listing.exists() else {}
catalog = []
for source_title, sid, group, fdi, title, desc in SPECIMENS:
    if only and sid not in only:
        if sid in previous:
            catalog.append(previous[sid])
        continue
    folder = folders[source_title]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(folder / 'scene.gltf'))
    meshes = [o for o in bpy.data.objects if o.type == 'MESH']
    worlds = {o.name: o.matrix_world.copy() for o in meshes}
    for o in meshes:
        o.data = o.data.copy()
        o.data.transform(worlds[o.name])
        o.parent = None
        o.matrix_world = Matrix.Identity(4)
    for o in [o for o in bpy.data.objects if o.type != 'MESH']:
        bpy.data.objects.remove(o, do_unlink=True)
    main = meshes[0]
    if len(meshes) > 1:
        with context(main, meshes):
            bpy.ops.object.join()
    bake_texture_colours(main)
    co = [v.co for v in main.data.vertices]
    lo = Vector([min(p[a] for p in co) for a in range(3)])
    hi = Vector([max(p[a] for p in co) for a in range(3)])
    centre = (lo + hi) / 2
    scale = HEIGHT / max(hi - lo)
    main.data.transform(Matrix.Diagonal((scale, scale, scale, 1)) @ Matrix.Translation(-centre))
    tris = sum(len(p.vertices) - 2 for p in main.data.polygons)
    if tris > MAX_TRIS:
        mod = main.modifiers.new('decimate', 'DECIMATE')
        mod.ratio = MAX_TRIS / tris
        with context(main, [main]):
            bpy.ops.object.modifier_apply(modifier=mod.name)
    main.name = sid
    bpy.ops.export_scene.gltf(filepath=str(OUT / (sid + '.glb')), export_format='GLB',
                              export_animations=False, export_cameras=False, export_lights=False,
                              export_yup=True, export_texcoords=False, export_materials='EXPORT',
                              export_vertex_color='ACTIVE')
    size = (hi - lo) * scale
    catalog.append(dict(id=sid, group=group, fdi=fdi, title=title, description=desc,
                        size=[size.x, size.z, size.y],
                        triangles=sum(len(p.vertices) - 2 for p in main.data.polygons),
                        source=(folder / 'name.txt').read_text(encoding='utf-8'),
                        url='https://sketchfab.com/3d-models/' + folder.name, licence='CC BY 4.0',
                        author='University of Dundee, School of Dentistry', status='draft'))
    print('SPECIMEN', sid, catalog[-1]['triangles'], flush=True)

(ROOT / 'app/assets/specimens.json').write_text(json.dumps(catalog, ensure_ascii=False, indent=1), encoding='utf-8')
print('SPECIMENS COMPLETE', len(catalog), flush=True)
