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
 state.motion_revision="0.8.56: single-track cinematic choreography with coherent grip and planted gait"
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
 var max_turn=dt*deg_to_rad(440.0 if is_arm else 220.0)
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
 return k852(0.,-8.,5.,2.,0.,Vector3(.025,-.63,.56),Vector3(13,67,4),Vector3(.008,-.041,0),Vector3(-.025,0,.13),Vector3(.025,0,-.10))

static func keys852(action:int)->Array:
 var g=guard852()
 var end=g.duplicate()
 end[0]=1.0
 var lf=Vector3(-.13,0,.53)
 var rb=Vector3(.12,0,-.30)
 var lb=Vector3(-.11,0,-.32)
 var rf=Vector3(.15,0,.53)
 match action:
  0: # High diagonal: shoulder leads, hilt extends, weight lands, blade follows.
   return [g,
    k852(.12,-12,-15,1,2,Vector3(.16,-.25,.49),Vector3(30,81,10),Vector3(.01,-.045,-.03),Vector3(-.03,.04,.18),rb),
    k852(.25,-31,-32,-4,5,Vector3(.35,.35,.43),Vector3(106,51,15),Vector3(.045,-.07,-.07),Vector3(-.10,.065,.32),rb),
    k852(.36,-22,-30,0,3,Vector3(.38,.26,.74),Vector3(89,37,12),Vector3(.035,-.08,.035),lf,rb),
    k852(.49,8,-3,9,-1,Vector3(.10,-.03,1.12),Vector3(32,4,8),Vector3(-.015,-.11,.16),lf,rb),
    k852(.63,33,26,14,-4,Vector3(-.40,-.31,.93),Vector3(-35,-28,8),Vector3(-.07,-.13,.26),lf,rb),
    k852(.78,42,34,13,-5,Vector3(-.60,-.52,.58),Vector3(-86,-40,8),Vector3(-.085,-.13,.27),lf,rb),
    k852(1.0,40,29,10,-3,Vector3(-.58,-.55,.53),Vector3(-91,-37,8),Vector3(-.08,-.12,.25),lf,rb)]
  1: # From the low left finish, continuous crossed ascending cut.
   return [k852(0,32,24,9,-2,Vector3(-.40,-.62,.52),Vector3(-87,-35,55),Vector3(-.04,-.07,.03),lb,Vector3(.10,0,.26)),
    k852(.20,41,34,12,-4,Vector3(-.52,-.62,.48),Vector3(-121,-36,90),Vector3(-.065,-.10,-.04),lb,Vector3(.11,.065,.34)),
    k852(.35,25,24,8,-2,Vector3(-.45,-.44,.80),Vector3(-100,-19,124),Vector3(-.04,-.11,.07),lb,rf),
    k852(.49,-4,6,3,1,Vector3(-.08,-.09,1.10),Vector3(-48,19,155),Vector3(.01,-.10,.19),lb,rf),
    k852(.64,-30,-25,-3,4,Vector3(.43,.23,.91),Vector3(13,52,174),Vector3(.065,-.085,.25),lb,rf),
    k852(.80,-42,-34,-6,5,Vector3(.62,.43,.57),Vector3(77,59,173),Vector3(.08,-.075,.26),lb,rf),
    k852(1.0,-39,-30,-3,3,Vector3(.61,.40,.51),Vector3(88,56,170),Vector3(.075,-.075,.24),lb,rf)]
  2: # Torso-driven horizontal finisher with a strong, wide silhouette.
   return [g,
    k852(.16,-27,-28,5,2,Vector3(.45,-.26,.40),Vector3(91,15,4),Vector3(.045,-.075,-.055),Vector3(-.10,.045,.25),rb),
    k852(.29,-41,-39,7,4,Vector3(.61,-.24,.48),Vector3(122,1,4),Vector3(.075,-.10,-.035),lf,rb),
    k852(.42,-26,-26,8,2,Vector3(.50,-.20,.90),Vector3(81,-2,3),Vector3(.035,-.11,.065),lf,rb),
    k852(.55,9,8,10,-2,Vector3(-.02,-.23,1.13),Vector3(17,-5,3),Vector3(-.03,-.12,.18),lf,rb),
    k852(.69,36,31,12,-4,Vector3(-.54,-.29,.88),Vector3(-50,-9,3),Vector3(-.08,-.14,.26),lf,rb),
    k852(.83,48,36,10,-5,Vector3(-.68,-.40,.51),Vector3(-104,-13,3),Vector3(-.09,-.12,.27),lf,rb),
    k852(1.0,43,30,8,-3,Vector3(-.65,-.43,.48),Vector3(-111,-15,3),Vector3(-.08,-.11,.25),lf,rb)]
  3: # Q: raised guard, hip-led diagonal and deep forward weight transfer.
   return [g,
    k852(.14,-18,-22,-2,2,Vector3(.14,.39,.43),Vector3(35,83,4),Vector3(.01,-.07,-.04),Vector3(-.07,.055,.22),rb),
    k852(.26,-36,-34,-7,4,Vector3(.38,.59,.38),Vector3(102,60,8),Vector3(.05,-.10,-.08),Vector3(-.12,.08,.41),rb),
    k852(.39,-17,-25,1,2,Vector3(.33,.34,.80),Vector3(75,42,8),Vector3(.025,-.13,.095),lf,rb),
    k852(.52,14,6,13,-3,Vector3(.03,-.04,1.14),Vector3(25,-8,9),Vector3(-.035,-.17,.24),Vector3(-.15,0,.60),rb),
    k852(.66,39,31,22,-5,Vector3(-.50,-.45,.90),Vector3(-45,-44,7),Vector3(-.10,-.21,.35),Vector3(-.15,0,.60),rb),
    k852(.82,47,35,18,-5,Vector3(-.69,-.60,.53),Vector3(-87,-48,6),Vector3(-.13,-.20,.36),Vector3(-.15,0,.60),rb),
    k852(1.0,43,30,15,-3,Vector3(-.65,-.62,.48),Vector3(-92,-42,6),Vector3(-.10,-.17,.31),lf,rb)]
  4: # Q reverse: left low chamber, crossed arms, upward finish.
   return [g,
    k852(.14,24,23,10,-3,Vector3(-.39,-.67,.40),Vector3(-91,-33,52),Vector3(-.055,-.14,-.04),lb,Vector3(.09,.06,.23)),
    k852(.27,40,35,15,-5,Vector3(-.58,-.59,.50),Vector3(-126,-29,109),Vector3(-.095,-.17,-.045),lb,rf),
    k852(.40,26,26,9,-3,Vector3(-.41,-.31,.85),Vector3(-103,-11,143),Vector3(-.04,-.14,.11),lb,rf),
    k852(.54,-9,-2,1,2,Vector3(.06,.06,1.13),Vector3(-45,26,165),Vector3(.045,-.12,.27),lb,Vector3(.17,0,.60)),
    k852(.69,-36,-29,-7,5,Vector3(.52,.39,.83),Vector3(21,59,174),Vector3(.105,-.10,.34),lb,Vector3(.17,0,.60)),
    k852(.85,-47,-34,-8,5,Vector3(.69,.44,.53),Vector3(83,63,168),Vector3(.125,-.10,.34),lb,rf),
    k852(1.0,-40,-28,-4,3,Vector3(.64,.42,.48),Vector3(91,58,164),Vector3(.10,-.095,.28),lb,rf)]
  5: # W: forward braced, blade across the chest; absorb then settle.
   return [g,
    k852(.16,-12,4,11,0,Vector3(.05,-.11,.72),Vector3(-76,34,10),Vector3(0,-.13,.04),Vector3(-.20,0,.19),Vector3(.20,0,-.25)),
    k852(.35,-9,12,15,1,Vector3(.02,-.18,.78),Vector3(-82,23,13),Vector3(0,-.18,-.035),Vector3(-.20,0,.19),Vector3(.20,0,-.25)),
    k852(.57,-8,8,11,0,Vector3(.05,-.12,.72),Vector3(-78,30,10),Vector3(0,-.16,.015),Vector3(-.20,0,.19),Vector3(.20,0,-.25)),
    k852(.78,-13,7,8,0,Vector3(.11,-.29,.62),Vector3(-58,35,5),Vector3(0,-.11,.015),Vector3(-.15,0,.17),Vector3(.15,0,-.23)),end]
  6: # Long dash with a continuous low slash and a planted landing.
   return [g,
    k852(.15,-26,-27,21,3,Vector3(.43,-.51,.35),Vector3(105,-11,5),Vector3(.055,-.16,-.10),Vector3(-.09,.02,.14),Vector3(.12,0,-.37)),
    k852(.28,-35,-35,26,5,Vector3(.58,-.42,.51),Vector3(119,-6,4),Vector3(.075,-.19,.02),Vector3(-.12,.12,.41),rb),
    k852(.42,-14,-22,23,2,Vector3(.38,-.30,.94),Vector3(73,-4,4),Vector3(.02,-.18,.20),Vector3(-.14,.06,.56),Vector3(.12,.065,-.20)),
    k852(.56,18,12,20,-3,Vector3(-.07,-.32,1.12),Vector3(12,-8,4),Vector3(-.05,-.18,.34),Vector3(-.15,0,.62),rb),
    k852(.72,41,31,16,-5,Vector3(-.57,-.43,.83),Vector3(-60,-16,5),Vector3(-.10,-.16,.36),Vector3(-.15,0,.62),rb),
    k852(.86,46,33,13,-4,Vector3(-.68,-.49,.51),Vector3(-102,-20,5),Vector3(-.10,-.14,.30),lf,rb),
    k852(1.0,40,26,10,-3,Vector3(-.64,-.51,.46),Vector3(-109,-20,5),Vector3(-.085,-.12,.26),lf,rb)]
  7: # Return dash: crossed-arm sweep, then open after the strike.
   return [g,
    k852(.15,27,27,19,-3,Vector3(-.42,-.48,.39),Vector3(-105,-15,57),Vector3(-.06,-.16,-.10),lb,Vector3(.10,.035,.16)),
    k852(.28,38,35,23,-5,Vector3(-.59,-.35,.57),Vector3(-130,0,110),Vector3(-.085,-.19,.015),lb,Vector3(.15,.10,.41)),
    k852(.43,17,22,21,-2,Vector3(-.34,-.26,.96),Vector3(-97,5,150),Vector3(-.035,-.17,.19),Vector3(-.11,.055,-.22),Vector3(.16,.045,.57)),
    k852(.57,-13,-8,16,2,Vector3(.14,-.22,1.13),Vector3(-30,11,172),Vector3(.05,-.16,.34),lb,Vector3(.17,0,.62)),
    k852(.73,-39,-29,12,4,Vector3(.64,-.28,.81),Vector3(42,13,177),Vector3(.105,-.14,.36),lb,Vector3(.17,0,.62)),
    k852(.87,-46,-32,10,4,Vector3(.72,-.34,.49),Vector3(104,9,166),Vector3(.11,-.12,.30),lb,rf),
    k852(1.0,-40,-27,8,3,Vector3(.65,-.39,.46),Vector3(110,6,157),Vector3(.09,-.11,.26),lb,rf)]
  8: # R: a true full-body pivot with a wide horizontal cutting radius.
   var sl=Vector3(-.13,0,.10)
   var sr=Vector3(.13,0,-.10)
   return [g,
    k852(.11,-22,-22,12,3,Vector3(.53,-.20,.30),Vector3(115,10,0),Vector3(0,-.14,0),sl,sr),
    k852(.24,-8,-14,11,2,Vector3(.48,-.12,.90),Vector3(55,5,0),Vector3(0,-.12,0),sl,Vector3(.13,.07,-.10)),
    k852(.40,10,8,10,-2,Vector3(.03,-.13,1.06),Vector3(4,0,0),Vector3(0,-.12,0),Vector3(-.13,.06,.10),sr),
    k852(.56,14,12,9,-2,Vector3(-.03,-.16,1.05),Vector3(-6,-1,0),Vector3(0,-.12,0),sl,Vector3(.13,.06,-.10)),
    k852(.71,25,21,12,-3,Vector3(-.48,-.22,.81),Vector3(-61,-8,0),Vector3(0,-.14,0),sl,sr),
    k852(.84,25,12,8,-2,Vector3(-.56,-.55,.35),Vector3(-99,-25,0),Vector3(0,-.10,0),sl,sr),end]
  9: # Awakening/focus: deliberate lift, stable footing, lowered recovery.
   return [g,
    k852(.16,-12,5,2,0,Vector3(.02,-.32,.55),Vector3(16,56,5),Vector3(0,-.07,0),Vector3(-.10,0,.12),Vector3(.10,0,-.12)),
    k852(.35,-3,2,-3,0,Vector3(0,.02,.53),Vector3(0,79,4),Vector3(0,-.045,0),Vector3(-.10,0,.12),Vector3(.10,0,-.12)),
    k852(.69,-3,3,-2,0,Vector3(.02,.04,.53),Vector3(3,78,4),Vector3(0,-.045,0),Vector3(-.10,0,.12),Vector3(.10,0,-.12)),
    k852(.85,-12,5,4,0,Vector3(.10,-.43,.48),Vector3(31,30,6),Vector3(0,-.06,0),g[8],g[9]),end]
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
 var goal=v.normalized()+local.normalized()*.48*amount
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
 var weight=minf(1.0-exp(-dt*65.0),deg_to_rad(lerpf(650.0,1800.0,stroke))*dt/maxf(.0001,angle))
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

# One spatial cut curve. Coordinates are in anatomical body space:
# +X is the right shoulder, +Z is in front. The hand path uses cubic
# Bezier control points, while the tip direction is a single smooth arc.
static func bezier860(a:Vector3,b:Vector3,c:Vector3,d:Vector3,t:float)->Vector3:
 var q=1.0-t
 return a*q*q*q+b*3.0*q*q*t+c*3.0*q*t*t+d*t*t*t

static func cut_spec860(action:int)->Array:
 match action:
  0: return [Vector3(.46,.34,.39),Vector3(.47,.15,.99),Vector3(-.30,-.26,1.00),Vector3(-.53,-.53,.48),Vector3(105,52,0),Vector3(-74,-42,0)]
  1: return [Vector3(-.47,-.58,.43),Vector3(-.45,-.45,.95),Vector3(.34,.14,1.02),Vector3(.54,.32,.52),Vector3(-123,-28,0),Vector3(70,53,0)]
  2: return [Vector3(.58,-.23,.43),Vector3(.65,-.16,.96),Vector3(-.45,-.25,1.00),Vector3(-.65,-.35,.43),Vector3(122,0,0),Vector3(-110,-8,0)]
  3: return [Vector3(.36,.50,.35),Vector3(.37,.38,.96),Vector3(-.33,-.33,1.07),Vector3(-.63,-.65,.56),Vector3(96,64,0),Vector3(-84,-48,0)]
  4: return [Vector3(-.51,-.58,.42),Vector3(-.46,-.30,.96),Vector3(.35,.23,1.04),Vector3(.60,.41,.53),Vector3(-128,-31,0),Vector3(63,63,0)]
  6: return [Vector3(.52,-.43,.33),Vector3(.55,-.33,.94),Vector3(-.39,-.30,1.05),Vector3(-.67,-.46,.54),Vector3(111,-7,0),Vector3(-96,-18,0)]
  7: return [Vector3(-.55,-.39,.40),Vector3(-.51,-.27,.94),Vector3(.45,-.24,1.04),Vector3(.65,-.32,.52),Vector3(-139,-8,0),Vector3(91,12,0)]
 return []

static func arc_phase860(p:float)->float:
 return smoothstep(.24,.78,p)

static func arc_grip860(spec:Array,u:float)->Vector3:
 return bezier860(spec[0],spec[1],spec[2],spec[3],u)

static func arc_axis860(spec:Array,u:float,side:float)->Vector3:
 var a:Vector3=spec[4]
 var b:Vector3=spec[5]
 var e=a.lerp(b,u)
 return basis852(e,side,Basis.IDENTITY).z

static func arc_basis860(spec:Array,u:float,side:float,turn:Basis)->Basis:
 var z=arc_axis860(spec,u,side)
 var before=maxf(0.0,u-.008)
 var after=minf(1.0,u+.008)
 var a=mirror852(arc_grip860(spec,before),side)*.54+arc_axis860(spec,before,side)*.98
 var b=mirror852(arc_grip860(spec,after),side)*.54+arc_axis860(spec,after,side)*.98
 var tangent=b-a
 var x=-tangent+z*tangent.dot(z)
 x=P.normalized839(x,Vector3.UP-z*z.y)
 return turn*Basis(x,z.cross(x).normalized(),z).orthonormalized()

static func edge854(angles:Vector3,grip:Vector3,action:int,p:float,side:float,turn:Basis)->Basis:
 var blade=basis852(angles,side,turn)
 if action not in [0,1,2,3,4,6,7,8]: return blade
 var keys=keys852(action)
 var pa=maxf(0.0,p-.012)
 var pb=minf(1.0,p+.012)
 var a=sample852(keys,pa)
 var b=sample852(keys,pb)
 var ta=turn
 var tb=turn
 if action==8:
  ta=turn*Basis(Vector3.UP,spin855(pa)-spin855(p))
  tb=turn*Basis(Vector3.UP,spin855(pb)-spin855(p))
 var av:Vector3=a[5]
 var bv:Vector3=b[5]
 var ab=basis852(a[6],side,ta)
 var bb=basis852(b[6],side,tb)
 var tip_a=ta*mirror852(av,side)*.55+ab.z*.95
 var tip_b=tb*mirror852(bv,side)*.55+bb.z*.95
 var velocity=tip_b-tip_a
 var transverse=velocity-blade.z*velocity.dot(blade.z)
 if transverse.length_squared()<.000001: return blade
 # Mesh cutting edge is -X. During contact, orient that edge into the sweep.
 var wanted=-transverse.normalized()
 var angle=blade.x.signed_angle_to(wanted,blade.z)
 var influence=smoothstep(.24,.38,p)*(1.0-smoothstep(.76,.91,p))
 var x=blade.x.rotated(blade.z,angle*influence)
 return Basis(x,blade.z.cross(x).normalized(),blade.z).orthonormalized()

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
 var u=current.z-axis*current.z.dot(axis)
 var v=wanted.z-axis*wanted.z.dot(axis)
 if minf(u.length_squared(),v.length_squared())<.08:
  u=current.x-axis*current.x.dot(axis)
  v=wanted.x-axis*wanted.x.dot(axis)
 if minf(u.length_squared(),v.length_squared())<.00001: return
 var angle=clampf(u.normalized().signed_angle_to(v.normalized(),axis),-1.45,1.45)
 var twists:Dictionary=state.get("forearm_roll857",{})
 var old=float(twists.get(forearm,angle))
 var smooth=move_toward(old,angle,deg_to_rad(540.0)*dt)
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
 var result=old.rotated(z,clampf(turn_angle,-deg_to_rad(840.0)*dt,deg_to_rad(840.0)*dt)).normalized()
 axes[id]=result
 old_zs[id]=z
 state.grip_axes859=axes
 state.grip_zs859=old_zs
 return result

static func two_hands852(body:Node3D,sk:Skeleton3D,mp:Dictionary,state:Dictionary,m:Dictionary,weapon:Node3D,g:Vector3,blade:Basis,turn:Basis,side:float,dt:float,stroke:float,crossed:float):
 var right:Dictionary=state.hand_right
 var left:Dictionary=state.hand_left
 var reach_dir=P.normalized839(turn*mirror852(Vector3(g.x,g.y*.55,maxf(.48,g.z)),side),turn*Vector3(0,0,1))
 # The leading shoulder follows its own side of the sword. On reverse
 # cuts the right shoulder reaches across and above the left.
 var right_dir=P.normalized839(reach_dir+turn*Vector3(-side*.60,.24,.10)*crossed,reach_dir)
 var left_dir=P.normalized839(reach_dir+turn*Vector3(side*.48,-.14,.14)*crossed,reach_dir)
 shoulder855(body,sk,mp,26,9,right_dir,maxf(stroke,crossed))
 shoulder855(body,sk,mp,25,6,left_dir,maxf(stroke*.88,crossed*.80))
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
 var roll=clampf(nominal.signed_angle_to(wrap,z),-.55,.55)
 var wrap_target=nominal.rotated(z,roll)
 var long_r=grip_axis859(state,11,nominal,z,wrap_target,dt)
 var long_l=-long_r
 state.wrap861=long_r
 state.wrap_z861=z
 var off_r=z*gap*.5-long_r*float(right.length)
 var off_l=-z*gap*.5-long_l*float(left.length)
 # Project the shared hilt into both reachable volumes. This is solved
 # before either arm is posed, so the hands cannot drift apart.
 var r_limit=rl*.965
 var l_limit=ll*.965
 cr=desired+reach_dir*minf(rl,ll)*.10*stroke
 var previous:Vector3=state.get("hilt857",cr)
 cr=previous.lerp(cr,1.0-exp(-dt*48.0))
 for iteration in range(28):
  cr=rs+(cr+off_r-rs).limit_length(r_limit)-off_r
  cr=ls+(cr+off_l-ls).limit_length(l_limit)-off_l
 state.hilt857=cr
 state.front_reach856=(cr+off_r-rs).length()/maxf(.001,rl)
 state.rear_reach856=(cr+off_l-ls).length()/maxf(.001,ll)
 var wrist_r=cr+off_r
 var wrist_l=cr+off_l
 var natural_r=rs+turn*Vector3(side*.54,-.78,.02)*rl
 var natural_l=ls+turn*Vector3(-side*.54,-.78,.02)*ll
 var elbow_r=wrist_r-long_r*rl*.40
 var elbow_l=wrist_l-long_l*ll*.40
 var aligned_r=natural_r.lerp(elbow_r,.36)
 var aligned_l=natural_l.lerp(elbow_l,.36)
 var crossed_r=rs+turn*Vector3(-side*.22,-.10,.70)*rl
 var crossed_l=ls+turn*Vector3(side*.18,-.72,.45)*ll
 var pole_r=aligned_r.lerp(crossed_r,crossed)
 var pole_l=aligned_l.lerp(crossed_l,crossed)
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

static func walk_foot857(phase:float,duty:float,stride:float,side:float,run:float)->Vector3:
 var lane=side*lerpf(.035,.012,run)
 if phase<duty:
  return Vector3(lane,0.0,lerpf(stride,-stride,phase/duty))
 var u=clampf((phase-duty)/(1.0-duty),0.0,1.0)
 var u2=u*u
 var u3=u2*u
 # Cubic with matching endpoint velocities, not zero-velocity ease
 # at liftoff/landing (which makes the foot jerk in world space).
 var tangent=-2.0*stride*(1.0-duty)/maxf(.01,duty)
 var z=(2.0*u3-3.0*u2+1.0)*(-stride)+(u3-2.0*u2+u)*tangent+(-2.0*u3+3.0*u2)*stride+(u3-u2)*tangent
 var arch=sin(PI*u)
 var lift=lerpf(.040,.15,run)*arch*arch
 return Vector3(lane+side*.009*arch*arch,lift,z)

static func walk_pitch857(phase:float,duty:float,run:float)->float:
 if phase<duty:
  var u=phase/duty
  return lerpf(-.075,0.0,smoothstep(0.0,.22,u))+lerpf(.13,.23,run)*smoothstep(.62,1.0,u)
 var u=(phase-duty)/(1.0-duty)
 return lerpf(lerpf(.13,.23,run),-.075,smoothstep(0.0,1.0,u))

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
  state.entry_time852=0.0
  state.foot_anchors.clear()
 if kind>=0 and not dead:
  state.action=action
  state.phase=lerpf(.02,1.0,game_p) if action in [0,1,2,3,4,6,7] else (lerpf(.02,.88,game_p) if action==8 else game_p)
  state.recovery=0.0
 elif old_kind>=0 and not dead:
  var aa=int(state.action) in [0,1,2,3,4,6,7]
  state.recovery=.38 if aa else .22
  state.recovery_duration858=float(state.recovery)
  state.recovery_pose858=state.get("pose852",guard852()).duplicate()
  state.recovery_blade861=state.get("blade_frame857",Basis.IDENTITY)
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
 var walk=lerpf(float(state.move),moving,1.0-exp(-dt*10.0))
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
 var gait=float(state.get("gait",0.0))+dt*TAU*step_rate*walk
 state.gait=gait
 var recovering=active and kind<0 and int(state.action) in [0,1,2,3,4,6,7]
 var pose=sample852(keys852(int(state.action)),p) if active else guard852()
 if recovering:
  var duration=maxf(.001,float(state.get("recovery_duration858",.38)))
  var u=clampf(1.0-float(state.get("recovery",0.0))/duration,0.0,1.0)
  var t=smoothstep(0.0,1.0,u)
  var from_pose:Array=state.get("recovery_pose858",pose)
  var idle=guard852()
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
  var tucked=Vector3(finish_grip.x*.48,-.67,.40)
  pose[5]=finish_grip.lerp(tucked,smoothstep(0.0,.42,u)).lerp(idle_grip,smoothstep(.35,1.0,u))
 if not active:
  # Quiet upright walking, with heel contact, low swing and gentle toe-off.
  var sway=sin(gait)*walk
  var settle=cos(gait*2.0)
  pose[1]=lerpf(-8.0,lerpf(3.0,6.0,run_weight)*sway,walk)
  pose[2]=lerpf(5.0,-lerpf(3.5,6.0,run_weight)*sway,walk)
  pose[3]=lerpf(2.0,lerpf(3.0,20.0,run_weight),walk)
  pose[4]=lerpf(1.1,2.1,run_weight)*sway
  var carry=Vector3(.015,-.70+.009*settle,.46)
  var run_carry=Vector3(.07,-.65+.015*settle,.53)
  var idle_grip:Vector3=pose[5]
  pose[5]=idle_grip.lerp(carry.lerp(run_carry,run_weight),walk)
  var idle_blade:Vector3=pose[6]
  pose[6]=idle_blade.lerp(Vector3(13,65,4).lerp(Vector3(28,49,2),run_weight),walk)
  var idle_root:Vector3=pose[7]
  pose[7]=idle_root.lerp(Vector3(lerpf(.017,.030,run_weight)*sway,lerpf(-.038,-.073,run_weight)+lerpf(.012,.026,run_weight)*settle,lerpf(.007,.028,run_weight)),walk)
  var duty=lerpf(.59,.46,run_weight)
  var leg:float=rest[12].distance_to(rest[13])+rest[13].distance_to(rest[14])
  var body_scale=maxf(.001,body.global_transform.basis.z.length())
  var stride=clampf(speed_smooth*duty/(2.0*maxf(.25,step_rate)*maxf(.2,leg*body_scale)),0.0,.38)
  for j in range(2):
   var phase=fposmod(gait/TAU+.5*j,1.0)
   var v:Vector3=pose[8+j]
   pose[8+j]=v.lerp(walk_foot857(phase,duty,stride,1.0 if j==0 else -1.0,run_weight),walk)
 if active and not recovering and state.has("entry852"):
  state.entry_time852=float(state.get("entry_time852",0.0))+dt
  var e:Array=state.entry852
  var blend=1.0-smoothstep(0.0,.065,float(state.entry_time852))
  for i in range(1,5): pose[i]=lerpf(float(pose[i]),float(e[i]),blend)
  for i in range(5,10):
   var av:Vector3=pose[i]
   var bv:Vector3=e[i]
   pose[i]=av.lerp(bv,blend)
 # The authored whole-body track is the sole source of the hilt path.
 var prev:Array=state.get("pose852",pose)
 var smooth=1.0-exp(-dt*(40.0 if active else 14.0))
 for i in range(1,5): pose[i]=lerpf(float(prev[i]),float(pose[i]),smooth)
 for i in range(5,10):
  var av:Vector3=prev[i]
  var bv:Vector3=pose[i]
  if i==6:
   av.x=av.x+360.0*round((bv.x-av.x)/360.0)
   av.z=av.z+360.0*round((bv.z-av.z)/360.0)
  # Foot path has its own continuous trajectory; avoid a second lag filter.
  var weight=smooth if active or i<8 else 1.0-exp(-dt*22.0)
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
 var spinning=active and int(state.action)==8
 var stroke=stroke855(int(state.action),p) if active and not recovering else 0.0
 var cross_target=crossed859(int(state.action),p) if active and not recovering else 0.0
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
 if dead: root=Vector3(side*.32*collapse,-.31*kneel-.52*collapse,-.08*kneel+.12*collapse)
 var pivot:Vector3=rest[1]
 holder.transform=Transform3D(rotate*base.basis,pivot+rotate*(base.origin-pivot)+turn*root)
 for id in mp: sk.set_bone_pose_rotation(int(mp[id]),sk.get_bone_rest(int(mp[id])).basis.orthonormalized().get_rotation_quaternion())
 sk.force_update_all_bone_transforms()
 var hip_yaw=float(pose[1])*side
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
  var duty=lerpf(.59,.46,run_weight)
  if not active and walk>.2 and not dead: fp=walk_pitch857(cyc,duty,run_weight)*walk
  elif active and not recovering and int(state.action) in [0,1,2,3,4,6,7]:
   var drive_leg=1 if int(state.action) in [0,2,3,6] else 0
   fp=.19*smoothstep(.30,.58,p)*(1.0-smoothstep(.76,.99,p)) if j==drive_leg else -.07*smoothstep(.15,.28,p)*(1.0-smoothstep(.36,.52,p))
  elif dead: fp=.24*kneel
  if spinning: fp=.12*maxf(0.0,sin(spin855(p)*2.0+(PI if j==1 else 0.0)))
  foot846(body,sk,mp,ids,foot,fp,side*(-.10 if j==0 else .10),state,dt,rotate if dead else turn)
 var blade=basis852(pose[6],side,rotate)
 if active and not recovering: blade=edge854(pose[6],pose[5],int(state.action),p,side,rotate)
 if recovering:
  # Recover directly from the last actual blade orientation. The sword
  # is lifted into guard along one shortest spatial path, not Euler axes.
  var from_blade:Basis=state.get("recovery_blade861",blade)
  var guard_blade=basis852(guard852()[6],side,rotate)
  var u=1.0-clampf(float(state.recovery)/maxf(.001,float(state.get("recovery_duration858",.38))),0.0,1.0)
  blade=Basis(from_blade.get_rotation_quaternion().slerp(guard_blade.get_rotation_quaternion(),smoothstep(.12,1.0,u)))
 if dead:
  var rest_blade=basis852(Vector3(76,-3,0),side,Basis.IDENTITY)
  blade=Basis(blade.get_rotation_quaternion().slerp(rest_blade.get_rotation_quaternion(),collapse))
 blade=transported_blade857(state,blade,dt,spinning,float(state.turn)-last_turn,stroke)
 state.blade_q853=blade.get_rotation_quaternion()
 two_hands852(body,sk,mp,state,m,weapon,pose[5],blade,rotate,side,dt,stroke,cross_weight)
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
