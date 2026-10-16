# Storefront see-through split (16 Oct 2026, for Watcher's 10-08 ask): called from build_town.py after repaint().
# Carves the Times and Arcade (quay) and the plaza Tavern (Chandlery shell, added 16 Oct) ground-floor storefronts out of Ops' merged front/body meshes into separate,
# clearly named objects that build_town leaves UNJOINED, so they arrive in town.glb as their own nodes:
#   <B>_Glass          new double-sided panes, own material "SF_Glass" (alpha blend, grey-blue tint, low roughness)
#   <B>_WindowBacking  the facade backing plane + body faces behind each pane (hide it to see inside)
#   <B>_Door           the door leaf (+ its glazed top light)
#   <B>_DoorBacking    the backing plane behind the door leaf
#   <B>_Boards         Ops' ground-floor boards over the side window (hide it to "unboard")
#   Arcade_Shutters    the plank shutter inside the Arcade's middle window
# Coordinates are Blender world (Z up; the quay is +Y). Ops' source GLB is never written.
import bpy, bmesh
from mathutils import Vector

# per building: front mesh, body mesh, window rects (x0, x1, z0, z1), door leaf rect, ground boards object
B = {
 "Times":  {"front": "GH_V4F_GreyHarbourTimes_Front", "body": "GH_PF_GreyHarbourTimes_Body",
            "windows": [(10.85, 13.1, 0.7, 1.95), (9.0, 10.1, 0.85, 2.4)],
            "door": (14.66, 15.70, 0.0, 2.15), "boards": "GH_V4F_GreyHarbourTimes_Boards_0"},
 "Arcade": {"front": "GH_V4F_Tavern_Front", "body": "GH_PF_Tavern_Body",
            "windows": [(-11.15, -9.95, 0.85, 2.45), (-13.3, -12.1, 0.85, 2.45), (-17.7, -16.4, 0.85, 2.45)],
            "door": (-15.77, -14.67, 0.0, 2.15), "boards": "GH_V4F_Tavern_Boards_0",
            "shutters": (-13.3, -12.1, 0.85, 2.45)},
 # the plaza Tavern (INT_TAVERN door, main.gd) lives in Ops' Chandlery shell; its front faces the plaza at world y ~ -34.1
 "Tavern": {"front": "GH_V4F_Chandlery_Front", "body": "GH_PF_Chandlery_Body",
            "windows": [(1.55, 4.1, 0.85, 2.9), (-4.3, -1.7, 0.85, 2.9)],
            "door": (-0.70, 0.55, 0.0, 2.32), "boards": "GH_V4F_Chandlery_Boards_0", "slab": -35.0, "pane_area": 5.0,
            "door_ymax": -34.03}   # leaf + panels only: the jambs (y -34.0) and the step (y -33.67) stay in the front,
}

def lum(c): return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]

def glass_material():
    m = bpy.data.materials.get("SF_Glass") or bpy.data.materials.new("SF_Glass")
    m.use_nodes = True
    p = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    p.inputs["Base Color"].default_value = (0.20, 0.25, 0.29, 1.0)   # murky grey-blue (linear)
    p.inputs["Alpha"].default_value = 0.30
    p.inputs["Roughness"].default_value = 0.08
    p.inputs["Metallic"].default_value = 0.0
    m.blend_method = "BLEND"
    try: m.surface_render_method = "BLENDED"
    except Exception: pass
    m.use_backface_culling = False
    return m

def _extract(src, sel, name):
    """move faces (predicate on world centre/normal/colour) of src into a new object; returns it or None"""
    M = src.matrix_world; R3 = M.to_3x3()
    ca = src.data.color_attributes.active_color   # linear colours, read per polygon (same order as the bmesh faces)
    pcol = [tuple(ca.data[p.loop_indices[0]].color) if ca is not None and ca.domain == "CORNER" else
            (tuple(ca.data[p.vertices[0]].color) if ca is not None else (1, 1, 1, 1)) for p in src.data.polygons]
    bm = bmesh.new(); bm.from_mesh(src.data); bm.faces.ensure_lookup_table()
    pick = set()
    for f in bm.faces:
        c = M @ f.calc_center_median(); n = (R3 @ f.normal).normalized()
        col = pcol[f.index]
        if sel(c, n, col, f.calc_area()): pick.add(f.index)
    if not pick: bm.free(); return None
    out = bm.copy()
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.index in pick], context="FACES")
    bm.to_mesh(src.data); bm.free(); src.data.update()
    out.faces.ensure_lookup_table()
    bmesh.ops.delete(out, geom=[f for f in out.faces if f.index not in pick], context="FACES")
    me = src.data.copy(); me.name = name
    out.to_mesh(me); out.free()
    ob = bpy.data.objects.new(name, me); ob.matrix_world = M.copy()
    bpy.context.scene.collection.objects.link(ob)
    return ob

def _overlap(M, f, r, pad=0.02):
    ws = [M @ v.co for v in f.verts]
    return min(w.x for w in ws) < r[1] + pad and max(w.x for w in ws) > r[0] - pad and min(w.z for w in ws) < r[3] + pad and max(w.z for w in ws) > r[2] - pad

def _cut(o, rects, slab=-30.0):
    """bisect o along the rect edges (world x / z planes) so faces split cleanly at each opening"""
    Mi = o.matrix_world.inverted(); R = o.matrix_world.to_3x3().transposed()   # normals to local
    bm = bmesh.new(); bm.from_mesh(o.data)
    for x0, x1, z0, z1 in rects:
        for co, no in (((x0, 0, 0), (1, 0, 0)), ((x1, 0, 0), (1, 0, 0)), ((0, 0, z0), (0, 0, 1)), ((0, 0, z1), (0, 0, 1))):
            M = o.matrix_world   # only the front slab (world y > -30) and faces overlapping the rect: keeps the tri count down
            fs = [f for f in bm.faces if (M @ f.calc_center_median()).y > slab and _overlap(M, f, (x0, x1, z0, z1))]
            geom = list({v for f in fs for v in f.verts}) + list({e for f in fs for e in f.edges}) + fs
            bmesh.ops.bisect_plane(bm, geom=geom, plane_co=Mi @ Vector(co), plane_no=(R @ Vector(no)).normalized())
    bm.to_mesh(o.data); bm.free(); o.data.update()

def inside(c, r, pad=0.0): return r[0] - pad < c.x < r[1] + pad and r[2] - pad < c.z < r[3] + pad

def _join(obs, name):
    obs = [o for o in obs if o]
    if not obs: return None
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
    if len(obs) > 1: bpy.ops.object.join()
    ob = bpy.context.view_layer.objects.active; ob.name = name; ob.data.name = name
    return ob

def split(objs, byname, report=print):
    made = []
    gm = glass_material()
    for b, d in B.items():
        fr, body = byname.get(d["front"]), byname.get(d["body"])
        if fr is None or body is None:
            report("storefronts: %s source meshes missing, skipped" % b); continue
        # 1) panes: the dark (lum < 0.045) small faces inside each window rect -> measured, removed, rebuilt as glass
        slab = d.get("slab", -30.0); pa = d.get("pane_area", 3.0)
        panes = []
        for r in d["windows"]:
            p = _extract(fr, lambda c, n, col, a, r=r: inside(c, r) and lum(col) < 0.045 and a < pa and abs(n.y) > 0.9, "_pane")
            if p is None: report("storefronts: %s no pane in %s" % (b, r)); continue
            vs = [p.matrix_world @ v.co for v in p.data.vertices]
            lo = Vector([min(v[i] for v in vs) for i in range(3)]); hi = Vector([max(v[i] for v in vs) for i in range(3)])
            panes.append((lo, hi)); bpy.data.objects.remove(p, do_unlink=True)
        if not panes: continue
        prect = [(lo.x, hi.x, lo.z, hi.z) for lo, hi in panes]
        # 2) shutters (Arcade middle window): mid-dark plank faces in front of the pane
        if "shutters" in d:
            r = d["shutters"]
            s = _extract(fr, lambda c, n, col, a: inside(c, r) and 0.06 < lum(col) < 0.125 and a < 1.0, "Arcade_Shutters")
            if s: made.append(s)
        # 3) door leaf: every front face inside the leaf rect except the big backing plane
        dr = d["door"]
        dym = d.get("door_ymax", 1e9)
        door = _extract(fr, lambda c, n, col, a: inside(c, dr) and a < 3.0 and c.y < dym, b + "_Door")
        if door: made.append(door)
        # 4) backing: bisect the front's big +Y planes and the body at the pane / door rects, take what's inside
        _cut(fr, prect + [dr], slab); _cut(body, prect + [dr], slab)
        backing_sel = lambda R: (lambda c, n, col, a: any(inside(c, r) for r in R) and n.y > 0.5)
        wb = [_extract(fr, lambda c, n, col, a: n.y > 0.5 and (c.y < lo.y - 0.01 or 0.04 < lum(col) < 0.08) and any(inside(c, (lo.x, hi.x, lo.z, hi.z)) and c.y < hi.y + 0.015 for lo, hi in panes), "_wbf"), _extract(body, lambda c, n, col, a: any(inside(c, r) for r in prect) and n.y > 0.5 and c.y > slab, "_wbb")]
        db = [_extract(fr, backing_sel([dr]), "_dbf"), _extract(body, lambda c, n, col, a: inside(c, dr) and n.y > 0.5 and c.y > slab, "_dbb")]
        w = _join(wb, b + "_WindowBacking"); dbk = _join(db, b + "_DoorBacking")
        made += [o for o in (w, dbk) if o]
        # 5) glass: one quad per pane, 1 cm proud of the old pane plane, own material, no vertex colours
        me = bpy.data.meshes.new(b + "_Glass"); bm = bmesh.new()
        for lo, hi in panes:
            y = hi.y + 0.01
            vs = [bm.verts.new(v) for v in ((lo.x, y, lo.z), (hi.x, y, lo.z), (hi.x, y, hi.z), (lo.x, y, hi.z))]
            f = bm.faces.new(vs); f.normal_update()
            if f.normal.y < 0: f.normal_flip()
        bm.to_mesh(me); bm.free(); me.materials.append(gm)
        g = bpy.data.objects.new(b + "_Glass", me); bpy.context.scene.collection.objects.link(g); made.append(g)
        # 6) the ground-floor boards, as Ops built them, just renamed and kept apart
        bo = byname.get(d["boards"])
        if bo is not None:
            if bo in objs: objs.remove(bo)
            bo.name = b + "_Boards"; bo.data.name = b + "_Boards"; made.append(bo)
        report("storefronts: %s panes %s -> %s" % (b, [tuple(round(v, 2) for v in r) for r in prect], [o.name for o in made if o.name.startswith(b)]))
    for o in made:
        if o in objs: objs.remove(o)
    return made
