extends RefCounted
## Два дельфина проходят вдоль пролива, возвращаясь с другой стороны моста.
var swimmers: Array[MeshInstance3D] = []
var splashes: Array[MeshInstance3D] = []
var rings: Array[ShaderMaterial] = []
var waterline := PlaneMesh.new()
var group := Node3D.new()

func setup(island: Node3D) -> void:
	group.name = "Channel"
	island.add_child(group)
	waterline.size = Vector2(4,4)
	waterline.subdivide_width = 12
	waterline.subdivide_depth = 12
	for j in 5:
		var pos: Vector3 = island.get_node("Float%d" % j).position
		_ring().position = Vector3(pos.x,0,pos.z)
	var hull := _dolphin()
	for j in 2:
		var animal := MeshInstance3D.new()
		animal.mesh = hull
		animal.name = "Dolphin%d" % j
		var swim := ShaderMaterial.new()
		swim.shader = preload("res://world/flukes.gdshader")
		animal.material_override = swim
		animal.scale = Vector3.ONE*(1.15-0.28*j)
		animal.extra_cull_margin = 0.4
		group.add_child(animal)
		swimmers.append(animal)
		splashes.append(_ring())
		splashes.append(_ring())

func _ring() -> MeshInstance3D:
	var patch := MeshInstance3D.new()
	patch.mesh = waterline
	var foam := ShaderMaterial.new()
	foam.shader = preload("res://world/ripples.gdshader")
	patch.material_override = foam
	patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	patch.extra_cull_margin = 0.7
	group.add_child(patch)
	rings.append(foam)
	return patch

func set_dusk(amount: float) -> void:
	for mat in rings: mat.set_shader_parameter("dusk",amount)

func wave(p: Vector3, t: float) -> float:
	return 0.27+0.055*sin(p.x*1.35+p.z*0.52)+0.052*cos(p.z*0.79-p.x*0.44) \
		+0.103*sin(0.58*p.x+0.39*p.z-t*1.31)+0.062*sin(-0.31*p.x+0.84*p.z-t*1.07)

func update_time(t: float) -> void:
	for foam in rings: foam.set_shader_parameter("clock_sec",t)
	var direction := 1.0 if fposmod(t,19.0)<9.5 else -1.0
	for j in 2:
		var animal := swimmers[j]
		var dt := fposmod(t,9.5)-2.8-j*0.42
		var apex := 1.64-j*0.44
		var half_time := sqrt(apex/4.905)
		var x := -1.05-direction*(7.6+2.6*j)
		var z := 23.0+direction*dt*6.6
		animal.visible = absf(dt)<half_time+0.28
		if animal.visible:
			animal.position = Vector3(x,0.27+apex-4.905*dt*dt,z)
			animal.rotation = Vector3(0,-direction*PI/2,atan2(-9.81*dt,6.6))
			animal.material_override.set_shader_parameter("stroke",dt*6.8+j)
		for k in 2:
			var crossing := (2*k-1)*half_time
			var age := (dt-crossing+0.08)/1.28
			var patch := splashes[2*j+k]
			patch.visible = age>=0.0 and age<1.0
			if patch.visible:
				patch.position = Vector3(x,0,23.0+direction*crossing*6.6)
				patch.material_override.set_shader_parameter("splash",age)

func _face(st: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,color: Color) -> void:
	st.set_normal((c-a).cross(b-a).normalized())
	st.set_color(color)
	for p in [a,b,c]: st.add_vertex(p)

func _dolphin() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var back := Color("365971")
	var flank := Color("6696ab")
	var belly := Color("d3e6e2")
	# Продольная координата, высота центра сечения и его радиус.
	var sections := [Vector3(-1.04,-0.05,0.03),Vector3(-0.87,-0.05,0.065),
		Vector3(-0.56,-0.03,0.13),Vector3(-0.05,0,0.232),Vector3(0.32,0,0.26),
		Vector3(0.57,0.012,0.222),Vector3(0.73,0.015,0.167),Vector3(0.82,-0.053,0.083),
		Vector3(1.05,-0.059,0.05),Vector3(1.09,-0.056,0.004)]
	var prev: Array[Vector3] = []
	for section: Vector3 in sections:
		var ring: Array[Vector3] = []
		for i in 12:
			var a := TAU*i/12.0
			ring.append(Vector3(section.x,section.y+section.z*cos(a),section.z*sin(a)))
		if not prev.is_empty():
			for i in 12:
				var n := (i+1)%12
				var shade := back if i in [0,1,10,11] else (belly if i in [4,5,6,7] else flank)
				_face(st,prev[i],ring[i],ring[n],shade)
				_face(st,prev[i],ring[n],prev[n],shade)
		prev = ring
	for s in [-1.0,1.0]:
		var edge := Vector3(-0.1,0.31,0.045*s)
		for pair in [[Vector3(0.16,0.21,0),Vector3(-0.24,0.49,0)],
				[Vector3(-0.24,0.49,0),Vector3(-0.19,0.31,0)],
				[Vector3(-0.19,0.31,0),Vector3(-0.33,0.17,0)],
				[Vector3(-0.33,0.17,0),Vector3(0.16,0.21,0)]]:
			_face(st,edge,pair[0],pair[1],back)
		_face(st,Vector3(0.4,-0.07,0.18*s),Vector3(-0.1,-0.32,0.49*s),Vector3(0.12,-0.14,0.16*s),back)
		_face(st,Vector3(-0.84,-0.04,0),Vector3(-1.2,-0.04,0.41*s),Vector3(-1.1,-0.06,0),back)
		_face(st,Vector3(0.60,0.05,0.22*s),Vector3(0.67,0.023,0.20*s),Vector3(0.606,-0.014,0.22*s),Color("101c25"))
	return st.commit()
