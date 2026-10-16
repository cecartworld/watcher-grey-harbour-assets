# Preview still of the plaza Tavern storefront split (backings hidden, door swung open). Workbench, cheap.
#   blender -b --factory-startup -P preview_storefront_tavern.py -- assets/town/town.glb out.png
import bpy, sys, math
a = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=a[0])
for o in bpy.data.objects:
    if o.name.startswith("Tavern_") and "Backing" in o.name: o.hide_render = True
d = bpy.data.objects.get("Tavern_Door")
if d:   # swing about the leaf's west edge (world x -0.67)
    import mathutils
    piv = mathutils.Vector((-0.67, -34.11, 0)); R = mathutils.Matrix.Translation(piv) @ mathutils.Matrix.Rotation(math.radians(-75), 4, "Z") @ mathutils.Matrix.Translation(-piv)
    d.matrix_world = R @ d.matrix_world
sc = bpy.context.scene; sc.render.engine = "BLENDER_WORKBENCH"
sc.display.shading.light = "STUDIO"; sc.display.shading.color_type = "VERTEX"
sc.display.shading.show_shadows = True
sc.render.film_transparent = False; sc.render.resolution_x, sc.render.resolution_y = 1280, 720
w = bpy.data.worlds.new("W"); sc.world = w; w.color = (0.28, 0.30, 0.32)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.location = (0.0, -26.0, 2.2); cam.rotation_euler = (math.radians(87), 0, math.radians(180)); cam.data.lens = 24
sc.render.filepath = a[1]; bpy.ops.render.render(write_still=True)
