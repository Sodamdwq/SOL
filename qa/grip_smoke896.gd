extends SceneTree

func _initialize():
 call_deferred("run")

func run():
 var game=load("res://Main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.open_skin_shop884()
 game.select_skin884(1)
 var deadline=Time.get_ticks_msec()+45000
 while not game.skin_preview884.has("authored846") and Time.get_ticks_msec()<deadline:
  await process_frame
 if not game.skin_preview884.has("authored846"):
  push_error("GRIP FAIL: missing authored rig")
  quit(1)
  return
 for k in range(12): await process_frame
 var m:Dictionary=game.skin_preview884
 var s:Dictionary=m.authored846
 var r=float(s.get("grip_right892",999.0))
 var l=float(s.get("grip_left892",999.0))
 var side=float(s.get("wrist_order894",-999.0))
 var axis=float(s.get("grip_axis_order894",-999.0))
 print("GRIP894 right=",r," left=",l," wrist_order=",side," axis_order=",axis," palmR=",s.get("palm_right892")," palmL=",s.get("palm_left892"))
 var out=OS.get_environment("SOL_QA_OUTPUT")
 for j in range(3):
  game.skin_root884.rotation.y=[0.0,-.65,1.57][j]
  for k in range(3): await process_frame
  await RenderingServer.frame_post_draw
  if not out.is_empty():
   var img=game.skin_view884.get_texture().get_image()
   img.save_png(out+"/grip_"+str(j)+".png")
   var scale=540.0/float(maxi(img.get_width(),img.get_height()))
   img.resize(maxi(1,roundi(img.get_width()*scale)),maxi(1,roundi(img.get_height()*scale)),Image.INTERPOLATE_LANCZOS)
   img.save_jpg(out+"/preview_"+str(j)+".jpg",.88)
 print("FOREARM896 crossed=",s.get("forearms_cross896")," elbow_order=",s.get("elbow_order896")," blade_lateral=",s.get("sword_lateral896")," blade_forward=",s.get("sword_forward896"))
 if r>.045 or l>.045 or side<.015 or axis<.035 or bool(s.get("forearms_cross896",true)) or float(s.get("elbow_order896",0.0))<.10 or float(s.get("sword_lateral896",1.0))>.22 or float(s.get("sword_forward896",0.0))<.50 or float(s.get("palm_right892",0.0))<.93 or float(s.get("palm_left892",0.0))<.93:
  push_error("GRIP FAIL: wrist ordering or handle contact")
  quit(1)
  return
 print("GRIP896 PASS")
 quit(0)
