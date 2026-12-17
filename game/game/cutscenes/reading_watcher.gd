class_name GHReadingWatcher
extends Node3D
## The Watcher reading (CEC 22 Oct canon): an additive, posed copy of the Watcher model used only for his reading
## sightings (1 beach bench, 2 pier bench, 3 the Pages table). The pier Watcher (scenes/main.tscn "Watcher": binocular
## post, lens anchors, talk zone) is never moved or re-posed; while a reading sighting is live it is only hidden and its
## hotspots switched off, and restore_post() brings everything back exactly.
## Poses are set bone by bone on this copy (aim each bone at a target direction): SEATED (hips/knees bent) or
## STANDING, both with the arms brought in so both hands hold the book in front of the chest.

const MODEL := preload("res://assets/watcher/watcher-tripo.glb")   # same Tripo mesh + 47-bone coat rig as the pier Watcher (main.tscn)
const SEAT_PELVIS_ABOVE_SEAT := 0.12

var skel: Skeleton3D
var seated := true
var post_hidden := false
var _post_layers := {}

static func make(main: Node3D, pos: Vector3, yaw_deg: float, seated_ := true, nm := "ReadingWatcher") -> GHReadingWatcher:
	var r := GHReadingWatcher.new(); r.name = nm; r.seated = seated_
	main.add_child(r)
	r.global_position = pos; r.rotation_degrees.y = yaw_deg
	var m := MODEL.instantiate(); m.name = "Model"; r.add_child(m)
	GHWatcherLook.apply(r)
	for ap in m.find_children("*", "AnimationPlayer", true, false): (ap as AnimationPlayer).stop()
	r.skel = m.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	r.pose()
	return r

func _bone_world(b: int) -> Vector3:
	return skel.global_transform * skel.get_bone_global_pose(b).origin

## Rotate bone b (global pose) so its child c lies along world direction t.
func _aim(b: String, c: String, t: Vector3) -> void:
	var bi := skel.find_bone(b); var ci := skel.find_bone(c)
	if bi < 0 or ci < 0: return
	var gp := skel.get_bone_global_pose(bi)
	var d := (skel.get_bone_global_pose(ci).origin - gp.origin).normalized()
	var inv := skel.global_transform.basis.inverse()
	var tt := (inv * t).normalized()
	if d.is_zero_approx() or tt.is_zero_approx() or d.dot(tt) > 0.9999: return
	var q := Quaternion(d, tt)
	skel.set_bone_global_pose(bi, Transform3D(Basis(q) * gp.basis, gp.origin))
	skel.force_update_all_bone_transforms()

func pose() -> void:
	var b := global_transform.basis.orthonormalized()
	var F := b.z; var U := b.y; var R := -b.x   # model faces local +Z
	skel.force_update_all_bone_transforms()
	if seated:
		for s in [1.0, -1.0]:
			var side := "l" if s > 0 else "r"
			_aim("thigh_" + side, "calf_" + side, (F * 1.0 - U * 0.08 + R * s * 0.08).normalized())
			_aim("calf_" + side, "foot_" + side, (-U + F * 0.18).normalized())
			_aim("foot_" + side, "ball_" + side, (F - U * 0.3).normalized())
	# both hands in to hold the book: upper arms down + a little forward, forearms forward/up toward the midline
	for s in [1.0, -1.0]:
		var side := "l" if s > 0 else "r"
		_aim("upperarm_" + side, "lowerarm_" + side, (-U + F * 0.45 - R * s * 0.05).normalized())
		_aim("lowerarm_" + side, "hand_" + side, (F + U * 0.5 + R * s * 0.1).normalized())
	_aim("neck_01", "head", (U + F * 0.35).normalized())   # head bowed to the page
	if seated:   # lower the whole figure so the pelvis sits just above the seat (= this node's origin)
		var p := _bone_world(skel.find_bone("pelvis"))
		var m := get_node("Model") as Node3D
		m.global_position.y += (global_position.y + SEAT_PELVIS_ABOVE_SEAT) - p.y

## Book holding point, in this node's local space (between his hands, a touch forward).
func hands_mid_local() -> Vector3:
	var l := _bone_world(skel.find_bone("hand_l")); var r := _bone_world(skel.find_bone("hand_r"))
	return global_transform.affine_inverse() * ((l + r) * 0.5) + Vector3(0, 0.03, 0.05)

func head_world() -> Vector3: return _bone_world(skel.find_bone("head"))

# ------------------------------------------------------------ the post Watcher, hidden (not moved) while he reads
func hide_post(main: Node3D) -> void:
	if post_hidden: return
	var w := main.get_node_or_null("Watcher") as Node3D
	if w == null: return
	post_hidden = true
	w.visible = false
	for hs in _post_hotspots(main):
		_post_layers[hs] = hs.collision_layer; hs.collision_layer = 0
	var tz := w.get_node_or_null("TalkZone") as Area3D
	if tz: _post_layers[tz] = tz.collision_layer; tz.monitoring = false; tz.collision_layer = 0
	var body := w.get_node_or_null("Body") as CollisionObject3D
	if body: _post_layers[body] = body.collision_layer; body.collision_layer = 0

func restore_post(main: Node3D) -> void:
	if not post_hidden: return
	post_hidden = false
	var w := main.get_node_or_null("Watcher") as Node3D
	if w: w.visible = true
	for o in _post_layers:
		if is_instance_valid(o): o.collision_layer = _post_layers[o]
		if o is Area3D and o.name == "TalkZone": (o as Area3D).monitoring = true
	_post_layers.clear()

func _post_hotspots(main: Node3D) -> Array:
	var out := []
	for p in ["Lens/Hook_Binoculars", "The_Watcher"]:
		var n := main.get_node_or_null(p) as CollisionObject3D
		if n: out.append(n)
	return out
