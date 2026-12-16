extends RefCounted
# Akane-specific authored choreography; no downloaded animation data.
# Positions are body-space, +Z forward, anatomical right is -X.
const P=preload("res://scripts/akane_precision839.gd")

static func cleanup846():
 for path in ["user://sol_ual1_cc0.glb","user://sol_ual2_cc0.zip"]:
  if FileAccess.file_exists(path):
   var err=DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
   if err!=OK: push_warning("SOL: old motion cache could not be removed: "+path)

static func initialize(m:Dictionary)->Dictionary:
 var sk:Skeleton3D=m.mesh_skeleton837
 var body:Node3D=m.body
 var names={1:"Hips",2:"Spine",29:"Spine1",3:"Spine2",4:"Neck",5:"Head",25:"LeftShoulder",6:"LeftArm",7:"LeftForeArm",8:"LeftHand",26:"RightShoulder",9:"RightArm",10:"RightForeArm",11:"RightHand",12:"LeftUpLeg",13:"LeftLeg",14:"LeftFoot",27:"LeftToeBase",15:"RightUpLeg",16:"RightLeg",17:"RightFoot",28:"RightToeBase"}
 var mp={}
 for id in names:
  var b=sk.find_bone(names[id])
  if b>=0: mp[id]=b
 for id in [1,2,3,5,6,7,8,9,10,11,12,13,14,15,16,17]:
  if not mp.has(id): return {}
 sk.reset_bone_poses()
 sk.force_update_all_bone_transforms()
 var pts={}
 for id in mp: pts[id]=P.rest_point839(body,sk,int(mp[id]))
 var right=P.hand_info839(body,sk,int(mp[11]),int(mp[10]))
 var left=P.hand_info839(body,sk,int(mp[8]),int(mp[7]))
 var side=signf(pts[9].x-pts[6].x)
 if is_zero_approx(side): side=-1.0
 var rest_conv=P.world_basis839(body,sk).inverse()
 var state={"neutral_basis855":rest_conv.inverse(),"rest_forward853":rest_conv*Vector3.FORWARD,"bend853":{},"map":mp,"rest":pts,"hand_right":right,"hand_left":left,"side":side,"clock":0.0,"kind":-99,"phase":0.0,"action":0,"angles":{},"foot_anchors":{},"move":0.0,"turn":0.0,"fall":0.0}
 state.motion_revision="0.8.67: distinct full-body cuts, transported cutting edge and articulated locomotion"
 print("SOL Akane motion loaded: ",state.motion_revision)
 return state

static func rotation846(body:Node3D,sk:Skeleton3D,idx:int,degrees:Vector3):
 var q=sk.get_bone_rest(idx).basis.orthonormalized().get_rotation_quaternion()
 var rest=sk.get_bone_global_rest(idx).basis.orthonormalized()
 var conv=P.world_basis839(body,sk)
 var a=rest.inverse()*conv.inverse()*Basis.from_euler(degrees*PI/180.0)*conv*rest
 sk.set_bone_pose_rotation(idx,q*a.get_rotation_quaternion())

# Transport the actual bend plane between frames instead of using a
# shortest-arc swing from T-pose every frame (which flips near antipodes).
static func segment_frame853(axis:Vector3,normal:Vector3)->Basis:
 var x=P.normalized839(axis,Vector3.RIGHT)
 var z=P.normalized839(normal-x*normal.dot(x),Vector3.FORWARD)
 var y=z.cross(x).normalized()
 return Basis(x,y,x.cross(y).normalized()).orthonormalized()

static func stable_limb853(body:Node3D,sk:Skeleton3D,state:Dictionary,a:int,b:int,c:int,target:Vector3,pole:Vector3,dt:float):
 var r0=sk.get_bone_global_rest(a)
 var r1=sk.get_bone_global_rest(b)
 var r2=sk.get_bone_global_rest(c)
 var ra=r1.origin-r0.origin
 var rb=r2.origin-r1.origin
 var l1=ra.length()
 var l2=rb.length()
 if minf(l1,l2)<.0001: return
 var p=sk.get_bone_global_pose(a).origin
 var goal=P.local_point839(body,sk,target)
 var axis=P.normalized839(goal-p,ra)
 var is_arm=state.map.has(6) and (a==int(state.map[6]) or a==int(state.map[9]))
 var max_reach=.985 if is_arm else .955
 var d=clampf(p.distance_to(goal),absf(l1-l2)+.002,(l1+l2)*max_reach)
 var end=p+axis*d
 var desired=P.local_point839(body,sk,pole)-p
 desired-=axis*desired.dot(axis)
 if desired.length_squared()<.000001: desired=axis.cross(Vector3.UP)
 if desired.length_squared()<.000001: desired=axis.cross(Vector3.RIGHT)
 desired=desired.normalized()
 var bends:Dictionary=state.bend853
 var conv=P.world_basis839(body,sk)
 var prior_body:Vector3=bends.get(a,conv*desired)
 var axes:Dictionary=state.get("axes854",{})
 var axis_body=conv*axis
 var old_axis:Vector3=axes.get(a,axis_body)
 if old_axis.dot(axis_body)>-.995:
  prior_body=Quaternion(old_axis.normalized(),axis_body.normalized())*prior_body
 var prior=conv.inverse()*prior_body
 prior-=axis*prior.dot(axis)
 if prior.length_squared()<.00001: prior=desired
 prior=prior.normalized()
 var angle=prior.signed_angle_to(desired,axis)
 var max_turn=dt*deg_to_rad(380.0 if is_arm else 220.0)
 var bend=prior.rotated(axis,clampf(angle,-max_turn,max_turn)).normalized()
 bends[a]=conv*bend
 axes[a]=axis_body
 state.axes854=axes
 var along=(l1*l1+d*d-l2*l2)/(2.0*d)
 var elbow=p+axis*along+bend*sqrt(maxf(0.0,l1*l1-along*along))
 var normal=axis.cross(bend).normalized()
 var rest_normal=ra.cross(rb)
 if rest_normal.length_squared()<l1*l1*l2*l2*.0025:
  var fwd:Vector3=state.rest_forward853
  rest_normal=ra.cross(fwd)
 if rest_normal.length_squared()<.000001: rest_normal=ra.cross(Vector3.UP)
 rest_normal=rest_normal.normalized()
 var upper=segment_frame853(elbow-p,normal)*segment_frame853(ra,rest_normal).inverse()*r0.basis.orthonormalized()
 var lower=segment_frame853(end-elbow,normal)*segment_frame853(rb,rest_normal).inverse()*r1.basis.orthonormalized()
 P.set_global_basis839(sk,a,upper)
 P.set_global_basis839(sk,b,lower)

static func floor853(body:Node3D,sk:Skeleton3D,holder:Node3D,mp:Dictionary,weapon:Node3D,state:Dictionary,dt:float,dead:bool):
 # Contact proxies for heels/toes and body segments. Only correct
 # penetration; keep a supported final rest and avoid floor oscillation.
 var min_y=INF
 var ids=[14,17,27,28]
 if dead: ids+=[1,3,5,6,9,12,13,15,16]
 for id in ids:
  if not mp.has(id): continue
  var p=P.body_point839(body,sk,int(mp[id]))
  var radius=.008 if id in [27,28] else (.075 if id in [14,17] else (.14 if id in [1,3,5] else .075))
  min_y=minf(min_y,p.y-radius)
 var target=maxf(0.0,-min_y) if is_finite(min_y) else 0.0
 if dead and float(state.fall)>.80 and is_finite(min_y): target=clampf(-min_y,-.20,.70)
 var old=float(state.get("floor853",0.0))
 var dy=lerpf(old,target,1.0-exp(-dt*18.0))
 if dead and target>old: dy=maxf(target,dy)
 state.floor853=dy
 holder.position.y+=dy
 weapon.position.y+=dy
 if state.has("tip847"): state.tip847=body.to_global(body.to_local(state.tip847)+Vector3.UP*dy)
 sk.force_update_all_bone_transforms()

static func foot846(body:Node3D,sk:Skeleton3D,mp:Dictionary,ids:Array,target:Vector3,pitch:float,yaw:float,state:Dictionary,dt:float,turn:Basis):
 var a:int=mp[ids[0]]
 var b:int=mp[ids[1]]
 var c:int=mp[ids[2]]
 var hip=P.body_point839(body,sk,a)
 stable_limb853(body,sk,state,a,b,c,target,hip+turn*Vector3(0,-.30,.85),dt)
 var conv=P.world_basis839(body,sk)
 var rest=sk.get_bone_global_rest(c).basis.orthonormalized()
 var neutral:Basis=state.neutral_basis855
 var rot=conv.inverse()*turn*Basis.from_euler(Vector3(pitch,yaw,0))*neutral
 P.set_global_basis839(sk,c,rot*rest)
 if mp.has(ids[3]):
  rotation846(body,sk,int(mp[ids[3]]),Vector3(-rad_to_deg(pitch)*.60,0,0))

static func action846(kind:int,variant:int,reverse:bool)->int:
 match kind:
  0: return 4 if reverse else 3
  1: return 5
  2: return 7 if reverse else 6
  3: return 8
  4: return 9
  5: return posmod(variant,3)
 return -1

# Original two-handed kenjutsu choreography. Every combat pose drives one
# rigid hilt, with front and rear grip contacts solved together.
# t, hip yaw, chest yaw, pitch, roll, shared grip center (arm lengths),
# azimuth/elevation/edge roll, root offset (leg lengths), left/right footprints.
static func k852(t:float,h:float,c:float,p:float,r:float,g:Vector3,b:Vector3,root:Vector3,l:Vector3,rr:Vector3)->Array:
 return [t,h,c,p,r,g,b,root,l,rr]

# New original choreography, not a rescale of the previous clips.
# Each row describes a specific whole-body pose and independent footprints.
# Front/rear hand positions are solved from the same rigid katana hilt.
static func guard852()->Array:
 return k852(0.,4.,2.,2.,0.,Vector3(.045,-.70,.59),Vector3(0,34,-90),Vector3(0,-.065,0),Vector3(-.045,0,.12),Vector3(.045,0,-.13))

static func guard_side867(ready:float)->Array:
 var pose=guard852()
 var g:Vector3=pose[5]
 var b:Vector3=pose[6]
 g.x=absf(g.x)*ready
 b.x=0.0
 pose[1]=4.0*ready
 pose[2]=2.0*ready
 pose[5]=g
 pose[6]=b
 return pose

static func keys852(action:int)->Array:
 var g=guard852()
 var lf=Vector3(-.10,0,.42)
 var rb=Vector3(.10,0,-.29)
 var lb=Vector3(-.10,0,-.29)
 var rf=Vector3(.10,0,.42)
 var end=g.duplicate()
 end[0]=1.0
 match action:
  0,1,2,3,4:
   return [g,end] # Driven by the continuous authored strike below.
  5: # W: compact diagonal block, absorb impact through the rear leg.
   return [g,
    k852(.16,-17,-8,6,2,Vector3(.06,-.19,.73),Vector3(-40,73,20),Vector3(-.015,-.09,.02),Vector3(-.16,0,.18),Vector3(.14,0,-.25)),
    k852(.31,-12,8,13,-1,Vector3(.12,-.22,.77),Vector3(-67,48,12),Vector3(-.01,-.16,-.06),Vector3(-.16,0,.18),Vector3(.14,0,-.25)),
    k852(.53,-10,5,9,0,Vector3(.08,-.17,.70),Vector3(-59,55,12),Vector3(-.01,-.12,-.03),Vector3(-.16,0,.18),Vector3(.14,0,-.25)),
    k852(.75,-12,5,5,0,Vector3(.05,-.38,.62),Vector3(-25,69,6),Vector3(0,-.07,0),Vector3(-.10,0,.15),Vector3(.10,0,-.18)),end]
  6,7:
   return [g,end] # Driven by the continuous authored strike below.
  8: # R: open into a low pivot, both feet and blade rotate around the pelvis.
   var sl=Vector3(-.105,0,.10)
   var sr=Vector3(.105,0,-.10)
   return [g,
    k852(.12,-25,-28,12,4,Vector3(.46,-.15,.37),Vector3(107,28,0),Vector3(0,-.10,0),Vector3(-.11,.045,.17),sr),
    k852(.27,-9,-17,13,2,Vector3(.36,-.14,.89),Vector3(58,12,0),Vector3(0,-.12,0),sl,Vector3(.11,.065,-.10)),
    k852(.43,5,6,11,-2,Vector3(.05,-.14,1.13),Vector3(12,0,0),Vector3(0,-.10,0),Vector3(-.11,.065,.10),sr),
    k852(.58,11,12,11,-3,Vector3(-.07,-.17,1.12),Vector3(-9,-3,0),Vector3(0,-.10,0),sl,Vector3(.11,.065,-.10)),
    k852(.72,28,28,14,-4,Vector3(-.46,-.27,.80),Vector3(-61,-10,0),Vector3(0,-.14,0),sl,sr),
    k852(.87,38,30,12,-3,Vector3(-.60,-.46,.48),Vector3(-96,-25,0),Vector3(0,-.11,0),sl,sr),
    k852(1.0,28,21,7,-2,Vector3(-.34,-.59,.45),Vector3(-50,29,0),Vector3(0,-.06,0),g[8],g[9])]
  9: # Focus: bring blade upright in front of eyes, then lower to ready.
   return [g,
    k852(.17,-9,6,3,0,Vector3(.02,-.35,.54),Vector3(10,78,0),Vector3(0,-.065,0),Vector3(-.08,0,.11),Vector3(.08,0,-.11)),
    k852(.38,-3,3,-3,0,Vector3(.01,.04,.48),Vector3(2,87,0),Vector3(0,-.04,0),Vector3(-.08,0,.11),Vector3(.08,0,-.11)),
    k852(.73,-3,3,-3,0,Vector3(.01,.04,.48),Vector3(2,87,0),Vector3(0,-.04,0),Vector3(-.08,0,.11),Vector3(.08,0,-.11)),
    k852(.87,-8,5,1,0,Vector3(.035,-.42,.51),Vector3(8,79,0),Vector3(0,-.04,0),g[8],g[9]),end]
 return [g,end]

static func mirror852(v:Vector3,side:float)->Vector3:
 return Vector3(v.x*side,v.y,v.z)

# Continuous monotone cubic interpolation: no stop at every key and no
# overshoot past the authored wrist/foot position. Time is nonuniform.
static func tangent856(a:float,b:float)->float:
 if a*b<=0.0: return 0.0
 return 2.0*a*b/(a+b)

static func channel856(x0:float,x1:float,x2:float,x3:float,t0:float,t1:float,t2:float,t3:float,u:float,first:bool,last:bool)->float:
 var d=(x2-x1)/maxf(.0001,t2-t1)
 var m1=0.0 if first else tangent856((x1-x0)/maxf(.0001,t1-t0),d)
 var m2=0.0 if last else tangent856(d,(x3-x2)/maxf(.0001,t3-t2))
 var u2=u*u
 var u3=u2*u
 var span=t2-t1
 return (2.0*u3-3.0*u2+1.0)*x1+(u3-2.0*u2+u)*span*m1+(-2.0*u3+3.0*u2)*x2+(u3-u2)*span*m2

static func sample852(keys:Array,t:float)->Array:
 t=clampf(t,0.0,1.0)
 for j in range(1,keys.size()):
  var a:Array=keys[j-1]
  var b:Array=keys[j]
  if t>float(b[0]): continue
  var before:Array=keys[maxi(0,j-2)]
  var after:Array=keys[mini(keys.size()-1,j+1)]
  var t0=float(before[0])
  var t1=float(a[0])
  var t2=float(b[0])
  var t3=float(after[0])
  var u=clampf((t-t1)/maxf(.001,t2-t1),0.0,1.0)
  var first=j==1
  var last=j==keys.size()-1
  var out=[t]
  for i in range(1,5):
   out.append(channel856(float(before[i]),float(a[i]),float(b[i]),float(after[i]),t0,t1,t2,t3,u,first,last))
  for i in range(5,10):
   var av:Vector3=a[i]
   var bv:Vector3=b[i]
   var cv:Vector3=before[i]
   var dv:Vector3=after[i]
   var v=Vector3.ZERO
   for axis in range(3):
    v[axis]=channel856(cv[axis],av[axis],bv[axis],dv[axis],t0,t1,t2,t3,u,first,last)
   out.append(v)
  return out
 return keys[-1].duplicate()

static func basis852(angles:Vector3,side:float,turn:Basis)->Basis:
 var az=deg_to_rad(angles.x)
 var el=deg_to_rad(angles.y)
 var z=Vector3(side*sin(az)*cos(el),sin(el),cos(az)*cos(el)).normalized()
 var x=Vector3(side*cos(az),0,-sin(az)).normalized()
 x=x.rotated(z,deg_to_rad(angles.z))
 return turn*Basis(x,z.cross(x).normalized(),z).orthonormalized()

# Rigid two-contact sword solving. The intersection of the arm reach spheres
# determines one shared hilt, never two unrelated hand trajectories.
static func spin855(p:float)->float:
 return TAU*smoothstep(.08,.80,p)

static func stroke855(action:int,p:float)->float:
 if action not in [0,1,2,3,4,6,7,8]: return 0.0
 return smoothstep(.24,.43,p)*(1.0-smoothstep(.68,.86,p))

static func shoulder855(body:Node3D,sk:Skeleton3D,mp:Dictionary,id:int,arm:int,dir:Vector3,amount:float):
 if not mp.has(id) or amount<=.001: return
 var a:int=mp[id]
 var b:int=mp[arm]
 if sk.get_bone_parent(b)!=a: return
 var p=sk.get_bone_global_pose(a).origin
 var v=sk.get_bone_global_pose(b).origin-p
 if v.length_squared()<.000001: return
 var local=P.world_basis839(body,sk).inverse()*dir
 var goal=v.normalized()+local.normalized()*.72*amount
 P.swing839(sk,a,v,goal,1.0)

# Solve the lead-arm extension geometrically, not with a reach multiplier.
# Hilt is on the front-hand reachable sphere; choose the nearest feasible
# point inside the rear-hand sphere or on their common intersection circle.
static func extended_hilt856(desired:Vector3,c_r:Vector3,c_l:Vector3,rr:float,lr:float,fallback:Vector3,forward:Vector3)->Vector3:
 var axis=c_l-c_r
 var dist=axis.length()
 var wish=P.normalized839(desired-c_r,forward)
 if dist<.0001: return c_r+wish*minf(rr,lr)
 if dist>rr+lr or rr>dist+lr: return fallback
 var candidate=c_r+wish*rr
 if candidate.distance_to(c_l)<=lr: return candidate
 if lr>dist+rr: return candidate
 axis/=dist
 var along=clampf((rr*rr-lr*lr+dist*dist)/(2.0*dist),-rr,rr)
 var radius=sqrt(maxf(0.0,rr*rr-along*along))
 var center=c_r+axis*along
 var radial=desired-center
 radial-=axis*radial.dot(axis)
 if radial.length_squared()<.000001:
  radial=forward-axis*forward.dot(axis)
 if radial.length_squared()<.000001: return fallback
 return center+radial.normalized()*radius

# Transport blade direction first, then twist around its moving axis.
static func transported_blade857(state:Dictionary,target:Basis,dt:float,spinning:bool,delta_turn:float,stroke:float)->Basis:
 var previous:Basis=state.get("blade_frame857",target)
 if spinning: previous=Basis(Vector3.UP,delta_turn)*previous
 var aim_q=Quaternion(previous.z,target.z)
 var angle=previous.z.angle_to(target.z)
 var weight=minf(1.0-exp(-dt*75.0),deg_to_rad(lerpf(700.0,1900.0,stroke))*dt/maxf(.0001,angle))
 var z=(Quaternion.IDENTITY.slerp(aim_q,weight)*previous.z).normalized()
 var x=Quaternion(previous.z,z)*previous.x
 var desired=target.x-z*target.x.dot(z)
 if desired.length_squared()>.00001:
  var twist=x.signed_angle_to(desired.normalized(),z)
  var prior=float(state.get("blade_twist857",0.0))
  if absf(twist)>3.05 and absf(prior)>.01 and signf(twist)!=signf(prior):
   twist=signf(prior)*absf(twist)
  var move=clampf(twist,-deg_to_rad(lerpf(550.0,1500.0,stroke))*dt,deg_to_rad(lerpf(550.0,1500.0,stroke))*dt)
  x=x.rotated(z,move)
  state.blade_twist857=move
 var result=Basis(x,z.cross(x).normalized(),z).orthonormalized()
 state.blade_frame857=result
 return result

# Blade orientation derives from the same complete authored pose track.
static func strike_basis862(action:int,p:float,side:float,turn:Basis)->Basis:
 var keys=keys852(action)
 var sample=sample852(keys,p)
 var blade=basis852(sample[6],side,turn)
 if action not in [0,1,2,3,4,6,7,8]: return blade
 var u=clampf(p,.285,.755)
 var pa=maxf(.25,u-.025)
 var pb=minf(.79,u+.025)
 var a=sample852(keys,pa)
 var b=sample852(keys,pb)
 var ta=turn
 var tb=turn
 if action==8:
  ta=turn*Basis(Vector3.UP,spin855(pa)-spin855(p))
  tb=turn*Basis(Vector3.UP,spin855(pb)-spin855(p))
 var ga:Vector3=a[5]
 var gb:Vector3=b[5]
 var ba=basis852(a[6],side,ta)
 var bb=basis852(b[6],side,tb)
 var tangent=tb*mirror852(gb,side)*.48+bb.z*.96-ta*mirror852(ga,side)*.48-ba.z*.96
 var projected=tangent-blade.z*tangent.dot(blade.z)
 if projected.length_squared()<.000001: return blade
 var cutting_x=-projected.normalized()
 var desired=Basis(cutting_x,blade.z.cross(cutting_x).normalized(),blade.z).orthonormalized()
 var influence=smoothstep(.06,.22,p)*(1.0-smoothstep(.84,1.0,p))
 return Basis(blade.get_rotation_quaternion().slerp(desired.get_rotation_quaternion(),influence))

static func edge854(angles:Vector3,grip:Vector3,action:int,p:float,side:float,turn:Basis)->Basis:
 return strike_basis862(action,p,side,turn)

# Independent palm pronation while preserving both grip contact points.
static func palm_axis857(state:Dictionary,id:int,base_long:Vector3,z:Vector3,reach:Vector3,dt:float)->Vector3:
 var desired=reach-z*reach.dot(z)
 var wanted=0.0
 if desired.length_squared()>.00001:
  wanted=clampf(base_long.signed_angle_to(desired.normalized(),z),-1.10,1.10)
 var angles:Dictionary=state.get("palm_roll857",{})
 var old=float(angles.get(id,wanted))
 var roll=move_toward(old,wanted,deg_to_rad(540.0)*dt)
 angles[id]=roll
 state.palm_roll857=angles
 return base_long.rotated(z,roll).normalized()

# Rotate the forearm about its own long axis without moving the wrist.
static func forearm_roll857(sk:Skeleton3D,state:Dictionary,forearm:int,hand:int,hand_info:Dictionary,target:Basis,dt:float):
 var a=sk.get_bone_global_pose(forearm)
 var b=sk.get_bone_global_pose(hand)
 var axis=P.normalized839(b.origin-a.origin,Vector3.UP)
 var frame:Basis=hand_info.frame
 var current=b.basis.orthonormalized()*frame
 var wanted=target*frame
 var sine=0.0
 var cosine=0.0
 for i in range(3):
  var u=current[i]-axis*current[i].dot(axis)
  var v=wanted[i]-axis*wanted[i].dot(axis)
  sine+=axis.dot(u.cross(v))
  cosine+=u.dot(v)
 var twists:Dictionary=state.get("forearm_roll857",{})
 var old=float(twists.get(forearm,0.0))
 var angle=old
 if sine*sine+cosine*cosine>.0025:
  angle=clampf(atan2(sine,cosine),-1.35,1.35)
 var smooth=move_toward(old,angle,deg_to_rad(420.0)*dt)
 twists[forearm]=smooth
 state.forearm_roll857=twists
 P.set_global_basis839(sk,forearm,Basis(axis,smooth*.72)*a.basis.orthonormalized())

# Separate the two anatomical grip modes; never swap the hands on the hilt.
static func crossed859(action:int,p:float)->float:
 if action not in [1,4,7]: return 0.0
 return smoothstep(.08,.34,p)*(1.0-smoothstep(.70,.97,p))

# Choose a palm orientation around the hilt without losing contact.
# The crossed pose places the forward right arm above the rear left arm.
# Palm longitudinal axes are independently transported around the sword.
static func grip_axis859(state:Dictionary,id:int,base_long:Vector3,z:Vector3,desired:Vector3,dt:float)->Vector3:
 var wanted=desired-z*desired.dot(z)
 if wanted.length_squared()<.00001: wanted=base_long
 wanted=wanted.normalized()
 var axes:Dictionary=state.get("grip_axes859",{})
 var old_zs:Dictionary=state.get("grip_zs859",{})
 var old:Vector3=axes.get(id,wanted)
 var old_z:Vector3=old_zs.get(id,z)
 if old_z.dot(z)>-.995: old=Quaternion(old_z,z)*old
 old-=z*old.dot(z)
 old=P.normalized839(old,wanted)
 var turn_angle=old.signed_angle_to(wanted,z)
 var result=old.rotated(z,clampf(turn_angle,-deg_to_rad(630.0)*dt,deg_to_rad(630.0)*dt)).normalized()
 axes[id]=result
 old_zs[id]=z
 state.grip_axes859=axes
 state.grip_zs859=old_zs
 return result

static func elbow_track862(action:int,p:float,front:bool)->Vector3:
 var a=Vector3(.54,-.75,.10) if front else Vector3(-.54,-.75,.10)
 var b=a
 var c=a
 match action:
  0:
   a=Vector3(.68,-.32,.22) if front else Vector3(-.37,-.72,.20)
   b=Vector3(.48,-.22,.86) if front else Vector3(-.32,-.64,.59)
   c=Vector3(.06,-.83,.42) if front else Vector3(-.82,-.41,.19)
  3:
   a=Vector3(.95,.08,-.18) if front else Vector3(-.42,-.35,.67)
   b=Vector3(.45,-.28,.76) if front else Vector3(-.26,-.70,.49)
   c=Vector3(.18,-.82,.43) if front else Vector3(-.72,-.48,.12)
  1:
   a=Vector3(-.20,-.72,.43) if front else Vector3(.38,-.80,.06)
   b=Vector3(-.38,-.21,.88) if front else Vector3(.42,-.60,.47)
   c=Vector3(.77,-.36,.40) if front else Vector3(.04,-.62,.65)
  4:
   a=Vector3(-.32,-.48,.80) if front else Vector3(.58,-.72,.08)
   b=Vector3(-.33,.18,.77) if front else Vector3(.33,-.69,.45)
   c=Vector3(.70,.28,.42) if front else Vector3(.09,-.28,.78)
  2,6:
   a=Vector3(.90,-.28,.04) if front else Vector3(-.28,-.64,.57)
   b=Vector3(.48,-.28,.79) if front else Vector3(-.34,-.65,.55)
   c=Vector3(.12,-.82,.39) if front else Vector3(-.80,-.42,.13)
  7:
   a=Vector3(-.26,-.48,.75) if front else Vector3(.21,-.78,.33)
   b=Vector3(-.29,.03,.84) if front else Vector3(.29,-.70,.43)
   c=Vector3(.70,-.32,.55) if front else Vector3(.11,-.68,.61)
  5:
   a=Vector3(.50,-.61,.42) if front else Vector3(-.50,-.66,.38)
   b=a
   c=a
  8:
   a=Vector3(.70,-.32,.47) if front else Vector3(-.47,-.55,.50)
   b=Vector3(.42,-.44,.76) if front else Vector3(-.42,-.56,.56)
   c=Vector3(.25,-.67,.51) if front else Vector3(-.65,-.55,.26)
 var v=a.lerp(b,smoothstep(.23,.53,p)).lerp(c,smoothstep(.53,.91,p))
 return v.normalized()

static func feasible_hilt863(desired:Vector3,previous:Vector3,rs:Vector3,ls:Vector3,off_r:Vector3,off_l:Vector3,rl:float,ll:float,forward:Vector3,dt:float)->Vector3:
 var r=rs-off_r
 var l=ls-off_l
 var rr=rl*.979
 var lr=ll*.979
 var cr=previous.lerp(desired,1.0-exp(-dt*95.0))
 var plane=maxf(r.dot(forward)+rl*.14,l.dot(forward)+ll*.14)
 # If both reach balls do not support the requested plane, reduce it
 # continuously to the largest feasible forward reach, not a hard snap.
 var best=cr
 var best_error=INF
 for pass_id in range(3):
  var floor_value=plane-minf(rl,ll)*.10*float(pass_id)
  var x=cr
  for iteration in range(24):
   x=r+(x-r).limit_length(rr)
   x=l+(x-l).limit_length(lr)
   x+=forward*maxf(0.0,floor_value-x.dot(forward))
  var error=maxf(0.0,x.distance_to(r)-rr)+maxf(0.0,x.distance_to(l)-lr)
  if error<best_error:
   best=x
   best_error=error
  if error<.00005: break
 for iteration in range(12):
  best=r+(best-r).limit_length(rr)
  best=l+(best-l).limit_length(lr)
 return best

static func two_hands852(body:Node3D,sk:Skeleton3D,mp:Dictionary,state:Dictionary,m:Dictionary,weapon:Node3D,g:Vector3,blade:Basis,turn:Basis,side:float,dt:float,stroke:float,crossed:float,action:int,phase:float):
 var right:Dictionary=state.hand_right
 var left:Dictionary=state.hand_left
 var reach_dir=P.normalized839(turn*mirror852(Vector3(g.x,g.y*.55,maxf(.48,g.z)),side),turn*Vector3(0,0,1))
 # The leading shoulder follows its own side of the sword. On reverse
 # cuts the right shoulder reaches across and above the left.
 var right_dir=P.normalized839(reach_dir+turn*Vector3(-side*.42,.18,.12)*crossed,reach_dir)
 var left_dir=P.normalized839(reach_dir+turn*Vector3(side*.35,-.10,.14)*crossed,reach_dir)
 var previous_shoulder_r:Vector3=state.get("shoulder_r863",right_dir)
 var previous_shoulder_l:Vector3=state.get("shoulder_l863",left_dir)
 right_dir=P.normalized839(previous_shoulder_r.lerp(right_dir,1.0-exp(-dt*25.0)),right_dir)
 left_dir=P.normalized839(previous_shoulder_l.lerp(left_dir,1.0-exp(-dt*25.0)),left_dir)
 state.shoulder_r863=right_dir
 state.shoulder_l863=left_dir
 var shoulder_drive=maxf(stroke,crossed)
 if action in [0,1,2,3,4]: shoulder_drive=maxf(shoulder_drive,.85*smoothstep(0.0,.25,phase)*(1.0-.25*smoothstep(.80,1.0,phase)))
 var shoulder_weight=lerpf(float(state.get("shoulder_weight863",0.0)),shoulder_drive,1.0-exp(-dt*28.0))
 state.shoulder_weight863=shoulder_weight
 shoulder855(body,sk,mp,26,9,right_dir,shoulder_weight)
 shoulder855(body,sk,mp,25,6,left_dir,shoulder_weight*.88)
 sk.force_update_all_bone_transforms()
 var rs=P.body_point839(body,sk,int(mp[9]))
 var ls=P.body_point839(body,sk,int(mp[6]))
 var rl=rs.distance_to(P.body_point839(body,sk,int(mp[10])))+P.body_point839(body,sk,int(mp[10])).distance_to(P.body_point839(body,sk,int(mp[11])))
 var ll=ls.distance_to(P.body_point839(body,sk,int(mp[7])))+P.body_point839(body,sk,int(mp[7])).distance_to(P.body_point839(body,sk,int(mp[8])))
 var scale_weapon=clampf(float(right.length)/.085,.57,.73)
 m.weapon_scale841=scale_weapon
 # Mesh grip spans z=-.29 to +.047. Front palm -0.045, rear -0.225.
 var gap=.19*scale_weapon
 var z=blade.z
 var base_long=P.normalized839(-blade.y,Vector3.DOWN)
 var cr=(rs+ls)*.5+turn*mirror852(g,side)*minf(rl,ll)
 var desired=cr
 # During the crossed interval the front wrist turns over and the rear
 # wrist turns underneath, using different palm normals.
 var rr_dir=desired+z*gap*.5-rs
 var lr_dir=desired-z*gap*.5-ls
 var right_roll=turn*Vector3(-side*.20,.35,.36)
 var left_roll=turn*Vector3(side*.22,-.30,.40)
 var right_wanted=P.normalized839(rr_dir,base_long).lerp(base_long,.22).lerp(P.normalized839(rr_dir+right_roll,base_long),crossed*.68)
 var left_wanted=P.normalized839(lr_dir,base_long).lerp(base_long,.22).lerp(P.normalized839(lr_dir+left_roll,base_long),crossed*.68)
 # Solve a shared wrap around the hilt, with the index side of BOTH
 # hands facing the blade. Opposed palm directions keep wrists separated.
 var right_proj=right_wanted-z*right_wanted.dot(z)
 var left_proj=left_wanted-z*left_wanted.dot(z)
 var common=right_proj-left_proj
 var wrap=P.normalized839(common,base_long)
 var nominal=base_long
 var previous_axis:Vector3=state.get("wrap861",nominal)
 var previous_z:Vector3=state.get("wrap_z861",z)
 if previous_z.dot(z)>-.995: previous_axis=Quaternion(previous_z,z)*previous_axis
 if previous_axis.dot(nominal)<0.0: nominal=-nominal
 if wrap.dot(nominal)<0.0: wrap=-wrap
 var roll=clampf(nominal.signed_angle_to(wrap,z),-.38,.38)
 var long_r=grip_axis859(state,11,nominal,z,nominal.rotated(z,roll),dt)
 var long_l=-long_r
 state.wrap861=long_r
 state.wrap_z861=z
 var off_r=z*gap*.5-long_r*float(right.length)
 var off_l=-z*gap*.5-long_l*float(left.length)
 # Project the shared hilt into both reachable volumes. This is solved
 # before either arm is posed, so the hands cannot drift apart.
 var previous:Vector3=state.get("hilt857",desired)
 var forward=P.normalized839(turn*Vector3(0,0,1),Vector3(0,0,1))
 if action in [0,1,2,3,4]:
  var chest_side=P.normalized839(rs-ls,Vector3.RIGHT*side)
  var chest_forward=P.normalized839(chest_side.cross(Vector3.UP)*side,forward)
  forward=P.normalized839(forward.lerp(chest_forward,.84),forward)
 cr=feasible_hilt863(desired,previous,rs,ls,off_r,off_l,rl,ll,forward,dt)
 state.hilt857=cr
 state.front_reach856=(cr+off_r-rs).length()/maxf(.001,rl)
 state.rear_reach856=(cr+off_l-ls).length()/maxf(.001,ll)
 var wrist_r=cr+off_r
 var wrist_l=cr+off_l
 # The elbow lanes are keyed alongside each attack, including the
 # reverse-cut crossing. The hands follow a fixed hilt, not arbitrary IK.
 var r_target=turn*mirror852(elbow_track862(action,phase,true),side)
 var l_target=turn*mirror852(elbow_track862(action,phase,false),side)
 var r_prev:Vector3=state.get("right_elbow863",r_target)
 var l_prev:Vector3=state.get("left_elbow863",l_target)
 var r_lane=P.normalized839(r_prev.lerp(r_target,1.0-exp(-dt*22.0)),r_target)
 var l_lane=P.normalized839(l_prev.lerp(l_target,1.0-exp(-dt*22.0)),l_target)
 state.right_elbow863=r_lane
 state.left_elbow863=l_lane
 var pole_r=rs+r_lane*rl
 var pole_l=ls+l_lane*ll
 state.cross_grip859=crossed
 stable_limb853(body,sk,state,int(mp[9]),int(mp[10]),int(mp[11]),wrist_r,pole_r,dt)
 stable_limb853(body,sk,state,int(mp[6]),int(mp[7]),int(mp[8]),wrist_l,pole_l,dt)
 var conv=P.world_basis839(body,sk).inverse()
 var fr=Basis(z,long_r,z.cross(long_r).normalized()).orthonormalized()
 var fl=Basis(z,long_l,z.cross(long_l).normalized()).orthonormalized()
 var target_r=conv*fr*right.frame.inverse()
 var target_l=conv*fl*left.frame.inverse()
 forearm_roll857(sk,state,int(mp[10]),int(mp[11]),right,target_r,dt)
 forearm_roll857(sk,state,int(mp[7]),int(mp[8]),left,target_l,dt)
 P.set_global_basis839(sk,int(mp[11]),target_r)
 P.set_global_basis839(sk,int(mp[8]),target_l)
 sk.force_update_all_bone_transforms()
 var palm_r=P.body_point839(body,sk,int(mp[11]))+long_r*float(right.length)
 var palm_l=P.body_point839(body,sk,int(mp[8]))+long_l*float(left.length)
 var origin=(palm_r+palm_l)*.5+z*(.14*scale_weapon)
 state.grip_front853=-.045
 state.grip_rear853=-.235
 weapon.transform=Transform3D(blade.scaled(Vector3.ONE*scale_weapon),origin)
 state.tip847=body.to_global(origin+z*(1.565*scale_weapon))
 state.blade=blade
 state.grip=.91
 state.off=.91
 state.support=1.0
 state.grip_error852=maxf(palm_r.distance_to(origin+z*(-.045*scale_weapon)),palm_l.distance_to(origin+z*(-.235*scale_weapon)))
 P.grip839(sk,right,.91)
 P.grip839(sk,left,.91)
 sk.force_update_all_bone_transforms()

# Foot phase: heel contact -> full support -> toe push -> swing.
# Distinct walk/run tracks have continuous endpoint velocity.
static func walk_foot857(phase:float,duty:float,stride:float,side:float,run:float)->Vector3:
 var lane=side*lerpf(.022,.012,run)
 if phase<duty:
  var u=phase/duty
  var heel=lerpf(.010,.020,run)*(1.0-smoothstep(0.0,.17,u))
  var toe=lerpf(.031,.074,run)*smoothstep(.63,1.0,u)
  return Vector3(lane,heel+toe,lerpf(stride,-stride,u))
 var u=clampf((phase-duty)/(1.0-duty),0.0,1.0)
 var u2=u*u
 var u3=u2*u
 var tangent=-2.0*stride*(1.0-duty)/maxf(.01,duty)
 var z=(2.0*u3-3.0*u2+1.0)*(-stride)+(u3-2.0*u2+u)*tangent+(-2.0*u3+3.0*u2)*stride+(u3-u2)*tangent
 var arch=sin(PI*u)
 var folded=pow(arch,2.0)*(1.0+.28*sin(PI*2.0*u))
 var lift=lerpf(.090,.235,run)*folded+lerpf(lerpf(.031,.074,run),lerpf(.010,.020,run),smoothstep(0.0,1.0,u))
 return Vector3(lane+side*.023*arch*arch,lift,z)

static func walk_pitch857(phase:float,duty:float,run:float)->float:
 if phase<duty:
  var u=phase/duty
  return lerpf(-.22,0.0,smoothstep(0.0,.19,u))+lerpf(.40,.64,run)*smoothstep(.59,1.0,u)
 var u=(phase-duty)/(1.0-duty)
 var release=lerpf(.40,.64,run)
 var flex=lerpf(release,.10,smoothstep(0.0,.35,u))
 return lerpf(flex,-.22,smoothstep(.37,1.0,u))

static func gait_body862(gait:float,run:float)->Array:
 var phase=fposmod(gait/TAU,1.0)
 var a=sin(gait)
 var b=sin(gait-PI*.27)
 var rise=-cos(gait*2.0)
 var walk_hips=Vector3(6.0*a,2.2*b,3.0*a)
 var run_hips=Vector3(10.5*a,4.2*b,4.4*a)
 var walk_root=Vector3(.035*b,-.050+.025*rise,.009*sin(gait*2.0))
 var run_root=Vector3(.045*b,-.103+.048*rise,.022*sin(gait*2.0))
 return [walk_hips.lerp(run_hips,run),walk_root.lerp(run_root,run),phase]

# Original coordinated sword choreography. A single curve owns hilt,
# blade, hips and shoulders. No separate sweep overlay or reverse recoil.
# Each spec: blade azimuth and elevation at chamber and finish,
# hilt height at both endpoints, reach at both endpoints, pelvis yaw,
# forward lean, lateral stance, step height, stance lowering.
static func cut_spec865(action:int)->Array:
 match action:
  0: return [54.0,-103.0,21.0,-27.0,-.44,-.32,-.84,.84,54.0,20.0,.17,.061,.19,0]
  1: return [-62.0,112.0,-10.0,-15.0,-.69,-.67,-.66,.87,57.0,15.0,.19,.047,.21,1]
  2: return [82.0,-127.0,16.0,-29.0,-.49,-.24,-.86,.91,68.0,27.0,.24,.085,.27,2]
  3: return [112.0,-137.0,-3.0,-3.0,-.59,-.59,-.59,.94,75.0,27.0,.27,.09,.29,3]
  4: return [-112.0,137.0,-3.0,-3.0,-.59,-.59,-.59,.94,75.0,27.0,.27,.09,.29,4]
  6: return [117.0,-121.0,-10.0,-20.0,-.14,-.43,-.50,.84,43.0,25.0,.16,.10,.15,6]
  7: return [-121.0,121.0,-15.0,10.0,-.12,-.44,-.34,.84,43.0,22.0,.16,.10,.15,7]
 return []

static func cut_direction867(spec:Array,entry:Basis,side:float)->float:
 var yaw=rad_to_deg(atan2(side*entry.z.x,entry.z.z))
 if int(spec[13]) in [0,1,2] and absf(yaw)>18.0:
  return signf(yaw)
 return signf(float(spec[0]))

static func is_cut865(action:int)->bool:
 return action in [0,1,2,3,4,6,7]

static func sweep865(p:float)->float:
 return smoothstep(0.0,1.0,clampf(p,0.0,1.0))

static func attack_phase864(action:int,p:float)->float:
 return p

static func step864(a:Vector3,b:Vector3,p:float,start:float,finish:float,height:float)->Vector3:
 var u=clampf((p-start)/maxf(.001,finish-start),0.0,1.0)
 var v=a.lerp(b,smoothstep(0.0,1.0,u))
 v.y+=height*pow(sin(PI*u),2.0)
 return v

static func bezier866(a:Vector3,b:Vector3,c:Vector3,d:Vector3,u:float)->Vector3:
 var q=1.0-u
 return a*q*q*q+b*3.0*q*q*u+c*3.0*q*u*u+d*u*u*u

# One curve starts at the actual previous pose. Control points are not
# stop poses: anticipation flows straight into the cut.
static func cut_curve866(spec:Array,first:Array,entry:Basis,side:float,u:float)->Array:
 var direction=cut_direction867(spec,entry,side)
 var id=int(spec[13])
 var start_yaw=rad_to_deg(atan2(side*entry.z.x,entry.z.z))
 var start_pitch=rad_to_deg(asin(clampf(entry.z.y,-1.0,1.0)))
 var end_yaw=-direction*absf(float(spec[1]))
 var chamber=direction*absf(float(spec[0]))
 var gather_time=.16 if id==0 else (.12 if id==1 else (.21 if id==2 else .25))
 var needs_gather=start_yaw*direction<absf(chamber)*.60
 var swing_u=u
 var az=lerpf(start_yaw,end_yaw,u)
 if needs_gather:
  if u<gather_time:
   swing_u=0.0
   az=lerpf(start_yaw,chamber,smoothstep(0.0,gather_time,u))
  else:
   swing_u=clampf((u-gather_time)/(1.0-gather_time),0.0,1.0)
   az=lerpf(chamber,end_yaw,swing_u)
 var low_pitch=lerpf(float(spec[2]),float(spec[3]),swing_u)
 var elevation=lerpf(start_pitch,low_pitch,smoothstep(0.0,.14,u))
 var z=basis852(Vector3(az,elevation,0.0),side,Basis.IDENTITY).z
 var hand_angle=deg_to_rad(az*(.79 if id in [3,4] else .72))
 var extend=sin(PI*swing_u)
 var reach=lerpf(.60,float(spec[7]),swing_u)+.43*extend
 if id==1: reach=lerpf(.54,.85,swing_u)+.30*extend
 if id==2: reach=lerpf(.52,.91,swing_u)+.49*extend
 if needs_gather and u<gather_time: reach=.46+.13*smoothstep(0.0,gather_time,u)
 var g0:Vector3=first[5]
 var h=Vector3(sin(hand_angle)*reach,lerpf(float(spec[5]),float(spec[6]),swing_u),cos(hand_angle)*reach)
 h.y=lerpf(h.y,float(spec[4]),extend*.65)
 h=g0.lerp(h,smoothstep(0.0,.16,u))
 return [h,z]

static func cut_tip866(spec:Array,first:Array,entry:Basis,side:float,u:float)->Vector3:
 var c=cut_curve866(spec,first,entry,side,u)
 var h:Vector3=c[0]
 var z:Vector3=c[1]
 return mirror852(h,side)*.52+z*1.02

# Arc-length timing makes the visible sword-tip speed rise once and fall
# once, rather than hitting a stop between independently eased segments.
static func build_arc866(action:int,first:Array,entry:Basis,side:float)->PackedFloat32Array:
 var spec=cut_spec865(action)
 var lengths=PackedFloat32Array([0.0])
 var last=cut_tip866(spec,first,entry,side,0.0)
 var total=0.0
 for i in range(1,65):
  var u=float(i)/64.0
  var point=cut_tip866(spec,first,entry,side,u)
  total+=point.distance_to(last)
  lengths.append(total)
  last=point
 if total>.0001:
  for i in range(lengths.size()): lengths[i]/=total
 return lengths

static func arc_u866(lengths:PackedFloat32Array,p:float)->float:
 var distance=sweep865(p)
 if lengths.size()<2: return distance
 for i in range(1,lengths.size()):
  if distance<=lengths[i]:
   var f=clampf((distance-lengths[i-1])/maxf(.00001,lengths[i]-lengths[i-1]),0.0,1.0)
   return (float(i-1)+f)/float(lengths.size()-1)
 return 1.0

static func cut_frame866(spec:Array,first:Array,entry:Basis,side:float,u:float,p:float)->Basis:
 var c=cut_curve866(spec,first,entry,side,u)
 var z:Vector3=c[1]
 var direction=cut_direction867(spec,entry,side)
 var az=atan2(side*z.x,z.z)
 var edge_tangent=Vector3(-direction*side*cos(az),0.0,direction*sin(az))
 if int(spec[13]) in [0,2]: edge_tangent.y=-.32
 elif int(spec[13])==1: edge_tangent.y=-.07
 var edge=P.normalized839(edge_tangent-z*edge_tangent.dot(z),Vector3.UP-z*z.y)
 var start_x=Quaternion(entry.z,z)*entry.x
 start_x=P.normalized839(start_x-z*start_x.dot(z),Vector3.RIGHT)
 var wanted=-edge
 var angle=start_x.signed_angle_to(wanted,z)
 var x=start_x.rotated(z,angle*smoothstep(.0,.24,p))
 return Basis(x,z.cross(x).normalized(),z).orthonormalized()

static func attack_pose866(action:int,p:float,first:Array,entry:Basis,side:float,u:float)->Array:
 var spec=cut_spec865(action)
 var out=first.duplicate()
 out[0]=p
 var c=cut_curve866(spec,first,entry,side,u)
 var h:Vector3=c[0]
 var z:Vector3=c[1]
 out[5]=h
 out[6]=Vector3(rad_to_deg(atan2(side*z.x,z.z)),rad_to_deg(asin(clampf(z.y,-1.0,1.0))),0.0)
 var direction=cut_direction867(spec,entry,side)
 var yaw=float(spec[8])
 # The body is driven by the actual cut azimuth, not a second
 # independent animation. Wind the hips first, transfer load through
 # the support leg and finish with the chest following the blade.
 var hip_t=clampf(u+.12*sin(PI*u),0.0,1.0)
 var chest_t=clampf(u+.075*sin(PI*u),0.0,1.0)
 var hip_sample=cut_curve866(spec,first,entry,side,hip_t)
 var chest_sample=cut_curve866(spec,first,entry,side,chest_t)
 var hip_axis:Vector3=hip_sample[1]
 var chest_axis:Vector3=chest_sample[1]
 var hip_az=rad_to_deg(atan2(side*hip_axis.x,hip_axis.z))
 var chest_az=rad_to_deg(atan2(side*chest_axis.x,chest_axis.z))
 var end_angle=maxf(1.0,absf(float(spec[1])))
 var load=smoothstep(0.0,.20,p)
 var drive_weight=smoothstep(.18,.42,p)
 var settle_weight=smoothstep(.78,1.0,p)
 var brace=load*(1.0-.40*settle_weight)
 var body_coil=direction*yaw*.27*smoothstep(0.0,.12,p)*(1.0-smoothstep(.18,.40,p))
 out[1]=lerpf(float(first[1]),clampf(hip_az/end_angle,-1.0,1.0)*yaw+body_coil,load)
 out[2]=lerpf(float(first[2]),clampf(chest_az/end_angle,-1.0,1.0)*yaw*.55+body_coil*.72,load)
 var effort=sin(PI*u)
 var entry_mix=smoothstep(0.0,.22,p)
 out[3]=lerpf(float(first[3]),4.0+float(spec[9])*(.58*brace+.42*effort),entry_mix)
 var lateral_lean=(13.0 if action in [2,3,4] else 8.5)*drive_weight
 out[4]=lerpf(float(first[4]),-direction*(3.0+lateral_lean)*(1.0-.25*settle_weight),entry_mix)
 # Actual support step and pivot. Neutral pelvis is centered on the
 # selection circle; don't make larger sword arcs by translating it.
 var lead_left=direction>0.0
 var lead_id=8 if lead_left else 9
 var rear_id=9 if lead_left else 8
 var d=-1.0 if lead_left else 1.0
 var width=float(spec[10])
 var lead_depth=.36 if action in [3,4] else (.30 if action==2 else .18)
 var lead=Vector3(d*width,0,lead_depth)
 var rear=Vector3(-d*width*.88,0,-.32 if action in [2,3,4] else -.22)
 var lead_start:Vector3=first[lead_id]
 var rear_start:Vector3=first[rear_id]
 out[lead_id]=step864(lead_start,lead,p,.04,.27,float(spec[11]))
 out[rear_id]=step864(rear_start,rear,p,0.0,.12,.022)
 var follow=Vector3(-d*width*.78,0,-.17)
 if p>.82: out[rear_id]=step864(rear,follow,p,.82,1.0,.045)
 var a:Vector3=out[lead_id]
 var b:Vector3=out[rear_id]
 var support=b.lerp(a,.24+.48*smoothstep(.20,.70,p))
 var lowering=float(spec[12])*(.80*brace+.20*effort)
 var desired=Vector3(clampf(support.x,-.06,.06),-lowering,clampf(support.z*.40,-.045,.045))
 var initial:Vector3=first[7]
 out[7]=initial.lerp(desired,entry_mix)
 return out

static func attack_foot864(action:int,p:float,j:int,direction:float)->Vector2:
 var lead=(j==0)==(direction>0.0)
 var sign=-direction
 var heel=-.12*smoothstep(.06,.24,p)*(1.0-smoothstep(.30,.42,p))
 var toe=.36*smoothstep(.21,.60,p)*(1.0-smoothstep(.83,1.0,p))
 var yaw=sign*lerpf(-.17,.49,sweep865(p))*(.62 if lead else 1.0)
 return Vector2(heel if lead else toe,yaw)

static func drive(m:Dictionary,weapon:Node3D,dt:float)->bool:
 var sk:Skeleton3D=m.mesh_skeleton837
 var body:Node3D=m.body
 var holder:Node3D=m.mesh837
 var base:Transform3D=m.mesh_base837
 var state:Dictionary=m.get("authored846",{})
 if state.is_empty(): state=initialize(m)
 if state.is_empty(): return false
 var mp:Dictionary=state.map
 var rest:Dictionary=state.rest
 var side:float=state.side
 var info:Dictionary=m.get("motion839",{})
 var kind=int(info.get("kind",-1))
 var game_p=clampf(float(info.get("p",0.0)),0.0,1.0)
 var moving=clampf(float(info.get("move",0.0)),0.0,1.0)
 var dead=bool(info.get("dead",false))
 var action=action846(kind,int(info.get("variant",0)),bool(info.get("reverse",false)))
 dt=clampf(dt,.001,.05)
 var old_kind=int(state.kind)
 var restarted=kind>=0 and (old_kind!=kind or int(state.action)!=action or game_p+.12<float(state.get("game_p",0.0)))
 if restarted:
  state.entry852=state.get("pose852",guard852()).duplicate()
  state.entry_blade862=state.get("blade_frame857",basis852(guard852()[6],side,Basis.IDENTITY))
  state.entry_time852=0.0
  if is_cut865(action):
   state.arc866=build_arc866(action,state.entry852,state.entry_blade862,side)
  state.foot_anchors.clear()
 if kind>=0 and not dead:
  state.action=action
  state.phase=attack_phase864(action,game_p) if action in [0,1,2,3,4,6,7] else (lerpf(.02,1.0,game_p) if action==8 else game_p)
  state.recovery=0.0
 elif old_kind>=0 and not dead:
  var aa=int(state.action) in [0,1,2,3,4,6,7,8]
  state.recovery=(.49 if int(state.action) in [0,1] else .61) if aa else .22
  state.recovery_duration858=float(state.recovery)
  state.recovery_pose858=state.get("pose852",guard852()).duplicate()
  state.recovery_blade861=state.get("blade_frame857",Basis.IDENTITY)
  if is_cut865(int(state.action)):
   var finish_frame:Basis=state.recovery_blade861
   var finish_yaw=side*finish_frame.z.x
   if absf(finish_yaw)>.1: state.ready_side867=signf(finish_yaw)
  state.exit_phase=float(state.phase)
 elif float(state.get("recovery",0.0))>0.0 and not dead:
  state.recovery=maxf(0.0,float(state.recovery)-dt)
  var duration=maxf(.001,float(state.get("recovery_duration858",.22)))
  state.phase=lerpf(float(state.get("exit_phase",.84)),1.0,1.0-float(state.recovery)/duration)
 else:
  state.action=-1
  state.phase=1.0
 state.kind=kind
 state.game_p=game_p
 var p=float(state.phase)
 var active=int(state.action)>=0 and not dead
 var old_walk=float(state.move)
 var walk=lerpf(old_walk,moving,1.0-exp(-dt*(29.0 if moving>old_walk else 12.0)))
 if moving>.05 and old_walk<.05: walk=maxf(walk,.26*moving)
 state.move=walk
 state.clock=float(state.clock)+dt
 var clock=float(state.clock)
 var root_now=body.global_position
 var root_old:Vector3=state.get("last_root847",root_now)
 state.last_root847=root_now
 var velocity=(root_now-root_old)/dt
 var speed=Vector2(velocity.x,velocity.z).length()
 if speed>24.0: speed=0.0
 var speed_smooth=lerpf(float(state.get("speed853",0.0)),speed,1.0-exp(-dt*10.0))
 state.speed853=speed_smooth
 var pace=clampf(speed_smooth/5.8,0.0,1.0)
 var run_weight=smoothstep(.38,.82,pace)
 var cadence=lerpf(1.25,2.35,run_weight)
 var distance_phase=clampf(speed_smooth/maxf(.25,lerpf(1.6,2.45,run_weight)),0.0,3.0)
 var step_rate=lerpf(cadence,distance_phase,.68)
 var gait=float(state.get("gait",0.0))
 if moving>.05 and old_walk<.05:
  gait=TAU*.66
 gait+=dt*TAU*step_rate*maxf(walk,moving*.80)
 state.gait=gait
 var recovering=active and kind<0 and int(state.action) in [0,1,2,3,4,6,7,8]
 var action_keys=keys852(int(state.action)) if active else []
 var single_cut=active and not recovering and is_cut865(int(state.action))
 var ready_side=float(state.get("ready_side867",1.0))
 var pose=sample852(action_keys,p) if active else guard_side867(ready_side)
 var arc_u=0.0
 var actual_direction868=1.0
 if single_cut:
  var first:Array=state.get("entry852",guard852())
  var first_blade:Basis=state.get("entry_blade862",basis852(first[6],side,Basis.IDENTITY))
  var arc:PackedFloat32Array=state.get("arc866",PackedFloat32Array())
  if arc.is_empty(): arc=build_arc866(int(state.action),first,first_blade,side)
  arc_u=arc_u866(arc,p)
  actual_direction868=cut_direction867(cut_spec865(int(state.action)),first_blade,side)
  pose=attack_pose866(int(state.action),p,first,first_blade,side,arc_u)
 if recovering:
  var duration=maxf(.001,float(state.get("recovery_duration858",.38)))
  var u=clampf(1.0-float(state.get("recovery",0.0))/duration,0.0,1.0)
  var t=smoothstep(.13,1.0,u)
  var from_pose:Array=state.get("recovery_pose858",pose)
  var idle=guard_side867(ready_side)
  for i in range(1,5): pose[i]=lerpf(float(from_pose[i]),float(idle[i]),t)
  for i in range(5,10):
   var av:Vector3=from_pose[i]
   var bv:Vector3=idle[i]
   if i==6:
    bv.x=av.x+rad_to_deg(wrapf(deg_to_rad(bv.x-av.x),-PI,PI))
    bv.z=av.z+rad_to_deg(wrapf(deg_to_rad(bv.z-av.z),-PI,PI))
   pose[i]=av.lerp(bv,t)
  # Retract first, then bring the low blade back toward guard.
  var finish_grip:Vector3=from_pose[5]
  var idle_grip:Vector3=idle[5]
  var tucked=Vector3(finish_grip.x*.88,-.73,.52)
  var return_control=Vector3(idle_grip.x,-.70,.54)
  pose[5]=bezier866(finish_grip,tucked,return_control,idle_grip,t)
  var first_return=9 if int(state.action) in [0,2,3,6] else 8
  var second_return=8 if first_return==9 else 9
  pose[first_return]=step864(from_pose[first_return],idle[first_return],u,.04,.51,.065)
  pose[second_return]=step864(from_pose[second_return],idle[second_return],u,.48,.98,.075)
 if not active or (recovering and walk>.04):
  var attack_recovery_pose:Array=pose.duplicate()
  var recovery_walk_mix=smoothstep(.04,.62,walk) if recovering else 1.0
  pose=guard_side867(ready_side)
  # Quiet upright walking, with heel contact, low swing and gentle toe-off.
  var sway=sin(gait)*walk
  var settle=cos(gait*2.0)
  var body_cycle=gait_body862(gait,run_weight)
  var hips:Vector3=body_cycle[0]
  pose[1]=lerpf(4.0*ready_side,hips.x,walk)
  pose[2]=lerpf(2.0*ready_side,-hips.x*.83+.9*sin(gait-PI*.22),walk)
  pose[3]=lerpf(3.0,lerpf(4.0,22.0,run_weight)+hips.y,walk)
  pose[4]=hips.z*walk
  var carry=Vector3(.06*ready_side+.027*sin(gait-.3),-.70+.017*settle,.58+.016*sin(gait))
  var run_carry=Vector3(.10*ready_side+.025*sin(gait-.3),-.69+.022*settle,.58)
  var idle_grip:Vector3=pose[5]
  pose[5]=idle_grip.lerp(carry.lerp(run_carry,run_weight),walk)
  var idle_blade:Vector3=pose[6]
  pose[6]=idle_blade.lerp(Vector3(2*ready_side,32,-90).lerp(Vector3(6*ready_side,26,-90),run_weight),walk)
  var idle_root:Vector3=pose[7]
  var gait_root:Vector3=body_cycle[1]
  pose[7]=idle_root.lerp(gait_root,walk)
  var duty=lerpf(.64,.45,run_weight)
  var leg:float=rest[12].distance_to(rest[13])+rest[13].distance_to(rest[14])
  var body_scale=maxf(.001,body.global_transform.basis.z.length())
  var stride=clampf(speed_smooth*duty/(2.0*maxf(.25,step_rate)*maxf(.2,leg*body_scale)),0.0,.38)
  for j in range(2):
   var phase=fposmod(gait/TAU+.5*j,1.0)
   var v:Vector3=pose[8+j]
   pose[8+j]=v.lerp(walk_foot857(phase,duty,stride,1.0 if j==0 else -1.0,run_weight),walk)
  if recovering:
   for i in range(1,5): pose[i]=lerpf(float(attack_recovery_pose[i]),float(pose[i]),recovery_walk_mix)
   for i in range(5,10):
    var av:Vector3=attack_recovery_pose[i]
    var bv:Vector3=pose[i]
    pose[i]=av.lerp(bv,smoothstep(.02,.48,walk) if i>=7 else recovery_walk_mix*.70)
 if active and not recovering and state.has("entry852"):
  state.entry_time852=float(state.get("entry_time852",0.0))+dt
  var e:Array=state.entry852
  var blend=0.0 if single_cut else 1.0-smoothstep(0.0,.105,float(state.entry_time852))
  for i in range(1,5): pose[i]=lerpf(float(pose[i]),float(e[i]),blend)
  for i in range(5,10):
   var av:Vector3=pose[i]
   var bv:Vector3=e[i]
   pose[i]=av.lerp(bv,blend)
 # The authored whole-body track is the sole source of the hilt path.
 var prev:Array=state.get("pose852",pose)
 var smooth=1.0-exp(-dt*(40.0 if active else 14.0))
 for i in range(1,5): pose[i]=lerpf(float(prev[i]),float(pose[i]),1.0 if single_cut else smooth)
 for i in range(5,10):
  var av:Vector3=prev[i]
  var bv:Vector3=pose[i]
  if i==6:
   av.x=av.x+360.0*round((bv.x-av.x)/360.0)
   av.z=av.z+360.0*round((bv.z-av.z)/360.0)
  # Foot path has its own continuous trajectory; avoid a second lag filter.
  var weight=smooth if active or i<8 else 1.0-exp(-dt*22.0)
  if single_cut: weight=1.0
  if i>=8 and moving>.05 and not single_cut: weight=1.0-exp(-dt*42.0)
  pose[i]=av.lerp(bv,weight)
 state.pose852=pose.duplicate()
 var fall=move_toward(float(state.fall),1.0 if dead else 0.0,dt*1.12)
 state.fall=fall
 var kneel=smoothstep(0.0,.38,fall)
 var collapse=smoothstep(.32,.88,fall)
 var settled=smoothstep(.74,1.0,fall)
 if dead:
  # Lose balance, buckle the knees, then settle onto one side.
  pose[1]=lerpf(float(pose[1]),-13.0,kneel)
  pose[2]=lerpf(float(pose[2]),16.0,kneel)
  pose[3]=lerpf(float(pose[3]),32.0,kneel)*(1.0-collapse*.74)
  pose[4]=lerpf(0.0,14.0,kneel)
  var grip_pose:Vector3=pose[5]
  pose[5]=grip_pose.lerp(Vector3(.10,-.66,.31),kneel)
  pose[8]=Vector3(-.14,0,.23)
  pose[9]=Vector3(.13,0,-.23)
  state.foot_anchors.clear()
 var spinning=active and not recovering and int(state.action)==8
 var stroke=stroke855(int(state.action),p) if active and not recovering else 0.0
 var cross_target=crossed859(int(state.action),p) if active and not recovering else 0.0
 if single_cut:
  cross_target=smoothstep(.08,.34,p)*(1.0-smoothstep(.70,.97,p)) if actual_direction868<0.0 else 0.0
 var cross_weight=lerpf(float(state.get("cross_blend859",0.0)),cross_target,1.0-exp(-dt*32.0))
 state.cross_blend859=cross_weight
 var last_turn=float(state.turn)
 if spinning:
  # Unwrapped rotation: never take the short route backwards mid-ultimate.
  state.turn=spin855(p)
 else:
  var nearest=roundf(last_turn/TAU)*TAU
  state.turn=lerpf(last_turn,nearest,1.0-exp(-dt*30.0))
  if absf(float(state.turn)-nearest)<.002: state.turn=0.0
 var turn=Basis(Vector3.UP,float(state.turn))
 if spinning:
  state.foot_anchors.clear()
  # Authored R footprints already define the pivot. Transport the IK
  # bend planes with the same rotation, rather than pulling limbs backwards.
  var delta=Basis(Vector3.UP,float(state.turn)-last_turn)
  if state.has("right_elbow863"):
   var r_old:Vector3=state.right_elbow863
   var l_old:Vector3=state.left_elbow863
   state.right_elbow863=delta*r_old
   state.left_elbow863=delta*l_old
  if state.has("wrap861"):
   var old_wrap:Vector3=state.wrap861
   var old_wrap_z:Vector3=state.wrap_z861
   state.wrap861=delta*old_wrap
   state.wrap_z861=delta*old_wrap_z
  var grip_axes:Dictionary=state.get("grip_axes859",{})
  var grip_zs:Dictionary=state.get("grip_zs859",{})
  for id in grip_axes: grip_axes[id]=delta*grip_axes[id]
  for id in grip_zs: grip_zs[id]=delta*grip_zs[id]
  state.grip_axes859=grip_axes
  state.grip_zs859=grip_zs
  if state.has("hilt857"):
   var old_hilt:Vector3=state.hilt857
   state.hilt857=delta*old_hilt
  var bends:Dictionary=state.bend853
  for id in bends: bends[id]=delta*bends[id]
  var axes:Dictionary=state.get("axes854",{})
  for id in axes: axes[id]=delta*axes[id]
  state.axes854=axes
 var rotate=turn*Basis(Vector3.FORWARD,side*collapse*1.55)*Basis(Vector3.RIGHT,kneel*.10+collapse*.08)
 var leg_length:float=rest[12].distance_to(rest[13])+rest[13].distance_to(rest[14])
 var root=mirror852(pose[7],side)*leg_length
 if not dead:
  root.x=clampf(root.x,-leg_length*.06,leg_length*.06)
  root.z=clampf(root.z,-leg_length*.055,leg_length*.055)
 if dead: root=Vector3(side*.32*collapse,-.31*kneel-.52*collapse,-.08*kneel+.12*collapse)
 var pivot:Vector3=rest[1]
 var pelvis_yaw=0.0
 if not dead and not spinning:
  pelvis_yaw=deg_to_rad(float(pose[1])*side*.65)
 var pelvis_turn=rotate*Basis(Vector3.UP,pelvis_yaw)
 holder.transform=Transform3D(pelvis_turn*base.basis,pivot+pelvis_turn*(base.origin-pivot)+turn*root)
 for id in mp: sk.set_bone_pose_rotation(int(mp[id]),sk.get_bone_rest(int(mp[id])).basis.orthonormalized().get_rotation_quaternion())
 sk.force_update_all_bone_transforms()
 var hip_yaw=float(pose[1])*side-rad_to_deg(pelvis_yaw)
 var chest_yaw=float(pose[2])*side
 var pitch=float(pose[3])
 var roll=float(pose[4])*side
 rotation846(body,sk,int(mp[1]),Vector3(pitch*.42,hip_yaw,roll))
 rotation846(body,sk,int(mp[2]),Vector3(pitch*.26,chest_yaw*.40,-roll*.35))
 if mp.has(29): rotation846(body,sk,int(mp[29]),Vector3(pitch*.19,chest_yaw*.30,-roll*.20))
 rotation846(body,sk,int(mp[3]),Vector3(pitch*.13,chest_yaw*.30,-roll*.30))
 if mp.has(4): rotation846(body,sk,int(mp[4]),Vector3(-pitch*.30,-(hip_yaw+chest_yaw)*.32,0))
 rotation846(body,sk,int(mp[5]),Vector3(-pitch*.25,-(hip_yaw+chest_yaw)*.58,0))
 sk.force_update_all_bone_transforms()
 for j in range(2):
  var ids=[12,13,14,27] if j==0 else [15,16,17,28]
  var foot:Vector3=rest[ids[2]]+mirror852(pose[8+j],side)*leg_length
  # Targets enter the same body-space turn once, before world-space locking.
  if not dead: foot=pivot+turn*(foot-pivot)
  var cyc=fposmod(gait/TAU+.5*j,1.0)
  var gait_anchors:Dictionary=state.get("gait_anchors869",{})
  var contact_duty=lerpf(.64,.45,run_weight)
  if not dead and (not active or recovering) and walk>.52 and speed_smooth>.30 and cyc<contact_duty:
   if not gait_anchors.has(j): gait_anchors[j]=body.to_global(foot)
   var contact_local=body.to_local(gait_anchors[j])
   var contact_error=Vector3(contact_local.x-foot.x,0.0,contact_local.z-foot.z)
   if contact_error.length()>leg_length*.28:
    gait_anchors[j]=body.to_global(foot)
   else:
    var contact_weight=smoothstep(0.0,.10,cyc/contact_duty)*(1.0-smoothstep(.83,1.0,cyc/contact_duty))*smoothstep(.52,.91,walk)
    foot+=contact_error.limit_length(leg_length*.16)*contact_weight
  else:
   gait_anchors.erase(j)
  state.gait_anchors869=gait_anchors
  var lock=false
  if active and not recovering and int(state.action)==5: lock=true
  # Locomotion uses its continuous analytic planted trajectory.
  # Hard world-space anchors are only used during stationary skills.
  var anchors:Dictionary=state.foot_anchors
  if lock and not dead and not spinning:
   if not anchors.has(j): anchors[j]=body.to_global(foot)
   var anchored=body.to_local(anchors[j])
   if anchored.distance_to(foot)<leg_length*.48: foot=anchored
   else:
    var delta=(foot-anchored).limit_length(dt*maxf(.6,speed_smooth*.8))
    anchors[j]=body.to_global(anchored+delta)
    foot=anchored+delta
  else: anchors.erase(j)
  if dead and collapse>.01:
   var pivot_foot=pivot+rotate*(foot-pivot)+root
   var lying= pivot_foot+Vector3(0,0,.16 if j==0 else -.12)
   lying.y=lerpf(lying.y,.085 if j==0 else .105,settled)
   foot=foot.lerp(lying,collapse)
  var fp=0.0
  var fy=side*(-.10 if j==0 else .10)
  var duty=lerpf(.64,.45,run_weight)
  if (not active or recovering) and walk>.04 and not dead: fp=walk_pitch857(cyc,duty,run_weight)*walk
  elif active and not recovering and int(state.action) in [0,1,2,3,4,6,7]:
   var foot_phase=attack_foot864(int(state.action),p,j,actual_direction868)
   fp=foot_phase.x
   fy+=foot_phase.y*side
  elif dead: fp=.24*kneel
  if spinning: fp=.12*maxf(0.0,sin(spin855(p)*2.0+(PI if j==1 else 0.0)))
  foot846(body,sk,mp,ids,foot,fp,fy,state,dt,rotate if dead else turn)
 var blade=basis852(pose[6],side,rotate)
 if single_cut:
  var spec=cut_spec865(int(state.action))
  var first:Array=state.get("entry852",guard852())
  var entry_blade:Basis=state.get("entry_blade862",blade)
  blade=cut_frame866(spec,first,entry_blade,side,arc_u,p)
 elif active and not recovering:
  blade=edge854(pose[6],pose[5],int(state.action),p,side,rotate)
  var entry_blade:Basis=state.get("entry_blade862",blade)
  var entry_mix=smoothstep(0.0,.12,float(state.get("entry_time852",.12)))
  if not spinning: blade=Basis(entry_blade.get_rotation_quaternion().slerp(blade.get_rotation_quaternion(),entry_mix))
 if recovering:
  var from_blade:Basis=state.get("recovery_blade861",blade)
  var guard_blade=basis852(guard_side867(ready_side)[6],side,rotate)
  var u=1.0-clampf(float(state.recovery)/maxf(.001,float(state.get("recovery_duration858",.38))),0.0,1.0)
  var v=smoothstep(.22,1.0,u)
  var z0=from_blade.z
  var z1=P.normalized839(Vector3(z0.x*.92,z0.y,z0.z*.85),z0)
  var z2=P.normalized839(z1.lerp(guard_blade.z,.68),guard_blade.z)
  var z=P.normalized839(bezier866(z0,z1,z2,guard_blade.z,v),guard_blade.z)
  var x=Quaternion(z0,z)*from_blade.x
  blade=Basis(x,z.cross(x).normalized(),z).orthonormalized()
  state.guard_edge869=blade
 elif not active and not dead and state.has("guard_edge869"):
  var guard_edge:Basis=state.guard_edge869
  var gx=Quaternion(guard_edge.z,blade.z)*guard_edge.x
  # Keep the transported edge when idling, without an extra wrist flick.
  blade=Basis(gx,blade.z.cross(gx).normalized(),blade.z).orthonormalized()
  state.guard_edge869=blade
 if dead:
  var rest_blade=basis852(Vector3(76,-3,0),side,Basis.IDENTITY)
  blade=Basis(blade.get_rotation_quaternion().slerp(rest_blade.get_rotation_quaternion(),collapse))
 if single_cut or recovering or (not active and not dead and state.has("guard_edge869")):
  state.blade_frame857=blade
 else:
  blade=transported_blade857(state,blade,dt,spinning,float(state.turn)-last_turn,stroke)
 state.blade_q853=blade.get_rotation_quaternion()
 two_hands852(body,sk,mp,state,m,weapon,pose[5],blade,rotate,side,dt,stroke,cross_weight,int(state.action) if active and not recovering else -1,p)
 floor853(body,sk,holder,mp,weapon,state,dt,dead)
 if dead:
  var release=smoothstep(.42,.86,fall)
  if release>.0:
   var right:Dictionary=state.hand_right
   var left:Dictionary=state.hand_left
   var rs=P.body_point839(body,sk,int(mp[9]))
   var ls=P.body_point839(body,sk,int(mp[6]))
   var rw=P.body_point839(body,sk,int(mp[11]))
   var lw=P.body_point839(body,sk,int(mp[8]))
   var rg=rs+Vector3(side*.22,-.12,.30)
   var lg=ls+Vector3(-side*.16,-.12,.30)
   rg.y=maxf(.07,rg.y)
   lg.y=maxf(.07,lg.y)
   stable_limb853(body,sk,state,int(mp[9]),int(mp[10]),int(mp[11]),rw.lerp(rg,release),rs+Vector3(side*.32,.12,-.12),dt)
   stable_limb853(body,sk,state,int(mp[6]),int(mp[7]),int(mp[8]),lw.lerp(lg,release),ls+Vector3(-side*.32,.12,-.12),dt)
   P.grip839(sk,right,lerpf(.91,.15,release))
   P.grip839(sk,left,lerpf(.91,.15,release))
   var ground_blade=basis852(Vector3(88,0,0),side,Basis.IDENTITY)
   var hip=P.body_point839(body,sk,int(mp[1]))
   var ground=Vector3(hip.x+side*.48,.045,hip.z+.33)
   var ws=weapon.transform
   var sc=float(m.weapon_scale841)
   var q=ws.basis.orthonormalized().get_rotation_quaternion().slerp(ground_blade.get_rotation_quaternion(),release)
   weapon.transform=Transform3D(Basis(q).scaled(Vector3.ONE*sc),ws.origin.lerp(ground,release))
   state.support=1.0-release
   sk.force_update_all_bone_transforms()
 var labels=["akane_cut_down","akane_cut_up","akane_cut_cross","akane_q","akane_q_reverse","akane_guard","akane_dash","akane_dash_reverse","akane_whirl","akane_focus"]
 state.name="akane_fall" if dead else (labels[int(state.action)] if active else (("akane_run" if run_weight>.50 else "akane_walk") if walk>.08 else "akane_guard_idle"))
 if active and kind<0: state.name="recovery:"+str(state.name)
 m.authored846=state
 return true
