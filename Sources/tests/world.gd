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
 game._pause(true)
 var t=island.time
 for i in 20: await process_frame
 check(t==island.time,"pause")
 game._pause(false)
 for phase in [1,2,3,0]:
  key(KEY_T)
  for i in 130:await process_frame
  print("phase ",cycle.angle," sun ",game.sun.light_energy," beam ",island.beam.get_shader_parameter("strength")," stars ",cycle.stars.visible)
  check(absf(cycle.angle-phase)<0.001,"phase")
  check(cycle.stars.visible==(phase==2),"stars")
 key(KEY_Y)
 for i in 120: await process_frame
 check(cycle.automatic and cycle.angle>0.01,"auto")
 key(KEY_Y)
 check(not cycle.automatic,"freeze")
 print("FAILURES = ",failed)
 quit(failed)
