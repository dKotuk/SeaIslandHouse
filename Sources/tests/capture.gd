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
	for i in 10: await process_frame
	await shot("islands",0.0,Vector3.ZERO,Vector3.ZERO)
	await shot("pier",0.0,Vector3(-23,4.52,1.5),Vector3(-1,8.75,2))
	await shot("hill",0.0,Vector3(18.86,15.46,54.2),Vector3(-4,5,-6))
	await shot("bridge",1.0,Vector3(-1.05,5.71,31.5),Vector3(-1.05,7.3,1))
	await shot("night",2.0,Vector3(-14.6,6.4,1.6),Vector3(0,9.2,3))
	await shot("trail",0.0,Vector3(-1.05,5.63,36.1),Vector3(9,8,50))
	game.get_node("Island").time = 2.92
	await shot("cove",0.0,Vector3(-2.2,5.97,22.94),Vector3(-9.0,1.62,22.94))
	quit(int(failed))
