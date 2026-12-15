extends Node3D
## Коллизии строятся из уже импортированной модели один раз при запуске.
var time := 0.0
var boat: Node3D
var boat_home: Vector3
var puffs: Array[Node3D] = []
var birds: Array[Node3D] = []
var trees: Array[Node3D] = []
var clouds: Array[Node3D] = []
var initial := {}
var water := ShaderMaterial.new()
var beam := ShaderMaterial.new()
var rotor := Node3D.new()
var lens := StandardMaterial3D.new()
var lights: Array[OmniLight3D] = []
var dark := 0.0
var solid := StaticBody3D.new()
var life := preload("res://world/coast_life.gd").new()
var channel := preload("res://world/ocean_life.gd").new()

func _ready() -> void:
	solid.name = "IslandGround"
	add_child(solid)
	for obj in find_children("*", "MeshInstance3D", true, false):
		var mesh := obj as MeshInstance3D
		var key := String(mesh.name)
		if key in ["Beach","Grass","Base","Roof","Deck","Highland"] or key.begins_with("Rock"):
			var tri := mesh.mesh.create_trimesh_shape()
			tri.backface_collision = true
			_shape(tri, mesh.global_transform, key)
		elif key.begins_with("Cylinder"):
			var size := mesh.get_aabb().size
			var trunk := CylinderShape3D.new()
			trunk.height = 4.4
			trunk.radius = size.x * 0.96
			_shape(trunk, Transform3D(Basis.IDENTITY, mesh.global_position + Vector3.UP*0.7), key)
		elif key.begins_with("Smoke"):
			puffs.append(mesh)
		elif key.begins_with("Foam") or key in ["Ocean","BayWater","Shoal"]:
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Сплошной настил над зазорами между отдельными досками.
	for pier in [$Pier, $Pier_001]:
		var deck := BoxShape3D.new()
		deck.size = Vector3(9.56,0.3,3.0)
		var center: Vector3 = pier.global_position
		center.x += 4.8 if pier == $Pier else -4.8
		_shape(deck, Transform3D(Basis.IDENTITY, center), String(pier.name))
	boat = $Boat
	boat_home = boat.position
	life.plant(self)
	channel.setup(self)
	_setup_world()
	_process(0.0)

func _shape(shape: Shape3D, at: Transform3D, key: String) -> void:
	var collider := CollisionShape3D.new()
	collider.name = key
	collider.shape = shape
	solid.add_child(collider)
	collider.global_transform = at

func _setup_world() -> void:
	water.shader = preload("res://world/tide.gdshader")
	$Tide.material_override = water
	$Tide.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for node in get_children():
		var key := String(node.name)
		if key.begins_with("Pine"):
			trees.append(node)
		if key.begins_with("Mist") or key.begins_with("Cloud"):
			clouds.append(node)
			if node is MeshInstance3D:
				node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for part in node.get_children():
				if part is MeshInstance3D:
					part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if node is Node3D:
			initial[node] = node.position
	for j in 3:
		get_node("Whitecaps%d" % j).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	birds.append($GullBody)
	for i in range(1,7):
		var bird := $GullBody.duplicate() as Node3D
		bird.name = "Gull%d" % i
		add_child(bird)
		bird.scale = Vector3.ONE * (0.63 + i * 0.052)
		birds.append(bird)
	rotor.name = "RotatingLens"
	add_child(rotor)
	rotor.position = Vector3(8.5,28.01,-6)
	var cone := CylinderMesh.new()
	cone.top_radius = 4.65
	cone.bottom_radius = 0.47
	cone.height = 66.0
	cone.cap_bottom = false
	cone.cap_top = false
	cone.radial_segments = 24
	beam.shader = preload("res://world/beam.gdshader")
	var shaft := MeshInstance3D.new()
	shaft.name = "Beacon"
	shaft.mesh = cone
	shaft.material_override = beam
	shaft.rotation.z = -PI * 0.5
	shaft.position.x = 34.21
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rotor.add_child(shaft)
	var focus := SpotLight3D.new()
	rotor.add_child(focus)
	focus.rotation.y = -PI/2
	focus.position.x = 1.34
	focus.spot_angle = 6.0
	focus.spot_range = 74.0
	focus.light_color = Color("ffdb91")
	focus.light_energy = 2.4
	lens.albedo_color = Color("ffc871")
	lens.emission_enabled = true
	lens.emission = Color("ffcc69")
	$Lighthouse/Lamp.material_override = lens
	for pos in [Vector3(-23.93,5.50,0.14), Vector3(23.65,5.50,5.86), Vector3(-6.64,6.94,7.77), Vector3(-9.45,6.52,3.97), Vector3(7.23,6.53,-0.76), Vector3(1.11,6.64,34.23), Vector3(8.5,26.8,-6)]:
		var lamp := OmniLight3D.new()
		lamp.position = pos
		lamp.omni_range = 6.4
		lamp.light_color = Color("ffbf76")
		lamp.light_specular = 0.15
		add_child(lamp)
		lights.append(lamp)
		if pos.y < 20.0:
			var post := CylinderShape3D.new()
			post.radius = 0.114
			post.height = 2.92
			_shape(post,Transform3D(Basis.IDENTITY,pos-Vector3.UP*1.16),"LampPost%d" % lights.size())
	for c in [Vector3(-4.2,4.7,2.30),Vector3(-4.44,4.7,7.53),Vector3(-5.4,4.7,7.67)]:
		var barrel := CylinderShape3D.new()
		barrel.radius = 0.355
		barrel.height = 0.8
		_shape(barrel,Transform3D(Basis.IDENTITY,c),"Barrel%d" % solid.get_child_count())
	for side in [-1,1]:
		for pier_center in [Vector3(-19.95,3.28,1.5),Vector3(19.72,3.28,4.5)]:
			var rope := BoxShape3D.new()
			rope.size = Vector3(4.22,0.83,0.14)
			_shape(rope,Transform3D(Basis.IDENTITY,pier_center+Vector3(0,0,1.36*side)),"Rope%d" % solid.get_child_count())
	set_twilight(0.0)

func set_twilight(value: float) -> void:
	dark = value
	life.set_dusk(dark)
	channel.set_dusk(dark)
	water.set_shader_parameter("dusk",dark)
	beam.set_shader_parameter("strength",0.006+0.39*dark)
	lens.emission_energy_multiplier = 0.36+1.17*dark
	for lamp in lights:
		lamp.light_energy = dark*2.18
		lamp.visible = dark > 0.01

func _process(delta: float) -> void:
	time += delta
	life.update_time(time)
	channel.update_time(time)
	water.set_shader_parameter("clock_sec",time)
	rotor.rotation = Vector3(0.0,time*0.49,-0.055)
	boat.position = boat_home + Vector3(0.08*sin(time*0.53),(channel.wave(boat_home,time)-0.27)*0.78,0.093*sin(time*0.66))
	boat.rotation = Vector3(0.043*sin(time*1.26),0.04*cos(time*0.51),0.036*sin(time*1.63))
	for j in 3:
		var flecks: Node3D = get_node("Whitecaps%d" % j)
		flecks.position = Vector3(0.36*sin(time*0.7+j),0.091*sin(time*1.35+j*2.1)-0.089,0.12*cos(time*0.6+j))
	for j in 5:
		var buoy: Node3D = get_node("Float%d" % j)
		buoy.position.y = channel.wave(buoy.position,time)
		buoy.rotation.z = sin(time*1.24+j)*0.18
	for j in 2:
		var sail: Node3D = get_node("Sail%d" % j)
		var a := time*(0.039+j*0.008) + j*PI + 3.4
		var r := 74.0+j*5.0
		sail.position = Vector3(r*cos(a),0.28+0.143*cos(time+j),r*sin(a))
		sail.rotation = Vector3(0.068*sin(time*0.87+j),-a-PI/2,0.03*cos(time))
	for j in puffs.size():
		var f := fposmod(time*0.151+j*0.25,1.0)
		puffs[j].position = Vector3(2.0+f*f*2.8,7.66+6.78*f,2.0+f*(1.9+0.42*sin(time*0.74)))
		puffs[j].scale = Vector3.ONE*(0.3+f*1.72)*smoothstep(0.0,0.09,f)*(1.0-smoothstep(0.69,1.0,f))*0.60/(0.36+0.21*j) + Vector3.ONE*0.005
	for j in trees.size():
		var tree := trees[j]
		var gust := 0.020*sin(0.85*tree.position.x+0.55*tree.position.z-time*2.35)+0.005*cos(time*3.1+j)
		tree.rotation.z = gust
		tree.rotation.x = gust*0.52
	for j in clouds.size():
		var cloud := clouds[j]
		var start: Vector3 = initial[cloud]
		cloud.position = start + Vector3(14.0*sin(time*0.023+j),0.45*cos(time*0.075+j),7.0*cos(time*0.018+j))
	for j in birds.size():
		var bird := birds[j]
		var a := time*(0.226+j*0.009)+j*2.41
		var radius := 17.0 + j*1.7
		bird.position = Vector3(-2+radius*cos(a), 10.1+1.24*j+1.62*sin(a*2.0+j),radius*sin(a))
		if j >= 4:
			bird.position += Vector3(10,2,43)
		bird.rotation = Vector3(0.079*cos(2.0*a+j),PI-a,-0.22+0.095*sin(1.4*a))
		var flapping := smoothstep(-0.18,0.46,sin(time*1.19+j))
		var angle := 0.092+flapping*0.56*sin(12.1*time+j)
		bird.get_node("WingL").rotation.z = -angle
		bird.get_node("WingR").rotation.z = angle
