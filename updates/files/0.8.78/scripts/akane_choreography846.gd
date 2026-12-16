extends RefCounted
# Akane FK playback with final anatomical arm constraints on the real skeleton.
const P=preload("res://scripts/akane_precision839.gd")
const DATA_PATH="res://assets/akane_fk883.json"
const LABELS=["akane_cut_down","akane_cut_up","akane_cut_cross","akane_q","akane_q_reverse","akane_guard","akane_dash","akane_dash_reverse","akane_whirl","akane_focus"]
static var library870:Dictionary={}

static func cleanup846():
 for path in ["user://sol_ual1_cc0.glb","user://sol_ual2_cc0.zip"]:
  if FileAccess.file_exists(path): DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

static func read_library870()->Dictionary:
 if not library870.is_empty(): return library870
 if not FileAccess.file_exists(DATA_PATH):
  push_error("SOL FK animation asset missing: "+DATA_PATH)
  return {}
 var parsed=JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
 if not parsed is Dictionary: return {}
 var raw:Dictionary=parsed
 if int(raw.get("version",0))!=3: return {}
 var names:Array=raw.get("bones",[])
 var clips:Dictionary=raw.get("clips",{})
 if names.size()!=22: return {}
 for key in ["idle","walk","run","death","0","1","2","3","4","5","6","7","8","9","return0","return1","return2","return3","return4","return5","return6","return7","return8","return9"]:
  if not clips.has(key) or clips[key].is_empty(): return {}
  for row in clips[key]:
   if row.size()!=94: return {}
 library870=raw
 return library870

static func initialize(m:Dictionary)->Dictionary:
 var lib=read_library870()
 if lib.is_empty(): return {}
 var sk:Skeleton3D=m.mesh_skeleton837
 var body:Node3D=m.body
 var holder:Node3D=m.mesh837
 holder.transform=m.mesh_base837
 sk.reset_bone_poses()
 sk.force_update_all_bone_transforms()
 var ids=[]
 for n in lib.bones:
  var idx=sk.find_bone(str(n))
  if idx<0: return {}
  ids.append(idx)
 var names={1:"Hips",2:"Spine",29:"Spine1",3:"Spine2",4:"Neck",5:"Head",25:"LeftShoulder",6:"LeftArm",7:"LeftForeArm",8:"LeftHand",26:"RightShoulder",9:"RightArm",10:"RightForeArm",11:"RightHand",12:"LeftUpLeg",13:"LeftLeg",14:"LeftFoot",27:"LeftToeBase",15:"RightUpLeg",16:"RightLeg",17:"RightFoot",28:"RightToeBase"}
 var mp={}
 for key in names: mp[key]=sk.find_bone(names[key])
 var right=P.hand_info839(body,sk,int(mp[11]),int(mp[10]))
 var left=P.hand_info839(body,sk,int(mp[8]),int(mp[7]))
 var pivot=P.rest_point839(body,sk,int(mp[1]))
 var side=signf(P.rest_point839(body,sk,int(mp[9])).x-P.rest_point839(body,sk,int(mp[6])).x)
 var state={"map":mp,"ids870":ids,"hand_right":right,"hand_left":left,"pivot870":pivot,"side":side,"action":-1,"kind":-1,"phase":1.0,"game_p":0.0,"move":0.0,"gait870":0.0,"death870":0.0,"last_root870":body.global_position,"recovery870":0.0,"motion_revision":"0.8.78: measured forward lean during stroke","name":"akane_guard_idle","grip_front853":-.045,"grip_rear853":-.235}
 # Calibrate the reference headings from the actual idle pose, including
 # the imported mesh transform. These are independent of attack yaw.
 var idle=sample870("idle",0.0)
 var idle_orient=Basis(idle.holder)
 var base:Transform3D=m.mesh_base837
 holder.transform=Transform3D(idle_orient*base.basis,pivot+idle_orient*(base.origin-pivot)+Vector3(0.0,float(idle.height)-pivot.y,0.0))
 for i in range(ids.size()): sk.set_bone_pose_rotation(int(ids[i]),idle.q[i])
 sk.force_update_all_bone_transforms()
 # Rest toes identify the physical front of this imported model.
 var toe_dir=(P.rest_point839(body,sk,int(mp[27]))-P.rest_point839(body,sk,int(mp[14])))+(P.rest_point839(body,sk,int(mp[28]))-P.rest_point839(body,sk,int(mp[17])))
 toe_dir.y=0.0
 state.model_front878=P.normalized839(toe_dir,Vector3.BACK)
 state.idle_hips877=heading877(body,sk,int(mp[12]),int(mp[15]))
 state.idle_chest877=heading877(body,sk,int(mp[6]),int(mp[9]))
 var l=P.normalized839(sk.get_bone_global_pose(int(mp[6])).origin-sk.get_bone_global_pose(int(mp[9])).origin,Vector3.RIGHT)
 var u=P.normalized839(sk.get_bone_global_pose(int(mp[3])).origin-sk.get_bone_global_pose(int(mp[1])).origin,Vector3.UP)
 state.front_sign875=1.0 if (P.world_basis839(body,sk)*l.cross(u)).dot(state.model_front878)>=0.0 else -1.0
 print("SOL Akane motion loaded: ",state.motion_revision)
 return state

static func action846(kind:int,variant:int,reverse:bool)->int:
 match kind:
  0: return 4 if reverse else 3
  1: return 5
  2: return 7 if reverse else 6
  3: return 8
  4: return 9
  5: return posmod(variant,3)
 return -1

static func q870(row:Array,i:int)->Quaternion:
 return Quaternion(float(row[i]),float(row[i+1]),float(row[i+2]),float(row[i+3])).normalized()

static func sample870(clip:String,p:float)->Dictionary:
 var frames:Array=library870.clips[clip]
 var v=clampf(p,0.0,1.0)*float(frames.size()-1)
 var a=mini(frames.size()-1,int(floor(v)))
 var b=mini(frames.size()-1,a+1)
 var u=v-float(a)
 var x:Array=frames[a]
 var y:Array=frames[b]
 var rotations=[]
 for i in range(22): rotations.append(q870(x,i*4).slerp(q870(y,i*4),u).normalized())
 return {"q":rotations,"holder":q870(x,88).slerp(q870(y,88),u).normalized(),"height":lerpf(float(x[92]),float(y[92]),u),"free":lerpf(float(x[93]),float(y[93]),u)}

static func blend870(a:Dictionary,b:Dictionary,t:float)->Dictionary:
 var out=[]
 for i in range(22):
  var qa:Quaternion=a.q[i]
  var qb:Quaternion=b.q[i]
  out.append(qa.slerp(qb,t).normalized())
 var ha:Quaternion=a.holder
 var hb:Quaternion=b.holder
 return {"q":out,"holder":ha.slerp(hb,t).normalized(),"height":lerpf(float(a.height),float(b.height),t),"free":lerpf(float(a.free),float(b.free),t)}

static func locomotion870(state:Dictionary,info:Dictionary,body:Node3D,dt:float)->Dictionary:
 var now=body.global_position
 var old:Vector3=state.last_root870
 state.last_root870=now
 var delta=now-old
 var speed=Vector2(delta.x,delta.z).length()/dt
 if speed>24.0: speed=0.0
 var pace=lerpf(float(state.get("speed870",0.0)),speed,1.0-exp(-dt*15.0))
 state.speed870=pace
 var moving=clampf(float(info.get("move",0.0)),0.0,1.0)
 var old_move=float(state.move)
 var weight=lerpf(old_move,moving,1.0-exp(-dt*(26.0 if moving>old_move else 15.0)))
 if moving>.05 and old_move<.05:
  state.gait870=.54
  weight=maxf(weight,.20*moving)
 state.move=weight
 # Use the actual run cycle at typical movement speed, not an exaggerated walk.
 var run=lerpf(.72,1.0,smoothstep(.65,4.3,pace))
 var ref_speed=lerpf(2.6,5.8,run)
 var cadence=lerpf(1.85,2.35,run)*clampf(maxf(.10,pace)/ref_speed,.70,1.30)
 state.gait870=fposmod(float(state.gait870)+dt*cadence*maxf(weight,.80*moving),1.0)
 var gait=float(state.gait870)
 var walk_pose=sample870("walk",gait)
 var run_pose=sample870("run",gait)
 var locomotion=blend870(walk_pose,run_pose,run)
 state.gait_name870="akane_run" if run>.5 else "akane_walk"
 return blend870(sample870("idle",0.0),locomotion,smoothstep(.015,.96,weight))


# Final pose constraint, evaluated on the imported skeleton AFTER FK interpolation.
# An elbow may flex outwards, but must never fold into the rib cage.
static func anatomical_arm875(sk:Skeleton3D,body:Node3D,upper:int,lower:int,wrist:int,hand:Dictionary,side:Vector3,front:Vector3,up:Vector3,extend:float,free:float):
 var s:Vector3=sk.get_bone_global_pose(upper).origin
 var e:Vector3=sk.get_bone_global_pose(lower).origin
 var w:Vector3=sk.get_bone_global_pose(wrist).origin
 var a=s.distance_to(e)
 var b=e.distance_to(w)
 if minf(a,b)<.00001: return
 var span=a+b
 var axis=P.normalized839(w-s,front)
 # The hand may travel across the FRONT during preparation; the elbow
 # always goes out, and the driving arm reaches its own side on the cut.
 var lateral_floor=lerpf(-.42,.20,extend)
 axis+=side*maxf(0.0,lateral_floor-axis.dot(side))
 axis+=front*maxf(0.0,lerpf(.22,.42,extend)-axis.dot(front))
 axis=P.normalized839(axis,front)
 var reach=s.distance_to(w)
 # 170 degrees is nearly straight with a small anatomical safety bend.
 var straight=sqrt(a*a+b*b-2.0*a*b*cos(deg_to_rad(170.0)))
 reach=lerpf(reach,straight,extend)
 if free>.001:
  var relaxed=P.normalized839(side*.46+front*.20-up*.86,front)
  axis=P.normalized839(axis.lerp(relaxed,free*.88),front)
  reach=lerpf(reach,span*.87,free*.88)
 reach=clampf(reach,absf(a-b)+span*.004,span*.999)
 var goal=s+axis*reach
 var pole=s+(side*.9-up*.40+front*.25)*span
 var old_hand:Basis=sk.get_bone_global_pose(wrist).basis.orthonormalized()
 # Solve the actual two-bone triangle at the required reach, without the
 # older generic solver's .992 reach clamp (which cannot reach 170 degrees).
 var bend=pole-s-axis*(pole-s).dot(axis)
 bend=P.normalized839(bend,side)
 var along=(a*a+reach*reach-b*b)/(2.0*reach)
 var elbow=s+axis*along+bend*sqrt(maxf(0.0,a*a-along*along))
 P.swing839(sk,upper,e-s,elbow-s,1.0)
 e=sk.get_bone_global_pose(lower).origin
 w=sk.get_bone_global_pose(wrist).origin
 P.swing839(sk,lower,w-e,goal-e,1.0)
 # Preserve the authored sword orientation when possible, but cap actual
 # palm-to-forearm deflection to avoid a visibly broken wrist.
 var lower_dir=P.normalized839(sk.get_bone_global_pose(wrist).origin-sk.get_bone_global_pose(lower).origin,axis)
 var local_frame:Basis=hand.frame
 var palm_dir=(old_hand*local_frame).y.normalized()
 # Relax the supporting palm along the forearm; keep the thumb-side
 # orientation continuous rather than forcing a flat open palm.
 if free>.001:
  var relaxed_width=(old_hand*local_frame).x
  relaxed_width-=lower_dir*relaxed_width.dot(lower_dir)
  relaxed_width=P.normalized839(relaxed_width,side)
  var relaxed_frame=Basis(relaxed_width,lower_dir,relaxed_width.cross(lower_dir)).orthonormalized()
  var relaxed_hand=relaxed_frame*local_frame.inverse()
  old_hand=Basis(old_hand.get_rotation_quaternion().slerp(relaxed_hand.get_rotation_quaternion(),free*.88))
  palm_dir=(old_hand*local_frame).y.normalized()
 var max_bend=deg_to_rad(lerpf(42.0,14.0,free))
 var ang=palm_dir.angle_to(lower_dir)
 if ang>max_bend:
  var correction=Quaternion(palm_dir,lower_dir)
  old_hand=Basis(Quaternion.IDENTITY.slerp(correction,(ang-max_bend)/ang))*old_hand
 P.set_global_basis839(sk,wrist,old_hand)

static func anatomy875(sk:Skeleton3D,body:Node3D,state:Dictionary,extend:float,free:float,carrier_left:bool):
 var mp:Dictionary=state.map
 var ls:Vector3=sk.get_bone_global_pose(int(mp[6])).origin
 var rs:Vector3=sk.get_bone_global_pose(int(mp[9])).origin
 var up=P.normalized839(sk.get_bone_global_pose(int(mp[3])).origin-sk.get_bone_global_pose(int(mp[1])).origin,Vector3.UP)
 var left=P.normalized839(ls-rs,Vector3.RIGHT)
 var front=P.normalized839(left.cross(up),Vector3.FORWARD)
 # Establish the front from the actor's body space, not the current wrist.
 var conv=P.world_basis839(body,sk)
 if not state.has("front_sign875"):
  state.front_sign875=1.0 if (conv*front).dot(Vector3.BACK)>=0.0 else -1.0
 front*=float(state.front_sign875)
 var left_hand:Dictionary=state.hand_left
 var right_hand:Dictionary=state.hand_right
 anatomical_arm875(sk,body,int(mp[6]),int(mp[7]),int(mp[8]),left_hand,left,front,up,extend if carrier_left else 0.0,0.0 if carrier_left else free)
 anatomical_arm875(sk,body,int(mp[9]),int(mp[10]),int(mp[11]),right_hand,-left,front,up,0.0 if carrier_left else extend,free if carrier_left else 0.0)

# Bend at the waist and through the spine, leaving hips and planted legs
# unchanged. Use the anatomical chest axis even during a spinning attack.
# Horizontal direction of the anatomical left axis, in actor coordinates.
static func heading877(body:Node3D,sk:Skeleton3D,l:int,r:int)->Vector3:
 var v=P.body_point839(body,sk,l)-P.body_point839(body,sk,r)
 v.y=0.0
 return P.normalized839(v,Vector3.RIGHT)

static func limit_yaw877(body:Node3D,sk:Skeleton3D,bone:int,current:Vector3,reference:Vector3,limit:float,weight:float):
 var yaw=reference.signed_angle_to(current,Vector3.UP)
 var correction=(clampf(yaw,-deg_to_rad(limit),deg_to_rad(limit))-yaw)*weight
 if absf(correction)<.00001: return
 var axis=P.world_basis839(body,sk).inverse()*Vector3.UP
 P.set_global_basis839(sk,bone,Basis(Quaternion(axis.normalized(),correction))*sk.get_bone_global_pose(bone).basis.orthonormalized())

static func torso877(body:Node3D,sk:Skeleton3D,state:Dictionary,spin:bool,weight:float):
 var mp:Dictionary=state.map
 var hips=heading877(body,sk,int(mp[12]),int(mp[15]))
 var hip_ref:Vector3=state.idle_hips877
 var chest_ref:Vector3=state.idle_chest877
 # Normal cuts face the target: pelvis +/-12 degrees, chest +/-22.
 # The explicit spinning ultimate keeps its whole-body turn, but not
 # an independent 90-degree torsion of the chest relative to the pelvis.
 if not spin:
  limit_yaw877(body,sk,int(mp[1]),hips,hip_ref,12.0,weight)
  hips=heading877(body,sk,int(mp[12]),int(mp[15]))
 else:
  chest_ref=chest_ref.rotated(Vector3.UP,hip_ref.signed_angle_to(hips,Vector3.UP))
 var chest=heading877(body,sk,int(mp[6]),int(mp[9]))
 limit_yaw877(body,sk,int(mp[2]),chest,chest_ref,22.0,weight)

# Solve the actual forward lean from pelvis to shoulder midpoint, in
# actor space. A signed correction targets a forward angle, not an
# additive rotation whose direction depends on imported joint axes.
static func bow876(sk:Skeleton3D,body:Node3D,state:Dictionary,weight:float,action:int):
 if weight<=.0001: return
 var mp:Dictionary=state.map
 var front:Vector3=state.model_front878
 if action==8:
  var hip_axis=heading877(body,sk,int(mp[12]),int(mp[15]))
  var hip_ref:Vector3=state.idle_hips877
  front=front.rotated(Vector3.UP,hip_ref.signed_angle_to(hip_axis,Vector3.UP))
 var pitch_axis=Vector3.UP.cross(front).normalized()
 var target_deg=48.0 if action!=8 else 36.0
 var desired=deg_to_rad(target_deg*weight)
 var conv=P.world_basis839(body,sk)
 var axis=conv.inverse()*pitch_axis
 # Iterate on the actual shoulder position, because rotating the spine
 # joints does not move the hips and has different lever lengths.
 for pass_index in range(3):
  var hips=P.body_point839(body,sk,int(mp[1]))
  var chest=(P.body_point839(body,sk,int(mp[6]))+P.body_point839(body,sk,int(mp[9])))*.5
  var delta=chest-hips
  var current=atan2(delta.dot(front),maxf(.00001,delta.y))
  var correction=clampf(desired-current,-.45,.45)
  if absf(correction)<.005: break
  for j in range(3):
   var bone=int(mp[[2,29,3][j]])
   var share=float([.70,.24,.06][j])
   var basis=sk.get_bone_global_pose(bone).basis.orthonormalized()
   P.set_global_basis839(sk,bone,Basis(Quaternion(axis.normalized(),correction*share))*basis)
 # Keep the eyes up slightly as the chest leans forward.
 var neck=int(mp[4])
 var neck_basis=sk.get_bone_global_pose(neck).basis.orthonormalized()
 P.set_global_basis839(sk,neck,Basis(Quaternion(axis.normalized(),deg_to_rad(-8.0*weight)))*neck_basis)

static func drive(m:Dictionary,weapon:Node3D,dt:float)->bool:
 var sk:Skeleton3D=m.mesh_skeleton837
 var body:Node3D=m.body
 var holder:Node3D=m.mesh837
 var base:Transform3D=m.mesh_base837
 var state:Dictionary=m.get("authored846",{})
 if state.is_empty(): state=initialize(m)
 if state.is_empty(): return false
 dt=clampf(dt,.001,.05)
 var info:Dictionary=m.get("motion839",{})
 var dead=bool(info.get("dead",false))
 var kind=int(info.get("kind",-1))
 var action=action846(kind,int(info.get("variant",0)),bool(info.get("reverse",false)))
 var phase=clampf(float(info.get("p",0.0)),0.0,1.0)
 var last:Dictionary=state.get("last_pose870",sample870("idle",0.0))
 var target=locomotion870(state,info,body,dt)
 var old_action=int(state.action)
 var old_kind=int(state.kind)
 var new_action=action>=0 and (old_kind!=kind or old_action!=action or phase+.12<float(state.game_p))
 var recovering=false
 if dead:
  if not bool(state.get("was_dead870",false)):
   state.death_entry870=last
   state.death870=0.0
  state.death870=minf(1.0,float(state.death870)+dt/.95)
  var fall=float(state.death870)
  target=sample870("death",fall)
  target=blend870(state.death_entry870,target,smoothstep(0.0,.16,fall))
  state.name="akane_fall"
  state.phase=fall
  state.recovery870=0.0
 elif action>=0:
  if new_action:
   state.entry870=last
   state.recovery870=0.0
  target=sample870(str(action),phase)
  var entry:Dictionary=state.get("entry870",last)
  target=blend870(entry,target,smoothstep(0.0,.36,phase))
  state.name=LABELS[action]
  state.phase=phase
 elif old_action>=0:
  state.recovery_entry870=last
  state.recovery_duration870=.58 if old_action in [0,1] else (.73 if old_action in [6,7,8] else .65)
  state.recovery_complete875=float(state.game_p)>.80
  state.recovery870=float(state.recovery_duration870)
  state.recovery_action870=old_action
  recovering=true
 elif float(state.recovery870)>0.0:
  state.recovery870=maxf(0.0,float(state.recovery870)-dt)
  recovering=float(state.recovery870)>0.0
 if recovering and not dead:
  var u=1.0-float(state.recovery870)/maxf(.01,float(state.recovery_duration870))
  var recover_from:Dictionary=state.recovery_entry870
  # A transition between explicit joint poses, never a wrist target.
  if bool(state.get("recovery_complete875",false)):
   var authored_return=sample870("return"+str(int(state.recovery_action870)),u)
   authored_return=blend870(recover_from,authored_return,smoothstep(0.0,.27,u))
   target=blend870(authored_return,target,smoothstep(.80,1.0,u)*smoothstep(.05,.8,float(state.move)))
  else:
   target=blend870(recover_from,target,smoothstep(.05,1.0,u))
  state.name="recovery:"+LABELS[int(state.recovery_action870)]
  state.phase=1.0
 elif not dead and action<0:
  state.name=str(state.gait_name870) if float(state.move)>.08 else "akane_guard_idle"
  state.phase=1.0
 state.was_dead870=dead
 state.kind=kind
 state.action=action
 state.game_p=phase
 state.last_pose870=target
 # All body, shoulder, elbow, wrist, hip, knee, ankle and toe keys are FK.
 var pivot:Vector3=state.pivot870
 var orient=Basis(target.holder)
 # Keep ordinary attacks facing the target even if the old baked holder
 # contains an excessive global turn. Do not remove the intentional R spin.
 var normal_attack=(action in [0,1,2,3,4,6,7]) or (recovering and int(state.get("recovery_action870",-1)) in [0,1,2,3,4,6,7])
 if normal_attack and not dead:
  var idle_holder:Quaternion=sample870("idle",0.0).holder
  var ref=Basis(idle_holder)*Vector3.BACK
  var heading=orient*Vector3.BACK
  ref.y=0.0
  heading.y=0.0
  var yaw=P.normalized839(ref,Vector3.BACK).signed_angle_to(P.normalized839(heading,Vector3.BACK),Vector3.UP)
  orient=Basis(Vector3.UP,clampf(yaw,-deg_to_rad(10.0),deg_to_rad(10.0))-yaw)*orient
 var offset=Vector3(0.0,float(target.height)-pivot.y,0.0)
 if dead:
  var collapse=smoothstep(.30,.90,float(state.death870))
  offset+=Vector3(float(state.side)*.32*collapse,0.0,.11*collapse)
 holder.transform=Transform3D(orient*base.basis,pivot+orient*(base.origin-pivot)+offset)
 var ids:Array=state.ids870
 for i in range(ids.size()): sk.set_bone_pose_rotation(int(ids[i]),target.q[i])
 sk.force_update_all_bone_transforms()
 var stroke=action in [0,1,2,3,4,6,7,8] and not dead
 var extend=0.0
 var carrier_left=false
 var far_release=0.0
 var bow=0.0
 var bow_action=action
 if stroke:
  var stroke_frames:Array=library870.clips[str(action)]
  var finish:Array=stroke_frames.back()
  carrier_left=float(finish[93])<0.0
  # Reach is enforced before contact, held across the cut and follow-through.
  # The arm opens WHILE the waist drives the cut, not as an isolated
  # pose before the strike. Finish with a fully extended driving arm.
  extend=smoothstep(.10,.56,phase)
  far_release=maxf(absf(float(target.free)),smoothstep(.13,.38,phase)*.98)
  target.free=-far_release if carrier_left else far_release
  state.anatomy_left875=carrier_left
  state.anatomy_extend875=extend
  state.anatomy_free875=far_release
  # Exaggerate the forward weight transfer at impact, retain it through
  # follow-through, and recover gradually instead of snapping upright.
  # Start leaning with the windup, continue through contact and the
  # complete stroke; only unwind once the blade has passed the target.
  bow=smoothstep(.05,.58,phase)*lerpf(1.0,.82,smoothstep(.80,1.0,phase))
  state.bow876=bow
  state.bow_action876=action
 elif recovering and not dead:
  var decay=1.0-smoothstep(0.0,.85,1.0-float(state.recovery870)/maxf(.01,float(state.recovery_duration870)))
  carrier_left=bool(state.get("anatomy_left875",false))
  extend=float(state.get("anatomy_extend875",0.0))*decay
  far_release=maxf(absf(float(target.free)),float(state.get("anatomy_free875",0.0))*decay)
  target.free=-far_release if carrier_left else far_release
  bow=float(state.get("bow876",0.0))*decay
  bow_action=int(state.get("bow_action876",0))
 else:
  state.bow876=0.0
  state.anatomy_extend875=0.0
  state.anatomy_free875=0.0
 if not dead:
  if stroke or recovering:
   torso877(body,sk,state,bow_action==8,1.0 if stroke else maxf(bow,extend))
  bow876(sk,body,state,bow,bow_action)
  if stroke or recovering:
   anatomy875(sk,body,state,extend,far_release,carrier_left)
 var right:Dictionary=state.hand_right
 var left:Dictionary=state.hand_left
 var release=smoothstep(.42,.85,float(state.death870)) if dead else 0.0
 var signed_free=clampf(float(target.free),-1.0,1.0)
 var free_left=maxf(0.0,signed_free)
 var free_right=maxf(0.0,-signed_free)
 # Approach the handle with an open palm; close only near the contact
 # key, over a finite interval. Preserve a firm grip in the carrying hand.
 var open_right=smoothstep(.015,.46,free_right)
 var open_left=smoothstep(.015,.46,free_left)
 P.grip839(sk,right,lerpf(lerpf(.91,.32,open_right),.15,release))
 P.grip839(sk,left,lerpf(lerpf(.91,.32,open_left),.15,release))
 sk.force_update_all_bone_transforms()
 # Sword follows the corrected carrying palm. The far hand is released.
 var mp:Dictionary=state.map
 var rh=int(mp[11])
 var lh=int(mp[8])
 var conv=P.world_basis839(body,sk)
 var rframe=conv*sk.get_bone_global_pose(rh).basis.orthonormalized()*right.frame
 var lframe=conv*sk.get_bone_global_pose(lh).basis.orthonormalized()*left.frame
 # Fixed local sword transform corresponding to the authored diagonal grip.
 var c35=cos(deg_to_rad(35.0))
 var s35=sin(deg_to_rad(35.0))
 var c25=cos(deg_to_rad(25.0))
 var s25=sin(deg_to_rad(25.0))
 var blade_z=c35*rframe.x+s35*rframe.y
 var radial=c35*rframe.y-s35*rframe.x
 var blade_x=-c25*radial+s25*rframe.z
 var blade_y=-s25*radial-c25*rframe.z
 var blade=Basis(blade_x,blade_y,blade_z).orthonormalized()
 var palm_r=P.body_point839(body,sk,rh)+rframe.y*float(right.length)
 var palm_l=P.body_point839(body,sk,lh)+lframe.y*float(left.length)
 var scale_weapon=clampf(float(right.length)/.085,.57,.73)
 m.weapon_scale841=scale_weapon
 var origin=palm_r+blade.z*(.045*scale_weapon)
 # In the opposite cut the left palm retains the rear grip.
 # The inverse diagonal-grip transform differs in the sign of its roll.
 var lz=c35*lframe.x+s35*lframe.y
 var lrad=c35*lframe.y-s35*lframe.x
 var lx=-c25*lrad-s25*lframe.z
 var ly=s25*lrad-c25*lframe.z
 var left_blade=Basis(lx,ly,lz).orthonormalized()
 var left_origin=palm_l+left_blade.z*(.235*scale_weapon)
 var handover=smoothstep(.015,.20,free_right)
 blade=Basis(blade.get_rotation_quaternion().slerp(left_blade.get_rotation_quaternion(),handover))
 origin=origin.lerp(left_origin,handover)
 if release>0.0:
  var ground=Vector3(float(state.side)*.60,.045,.34)
  var fallen=Basis(Vector3.UP,deg_to_rad(88.0*float(state.side)))
  blade=Basis(blade.get_rotation_quaternion().slerp(fallen.get_rotation_quaternion(),release))
  origin=origin.lerp(ground,release)
 weapon.transform=Transform3D(blade.scaled(Vector3.ONE*scale_weapon),origin)
 state.blade=blade
 state.blade_frame857=blade
 state.tip847=body.to_global(origin+blade.z*1.565*scale_weapon)
 state.grip_error852=maxf(palm_r.distance_to(origin-blade.z*.045*scale_weapon),palm_l.distance_to(origin-blade.z*.235*scale_weapon))
 state.support=(1.0-release)*(1.0-absf(signed_free))
 state.support_release877=absf(signed_free)
 state.release_left879=free_left
 state.release_right879=free_right
 state.grip=lerpf(.91,.32,open_right)
 state.off=lerpf(.91,.32,open_left)
 state.backend870="FK_KEYFRAMES"
 m.authored846=state
 return true
