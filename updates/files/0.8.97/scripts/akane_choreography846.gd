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
 var state={"map":mp,"ids870":ids,"hand_right":right,"hand_left":left,"pivot870":pivot,"side":side,"action":-1,"kind":-1,"phase":1.0,"game_p":0.0,"move":0.0,"gait870":0.0,"death870":0.0,"last_root870":body.global_position,"recovery870":0.0,"motion_revision":"0.8.97: reverse actual hand slots, preserve sword pose","name":"akane_guard_idle","grip_front853":-.045,"grip_rear853":-.235}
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
  var relaxed=P.normalized839(side*.55+front*.65-up*.50,front)
  axis=P.normalized839(axis.lerp(relaxed,free*.80),front)
  reach=lerpf(reach,span*.72,free*.80)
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
 var max_bend=deg_to_rad(lerpf(42.0,20.0,free))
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

# Body-relative authored W/E weapon arcs; all other attacks use the
# restored 0.8.75 playback untouched.
static func blade880(z:Vector3,flat:Vector3)->Basis:
 var axis=P.normalized839(z,Vector3.RIGHT)
 var y=P.normalized839(flat-axis*flat.dot(axis),Vector3.UP)
 return Basis(y.cross(axis).normalized(),y,axis).orthonormalized()

static func skill_arm880(body:Node3D,sk:Skeleton3D,mp:Dictionary,hand:Dictionary,is_left:bool,palm:Vector3,palm_frame:Basis,side:Vector3,front:Vector3,weight:float):
 var upper=int(mp[6] if is_left else mp[9])
 var lower=int(mp[7] if is_left else mp[10])
 var wrist=int(mp[8] if is_left else mp[11])
 var shoulder=P.body_point839(body,sk,upper)
 var wrist_goal=palm-palm_frame.y*float(hand.length)
 var pole=shoulder+side*.50+front*.16-Vector3.UP*.14
 P.limb839(body,sk,upper,lower,wrist,wrist_goal,pole,weight)
 var local_frame:Basis=hand.frame
 var desired=P.world_basis839(body,sk).inverse()*palm_frame*local_frame.inverse()
 var current=sk.get_bone_global_pose(wrist).basis.orthonormalized()
 P.set_global_basis839(sk,wrist,Basis(current.get_rotation_quaternion().slerp(desired.orthonormalized().get_rotation_quaternion(),weight)))

static func grip_frame880(blade:Basis,is_left:bool)->Basis:
 var c35=cos(deg_to_rad(35.0))
 var s35=sin(deg_to_rad(35.0))
 var c25=cos(deg_to_rad(25.0))
 var s25=sin(deg_to_rad(25.0))
 var radial=-c25*blade.x+(s25 if is_left else -s25)*blade.y
 var long=c35*radial+s35*blade.z
 var width=c35*blade.z-s35*radial
 return Basis(width,long,width.cross(long)).orthonormalized()

# Independently calibrated palm sockets on the real sword handle.
# Width points toward the guard (thumb/index side). Fingers extend
# ACROSS the grip; the anatomical palm normal points INTO its surface.
static func grip_candidates896(body:Node3D,sk:Skeleton3D,state:Dictionary,blade:Basis,origin:Vector3,weapon_scale:float,is_left:bool,neutral:bool)->Array:
 var mp:Dictionary=state.map
 var hand:Dictionary=state.hand_left if is_left else state.hand_right
 var upper=int(mp[6] if is_left else mp[9])
 var lower=int(mp[7] if is_left else mp[10])
 var wrist=int(mp[8] if is_left else mp[11])
 var axis=blade.z.normalized()
 # Reverse the actual left/right hand slots in the two-handed ready
 # stance. The blade itself is never rotated to fake uncrossed arms.
 var rear=is_left
 if neutral: rear=not rear
 var center=origin+axis*(-.232 if rear else -.038)*weapon_scale
 var shoulder=P.body_point839(body,sk,upper)
 var elbow=P.body_point839(body,sk,lower)
 var original_wrist=P.body_point839(body,sk,wrist)
 var across=P.body_point839(body,sk,int(mp[9]))-P.body_point839(body,sk,int(mp[6]))
 var side=P.normalized839(across,Vector3.RIGHT)*(-1.0 if is_left else 1.0)
 var sign_palm=float(hand.get("palm_sign892",1.0 if is_left else -1.0))
 var length=float(hand.length)
 var candidates:Array=[]
 # Evaluate a deterministic set of contacts around the elliptical handle.
 # A socket has a real outside surface, and the fingers curl into it.
 # Choose a wrist that belongs to this shoulder and not the other arm.
 var count=16 if neutral else 24
 for j in range(count):
  var theta=TAU*float(j)/float(count)
  var radial=(blade.x*cos(theta)+blade.y*sin(theta)).normalized()
  var inward=-radial
  var long=sign_palm*inward.cross(axis).normalized()
  var frame=Basis(axis,long,axis.cross(long)).orthonormalized()
  var radius=weapon_scale*sqrt(pow(.053*radial.dot(blade.x),2)+pow(.038*radial.dot(blade.y),2))
  var offset=radius+.008
  var palm=center+radial*offset
  var goal=palm-long*length
  var approach=(goal-elbow).normalized()
  var toward=(center-shoulder).normalized()
  var cross_pen=maxf(0.0,-(goal-center).dot(side))
  var cost=1.7*(1.0-long.dot(approach))+.45*(1.0-long.dot(toward))+cross_pen*5.0+goal.distance_to(original_wrist)*9.0
  # Prevent wrists bending backward to meet a valid but wrong-facing socket.
  cost+=maxf(0.0,-long.dot(toward))*.9
  var pole=elbow.lerp(shoulder+side*.28+Vector3.DOWN*.20+Vector3.BACK*.08,.12)
  if neutral:
   pole=shoulder+side*.23+Vector3.DOWN*.39+Vector3.BACK*.12
   cost=1.1*(1.0-long.dot(toward))+cross_pen*18.0
   cost+=maxf(0.0,-radial.dot(side))*2.5
  var l1=shoulder.distance_to(elbow)
  var l2=elbow.distance_to(original_wrist)
  var delta=goal-shoulder
  var d=clampf(delta.length(),absf(l1-l2)+.0001,(l1+l2)*.992)
  var reach_axis=P.normalized839(delta,Vector3.BACK)
  var bend=pole-shoulder
  bend=P.normalized839(bend-reach_axis*bend.dot(reach_axis),side)
  var along=(l1*l1+d*d-l2*l2)/(2.0*d)
  var predicted=shoulder+reach_axis*along+bend*sqrt(maxf(0.0,l1*l1-along*along))
  var solved=shoulder+reach_axis*d
  cost+=solved.distance_to(goal)*50.0
  candidates.append({"frame":frame,"palm":palm,"center":center,"inward":inward,"offset":offset,"upper":upper,"lower":lower,"wrist":wrist,"goal":solved,"elbow":predicted,"pole":pole,"cost":cost})
 return candidates

static func grip_socket892(body:Node3D,sk:Skeleton3D,state:Dictionary,blade:Basis,origin:Vector3,weapon_scale:float,is_left:bool)->Dictionary:
 var best:Dictionary={}
 var cost=INF
 for c in grip_candidates896(body,sk,state,blade,origin,weapon_scale,is_left,false):
  if float(c.cost)<cost:
   cost=float(c.cost)
   best=c
 return best

static func cross2_896(a:Vector2,b:Vector2)->float:
 return a.x*b.y-a.y*b.x

static func projected896(p:Vector3,side:Vector3)->Vector2:
 return Vector2(p.dot(side),p.y)

static func crosses896(a:Vector2,b:Vector2,c:Vector2,d:Vector2)->bool:
 return cross2_896(b-a,c-a)*cross2_896(b-a,d-a)<0.0 and cross2_896(d-c,a-c)*cross2_896(d-c,b-c)<0.0

static func arm_pair896(body:Node3D,sk:Skeleton3D,state:Dictionary,blade:Basis,origin:Vector3,weapon_scale:float)->Dictionary:
 var side=P.normalized839(P.body_point839(body,sk,int(state.map[9]))-P.body_point839(body,sk,int(state.map[6])),Vector3.RIGHT)
 var rs=grip_candidates896(body,sk,state,blade,origin,weapon_scale,false,true)
 var ls=grip_candidates896(body,sk,state,blade,origin,weapon_scale,true,true)
 var best:Dictionary={}
 var min_cost=INF
 for r in rs:
  for l in ls:
   var re=projected896(r.elbow,side)
   var le=projected896(l.elbow,side)
   var rw=projected896(r.goal,side)
   var lw=projected896(l.goal,side)
   var gap=rw.x-lw.x
   var elbow_gap=re.x-le.x
   var crossed=crosses896(re,rw,le,lw)
   var cost=float(r.cost)+float(l.cost)+maxf(0.0,.045-gap)*180.0+maxf(0.0,.12-elbow_gap)*120.0
   if crossed: cost+=1000.0
   # Penalize excessive elbow flare, but never trade away noncrossing.
   cost+=maxf(0.0,elbow_gap-.48)*5.0
   if cost<min_cost:
    min_cost=cost
    best={"right":r,"left":l,"crossed":crossed}
 return best

static func low_guard896(body:Node3D,sk:Skeleton3D,state:Dictionary,blade:Basis,origin:Vector3,weapon_scale:float,weight:float)->Dictionary:
 var mp:Dictionary=state.map
 var rs=P.body_point839(body,sk,int(mp[9]))
 var ls=P.body_point839(body,sk,int(mp[6]))
 var side=P.normalized839(rs-ls,Vector3.RIGHT)
 var front=P.normalized839(Vector3.BACK-side*side.dot(Vector3.BACK),Vector3.BACK)
 var axis=blade.z.normalized()
 # Preserve elevation. Redirect only the excessive sideways component:
 # the sword points forward, never across the chest as in 0.8.94.
 var elev=clampf(axis.y,.25,.78)
 var lateral=clampf(axis.dot(side),.08,.18)
 var target=P.normalized839(front*sqrt(maxf(.02,1.0-elev*elev-lateral*lateral))+Vector3.UP*elev+side*lateral,front)
 var fixed=Basis(Quaternion(axis,target))*blade
 var ordered=Basis(blade.get_rotation_quaternion().slerp(fixed.get_rotation_quaternion(),weight)).orthonormalized()
 var mid=origin-blade.z*.135*weapon_scale
 var chest=(rs+ls)*.5
 var center=mid-side*clampf((mid-chest).dot(side),-.18,.18)
 # Keep hands at the authored waist height and forward reach.
 return {"blade":ordered,"origin":mid.lerp(center,weight)+ordered.z*.135*weapon_scale}


static func solve_grip892(body:Node3D,sk:Skeleton3D,state:Dictionary,blade:Basis,origin:Vector3,weapon_scale:float,is_left:bool,free:float,chosen:Dictionary={})->Dictionary:
 var hand:Dictionary=state.hand_left if is_left else state.hand_right
 var weight=1.0-smoothstep(.06,.86,free)
 var socket=grip_socket892(body,sk,state,blade,origin,weapon_scale,is_left) if chosen.is_empty() else chosen
 if weight<.001: return {"correction":Vector3.ZERO,"error":0.0,"alignment":1.0}
 var shoulder=P.body_point839(body,sk,int(socket.upper))
 var elbow=P.body_point839(body,sk,int(socket.lower))
 var across=P.body_point839(body,sk,int(state.map[9]))-P.body_point839(body,sk,int(state.map[6]))
 var side=P.normalized839(across,Vector3.RIGHT)*(-1.0 if is_left else 1.0)
 # Retain the authored elbow bend when possible, bias outward only
 # enough to stop the forearm from crossing the body.
 var pole:Vector3=socket.pole
 var frame:Basis=socket.frame
 var palm:Vector3=socket.palm
 P.limb839(body,sk,int(socket.upper),int(socket.lower),int(socket.wrist),palm-frame.y*float(hand.length),pole,weight)
 var conv=P.world_basis839(body,sk)
 var desired=conv.inverse()*frame*hand.frame.inverse()
 var current=sk.get_bone_global_pose(int(socket.wrist)).basis.orthonormalized()
 P.set_global_basis839(sk,int(socket.wrist),Basis(current.get_rotation_quaternion().slerp(desired.orthonormalized().get_rotation_quaternion(),weight)))
 P.grip839(sk,hand,lerpf(.12,1.0,weight))
 sk.force_update_all_bone_transforms()
 var actual=conv*sk.get_bone_global_pose(int(socket.wrist)).basis.orthonormalized()*hand.frame
 var actual_palm=P.body_point839(body,sk,int(socket.wrist))+actual.y*float(hand.length)
 var inward=actual.z*float(hand.get("palm_sign892",1.0 if is_left else -1.0))
 var actual_center=actual_palm+inward*float(socket.offset)
 var center:Vector3=socket.center
 return {"correction":actual_center-center,"error":actual_center.distance_to(center),"alignment":inward.dot(socket.inward)}

static func both_grips892(body:Node3D,sk:Skeleton3D,state:Dictionary,blade:Basis,origin:Vector3,weapon_scale:float,free_left:float,free_right:float,neutral:bool=false)->Vector3:
 # Solve the carrying hand first, shift the sword only by the reach
 # clamp, then solve both sockets against that same final handle.
 # Keep the authored sword trajectory and ready stance exactly. Only
 # solve wrist orientation and the small arm correction needed for contact.
 var pair=arm_pair896(body,sk,state,blade,origin,weapon_scale) if neutral else {}
 var r=solve_grip892(body,sk,state,blade,origin,weapon_scale,false,free_right,pair.get("right",{}))
 var l=solve_grip892(body,sk,state,blade,origin,weapon_scale,true,free_left,pair.get("left",{}))
 state.right_grip_error888=r.error
 state.grip_right892=r.error
 state.grip_left892=l.error
 state.palm_right892=r.alignment
 state.palm_left892=l.alignment
 var axis=blade.z.normalized()
 var right_wrist=P.body_point839(body,sk,int(state.map[11]))
 var left_wrist=P.body_point839(body,sk,int(state.map[8]))
 var side=P.normalized839(P.body_point839(body,sk,int(state.map[9]))-P.body_point839(body,sk,int(state.map[6])),Vector3.RIGHT)
 state.wrist_order894=(right_wrist-left_wrist).dot(side)
 state.grip_axis_order894=(right_wrist-left_wrist).dot(axis)
 var re=P.body_point839(body,sk,int(state.map[10]))
 var le=P.body_point839(body,sk,int(state.map[7]))
 state.forearms_cross896=crosses896(projected896(re,side),projected896(right_wrist,side),projected896(le,side),projected896(left_wrist,side))
 state.elbow_order896=(re-le).dot(side)
 state.sword_lateral896=axis.dot(side)
 state.sword_forward896=axis.dot(Vector3.BACK)
 state.swapped_hands897=neutral
 return origin

static func skill880(body:Node3D,sk:Skeleton3D,state:Dictionary,action:int,p:float,counter:float,weight:float,base_blade:Basis,base_origin:Vector3,weapon_scale:float)->Dictionary:
 var mp:Dictionary=state.map
 var right:Dictionary=state.hand_right
 var left:Dictionary=state.hand_left
 var ls=P.body_point839(body,sk,int(mp[6]))
 var rs=P.body_point839(body,sk,int(mp[9]))
 var chest=(ls+rs)*.5
 var head=P.body_point839(body,sk,int(mp[5]))
 var side=ls-rs
 side.y=0.0
 side=P.normalized839(side,Vector3.RIGHT)
 var front=side.cross(Vector3.UP)
 # Rig import aligns physical forward to +Z. Keep the two hands
 # anatomically named even if the model is mirrored.
 if front.dot(Vector3.BACK)<0.0: front=-front
 var up=Vector3.UP
 var span=rs.distance_to(P.body_point839(body,sk,int(mp[10])))+P.body_point839(body,sk,int(mp[10])).distance_to(P.body_point839(body,sk,int(mp[11])))
 var dir:Vector3
 var flat:Vector3
 var palm:Vector3
 var off_palm:Vector3
 var off_frame:Basis
 var support=0.0
 if action==5:
  # Reference pose: pommel above forehead, guard below face,
  # blade pointing DOWN outside the torso. Both fists on the handle.
  var guard_dir=P.normalized839(-up+front*.20+side*.20,-up)
  var guard_palm=head+front*span*.53-side*span*.13-up*span*.14
  var strike=smoothstep(.07,.68,counter) if counter>=0.0 else 0.0
  var recoil=sin(PI*clampf(counter/.20,0.0,1.0)) if counter>=0.0 else 0.0
  var parry_dir=P.normalized839(-side*.88+front*.50-up*.12,front)
  dir=P.normalized839(guard_dir.lerp(parry_dir,strike),-up)
  flat=front.lerp(up,strike*.7)
  palm=guard_palm.lerp(chest-side*span*.37+front*span*.85-up*span*.18,strike)-front*span*.10*recoil
  off_palm=palm-dir*(.19*weapon_scale)
  support=1.0
 else:
  # E: one continuous quick passing cut, not a stationary combo.
  # Both casts use the right hand, reverse merely mirrors the sweep.
  var sweep=smoothstep(.16,.67,p)
  var a=lerpf(-1.05,1.02,sweep) if action==6 else lerpf(1.05,-1.02,sweep)
  dir=P.normalized839(front*cos(a)+side*sin(a)-up*.16,front)
  flat=up
  var reach=lerpf(.62,.96,smoothstep(.02,.48,p))
  palm=rs+P.normalized839(front*.85+side*sin(a)*.64-up*.28,front)*span*reach
  off_palm=ls+side*span*.18-up*span*.80-front*span*.16
 var authored=blade880(dir,flat)
 var blade=Basis(base_blade.get_rotation_quaternion().slerp(authored.get_rotation_quaternion(),weight))
 var target_origin=palm+authored.z*(.045*weapon_scale)
 var origin=base_origin.lerp(target_origin,weight)
 var right_frame=grip_frame880(blade,false)
 skill_arm880(body,sk,mp,right,false,origin-blade.z*(.045*weapon_scale),right_frame,-side,front,1.0)
 # Anchor sword to actual solved palm, even when the requested arc
 # exceeds the imported arm's reach.
 var conv=P.world_basis839(body,sk)
 var actual_frame=conv*sk.get_bone_global_pose(int(mp[11])).basis.orthonormalized()*right.frame
 var actual_palm=P.body_point839(body,sk,int(mp[11]))+actual_frame.y*float(right.length)
 origin=actual_palm+blade.z*(.045*weapon_scale)
 if action==5:
  # Upper fist stays on the pommel end, lower fist near the guard.
  # Inverted blade means the rear grip is above the front grip.
  off_palm=origin-blade.z*(.235*weapon_scale)
  off_frame=grip_frame880(blade,true)
 else:
  var long=P.normalized839(-up-front*.18,-up)
  var width=P.normalized839(side-long*side.dot(long),side)
  off_frame=Basis(width,long,width.cross(long)).orthonormalized()
 skill_arm880(body,sk,mp,left,true,off_palm,off_frame,side,front,weight)
 P.grip839(sk,right,.91)
 P.grip839(sk,left,lerpf(.72,.91 if action==5 else .32,weight))
 sk.force_update_all_bone_transforms()
 return {"blade":blade,"origin":origin,"support":support}

# E flight is visual only: existing dash position, collision and timing
# remain unchanged. Tuck both legs, lead with one, land on the other.
static func flight881(p:float)->float:
 var u=clampf((p-.04)/.76,0.0,1.0)
 return sin(PI*u)

static func dash_legs881(body:Node3D,sk:Skeleton3D,state:Dictionary,p:float,action:int):
 var w=flight881(p)
 if w<.001: return
 var mp:Dictionary=state.map
 var side=P.body_point839(body,sk,int(mp[12]))-P.body_point839(body,sk,int(mp[15]))
 side.y=0.0
 side=P.normalized839(side,Vector3.RIGHT)
 var front=Vector3.BACK
 var up=Vector3.UP
 for j in range(2):
  var thigh=int(mp[12] if j==0 else mp[15])
  var shin=int(mp[13] if j==0 else mp[16])
  var foot=int(mp[14] if j==0 else mp[17])
  var hip=P.body_point839(body,sk,thigh)
  var knee=P.body_point839(body,sk,shin)
  var ankle=P.body_point839(body,sk,foot)
  var span=hip.distance_to(knee)+knee.distance_to(ankle)
  var lead=(j==0) if action==6 else (j==1)
  var step=lerpf(.39,-.12,smoothstep(.45,.80,p)) if lead else lerpf(-.37,.31,smoothstep(.45,.80,p))
  var lateral=side*(1.0 if j==0 else -1.0)
  var goal=hip+front*span*step-up*span*(.60 if lead else .49)+lateral*span*.10
  var pole=hip+front*span*.80+lateral*span*.15
  P.limb839(body,sk,thigh,shin,foot,goal,pole,w)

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
 var offset=Vector3(0.0,float(target.height)-pivot.y,0.0)
 var airborne=action in [6,7] and not dead
 if airborne:
  var flight=flight881(phase)
  offset.y+=.42*flight
  orient=Basis(Vector3.RIGHT,deg_to_rad(13.0)*flight)*orient
 if dead:
  var collapse=smoothstep(.30,.90,float(state.death870))
  offset+=Vector3(float(state.side)*.32*collapse,0.0,.11*collapse)
 holder.transform=Transform3D(orient*base.basis,pivot+orient*(base.origin-pivot)+offset)
 var ids:Array=state.ids870
 for i in range(ids.size()): sk.set_bone_pose_rotation(int(ids[i]),target.q[i])
 sk.force_update_all_bone_transforms()
 if airborne:
  dash_legs881(body,sk,state,phase,action)
 var stroke=action in [0,1,2,3,4,8] and not dead
 var extend=0.0
 var carrier_left=false
 var far_release=0.0
 if stroke:
  var stroke_frames:Array=library870.clips[str(action)]
  var finish:Array=stroke_frames.back()
  carrier_left=float(finish[93])<0.0
  # Reach is enforced before contact, held across the cut and follow-through.
  extend=smoothstep(.10,.30,phase)
  far_release=maxf(absf(float(target.free)),smoothstep(.12,.30,phase)*.98)
  target.free=-far_release if carrier_left else far_release
  state.anatomy_left875=carrier_left
  state.anatomy_extend875=extend
  state.anatomy_free875=far_release
 elif recovering and not dead:
  var decay=1.0-smoothstep(0.0,.85,1.0-float(state.recovery870)/maxf(.01,float(state.recovery_duration870)))
  carrier_left=bool(state.get("anatomy_left875",false))
  extend=float(state.get("anatomy_extend875",0.0))*decay
  far_release=maxf(absf(float(target.free)),float(state.get("anatomy_free875",0.0))*decay)
  target.free=-far_release if carrier_left else far_release
 else:
  state.anatomy_extend875=0.0
  state.anatomy_free875=0.0
 if not dead:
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
 P.grip839(sk,right,lerpf(lerpf(.91,.15,open_right),.15,release))
 P.grip839(sk,left,lerpf(lerpf(.91,.15,open_left),.15,release))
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
 # W and E get a separate spatial arc, including the return to the
 # original stance. No changes to basic/Q/R animation generation.
 var skill_action=action if action in [5,6,7] else -1
 var skill_weight=0.0
 var skill_phase=phase
 var counter=float(info.get("w_counter880",-1.0))
 if skill_action>=0 and not dead:
  skill_weight=smoothstep(0.0,.18,phase)
  if skill_action==5 and counter>=0.0: skill_weight=1.0
  state.skill_action880=skill_action
  state.skill_phase880=phase
  state.skill_counter880=counter
  state.skill_weight880=skill_weight
 elif recovering and not dead and int(state.get("recovery_action870",-1)) in [5,6,7]:
  skill_action=int(state.get("skill_action880",-1))
  skill_phase=float(state.get("skill_phase880",1.0))
  counter=float(state.get("skill_counter880",-1.0))
  skill_weight=float(state.get("skill_weight880",1.0))*(1.0-smoothstep(0.0,.72,1.0-float(state.recovery870)/maxf(.01,float(state.recovery_duration870))))
 if skill_action>=0 and skill_weight>.001 and not dead:
  var new_skill=skill880(body,sk,state,skill_action,skill_phase,counter,skill_weight,blade,origin,scale_weapon)
  blade=new_skill.blade
  origin=new_skill.origin
  signed_free=1.0-float(new_skill.support)
  free_left=signed_free
  free_right=0.0
  state.name="akane_guard" if skill_action==5 else ("akane_dash" if skill_action==6 else "akane_dash_reverse")
 if not dead:
  # No ready-pose replacement, no weapon rotation, no handle translation.
  # The original FK position is the reference for both grip contacts.
  state.reference_blade895=blade
  state.reference_origin895=origin
  var neutral_weight=1.0 if action<0 and not recovering else 0.0
  if recovering and skill_action<0:
   neutral_weight=smoothstep(.65,1.0,1.0-float(state.recovery870)/maxf(.01,float(state.recovery_duration870)))
  if action>=0 and skill_action<0: neutral_weight=1.0-smoothstep(0.0,.16,phase)
  neutral_weight*=1.0-maxf(free_left,free_right)
  # Preserve the authored blade angle and position. Exchange the
  # hand sockets themselves rather than redirecting the sword.
  origin=both_grips892(body,sk,state,blade,origin,scale_weapon,free_left,free_right,neutral_weight>.75)
 if release>0.0:
  var ground=Vector3(float(state.side)*.60,.045,.34)
  var fallen=Basis(Vector3.UP,deg_to_rad(88.0*float(state.side)))
  blade=Basis(blade.get_rotation_quaternion().slerp(fallen.get_rotation_quaternion(),release))
  origin=origin.lerp(ground,release)
 weapon.transform=Transform3D(blade.scaled(Vector3.ONE*scale_weapon),origin)
 state.blade=blade
 state.blade_frame857=blade
 state.tip847=body.to_global(origin+blade.z*1.565*scale_weapon)
 state.grip_error852=maxf(float(state.get("grip_right892",0.0)),float(state.get("grip_left892",0.0)))
 state.support=(1.0-release)*(1.0-absf(signed_free))
 state.support_release877=absf(signed_free)
 state.release_left879=free_left
 state.release_right879=free_right
 state.grip=lerpf(.91,.15,open_right)
 state.off=lerpf(.91,.15,open_left)
 state.backend870="FK_KEYFRAMES"
 m.authored846=state
 return true
