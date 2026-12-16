extends SceneTree

func _initialize():
 call_deferred("run")

func check891(ok:bool,message:String)->bool:
 if not ok:
  push_error("SKIN FAIL: "+message)
  quit(1)
 return ok

func run():
 var game=load("res://Main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 if not check891(is_instance_valid(game.skin_shop884),"shop missing"): return
 game.open_skin_shop884()
 game.select_skin884(0)
 var deadline=Time.get_ticks_msec()+50000
 while not game.skin_preview884.has("authored846") and Time.get_ticks_msec()<deadline:
  await process_frame
 if not check891(game.skin_preview884.has("authored846"),"classic FK missing"): return
 var sk:Skeleton3D=game.skin_preview884.mesh_skeleton837
 var limbs=0
 for child in sk.get_children():
  if child is MeshInstance3D and (str(child.name).begins_with("ContinuousLeg891") or str(child.name).begins_with("ContinuousSleeve891")):
   if not check891(child.skin!=null and child.mesh.get_surface_count()==1,"invalid limb mesh"): return
   limbs+=1
 if not check891(limbs==4,"four continuous weighted limbs required"): return
 var out=OS.get_environment("SOL_QA_OUTPUT")
 for j in range(3):
  game.skin_root884.rotation.y=[0.0,-.55,PI*.5][j]
  for k in range(5): await process_frame
  await RenderingServer.frame_post_draw
  if not out.is_empty():
   var img=game.skin_view884.get_texture().get_image()
   img.save_png(out+"/classic_"+str(j)+".png")
   var scale=480.0/float(maxi(img.get_width(),img.get_height()))
   img.resize(maxi(1,roundi(img.get_width()*scale)),maxi(1,roundi(img.get_height()*scale)),Image.INTERPOLATE_LANCZOS)
   img.save_jpg(out+"/preview_"+str(j)+".jpg",.82)
 game.select_skin884(1)
 for k in range(8): await process_frame
 if not check891(int(game.skin_preview884.get("skin_id884",-1))==1 and game.skin_preview884.has("authored846"),"original skin missing"): return
 print("SKIN891 PASS")
 quit(0)
