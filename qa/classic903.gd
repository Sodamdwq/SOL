extends SceneTree

func _initialize():
 call_deferred("run")

func run():
 var game=load("res://Main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.open_skin_shop884()
 var out=OS.get_environment("SOL_QA_OUTPUT")
 for skin in [0,1]:
  game.select_skin884(skin)
  var deadline=Time.get_ticks_msec()+45000
  while Time.get_ticks_msec()<deadline:
   var preview:Dictionary=game.skin_preview884
   if preview.has("authored846") and int(preview.get("skin_id884",-1))==skin: break
   await process_frame
  var m:Dictionary=game.skin_preview884
  if not m.has("authored846") or int(m.get("skin_id884",-1))!=skin:
   push_error("CLASSIC903 FAIL: missing rig for skin "+str(skin))
   quit(1)
   return
  for k in range(12): await process_frame
  var sk:Skeleton3D=m.mesh_skeleton837
  var s:Dictionary=m.authored846
  var meshes=0
  var fingers=0
  if skin==0:
   for child in sk.get_children():
    if child is MeshInstance3D and str(child.name).begins_with("Classic903_"):
     if child.skin==null or child.skin.get_bind_count()!=sk.get_bone_count():
      push_error("CLASSIC903 FAIL: bad mesh binding")
      quit(1)
      return
     meshes+=1
    if child is MeshInstance3D and str(child.name).begins_with("ClassicRiggedHand901_"):
     fingers+=int(child.get_meta("finger_bones901",0))
   if meshes!=10 or fingers<20:
    push_error("CLASSIC903 FAIL: missing model pieces or finger joints")
    quit(1)
    return
  print("CLASSIC903 skin=",skin," bones=",sk.get_bone_count()," meshes=",meshes," finger_joints=",fingers," grip=",s.get("grip_right892"),",",s.get("grip_left892"))
  for j in range(3):
   game.skin_root884.rotation.y=[0.0,-.65,1.57][j]
   for k in range(3): await process_frame
   await RenderingServer.frame_post_draw
   if not out.is_empty():
    var img=game.skin_view884.get_texture().get_image()
    img.save_png(out+"/skin_"+str(skin)+"_"+str(j)+".png")
    var scale=640.0/float(maxi(img.get_width(),img.get_height()))
    img.resize(maxi(1,roundi(img.get_width()*scale)),maxi(1,roundi(img.get_height()*scale)),Image.INTERPOLATE_LANCZOS)
    img.save_jpg(out+"/preview_"+str(skin)+"_"+str(j)+".jpg",.88)
 print("CLASSIC903 PASS")
 quit(0)
