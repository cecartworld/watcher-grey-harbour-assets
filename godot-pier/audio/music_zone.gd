extends Area3D
## A music zone. Drop one into any scene (Area3D + CollisionShape3D, this script), set `zone_name`, and list
## its tracks under [music_zones] in npc_config.cfg (or fill `tracks` here as a fallback). When the player
## enters, HarbourAudio crossfades to that zone's playlist; on leaving it falls back to the zone the player is
## still inside (highest `music_priority` wins) or to music_default_zone.

@export var zone_name := "pier"
@export var music_priority := 0
@export var tracks: PackedStringArray = []


func _ready() -> void:
	add_to_group("music_zone")
	monitoring = true
	monitorable = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(b: Node) -> void:
	if b.is_in_group("player"):
		var ha := get_node_or_null("/root/HarbourAudio")
		if ha:
			ha.zone_entered(self)


func _on_body_exited(b: Node) -> void:
	if b.is_in_group("player"):
		var ha := get_node_or_null("/root/HarbourAudio")
		if ha:
			ha.zone_exited(self)
