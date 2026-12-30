"""Spectators and courtside staff from MPFB (MakeHuman, CC0).
blender -b --python people.py -- crowd <n> <out_dir>     three poses, two levels of detail, colours per vertex
blender -b --python people.py -- staff <name> <out_dir>  rigged GLB"""
import bpy, sys, os, json, math
import numpy as np
from mathutils import Vector, Matrix
from bl_ext.blender_org.mpfb.services.humanservice import HumanService
from bl_ext.blender_org.mpfb.services.targetservice import TargetService
from bl_ext.blender_org.mpfb.services.locationservice import LocationService
mode, who, out = sys.argv[sys.argv.index("--") + 1:][:3]
os.makedirs(out, exist_ok=True)
#            gender age weight height race(as,af,ca) skin hair clothes
C = [(1, .5, .5, .55, (0, 0, 1), "young_caucasian_male", "short02", ["male_casualsuit01"]),
     (1, .6, .6, .5, (0, 1, 0), "middleage_african_male", "afro01", ["male_casualsuit02"]),
     (0, .5, .45, .5, (0, 0, 1), "young_caucasian_female", "ponytail01", ["female_casualsuit01"]),
     (1, .7, .62, .5, (0, 0, 1), "middleage_caucasian_male", "short04", ["male_casualsuit04"]),
     (0, .5, .5, .5, (1, 0, 0), "young_asian_female", "bob01", ["female_casualsuit02"]),
     (1, .5, .45, .55, (1, 0, 0), "young_asian_male", "short01", ["male_casualsuit05"]),
     (0, .6, .55, .5, (0, 1, 0), "young_african_female", "braid01", ["female_casualsuit01"]),
     (1, .5, .55, .55, (.2, .3, .5), "young_caucasian_male2", "short03", ["male_casualsuit06"])]
ST = dict(coach=(1, .65, .52, .6, (0, 0, 1), "middleage_caucasian_male", "short04", ["male_elegantsuit01", "shoes02"]),
          official=(1, .6, .5, .55, (0, 0, 1), "middleage_caucasian_male", "short02", ["namuhekam_male_polo_shirt", "toigo_wool_pants", "shoes02"]),
          crew=(1, .55, .55, .55, (0, 1, 0), "middleage_african_male", "short03", ["male_worksuit01", "shoes03"]))
g, age, weight, height, race, skin, hair, clothes = C[int(who)] if mode == "crowd" else ST[who]
DATA = LocationService.get_user_data()
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
m = TargetService.get_default_macro_info_dict(); m.update(gender=float(g), age=age, muscle=.5, weight=weight, height=height, proportions=.6)
m["race"] = dict(asian=race[0], african=race[1], caucasian=race[2])
body = HumanService.create_human(mask_helpers=True, detailed_helpers=True, extra_vertex_groups=True, feet_on_ground=True, scale=.1, macro_detail_dict=m)
rig = HumanService.add_builtin_rig(body, "game_engine")
def folder(kind, sub):
    d = os.path.join(DATA, kind, sub); return d if os.path.isdir(d) else None
parts = []
def add(kind, sub, atype):
    d = folder(kind, sub)
    if not d: print("MISSING", kind, sub); return
    f = [x for x in os.listdir(d) if x.endswith(".mhclo")][0]
    o = HumanService.add_mhclo_asset(os.path.join(d, f), body, asset_type=atype, subdiv_levels=0, material_type="MAKESKIN"); o["dir"] = d; o["kind"] = kind; parts.append(o)
add("hair", hair, "Hair")
for c in clothes: add("clothes", c, "Clothes")
add("eyes", "low-poly", "Eyes")
def mhmat(d):
    f = [x for x in os.listdir(d) if x.endswith(".mhmat")]
    for l in open(os.path.join(d, f[0]), encoding="utf8", errors="ignore") if f else []:
        if l.strip().lower().startswith("diffusetexture"): return os.path.normpath(os.path.join(d, l.split(None, 1)[1].strip()))
body["tex"] = mhmat(folder("skins", skin)); body["kind"] = "body"
for o in parts: o["tex"] = (os.path.join(DATA, "eyes", "materials", "brown_eye.png") if o["kind"] == "eyes" else mhmat(o["dir"])) or ""
def bake(o):
    bpy.context.view_layer.objects.active = o
    for x in bpy.context.selected_objects: x.select_set(False)
    o.select_set(True)
    if o.data.shape_keys: bpy.ops.object.shape_key_remove(all=True, apply_mix=True)
    for k in list(o.modifiers):
        if k.type == "SUBSURF": o.modifiers.remove(k)
        elif k.type != "ARMATURE": bpy.ops.object.modifier_apply(modifier=k.name)
allp = [body] + parts
for o in allp: bake(o)
top = max((o.matrix_world @ v.co).z for o in allp for v in o.data.vertices); print("INFO height", round(top, 2), [(o["kind"], len(o.data.polygons), os.path.basename(o["tex"])) for o in allp])
if mode == "staff":
    for o in allp:
        im = bpy.data.images.load(o["tex"]); lim = 1024; mx = max(im.size)
        if mx > lim: im.scale(int(im.size[0] * lim / mx), int(im.size[1] * lim / mx))
        im.pack(); mt = bpy.data.materials.new(o["kind"]); mt.use_nodes = True; t = mt.node_tree; n = t.nodes.new("ShaderNodeTexImage"); n.image = im; p = t.nodes["Principled BSDF"]
        t.links.new(n.outputs[0], p.inputs["Base Color"]); p.inputs["Roughness"].default_value = .8
        if o["kind"] in ("hair", "eyes", "clothes"): t.links.new(n.outputs[1], p.inputs["Alpha"])
        o.data.materials.clear(); o.data.materials.append(mt); o.name = o["kind"].capitalize()
        names = {b.name for b in rig.data.bones}
        for vg in list(o.vertex_groups):
            if vg.name not in names: o.vertex_groups.remove(vg)
        for p in o.data.polygons: p.use_smooth = True
        if not any(k.type == "ARMATURE" for k in o.modifiers): o.modifiers.new("A", "ARMATURE").object = rig
    for x in bpy.data.objects: x.select_set(x in allp or x == rig)
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, who + ".glb"), export_format="GLB", use_selection=True, export_animations=False, export_yup=True, export_skins=True)
    sys.exit(0)
# ---- crowd
PIX = {}
def pixels(path):
    if path not in PIX:
        im = bpy.data.images.load(path); a = np.empty(im.size[0] * im.size[1] * 4, "f4"); im.pixels.foreach_get(a); PIX[path] = a.reshape(im.size[1], im.size[0], 4)
    return PIX[path]
def colours(o):
    """Average texture colour of each face, spread to its corners."""
    px = pixels(o["tex"]); h, w = px.shape[:2]; me = o.data; uv = np.empty(len(me.loops) * 2, "f4"); me.uv_layers.active.data.foreach_get("uv", uv); uv = uv.reshape(-1, 2) % 1
    at = lambda q: px[(q[:, 1] * (h - 1)).astype(int), (q[:, 0] * (w - 1)).astype(int)]
    col = at(uv).copy(); a = np.zeros((len(me.loops), 4), "f4")
    for p in me.polygons:
        l = list(p.loop_indices); c = uv[l].mean(0); s = at(np.concatenate([uv[l] * .5 + c * .5, uv[l] * .85 + c * .15, c[None]]))
        s = s[s[:, 3] > .4] if (s[:, 3] > .4).any() else s; a[l] = np.concatenate([s[:, :3].mean(0), [1]])
    k = o.data.attributes.new("Tone", "FLOAT_COLOR", "CORNER"); k.data.foreach_set("color", a.ravel())
for o in allp: colours(o)
pb = rig.pose.bones
def aim(b, d):
    bpy.context.view_layer.update(); p = pb[b]; M = rig.matrix_world @ p.matrix; cur = (M.to_3x3() @ Vector((0, 1, 0))).normalized(); r = cur.rotation_difference(Vector(d).normalized()).to_matrix().to_4x4()
    t = M.to_translation(); p.matrix = rig.matrix_world.inverted() @ Matrix.Translation(t) @ r @ Matrix.Translation(-t) @ M; bpy.context.view_layer.update()
def pose(k):
    for p in pb: p.matrix_basis = Matrix.Identity(4)
    for s, x in (("l", 1), ("r", -1)):
        if k < 2: aim("thigh_" + s, (.13 * x, -1, -.06)); aim("calf_" + s, (.03 * x, .06, -1)); aim("foot_" + s, (.1 * x, -1, -.45))
        a = [((.22 * x, -.28, -1), (-.28 * x, -1, -.12)), ((.32 * x, -.55, -.8), (-.80 * x, -.75, .55)), ((.55 * x, -.15, .9), (.05 * x, -.2, 1))][k]
        aim("upperarm_" + s, a[0]); aim("lowerarm_" + s, a[1]); aim("hand_" + s, a[1])
    if k < 2:
        aim("spine_01", (0, -.12, 1))
def lod(target):
    dup = []
    tot = sum(len(o.data.loop_triangles) or sum(len(p.vertices) - 2 for p in o.data.polygons) for o in allp if o["kind"] != "eyes")
    for o in allp:
        if o["kind"] == "eyes": continue
        d = o.copy(); d.data = o.data.copy(); bpy.context.collection.objects.link(d); n = sum(len(p.vertices) - 2 for p in d.data.polygons)
        if not any(k.type == "ARMATURE" for k in d.modifiers): d.modifiers.new("A", "ARMATURE").object = rig
        r = min(1, target * {"body": .42, "hair": .16, "clothes": .42}[o["kind"]] / n / (1 if o["kind"] != "clothes" else sum(q["kind"] == "clothes" for q in allp)))
        k = d.modifiers.new("D", "DECIMATE"); k.ratio = r; bpy.context.view_layer.objects.active = d
        with bpy.context.temp_override(object=d, active_object=d): bpy.ops.object.modifier_move_to_index(modifier="D", index=0); bpy.ops.object.modifier_apply(modifier="D")
        dup.append(d)
    P, N, col = [[], [], []], [[], [], []], []
    for k in range(3):
        pose(k); dg = bpy.context.evaluated_depsgraph_get(); dg.update()
        for d in dup:
            e = d.evaluated_get(dg); me = e.to_mesh(); me.calc_loop_triangles(); mw = np.array(d.matrix_world)
            co = np.empty(len(me.vertices) * 3, "f4"); me.vertices.foreach_get("co", co); co = co.reshape(-1, 3) @ mw[:3, :3].T + mw[:3, 3]
            no = np.empty(len(me.vertices) * 3, "f4"); me.vertices.foreach_get("normal", no); no = no.reshape(-1, 3)
            tv = np.array([t.vertices[:] for t in me.loop_triangles]).ravel(); tl = np.array([t.loops[:] for t in me.loop_triangles]).ravel()
            P[k].append(co[tv]); N[k].append(no[tv])
            if k == 0:
                c = np.empty(len(me.loops) * 4, "f4"); me.attributes["Tone"].data.foreach_get("color", c); c = c.reshape(-1, 4)[tl]
                c[:, 3] = {"body": 0, "hair": .33, "clothes": 1}[d["kind"]]; col.append(c)
            e.to_mesh_clear()
    P = [np.concatenate(x) for x in P]; N = [np.concatenate(x) for x in N]; col = np.concatenate(col)
    for k in range(3):      # feet on the ground at the origin
        z = P[k][:, 2].min(); low = P[k][P[k][:, 2] < z + .12]; P[k] = P[k] - [0, low[:, 1].mean(), z]
    waist = np.quantile(P[2][:, 2], .5) * 0 + top * .55
    shirt = (col[:, 3] > .9) & (P[2][:, 2] > waist); col[:, 3] = np.where(shirt, 1, np.where(col[:, 3] > .9, .66, col[:, 3]))
    Y = lambda a: np.stack([a[:, 0], a[:, 2], -a[:, 1]], 1)
    full = np.concatenate([Y(p) for p in P] + [Y(n) for n in N] + [col], 1); key = np.round(full, 3); _, i, inv = np.unique(key, axis=0, return_index=True, return_inverse=True)
    v = full[i]
    for d in dup: bpy.data.objects.remove(d)
    return v, inv.ravel()
blob = b""; meta = []
for t in (2600, 700):
    v, idx = lod(t); print("LOD", len(idx) // 3, "tris", len(v), "verts")
    meta.append(dict(verts=len(v), idx=len(idx), at=len(blob))); q = np.concatenate([np.clip(v[:, :9] * 12000, -32767, 32767), v[:, 9:18] * 32767], 1).round().astype("<i2")
    c = (np.clip(v[:, 18:], 0, 1) * 255).round().astype("u1"); blob += q.tobytes() + c.tobytes() + idx.astype("<u2").tobytes(); blob += b"\0" * (-len(blob) % 4)
h = json.dumps(meta).encode(); h += b" " * (-len(h) % 4); open(os.path.join(out, f"fan{who}.bin"), "wb").write(np.uint32(len(h)).tobytes() + h + blob)
