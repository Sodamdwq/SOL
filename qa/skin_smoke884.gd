extends SceneTree

func _initialize():
 call_deferred("run")

func require_ok(ok:bool,message:String)->bool:
 if not ok:
  push_error("SKIN QA: "+message)
  quit(1)
 return ok

func run():
 var game=load("res://Main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 if not require_ok(is_instance_valid(game.skin_shop884),"shop missing"): return
 game.open_skin_shop884()
 game.select_skin884(0)
 var deadline=Time.get_ticks_msec()+50000
 while not game.skin_preview884.has("mesh837") and Time.get_ticks_msec()<deadline:
  await process_frame
 if not require_ok(game.skin_preview884.has("mesh837"),"GLB missing"): return
 if not require_ok(int(game.skin_preview884.get("skin_outfit884",0))==4,"classic outfit missing"): return
 if not require_ok(game.skin_preview884.has("authored846"),"classic FK not active"): return
 for i in range(8): await process_frame
 var out=OS.get_environment("SOL_QA_OUTPUT")
 if not out.is_empty(): game.skin_view884.get_texture().get_image().save_png(out+"/classic.png")
 game.select_skin884(1)
 for i in range(8): await process_frame
 if not require_ok(int(game.skin_preview884.get("skin_id884",-1))==1 and int(game.skin_preview884.get("skin_outfit884",-1))==0,"original skin not preserved"): return
 if not require_ok(game.skin_preview884.has("authored846"),"original FK not active"): return
 if not out.is_empty(): game.skin_view884.get_texture().get_image().save_png(out+"/original.png")
 game.equip_skin884()
 if not require_ok(int(game.config().akane_skin884)==1,"equip not in config"): return
 game.close_skin_shop884()
 game.start_practice87(0,1)
 await process_frame
 var u:Dictionary=game.units[game.local_id]
 if not require_ok(int(u.get("akane_skin884",-1))==1,"equipped skin not in match"): return
 var v:Dictionary={}
 for candidate in game.units.values():
  if candidate.get("practice_dummy87",false):
   v=candidate
   break
 if not require_ok(not v.is_empty(),"practice dummy missing"): return
 var dir:Vector3=(v.pos-u.pos).normalized()
 u.akane_parry_until812=game.match_time+.65
 u.akane_parry_start820=game.match_time
 u.akane_parry_dir812=dir
 u.akane_parry_rank812=1
 var before=game.shots.size()
 if not require_ok(game.akane_parry812(u,v.id,75.0,"magic",dir),"W block failed"): return
 if not require_ok(game.shots.size()>before and not bool(game.shots[-1].pierce),"W still pierces"): return
 if not require_ok(is_equal_approx(float(game.shots[-1].damage),(45.0+float(u.ad)*.75)*2.25),"W damage incorrect"): return
 print("SKIN QA PASS: shop, both models, common FK, selection persistence, W first-hit and damage")
 quit(0)
