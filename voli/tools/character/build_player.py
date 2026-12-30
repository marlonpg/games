"""Builds one volleyball athlete with MPFB (MakeHuman) and exports a GLB.
Run: blender -b --python build_player.py -- <variant> <out_dir> [preview.png]
Clothes are shells cut from the body itself, so they deform with it exactly."""
import bpy, bmesh, sys, os, math
from mathutils import Vector
from bl_ext.blender_org.mpfb.services.humanservice import HumanService
from bl_ext.blender_org.mpfb.services.targetservice import TargetService
from bl_ext.blender_org.mpfb.services.locationservice import LocationService

VARIANTS = {
    "a": dict(skin="young_caucasian_male", hair="short02", brow="eyebrow001", race=(0, 0, 1), muscle=.72, weight=.42),
    "b": dict(skin="young_african_male", hair="afro01", brow="eyebrow006", race=(0, 1, 0), muscle=.76, weight=.42),
    "c": dict(skin="young_asian_male", hair="short04", brow="eyebrow010", race=(1, 0, 0), muscle=.68, weight=.42),
    "d": dict(skin="young_caucasian_male2", hair="short01", brow="eyebrow008", race=(.15, .25, .6), muscle=.74, weight=.46),
}
args = sys.argv[sys.argv.index("--") + 1:]
name, out = args[0], args[1]
V = VARIANTS[name]
DATA = LocationService.get_user_data()

for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)

macro = TargetService.get_default_macro_info_dict()
macro.update(gender=1.0, age=.5, muscle=V["muscle"], weight=V["weight"], height=.72, proportions=.85)
macro["race"] = dict(asian=V["race"][0], african=V["race"][1], caucasian=V["race"][2])
body = HumanService.create_human(mask_helpers=True, detailed_helpers=True, extra_vertex_groups=True,
                                 feet_on_ground=True, scale=.1, macro_detail_dict=macro)
rig = HumanService.add_builtin_rig(body, "game_engine")
def asset(kind, folder, sub):
    d = os.path.join(DATA, folder, sub)
    f = [x for x in os.listdir(d) if x.endswith(".mhclo")][0]
    return HumanService.add_mhclo_asset(os.path.join(d, f), body, asset_type=kind, subdiv_levels=0, material_type="MAKESKIN")
parts = {
    "Eyes": asset("Eyes", "eyes", "low-poly"),
    "Brows": asset("Eyebrows", "eyebrows", V["brow"]),
    "Lashes": asset("Eyelashes", "eyelashes", "eyelashes01"),
    "Hair": asset("Hair", "hair", V["hair"]),
    "Shoes": asset("Clothes", "clothes", "shoes05"),
}

def bake(o):
    """Freeze shape keys and every modifier except the armature."""
    bpy.context.view_layer.objects.active = o
    for x in bpy.context.selected_objects: x.select_set(False)
    o.select_set(True)
    if o.data.shape_keys:
        bpy.ops.object.shape_key_remove(all=True, apply_mix=True)
    for m in list(o.modifiers):
        if m.type != "ARMATURE":
            if m.type == "SUBSURF": o.modifiers.remove(m)
            else: bpy.ops.object.modifier_apply(modifier=m.name)
bake(body)
for o in parts.values(): bake(o)

B = {b.name: (rig.matrix_world @ b.head_local, rig.matrix_world @ b.tail_local) for b in rig.data.bones}
BONES = set(B)
def along(bone, t): return B[bone][0].lerp(B[bone][1], t)
def axis(bone): return (B[bone][1] - B[bone][0]).normalized()

def weight_of(bm, o, names):
    lay = bm.verts.layers.deform.active
    idx = {o.vertex_groups[n].index for n in names if n in o.vertex_groups}
    return lambda v: sum(w for i, w in v[lay].items() if i in idx)

def cut(bm, sel, point, normal):
    """Clean edge loop on a plane through the selected faces."""
    faces = [f for f in bm.faces if sel(f)]
    geom = list({v for f in faces for v in f.verts}) + list({e for f in faces for e in f.edges}) + faces
    bmesh.ops.bisect_plane(bm, geom=geom, plane_co=point, plane_no=normal, dist=1e-5)

SIDES = ("l", "r")
def hull_radius(points, centre, direction):
    """Distance from centre to the convex outline of points, along direction."""
    from mathutils.geometry import convex_hull_2d
    h = [points[i] for i in convex_hull_2d(points)]; best = 0
    for a, b in zip(h, h[1:] + h[:1]):
        e = b - a; d = direction.x * e.y - direction.y * e.x
        if abs(d) < 1e-9: continue
        w = a - centre; t = (w.x * e.y - w.y * e.x) / d; k = (w.x * direction.y - w.y * direction.x) / d
        if t > 0 and -1e-4 <= k <= 1.0001: best = max(best, t)
    return best

def drape(verts, amount):
    """Hang cloth over hollows (spine, seat, chest) instead of clinging to them."""
    pts = [(v.co.copy(), v) for v in verts]
    for co, v in pts:
        a = amount(co)
        if a <= 0: continue
        ring = [Vector((q.x, q.y)) for q, _ in pts if abs(q.z - co.z) < .02]
        if len(ring) < 8: continue
        c = sum(ring, Vector((0, 0))) / len(ring); d = Vector((co.x, co.y)) - c
        if d.length < 1e-4: continue
        r = hull_radius(ring, c, d.normalized())
        if r > d.length:
            n = c + d.normalized() * (d.length + (r - d.length) * a); v.co.x, v.co.y = n

def shell(label, cuts, keep, offset, smooth, material, hang=None):
    o = body.copy(); o.data = body.data.copy(); o.name = label; o.data.name = label
    bpy.context.collection.objects.link(o)
    bm = bmesh.new(); bm.from_mesh(o.data)
    for group, p, n in cuts:
        w = weight_of(bm, o, group)
        cut(bm, lambda f: any(w(v) > .05 for v in f.verts), p, n)
    k = keep(bm, o)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if not k(f)], context="FACES")
    # Largest island only: drops stray scraps of the body.
    left = set(bm.faces); best = []
    islands = []
    while left:
        st = [left.pop()]; isl = [st[0]]
        while st:
            for e in st.pop().edges:
                for g in e.link_faces:
                    if g in left: left.discard(g); st.append(g); isl.append(g)
        islands.append(isl)
    big = max(len(i) for i in islands)
    bmesh.ops.delete(bm, geom=[f for i in islands if len(i) < big * .5 for f in i], context="FACES")
    bm.normal_update()
    base = {v: v.co.copy() for v in bm.verts}; nor = {v: v.normal.copy() for v in bm.verts}
    border = {v for v in bm.verts if v.is_boundary}
    for v in bm.verts: v.co += nor[v] * offset(v.co)
    if hang: drape([v for v in bm.verts if abs(v.co.x) < .23], hang)
    inner = [v for v in bm.verts if v not in border]
    # Rows next to a hem keep their width; smoothing them would purse the opening.
    near = {e.other_vert(v) for v in border for e in v.link_edges}
    near |= {e.other_vert(v) for v in near for e in v.link_edges}
    inner2 = [v for v in inner if v not in near]
    for _ in range(smooth):
        bmesh.ops.smooth_vert(bm, verts=inner2 if _ > 2 else inner, factor=.5, use_axis_x=True, use_axis_y=True, use_axis_z=True)
    # Hems: relax along the edge only, so they stay a clean ring.
    for _ in range(6):
        new = {v: sum((e.other_vert(v).co for e in v.link_edges if e.is_boundary), Vector()) / 2 for v in border
               if sum(e.is_boundary for e in v.link_edges) == 2}
        for v, c in new.items(): v.co = v.co.lerp(c, .5)
    # Never let smoothing pull cloth inside the skin.
    for v in inner:
        d = (v.co - base[v]).dot(nor[v]); m = offset(base[v]) * .55
        if d < m: v.co += nor[v] * (m - d)
    uv = bm.loops.layers.uv.active or bm.loops.layers.uv.new("UVMap")
    for f in bm.faces:
        for l in f.loops: l[uv].uv = (l.vert.co.x + .5, l.vert.co.z - 1.0)
    col = bm.loops.layers.color.new("Side")
    for f in bm.faces:
        for l in f.loops:
            l[col] = (1, 0, 0, 1) if l.vert.normal.y > 0 else (0, 0, 0, 1)
        f.smooth = True
    bm.to_mesh(o.data); bm.free()
    ca = o.data.color_attributes          # must be the active one, or the exporter writes a blank COLOR_0 first
    ca.active_color_index = ca.render_color_index = list(ca.keys()).index("Side")
    o.data.materials.clear(); o.data.materials.append(material)
    return o

def mat(n, c):
    m = bpy.data.materials.new(n); m.use_nodes = True
    p = m.node_tree.nodes["Principled BSDF"]; p.inputs["Base Color"].default_value = (*c, 1); p.inputs["Roughness"].default_value = .75
    m.use_backface_culling = False
    return m

hip = B["pelvis"][0].z
up = Vector((0, 0, 1))
sleeve, leg = .52, .60
neck = along("neck_01", -.12); neck_n = (axis("neck_01") + Vector((0, .55, 0))).normalized()
hem_j, waist = hip - .045, hip + .06
arms = lambda s: [f"upperarm_{s}", f"lowerarm_{s}"]
print("INFO hip %.3f height %.3f" % (hip, max((body.matrix_world @ v.co).z for v in body.data.vertices)))

def keep_jersey(bm, o):
    def ok(f):
        c = f.calc_center_median()
        for s in SIDES:
            if arm[s](f) and (c - along(f"upperarm_{s}", sleeve)).dot(axis(f"upperarm_{s}")) > 0: return False
        return c.z > hem_j and (c - neck).dot(neck_n) < 0 and not head(f)
    wa = {s: weight_of(bm, o, [n for n in BONES if n.endswith("_" + s) and n.split("_")[0] in
          ("upperarm", "lowerarm", "hand", "thumb", "index", "middle", "ring", "pinky")]) for s in SIDES}
    arm = {s: (lambda f, s=s: sum(wa[s](v) for v in f.verts) / len(f.verts) > .35) for s in SIDES}
    wh = weight_of(bm, o, ["head"]); head = lambda f: all(wh(v) > .6 for v in f.verts)
    return ok
torso = ["pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "clavicle_l", "clavicle_r", "thigh_l", "thigh_r"]
jersey = shell("Jersey", [(arms(s), along(f"upperarm_{s}", sleeve), axis(f"upperarm_{s}")) for s in SIDES]
    + [(torso, Vector((0, 0, hem_j)), up), (["neck_01", "spine_03", "clavicle_l", "clavicle_r"], neck, neck_n)],
    keep_jersey, lambda p: .013 + .016 * max(0, min(1, (hip + .38 - p.z) / .4)) + .010 * max(0, min(1, (abs(p.x) - .2) / .12)),
    10, mat("Jersey", (.05, .15, .5)), lambda p: max(0, min(1, (hip + .52 - p.z) / .3)) * .95)
def keep_shorts(bm, o):
    def ok(f):
        c = f.calc_center_median()
        if arm(f) or c.z > waist: return False
        return all((c - along(f"thigh_{s}", leg)).dot(axis(f"thigh_{s}")) < 0 for s in SIDES if (c.x > 0) == (along(f"thigh_{s}", .5).x > 0))
    w = weight_of(bm, o, [n for n in BONES if n.split("_")[0] in ("upperarm", "lowerarm", "hand", "thumb", "index", "middle", "ring", "pinky")])
    arm = lambda f: any(w(v) > .1 for v in f.verts)
    return ok
shorts = shell("Shorts", [([f"thigh_{s}"], along(f"thigh_{s}", leg), axis(f"thigh_{s}")) for s in SIDES]
    + [(torso, Vector((0, 0, waist)), up)], keep_shorts,
    lambda p: .010 + .020 * max(0, min(1, (hip - .02 - p.z) / .25)), 8, mat("Shorts", (.03, .05, .15)), lambda p: 1.0 if p.z > hip - .06 else 0)
pads = []
for s in SIDES:
    hi, lo = along(f"thigh_{s}", .84), along(f"calf_{s}", .17)
    def keep(bm, o, s=s, hi=hi, lo=lo):
        return lambda f: (f.calc_center_median().x > 0) == (hi.x > 0) and \
            (f.calc_center_median() - hi).dot(axis(f"thigh_{s}")) > 0 and (f.calc_center_median() - lo).dot(axis(f"calf_{s}")) < 0 and f.calc_center_median().z > lo.z - .1
    g = [f"thigh_{s}", f"calf_{s}"]
    pads.append(shell("Pad_" + s, [(g, hi, axis(f"thigh_{s}")), (g, lo, axis(f"calf_{s}"))], keep, lambda p: .011, 3, mat("Pads", (.02, .02, .02))))

# Remove skin that the kit always hides, with a margin at every opening.
bm = bmesh.new(); bm.from_mesh(body.data)
wa = {s: weight_of(bm, body, arms(s)) for s in SIDES}
wall = weight_of(bm, body, [n for n in BONES if n.split("_")[0] in ("lowerarm", "hand", "thumb", "index", "middle", "ring", "pinky", "head")])
hide = []
for f in bm.faces:
    c = f.calc_center_median()
    if any(wall(v) > .05 for v in f.verts): continue
    if all(v.co.z < B["foot_l"][0].z - .005 for v in f.verts): hide.append(f); continue   # feet are inside the shoes
    on_arm = [s for s in SIDES if sum(wa[s](v) for v in f.verts) / len(f.verts) > .35]
    if on_arm:
        s = on_arm[0]
        if (c - along(f"upperarm_{s}", sleeve - .22)).dot(axis(f"upperarm_{s}")) < 0: hide.append(f)
    elif c.z > hem_j:
        if (c - neck).dot(neck_n) < -.045: hide.append(f)
    elif all((c - along(f"thigh_{s}", leg - .2)).dot(axis(f"thigh_{s}")) < 0 for s in SIDES if (c.x > 0) == (along(f"thigh_{s}", .5).x > 0)):
        hide.append(f)
bmesh.ops.delete(bm, geom=hide, context="FACES"); bm.to_mesh(body.data); bm.free()

# Plain image materials: Godot assigns its own shaders by material name.
def image_mat(n, path, alpha=False):
    m = mat(n, (1, 1, 1)); t = m.node_tree; im = t.nodes.new("ShaderNodeTexImage"); im.image = bpy.data.images.load(path)
    mx = max(im.image.size); lim = 2048 if n == "Skin" else 1024
    if mx > lim: im.image.scale(int(im.image.size[0] * lim / mx), int(im.image.size[1] * lim / mx))
    if n == "Shoes":   # keep the colours, drop the printed markings
        w, h = im.image.size; im.image.scale(14, 14); im.image.scale(256, 256)
    im.image.pack()
    p = t.nodes["Principled BSDF"]; t.links.new(im.outputs[0], p.inputs["Base Color"])
    if alpha: t.links.new(im.outputs[1], p.inputs["Alpha"])
    return m
def texture_of(folder, sub, ext):
    d = os.path.join(DATA, folder, sub)
    f = [x for x in os.listdir(d) if x.endswith(ext)][0]
    for line in open(os.path.join(d, f), encoding="utf8", errors="ignore"):
        if line.strip().lower().startswith("diffusetexture"):
            return os.path.normpath(os.path.join(d, line.split(None, 1)[1].strip()))
tex = {"Skin": (body, "skins", V["skin"], 0), "Hair": (parts["Hair"], "hair", V["hair"], 1), "Brows": (parts["Brows"], "eyebrows", V["brow"], 1),
       "Lashes": (parts["Lashes"], "eyelashes", "eyelashes01", 1), "Shoes": (parts["Shoes"], "clothes", "shoes05", 0)}
for n, (o, folder, sub, a) in tex.items():
    o.data.materials.clear(); o.data.materials.append(image_mat(n, texture_of(folder, sub, ".mhmat"), a))
eye = os.path.join(DATA, "eyes", "materials", "brown_eye.png" if name in "bc" else "blue_eye.png")
parts["Eyes"].data.materials.clear(); parts["Eyes"].data.materials.append(image_mat("Eyes", eye, 1))
body.name = "Body"
for n, o in parts.items(): o.name = n
meshes = [body, jersey, shorts, *pads, *parts.values()]
for o in meshes:
    print("PART", o.name, len(o.data.vertices), "verts")
    for g in list(o.vertex_groups):
        if g.name not in BONES: o.vertex_groups.remove(g)
    for p in o.data.polygons: p.use_smooth = True
    if not any(m.type == "ARMATURE" for m in o.modifiers):
        o.modifiers.new("Armature", "ARMATURE").object = rig
    if o.parent is None: o.parent = rig
rig.name = "Rig"

for x in bpy.data.objects: x.select_set(x in meshes or x == rig)
os.makedirs(out, exist_ok=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(out, f"player_{name}.glb"), export_format="GLB", use_selection=True,
    export_animations=False, export_image_format="JPEG" if False else "AUTO", export_apply=False, export_yup=True, export_vertex_color="ACTIVE")
if len(args) > 2:
    sc = bpy.context.scene; sc.render.engine = "BLENDER_WORKBENCH"; sc.display.shading.light = "STUDIO"; sc.display.shading.color_type = "TEXTURE"; sc.display.shading.show_cavity = True
    cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); bpy.context.collection.objects.link(cam); sc.camera = cam
    cam.data.type = "ORTHO"; cam.data.ortho_scale = 2.2; sc.render.resolution_x = 700; sc.render.resolution_y = 900
    for i, (x, y) in enumerate(((0, -5), (3.5, 3.5))):
        cam.location = (x, y, 1.0); cam.rotation_euler = (Vector((0, 0, 1.0)) - cam.location).to_track_quat("-Z", "Y").to_euler()
        sc.render.filepath = args[2] + f"_{i}.png"; bpy.ops.render.render(write_still=True)
