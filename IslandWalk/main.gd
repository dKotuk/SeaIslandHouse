extends Node3D
@onready var walker = $Walker
@onready var overview: Camera3D = $Overview
@onready var help: Control = $UI/Help
@onready var hint: Label = $UI/Hint
var looking := false
var stopped := false
var orbit := -1.07
var elevation := 0.52
var zoom := 1.0
var viewpoint := 0
var step_distance := 0.0
@onready var ground_step: AudioStream = $Step.stream
@onready var plank_step: AudioStream = $Planks.stream
var hint_time := 0.0
var muted := false
var audio_enabled := DisplayServer.get_name() != "headless"
var closing := false
var daylight := 100
@onready var sun: DirectionalLight3D = $Sun
@onready var sky_env: Environment = $Day.environment
@onready var cycle = $TimeOfDay

func _brightness(change: int) -> void:
	daylight = clampi(daylight + change, 40, 150)
	cycle.intensity = daylight * 0.01
	cycle._apply()
	_hint("Яркость   %d %%" % daylight, 1.65)


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().auto_accept_quit = false
	if audio_enabled:
		$Surf.finished.connect($Surf.play.bind(0.0))
		$Surf.play()
	get_viewport().size_changed.connect(_orbit_camera)
	_orbit_camera()
	_hint("WASD   Ходьба      ·      T   Время суток      ·      V   Острова      ·      Esc   Пауза",6.5)

func _hint(message: String, seconds: float = 3.0) -> void:
	hint.text = message
	hint_time = seconds
	hint.modulate.a = 1.0

func _process(delta: float) -> void:
	if not stopped:
		if audio_enabled and not muted:
			var pos: Vector3 = walker.global_position
			var indoors := (pos.x > -3.4 and pos.x < 5.4 and pos.z > 1.35 and pos.z < 8.65) or (Vector2(pos.x-8.5,pos.z+6.0).length() < 2.95 and pos.y < 24.3)
			var target_db := -25.0 if indoors else -13.0
			$Surf.volume_db = move_toward($Surf.volume_db, target_db, 10.0*delta)
		hint_time = maxf(hint_time - delta,0.0)
		hint.modulate.a = minf(1.0,hint_time*2.0)

func _physics_process(delta: float) -> void:
	if not walker.playing or not walker.is_on_floor():
		return
	var velocity: Vector3 = walker.get_real_velocity()
	var horizontal := Vector2(velocity.x,velocity.z).length()
	if horizontal > 0.35:
		step_distance += delta*horizontal
		if step_distance > (1.81 if horizontal > 4.0 else 1.47):
			step_distance = 0.0
			var p: Vector3 = walker.position
			var bridge := absf(p.x+1.05) < 1.62 and p.z >= 12.0 and p.z <= 34.55
			var pier := (p.x < -14.4 and absf(p.z-1.5)<1.55) or (p.x > 14.4 and absf(p.z-4.5)<1.55)
			var sound: AudioStream = plank_step if bridge or pier else ground_step
			if $Step.stream != sound:
				$Step.stream = sound
			$Step.pitch_scale = randf_range(0.87,1.08)
			if audio_enabled and not muted and not closing:
				$Step.play()

func _orbit_camera() -> void:
	var centers := [Vector3(2,12.5,23), Vector3(-2,12.3,0), Vector3(8,6.8,46)]
	var focus: Vector3 = centers[viewpoint]
	var dir := Vector3(sin(orbit)*cos(elevation),sin(elevation),cos(orbit)*cos(elevation))
	# Вписываем обе береговые линии и фонарь маяка в окно любого формата.
	var frames := [Vector2(105,56), Vector2(59,50), Vector2(52,35)]
	var frame: Vector2 = frames[viewpoint]
	var viewport_size := get_viewport().get_visible_rect().size
	var aspect := maxf(viewport_size.x, 1.0) / maxf(viewport_size.y, 1.0)
	overview.set_orthogonal(maxf(frame.y, frame.x / aspect)*zoom, 0.2, 1100.0)
	overview.position = focus + dir*84.0
	overview.look_at(focus)

func _set_view(value: bool) -> void:
	looking = value
	for cloud in $Island.clouds:
		cloud.visible = not value
	walker.playing = not looking and not stopped
	walker.jump_queued = false
	if looking:
		overview.make_current()
		_hint("Мышь   Поворот      ·      Колесо   Масштаб      ·      Tab   Выбрать остров      ·      V   Пешком",4.0)
	else:
		walker.eyes.make_current()
		hint_time = 0.0

func _pause(value: bool) -> void:
	stopped = value
	cycle.frozen = value
	help.visible = value
	hint.visible = not value
	walker.playing = not value and not looking
	walker.jump_queued = false
	$Island.set_process(not value)
	$HouseDoor.active = not value
	$TowerDoor.active = not value
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED

func _close() -> void:
	if closing:
		return
	closing = true
	$Surf.stop()
	$Step.stop()
	await get_tree().create_timer(0.14).timeout
	get_tree().quit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		_close()
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		_pause(true)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_pause(not stopped)
			return
		if event.physical_keycode == KEY_M:
			muted = not muted
			$Surf.volume_db = -80.0 if muted else -13.0
			_hint("Звук выключен" if muted else "Звук включён",1.3)
		if stopped:
			if event.physical_keycode == KEY_Q:
				_close()
			return
		if event.physical_keycode in [KEY_MINUS, KEY_KP_SUBTRACT] or event.keycode == KEY_MINUS:
			_brightness(-10)
			return
		if event.physical_keycode in [KEY_EQUAL, KEY_KP_ADD] or event.keycode in [KEY_PLUS, KEY_EQUAL]:
			_brightness(10)
			return
		match event.physical_keycode:
			KEY_T:
				_hint(cycle.next_time(), 2.0)
			KEY_Y:
				_hint("Смена времени суток включена" if cycle.toggle_cycle() else "Время суток зафиксировано")
			KEY_R:
				_set_view(false)
				walker.reset()
			KEY_TAB:
				if looking:
					viewpoint = (viewpoint + 1) % 3
					zoom = 1.0
					_orbit_camera()
					_hint(["Два острова", "Остров маяка", "Сосновый холм"][viewpoint], 1.8)
			KEY_V:
				_set_view(not looking)
			KEY_SPACE:
				if not looking:
					walker.jump_queued = true
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT and stopped:
			_pause(false)
			return
		if looking and not stopped:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				zoom = maxf(0.35,zoom/1.10)
			if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				zoom = minf(2.2,zoom*1.10)
			_orbit_camera()
	if event is InputEventMouseMotion and not stopped:
		if looking:
			orbit -= event.relative.x * 0.005
			elevation = clampf(elevation+event.relative.y*0.004,0.12,1.46)
			_orbit_camera()
		else:
			walker.turn(event.relative)
