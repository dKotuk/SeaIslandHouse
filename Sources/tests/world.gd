extends SceneTree
var game
var failed=0
func _initialize():
 call_deferred("go")
func key(k):
 var ev=InputEventKey.new()
 ev.physical_keycode=k
 ev.pressed=true
 game._unhandled_input(ev)
func check(ok,title):
 if not ok:
  failed+=1
  print("FAIL ",title)
func go():
 game = load("res://Main.tscn").instantiate()
 root.add_child(game)
 var island=game.get_node("Island")
 var cycle=game.get_node("TimeOfDay")
 var coast=island.life
 var ocean=island.channel
 for field in ["GrassBlades","HighlandBlades"]:
  check(coast.holder.get_node(field).multimesh.instance_count>100,field)
 check(coast.swarms[0].visible and not coast.dots[0].visible,"day fauna")
 check(ocean.swimmers.size()==2 and ocean.splashes.size()==4,"channel wildlife")
 var mesh=island.get_node("Tide").mesh
 print("water ",mesh.get_aabb()," surfaces ",mesh.get_surface_count())
 var ar=mesh.surface_get_arrays(0)
 print("colors ",ar[Mesh.ARRAY_COLOR].size()," uv ",ar[Mesh.ARRAY_TEX_UV].size())
 var ref={}
 for k in ["Boat","Gull1","Gull2/WingL","Sail0","Float1","Mist0","Pine","PineHill2","Gull6","Cabin/Smoke0","RotatingLens"]:
  ref[k]=island.get_node(k).global_transform
 for i in 80:await process_frame
 for k in ref:
  check(island.get_node(k).global_transform!=ref[k],k)
 island.time=2.7
 island._process(0.0)
 check(ocean.swimmers[0].visible and ocean.splashes[0].visible,"breach and foam")
 game._pause(true)
 var dolphin=ocean.swimmers[0].transform
 var shader_time=coast.grass.get_shader_parameter("clock_sec")
 var t=island.time
 for i in 20: await process_frame
 check(t==island.time,"pause")
 check(dolphin==ocean.swimmers[0].transform,"freeze dolphin")
 for material in [coast.grass,coast.cloth,coast.butterflies,coast.fireflies,ocean.rings[0],island.water]:
  check(shader_time==material.get_shader_parameter("clock_sec"),"freeze waves and wind")
 game._pause(false)
 for phase in [1,2,3,0]:
  key(KEY_T)
  for i in 130:await process_frame
  print("phase ",cycle.angle," sun ",game.sun.light_energy," beam ",island.beam.get_shader_parameter("strength")," stars ",cycle.stars.visible)
  check(absf(cycle.angle-phase)<0.001,"phase")
  check(cycle.stars.visible==(phase==2),"stars")
  if phase==2:
   check(coast.dots[1].visible and not coast.swarms[1].visible,"night fauna")
  if phase==0:
   check(not coast.dots[0].visible and coast.swarms[0].visible,"return to day")
 key(KEY_Y)
 for i in 120: await process_frame
 check(cycle.automatic and cycle.angle>0.01,"auto")
 key(KEY_Y)
 check(not cycle.automatic,"freeze")
 print("FAILURES = ",failed)
 quit(failed)
