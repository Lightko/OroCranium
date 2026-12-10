"""Run with portable Blender. Clean, smooth, crop and export selectable head-and-neck GLBs.

Pipeline per source mesh:
  bake world matrix -> repair winding of mirrored (.l) copies -> weld split vertices ->
  drop authored split normals -> smooth shading -> optional subdivision -> crop planes.
Skin regions are rebuilt as one voxel-remeshed surface projected onto the source regions and
split back into regions afterwards, so neighbouring regions share positions and normals (no seams).
Muscles carry their principal fibre axis in a vertex colour for the runtime fibre shader.
"""
import bpy
import bmesh
import csv
import hashlib
import json
import re
import numpy as np
from mathutils import Matrix, Vector
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'app/assets'
OUT.mkdir(parents=True, exist_ok=True)
translations = {}
with (ROOT / 'assets/source/z-anatomy/Translations-PC.txt').open(encoding='utf-8-sig') as stream:
    for row in csv.reader(stream, delimiter=';'):
        if len(row) > 2:
            translations[row[0].strip().lower()] = row[2].strip()
ru_path = ROOT / 'app/labels_ru.json'
ru = json.loads(ru_path.read_text(encoding='utf-8')) if ru_path.exists() else {}

SOURCES = {'SkeletalSystem100.fbx': 'bones', 'Joints100.fbx': 'joints',
           'MuscularSystem100.fbx': 'muscles', 'CardioVascular41.fbx': 'arteries',
           'NervousSystem100.fbx': 'nerves', 'VisceralSystem100.fbx': 'organs',
           'LymphoidOrgans100.fbx': 'lymph', 'Regions of human body100.fbx': 'surface'}
SYSTEMS = ['bones', 'teeth', 'joints', 'muscles', 'fascia', 'arteries', 'veins', 'nerves',
           'organs', 'lymph', 'surface', 'cartilage']
SKIN_REGIONS = {
    'frontal region', 'parietal region', 'temporal region', 'occipital region',
    'infra-orbital region', 'buccal region', 'mental region', 'nasal region',
    'oral region', 'orbital region', 'parotideomasseteric region', 'mastoid region',
    'lateral region of neck', 'posterior region of neck', 'sternocleidomastoid region',
    'muscular triangle', 'carotid triangle', 'submandibular triangle', 'submental triangle',
    'helix', 'antihelix', 'antitragus', 'tragus', 'lobule of auricle', 'scapha',
    'crura of antihelix', 'cymba conchae', 'cavity of concha', 'concha of auricle',
    'intertragic incisure', 'auricular tubercle', 'fossa antihelica',
    'eminentia conchae', 'eminentia fossae triangularis', 'eminentia scaphae',
    'posterior auricular groove', 'anterior notch of auricle', 'apex of auricle',
    'philtrum', 'nasolabial sulcus', 'mentolabial sulcus', 'labial commissure',
    'angle of mouth', 'auricular region', 'eyebrow', 'triangular fossa',
    'tubercle of upper lip', 'zygomatic region',
    # Upper chest, shoulders and back close the bust instead of leaving a skin collar.
    'greater supraclavicular fossa', 'lesser supraclavicular fossa', 'infraclavicular fossa',
    'presternal region', 'pectoral region', 'deltopectoral triangle', 'deltoid region',
    'scapular region', 'interscapular region', 'vertebral region', 'lateral region of thorax'}
HAIR = {'eyelashes', 'hairs of eyebrow'}
EAR = ('auricle', 'helix', 'tragus', 'concha', 'scapha', 'antihelica', 'intertragic', 'triangular fossa',
       'auricular tubercle', 'eminentia', 'auricular groove')
CUT_Z, HALF_WIDTH, SCALE, LIFT = 1.37, .19, 10, 1.53
SKIN_VOXEL = .0014
# Subdivide coarse authored cages; dense meshes keep their geometry.
SUBDIVIDE_BELOW = {'muscles': 1400, 'fascia': 3000, 'organs': 2500, 'cartilage': 3000,
                   'joints': 900, 'lymph': 800, 'teeth': 1200}
FIBRE_SYSTEMS = ('muscles', 'fascia', 'joints')
catalog, removed = [], []


def base_name(name):
    return re.sub(r'\.[rl]$', '', name).strip()


def accept(name, default_system, lo, hi):
    if re.search(r'\.', name) and not re.search(r'\.[rl]$', name):
        return None
    if hi[2] < 1.39 or lo[2] > 1.74 or lo[0] > HALF_WIDTH or hi[0] < -HALF_WIDTH:
        return None
    lower = name.lower()
    clean = base_name(lower)
    if default_system == 'surface' and clean not in SKIN_REGIONS | HAIR:
        return None
    if lower.startswith('?') or 'nucleus' in lower or 'nuclei' in lower:
        return None
    if any(term in lower for term in ('cochle', 'semicircular', 'vestibul', 'tympanic membrane', 'malleus',
                                      'incus', 'stapes', 'utricle', 'saccule')):
        removed.append({'name': name, 'reason': 'inner-ear attribution boundary'})
        return None
    if clean in {'anterior horn of spinal cord', 'posterior horn of spinal cord', 'white matter of spinal cord'}:
        removed.append({'name': name, 'reason': 'upstream model licence unspecified'})
        return None
    # Terms match at word starts: plain substrings dropped e.g. 'Maxillary nerve' via 'axillary nerve'.
    if any(re.search(r'(^|[^a-z])' + re.escape(term), lower) for term in ('bronch', 'lung', 'pleura', 'adenohypophysis', 'neurohypophysis', 'pineal',
            'abdominal fascia', 'thoracis', 'intercostal', 'costarum', 'biceps', 'coracobrachialis',
            'subscapularis', 'infraspinatus', 'teres ', 'rhomboid', 'serratus', 'ascending part of trapezius',
            'glenohumeral', 'glenoid labrum', 'humeral', 'subacromial', 'subdeltoid', 'subtendinous',
            'fourth rib', 'third rib', 'second rib', 'vertebra t2', 'vertebra t3', 'vertebra t4',
            'disc t1-t2', 'disc t2-t3', 'disc t3-t4', 'costotransverse', 'head of rib',
            'median nerve', 'ulnar nerve', 'axillary nerve', 'pectoral nerve', 'brachial cutaneous', 'choroid plexus',
            'aortic arch', 'intrapulmonary', 'brachiocephalic nodes', 'thoracic nodes', 'prepericardial',
            'internal thoracic', 'lateral thoracic', 'axillary arter', 'axillary vein', 'accessory hemi',
            'pectoral branches', 'intertubercular', 'subcutaneous acromial', 'antebrachial',
            'glenohumeral', 'coracohumeral', 'tracheobronchial')):
        return None
    eye = default_system == 'nerves' and clean in ('cornea', 'sclera', 'iris', 'lens')
    if default_system == 'nerves' and not eye and not any(term in lower for term in (
            'nerve', 'gangli', 'plexus', 'spinal cord', 'sympathetic trunk', 'chorda tympani')):
        return None
    system = default_system
    if default_system == 'bones' and 'cartilage' in lower:
        system = 'cartilage'
    if eye:
        system = 'organs'
    if any(term in lower for term in ('incisor', 'canine', 'premolar', 'molar tooth')):
        system = 'teeth'
    if 'fascia' in lower or 'aponeurosis' in lower:
        system = 'fascia'
    if default_system == 'arteries' and any(term in lower for term in ('vein', 'venous', 'sinus', 'jugular')):
        system = 'veins'
    return system


def context(obj):
    return bpy.context.temp_override(object=obj, active_object=obj, selected_objects=[obj],
                                     selected_editable_objects=[obj])


def clean_mesh(obj, weld):
    """Weld split vertices, drop authored split normals and sharp flags, shade smooth."""
    me = obj.data
    if me.has_custom_normals:
        with context(obj):
            bpy.ops.mesh.customdata_custom_splitnormals_clear()
    for attr in ('sharp_edge', 'sharp_face'):
        if attr in me.attributes:
            me.attributes.remove(me.attributes[attr])
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=weld)
    bmesh.ops.dissolve_degenerate(bm, dist=weld * .1, edges=bm.edges)
    bm.to_mesh(me)
    bm.free()
    me.shade_smooth()


def subdivide(obj, levels):
    mod = obj.modifiers.new('subsurf', 'SUBSURF')
    mod.levels = levels
    mod.render_levels = levels
    mod.boundary_smooth = 'PRESERVE_CORNERS'
    mod.uv_smooth = 'NONE'
    with context(obj):
        bpy.ops.object.modifier_apply(modifier=mod.name)


def close_slits(bm):
    """Fill long, narrow holes left between remeshed regions; round openings (eyes, nostrils) stay."""
    border = {e for e in bm.edges if e.is_boundary}
    filled = 0
    while border:
        start = border.pop()
        loop, v = [start], start.verts[1]
        while True:
            nxt = next((e for e in v.link_edges if e in border), None)
            if nxt is None:
                break
            border.discard(nxt)
            loop.append(nxt)
            v = nxt.other_vert(v)
        verts = list({x for e in loop for x in e.verts})
        if len(verts) < 4:
            continue
        co = np.array([x.co[:] for x in verts])
        centre = co.mean(0)
        _, vec = np.linalg.eigh(np.cov((co - centre).T))
        uv = (co - centre) @ vec[:, 1:]
        order = np.argsort(np.arctan2(uv[:, 1], uv[:, 0]))
        poly = uv[order]
        area = abs(np.dot(poly[:, 0], np.roll(poly[:, 1], 1)) - np.dot(poly[:, 1], np.roll(poly[:, 0], 1))) / 2
        perimeter = sum(e.calc_length() for e in loop)
        if perimeter < .08 and area / (perimeter ** 2 + 1e-12) < .025:
            bmesh.ops.holes_fill(bm, edges=loop, sides=len(loop))
            filled += 1
    print('SKIN slits closed', filled, flush=True)


def decimate(obj, ratio):
    mod = obj.modifiers.new('decimate', 'DECIMATE')
    mod.ratio = ratio
    mod.use_collapse_triangulate = True
    with context(obj):
        bpy.ops.object.modifier_apply(modifier=mod.name)


def crop(obj):
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    for normal, point in [((0, 0, 1), (0, 0, CUT_Z)), ((1, 0, 0), (-HALF_WIDTH, 0, 0)),
                          ((-1, 0, 0), (HALF_WIDTH, 0, 0))]:
        bmesh.ops.bisect_plane(bm, geom=list(bm.verts) + list(bm.edges) + list(bm.faces),
                               dist=0.000001, plane_co=point, plane_no=normal,
                               clear_inner=True, clear_outer=False)
    alive = bool(bm.faces)
    if alive:
        bm.to_mesh(obj.data)
    bm.free()
    return alive


def fibre_axis(obj):
    co = np.empty(len(obj.data.vertices) * 3)
    obj.data.vertices.foreach_get('co', co)
    co = co.reshape(-1, 3)
    co = co - co.mean(axis=0)
    _, vectors = np.linalg.eigh(co.T @ co)
    return Vector(vectors[:, -1]).normalized()


def store_axis(obj, axis):
    # glTF is Y-up: x, y, z -> x, z, -y. Stored as colour 0..1.
    gl = (axis.x, axis.z, -axis.y)
    color = tuple(c * .5 + .5 for c in gl) + (1.0,)
    attr = obj.data.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT')
    for item in attr.data:
        item.color = color
    obj.data.color_attributes.active_color = attr


def bounds(obj):
    points = [obj.matrix_world @ Vector(p) for p in obj.bound_box]
    return [min(p[a] for p in points) for a in range(3)], [max(p[a] for p in points) for a in range(3)]


def anchor_point(obj):
    """Surface vertex closest to the mesh centroid: a stable, on-surface label anchor."""
    co = np.empty(len(obj.data.vertices) * 3)
    obj.data.vertices.foreach_get('co', co)
    co = co.reshape(-1, 3)
    centre = co.mean(axis=0)
    best = co[np.argmin(((co - centre) ** 2).sum(axis=1))]
    return [float(best[0]), float(best[2]), float(-best[1])]


bpy.ops.wm.read_factory_settings(use_empty=True)
retained = {key: [] for key in SYSTEMS}
skin_parts = []
for filename, default_system in SOURCES.items():
    existing = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=str(ROOT / 'assets/source/z-anatomy/Resources/Models/FBX' / filename),
                             use_anim=False)
    imported = [item for item in bpy.data.objects if item not in existing]
    # Capture world matrices first: editing parents re-evaluates children's matrices.
    worlds = {obj.name: obj.matrix_world.copy() for obj in imported}
    candidates = []
    for obj in imported:
        if obj.type != 'MESH':
            continue
        lo, hi = bounds(obj)
        system = accept(obj.name, default_system, lo, hi)
        if system is not None:
            candidates.append((obj, system, worlds[obj.name]))
    for obj, _, _ in candidates:
        obj.parent = None
    for obj, system, world in candidates:
        name = obj.name
        obj.data = obj.data.copy()
        obj.data.transform(world)
        if world.determinant() < 0:
            # Mesh.transform keeps winding: mirrored copies would render inside-out.
            obj.data.flip_normals()
        obj.matrix_world = Matrix.Identity(4)
        sid = 's_' + hashlib.sha1((filename + ':' + name).encode()).hexdigest()[:12]
        obj['sid'], obj['source_name'], obj['source_file'], obj['system'] = sid, name, filename, system
        if system == 'surface' and base_name(name.lower()) not in HAIR:
            skin_parts.append(obj)
            continue
        clean_mesh(obj, 2e-5)
        tris = sum(len(p.vertices) - 2 for p in obj.data.polygons)
        if tris < SUBDIVIDE_BELOW.get(system, 0):
            subdivide(obj, 1)
        elif system in ('arteries', 'nerves') and tris > 1500:
            # Vessel and nerve tubes are densely tessellated; halving them is invisible.
            decimate(obj, .5)
        if not crop(obj):
            continue
        retained[system].append(obj)
    for obj in imported:
        if 'sid' not in obj:
            bpy.data.objects.remove(obj, do_unlink=True)

# One continuous skin. Source regions overlap and leave hairline gaps, so welding them creates
# folds. Instead: subdivide the welded regions, voxel-remesh them into one clean surface, keep its
# outer side, project it back onto the regions, and transfer region ids face by face.
ears = [o for o in skin_parts if any(t in base_name(o['source_name'].lower()) for t in EAR)
        and 'auricular region' not in o['source_name'].lower()]
skin_parts = [o for o in skin_parts if o not in ears]
for obj in ears:
    clean_mesh(obj, 2e-5)
    subdivide(obj, 2)
    if crop(obj):
        retained['surface'].append(obj)
# The muscle view keeps the external nose; a smooth copy of the original nasal regions is used
# there, because region borders cut from the remeshed skin are slightly jagged.
for obj in [o for o in skin_parts if base_name(o['source_name'].lower()) == 'nasal region']:
    nose = obj.copy()
    nose.data = obj.data.copy()
    bpy.context.scene.collection.objects.link(nose)
    for key, value in obj.items():
        nose[key] = value
    nose['sid'] = 's_' + hashlib.sha1((obj['source_file'] + ':' + obj['source_name'] + ':overlay').encode()).hexdigest()[:12]
    nose['overlay'] = 1
    clean_mesh(nose, 2e-5)
    subdivide(nose, 2)
    if crop(nose):
        retained['surface'].append(nose)
from mathutils.bvhtree import BVHTree
whole = bmesh.new()
for obj in skin_parts:
    whole.from_mesh(obj.data)
everything = BVHTree.FromBMesh(whole)
whole.free()
region_mats = []
flipped = []
for index, obj in enumerate(skin_parts):
    # An outward normal escapes the body; an inward one runs into the skin on the other side.
    polys = list(obj.data.polygons)
    step = max(1, len(polys) // 60)
    escape = 0
    for poly in polys[::step]:
        start = poly.center + poly.normal * 2e-4
        out_hit = everything.ray_cast(start, poly.normal, .25)[0] is not None
        in_hit = everything.ray_cast(poly.center - poly.normal * 2e-4, -poly.normal, .25)[0] is not None
        escape += (not out_hit) - (not in_hit)
    if escape < 0:
        obj.data.flip_normals()
        flipped.append(obj['source_name'])
    mat = bpy.data.materials.new('region_%d' % index)
    region_mats.append((mat, dict(obj.items())))
    obj.data.materials.clear()
    obj.data.materials.append(mat)
src = skin_parts[0]
with bpy.context.temp_override(active_object=src, object=src, selected_objects=skin_parts,
                               selected_editable_objects=skin_parts):
    bpy.ops.object.join()
clean_mesh(src, 4e-4)
subdivide(src, 2)
skin = src.copy()
skin.data = src.data.copy()
bpy.context.scene.collection.objects.link(skin)
skin.data.remesh_voxel_size = SKIN_VOXEL
with context(skin):
    bpy.ops.object.voxel_remesh()
bms = bmesh.new()
bms.from_mesh(src.data)
bms.normal_update()
bms.faces.ensure_lookup_table()
tree = BVHTree.FromBMesh(bms)
bm = bmesh.new()
bm.from_mesh(skin.data)


def drop_inner(bm):
    bm.normal_update()
    inner = [f for f in bm.faces if f.normal.dot(tree.find_nearest(f.calc_center_median())[1]) < 0]
    bmesh.ops.delete(bm, geom=inner, context='FACES')
    return len(inner)


dropped = drop_inner(bm)
for v in bm.verts:
    loc, n, idx, d = tree.find_nearest(v.co)
    if loc is not None and d < SKIN_VOXEL * 2.5:
        v.co = loc
for _ in range(6):
    bmesh.ops.smooth_vert(bm, verts=[v for v in bm.verts if not v.is_boundary], factor=.5,
                          use_axis_x=True, use_axis_y=True, use_axis_z=True)
bmesh.ops.holes_fill(bm, edges=bm.edges, sides=40)
close_slits(bm)
# Remove specks: small loose islands left from the inner shell.
seen = set()
for f in list(bm.faces):
    if f in seen or not f.is_valid:
        continue
    island, stack = [], [f]
    seen.add(f)
    while stack:
        g = stack.pop()
        island.append(g)
        for e in g.edges:
            for h in e.link_faces:
                if h not in seen:
                    seen.add(h)
                    stack.append(h)
    if len(island) < 400:
        bmesh.ops.delete(bm, geom=island, context='FACES')
bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
for f in bm.faces:
    f.material_index = bms.faces[tree.find_nearest(f.calc_center_median())[2]].material_index
    f.smooth = True
# Majority filter smooths the staircase along region borders.
for _ in range(4):
    updates = {}
    for f in bm.faces:
        votes = {}
        for e in f.edges:
            for g in e.link_faces:
                votes[g.material_index] = votes.get(g.material_index, 0) + 1
        best = max(votes, key=votes.get)
        if best != f.material_index and votes[best] >= 3:
            updates[f] = best
    for f, index in updates.items():
        f.material_index = index
bm.to_mesh(skin.data)
bm.free()
bms.free()
bpy.data.objects.remove(src, do_unlink=True)
decimate(skin, .45)
print('SKIN flipped regions', flipped, flush=True)
print('SKIN remeshed faces', len(skin.data.polygons), 'inner dropped', dropped, flush=True)
crop(skin)
me = skin.data
positions = np.empty(len(me.vertices) * 3)
me.vertices.foreach_get('co', positions)
positions = positions.reshape(-1, 3)
normals = np.empty(len(me.vertices) * 3)
me.vertices.foreach_get('normal', normals)
normals = normals.reshape(-1, 3)
faces_by_region = {}
for poly in me.polygons:
    faces_by_region.setdefault(poly.material_index, []).append(tuple(poly.vertices))
for slot, faces in faces_by_region.items():
    index = int(me.materials[slot].name.split('_')[1])
    used = sorted({v for face in faces for v in face})
    remap = {old: new for new, old in enumerate(used)}
    piece = bpy.data.meshes.new('skin_piece')
    piece.from_pydata(positions[used].tolist(), [], [[remap[v] for v in face] for face in faces])
    piece.shade_smooth()
    # Normals come from the welded whole, so borders between regions shade continuously.
    piece.normals_split_custom_set_from_vertices(normals[used].tolist())
    obj = bpy.data.objects.new('skin_piece', piece)
    bpy.context.scene.collection.objects.link(obj)
    for key, value in region_mats[index][1].items():
        obj[key] = value
    retained['surface'].append(obj)
bpy.data.objects.remove(skin, do_unlink=True)


def drop_node_blobs(obj):
    """Keep the vessel network; round blobs are Dundee's own nodes, ours are named separately."""
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    seen, doomed = set(), []
    for f in bm.faces:
        if f in seen:
            continue
        island, stack = [], [f]
        seen.add(f)
        while stack:
            g = stack.pop()
            island.append(g)
            for e in g.edges:
                for h in e.link_faces:
                    if h not in seen:
                        seen.add(h)
                        stack.append(h)
        co = np.array([v.co[:] for g in island for v in g.verts])
        spread = np.sqrt(np.maximum(np.linalg.eigvalsh(np.cov((co - co.mean(0)).T)), 0))[::-1]
        if spread[0] < .006 and spread[0] < 2.5 * max(spread[1], 1e-9):
            doomed.extend(island)
    bmesh.ops.delete(bm, geom=doomed, context='FACES')
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    bm.to_mesh(obj.data)
    bm.free()


# Lymphatic vessels are missing from Z-Anatomy. They come from the University of Dundee model
# (CC BY-NC-SA 4.0), registered to our skull by similarity ICP (tools/register_dundee.py).
DUNDEE = ROOT / 'assets/source/dundee/lymphatics'
DUNDEE_LYMPH = {'Object_45': 'Lymphatic vessels of face, parotid and occipital regions',
                'Object_46': 'Lymphatic vessels of floor of mouth and submandibular region',
                'Object_47': 'Lymphatic vessels of inferior deep cervical nodes',
                'Object_48': 'Lymphatic vessels of submental region',
                'Object_49': 'Lymphatic vessels along accessory nerve',
                'Object_50': 'Lymphatic vessels of submental region',
                'Object_51': 'Superficial lymphatic vessels of neck'}
if (DUNDEE / 'registration.json').exists():
    registration = Matrix(json.loads((DUNDEE / 'registration.json').read_text()))
    existing = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(DUNDEE / 'lymphatics_of_head_and_neck.glb'))
    imported = [o for o in bpy.data.objects if o not in existing]
    imported_names = [o.name for o in imported]
    worlds = {o.name: o.matrix_world.copy() for o in imported}
    merged = {}
    for obj in imported:
        if obj.type != 'MESH' or obj.name not in DUNDEE_LYMPH:
            continue
        obj.data = obj.data.copy()
        obj.data.transform(registration @ worlds[obj.name])
        obj.parent = None
        obj.matrix_world = Matrix.Identity(4)
        english = DUNDEE_LYMPH[obj.name]
        if english in merged:
            # Two small submental pieces form one selectable structure.
            with bpy.context.temp_override(active_object=merged[english], object=merged[english],
                                           selected_objects=[merged[english], obj],
                                           selected_editable_objects=[merged[english], obj]):
                bpy.ops.object.join()
            continue
        merged[english] = obj
    for english, obj in merged.items():
        drop_node_blobs(obj)
        clean_mesh(obj, 2e-5)
        if sum(len(p.vertices) - 2 for p in obj.data.polygons) > 6000:
            decimate(obj, .35)
        if not obj.data.polygons or not crop(obj):
            continue
        obj['sid'] = 's_' + hashlib.sha1(('dundee:' + english).encode()).hexdigest()[:12]
        obj['source_name'] = english
        obj['source_file'] = 'Dundee: Lymphatics of head and neck (CC BY-NC-SA 4.0)'
        obj['system'] = 'lymph'
        retained['lymph'].append(obj)
    for name in imported_names:
        obj = bpy.data.objects.get(name)
        if obj is not None and 'sid' not in obj:
            bpy.data.objects.remove(obj, do_unlink=True)

for system, objects in retained.items():
    mat = bpy.data.materials.new('mat_' + system)
    for obj in objects:
        name = obj['source_name']
        sid = obj['sid']
        if system in FIBRE_SYSTEMS:
            store_axis(obj, fibre_axis(obj))
        anchor = anchor_point(obj)
        obj.data.transform(Matrix.Diagonal((SCALE, SCALE, SCALE, 1)) @ Matrix.Translation((0, 0, -LIFT)))
        obj.name = sid
        obj.data.name = sid + '_mesh'
        obj.data.materials.clear()
        obj.data.materials.append(mat)
        clean = base_name(name)
        lower = clean.lower()
        side = 'r' if name.endswith('.r') else 'l' if name.endswith('.l') else ''
        russian = ru.get(clean, '')
        coords = [v.co for v in obj.data.vertices]
        center = [(min(p[a] for p in coords) + max(p[a] for p in coords)) / 2 for a in range(3)]
        side_corrected = False
        if side and abs(center[0]) > .05 and (side == 'l') != (center[0] > 0):
            # A few source objects carry the wrong suffix (e.g. the lateral TMJ ligament).
            side = 'l' if center[0] > 0 else 'r'
            side_corrected = True
        anchor = [anchor[0] * SCALE, (anchor[1] - LIFT) * SCALE, anchor[2] * SCALE]
        catalog.append(dict(id=sid, source_name=name, english=clean, ru=russian,
                            latin=translations.get(lower, ''), side=side, system=system,
                            center=[center[0], center[2], -center[1]], anchor=anchor,
                            triangles=sum(len(p.vertices) - 2 for p in obj.data.polygons),
                            source_file=obj['source_file'],
                            surface_default=system == 'surface' and (any(t in lower for t in EAR) or bool(obj.get('overlay'))),
                            overlay=bool(obj.get('overlay')),
                            side_corrected=side_corrected,
                            label_status='draft' if russian else 'source_only'))

for system, objects in retained.items():
    if not objects:
        continue
    bpy.ops.object.select_all(action='DESELECT')
    for obj in objects:
        obj.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / (system + '.glb')), export_format='GLB',
                              use_selection=True, export_animations=False, export_cameras=False,
                              export_lights=False, export_yup=True, export_normals=True,
                              export_tangents=False, export_texcoords=False,
                              export_vertex_color='ACTIVE' if system in FIBRE_SYSTEMS else 'NONE',
                              export_all_vertex_colors=False)
    print('EXPORTED', system, len(objects), flush=True)

(OUT / 'catalog.json').write_text(json.dumps(catalog, ensure_ascii=False, indent=1), encoding='utf-8')
(ROOT / 'docs/preparation-report.json').write_text(json.dumps(dict(structures=len(catalog),
    triangles=sum(e['triangles'] for e in catalog), removed=removed,
    systems={s: sum(e['system'] == s for e in catalog) for s in SYSTEMS},
    cut_plane_m=CUT_Z, width_m=HALF_WIDTH * 2, mirrored_winding_repaired=True,
    skin='regions subdivided, voxel-remeshed (1.4 mm), projected back, split into regions with shared normals',
    subdivide_below=SUBDIVIDE_BELOW, translation_status='draft, requires instructor review'),
    ensure_ascii=False, indent=2), encoding='utf-8')
print('PREPARATION COMPLETE', len(catalog), flush=True)
