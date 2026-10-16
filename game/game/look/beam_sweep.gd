extends Node3D
## Slow lighthouse sweep (one turn every 24 s).
func _process(delta: float) -> void:
	rotation.y = wrapf(rotation.y + delta * TAU / 24.0, 0.0, TAU)
