extends SceneTree

var game
var scene_cam: Camera3D
var failed := false

func _initialize():
	call_deferred("go")

func shot(label: String, phase: float, eye: Vector3, target: Vector3):
	game.cycle.angle = phase
	game.cycle.goal = phase
	game.cycle._apply()
	game._set_view(eye == Vector3.ZERO)
	if eye != Vector3.ZERO:
		scene_cam.look_at_from_position(eye, target)
		scene_cam.make_current()
	for i in 4:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var result := img.save_jpg(OS.get_cmdline_user_args()[0].path_join(label + ".jpg"),0.94)
	if result != OK:
		failed = true

func go():
	game = load("res://Main.tscn").instantiate()
	root.add_child(game)
	scene_cam = Camera3D.new()
	game.add_child(scene_cam)
	scene_cam.fov = 62
	game.get_node("UI").visible = false
	for i in 3: await process_frame
	game.get_node("Island").time = 2.92
	await shot("cove",0.0,Vector3(-2.2,5.97,22.94),Vector3(-9.0,1.62,22.94))
	quit(int(failed))
