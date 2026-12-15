extends CharacterBody3D
## Ось Y направлена вверх. Начало координат игрока на уровне подошв.
@export var speed := 3.35
@export var sprint := 5.85
@export var mouse_sensitivity := 0.0022
@onready var eyes: Camera3D = $Eyes
var playing := true
var jump_queued := false
var grace := 0.0
var home: Transform3D

func _ready() -> void:
	home = global_transform
	floor_snap_length = 0.34
	floor_max_angle = deg_to_rad(50)
	floor_constant_speed = true
	safe_margin = 0.003

func reset() -> void:
	global_transform = home
	velocity = Vector3.ZERO
	eyes.rotation.x = deg_to_rad(11)
	eyes.position.y = 1.59
	grace = 0.0
	jump_queued = false

func turn(relative: Vector2) -> void:
	rotate_y(-relative.x * mouse_sensitivity)
	eyes.rotation.x = clampf(eyes.rotation.x-relative.y*mouse_sensitivity,-1.47,1.47)

func down(k: Key) -> float:
	return float(Input.is_physical_key_pressed(k))

func _physics_process(delta: float) -> void:
	if not playing:
		return
	var axes := Vector2(maxf(down(KEY_D),down(KEY_RIGHT))-maxf(down(KEY_A),down(KEY_LEFT)),maxf(down(KEY_S),down(KEY_DOWN))-maxf(down(KEY_W),down(KEY_UP)))
	var dir := global_basis * Vector3(axes.x,0,axes.y).normalized()
	walk(dir,Input.is_key_pressed(KEY_SHIFT),delta)

func walk(dir: Vector3, fast: bool, delta: float) -> void:
	var grounded := is_on_floor()
	grace = 0.10 if grounded else maxf(0.0,grace-delta)
	if jump_queued and grace > 0.0:
		velocity.y = 5.6
		grace = 0.0
	elif not grounded:
		velocity.y -= 16.0*delta
	else:
		velocity.y = 0.0
	jump_queued = false
	var goal := dir * (sprint if fast else speed)
	var v := Vector3(velocity.x,0,velocity.z).move_toward(goal,(24.0 if grounded else 8.0)*delta)
	velocity.x = v.x
	velocity.z = v.z
	if grounded and velocity.y <= 0.0 and v.length_squared() > 0.01:
		_small_step(v * delta)
	move_and_slide()
	eyes.position.y = move_toward(eyes.position.y,1.59,delta*2.7)
	if global_position.y < 0.68:
		reset()

# Переход на крыльцо и с песка на настил без ручного прыжка.
func _small_step(motion: Vector3) -> void:
	var hit := KinematicCollision3D.new()
	if not test_move(global_transform,motion,hit) or hit.get_normal().y > 0.68:
		return
	var lift := Vector3.UP * 0.62
	var probe := global_transform
	if test_move(probe,lift):
		return
	probe.origin += lift
	var ahead := motion.normalized() * 0.35
	if test_move(probe,ahead):
		return
	probe.origin += ahead
	if not test_move(probe,-lift,hit) or hit.get_normal().y < 0.68:
		return
	var h := lift.y + hit.get_travel().y
	if h > 0.025:
		global_position.y += h + 0.004
		eyes.position.y = maxf(1.05,eyes.position.y-h)
