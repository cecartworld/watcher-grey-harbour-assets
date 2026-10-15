extends GullManager
## godot-pier wrapper around Ops' GullManager (scripts/gull_manager.gd, copied unmodified by tools/v6/import_ops_v6.sh,
## so the v6.1 swap can overwrite it). HarbourAudio (audio/harbour_audio.gd _hook_gulls) listens on
## /root/Main/GullManager for taken_over, gull_ate(gull, food_id) and gull_fled(gull, player_distance).
## Ops' v6 manager has only taken_over (+ food_eaten(food_id, gull) and the per-gull fled signal); Ops' v6.1 manager
## declares gull_ate / gull_fled itself. So the two are added here at instantiation ONLY when the manager lacks them
## (before HarbourAudio can connect) and relayed; with v6.1 this wrapper does nothing, so no bird is reported twice.

var relaying := false


func _init() -> void:
	if not has_signal("gull_ate"):
		relaying = true
		add_user_signal("gull_ate", [{"name": "gull", "type": TYPE_OBJECT}, {"name": "food_id", "type": TYPE_STRING}])
		add_user_signal("gull_fled", [{"name": "gull", "type": TYPE_OBJECT}, {"name": "player_distance", "type": TYPE_FLOAT}])


func _ready() -> void:
	if relaying:
		gull_added.connect(_relay_gull)
		food_eaten.connect(func(food_id: String, g: Node3D): emit_signal("gull_ate", g, food_id))
	super._ready()
	if relaying:
		for g in gulls:
			_relay_gull(g)


func _relay_gull(g: Node3D) -> void:
	if g.has_signal("fled") and not g.fled.is_connected(_on_fled):
		g.fled.connect(_on_fled)


func _on_fled(g: Node3D, d: float) -> void:
	emit_signal("gull_fled", g, d)
