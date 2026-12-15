extends SceneTree
var game
var p
var fails:=0
func _initialize():
 call_deferred("go")
func go():
 game = load("res://Main.tscn").instantiate()
 root.add_child(game)
 p=game.get_node("Walker")
 p.set_physics_process(false)
 for i in 12:
  await step(Vector3.ZERO)
 print("spawn ",p.position," ground ",p.is_on_floor()," meshes ",game.get_node("Island").find_children("*","MeshInstance3D",true,false).size())
 print("sun ",game.sun.light_energy, " sky ",game.sky_env.background_energy_multiplier)
 game._brightness(-10)
 print("sun down ",game.sun.light_energy)
 game._brightness(10)
 await route("house",[-23,2.95,1.5],[[-13,1.5],[-8,3.5],[-1.3,3.5],[1.8,4.0],[2.0,5.25],[-1.5,3.5],[-6,3.5]])
 await go_path("entry",[[-8,3.5],[-8,0.3],[-6,0.3],[6.9,0.31],[8.5,0.31],[8.5,-4.12],[7.68,-4.12]])
 for i in 8:
  var x=7.68 if i%2==0 else 9.32
  var z=-7.91 if i%2==0 else -4.09
  await go_path("up%d"%i,[[x,z],[17.0-x,z]])
  if absf(p.position.y-(5.75+(i+1)*2.35))>0.2:
   print("FAIL FLOOR ",p.position)
   fails+=1
   break
 await go_path("balcony",[[6.0,-4.09],[6.05,-6.0],[6.14,-8.25],[8.6,-8.55],[10.98,-8.1],[11.3,-5.7],[10.89,-3.65],[9.32,-4.06]])
 for i in 8:
  var x=9.32 if i%2==0 else 7.68
  var z=-7.91 if i%2==0 else -4.09
  await go_path("down%d"%i,[[x,z],[17.0-x if i<7 else 8.5,z]])
  if absf(p.position.y-(24.55-(i+1)*2.35))>0.2:
   print("FAIL FLOOR ",p.position)
   fails+=1
   break
 await go_path("exit",[[8.5,-2.61],[8.5,.23],[6.7,.35]])
 p.position=Vector3(-23,2.96,1.5)
 p.velocity=Vector3.ZERO
 for i in 75:
  await step(Vector3.LEFT)
  if i>30 and p.position.x >= -23.02:
   print("respawn PASS ",p.position)
   break
  if i==74: print("failed water ",p.position);fails+=1
 p.reset()
 for i in 16:await step(Vector3.ZERO)
 p.jump_queued=true
 var high=0.0
 for i in 60:
  await step(Vector3.ZERO)
  high=maxf(high,p.position.y)
 print("jump max ",high," landed ",p.position)
 game._set_view(true)
 print("view ",game.get_viewport().get_camera_3d().name)
 game._pause(true)
 game._pause(false)
 game._set_view(false)
 print("view ",game.get_viewport().get_camera_3d().name)
 game.get_node("Surf").stop()
 game.get_node("Step").stop()
 game.set_physics_process(false)
 for i in 12:
  OS.delay_msec(15)
  await process_frame
 game.queue_free()
 for i in 12:await process_frame
 print("FAILURES = ",fails)
 quit(fails)
func step(dir:Vector3):
 await physics_frame
 p.walk(dir,false,1.0/60)
func route(label,start,targets):
 p.position=Vector3(start[0],start[1],start[2])
 p.velocity=Vector3.ZERO
 for i in 17:await step(Vector3.ZERO)
 await go_path(label,targets)
func go_path(label,targets):
 for point in targets:
  var target:=Vector3(point[0],0,point[1])
  var last:Vector3 = p.position
  for i in 650:
   var dir:Vector3=target-p.position
   dir.y=0
   if dir.length() < 0.075: break
   await step(dir.normalized())
   if i % 30 == 29:
    if last.distance_to(p.position)<0.14 or i>590:
     print(label," FAIL ",target," stuck ",p.position)
     fails+=1
     return
    last=p.position
  print(label, " -> ", p.position)
