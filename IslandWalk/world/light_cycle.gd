extends Node
## Полный оборот занимает восемь минут. Пока игрок не включит смену времени, свет постоянный.
const TITLES := ["День", "Закат", "Ночь", "Рассвет"]
const SKY_TOP := ["2381c4","514884","11224d","5079b5"]
const SKY_LOW := ["c2edf6","ffab72","4d78a9","ffcb9c"]
const TINT := ["ffefcd","ff9956","98beff","ffd294"]
const AMBIENT := ["b8d9ed","efc0c6","87b5ec","efcbd1"]
const HAZE := ["7db2c9","da866d","294470","d59889"]
const DIRECT := [0.55,0.52,0.24,0.58]
const DIFFUSE := [0.335,0.37,0.31,0.39]
const HORIZON := [1.01,0.93,0.59,0.98]
const ALT := [-43.0,-8.0,-28.0,-11.0]
const AZ := [-57.0,-148.0,-242.0,-322.0]
const DUSK := [0.0,0.64,1.0,0.37]
const GLOW := [0.0,1.0,0.0,0.67]

@onready var sun: DirectionalLight3D = $"../Sun"
@onready var env: Environment = $"../Day".environment
var sky := ShaderMaterial.new()
@onready var island = $"../Island"
@onready var stove: OmniLight3D = $"../Buildings/WarmLight2"
var angle := 0.0
var goal := 0.0
var automatic := false
var intensity := 1.0
var frozen := false
var flame_time := 0.0
var stars := MultiMeshInstance3D.new()
var star_material := StandardMaterial3D.new()

func _ready() -> void:
	sky.shader = preload("res://world/horizon.gdshader")
	env.sky.sky_material = sky
	var points := MultiMesh.new()
	points.transform_format = MultiMesh.TRANSFORM_3D
	var dot_mesh := SphereMesh.new()
	dot_mesh.radial_segments = 5
	dot_mesh.rings = 2
	dot_mesh.radius = 1.0
	dot_mesh.height = 2.0
	points.mesh = dot_mesh
	points.instance_count = 720
	var random := RandomNumberGenerator.new()
	random.seed = 733
	for j in points.instance_count:
		var az := random.randf_range(0, TAU)
		var y := random.randf_range(0.13,0.995)
		var scale_star := random.randf_range(0.18,0.55)
		var direction := Vector3(cos(az)*sqrt(1-y*y),y,sin(az)*sqrt(1-y*y))
		points.set_instance_transform(j, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*scale_star), direction*413.0))
	star_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	star_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	stars.multimesh = points
	stars.material_override = star_material
	stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(stars)
	_apply()

func next_time() -> String:
	automatic = false
	goal = floorf(goal + 0.002)+1.0
	return TITLES[int(goal)%4]

func toggle_cycle() -> bool:
	automatic = not automatic
	goal = angle
	return automatic

func _process(delta: float) -> void:
	if frozen:
		return
	flame_time += delta
	stove.light_energy = 0.62 + 0.075*sin(flame_time*8.6)+0.038*sin(flame_time*13.4)
	if automatic:
		goal += delta/120.0
	if angle != goal:
		angle = move_toward(angle,goal,delta*0.52)
		if angle >= 4.0:
			angle -= 4.0
			goal -= 4.0
		_apply()

func _apply() -> void:
	var i := floori(angle) % 4
	var j := (i+1)%4
	var blend := smoothstep(0.0,1.0,angle-floorf(angle))
	var night := lerpf(DUSK[i],DUSK[j],blend)
	sun.rotation_degrees = Vector3(lerpf(ALT[i],ALT[j],blend),lerpf(AZ[i],AZ[j]-(360.0 if j==0 else 0.0),blend),0)
	sun.light_color = Color(TINT[i]).lerp(Color(TINT[j]),blend)
	sun.light_energy = lerpf(DIRECT[i],DIRECT[j],blend)*intensity
	env.ambient_light_color = Color(AMBIENT[i]).lerp(Color(AMBIENT[j]),blend)
	env.ambient_light_energy = lerpf(DIFFUSE[i],DIFFUSE[j],blend)*intensity
	env.background_energy_multiplier = lerpf(HORIZON[i],HORIZON[j],blend)*intensity
	env.fog_light_color = Color(HAZE[i]).lerp(Color(HAZE[j]),blend)
	env.fog_density = 0.00125+0.00105*night
	var horizon := Color(SKY_LOW[i]).lerp(Color(SKY_LOW[j]),blend)
	var source := sun.global_basis.z.normalized()
	sky.set_shader_parameter("zenith",Color(SKY_TOP[i]).lerp(Color(SKY_TOP[j]),blend))
	sky.set_shader_parameter("horizon",horizon)
	sky.set_shader_parameter("celestial",source)
	sky.set_shader_parameter("glow",sun.light_color)
	sky.set_shader_parameter("night",smoothstep(0.65,0.97,night))
	sky.set_shader_parameter("afterglow",lerpf(GLOW[i],GLOW[j],blend))
	island.water.set_shader_parameter("sunlight",source)
	island.water.set_shader_parameter("sky_tint",horizon*env.background_energy_multiplier)
	island.water.set_shader_parameter("sun_tint",sun.light_color*intensity)
	island.set_twilight(night)
	stars.visible = night > 0.65
	star_material.albedo_color = Color(0.95,0.92,0.82,smoothstep(0.65,1.0,night)*0.82)
