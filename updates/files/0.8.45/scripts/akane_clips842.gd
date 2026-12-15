extends RefCounted
# Quaternius Universal Animation Libraries 1 & 2, CC0.
# Original in-place motion data, not synthetic pose curves. Source is loaded
# from a published CC0 mirror with SHA-256 verification before import.
const URL1="https://github.com/WaviestSun/atelier-packs/releases/download/characters-1/UAL1_Standard.glb"
const HASH1="69591853d817488edaa8fd9bf8fc1d821eaeaf789f8627b3cd23b41c4ed67997"
const URL2="https://github.com/WaviestSun/atelier-packs/releases/download/packs-2/Universal-Animation-Library-2-Standard.zip"
const HASH2="4008ea208a604773a2b2177d965f0f5d3195498b5bf838c3f5785d68e95f2a68"
const CACHE1="user://sol_ual1_cc0.glb"
const CACHE2="user://sol_ual2_cc0.zip"
const PREC=preload("res://scripts/akane_precision839.gd")
static var banks:Array=[]
static var started=false
static var catalog:Dictionary={}
static var host_ref:Node
static var aliases={
 1:["hips","pelvis","hip"],
 2:["spine","spine01","spine1","lowerback"],
 3:["upperchest","spine03","spine3","chest","spine02","spine2"],
 29:["spine02","spine1","spine2","chest"],
 4:["neck","neck01","neck1","neck02"],
 5:["head","head01"],
 6:["upperarml","upperarmleft","leftarm","leftupperarm","arml"],
 7:["lowerarml","forearml","leftforearm","leftlowerarm","lowerarmleft"],
 8:["handl","lefthand","leftwrist"],
 9:["upperarmr","upperarmright","rightarm","rightupperarm","armr"],
 10:["lowerarmr","forearmr","rightforearm","rightlowerarm","lowerarmright"],
 11:["handr","righthand","rightwrist"],
 12:["thighl","leftthigh","leftupleg","upperlegl","leftupperleg"],
 13:["calfl","shinl","leftleg","leftlowerleg","lowerlegl"],
 14:["footl","leftfoot","anklel"],
 15:["thighr","rightthigh","rightupleg","upperlegr","rightupperleg"],
 16:["calfr","shinr","rightleg","rightlowerleg","lowerlegr"],
 17:["footr","rightfoot","ankler"],
 25:["claviclel","shoulderl","leftshoulder","leftclavicle"],
 26:["clavicler","shoulderr","rightshoulder","rightclavicle"],
 27:["toel","toesl","toebasel","lefttoe","lefttoebase","balll"],
 28:["toer","toesr","toebaser","righttoe","righttoebase","ballr"]
}
static func clean(s:String)->String:
 var n=s.to_lower().replace("mixamorig","").replace("armature","").replace("bip001","")
 var out=""
 for c in n:
  if c in "abcdefghijklmnopqrstuvwxyz0123456789": out+=c
 return out

static func find_bone(sk:Skeleton3D,names:Array)->int:
 for a in names:
  for i in range(sk.get_bone_count()):
   if clean(sk.get_bone_name(i))==a: return i
 for a in names:
  for i in range(sk.get_bone_count()):
   if String(a).length()>4 and clean(sk.get_bone_name(i)).ends_with(a): return i
 return -1

static func map_bones(sk:Skeleton3D)->Dictionary:
 var m={}
 for id in aliases:
  var b=find_bone(sk,aliases[id])
  if b>=0 and not b in m.values(): m[id]=b
 return m

static func complete(m:Dictionary)->bool:
 for i in [1,2,3,5,6,7,8,9,10,11,12,13,14,15,16,17]:
  if not m.has(i): return false
 return true

static func gather(n:Node,skeletons:Array,players:Array):
 if n is Skeleton3D: skeletons.append(n)
 if n is AnimationPlayer: players.append(n)
 if n is Camera3D: n.current=false
 if n is Light3D: n.hide()
 for c in n.get_children(): gather(c,skeletons,players)

# Build an anatomical frame from the rest rig, independent of Blender's
# export axes. Toes establish forward and the hip line establishes lateral.
static func anatomy(sk:Skeleton3D,m:Dictionary)->Basis:
 var x=sk.get_bone_global_rest(int(m[6])).origin-sk.get_bone_global_rest(int(m[9])).origin
 var up=sk.get_bone_global_rest(int(m[5])).origin-sk.get_bone_global_rest(int(m[1])).origin
 up=up.normalized()
 x=(x-up*x.dot(up)).normalized()
 if x.length_squared()<.001 or up.length_squared()<.001: return Basis.IDENTITY
 var z=x.cross(up).normalized()
 # A right-handed anatomical frame with local +Z toward the model's front.
 if m.has(27) and m.has(28):
  var f=sk.get_bone_global_rest(int(m[27])).origin-sk.get_bone_global_rest(int(m[14])).origin
  f+=sk.get_bone_global_rest(int(m[28])).origin-sk.get_bone_global_rest(int(m[17])).origin
  if f.dot(z)<0.0:
   x=-x
   z=-z
 return Basis(x,up,z).orthonormalized()

static func align_sides(sk:Skeleton3D,m:Dictionary,b:Basis):
 if (b.inverse()*sk.get_bone_global_rest(int(m[9])).origin).x<(b.inverse()*sk.get_bone_global_rest(int(m[6])).origin).x:
  for pair in [[6,9],[7,10],[8,11],[12,15],[13,16],[14,17],[25,26],[27,28]]:
   if m.has(pair[0]) and m.has(pair[1]):
    var tmp=m[pair[0]]
    m[pair[0]]=m[pair[1]]
    m[pair[1]]=tmp

static func import_glb(bytes:PackedByteArray)->bool:
 if bytes.size()<20 or bytes.size()>48*1024*1024 or bytes.decode_u32(0)!=0x46546c67: return false
 var doc=GLTFDocument.new()
 var state=GLTFState.new()
 if doc.append_from_buffer(bytes,"",state)!=OK: return false
 var n=doc.generate_scene(state)
 if not n is Node3D:
  if is_instance_valid(n): n.free()
  return false
 var skeletons=[]
 var players=[]
 gather(n,skeletons,players)
 var sk:Skeleton3D
 var m={}
 for candidate in skeletons:
  var mapped=map_bones(candidate)
  if mapped.size()>m.size():
   sk=candidate
   m=mapped
 if not is_instance_valid(sk) or not complete(m) or players.is_empty():
  n.free()
  return false
 var player:AnimationPlayer=players[0]
 for candidate in players:
  if candidate.get_animation_list().size()>player.get_animation_list().size(): player=candidate
 if player.get_animation_list().is_empty():
  n.free()
  return false
 n.hide()
 host_ref.add_child(n)
 n.name="SOL_AnimationSource_"+str(banks.size())
 player.stop()
 sk.reset_bone_poses()
 sk.force_update_all_bone_transforms()
 var basis=anatomy(sk,m)
 var hand_l=PREC.hand_info839(n,sk,int(m[8]),int(m[7]))
 var hand_r=PREC.hand_info839(n,sk,int(m[11]),int(m[10]))
 var bank={"node":n,"sk":sk,"player":player,"map":m,"basis":basis,"hands":{8:hand_l.frame,11:hand_r.frame}}
 banks.append(bank)
 for name in player.get_animation_list():
  var key=clean(str(name))
  if not key.ends_with("rm"): catalog[key]={"bank":bank,"name":name}
 print("SOL CC0 motion library loaded: ",player.get_animation_list())
 return true

static func import_file(path:String,zipped:bool)->bool:
 if not zipped: return import_glb(FileAccess.get_file_as_bytes(path))
 var zip=ZIPReader.new()
 if zip.open(path)!=OK: return false
 var ok=false
 for f in zip.get_files():
  if f.to_lower().ends_with("ual2_standard.glb") and not f.contains("__MACOSX"):
   ok=import_glb(zip.read_file(f))
   break
 zip.close()
 return ok

static func load_pack(url:String,path:String,hash:String,zipped:bool):
 if FileAccess.file_exists(path) and FileAccess.get_sha256(path)==hash:
  if import_file(path,zipped): return
 var req=HTTPRequest.new()
 req.timeout=90.0
 req.body_size_limit=48*1024*1024
 host_ref.add_child(req)
 req.request_completed.connect(func(result:int,status:int,_headers:PackedStringArray,body:PackedByteArray):
  if result==HTTPRequest.RESULT_SUCCESS and status==200:
   var f=FileAccess.open(path,FileAccess.WRITE)
   if f!=null:
    f.store_buffer(body)
    f.close()
    if FileAccess.get_sha256(path)==hash:
     if not import_file(path,zipped): push_warning("SOL animation asset import failed: "+path)
    else:
     DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
     push_warning("SOL animation asset hash mismatch: "+path)
  else: push_warning("SOL animation download failed; legacy motion retained: "+path)
  req.queue_free()
 )
 if req.request(url)!=OK: req.queue_free()

static func start(host:Node):
 if started: return
 started=true
 host_ref=host
 load_pack(URL1,CACHE1,HASH1,false)
 load_pack(URL2,CACHE2,HASH2,true)

# Prefer specific sword clips, never accidentally use recovery clips as attacks.
static func clip(names:Array,contains:Array=[])->Dictionary:
 for n in names:
  if catalog.has(clean(n)): return catalog[clean(n)]
 for n in names:
  for k in catalog:
   if k.ends_with(clean(n)): return catalog[k]
 for n in contains:
  for k in catalog:
   if k.contains(clean(n)) and not k.contains("rec") and not k.contains("recover") and not k.contains("combo"): return catalog[k]
 return {}

# Standard UAL2 uses Regular A/B/C on some releases and Light A/B/C
# on others. Keep both exact aliases and prefer the authored recoveries.
static func regular843(letter:String)->Dictionary:
 return clip(["Sword_Regular_"+letter,"Sword_Light_"+letter,"Sword_Slash_"+letter,"Sword_Attack"],["swordregular"+letter,"swordlight"+letter])

static func recovery843(entry:Dictionary)->Dictionary:
 if entry.is_empty(): return {}
 var n=str(entry.name)
 var parts=n.split("/")
 var short_name=parts[-1]
 var candidates=[n+"_Rec",n+"_Recovery",short_name+"_Rec",short_name+"_Recovery"]
 if short_name.contains("Regular"): candidates.append(short_name.replace("Regular","Light")+"_Rec")
 if short_name.contains("Light"):
  candidates.append(short_name.replace("Light","Regular")+"_Rec")
  candidates.append(short_name.replace("Sword_Light","SwordLight")+"_Rec")
 return clip(candidates)

static func select(kind:int,variant:int,reverse:bool,moving:float)->Dictionary:
 if kind==0:
  var letter="B" if reverse else "A"
  var e=clip(["Sword_Heavy_"+letter,"Sword_Regular_"+letter,"Sword_Light_"+letter])
  return regular843(letter) if e.is_empty() else e
 if kind==1: return clip(["Sword_Block","Sword_Blocking","Block_Sword"],["swordblock"])
 if kind==2: return clip(["Sword_Dash","Sword_Dash_Slash","Sword_Regular_C","Sword_Light_C","Sword_Attack"],["sworddash"])
 if kind==3: return clip(["Sword_Heavy_C","Sword_Heavy_D","Sword_Heavy_Combo","Sword_Regular_C","Sword_Light_C","Sword_Attack"])
 if kind==4: return clip(["Sword_Idle","Sword_Idle_Loop"])
 if kind==5: return regular843(["A","B","C"][posmod(variant,3)])
 if moving>.06: return clip(["Sword_Run_Loop","Sword_Run","Jog_Fwd_Loop","Run_Forward_Loop","Run_Loop","Sprint_Loop"],["jogfwd","runforward","runloop"])
 return clip(["Sword_Idle","Sword_Idle_Loop","Idle_Loop","Idle"])

static func sample(entry:Dictionary,p:float)->Dictionary:
 if entry.is_empty(): return {}
 var bank:Dictionary=entry.bank
 var sk:Skeleton3D=bank.sk
 var player:AnimationPlayer=bank.player
 var name:StringName=entry.name
 var anim=player.get_animation(name)
 if anim==null: return {}
 sk.reset_bone_poses()
 player.play(name)
 player.advance(0.0)
 player.seek(clampf(p,0.0,.9999)*anim.length,true)
 player.pause()
 sk.force_update_all_bone_transforms()
 var rest={}
 var poses={}
 var pts={}
 var positions={}
 var b:Basis=bank.basis
 for key in bank.map:
  var i:int=bank.map[key]
  var r=sk.get_bone_global_rest(i)
  var q=sk.get_bone_global_pose(i)
  rest[key]=b.inverse()*r.basis.orthonormalized()
  poses[key]=b.inverse()*q.basis.orthonormalized()
  pts[key]=b.inverse()*r.origin
  positions[key]=b.inverse()*q.origin
 var hip:int=bank.map[1]
 var delta=b.inverse()*(sk.get_bone_global_pose(hip).origin-sk.get_bone_global_rest(hip).origin)
 var extent:Vector3=pts[5]-pts[1]
 var size=maxf(.001,extent.length())
 return {"rest":rest,"poses":poses,"pts":pts,"positions":positions,"delta":delta/size,"length":anim.length,"hands":bank.hands}

static func target_map(m:Dictionary)->Dictionary:
 var sk:Skeleton3D=m.mesh_skeleton837
 var extra=map_bones(sk)
 if complete(extra): return extra
 return {}

static func blend_src843(a:Dictionary,b:Dictionary,w:float,upper_only:bool=false):
 if a.is_empty() or b.is_empty(): return
 for id in a.poses:
  if not b.poses.has(id): continue
  if upper_only and not id in [2,3,29,4,5,6,7,8,9,10,11,25,26]: continue
  var qa:Quaternion=a.poses[id].get_rotation_quaternion()
  var qb:Quaternion=b.poses[id].get_rotation_quaternion()
  a.poses[id]=Basis(qa.slerp(qb,w))
 if not upper_only:
  a.delta=a.delta.lerp(b.delta,w)

static func locomotion843(clock:float,move:float)->Dictionary:
 var idle=select(-1,0,false,0.0)
 var jog=select(-1,0,false,1.0)
 var ia=sample(idle,fposmod(clock*.58,1.0))
 if jog.is_empty() or move<.015: return ia
 var animation:Animation=jog.bank.player.get_animation(jog.name)
 var run=sample(jog,fposmod(clock*1.16/maxf(.1,animation.length),1.0))
 if run.is_empty(): return ia
 # Preserve the jog's chest rotation, feet and relaxed off-hand.
 # Keep the weapon arm in a compact carry instead of pumping the blade.
 if not ia.is_empty():
  for id in [9,10,11,26]:
   if run.poses.has(id) and ia.poses.has(id):
    var carry:Basis=run.poses[3]*ia.poses[3].inverse()*ia.poses[id]
    run.poses[id]=Basis(run.poses[id].get_rotation_quaternion().slerp(carry.get_rotation_quaternion(),.82))
  blend_src843(run,ia,1.0-move)
 return run

# Calibrate fixed edge orientation from the original sword swing.
static func socket_sign843()->float:
 var entry=regular843("A")
 if entry.is_empty(): return 1.0
 var score=0.0
 for p in [.32,.43,.54,.65]:
  var a=sample(entry,p-.018)
  var b=sample(entry,p+.018)
  if a.is_empty() or b.is_empty(): continue
  var af:Basis=a.poses[11]*a.hands[11]
  var bf:Basis=b.poses[11]*b.hands[11]
  var torso:Vector3=a.pts[5]-a.pts[1]
  var length=torso.length()*.92
  var pa:Vector3=a.positions[11]+af.x*length
  var pb:Vector3=b.positions[11]+bf.x*length
  var vel=pb-pa
  var slide=vel-af.x*vel.dot(af.x)
  if slide.length_squared()>.000001: score+=(-af.z).dot(slide.normalized())*slide.length()
 return -1.0 if score<0.0 else 1.0

static func drive(m:Dictionary,weapon:Node3D,dt:float)->bool:
 if banks.is_empty(): return false
 var info:Dictionary=m.get("motion839",{})
 var kind=int(info.get("kind",-1))
 var moving=clampf(float(info.get("move",0.0)),0.0,1.0)
 if bool(info.get("dead",false)):
  m.erase("clip842")
  return false
 var p=clampf(float(info.get("p",0.0)),0.0,1.0)
 var variant=int(info.get("variant",0))
 var reverse=bool(info.get("reverse",false))
 var sk:Skeleton3D=m.mesh_skeleton837
 var body:Node3D=m.body
 var holder:Node3D=m.mesh837
 var base:Transform3D=m.mesh_base837
 var state:Dictionary=m.get("clip842",{})
 var mp:Dictionary=state.get("map",{})
 if mp.is_empty():
  mp=target_map(m)
  state.map=mp
 if not complete(mp): return false
 if not state.has("hand_right"):
  state.hand_right=PREC.hand_info839(body,sk,int(mp[11]),int(mp[10]))
  state.hand_left=PREC.hand_info839(body,sk,int(mp[8]),int(mp[7]))
  var left_rest=PREC.rest_point839(body,sk,int(mp[12]))
  var right_rest=PREC.rest_point839(body,sk,int(mp[15]))
  state.sheath_side=signf(left_rest.x-right_rest.x)
  state.edge_sign=socket_sign843()
 var clock=float(state.get("clock",0.0))+dt
 state.clock=clock
 var entry=select(kind,variant,reverse,moving)
 if entry.is_empty(): return false
 var old_kind=int(state.get("kind",-99))
 var old_p=float(state.get("game_p",-1.0))
 var old_name=str(state.get("action_name",""))
 var action_name=str(entry.name) if kind>=0 else "locomotion"
 var changed=kind!=old_kind or action_name!=old_name or (kind>=0 and p<old_p-.12)
 var rec:Dictionary=state.get("recovery",{})
 if kind>=0:
  rec={}
 elif old_kind in [0,1,2,3,5] and state.has("last_attack"):
  var prev:Dictionary=state.last_attack
  var recovery=recovery843(prev)
  rec={"entry":recovery,"t":0.0,"start":0.0,"duration":.16} if not recovery.is_empty() else {"entry":prev,"t":0.0,"start":float(state.get("last_phase",.82)),"duration":.16}
  var ra:Animation=rec.entry.bank.player.get_animation(rec.entry.name)
  rec.duration=clampf(ra.length*(1.0-float(rec.start))*.90,.16,.32)
 var src:Dictionary={}
 var mode=action_name
 if kind<0:
  src=locomotion843(clock,moving)
  if not rec.is_empty():
   rec.t=float(rec.t)+dt
   var progress=clampf(float(rec.t)/float(rec.duration),0.0,1.0)
   var tail=sample(rec.entry,lerpf(float(rec.start),.999,progress))
   if not tail.is_empty() and progress<1.0:
    # Finish the cut while running can already resume. No pose reset and
    # no movement lock; the legs blend to locomotion immediately.
    var w=1.0-smoothstep(.38,1.0,progress)
    if moving>.08: blend_src843(src,tail,w,true)
    else: blend_src843(src,tail,w)
    mode="recovery:"+str(rec.entry.name)
   else: rec={}
 else:
  var phase=p
  if kind==4:
   phase=.14+.10*sin(clock*2.0)
  elif kind in [0,2,3,5]:
   var recovery=recovery843(entry)
   var end=.96 if not recovery.is_empty() else .83
   # A rapid, light attack with a real anticipation and completion;
   # don't discard the motion after hitting or restart from a T pose.
   phase=lerpf(.06,end,p*p*(2.0-p))
  src=sample(entry,phase)
  if kind!=4:
   state.last_attack=entry
   state.last_phase=phase
 state.recovery=rec
 state.kind=kind
 state.game_p=p
 state.action_name=action_name
 if src.is_empty(): return false
 # Build desired global frames top-down, then filter local joint rotations.
 # This prevents parent and child from fighting during transitions.
 if changed:
  state.transition_time=0.0
  if kind>=0: print("SOL Akane action: ",entry.name," / recovery ",not recovery843(entry).is_empty())
 state.transition_time=float(state.get("transition_time",0.0))+dt
 var conv=anatomy(sk,mp)
 var chain={6:7,7:8,9:10,10:11,12:13,13:14,15:16,16:17}
 if mp.has(27) and src.pts.has(27): chain[14]=27
 if mp.has(28) and src.pts.has(28): chain[17]=28
 var corr={}
 for i in chain:
  var j:int=chain[i]
  if not src.pts.has(i) or not src.pts.has(j): continue
  var from_dir=conv.inverse()*(sk.get_bone_global_rest(int(mp[j])).origin-sk.get_bone_global_rest(int(mp[i])).origin)
  var to:Vector3=src.pts[j]-src.pts[i]
  if from_dir.length_squared()>.000001 and to.length_squared()>.000001: corr[i]=Basis(Quaternion(from_dir.normalized(),to.normalized()))
 var size=PREC.rest_point839(body,sk,int(mp[5])).distance_to(PREC.rest_point839(body,sk,int(mp[1])))
 var delta:Vector3=src.delta*size
 var shift=Vector3(clampf(delta.x,-.075,.075),clampf(delta.y,-.13,.09),clampf(delta.z,-.095,.095))
 var last_shift:Vector3=state.get("shift",Vector3.ZERO)
 shift=last_shift.lerp(shift,1.0-exp(-dt*18.0))
 state.shift=shift
 holder.transform=Transform3D(base.basis,base.origin+shift)
 var desired={}
 var order=mp.keys()
 order.sort_custom(func(a,b): return PREC.depth839(sk,int(mp[a]))<PREC.depth839(sk,int(mp[b])))
 for key in order:
  var i:int=key
  var j:int=mp[key]
  if not src.poses.has(i): continue
  var delta_b:Basis=src.poses[i]*src.rest[i].inverse()
  var correction:Basis=corr.get(i,Basis.IDENTITY)
  var target=conv*delta_b*correction*conv.inverse()*sk.get_bone_global_rest(j).basis.orthonormalized()
  if i in [8,11] and src.hands.has(i):
   var hand_data:Dictionary=state.hand_right if i==11 else state.hand_left
   var palm_axes:Basis=hand_data.frame
   var source_axes:Basis=src.hands[i]
   target=conv*src.poses[i]*source_axes*palm_axes.inverse()
  desired[j]=target.orthonormalized()
 var global_targets={}
 var old_local:Dictionary=state.get("local_filtered845",{})
 var next_local={}
 var indices=range(sk.get_bone_count())
 indices.sort_custom(func(a,b): return PREC.depth839(sk,a)<PREC.depth839(sk,b))
 for j in indices:
  var parent=sk.get_bone_parent(j)
  var parent_target:Basis=global_targets.get(parent,Basis.IDENTITY)
  var rest=sk.get_bone_rest(j).basis.orthonormalized()
  var local=rest.get_rotation_quaternion()
  if desired.has(j):
   local=(parent_target.inverse()*desired[j]).orthonormalized().get_rotation_quaternion()
   # Rate limits are independent of the source frame rate.
   var previous:Quaternion=old_local.get(j,sk.get_bone_pose_rotation(j).normalized())
   var n=clean(sk.get_bone_name(j))
   var limit=deg_to_rad(900.0)
   if n.contains("neck") or n=="head": limit=deg_to_rad(260.0)
   elif n.contains("spine") or n.contains("hips"): limit=deg_to_rad(400.0)
   elif n.contains("shoulder") or n.contains("clavicle"): limit=deg_to_rad(500.0)
   elif n.contains("hand"): limit=deg_to_rad(1000.0)
   elif n.contains("leg") or n.contains("foot"): limit=deg_to_rad(700.0)
   var angle=2.0*acos(clampf(absf(previous.dot(local)),0.0,1.0))
   var factor=minf(1.0-exp(-dt*(31.0 if kind>=0 else 20.0)),limit*dt/maxf(.00001,angle))
   var filtered=previous.slerp(local,factor).normalized()
   sk.set_bone_pose_rotation(j,filtered)
   next_local[j]=filtered
  global_targets[j]=desired.get(j,parent_target*Basis(local))
 state.local_filtered845=next_local
 sk.force_update_all_bone_transforms()
 state.name=mode
 m.clip842=state
 # Persistent right-hand socket, anatomically aligned using the finger
 # roots. Blade points toward the index, grip lies across the palm.
 var right:Dictionary=state.hand_right
 var hand=sk.get_bone_global_pose(int(mp[11]))
 var frame=PREC.world_basis839(body,sk)*hand.basis.orthonormalized()*right.frame
 var z=frame.x.normalized()
 var x=frame.z.normalized()*float(state.edge_sign)
 var y=z.cross(x).normalized()
 var blade=Basis(x,y,z).orthonormalized()
 var size_weapon=clampf(float(right.length)/.085,.57,.76)
 m.clip_sheath_side842=float(state.sheath_side)
 m.weapon_scale841=size_weapon
 var palm=PREC.body_point839(body,sk,int(mp[11]))+frame.y.normalized()*float(right.length)
 # Only the wrist can roll the sword; avoid independently rotating the
 # visible weapon. A fixed local socket makes it impossible to detach.
 var cut=p>.12 and p<.85 and kind in [0,2,3,5]
 var tip=palm+blade.z*(1.16*size_weapon)
 var roll=float(state.get("edge_roll",0.0))
 if cut and not changed and state.has("tip"):
  var previous_tip:Vector3=state.tip
  var velocity=(tip-previous_tip)/maxf(.001,dt)
  var lateral=velocity-blade.z*velocity.dot(blade.z)
  if lateral.length()>.25 and lateral.length()<35.0:
   var error=blade.x.signed_angle_to(-lateral.normalized(),blade.z)
   roll=move_toward(roll,clampf(error,-1.15,1.15),dt*9.0)
 else: roll=move_toward(roll,0.0,dt*5.0)
 state.tip=tip
 state.edge_roll=roll
 var axis=PREC.world_basis839(body,sk).inverse()*blade.z
 PREC.set_global_basis839(sk,int(mp[11]),Basis(Quaternion(axis,roll))*hand.basis.orthonormalized())
 hand=sk.get_bone_global_pose(int(mp[11]))
 frame=PREC.world_basis839(body,sk)*hand.basis.orthonormalized()*right.frame
 z=frame.x.normalized()
 x=frame.z.normalized()*float(state.edge_sign)
 blade=Basis(x,z.cross(x).normalized(),z).orthonormalized()
 palm=PREC.body_point839(body,sk,int(mp[11]))+frame.y.normalized()*float(right.length)
 weapon.transform=Transform3D(blade.scaled(Vector3.ONE*size_weapon),palm+blade.z*(.09*size_weapon))
 # The fingers keep the weapon securely held even in recovery; the
 # non-sword hand stays relaxed unless a defensive pose requires it.
 PREC.grip839(sk,right,.83+.12*sin(PI*p) if kind>=0 else .83)
 PREC.grip839(sk,state.hand_left,.60 if kind==1 or kind==3 or kind==4 else .28)
 PREC.secondary840(m,sk,kind,p,moving,dt)
 sk.force_update_all_bone_transforms()
 return true
