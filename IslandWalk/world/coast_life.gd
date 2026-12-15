extends RefCounted
## Места посадки берём с травяных граней модели. Одно поле рисуется одним MultiMesh.
var grass := ShaderMaterial.new()
var butterflies := ShaderMaterial.new()
var fireflies := ShaderMaterial.new()
var cloth := ShaderMaterial.new()
var random := RandomNumberGenerator.new()
var swarms: Array[MultiMeshInstance3D] = []
var dots: Array[MultiMeshInstance3D] = []
var lanterns: Array[StandardMaterial3D] = []
var holder: Node3D
var time := 0.0

func plant(island: Node3D) -> void:
	random.seed = 945731
	holder = Node3D.new()
	holder.name = "CoastLife"
	island.add_child(holder)
	grass.shader = preload("res://world/blades.gdshader")
	butterflies.shader = preload("res://world/insects.gdshader")
	fireflies.shader = butterflies.shader
	fireflies.set_shader_parameter("firefly", true)
	cloth.shader = preload("res://world/pennant.gdshader")
	_palette(island)
	var grass_mesh := _tuft()
	var wings := _wings()
	var halo := QuadMesh.new()
	halo.size = Vector2(0.35,0.35)
	for key in ["Grass","Highland"]:
		var meadow := island.get_node(key) as MeshInstance3D
		var field := _positions(meadow, key=="Grass")
		_batch(key+"Blades", grass_mesh, grass, field, true)
		var anchors: Array[Vector3] = []
		var lights: Array[Vector3] = []
		for n in range(0,field.size(),16):
			var p := field[n] + Vector3.UP*0.19
			if n%80==0:
				anchors.append(p)
			lights.append(p)
		swarms.append(_batch(key+"Butterflies", wings, butterflies, anchors, false))
		dots.append(_batch(key+"Fireflies", halo, fireflies, lights, false))
	for point in [Vector3(-2.51,5.28,12.11),Vector3(0.41,5.28,34.46)]:
		_flag(point)

func _palette(island: Node3D) -> void:
	var palette := {
		"245d50":"1c5145", "347662":"2b7056", "4c9170":"508b55",
		"27634d":"215645", "377858":"307052", "519257":"578f52",
		"d65239":"d54228", "bb5641":"bb402c", "34475a":"293e50",
		"f2e4c9":"f5e8cc", "e8d8bc":"ebd7b6", "f7f1df":"f6f1e4",
		"c74f37":"df4727", "9da954":"9aa649", "617f48":"647b38",
		"c89666":"bd9265", "80995b":"72873c", "a58c64":"a4895e"
	}
	var terrain := {"89a967":"81a843", "dfae70":"d7a260", "e8c995":"e7c288"}
	var library := {}
	for node in island.find_children("*","MeshInstance3D",true,false):
		var obj := node as MeshInstance3D
		for surface in obj.mesh.get_surface_count():
			var base := obj.mesh.surface_get_material(surface) as StandardMaterial3D
			if not base: continue
			var key := base.albedo_color.to_html(false)
			if library.has(base):
				obj.set_surface_override_material(surface,library[base])
				continue
			if terrain.has(key):
				var tile := ShaderMaterial.new()
				tile.shader = preload("res://world/ground.gdshader")
				tile.set_shader_parameter("pigment", Color(terrain[key]))
				tile.set_shader_parameter("lawn", key=="89a967")
				library[base] = tile
			elif palette.has(key) or key=="ffcd78":
				var mat := base.duplicate() as StandardMaterial3D
				mat.albedo_color = Color(palette.get(key,key))
				mat.metallic_specular = 0.18
				if key=="ffcd78":
					mat.emission_enabled = true
					mat.emission = Color("ffc162")
					lanterns.append(mat)
				library[base] = mat
			if library.has(base):
				obj.set_surface_override_material(surface,library[base])

func _open(p: Vector3, west: bool) -> bool:
	if not west:
		return Vector2(p.x+1.05,p.z-35.9).length()>3.35
	if p.x>-7.7 and p.x<6.0 and p.z>0.85 and p.z<9.3: return false
	if p.z>3.1 and p.z<10.7 and p.x>-8.65 and p.x< -6.8: return false
	if p.z>9.2 and p.x>-7.3 and p.x<0.7: return false
	if p.z> -0.75 and p.z<1.38 and p.x> -11.0: return false
	if p.x< -7.0 and p.z>0.4 and p.z<4.2: return false
	if p.x>6.0 and p.z> -4.0 and p.z<6.0: return false
	return Vector2(p.x-8.5,p.z+6.0).length()>3.9

func _positions(tile: MeshInstance3D, west: bool) -> Array[Vector3]:
	var data := tile.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var index: PackedInt32Array = data[Mesh.ARRAY_INDEX]
	var result: Array[Vector3] = []
	for i in range(0,index.size(),3):
		var a := vertices[index[i]]
		var b := vertices[index[i+1]]-a
		var c := vertices[index[i+2]]-a
		var normal := b.cross(c)
		if absf(normal.y)<0.70*normal.length(): continue
		var count := int(absf(normal.y)*2.1 + random.randf())
		for j in count:
			var u := random.randf()
			var v := random.randf()
			if u+v>1.0:
				u = 1.0-u
				v = 1.0-v
			var p := tile.transform*(a+u*b+v*c)
			if not _open(p,west): continue
			if sin(p.x*1.72+p.z*0.83)+cos(p.z*2.1-p.x*0.46)<-0.42 and random.randf()<0.85: continue
			result.append(p-Vector3.UP*0.024)
	return result

func _batch(label: String, mesh: Mesh, material: ShaderMaterial, points: Array[Vector3], plants: bool) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = points.size()
	for i in points.size():
		var scale := random.randf_range(0.52,1.4) if plants else 1.0
		var basis := Basis(Vector3.UP, random.randf()*TAU).scaled(Vector3.ONE*scale)
		mm.set_instance_transform(i, Transform3D(basis,points[i]))
		mm.set_instance_custom_data(i,Color(random.randf(),random.randf(),random.randf(),random.randf()))
	var obj := MultiMeshInstance3D.new()
	obj.name = label
	obj.multimesh = mm
	obj.material_override = material
	obj.extra_cull_margin = 2.0
	obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(obj)
	return obj

func _triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ua: Vector2, ub: Vector2, uc: Vector2) -> void:
	st.set_normal(Vector3.UP)
	st.set_uv(ua)
	st.add_vertex(a)
	st.set_uv(ub)
	st.add_vertex(b)
	st.set_uv(uc)
	st.add_vertex(c)

func _tuft() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 7:
		var az := i*2.4
		var axis := Vector3(cos(az),0,sin(az))
		var p := axis*random.randf_range(0.012,0.145)
		var w := axis.cross(Vector3.UP)*random.randf_range(0.017,0.042)
		var tip := p+axis*0.095+Vector3.UP*random.randf_range(0.13,0.34)
		_triangle(st,p-w,p+w,tip,Vector2.ZERO,Vector2.RIGHT,Vector2(0.5,1.0))
	return st.commit()

func _wings() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1.0,1.0]:
		var inner := Vector3(0,0,-0.025)
		var outer := Vector3(0,0,0.035)
		var wing := Vector3(0.105*s,0,0.088)
		var corner := Vector3(0.088*s,0,-0.005)
		var tail := Vector3(0.066*s,0,-0.063)
		_triangle(st,inner,outer,wing,Vector2.ZERO,Vector2.DOWN,Vector2.ONE)
		_triangle(st,inner,wing,corner,Vector2.ZERO,Vector2.ONE,Vector2.RIGHT)
		_triangle(st,inner,corner,tail,Vector2.ZERO,Vector2.ONE,Vector2.RIGHT)
	return st.commit()

func _flag(base: Vector3) -> void:
	var pole := MeshInstance3D.new()
	var stick := CylinderMesh.new()
	stick.top_radius = 0.033
	stick.bottom_radius = 0.05
	stick.height = 2.15
	stick.radial_segments = 8
	pole.mesh = stick
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color("765031")
	pole.material_override = wood
	holder.add_child(pole)
	pole.position = base + Vector3.UP*1.06
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 16:
		var u := float(i)/16
		var v := float(i+1)/16
		var a := Vector3(1.48*u,0.33*(1.0-u),0)
		var b := Vector3(a.x,-a.y,0)
		var c := Vector3(1.48*v,0.33*(1.0-v),0)
		var d := Vector3(c.x,-c.y,0)
		_triangle(st,a,b,c,Vector2(u,0),Vector2(u,1),Vector2(v,0))
		if i<15: _triangle(st,c,b,d,Vector2(v,0),Vector2(u,1),Vector2(v,1))
	var banner := MeshInstance3D.new()
	banner.mesh = st.commit()
	banner.material_override = cloth
	banner.extra_cull_margin = 0.6
	holder.add_child(banner)
	banner.position = base + Vector3.UP*1.77
	banner.rotation.y = -0.45

func update_time(t: float) -> void:
	time = t
	for mat in [grass,cloth,butterflies,fireflies]:
		mat.set_shader_parameter("clock_sec",t)

func set_dusk(amount: float) -> void:
	butterflies.set_shader_parameter("twilight",amount)
	fireflies.set_shader_parameter("twilight",amount)
	for swarm in swarms: swarm.visible = amount<0.58
	for light in dots: light.visible = amount>0.32
	for mat in lanterns: mat.emission_energy_multiplier = 0.13+amount*1.85
