extends Node3D
## Два полотна сдвигаются вдоль фасада. Датчик работает и изнутри.
@onready var walker: CharacterBody3D = get_node("../Walker")
var opening := 0.0
var active := true

func _physics_process(delta: float) -> void:
	if not active:
		return
	var p := to_local(walker.global_position)
	var near := absf(p.x) < 1.53 and absf(p.z) < 2.12 and p.y > -1.05 and p.y < 2.15
	opening = move_toward(opening, 1.0 if near else 0.0, delta * (3.9 if near else 1.55))
	var offset := 0.404 + smoothstep(0.0, 1.0, opening) * 0.824
	$Left.position.x = -offset
	$Right.position.x = offset
