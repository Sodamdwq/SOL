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
 3:["chest","upperchest","spine02","spine2","spine03","spine3"],
 4:["neck","neck01","neck1"],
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
 var bank={"node":n,"sk":sk,"player":player,"map":m,"basis":basis}
 banks.append(bank)
 for name in player.get_animation_list():
  catalog[clean(str(name))]={"bank":bank,"name":name}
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

static func select(kind:int,variant:int,reverse:bool,moving:float)->Dictionary:
 if kind==0:
  if reverse: return clip(["Sword_Heavy_B","Sword_Light_B","Sword_Attack"],["swordheavyb","swordlightb","swordattack"])
  return clip(["Sword_Heavy_A","Sword_Light_A","Sword_Attack"],["swordheavya","swordlighta","swordattack"])
 if kind==1: return clip(["Sword_Block","Sword_Blocking","Block_Sword","Sword_Idle"],["swordblock","blocksword"])
 if kind==2: return clip(["Sword_Dash","Sword_Dash_Slash","Sword_Heavy_C","Sword_Attack"],["sworddash","swordheavyc","swordattack"])
 if kind==3: return clip(["Sword_Heavy_C","Sword_Heavy_D","Sword_Heavy_Combo","Sword_Attack"],["swordheavyc","swordheavyd","swordattack"])
 if kind==4: return clip(["Sword_Idle","Sword_Idle_Loop"],["swordidle"])
 if kind==5:
  var letter=["A","B","C"][posmod(variant,3)]
  return clip(["Sword_Light_"+letter,"Sword_Slash_"+letter,"Sword_Attack"],["swordlight"+letter,"swordslash"+letter,"swordattack"])
 if moving>.10: return clip(["Sword_Run_Loop","Sword_Run","Run_Forward_Loop","Run_Loop","Jog_Fwd_Loop","Sprint_Loop","Sprint"],["runforward","runloop","jogfwd","sprintloop"])
 return clip(["Sword_Idle","Sword_Idle_Loop","Idle_Loop","Idle"],["swordidle","idleloop"])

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
 var b:Basis=bank.basis
 for key in bank.map:
  var i:int=bank.map[key]
  var r=sk.get_bone_global_rest(i)
  var q=sk.get_bone_global_pose(i)
  rest[key]=b.inverse()*r.basis.orthonormalized()
  poses[key]=b.inverse()*q.basis.orthonormalized()
  pts[key]=b.inverse()*r.origin
 var hip:int=bank.map[1]
 var delta=b.inverse()*(sk.get_bone_global_pose(hip).origin-sk.get_bone_global_rest(hip).origin)
 var extent:Vector3=pts[5]-pts[1]
 var size=maxf(.001,extent.length())
 return {"rest":rest,"poses":poses,"pts":pts,"delta":delta/size,"length":anim.length}

static func target_map(m:Dictionary)->Dictionary:
 var sk:Skeleton3D=m.mesh_skeleton837
 var extra=map_bones(sk)
 if complete(extra): return extra
 return {}

static func drive(m:Dictionary,weapon:Node3D,dt:float)->bool:
 if banks.is_empty(): return false
 var info:Dictionary=m.get("motion839",{})
 var kind=int(info.get("kind",-1))
 var moving=float(info.get("move",0.0))
 var dead=bool(info.get("dead",false))
 if dead:
  m.erase("clip842")
  return false
 var p=float(info.get("p",0.0))
 var variant=int(info.get("variant",0))
 var reverse=bool(info.get("reverse",false))
 var entry=select(kind,variant,reverse,moving)
 if entry.is_empty(): entry=clip(["Sword_Idle","Sword_Idle_Loop","Idle_Loop","Idle"],["swordidle","idleloop"])
 if entry.is_empty(): return false
 var state:Dictionary=m.get("clip842",{})
 var sk:Skeleton3D=m.mesh_skeleton837
 var body:Node3D=m.body
 var holder:Node3D=m.mesh837
 var base:Transform3D=m.mesh_base837
 var clock=float(state.get("clock",0.0))+dt
 state.clock=clock
 var previous_kind=int(state.get("kind",-1))
 var rec:Dictionary=state.get("recovery",{})
 if kind>=0:
  rec={}
  if kind!=4:
   state.last_attack=entry
   state.last_phase=p
 elif previous_kind in [0,1,2,3,5] and state.has("last_attack"):
  var prev:Dictionary=state.last_attack
  var recovery=clip([str(prev.name)+"_Rec",str(prev.name)+"_Recovery"])
  if not recovery.is_empty():
   rec={"entry":recovery,"t":0.0,"start":0.0}
  else:
   rec={"entry":prev,"t":0.0,"start":.76}
 state.kind=kind
 if kind<0 or kind==4:
  var anim:Animation=entry.bank.player.get_animation(entry.name)
  p=fposmod(clock/maxf(.10,anim.length),1.0)
  if kind==4: p=.25
 elif kind in [0,2,3,5]:
  # Attack window uses the main action, and a separate visual recovery
  # continues after gameplay lock expires without blocking new commands.
  p=lerpf(.08,.76,clampf(p,0.0,1.0))
 if not rec.is_empty() and kind<0 and moving<.10:
  rec.t=float(rec.t)+dt
  var a:Animation=rec.entry.bank.player.get_animation(rec.entry.name)
  var duration=clampf(a.length*(1.0-float(rec.start)),.10,.24)
  if float(rec.t)<duration:
   entry=rec.entry
   p=lerpf(float(rec.start),.999,float(rec.t)/duration)
  else: rec={}
 elif moving>=.10: rec={}
 state.recovery=rec
 var src=sample(entry,p)
 if src.is_empty(): return false
 if kind<0 and moving>.10:
  # Use actual run legs and a sword-ready upper body. Preserve the running
  # chest movement but express the guard arms relative to that chest.
  var idle=clip(["Sword_Idle","Sword_Idle_Loop"],["swordidle"])
  var guard=sample(idle,fposmod(clock*.55,1.0))
  if not guard.is_empty():
   for id in [6,7,8,9,10,11,25,26]:
    if guard.poses.has(id) and src.poses.has(id):
     src.poses[id]=src.poses[3]*guard.poses[3].inverse()*guard.poses[id]
 var mp:Dictionary=state.get("map",{})
 if mp.is_empty():
  mp=target_map(m)
  state.map=mp
 if not complete(mp): return false
 var conv:Basis=m.mesh_convert837
 var chain={6:7,7:8,9:10,10:11,12:13,13:14,15:16,16:17}
 var corr={}
 for i in chain:
  var j:int=chain[i]
  if not src.pts.has(i) or not src.pts.has(j): continue
  var from_dir=conv*(sk.get_bone_global_rest(int(mp[j])).origin-sk.get_bone_global_rest(int(mp[i])).origin)
  var to:Vector3=src.pts[j]-src.pts[i]
  if from_dir.length_squared()>.000001 and to.length_squared()>.000001: corr[i]=Basis(Quaternion(from_dir.normalized(),to.normalized()))
 for pair in [[8,7],[11,10],[14,13],[17,16]]:
  if corr.has(pair[1]): corr[pair[0]]=corr[pair[1]]
 # Never move the gameplay root: retain only small body-weight shifts.
 var size=PREC.rest_point839(body,sk,int(mp[5])).distance_to(PREC.rest_point839(body,sk,int(mp[1])))
 var delta:Vector3=src.delta*size
 var shift=Vector3(clampf(delta.x,-.12,.12),clampf(delta.y,-.23,.15),clampf(delta.z,-.14,.14))
 var last_shift:Vector3=state.get("shift",Vector3.ZERO)
 shift=last_shift.lerp(shift,1.0-exp(-dt*20.0))
 state.shift=shift
 holder.transform=Transform3D(base.basis,base.origin+shift)
 var order=mp.keys()
 order.sort_custom(func(a,b): return PREC.depth839(sk,int(mp[a]))<PREC.depth839(sk,int(mp[b])))
 var previous:Dictionary=state.get("rotations",{})
 var current={}
 var amount=1.0-exp(-dt*25.0)
 for key in order:
  var i:int=key
  var j:int=mp[key]
  if not src.poses.has(i): continue
  var delta_b:Basis=src.poses[i]*src.rest[i].inverse()
  var correction:Basis=corr.get(i,Basis.IDENTITY)
  var target=conv.inverse()*delta_b*correction*conv*sk.get_bone_global_rest(j).basis.orthonormalized()
  var q=target.orthonormalized().get_rotation_quaternion()
  if previous.has(i):
   var old:Quaternion=previous[i]
   q=old.slerp(q,amount)
  current[i]=q
  PREC.set_global_basis839(sk,j,Basis(q))
 state.rotations=current
 state.name=entry.name
 m.clip842=state
 # The weapon is a rigid prop fixed to the retargeted hand, not a separate
 # independently animated object. The clip's wrist now owns the swing.
 var ik:Dictionary=m.ik839
 if not state.has("hand_right"):
  state.hand_right=PREC.hand_info839(body,sk,int(mp[11]),int(mp[10]))
  state.hand_left=PREC.hand_info839(body,sk,int(mp[8]),int(mp[7]))
 var right:Dictionary=state.hand_right
 var hand=sk.get_bone_global_pose(int(mp[11]))
 var frame=PREC.world_basis839(body,sk)*hand.basis.orthonormalized()*right.frame
 var z=frame.x.normalized()
 var x=frame.z.normalized()
 var y=z.cross(x).normalized()
 var blade=Basis(x,y,z).orthonormalized()
 var size_weapon=clampf(float(right.length)/.085,.57,.76)
 m.clip_sheath_side842=-signf(PREC.body_point839(body,sk,int(mp[9])).x-PREC.body_point839(body,sk,int(mp[6])).x)
 m.weapon_scale841=size_weapon
 var palm=PREC.body_point839(body,sk,int(mp[11]))+frame.y.normalized()*float(right.length)
 weapon.transform=Transform3D(blade.scaled(Vector3.ONE*size_weapon),palm+blade.z*(.09*size_weapon))
 PREC.grip839(sk,right,.89)
 PREC.grip839(sk,state.hand_left,.48 if kind>=0 else .26)
 PREC.secondary840(m,sk,kind,p,moving,dt)
 sk.force_update_all_bone_transforms()
 return true
