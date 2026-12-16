extends Node3D
# Isolated, repeatable visual regression capture. Uses the production model
# and pose functions. This is a visual harness, not a combat simulation.
const RIG=preload("res://scripts/akane_rig836.gd")
const MESH=preload("res://scripts/akane_mesh837.gd")
const CHOREO=preload("res://scripts/akane_choreography846.gd")
const PREC=preload("res://scripts/akane_precision839.gd")
const STEP=1.0/60.0
const W=480
const H=360
const VIEWS=["front","side","rear","game"]
var out_dir=""
var actor:Node3D
var model:Dictionary={}
var views:Array=[]
var cameras:Array=[]
var status:Label
var bones:FileAccess
var metrics:FileAccess
var report:Dictionary={}
var last_bones:Dictionary={}
var last_tip=Vector3.ZERO
var last_valid=false
var last_feet:Dictionary={}
var step_count=0
var clock=0.0
var stats:Dictionary={}
var sheets:Array=[]
var sheet_count=0
var sheet_frames:Array=[]
var captured=0

func _ready():
 get_window().mode=Window.MODE_WINDOWED
 get_window().size=Vector2i(1152,864)
 get_window().title="SOL Animation QA - Akane"
 call_deferred("run")

func material(c:Color)->StandardMaterial3D:
 var m=StandardMaterial3D.new()
 m.albedo_color=c
 m.roughness=.9
 return m

func box_at(p:Vector3,size:Vector3,c:Color):
 var mi=MeshInstance3D.new()
 var mesh=BoxMesh.new()
 mesh.size=size
 mi.mesh=mesh
 mi.material_override=material(c)
 add_child(mi)
 mi.position=p

func build_stage():
 var env=WorldEnvironment.new()
 var e=Environment.new()
 e.background_mode=Environment.BG_COLOR
 e.background_color=Color("202833")
 e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 e.ambient_light_color=Color("dce7f5")
 e.ambient_light_energy=.75
 env.environment=e
 add_child(env)
 var key=DirectionalLight3D.new()
 key.rotation_degrees=Vector3(-48,-32,0)
 key.light_energy=1.25
 key.shadow_enabled=true
 add_child(key)
 var fill=DirectionalLight3D.new()
 fill.rotation_degrees=Vector3(-25,145,0)
 fill.light_energy=.50
 add_child(fill)
 box_at(Vector3(0,-.055,0),Vector3(32,.10,32),Color("485360"))
 for i in range(-15,16):
  box_at(Vector3(i,.001,0),Vector3(.013,.002,30),Color("667380"))
  box_at(Vector3(0,.001,i),Vector3(30,.002,.013),Color("667380"))
 box_at(Vector3(0,.003,0),Vector3(.035,.003,30),Color("a2b8c8"))
 box_at(Vector3(0,.003,0),Vector3(30,.003,.035),Color("a2b8c8"))
 var ui=CanvasLayer.new()
 add_child(ui)
 var root=VBoxContainer.new()
 ui.add_child(root)
 root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 root.add_theme_constant_override("separation",4)
 status=Label.new()
 root.add_child(status)
 status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 status.add_theme_font_size_override("font_size",22)
 var grid=GridContainer.new()
 grid.columns=2
 grid.size_flags_vertical=Control.SIZE_EXPAND_FILL
 root.add_child(grid)
 for i in range(4):
  var vp=SubViewport.new()
  vp.size=Vector2i(W,H)
  vp.world_3d=get_viewport().find_world_3d()
  vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
  vp.msaa_3d=Viewport.MSAA_2X
  add_child(vp)
  views.append(vp)
  var cam=Camera3D.new()
  vp.add_child(cam)
  cam.projection=Camera3D.PROJECTION_ORTHOGONAL
  cam.size=3.65 if i!=3 else 5.4
  cam.current=true
  cameras.append(cam)
  var col=VBoxContainer.new()
  col.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  col.size_flags_vertical=Control.SIZE_EXPAND_FILL
  grid.add_child(col)
  var title=Label.new()
  title.text=VIEWS[i].to_upper()
  title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  col.add_child(title)
  var tex=TextureRect.new()
  tex.texture=vp.get_texture()
  tex.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
  tex.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
  tex.custom_minimum_size=Vector2(420,315)
  tex.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  tex.size_flags_vertical=Control.SIZE_EXPAND_FILL
  col.add_child(tex)
 reset_actor()
 update_cameras()

func reset_actor():
 if is_instance_valid(actor):
  remove_child(actor)
  actor.queue_free()
 actor=Node3D.new()
 add_child(actor)
 var body=Node3D.new()
 actor.add_child(body)
 model={"node":actor,"body":body}
 RIG.install836(model)
 MESH.install837(model)
 last_bones={}
 last_feet={}
 last_valid=false

func update_cameras():
 var center=actor.position+Vector3(0,1.11,0)
 var offsets=[Vector3(0,.25,6),Vector3(6,.25,0),Vector3(0,.25,-6),Vector3(0,19,23)]
 for i in range(4):
  cameras[i].position=center+offsets[i]
  cameras[i].look_at(center)

func cases()->Array:
 # Times reproduce the current Q/W/E/R visual windows; attack cadence is
 # deliberately exercised at normal and accelerated rates.
 return [
 {"name":"01_idle","duration":1.6,"events":[],"moves":[]},
 {"name":"02_run_stop","duration":2.5,"events":[],"moves":[[.25,1.60]]},
 {"name":"03_basic_combo","duration":3.4,"events":[[.30,.32,5,false],[1.22,.32,5,false],[2.14,.32,5,false]],"moves":[]},
 {"name":"04_fast_combo_move","duration":2.4,"events":[[.25,.32,5,false],[.66,.32,5,false],[1.07,.32,5,false]],"moves":[[1.34,2.05]],"awake":true},
 {"name":"05_q_reverse","duration":1.9,"events":[[.35,.25,0,false],[.76,.25,0,true]],"moves":[[1.12,1.55]]},
 {"name":"06_w_guard","duration":3.0,"events":[[.35,.65,1,false],[1.65,.65,1,false]],"moves":[],"block_time":1.94},
 {"name":"07_e_chain","duration":2.1,"events":[[.28,.34,2,false],[.98,.34,2,true]],"moves":[]},
 {"name":"08_r_awaken","duration":2.8,"events":[[.24,.30,4,false],[.54,.70,3,false],[1.55,.32,5,false]],"moves":[[1.95,2.48]],"awake_after":1.24},
 {"name":"09_attack_to_move","duration":1.8,"events":[[.35,.32,5,false]],"moves":[[.56,1.35]]},
 {"name":"10_death","duration":2.1,"events":[],"moves":[],"death":.45},
 {"name":"11_walk_stop","duration":2.9,"events":[],"moves":[[.35,2.05]],"move_speed":2.15},
 {"name":"12_death_from_run","duration":2.5,"events":[],"moves":[[.15,.83]],"death":.83}
 ]

func state_at(c:Dictionary,t:float)->Dictionary:
 var u={"moving":false,"attack_anim":0.0,"akane_pose814":-1,"akane_pose_from814":0.0,"akane_pose_until814":0.0,"akane_pose_reverse820":false,"akane_awake_until820":0.0}
 if bool(c.get("awake",false)) or t>=float(c.get("awake_after",999.0)):
  u.akane_awake_until820=clock+10.0
 for span in c.moves:
  if t>=float(span[0]) and t<float(span[1]): u.moving=true
 for ev in c.events:
  var start=float(ev[0])
  var duration=float(ev[1])
  var kind=int(ev[2])
  if t<start or t>=start+duration: continue
  if kind==5:
   u.akane_visual_attack_id867=int(start*10000.0)+1
   u.akane_visual_attack_start867=clock-(t-start)
   u.akane_visual_attack_duration867=duration
   u.attack_anim=maxf(0.0,duration-(t-start))
   # Reproduce the old damage callback raising attack_anim mid-swing.
   if t-start>=duration*.60 and t-start<duration*.60+STEP:
    u.attack_anim+=.065
  elif kind==4:
   u.cast75={"i":3,"start":clock-(t-start),"end":clock-(t-start)+duration}
  else:
   u.akane_pose814=kind
   u.akane_pose_from814=clock-(t-start)
   u.akane_pose_until814=u.akane_pose_from814+duration
   u.akane_pose_reverse820=bool(ev[3])
   u.attack_anim=maxf(0.0,(.25 if kind==0 else .28)-(t-start))
   if kind==2 and t-start<.25:
    u.akane_dash831={"second":bool(ev[3])}
    u.moving=true
  break
 if c.has("block_time") and t>=float(c.block_time):
  u.akane_block_frame820=clock-(t-float(c.block_time))
 return u

func csv_text(s:String)->String:
 return '"'+s.replace('"','""')+'"'

func num(f:float)->String:
 return "%.6f"%f if is_finite(f) else ""

func vec(v:Vector3)->Array:
 return [num(v.x),num(v.y),num(v.z)]

func quat(q:Quaternion)->Array:
 return [num(q.x),num(q.y),num(q.z),num(q.w)]

func row(file:FileAccess,items:Array):
 var a=PackedStringArray()
 for x in items: a.append(str(x))
 file.store_line(",".join(a))

func gap_segment(p:Vector3,a:Vector3,b:Vector3)->float:
 var d=b-a
 var t=clampf((p-a).dot(d)/maxf(.000001,d.length_squared()),0.0,1.0)
 return p.distance_to(a+d*t)

func record(case_name:String,frame:int,t:float):
 var imported=model.has("mesh_skeleton837")
 var sk:Skeleton3D=model.get("mesh_skeleton837",model.rig836)
 sk.force_update_all_bone_transforms()
 var clip_state:Dictionary=model.get("authored846",{})
 var active_clip=not clip_state.is_empty()
 var clip_name=str(clip_state.get("name","procedural_fallback"))
 var backend="akane_authored" if active_clip else ("procedural_glb" if imported else "procedural_proxy")
 var info:Dictionary=model.get("motion839",{})
 var max_speed=0.0
 var max_joint=""
 for i in range(sk.get_bone_count()):
  var name=sk.get_bone_name(i)
  var g=sk.get_bone_global_pose(i)
  var p=sk.to_global(g.origin)
  var q=sk.get_bone_pose_rotation(i).normalized()
  var speed=0.0
  if last_bones.has(name):
   var old:Quaternion=last_bones[name]
   speed=rad_to_deg(2.0*acos(clampf(absf(old.dot(q)),0.0,1.0)))/STEP
  last_bones[name]=q
  if speed>max_speed:
   max_speed=speed
   max_joint=name
  row(bones,[case_name,frame,num(t),i,sk.get_bone_parent(i),csv_text(name)]+vec(p)+quat(q)+[num(speed)])
 var mp:Dictionary=model.get("mesh_mapping837",{})
 if active_clip and clip_state.has("map"): mp=clip_state.map
 var grip_error=-1.0
 var edge_dot=-2.0
 var tip_speed=-1.0
 var blade_body_gap=-1.0
 var saya_mouth=Vector3.ZERO
 var saya_tip=Vector3.ZERO
 var saya_present=false
 var saya:Node3D=model.get("mesh_sheath838")
 if is_instance_valid(saya):
  saya_present=true
  saya_mouth=model.body.to_local(saya.to_global(Vector3.ZERO))
  saya_tip=model.body.to_local(saya.to_global(Vector3(0,0,1.46)))
 var foot_y=[-1.0,-1.0]
 var foot_speed=[-1.0,-1.0]
 var toe_y=[-1.0,-1.0]
 var toe_speed=[-1.0,-1.0]
 var wp:Node3D=model.get("mesh_weapon837")
 if is_instance_valid(wp) and mp.has(11):
  var grip=wp.to_global(Vector3(0,0,-.09))
  var h=sk.get_bone_global_pose(int(mp[11]))
  var hand=sk.to_global(h.origin)
  var ik:Dictionary=model.get("ik839",{})
  var hi:Dictionary=clip_state.get("hand_right",ik.get("right",{}))
  if not hi.is_empty():
   var f=sk.global_transform.basis.orthonormalized()*h.basis.orthonormalized()*hi.frame
   hand+=f.y.normalized()*float(hi.length)*model.body.global_transform.basis.get_scale().y
  grip_error=grip.distance_to(hand)
  if clip_state.has("grip_front853") and mp.has(8):
   var front=wp.to_global(Vector3(0,0,float(clip_state.grip_front853)))
   var rear=wp.to_global(Vector3(0,0,float(clip_state.grip_rear853)))
   var lh=sk.get_bone_global_pose(int(mp[8]))
   var li:Dictionary=clip_state.hand_left
   var lf=sk.global_transform.basis.orthonormalized()*lh.basis.orthonormalized()*li.frame
   var lp=sk.to_global(lh.origin)+lf.y.normalized()*float(li.length)*model.body.global_transform.basis.get_scale().y
   grip_error=maxf(front.distance_to(hand),rear.distance_to(lp))
  var tip=wp.to_global(Vector3(0,0,1.16))
  var axis=wp.global_transform.basis.z.normalized()
  var edge=-wp.global_transform.basis.x.normalized()
  if last_valid:
   var velocity=(tip-last_tip)/STEP
   tip_speed=velocity.length()
   var lateral=velocity-axis*velocity.dot(axis)
   if lateral.length()>.15: edge_dot=edge.dot(lateral.normalized())
  last_tip=tip
  last_valid=true
  # Conservative clearance proxy: blade sampled against torso/head/legs.
  # This is not exact skinned-mesh collision and cannot certify penetration.
  blade_body_gap=INF
  for k in range(1,9):
   var p=wp.to_global(Vector3(0,0,.175+1.36*float(k)/9.0))
   for pair in [[1,3,.19],[3,5,.13],[12,13,.10],[13,14,.075],[15,16,.10],[16,17,.075]]:
    if mp.has(pair[0]) and mp.has(pair[1]):
     var a=sk.to_global(sk.get_bone_global_pose(int(mp[pair[0]])).origin)
     var b=sk.to_global(sk.get_bone_global_pose(int(mp[pair[1]])).origin)
     blade_body_gap=minf(blade_body_gap,gap_segment(p,a,b)-float(pair[2]))
  if not is_finite(blade_body_gap): blade_body_gap=-1.0
 for j in range(2):
  var id=14 if j==0 else 17
  if not mp.has(id): continue
  var p=sk.to_global(sk.get_bone_global_pose(int(mp[id])).origin)
  foot_y[j]=p.y
  if last_feet.has(id):
   var previous:Vector3=last_feet[id]
   var diff=p-previous
   foot_speed[j]=Vector2(diff.x,diff.z).length()/STEP
  last_feet[id]=p
  var toe_id=27 if j==0 else 28
  if mp.has(toe_id):
   var toe=sk.to_global(sk.get_bone_global_pose(int(mp[toe_id])).origin)
   toe_y[j]=toe.y
   if last_feet.has(toe_id):
    var prev_toe:Vector3=last_feet[toe_id]
    var toe_diff=toe-prev_toe
    toe_speed[j]=Vector2(toe_diff.x,toe_diff.z).length()/STEP
   last_feet[toe_id]=toe
 row(metrics,[case_name,frame,num(t),backend,csv_text(clip_name),info.get("kind",-1),num(float(info.get("p",0.0))),num(grip_error),num(edge_dot),num(tip_speed),num(blade_body_gap),num(foot_y[0]),num(foot_y[1]),num(foot_speed[0]),num(foot_speed[1]),num(max_speed),csv_text(max_joint),int(saya_present)]+vec(saya_mouth)+vec(saya_tip)+[num(toe_y[0]),num(toe_y[1]),num(toe_speed[0]),num(toe_speed[1]),num(float(clip_state.get("phase",0.0)))])
 stats.backends[backend]=int(stats.backends.get(backend,0))+1
 stats.clips[clip_name]=int(stats.clips.get(clip_name,0))+1
 if max_speed>float(stats.max_joint_deg_s):
  stats.max_joint_deg_s=max_speed
  stats.max_joint=max_joint
  stats.max_joint_frame=frame
 if grip_error>=0: stats.max_grip_gap=maxf(float(stats.max_grip_gap),grip_error)
 if edge_dot>=-1.0 and int(info.get("kind",-1)) in [0,2,3,5] and float(info.get("p",0.0))>.25 and float(info.get("p",0.0))<.76:
  stats.edge_samples=int(stats.edge_samples)+1
  stats.edge_sum=float(stats.edge_sum)+edge_dot
  if edge_dot<0.0: stats.edge_wrong_frames=int(stats.edge_wrong_frames)+1
 if blade_body_gap<0.0 and blade_body_gap!=-1.0: stats.clearance_warning_frames=int(stats.clearance_warning_frames)+1
 if not report.has("bone_names"):
  var names=[]
  for i in range(sk.get_bone_count()): names.append(sk.get_bone_name(i))
  report.bone_names=names
  report.bone_count=names.size()

func capture(case_name:String,frame:int,key:bool)->bool:
 update_cameras()
 await get_tree().process_frame
 await RenderingServer.frame_post_draw
 var composite=Image.create_empty(W*2,H*2,false,Image.FORMAT_RGB8)
 for i in range(4):
  var im:Image=views[i].get_texture().get_image()
  if im==null or im.is_empty(): return false
  im.convert(Image.FORMAT_RGB8)
  composite.blit_rect(im,Rect2i(0,0,W,H),Vector2i((i%2)*W,(i/2)*H))
  if key and sheet_count<8:
   sheets[i].blit_rect(im,Rect2i(0,0,W,H),Vector2i((sheet_count%4)*W,(sheet_count/4)*H))
 var err=composite.save_png(out_dir+"/frames/"+case_name+"/%04d.png"%frame)
 if err!=OK: return false
 if key:
  sheet_frames.append(frame)
  sheet_count+=1
 captured+=1
 return true

func save_report():
 var f=FileAccess.open(out_dir+"/report.json",FileAccess.WRITE)
 if f!=null:
  f.store_string(JSON.stringify(report,"  "))
  f.close()

func run():
 out_dir=OS.get_environment("SOL_QA_OUTPUT")
 if out_dir.is_empty(): out_dir=ProjectSettings.globalize_path("user://animation_qa")
 DirAccess.make_dir_recursive_absolute(out_dir+"/frames")
 DirAccess.make_dir_recursive_absolute(out_dir+"/sheets")
 report={"version":ProjectSettings.get_setting("application/config/version"),"champion":"Akane","simulation_hz":60,"capture_hz":15,"views":VIEWS,"cases":[],"limitations":["Isolated visual harness, not live multiplayer or hit detection.","Clearance estimates use bone capsules, not exact mesh collision.","Animation timings follow current visual windows; combo cadence includes a stress test.","No video is uploaded automatically."]}
 build_stage()
 status.text="Loading character and animation assets..."
 MESH.start837(self)
 var begin=Time.get_ticks_msec()
 # Wait for both animation packs, or use the same fallback the game uses.
 while Time.get_ticks_msec()-begin<105000:
  MESH.install837(model)
  if model.has("mesh837"): break
  await get_tree().create_timer(.25).timeout
 report.imported_glb=model.has("mesh837")
 report.motion_banks=0
 report.motion_source="Akane original choreography"
 report.flex_vertex_counts=model.get("flex845",{}).get("counts",[])
 var catalog_names=[]
 catalog_names=["akane_guard_idle","akane_run","akane_cut_down","akane_cut_up","akane_cut_cross","akane_q","akane_q_reverse","akane_guard","akane_dash","akane_dash_reverse","akane_whirl","akane_focus","akane_fall"]
 catalog_names.sort()
 report.available_clips=catalog_names
 report.asset_status="ready" if report.imported_glb else "partial_or_fallback"
 save_report()
 bones=FileAccess.open(out_dir+"/bones.csv",FileAccess.WRITE)
 metrics=FileAccess.open(out_dir+"/metrics.csv",FileAccess.WRITE)
 if bones==null or metrics==null:
  push_error("SOL QA cannot create CSV files")
  get_tree().quit(2)
  return
 bones.store_line("case,frame,time,bone_index,parent_index,bone,x,y,z,qx,qy,qz,qw,angular_deg_s")
 metrics.store_line("case,frame,time,backend,clip,kind,phase,grip_gap,edge_alignment,tip_speed,blade_clearance_est,left_ankle_y,right_ankle_y,left_ankle_horizontal_speed,right_ankle_horizontal_speed,max_joint_deg_s,max_joint,saya_present,saya_mouth_x,saya_mouth_y,saya_mouth_z,saya_tip_x,saya_tip_y,saya_tip_z,left_toe_y,right_toe_y,left_toe_horizontal_speed,right_toe_horizontal_speed,authored_phase")
 for c in cases():
  var case_name:String=c.name
  status.text="Capturing "+case_name+"  |  "+str(captured)+" frames"
  reset_actor()
  DirAccess.make_dir_recursive_absolute(out_dir+"/frames/"+case_name)
  var count=int(ceil(float(c.duration)/STEP))
  sheets=[]
  for i in range(4): sheets.append(Image.create_empty(W*4,H*2,false,Image.FORMAT_RGB8))
  sheet_count=0
  sheet_frames=[]
  stats={"name":case_name,"frames":count+1,"backends":{},"clips":{},"max_joint_deg_s":0.0,"max_joint":"","max_joint_frame":0,"max_grip_gap":-1.0,"edge_samples":0,"edge_sum":0.0,"edge_wrong_frames":0,"clearance_warning_frames":0}
  # Warm up the actual rendering pipeline from a common stable stance.
  for i in range(24):
   clock+=STEP
   RIG.pose836(model,{},clock,STEP)
   MESH.update837(model)
  for frame in range(count+1):
   var t=frame*STEP
   clock+=STEP
   var u=state_at(c,t)
   if bool(u.moving):
    actor.position.z+=(22.0 if u.has("akane_dash831") else float(c.get("move_speed",5.8)))*STEP
   var death=-1.0
   if t>=float(c.get("death",999.0)): death=clampf((t-float(c.death))/.70,0.0,1.0)
   RIG.pose836(model,u,clock,STEP,death)
   MESH.update837(model)
   record(case_name,frame,t)
   if frame%4==0 or frame==count:
    var key=sheet_count<8 and (frame>=roundi(float(sheet_count)*count/7.0) or frame==count)
    if not await capture(case_name,frame,key):
     push_error("SOL QA rendering failed")
     report.error="PNG capture failed"
     save_report()
     get_tree().quit(3)
     return
  for i in range(4):
   sheets[i].save_png(out_dir+"/sheets/"+case_name+"_"+VIEWS[i]+".png")
  stats.sheet_frames=sheet_frames.duplicate()
  stats.edge_mean=float(stats.edge_sum)/int(stats.edge_samples) if int(stats.edge_samples)>0 else null
  report.cases.append(stats.duplicate(true))
  bones.flush()
  metrics.flush()
  save_report()
 bones.close()
 metrics.close()
 report.captured_frames=captured
 report.completed=true
 save_report()
 status.text="Capture complete"
 print("SOL QA completed: ",out_dir)
 get_tree().quit(0)
