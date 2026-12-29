"""The 3D side of the boss sprites. A boss file (widow.py) builds a figure with this kit and gives a pose for each
drawing. The kit puts everything on a real skeleton with keyframes (open the .blend and scrub the timeline), renders
what Aseprite needs, and saves it small in art/blender/out/. Then art/scripts/from3d.lua makes the pixel art.

All places are in pixels of the game: x to the front of the figure, y away from the camera, z up, (0,0,0) on the floor.

bash tools/boss.sh widow            everything: render, pixel art, import
bash tools/boss.sh widow look       only a few drawings, big, to judge the model
"""
import bpy, json, math, os, sys
import numpy as np
from mathutils import Matrix, Vector, noise

K = .1        # one pixel in Blender units
OVER = 4      # every pixel of the game is made of 4 x 4
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "out")
sin, cos, pi, sqrt = math.sin, math.cos, math.pi, math.sqrt

def V(*a): return Vector(a[0] if len(a) == 1 else a)
def ease(k): k = max(0., min(1., k)); return k * k * (3 - 2 * k)
def mix(a, b, k): return a + (b - a) * k
def clamp(v, a=0., b=1.): return max(a, min(b, v))

def bend(a, c, l1, l2, way):
    """The joint between two bones of these lengths, bent to the side `way`."""
    a, c, way = V(a), V(c), V(way); d = c - a; n = max(.01, min(d.length, l1 + l2 - .01)); u = d.normalized()
    k = (l1 * l1 - l2 * l2 + n * n) / (2 * n); h = sqrt(max(0, l1 * l1 - k * k)); w = way - u * way.dot(u)
    return a + u * k + (w.normalized() if w.length > 1e-5 else V(0, 0, 1)) * h

def keys(list_, t):
    """Values between key poses: [(time, {name: value}, "in" | "out" | "")]."""
    for (t0, a, _), (t1, b, how) in zip(list_, list_[1:]):
        if t <= t1:
            k = clamp((t - t0) / max(1e-6, t1 - t0)); k = k * k if how == "in" else (1 - (1 - k) ** 2 if how == "out" else ease(k))
            return {n: mix(a.get(n, 0.), b.get(n, 0.), k) for n in {*a, *b}}
    return dict(list_[-1][1])

def spline(p, n):
    """n points on a smooth curve through p (any number of columns)."""
    p = np.asarray(p, float); m = len(p) - 1; r = []
    for i in range(n):
        f = min(m - 1e-6, i / (n - 1) * m); a = int(f); f -= a
        q0, q1, q2, q3 = p[max(0, a - 1)], p[a], p[a + 1], p[min(m, a + 2)]
        r.append(.5 * (2 * q1 + (q2 - q0) * f + (2 * q0 - 5 * q1 + 4 * q2 - q3) * f * f + (3 * q1 - q0 - 3 * q2 + q3) * f ** 3))
    return np.array(r)

def frame(head, tail, ref, wide=1.):
    y = (V(tail) - V(head)); l = max(1e-4, y.length); y = y / l; r = V(ref); x = r - y * r.dot(y)
    x = x.normalized() if x.length > 1e-4 else y.orthogonal().normalized(); z = x.cross(y) * wide; x = x * wide
    return Matrix(((x.x, y.x * l, z.x, head[0]), (x.y, y.y * l, z.y, head[1]), (x.z, y.z * l, z.z, head[2]), (0, 0, 0, 1)))

class Figure:
    def __init__(self, name, cell, foot, anims, yaw=20., pitch=6., cols=8, zoom=1.):
        """cell: size of one drawing. foot: where (0,0,0) is in it. anims: {name: number of drawings}. zoom: an Elite is the same model, bigger."""
        self.zoom = zoom
        self.name, self.cell, self.foot, self.anims, self.yaw, self.pitch, self.cols = name, cell, foot, anims, yaw, pitch, cols
        self.rest, self.parts, self.mats, self.ramps, self.lamp, self.edges, self.live = {}, [], {}, [], None, {}, [] # lamp: a bone that carries a light. The game gets its place in each drawing
        bpy.ops.wm.read_factory_settings(use_empty=True)
        self.scene = bpy.context.scene

    # --- skeleton ---------------------------------------------------------------------------------------------
    def bones(self, pose):
        """pose: {bone: (head, tail), (head, tail, side) or (head, tail, side, how much thicker)}. This is how the figure stands while it is built."""
        self.rest = {n: self._full(b) for n, b in pose.items()}
    @staticmethod
    def _full(b): return (V(b[0]), V(b[1]), V(b[2]) if len(b) > 2 and b[2] else V(0, -1, .001))
    def at(self, bone, t=0., side=0., up=0.):
        """A point beside a bone: t along it (0 to 1), side and up in pixels."""
        h, e, r = self.rest[bone]; m = frame(h, e, r); return h + (e - h) * t + m.col[0].to_3d() * side + m.col[2].to_3d() * up

    # --- materials --------------------------------------------------------------------------------------------
    def mat(self, name, ramp, glow=0., bias=0., rough=(.35, .3), tex=(.5, .12), line=None, gain=1., etch=None, crack=None, shine=None, inner=None, edge=0., glowhot=False):
        """ramp: a list of colours in from3d.lua. rough: size and strength of bumps. tex: size and strength of spots.
        line: (axis, distance, strength) dark rings. glow: 0 to 1, shines without light.
        etch: (size, width, strength) engraved lines, like on old armor. crack: (size, width, ramp) lines that glow. How much: F.heat, 0 to 1, for each drawing.
        shine: (how sharp, strength) polished metal. inner: how bright the back of a cloth is. edge: from3d.lua makes the lit edge of each part brighter."""
        for q in (ramp, *(crack[2:3] if crack else ())):
            if q not in self.ramps: self.ramps.append(q)
        if edge: self.edges[self.ramps.index(ramp) + 1] = edge
        m = bpy.data.materials.new(name); m.use_nodes = True; t = m.node_tree; t.nodes.clear(); N = t.nodes; L = t.links
        def node(kind, **o):
            n = N.new("ShaderNode" + kind)
            for k, v in o.items(): setattr(n, k, v)
            return n
        def math_(op, a, b):
            n = node("Math", operation=op)
            for i, v in enumerate((a, b)):
                if isinstance(v, (int, float)): n.inputs[i].default_value = v
                else: L.new(v, n.inputs[i])
            return n.outputs[0]
        place = node("Attribute", attribute_name="rest").outputs["Vector"]
        def spots(size, detail=3.):
            n = node("TexNoise"); n.inputs["Scale"].default_value = size; n.inputs["Detail"].default_value = detail; L.new(place, n.inputs["Vector"]); return n.outputs[0]
        bump = node("Bump"); bump.inputs["Strength"].default_value = rough[1]; bump.inputs["Distance"].default_value = 1.; L.new(spots(rough[0] / K), bump.inputs["Height"]); normal = bump.outputs[0]
        diff = node("BsdfDiffuse"); diff.inputs["Color"].default_value = (1, 1, 1, 1); L.new(normal, diff.inputs["Normal"])
        s2r = node("ShaderToRGB"); L.new(diff.outputs[0], s2r.inputs[0]); sep = node("SeparateColor"); L.new(s2r.outputs[0], sep.inputs[0])
        dot = node("VectorMath", operation="DOT_PRODUCT"); L.new(normal, dot.inputs[0]); dot.inputs[1].default_value = self.sun_dir
        rim = node("VectorMath", operation="DOT_PRODUCT"); L.new(normal, rim.inputs[0]); rim.inputs[1].default_value = self.rim_dir
        ao = node("AmbientOcclusion", samples=8); ao.inputs["Distance"].default_value = 1.8; L.new(normal, ao.inputs["Normal"])
        key = math_("ADD", math_("MULTIPLY", math_("MAXIMUM", dot.outputs["Value"], 0.), .3), math_("MULTIPLY", sep.outputs[0], .5))
        v = math_("ADD", math_("MULTIPLY", key, gain), math_("MULTIPLY", math_("POWER", math_("MAXIMUM", rim.outputs["Value"], 0.), 2.), .2))
        v = math_("ADD", v, math_("MULTIPLY", math_("SUBTRACT", spots(tex[0] / K, 2.), .5), tex[1] * 2.2))
        if line:
            sp = node("SeparateXYZ"); L.new(place, sp.inputs[0]); q = math_("PINGPONG", sp.outputs["XYZ".index(line[0])], line[1] * K * .5)
            v = math_("SUBTRACT", v, math_("MULTIPLY", math_("LESS_THAN", q, .09), line[2]))
        if shine:
            half = node("VectorMath", operation="DOT_PRODUCT"); L.new(normal, half.inputs[0]); half.inputs[1].default_value = (self.sun_dir + self.view.col[2]).normalized()
            v = math_("ADD", v, math_("MULTIPLY", math_("MULTIPLY", math_("POWER", math_("MAXIMUM", half.outputs["Value"], 0.), shine[0]), shine[1]), math_("ADD", sep.outputs[0], .25)))
        if etch:
            q = math_("PINGPONG", math_("MULTIPLY", spots(etch[0] / K, 1.), 7.), .5); a = math_("LESS_THAN", q, etch[1]); b = math_("LESS_THAN", q, etch[1] * 2.2)
            v = math_("ADD", v, math_("SUBTRACT", math_("MULTIPLY", b, etch[2] * .55), math_("MULTIPLY", a, etch[2] * 1.55)))
        if inner is not None: v = math_("MULTIPLY", v, math_("SUBTRACT", 1., math_("MULTIPLY", node("NewGeometry").outputs["Backfacing"], 1. - inner)))
        v = math_("ADD", v, .1 + bias); v = math_("MULTIPLY", v, math_("ADD", math_("MULTIPLY", ao.outputs["AO"], .6), .4))
        info = node("ObjectInfo"); g = node("Group"); g.node_tree = self.out
        ident = node("CombineColor"); ident.inputs[0].default_value = (self.ramps.index(ramp) + 1) / 255.; L.new(math_("DIVIDE", info.outputs["Object Index"], 255.), ident.inputs[1]); ident.inputs[2].default_value = glow
        if glowhot: L.new(math_("MULTIPLY", node("Attribute", attribute_name="hot").outputs["Fac"], math_("ADD", math_("MULTIPLY", spots(tex[0] / K, 2.), 1.4), .3)), ident.inputs[2])
        if crack:
            wob = node("TexNoise"); wob.inputs["Scale"].default_value = crack[0] / K * 1.4; L.new(place, wob.inputs["Vector"]); add = node("VectorMath", operation="MULTIPLY_ADD"); L.new(wob.outputs[1], add.inputs[0]); add.inputs[1].default_value = (.5 * K / crack[0],) * 3; L.new(place, add.inputs[2])
            vor = node("TexVoronoi", feature="DISTANCE_TO_EDGE"); vor.inputs["Scale"].default_value = crack[0] / K; L.new(add.outputs[0], vor.inputs["Vector"])
            hot = node("Attribute", attribute_name="hot"); h = node("Value"); self.heats.append(h); wide = math_("MULTIPLY", math_("MULTIPLY", hot.outputs["Fac"], h.outputs[0]), math_("MULTIPLY", math_("ADD", spots(crack[0] * .5 / K, 1.), -.12), crack[1] * 2.6))
            on = math_("LESS_THAN", vor.outputs["Distance"], wide); g2 = math_("MULTIPLY", math_("ADD", math_("MULTIPLY", math_("SUBTRACT", 1., math_("DIVIDE", vor.outputs["Distance"], math_("ADD", wide, .0001))), .75), .3), on)
            L.new(math_("ADD", g2, glow), ident.inputs[2]); a, b = [(self.ramps.index(q) + 1) / 255. for q in (ramp, crack[2])]; L.new(math_("ADD", math_("MULTIPLY", on, b - a), a), ident.inputs[0])
        depth = math_("DIVIDE", math_("SUBTRACT", node("CameraData").outputs["View Z Depth"], 60.), 80.)
        light = node("CombineColor"); L.new(v, light.inputs[0]); L.new(depth, light.inputs[1])
        for i, s in enumerate((ident.outputs[0], light.outputs[0], normal)): L.new(s, g.inputs[i])
        o = node("OutputMaterial"); L.new(g.outputs[0], o.inputs[0]); self.mats[name] = m
        return name

    def stage(self):
        self.heats = []
        """Camera, light and the switch between the three pictures. Call it before mat()."""
        s = self.scene; a, b = math.radians(self.yaw), math.radians(self.pitch); w, h = self.cell
        back = V(sin(a) * cos(b), -cos(a) * cos(b), sin(b)); cam = bpy.data.objects.new("camera", bpy.data.cameras.new("camera")); s.collection.objects.link(cam); s.camera = cam
        q = (-back).to_track_quat("-Z", "Y"); m = q.to_matrix(); self.view = m
        right, up = m.col[0], m.col[1]
        cam.data.type = "ORTHO"; cam.data.sensor_fit = "HORIZONTAL"; cam.data.ortho_scale = w * K / self.zoom; cam.data.clip_end = 300
        cam.location = back * 100 + right * (w / 2 - self.foot[0]) * K / self.zoom + up * (self.foot[1] - h / 2) * K / self.zoom; cam.rotation_euler = q.to_euler()
        self.sun_dir = (m @ V(-.52, .68, .52)).normalized(); self.rim_dir = (m @ V(.92, .38, .05)).normalized()
        sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); s.collection.objects.link(sun); sun.data.energy = pi; sun.data.angle = .05; sun.rotation_euler = self.sun_dir.to_track_quat("Z", "Y").to_euler()
        s.world = bpy.data.worlds.new("dark"); s.world.use_nodes = True
        for n in s.world.node_tree.nodes:
            if n.type == "BACKGROUND": n.inputs[0].default_value = (0, 0, 0, 1)
        r = s.render; r.engine = "BLENDER_EEVEE"; r.resolution_x, r.resolution_y, r.resolution_percentage = w * OVER, h * OVER, 100; r.film_transparent = True; r.filter_size = .01
        r.image_settings.file_format = "PNG"; r.image_settings.color_mode = "RGBA"; r.image_settings.compression = 0; r.use_compositing = False; r.use_sequencer = False
        s.view_settings.view_transform = "Raw"
        g = self.out = bpy.data.node_groups.new("three pictures", "ShaderNodeTree")
        for n in ("ident", "light"): g.interface.new_socket(n, in_out="INPUT", socket_type="NodeSocketColor")
        g.interface.new_socket("normal", in_out="INPUT", socket_type="NodeSocketVector"); g.interface.new_socket("out", in_out="OUTPUT", socket_type="NodeSocketShader")
        N, L = g.nodes, g.links; i, o = N.new("NodeGroupInput"), N.new("NodeGroupOutput"); self.mode = N.new("ShaderNodeValue")
        dots = []
        for axis in (right, up, m.col[2]):
            d = N.new("ShaderNodeVectorMath"); d.operation = "DOT_PRODUCT"; L.new(i.outputs[2], d.inputs[0]); d.inputs[1].default_value = axis
            p = N.new("ShaderNodeMath"); p.operation = "MULTIPLY_ADD"; L.new(d.outputs["Value"], p.inputs[0]); p.inputs[1].default_value = .5; p.inputs[2].default_value = .5; dots.append(p.outputs[0])
        nor = N.new("ShaderNodeCombineColor"); [L.new(d, nor.inputs[k]) for k, d in enumerate(dots)]
        last = i.outputs[0]
        for k, c in ((.5, i.outputs[1]), (1.5, nor.outputs[0])):
            t = N.new("ShaderNodeMath"); t.operation = "GREATER_THAN"; L.new(self.mode.outputs[0], t.inputs[0]); t.inputs[1].default_value = k
            x = N.new("ShaderNodeMix"); x.data_type = "RGBA"; L.new(t.outputs[0], x.inputs[0]); L.new(last, x.inputs[6]); L.new(c, x.inputs[7]); last = x.outputs[2]
        e = N.new("ShaderNodeEmission"); L.new(last, e.inputs[0]); L.new(e.outputs[0], o.inputs[0])

    # --- shapes. bind: a bone, or a list of bones the shape bends along ---------------------------------------
    def mesh(self, name, verts, faces, mat, bind, along=None, smooth=True, soft=0, crumple=None):
        """crumple: (size, depth) pushes the surface in and out, for flesh, bark and old cloth."""
        me = bpy.data.meshes.new(name); v = [V(p) for p in verts]
        me.from_pydata([p * K for p in v], [], faces); me.materials.append(self.mats[mat]); me.shade_smooth() if smooth else None
        ob = bpy.data.objects.new(name, me); self.scene.collection.objects.link(ob); self.parts.append(ob); ob.pass_index = (len(self.parts) - 1) % 215 + 1
        if isinstance(bind, str): ob.vertex_groups.new(name=bind).add(range(len(v)), 1., "REPLACE")
        else:
            groups = [ob.vertex_groups.new(name=b) for b in bind]; n = len(bind)
            for i, t in enumerate(along):
                f = clamp(t * n - .5, 0, n - 1); a = min(n - 1, int(f)); k = ease(f - a)
                groups[a].add([i], 1 - k, "REPLACE")
                if k > 0 and a + 1 < n: groups[a + 1].add([i], k, "REPLACE")
        bpy.context.view_layer.objects.active = ob
        import bmesh
        b = bmesh.new(); b.from_mesh(me); bmesh.ops.recalc_face_normals(b, faces=b.faces); b.to_mesh(me); b.free()
        if soft: m = ob.modifiers.new("soft", "SUBSURF"); m.levels = m.render_levels = soft
        if crumple:
            t = bpy.data.textures.new(name, "CLOUDS"); t.noise_scale = crumple[0] * K; t.noise_depth = 2
            m = ob.modifiers.new("crumple", "DISPLACE"); m.texture = t; m.strength = crumple[1] * K; m.mid_level = .5; m.texture_coords = "LOCAL"
        a = me.attributes.new("rest", "FLOAT_VECTOR", "POINT"); a.data.foreach_set("vector", np.array([p * K for p in v], dtype=np.float32).ravel())
        return ob

    def warm(self, h):
        for n in self.heats: n.outputs[0].default_value = h

    def hot(self, ob, values):
        """How much of the glowing cracks each point shows."""
        a = ob.data.attributes.new("hot", "FLOAT", "POINT"); a.data.foreach_set("value", np.array(values, np.float32)); return ob

    def sheet(self, name, make, nu, nv, mat, hole=None):
        """Cloth or fire that is shaped anew for each drawing. make(pose, u, v) gives a point, u and v from 0 to 1. hole(u, v): True where it is torn."""
        grid = [(i / nu, j / nv) for i in range(nu + 1) for j in range(nv + 1)]; W = nv + 1
        faces = [(i * W + j, (i + 1) * W + j, (i + 1) * W + j + 1, i * W + j + 1) for i in range(nu) for j in range(nv) if not (hole and hole((i + .5) / nu, (j + .5) / nv))]
        me = bpy.data.meshes.new(name); me.from_pydata([V(u * nu * 3, v * nv * 3, 0) * K for u, v in grid], [], faces); me.materials.append(self.mats[mat]); me.shade_smooth()
        ob = bpy.data.objects.new(name, me); self.scene.collection.objects.link(ob); self.count = getattr(self, "count", 0) + 1; ob.pass_index = 256 - self.count
        a = me.attributes.new("rest", "FLOAT_VECTOR", "POINT"); a.data.foreach_set("vector", np.array([(u * nu * 3 * K, v * nv * 3 * K, 7.) for u, v in grid], np.float32).ravel()); self.live.append((ob, make, grid)); return ob

    def shape(self, pose):
        for ob, make, grid in self.live:
            p = [make(pose, u, v) for u, v in grid]; ob.hide_render = p[0] is None
            if p[0] is not None: ob.data.vertices.foreach_set("co", np.array([q * K for q in p], np.float32).ravel()); ob.data.update()

    def shell(self, name, bone, rows, mat, trim=None, r=1.2, ridge=0., nu=26, nv=14, peak=.35, closed=False, off=(0, 0, 0)):
        """A plate of armor round a bone. rows: (t along the bone in pixels, middle to the side, middle to the front, radius side, radius front, first angle, last angle).
        0 degrees = front, 90 = side. ridge: a sharp fold down the middle. trim: material of the rim, r: how thick it is."""
        h, e, ref = self.rest[bone]; m = frame(h, e, ref); d, f, s = (e - h).normalized(), m.col[0].to_3d(), -m.col[2].to_3d(); c = spline(rows, nv + 1); v = []
        for q in c:
            a0, a1 = q[5], q[6]
            for i in range(nu + 1):
                k = i / nu; a = math.radians(mix(a0, a1, k)); x = abs(k * 2 - 1); g = 1 + ridge * max(0., 1 - x / peak)
                v.append(V(h) + d * (q[0] + off[0]) + s * (q[1] + off[1] + q[3] * sin(a) * g) + f * (q[2] + off[2] + q[4] * cos(a) * g))
        W = nu + 1; ob = self.mesh(name, v, [(j * W + i, j * W + i + 1, (j + 1) * W + i + 1, (j + 1) * W + i) for j in range(nv) for i in range(nu)], mat, bone)
        if trim:
            top, bot, l, r_ = v[:W], v[-W:], v[::W], v[W - 1::W]
            loops = [top, bot] if closed else [top + r_[1:] + bot[::-1][1:] + l[::-1][1:]]
            for i, q in enumerate(loops): self.mesh_tube(name + "_rim%d" % i, q, r, trim, bone)
        return ob

    def mesh_tube(self, name, pts, r, mat, bind, sides=6):
        """A rim along many points, without smoothing between them."""
        n = len(pts); verts, faces = [], []; rr = r if callable(r) else (lambda t: r)
        for i, p in enumerate(pts):
            d = pts[min(n - 1, i + 1)] - pts[max(0, i - 1)]; d = d.normalized() if d.length > 1e-5 else V(0, 0, 1); a = d.cross(V(.31, .87, .38)).normalized(); b = d.cross(a); k = rr(i / (n - 1))
            verts += [p + (a * cos(2 * pi * j / sides) + b * sin(2 * pi * j / sides)) * k for j in range(sides)]
        for i in range(n - 1): faces += [(i * sides + j, i * sides + (j + 1) % sides, (i + 1) * sides + (j + 1) % sides, (i + 1) * sides + j) for j in range(sides)]
        return self.mesh(name, verts, faces + [tuple(range(sides)), tuple(range((n - 1) * sides, n * sides))], mat, bind)

    def tube(self, name, pts, mat, bind, rings=0, sides=20, ref=(0, -1, .001), fold=None, tear=0., cap=True, **o):
        """A round body along points (x, y, z, radius) or (x, y, z, radius to the side, radius up).
        fold: (number, strength, phase) of cloth folds, stronger to the end. tear: ragged end, in pixels."""
        p = [list(q) + [q[3]] if len(q) == 4 else list(q) for q in pts]; rings = rings or max(6, len(p) * 5); c = spline(p, rings) if len(p) > 1 else p
        verts, along, faces = [], [], []
        for i, q in enumerate(c):
            t = i / (rings - 1); d = V(c[min(rings - 1, i + 1)][:3]) - V(c[max(0, i - 1)][:3]); m = frame((0, 0, 0), d.normalized(), ref); s, u, dn = m.col[0].to_3d(), m.col[2].to_3d(), d.normalized()
            for j in range(sides):
                a = j / sides * 2 * pi; k = 1.
                if fold: k += fold[1] * min(1., t * 1.6) * (.7 * sin(a * fold[0] + fold[2] + t * 1.5) + .3 * sin(a * (fold[0] * 2 + 1) + fold[2] * 3))
                e = V(q[:3]) + s * cos(a) * max(.05, q[3]) * k + u * sin(a) * max(.05, q[4]) * k
                if tear and t > .55: e -= dn * tear * ((t - .55) / .45) * (.5 + .5 * noise.noise(V(a * 2.3, fold[2] if fold else 0, 3.3)) + .55 * (j % 3 == 0) + .3 * (j % 5 == 0))
                verts.append(e); along.append(t)
        for i in range(rings - 1):
            for j in range(sides): k = (j + 1) % sides; faces.append((i * sides + j, i * sides + k, (i + 1) * sides + k, (i + 1) * sides + j))
        if cap: faces += [tuple(range(sides)), tuple(range((rings - 1) * sides, rings * sides))]
        return self.mesh(name, verts, faces, mat, bind, along, **o)

    def ball(self, name, at, size, mat, bind, turn=(0, 0, 0), detail=24, dent=None, **o):
        """An egg shape. size: x, y, z. turn: degrees. dent: a function that moves each point of the round surface."""
        size = (size,) * 3 if isinstance(size, (int, float)) else size
        import mathutils; e = mathutils.Euler([math.radians(a) for a in turn]).to_matrix(); verts, faces = [], []; n, m = detail, detail * 3 // 2
        for i in range(n + 1):
            a = pi * i / n
            for j in range(m if 0 < i < n else 1):
                b = 2 * pi * j / m; u = V(cos(a), sin(a) * cos(b), sin(a) * sin(b)); q = dent(u) if dent else u
                verts.append(V(at) + e @ V(q.x * size[0], q.y * size[1], q.z * size[2]))
        ring = lambda i, j: 0 if i == 0 else (1 + (n - 1) * m if i == n else 1 + (i - 1) * m + j % m)
        for i in range(n):
            for j in range(m):
                f = [ring(i, j), ring(i, j + 1), ring(i + 1, j + 1), ring(i + 1, j)]; f = list(dict.fromkeys(f)); faces.append(tuple(f))
        return self.mesh(name, verts, faces, mat, bind, **o)

    def spike(self, name, a, b, r, mat, bind, **o): return self.tube(name, [(*V(a), r), (*(V(a) * .5 + V(b) * .5), r * .6), (*V(b), .1)], mat, bind, rings=5, sides=8, **o)

    def spikes(self, name, list_, mat, bind, sides=5):
        """Many small thorns or hairs as one shape: [(from, to, radius)]."""
        verts, faces = [], []
        for a, b, r in list_:
            a, b = V(a), V(b); m = frame((0, 0, 0), (b - a).normalized(), (.3, .5, .8)); s, u = m.col[0].to_3d(), m.col[2].to_3d(); k = len(verts)
            verts += [a + (s * cos(2 * pi * j / sides) + u * sin(2 * pi * j / sides)) * r for j in range(sides)] + [b]
            faces += [(k + j, k + (j + 1) % sides, k + sides) for j in range(sides)]
        return self.mesh(name, verts, faces, mat, bind)

    # --- posing and rendering ----------------------------------------------------------------------------------
    def rig(self):
        arm = bpy.data.armatures.new("bones"); self.arm = bpy.data.objects.new(self.name, arm); self.scene.collection.objects.link(self.arm)
        bpy.context.view_layer.objects.active = self.arm; bpy.ops.object.mode_set(mode="EDIT")
        for n, (h, t, _) in self.rest.items(): b = arm.edit_bones.new(n); b.head, b.tail = h * K, (t if (t - h).length > .01 else h + V(0, 0, 1)) * K
        bpy.ops.object.mode_set(mode="OBJECT")
        for ob in self.parts:
            ob.parent = self.arm; m = ob.modifiers.new("bones", "ARMATURE"); m.object = self.arm
            if len(ob.modifiers) > 1: ob.modifiers.move(len(ob.modifiers) - 1, 0)
        for b in self.arm.pose.bones: b.rotation_mode = "QUATERNION"
        self.inv = {n: frame(h * K, t * K, r).inverted() for n, (h, t, r) in self.rest.items()}

    def pose(self, pose, at):
        for n, b in pose.items():
            if n not in self.rest: continue
            h, t, r = self._full(b); d = frame(h * K, t * K, r, b[3] if len(b) > 3 else 1.) @ self.inv[n]; p = self.arm.pose.bones[n]; l = p.bone.matrix_local
            p.matrix_basis = l.inverted() @ d @ l
            for c in ("location", "rotation_quaternion", "scale"): p.keyframe_insert(c, frame=at)

    def frames(self): return [(a, i, n) for a, n in self.anims.items() for i in range(n)]

    def lights(self, pose):
        """Where the lamp is in each drawing, in pixels from the feet: [x, y down]."""
        right, up = self.view.col[0], self.view.col[1]; out = []
        for a, k, n in self.frames(): h, t, *_ = pose(a, k, n)[self.lamp]; p = V(h).lerp(V(t), .5); out.append([round(p.dot(right) * self.zoom), -round(p.dot(up) * self.zoom)])
        return out

    def picture(self, mode, samples, path):
        self.mode.outputs[0].default_value = mode; self.scene.eevee.taa_render_samples = samples; self.scene.render.filepath = path; bpy.ops.render.render(write_still=True)
        im = bpy.data.images.load(path); im.colorspace_settings.name = "Non-Color"; w, h = im.size; a = np.empty(w * h * 4, np.float32); im.pixels.foreach_get(a); bpy.data.images.remove(im); os.remove(path)
        return a.reshape(h, w, 4)[::-1]

    def shrink(self, tag):
        """Three big pictures become three small ones. A pixel takes the material most of it shows."""
        w, h = self.cell; cut = lambda a: a.reshape(h, OVER, w, OVER, 4).transpose(0, 2, 1, 3, 4).reshape(h, w, OVER * OVER, 4)
        t = os.path.join(OUT, "tmp_%s_%s.png" % (self.name, tag)); ids, light, nor = cut(self.picture(0, 1, t)), cut(self.picture(1, 6, t)), cut(self.picture(2, 1, t))
        full = ids[..., 3] > .5; rid = np.rint(ids[..., 0] * 255).astype(int); part = np.rint(ids[..., 1] * 255).astype(int); code = np.where(full, rid * 256 + part, 0)
        best = np.zeros((h, w), int); count = np.zeros((h, w), int)
        for i in range(OVER * OVER): # thin things (legs, hair, silk) win against the empty background
            c = ((code == code[..., i:i + 1]) & full).sum(-1); better = full[..., i] & (c > count); best[better] = code[..., i][better]; count[better] = c[better]
        solid = full.sum(-1) >= 6; solid[getattr(self, "floor", h):] = False; # what is in the earth is not seen
        same = (code == best[..., None]) & full; n = np.maximum(1, same.sum(-1)); mean = lambda a: (a * same).sum(-1) / n
        out = np.zeros((h, w * 3, 4), np.uint8); q = lambda a: np.clip(np.rint(a * 255), 0, 255).astype(np.uint8); al = np.where(solid, 255, 0).astype(np.uint8)
        nx, ny, nz = (mean(nor[..., k]) * 2 - 1 for k in range(3)); l = np.maximum(1e-3, np.sqrt(nx * nx + ny * ny + nz * nz))
        for k, a in enumerate((q(best // 256 / 255.), q(mean(light[..., 0])), q(mean(ids[..., 2])), al)): out[:, :w, k] = a * solid
        for k, a in enumerate((q(nx / l * .5 + .5), q(ny / l * .5 + .5), q(nz / l * .5 + .5), al)): out[:, w:2 * w, k] = a * solid
        for k, a in enumerate((q(mean(light[..., 1])), q(best % 256 / 255.), al * 0, al)): out[:, 2 * w:, k] = a * solid
        return out

def save_png(path, a):
    import struct, zlib
    h, w = a.shape[:2]; raw = np.concatenate([np.zeros((h, 1), np.uint8), a.reshape(h, w * 4)], 1).tobytes(); c = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
    open(path, "wb").write(b"\x89PNG\r\n\x1a\n" + c(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + c(b"IDAT", zlib.compress(raw, 6)) + c(b"IEND", b""))

def run(fig, pose):
    """blender -b --python widow.py -- 0/4         the first of four workers
       blender -b --python widow.py -- look windup:5 idle:0    a few drawings
       blender -b --python widow.py -- blend       only the .blend file"""
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else ["0/1"]; os.makedirs(OUT, exist_ok=True)
    fig.rig(); all_ = fig.frames()
    if args[0] == "blend":
        for i, (a, k, n) in enumerate(all_):
            fig.pose(pose(a, k, n), i + 1)
            if k == 0: fig.scene.timeline_markers.new(a, frame=i + 1)
        fig.scene.frame_start, fig.scene.frame_end = 1, len(all_); fig.scene.frame_set(1); bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, fig.name + ".blend"), compress=True); return
    if args[0] == "json": mine = []
    elif args[0] == "look": mine = [(list(fig.anims).index(q.split(":")[0]), q.split(":")[0], int(q.split(":")[1])) for q in args[1:]]; mine = [(1000 + j, a, k) for j, (_, a, k) in enumerate(mine)]
    else: w, n = map(int, args[0].split("/")); mine = [(i, a, k) for i, (a, k, _) in enumerate(all_) if i % n == w]
    for i, a, k in mine:
        b = pose(a, k, fig.anims[a]); fig.pose(b, 1); fig.shape(b); fig.scene.frame_set(1); save_png(os.path.join(OUT, "%s_%04d.png" % (fig.name, i)), fig.shrink(str(i)))
    if args[0] in ("look", "json") or args[0].startswith("0/"):
        starts, s = {}, 0
        for a, n in fig.anims.items(): starts[a] = [s, n]; s += n
        json.dump({"cell": fig.cell, "foot": fig.foot, "cols": fig.cols, "ramps": fig.ramps, "anims": [[a, *v] for a, v in starts.items()], "count": s, "edges": fig.edges, "look": len(mine) if args[0] == "look" else 0, "lights": fig.lights(pose) if fig.lamp else []}, open(os.path.join(OUT, fig.name + ".json"), "w"))
