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
 var state={"map":mp,"rest":pts,"hand_right":right,"hand_left":left,"side":side,"clock":0.0,"kind":-99,"phase":0.0,"action":0,"angles":{},"foot_anchors":{},"move":0.0,"turn":0.0,"fall":0.0}
 return state

# Original shoulder-led choreography. All wrist offsets are measured in
# actual arm lengths from the weapon shoulder, NOT from the chest centre.
# t, wrist lateral/up/forward, blade azimuth/elevation,
# pelvis/chest turn, pelvis drop (metres), foot advance (metres).
# Load the hips, open the shoulder, extend through the cut, then follow through.
static func keys846(action:int)->Array:
 var guard=[0.,.24,-.76,.34,76.,-43.,-6.,3.,.035,0.]
 var finish=[1.,.24,-.76,.34,76.,-43.,-6.,3.,.035,0.]
 match action:
  0: return [guard,[.13,.56,-.28,-.18,116.,12.,-15.,-24.,.055,.015],[.26,.62,.28,-.25,139.,49.,-27.,-37.,.08,.06],[.40,.37,.10,.72,60.,30.,-8.,-12.,.045,.16],[.52,-.05,-.20,.96,-10.,-10.,17.,24.,.035,.25],[.68,-.75,-.46,.42,-104.,-36.,32.,36.,.045,.25],[.82,-.80,-.49,.31,-116.,-35.,30.,29.,.055,.21],[.92,-.31,-.68,.32,-30.,-48.,9.,10.,.04,.07],finish]
  1: return [[0.,-.80,-.49,.31,-116.,-35.,30.,29.,.055,.21],[.13,-.65,-.63,.19,-124.,-48.,25.,31.,.085,.05],[.26,-.49,-.62,.53,-92.,-37.,19.,22.,.09,.09],[.42,-.19,-.20,.94,-32.,-13.,5.,8.,.055,.17],[.57,.53,.26,.76,42.,31.,-22.,-30.,.035,.22],[.73,.76,.45,.32,111.,52.,-30.,-38.,.04,.19],[.82,.73,.37,.16,127.,42.,-26.,-27.,.04,.15],[.92,.42,-.37,.19,99.,-18.,-14.,-7.,.04,.04],finish]
  2: return [[0.,.73,.37,.16,127.,42.,-26.,-27.,.04,.15],[.14,.77,-.08,-.28,146.,6.,-29.,-40.,.07,.02],[.28,.87,-.16,.12,116.,0.,-24.,-33.,.085,.08],[.43,.40,-.12,.86,49.,5.,-4.,-8.,.055,.20],[.56,-.28,-.14,.91,-32.,2.,22.,32.,.035,.27],[.71,-.91,-.22,.28,-123.,-8.,37.,42.,.05,.23],[.82,-.87,-.31,.15,-140.,-16.,32.,31.,.055,.19],[.93,-.24,-.67,.25,-30.,-39.,8.,10.,.04,.06],finish]
  3: return [guard,[.15,.63,.27,-.27,145.,53.,-29.,-39.,.07,.05],[.31,.48,.19,.44,83.,43.,-15.,-24.,.075,.12],[.48,.12,-.16,.97,12.,-4.,13.,21.,.035,.27],[.66,-.81,-.40,.49,-103.,-36.,37.,41.,.045,.30],[.82,-.85,-.48,.18,-130.,-40.,33.,30.,.05,.24],finish]
  4: return [guard,[.15,-.68,-.57,.24,-125.,-42.,29.,36.,.07,.05],[.32,-.48,-.39,.73,-75.,-27.,17.,25.,.075,.12],[.48,.13,.04,.97,15.,13.,-12.,-20.,.035,.27],[.67,.76,.37,.48,108.,48.,-37.,-41.,.045,.30],[.82,.83,.30,.18,130.,38.,-33.,-30.,.05,.24],finish]
  5: return [guard,[.20,-.16,-.30,.69,8.,64.,-8.,-5.,.065,.07],[.43,-.13,-.26,.72,9.,62.,-8.,-5.,.06,.08],[.76,-.14,-.30,.67,12.,61.,-6.,-4.,.055,.06],finish]
  6: return [guard,[.18,.62,-.48,-.38,144.,-16.,-26.,-32.,.085,.06],[.38,.78,-.36,-.04,129.,-10.,-31.,-38.,.08,.11],[.54,.30,-.20,.90,42.,3.,-4.,-6.,.045,.25],[.69,-.67,-.20,.66,-83.,2.,29.,36.,.035,.28],[.82,-.92,-.33,.14,-137.,-14.,33.,29.,.05,.23],finish]
  7: return [guard,[.18,-.70,-.49,.14,-132.,-16.,26.,32.,.085,.06],[.38,-.77,-.36,.35,-107.,-9.,31.,38.,.08,.11],[.54,-.25,-.20,.92,-34.,3.,4.,6.,.045,.25],[.69,.69,-.19,.64,84.,2.,-29.,-36.,.035,.28],[.82,.91,-.30,.14,136.,-14.,-33.,-29.,.05,.23],finish]
  8: return [guard,[.14,.71,.20,-.30,139.,39.,-26.,-32.,.065,.02],[.32,.62,.03,.70,68.,14.,-10.,-14.,.055,.10],[.50,-.15,-.12,.95,-27.,4.,16.,25.,.035,.19],[.67,-.92,-.20,.29,-123.,-8.,31.,33.,.045,.19],[.82,-.72,-.44,.12,-133.,-26.,21.,20.,.05,.15],finish]
  9: return [guard,[.38,.53,.02,.28,80.,49.,-12.,-14.,.04,0.],[1.,.53,.02,.28,80.,49.,-12.,-14.,.04,0.]]
 return [guard,finish]

static func sample846(keys:Array,t:float)->Array:
 t=clampf(t,0,1)
 for j in range(1,keys.size()):
  var a:Array=keys[j-1]
  var b:Array=keys[j]
  if t>float(b[0]): continue
  var prev:Array=keys[maxi(0,j-2)]
  var next:Array=keys[mini(keys.size()-1,j+1)]
  var span=maxf(.001,float(b[0])-float(a[0]))
  var u=clampf((t-float(a[0]))/span,0,1)
  var u2=u*u
  var u3=u2*u
  var out=[t]
  for k in range(1,10):
   var da=0.0 if j==1 else (float(b[k])-float(prev[k]))*span/maxf(.001,float(b[0])-float(prev[0]))
   var db=0.0 if j==keys.size()-1 else (float(next[k])-float(a[k]))*span/maxf(.001,float(next[0])-float(a[0]))
   out.append((2*u3-3*u2+1)*float(a[k])+(u3-2*u2+u)*da+(-2*u3+3*u2)*float(b[k])+(u3-u2)*db)
  return out
 return keys[-1].duplicate()

static func direction846(a:Array,side:float)->Vector3:
 var az=deg_to_rad(float(a[4]))
 var e=deg_to_rad(float(a[5]))
 return Vector3(side*sin(az)*cos(e),sin(e),cos(az)*cos(e))

static func grip846(a:Array,side:float)->Vector3:
 return Vector3(side*float(a[1]),float(a[2]),float(a[3]))

static func tip846(a:Array,side:float,length:float)->Vector3:
 return grip846(a,side)+direction846(a,side)*length

static func rotation846(body:Node3D,sk:Skeleton3D,idx:int,degrees:Vector3):
 var q=sk.get_bone_rest(idx).basis.orthonormalized().get_rotation_quaternion()
 var rest=sk.get_bone_global_rest(idx).basis.orthonormalized()
 var conv=P.world_basis839(body,sk)
 var a=rest.inverse()*conv.inverse()*Basis.from_euler(degrees*PI/180.0)*conv*rest
 sk.set_bone_pose_rotation(idx,q*a.get_rotation_quaternion())

static func foot846(body:Node3D,sk:Skeleton3D,mp:Dictionary,ids:Array,target:Vector3,pitch:float,yaw:float):
 var a:int=mp[ids[0]]
 var b:int=mp[ids[1]]
 var c:int=mp[ids[2]]
 var hip=P.body_point839(body,sk,a)
 P.limb839(body,sk,a,b,c,target,hip+Vector3(0,-.4,.70),1.0)
 var conv=P.world_basis839(body,sk)
 var rest=sk.get_bone_global_rest(c).basis.orthonormalized()
 var rot=conv.inverse()*Basis.from_euler(Vector3(pitch,yaw,0))*conv
 P.set_global_basis839(sk,c,rot*rest)
 if mp.has(ids[3]):
  rotation846(body,sk,int(mp[ids[3]]),Vector3(-rad_to_deg(pitch)*.60,0,0))

# First-cut prototype: manually authored whole-body key poses.
# Vectors in anatomical coordinates: +X sword-side, +Y up, +Z forward.
# Columns: time, pelvis Euler, chest Euler, head Euler, R upper/fore,
# L upper/fore, L thigh/shin, R thigh/shin, blade, pelvis translation.
# FK segment directions are independent key poses, not IK wrist goals.
static func first_keys848()->Array:
 # Reference silhouettes: low relaxed guard, deep diagonal load, sword behind
 # shoulder with the free arm leading, full extension, long follow-through.
 var guard=[0.,Vector3(4,-10,-2),Vector3(4,8,2),Vector3(-5,2,0),Vector3(.20,-.97,.12),Vector3(.05,-.88,.47),Vector3(-.17,-.98,.08),Vector3(-.04,-.87,.48),Vector3(-.12,-.91,.40),Vector3(.01,-.97,-.22),Vector3(.10,-.96,-.24),Vector3(-.01,-.99,-.10),Vector3(.44,-.83,.34),Vector3.ZERO]
 var finish=guard.duplicate()
 finish[0]=1.
 return [guard,
  [.10,Vector3(9,-24,6),Vector3(12,-22,5),Vector3(-8,39,-6),Vector3(.30,-.93,.22),Vector3(-.22,-.73,.65),Vector3(-.62,-.48,-.62),Vector3(-.35,-.38,-.85),Vector3(-.13,-.72,.68),Vector3(.01,-.96,-.28),Vector3(.14,-.91,-.39),Vector3(-.02,-.98,-.19),Vector3(.23,-.92,.32),Vector3.ZERO],
  [.25,Vector3(12,-35,6),Vector3(9,-37,4),Vector3(-9,62,-4),Vector3(.67,.16,-.73),Vector3(.32,.55,-.76),Vector3(-.44,-.55,.71),Vector3(.02,.13,.99),Vector3(-.15,-.73,.66),Vector3(.02,-.97,-.23),Vector3(.13,-.94,-.31),Vector3(-.02,-.97,-.20),Vector3(-.08,.47,-.88),Vector3.ZERO],
  [.34,Vector3(13,-14,1),Vector3(12,-28,3),Vector3(-10,38,-3),Vector3(.72,.15,-.67),Vector3(.36,.60,.71),Vector3(-.41,-.45,.79),Vector3(-.18,-.13,.98),Vector3(-.13,-.78,.61),Vector3(.01,-.98,-.20),Vector3(.10,-.89,-.45),Vector3(-.02,-.96,-.27),Vector3(.61,.63,-.48),Vector3.ZERO],
  [.43,Vector3(17,19,-5),Vector3(14,10,-4),Vector3(-12,-24,3),Vector3(.44,-.03,.90),Vector3(.17,-.08,.98),Vector3(-.80,-.45,-.40),Vector3(-.42,-.55,-.72),Vector3(-.13,-.79,.59),Vector3(.02,-.99,-.12),Vector3(.10,-.82,-.56),Vector3(-.02,-.95,-.31),Vector3(.58,-.42,.70),Vector3.ZERO],
  [.54,Vector3(18,39,-7),Vector3(11,38,-5),Vector3(-14,-65,5),Vector3(-.57,-.28,.77),Vector3(-.64,-.30,.70),Vector3(-.68,-.40,-.62),Vector3(-.52,-.44,-.73),Vector3(-.14,-.80,.58),Vector3(.02,-.99,-.11),Vector3(.12,-.81,-.57),Vector3(-.02,-.94,-.34),Vector3(-.84,-.43,.33),Vector3.ZERO],
  [.70,Vector3(12,45,-6),Vector3(8,37,-5),Vector3(-9,-70,4),Vector3(-.88,-.43,.18),Vector3(-.91,-.40,.10),Vector3(-.66,-.60,-.45),Vector3(-.38,-.58,-.72),Vector3(-.12,-.83,.54),Vector3(.02,-.99,-.09),Vector3(.11,-.82,-.56),Vector3(-.02,-.95,-.30),Vector3(-.94,-.34,-.05),Vector3.ZERO],
  [.83,Vector3(9,27,-3),Vector3(5,20,-2),Vector3(-7,-42,2),Vector3(-.65,-.75,.10),Vector3(-.71,-.66,.25),Vector3(-.27,-.91,.31),Vector3(-.06,-.73,.68),Vector3(-.12,-.89,.44),Vector3(.02,-.98,-.18),Vector3(.10,-.91,-.40),Vector3(-.02,-.98,-.17),Vector3(-.59,-.77,.24),Vector3.ZERO],finish]

# Independent contact choreography in units of the imported leg length.
# Each foot has an authored stance, step, plant, and recovery.
# The pelvis follows the support transfer rather than wobbling on the spot.
static func first_step849(t:float,j:int)->Vector3:
 var keys:Array
 if j==0:
  keys=[[0.,Vector3(-.18,0,.19)],[.10,Vector3(-.18,0,.19)],[.18,Vector3(-.23,.10,.35)],[.26,Vector3(-.25,.06,.53)],[.32,Vector3(-.25,0,.62)],[.78,Vector3(-.25,0,.62)],[.88,Vector3(-.21,.085,.37)],[1.,Vector3(-.18,0,.19)]]
 else:
  keys=[[0.,Vector3(.18,0,-.22)],[.34,Vector3(.18,0,-.22)],[.49,Vector3(.20,.035,-.29)],[.66,Vector3(.20,.045,-.29)],[.79,Vector3(.20,.045,-.29)],[.90,Vector3(.18,0,-.22)],[1.,Vector3(.18,0,-.22)]]
 for j2 in range(1,keys.size()):
  var a:Array=keys[j2-1]
  var b:Array=keys[j2]
  if t>float(b[0]): continue
  var av:Vector3=a[1]
  var bv:Vector3=b[1]
  var u=smoothstep(0.,1.,clampf((t-float(a[0]))/maxf(.001,float(b[0])-float(a[0])),0.,1.))
  return av.lerp(bv,u)
 return keys[-1][1]

static func first_pelvis849(t:float)->Vector3:
 var keys=[[0.,Vector3(.015,-.10,-.015)],[.10,Vector3(.11,-.22,-.105)],[.25,Vector3(.09,-.24,-.055)],[.34,Vector3(-.035,-.19,.12)],[.43,Vector3(-.16,-.20,.29)],[.54,Vector3(-.19,-.25,.36)],[.70,Vector3(-.17,-.24,.39)],[.83,Vector3(-.10,-.17,.25)],[1.,Vector3(.015,-.10,-.015)]]
 for j in range(1,keys.size()):
  var a:Array=keys[j-1]
  var b:Array=keys[j]
  if t>float(b[0]): continue
  var av:Vector3=a[1]
  var bv:Vector3=b[1]
  var u=smoothstep(0.,1.,clampf((t-float(a[0]))/maxf(.001,float(b[0])-float(a[0])),0.,1.))
  return av.lerp(bv,u)
 return keys[-1][1]

static func first_sample848(t:float)->Array:
 var keys=first_keys848()
 t=clampf(t,0.0,1.0)
 for j in range(1,keys.size()):
  var a:Array=keys[j-1]
  var b:Array=keys[j]
  if t>float(b[0]): continue
  var u=clampf((t-float(a[0]))/maxf(.001,float(b[0])-float(a[0])),0.0,1.0)
  # Ease at the loaded pose and recovery, keep the actual strike moving.
  if j==1 or j==2 or j>=7: u=smoothstep(0.0,1.0,u)
  var out=[t]
  for k in range(1,a.size()):
   var av:Vector3=a[k]
   var bv:Vector3=b[k]
   out.append(av.lerp(bv,u))
  return out
 return keys[-1]

static func anatomical848(v:Vector3,side:float)->Vector3:
 return Vector3(v.x*side,v.y,v.z)

static func fk_segment848(body:Node3D,sk:Skeleton3D,bone:int,child:int,target:Vector3):
 var current=sk.get_bone_global_pose(child).origin-sk.get_bone_global_pose(bone).origin
 var desired=P.world_basis839(body,sk).inverse()*target
 P.swing839(sk,bone,current,desired,1.0)

static func first_arm848(body:Node3D,sk:Skeleton3D,mp:Dictionary,pose:Array,side:float,right:bool):
 var ids=[9,10,11] if right else [6,7,8]
 var k=4 if right else 6
 fk_segment848(body,sk,int(mp[ids[0]]),int(mp[ids[1]]),anatomical848(pose[k],side))
 fk_segment848(body,sk,int(mp[ids[1]]),int(mp[ids[2]]),anatomical848(pose[k+1],side))

# Hand-authored silhouette keys: t, hips, chest, head, right wrist,
# right elbow pole, left wrist, left elbow pole, blade, root, left/right foot.
# Positions in anatomical body coordinates, scaled to imported limb lengths.
const CUT_VARIANT851=11
static func authored_keys851(action:int)->Array:
 var guard=[0.,Vector3(4,-10,0),Vector3(3,5,0),Vector3(-3,5,0),Vector3(.23,-.84,.28),Vector3(.55,-.65,-.10),Vector3(-.20,-.86,.24),Vector3(-.52,-.64,-.10),Vector3(.48,-.82,.28),Vector3(0,-.10,0),Vector3(-.12,0,.16),Vector3(.12,0,-.18)]
 var finish=guard.duplicate()
 finish[0]=1.0
 var keys:Array
 if CUT_VARIANT851==11:
  keys=[guard,
   [.14,Vector3(13,-28,6),Vector3(9,-27,4),Vector3(-8,45,-5),Vector3(.49,-.48,-.25),Vector3(.88,-.36,-.25),Vector3(-.44,-.53,.45),Vector3(-.75,-.42,-.15),Vector3(.62,-.61,-.49),Vector3(.09,-.19,-.10),Vector3(-.17,.09,.32),Vector3(.12,0,-.18)],
   [.27,Vector3(10,-32,5),Vector3(-8,-30,5),Vector3(-2,49,-6),Vector3(.42,.46,-.35),Vector3(.90,.19,-.37),Vector3(-.37,-.28,.67),Vector3(-.70,-.52,.03),Vector3(.05,.33,-.94),Vector3(.06,-.17,-.02),Vector3(-.18,0,.52),Vector3(.12,0,-.18)],
   [.39,Vector3(14,7,-2),Vector3(5,-13,1),Vector3(-8,7,0),Vector3(.44,.33,.76),Vector3(.85,.03,.02),Vector3(-.53,-.58,.30),Vector3(-.70,-.48,-.25),Vector3(.47,.65,.59),Vector3(-.05,-.18,.17),Vector3(-.18,0,.52),Vector3(.12,0,-.18)],
   [.49,Vector3(18,28,-6),Vector3(13,27,-5),Vector3(-15,-44,5),Vector3(-.32,-.38,.86),Vector3(.13,-.65,.60),Vector3(-.73,-.43,-.46),Vector3(-.77,-.35,-.38),Vector3(-.45,-.62,.64),Vector3(-.11,-.23,.32),Vector3(-.18,0,.52),Vector3(.15,.025,-.22)],
   [.65,Vector3(13,37,-5),Vector3(8,32,-3),Vector3(-10,-58,4),Vector3(-.78,-.49,.32),Vector3(-.20,-.88,.25),Vector3(-.68,-.57,-.38),Vector3(-.75,-.40,-.30),Vector3(-.86,-.47,.15),Vector3(-.13,-.22,.34),Vector3(-.18,0,.52),Vector3(.15,.03,-.22)],
   [.79,Vector3(8,23,-3),Vector3(6,18,-2),Vector3(-7,-34,2),Vector3(-.65,-.67,.29),Vector3(-.12,-.83,.13),Vector3(-.43,-.74,-.12),Vector3(-.65,-.55,-.17),Vector3(-.72,-.66,.21),Vector3(-.08,-.17,.24),Vector3(-.18,0,.52),Vector3(.15,.02,-.22)],
   [.90,Vector3(6,4,-1),Vector3(3,6,0),Vector3(-4,-7,0),Vector3(-.12,-.81,.38),Vector3(.35,-.77,.04),Vector3(-.23,-.83,.24),Vector3(-.51,-.62,-.04),Vector3(.10,-.93,.35),Vector3(-.02,-.12,.10),Vector3(-.15,.07,.32),Vector3(.12,0,-.18)],finish]
 else:
  # Lower, sweeping diagonal with a longer loading arc and a lateral finish.
  keys=[guard,
   [.12,Vector3(9,-22,5),Vector3(9,-24,4),Vector3(-6,37,-4),Vector3(.52,-.65,-.26),Vector3(.88,-.45,-.30),Vector3(-.34,-.48,.65),Vector3(-.70,-.50,.08),Vector3(.79,-.27,-.55),Vector3(.10,-.19,-.11),Vector3(-.20,.06,.29),Vector3(.16,0,-.20)],
   [.24,Vector3(12,-38,7),Vector3(12,-34,6),Vector3(-8,60,-6),Vector3(.76,-.14,-.51),Vector3(.90,-.24,-.24),Vector3(-.48,-.28,.67),Vector3(-.74,-.52,.11),Vector3(.34,.04,-.94),Vector3(.13,-.25,-.07),Vector3(-.23,0,.48),Vector3(.16,0,-.20)],
   [.35,Vector3(15,-10,1),Vector3(12,-22,3),Vector3(-9,25,-2),Vector3(.82,-.20,.42),Vector3(.92,-.48,.04),Vector3(-.60,-.43,.36),Vector3(-.75,-.49,.00),Vector3(.93,.06,.36),Vector3(.01,-.24,.11),Vector3(-.23,0,.48),Vector3(.16,0,-.20)],
   [.46,Vector3(19,25,-7),Vector3(15,22,-5),Vector3(-13,-40,6),Vector3(.02,-.15,.94),Vector3(.65,-.56,.42),Vector3(-.78,-.35,-.38),Vector3(-.82,-.40,-.24),Vector3(-.08,-.15,.98),Vector3(-.12,-.24,.30),Vector3(-.23,0,.48),Vector3(.18,.03,-.24)],
   [.60,Vector3(16,43,-6),Vector3(12,37,-5),Vector3(-12,-66,5),Vector3(-.90,-.25,.16),Vector3(-.46,-.66,.26),Vector3(-.68,-.52,-.48),Vector3(-.77,-.37,-.40),Vector3(-.97,-.15,.18),Vector3(-.19,-.25,.36),Vector3(-.23,0,.48),Vector3(.18,.04,-.24)],
   [.77,Vector3(10,37,-4),Vector3(7,26,-3),Vector3(-8,-53,3),Vector3(-.83,-.45,.23),Vector3(-.30,-.79,.12),Vector3(-.44,-.73,-.29),Vector3(-.65,-.58,-.23),Vector3(-.83,-.53,.14),Vector3(-.15,-.20,.26),Vector3(-.23,0,.48),Vector3(.18,.03,-.24)],
   [.90,Vector3(6,8,-1),Vector3(4,8,0),Vector3(-4,-10,0),Vector3(-.19,-.79,.37),Vector3(.25,-.78,.07),Vector3(-.23,-.83,.24),Vector3(-.51,-.62,-.04),Vector3(-.12,-.94,.31),Vector3(-.04,-.13,.08),Vector3(-.18,.065,.30),Vector3(.16,0,-.20)],finish]
 # Second cut has a distinct low-to-high diagonal; third is a level sweep.
 if action==1:
  var second:Array=[]
  for k in keys:
   var x:Array=k.duplicate()
   for i in [1,2,3]:
    var q:Vector3=x[i]
    x[i]=Vector3(q.x,-q.y,-q.z)
   for i in [4,5,6,7,8]:
    var v:Vector3=x[i]
    x[i]=Vector3(-v.x,v.y,v.z)
   if float(x[0])>.10 and float(x[0])<.8:
    var wrist:Vector3=x[4]
    var dir:Vector3=x[8]
    x[4]=Vector3(wrist.x,lerpf(-.55,.50,smoothstep(.24,.67,float(x[0]))),wrist.z).limit_length(.97)
    x[8]=Vector3(dir.x,lerpf(-.58,.57,smoothstep(.24,.67,float(x[0]))),dir.z).normalized()
   second.append(x)
  second[0]=guard
  second[-1]=finish
  return second
 if action==2:
  var third:Array=[]
  for k in keys:
   var x:Array=k.duplicate()
   if float(x[0])>.10 and float(x[0])<.8:
    var wrist:Vector3=x[4]
    var dir:Vector3=x[8]
    x[4]=Vector3(wrist.x,-.08,wrist.z).limit_length(.97)
    x[8]=Vector3(dir.x,.02,dir.z).normalized()
   third.append(x)
  return third
 return keys

static func euler851(v:Vector3,side:float)->Vector3:
 return Vector3(v.x,v.y*side,v.z*side)

# Bake each authored pose once into actual local bone quaternion tracks.
# Runtime playback samples those tracks; no moving wrist target or runtime IK
# on the three basic attacks. Leg contact is solved only at the authored keys.
static func bake851(body:Node3D,sk:Skeleton3D,holder:Node3D,base:Transform3D,state:Dictionary,action:int)->Dictionary:
 var mp:Dictionary=state.map
 var rest:Dictionary=state.rest
 var side:float=state.side
 var saved=holder.transform
 var saved_q={}
 for id in mp: saved_q[id]=sk.get_bone_pose_rotation(int(mp[id]))
 var clip=Animation.new()
 clip.length=1.0
 var tracks={}
 for id in mp:
  var track=clip.add_track(Animation.TYPE_ROTATION_3D)
  clip.track_set_path(track,NodePath("Skeleton3D:"+sk.get_bone_name(int(mp[id]))))
  tracks[id]=track
 var root_track=clip.add_track(Animation.TYPE_POSITION_3D)
 clip.track_set_path(root_track,NodePath("MeshRoot"))
 var leg_length:float=rest[12].distance_to(rest[13])+rest[13].distance_to(rest[14])
 var right:Dictionary=state.hand_right
 var left:Dictionary=state.hand_left
 var keys=authored_keys851(action)
 for key in keys:
  var t:float=key[0]
  var shift=anatomical848(key[9],side)*leg_length
  holder.transform=Transform3D(base.basis,base.origin+shift)
  for id in mp: sk.set_bone_pose_rotation(int(mp[id]),sk.get_bone_rest(int(mp[id])).basis.orthonormalized().get_rotation_quaternion())
  sk.force_update_all_bone_transforms()
  rotation846(body,sk,int(mp[1]),euler851(key[1],side))
  rotation846(body,sk,int(mp[2]),euler851(key[2],side)*.40)
  if mp.has(29): rotation846(body,sk,int(mp[29]),euler851(key[2],side)*.30)
  rotation846(body,sk,int(mp[3]),euler851(key[2],side)*.30)
  if mp.has(4): rotation846(body,sk,int(mp[4]),euler851(key[3],side)*.35)
  rotation846(body,sk,int(mp[5]),euler851(key[3],side)*.65)
  sk.force_update_all_bone_transforms()
  for j in range(2):
   var ids=[12,13,14,27] if j==0 else [15,16,17,28]
   var foot:Vector3=rest[ids[2]]+anatomical848(key[10+j],side)*leg_length
   foot846(body,sk,mp,ids,foot,0.0,(-side if j==0 else side)*.18)
  for j in range(2):
   var ids=[9,10,11] if j==0 else [6,7,8]
   var shoulder=P.body_point839(body,sk,int(mp[ids[0]]))
   var elbow=P.body_point839(body,sk,int(mp[ids[1]]))
   var wrist=P.body_point839(body,sk,int(mp[ids[2]]))
   var length=shoulder.distance_to(elbow)+elbow.distance_to(wrist)
   var offset=anatomical848(key[4+2*j],side).limit_length(.96)*length
   var pole=shoulder+anatomical848(key[5+2*j],side)*length
   P.limb839(body,sk,int(mp[ids[0]]),int(mp[ids[1]]),int(mp[ids[2]]),shoulder+offset,pole,1.0)
  var actual_wrist=P.body_point839(body,sk,int(mp[11]))
  var elbow=P.body_point839(body,sk,int(mp[10]))
  var forearm=P.normalized839(actual_wrist-elbow,Vector3.DOWN)
  var direction=anatomical848(key[8],side).normalized()
  var dot=direction.dot(forearm)
  var across=direction-forearm*dot
  if across.length_squared()>.00001:
   var allowed=clampf(dot,-.75,.75)
   direction=(across.normalized()*sqrt(1.0-allowed*allowed)+forearm*allowed).normalized()
  var palm_long=P.normalized839(forearm-direction*forearm.dot(direction),Vector3.DOWN)
  var edge=direction.cross(palm_long).normalized()
  var blade=Basis(edge,direction.cross(edge).normalized(),direction).orthonormalized()
  var palm_axes=Basis(blade.z,-blade.y,blade.x).orthonormalized()
  P.set_global_basis839(sk,int(mp[11]),P.world_basis839(body,sk).inverse()*palm_axes*right.frame.inverse())
  var lw=P.body_point839(body,sk,int(mp[8]))
  var le=P.body_point839(body,sk,int(mp[7]))
  var ll=P.normalized839(lw-le,Vector3.DOWN)
  var lx=P.normalized839(Vector3(-side,0,0)-ll*ll.dot(Vector3(-side,0,0)),Vector3.RIGHT)
  var lframe=Basis(lx,ll,lx.cross(ll).normalized()).orthonormalized()
  P.set_global_basis839(sk,int(mp[8]),P.world_basis839(body,sk).inverse()*lframe*left.frame.inverse())
  sk.force_update_all_bone_transforms()
  for id in mp:
   clip.rotation_track_insert_key(int(tracks[id]),t,sk.get_bone_pose_rotation(int(mp[id])).normalized())
  clip.position_track_insert_key(root_track,t,shift)
 holder.transform=saved
 for id in mp: sk.set_bone_pose_rotation(int(mp[id]),saved_q[id])
 sk.force_update_all_bone_transforms()
 return {"clip":clip,"tracks":tracks,"root":root_track}

static func playback851(body:Node3D,sk:Skeleton3D,holder:Node3D,base:Transform3D,weapon:Node3D,m:Dictionary,state:Dictionary,action:int,p:float,dt:float,active:bool):
 var clips:Dictionary=state.get("clips851",{})
 if not clips.has(action): clips[action]=bake851(body,sk,holder,base,state,action)
 state.clips851=clips
 var data:Dictionary=clips[action]
 var clip:Animation=data.clip
 var mp:Dictionary=state.map
 var shift=clip.position_track_interpolate(int(data.root),p)
 holder.transform=Transform3D(base.basis,base.origin+shift)
 state.pose_shift850=shift
 var old:Dictionary=state.get("transition851",{})
 var prior=int(state.get("clip_action851",-99))
 if prior!=action or bool(state.get("clip_active851",false))!=active:
  old={}
  for id in mp: old[id]=sk.get_bone_pose_rotation(int(mp[id]))
  state.transition851=old
  state.transition_time851=0.0
 state.clip_action851=action
 state.clip_active851=active
 var transition=float(state.get("transition_time851",0.0))+dt
 state.transition_time851=transition
 var blend=smoothstep(0.0,.055,transition)
 for id in mp:
  var q=clip.rotation_track_interpolate(int(data.tracks[id]),p)
  if old.has(id) and blend<1.0:
   var q0:Quaternion=old[id]
   q=q0.slerp(q,blend)
  sk.set_bone_pose_rotation(int(mp[id]),q)
 sk.force_update_all_bone_transforms()
 var right:Dictionary=state.hand_right
 var left:Dictionary=state.hand_left
 var frame=P.world_basis839(body,sk)*sk.get_bone_global_pose(int(mp[11])).basis.orthonormalized()*right.frame
 var z=frame.x.normalized()
 var x=frame.z.normalized()
 var blade=Basis(x,z.cross(x).normalized(),z).orthonormalized()
 var scale_weapon=clampf(float(right.length)/.085,.57,.73)
 m.weapon_scale841=scale_weapon
 var palm=P.body_point839(body,sk,int(mp[11]))+frame.y.normalized()*float(right.length)
 weapon.transform=Transform3D(blade.scaled(Vector3.ONE*scale_weapon),palm+z*(.09*scale_weapon))
 state.tip847=body.to_global(palm+z*(1.25*scale_weapon))
 state.blade=blade
 state.grip=.86
 state.off=.26
 P.grip839(sk,right,.86)
 P.grip839(sk,left,.26)
 sk.force_update_all_bone_transforms()
 var labels=["akane_cut_down","akane_cut_up","akane_cut_cross"]
 state.name=labels[action] if active else "akane_guard_idle"
 if active and int(state.kind)<0: state.name="recovery:"+str(state.name)
 m.authored846=state

static func action846(kind:int,variant:int,reverse:bool)->int:
 match kind:
  0: return 4 if reverse else 3
  1: return 5
  2: return 7 if reverse else 6
  3: return 8
  4: return 9
  5: return posmod(variant,3)
 return -1

static func drive(m:Dictionary,weapon:Node3D,dt:float)->bool:
 var sk:Skeleton3D=m.mesh_skeleton837
 var body:Node3D=m.body
 var holder:Node3D=m.mesh837
 var base:Transform3D=m.mesh_base837
 var state:Dictionary=m.get("authored846",{})
 if state.is_empty(): state=initialize(m)
 if state.is_empty(): return false
 var mp:Dictionary=state.map
 var info:Dictionary=m.get("motion839",{})
 var kind=int(info.get("kind",-1))
 var game_p=clampf(float(info.get("p",0.0)),0,1)
 var action=action846(kind,int(info.get("variant",0)),bool(info.get("reverse",false)))
 var moving=clampf(float(info.get("move",0.0)),0,1)
 var dead=bool(info.get("dead",false))
 dt=clampf(dt,.001,.05)
 var old_kind=int(state.kind)
 var restarted=kind>=0 and (old_kind!=kind or int(state.action)!=action or game_p+.12<float(state.get("game_p",0.0)))
 if restarted:
  state.entry_pose=state.get("key",keys846(-1)[0]).duplicate()
  state.entry_time=0.0
  state.foot_anchors.clear()
  state.last_stance847={}
 if kind>=0 and not dead:
  state.action=action
  # The actual attack portion occupies 78%; retain visual-only recovery.
  state.phase=game_p if action==5 or action==9 else lerpf(.03,.82,game_p)
  state.recovery=0.0
 elif old_kind>=0 and not dead:
  state.recovery=.30
  state.exit_phase=float(state.phase)
 elif float(state.get("recovery",0.0))>0.0:
  state.recovery=maxf(0.0,float(state.recovery)-dt)
  state.phase=lerpf(float(state.get("exit_phase",.78)),1.0,1.0-float(state.recovery)/.30)
 else:
  state.phase=1.0
  state.action=-1
 state.kind=kind
 state.game_p=game_p
 var p=float(state.phase)
 var active=int(state.action)>=0 and not dead
 var side:float=state.side
 var first=active and int(state.action)==0
 var first_pose:Array=first_sample848(p) if first else []
 var clock=float(state.clock)+dt
 state.clock=clock
 state.move=lerpf(float(state.move),moving,1.0-exp(-dt*14.0))
 var walk=float(state.move)
 # Match idle silhouette to the attack's opening pose, without freezing running.
 var low_guard=not active and not dead and walk<.12
 if low_guard: first_pose=first_sample848(0.0)
 if (active and int(state.action) in [0,1,2]) or low_guard:
  playback851(body,sk,holder,base,weapon,m,state,int(state.action) if active else 0,p if active else 0.0,dt,active)
  return true
 state.clip_action851=-99
 var world_pos=body.global_position
 var old_pos:Vector3=state.get("last_root847",world_pos)
 var measured=(world_pos-old_pos)/dt
 state.last_root847=world_pos
 var speed=Vector2(measured.x,measured.z).length()
 if speed>24.0: speed=0.0
 var pace=clampf(speed/5.8,0.0,1.25)
 # Use actual translation when available, but keep the menu preview stable.
 var gait=float(state.get("gait",0.0))+dt*TAU*lerpf(1.5,2.1,clampf(pace,0.0,1.0))*walk
 state.gait=gait
 var keys=keys846(int(state.action))
 var a=sample846(keys,p) if active else keys846(-1)[0].duplicate()
 var recovery=kind<0 and active
 if not active:
  a[1]=lerpf(.24,.31,walk)
  a[2]=lerpf(-.76,-.81,walk)+.009*sin(clock*2.4)*(1.0-walk)
  a[3]=lerpf(.34,-.16,walk)+.08*sin(gait)*walk
  a[4]=lerpf(76.,146.,walk)
  a[5]=lerpf(-43.,-23.,walk)
  a[8]=lerpf(.035+.003*sin(clock*2.4),.065+.011*cos(2*gait),walk)
  a[6]=lerpf(-6.,4.0*sin(gait),walk)
  a[7]=lerpf(3.,-7.0*sin(gait),walk)
 if active and state.has("entry_pose"):
  state.entry_time=float(state.get("entry_time",0.0))+dt
  var entry:Array=state.entry_pose
  var entry_weight=1.0-smoothstep(0.0,.11,float(state.entry_time))
  for i in range(1,10): a[i]=lerpf(float(a[i]),float(entry[i]),entry_weight)
 var prev:Array=state.get("key",a)
 var smooth=1.0-exp(-dt*(44.0 if active else 18.0))
 for i in range(1,10): a[i]=lerpf(float(prev[i]),float(a[i]),smooth)
 state.key=a.duplicate()
 var fall=move_toward(float(state.fall),1.0 if dead else 0.0,dt*1.7)
 state.fall=fall
 var spin=TAU*smoothstep(.12,.82,p) if active and int(state.action)==8 else 0.0
 var turn=lerp_angle(float(state.turn),spin,1.0-exp(-dt*36.0))
 state.turn=turn
 var rotate=Basis(Vector3.UP,turn)*Basis(Vector3.RIGHT,-fall*1.43)
 var weight=sin(PI*clampf(p,0.0,1.0)) if active else 0.0
 var thrust=float(a[9])*.37 if active else 0.0
 var drop=float(a[8])+weight*.015
 var rest:Dictionary=state.rest
 var pivot:Vector3=rest[1]
 var shift=Vector3(side*.008*sin(gait)*walk+side*float(a[6])*.0014*weight,-drop-fall*.97,.035*walk+thrust-fall*.18)
 if first or low_guard:
  var support_length:float=rest[12].distance_to(rest[13])+rest[13].distance_to(rest[14])
  shift=anatomical848(first_pelvis849(p if first else 0.0),side)*support_length
  var previous_shift:Vector3=state.get("pose_shift850",shift)
  shift=previous_shift.lerp(shift,1.0-exp(-dt*48.0))
 state.pose_shift850=shift
 # Rotate around the anatomical pelvis, rather than around the imported
 # mesh origin. Avoid the body orbiting its own feet during R.
 holder.transform=Transform3D(rotate*base.basis,pivot+rotate*(base.origin-pivot)+shift)
 # Solve from bind pose, then blend *local* joints for continuous transitions.
 var previous={}
 for i in mp.values(): previous[i]=sk.get_bone_pose_rotation(int(i))
 for i in mp.values(): sk.set_bone_pose_rotation(int(i),sk.get_bone_rest(int(i)).basis.orthonormalized().get_rotation_quaternion())
 sk.force_update_all_bone_transforms()
 var waist=float(a[6])*side*.95
 var chest=float(a[7])*side*.86
 var lean=13.0*walk+weight*(11.0 if int(state.action) in [6,7] else 7.0)
 var tilt=side*float(a[6])*.10*weight
 rotation846(body,sk,int(mp[1]),Vector3(lean*.42,waist,0.7*sin(gait)*walk+tilt))
 rotation846(body,sk,int(mp[2]),Vector3(lean*.25,chest*.32,-.5*sin(gait)*walk-tilt*.35))
 if mp.has(29): rotation846(body,sk,int(mp[29]),Vector3(lean*.20,chest*.34,-tilt*.25))
 rotation846(body,sk,int(mp[3]),Vector3(lean*.13,chest*.34,-tilt*.40))
 if mp.has(4): rotation846(body,sk,int(mp[4]),Vector3(-lean*.45,-chest*.45,tilt*.30))
 rotation846(body,sk,int(mp[5]),Vector3(-lean*.35,-waist*.65-chest*.45,0))
 for id in [25,26]:
  if mp.has(id):
   var shoulder_yaw=side*float(a[7])*.22 if id==26 else -side*float(a[7])*.10
   var raise=clampf(float(a[2]),-.25,.45)*12.0 if id==26 and active else 0.0
   rotation846(body,sk,int(mp[id]),Vector3(0,shoulder_yaw,raise*side))
 if first or low_guard:
  # Explicit body key poses replace the generic sine/weapon-driven torso.
  var h:Vector3=anatomical848(first_pose[1],side)
  var t:Vector3=anatomical848(first_pose[2],side)
  var n:Vector3=anatomical848(first_pose[3],side)
  # X is pitch (unchanged by anatomical mirroring); yaw/roll are mirrored.
  h=Vector3(first_pose[1].x,float(first_pose[1].y)*side,float(first_pose[1].z)*side)
  t=Vector3(first_pose[2].x,float(first_pose[2].y)*side,float(first_pose[2].z)*side)
  n=Vector3(first_pose[3].x,float(first_pose[3].y)*side,float(first_pose[3].z)*side)
  rotation846(body,sk,int(mp[1]),h)
  rotation846(body,sk,int(mp[2]),t*.40)
  if mp.has(29): rotation846(body,sk,int(mp[29]),t*.30)
  rotation846(body,sk,int(mp[3]),t*.30)
  if mp.has(4): rotation846(body,sk,int(mp[4]),n*.35)
  rotation846(body,sk,int(mp[5]),n*.65)
 sk.force_update_all_bone_transforms()
 # Long, light running steps with phase-continuous support and swing.
 # Real speed sets stride. Ground contacts are locked for their stance,
 # never reset merely because the character moved a few centimeters.
 for j in range(2):
  var ids=[12,13,14,27] if j==0 else [15,16,17,28]
  var foot:Vector3=rest[ids[2]]
  var s= -side if j==0 else side
  var cyc=fposmod(gait/TAU+.5*j,1.0)
  var contact=.52
  var leg_length:float=rest[ids[0]].distance_to(rest[ids[1]])+rest[ids[1]].distance_to(rest[ids[2]])
  var stride=leg_length*lerpf(.29,.46,clampf(pace,0.0,1.0))*walk
  var stance=cyc<contact
  var swing_p=clampf((cyc-contact)/(1.0-contact),0.0,1.0)
  var forward=lerpf(stride,-stride,cyc/contact) if stance else lerpf(-stride,stride,smoothstep(0.0,1.0,swing_p))
  var lift=0.0 if stance else sin(PI*swing_p)*leg_length*.21*walk
  foot.x=lerpf(foot.x,s*absf(foot.x)*.84,.60*walk)
  foot.z+=s*.085*(1.0-walk)+forward
  foot.y+=lift
  var pitch=lerpf(-.08,.30,cyc/contact)*walk if stance else lerpf(.30,-.08,swing_p)*walk
  # Place the lead foot before the cut; the supporting foot stays grounded.
  var fight=active and int(state.action)!=9
  var combat_blend=1.0-smoothstep(.08,.78,walk) if recovery else 1.0
  var planted=false
  if fight:
   var advance=float(a[9])*.90
   var lead=0 if int(state.action) in [0,2,3,6,8] else 1
   var step_w=smoothstep(.06,.32,p)*(1.0-smoothstep(.76,1.0,p))*combat_blend
   var combat_z=rest[ids[2]].z+(.09+advance if j==lead else -.10-advance*.12)
   foot.z=lerpf(foot.z,combat_z,step_w)
   foot.x+=s*.025*step_w
   if j==lead:
    foot.y+=sin(PI*clampf((p-.06)/.26,0.0,1.0))*.075*combat_blend
    foot.y+=sin(PI*clampf((p-.76)/.24,0.0,1.0))*.055*combat_blend
   elif p>.36: pitch+=.13*sin(PI*clampf((p-.36)/.40,0.0,1.0))*combat_blend
   planted=int(state.action) in [0,1,2,3,4] and walk<.18 and (p<.76 if j!=lead else p>=.32 and p<.76)
  var anchors:Dictionary=state.foot_anchors
  var last_stance:Dictionary=state.get("last_stance847",{})
  if first or low_guard:
   var step_phase=p if first else 0.0
   foot=rest[ids[2]]+anatomical848(first_step849(step_phase,j),side)*leg_length
   planted=((p>=.32 and p<=.78) if j==0 else p<=.34) if first else false
   pitch=0.0 if j==0 else .26*smoothstep(.34,.60,step_phase)*(1.0-smoothstep(.79,.95,step_phase))
  var can_lock=((walk>.22 and stance and (not fight or (recovery and combat_blend<.35))) or planted) and speed<10.0 and not dead
  if can_lock:
   if not bool(last_stance.get(j,false)) or not anchors.has(j):
    anchors[j]=body.to_global(foot)
   var anchored=body.to_local(anchors[j])
   if anchored.distance_to(foot)<(.34 if planted else .48): foot=anchored
   else: anchors[j]=body.to_global(foot)
  else: anchors.erase(j)
  last_stance[j]=can_lock
  state.last_stance847=last_stance
  if dead:
   rotation846(body,sk,int(mp[ids[0]]),Vector3(-22.0*fall,0,s*9.0*fall))
   rotation846(body,sk,int(mp[ids[1]]),Vector3(45.0*fall,0,0))
  else:
   var foot_targets:Dictionary=state.get("foot_targets847",{})
   var previous_foot:Vector3=foot_targets.get(j,foot)
   if not can_lock and not first: foot=previous_foot.lerp(foot,1.0-exp(-dt*(44.0 if fight else 30.0)))
   foot_targets[j]=foot
   state.foot_targets847=foot_targets
   if first or low_guard:
    var k=8+2*j
    fk_segment848(body,sk,int(mp[ids[0]]),int(mp[ids[1]]),anatomical848(first_pose[k],side))
    fk_segment848(body,sk,int(mp[ids[1]]),int(mp[ids[2]]),anatomical848(first_pose[k+1],side))
    # Preserve the authored knee bend, but solve exactly to the independently
    # animated footprint. This prevents the old FK/IK blend erasing the step.
    var knee=P.body_point839(body,sk,int(mp[ids[1]]))
    P.limb839(body,sk,int(mp[ids[0]]),int(mp[ids[1]]),int(mp[ids[2]]),foot,knee,1.0)
    var foot_conv=P.world_basis839(body,sk)
    var foot_rest=sk.get_bone_global_rest(int(mp[ids[2]])).basis.orthonormalized()
    var foot_rot=foot_conv.inverse()*Basis.from_euler(Vector3(pitch,s*.10,0))*foot_conv
    P.set_global_basis839(sk,int(mp[ids[2]]),foot_rot*foot_rest)
   else:
    foot846(body,sk,mp,ids,foot,pitch,s*.13)
 # Shoulder-led IK: the authored wrist travels through a broad arc.
 # Reach is scaled to the real imported humerus + forearm, not a guessed chest offset.
 var right:Dictionary=state.hand_right
 var left:Dictionary=state.hand_left
 var scale_weapon=clampf(float(right.length)/.085,.57,.73)
 m.weapon_scale841=scale_weapon
 var rs=P.body_point839(body,sk,int(mp[9]))
 var ls=P.body_point839(body,sk,int(mp[6]))
 var arm_length:float=rs.distance_to(P.body_point839(body,sk,int(mp[10])))+P.body_point839(body,sk,int(mp[10])).distance_to(P.body_point839(body,sk,int(mp[11])))
 var reach=grip846(a,side).limit_length(.96)
 var wrist=rs+rotate*reach*arm_length
 var is_cut=active and int(state.action) in [0,1,2,3,4,6,7,8]
 var stroke=smoothstep(.24,.44,p)*(1.0-smoothstep(.73,.92,p)) if is_cut else 0.0
 # Keep the elbow beneath the cutting plane; let it open during extension.
 var pole=rs+rotate*Vector3(side*.48,-.70,.16-.32*stroke)*arm_length
 if first or low_guard:
  first_arm848(body,sk,mp,first_pose,side,true)
 else:
  P.limb839(body,sk,int(mp[9]),int(mp[10]),int(mp[11]),wrist,pole,1.0)
 var actual_wrist=P.body_point839(body,sk,int(mp[11]))
 var elbow=P.body_point839(body,sk,int(mp[10]))
 var forearm=P.normalized839(actual_wrist-elbow,Vector3.DOWN)
 var direction=(rotate*direction846(a,side)).normalized()
 if first or low_guard: direction=anatomical848(first_pose[12],side).normalized()
 # The blade cannot demand an impossible wrist bend. Preserve the grip
 # transverse axis while keeping the hand long axis close to the forearm.
 var dot=direction.dot(forearm)
 var across=direction-forearm*dot
 if across.length_squared()>.00001:
  var allowed=clampf(dot,-.73,.73)
  direction=(across.normalized()*sqrt(1.0-allowed*allowed)+forearm*allowed).normalized()
 var palm_long=P.normalized839(forearm-direction*forearm.dot(direction),Vector3.DOWN)
 var natural_edge=direction.cross(palm_long).normalized()
 var edge=natural_edge
 var tangent=rotate*Vector3(-side,-.2,0)
 if is_cut and not first:
  var aa=sample846(keys,maxf(0.0,p-.012))
  var bb=sample846(keys,minf(1.0,p+.012))
  tangent=rotate*((grip846(bb,side)-grip846(aa,side))*arm_length+(direction846(bb,side)-direction846(aa,side))*1.25*scale_weapon)
  var lateral=tangent-direction*tangent.dot(direction)
  if lateral.length_squared()>.00001:
   var wanted=-lateral.normalized()
   # Roll only within the anatomical wrist budget, rather than flipping
   # the entire hand to chase a diagnostic angle each frame.
   var roll=natural_edge.signed_angle_to(wanted,direction)
   var amount=smoothstep(.16,.34,p)*(1.0-smoothstep(.70,.89,p))
   edge=natural_edge.rotated(direction,clampf(roll,-.70,.70)*amount)
 var blade=Basis(edge,direction.cross(edge).normalized(),direction).orthonormalized()
 var palm_axes=Basis(blade.z,-blade.y,blade.x).orthonormalized()
 P.set_global_basis839(sk,int(mp[11]),P.world_basis839(body,sk).inverse()*palm_axes*right.frame.inverse())
 var left_length:float=ls.distance_to(P.body_point839(body,sk,int(mp[7])))+P.body_point839(body,sk,int(mp[7])).distance_to(P.body_point839(body,sk,int(mp[8])))
 var free_offset=Vector3(-side*.20,-.76,.25)
 free_offset+=Vector3(0,.18+.15*sin(gait),.44*sin(gait))*walk
 if is_cut:
  # Counterarm opens as the striking shoulder comes through, not a second
  # reaching hand which makes the silhouette cramped.
  free_offset=free_offset.lerp(Vector3(-side*.65,-.38,-.38),stroke*.90)
 var free=ls+rotate*free_offset.limit_length(.91)*left_length
 var support=0.0
 if kind in [1,4]: support=.62
 elif kind==3: support=.20
 support=lerpf(float(state.get("support",0.0)),support,1.0-exp(-dt*18.0))
 state.support=support
 var actual=P.body_point839(body,sk,int(mp[11]))
 var hand=sk.get_bone_global_pose(int(mp[11]))
 var frame=P.world_basis839(body,sk)*hand.basis.orthonormalized()*right.frame
 var real_palm=actual+frame.y.normalized()*float(right.length)
 var support_palm=real_palm-direction*(.16*scale_weapon)
 var left_wrist=free.lerp(support_palm-Vector3.DOWN*float(left.length),support)
 if first or low_guard:
  first_arm848(body,sk,mp,first_pose,side,false)
 else:
  P.limb839(body,sk,int(mp[6]),int(mp[7]),int(mp[8]),left_wrist,ls+rotate*Vector3(-side*.29,-.40,-.06),1.0)
 # Free hand follows its forearm instead of reverting to bind-pose T-hand.
 var lw=P.body_point839(body,sk,int(mp[8]))
 var le=P.body_point839(body,sk,int(mp[7]))
 var ll=P.normalized839(lw-le,Vector3.DOWN)
 var lx=P.normalized839(rotate*Vector3(-side,0,0)-ll*ll.dot(rotate*Vector3(-side,0,0)),Vector3.RIGHT)
 var lframe=Basis(lx,ll,lx.cross(ll).normalized()).orthonormalized()
 P.set_global_basis839(sk,int(mp[8]),P.world_basis839(body,sk).inverse()*lframe*left.frame.inverse())
 if support>.05 and not first and not low_guard: P.aim_hand839(body,sk,int(mp[8]),int(mp[7]),left,blade,support,-1.0)
 # Filter every controlled local joint, including the death transition.
 for id in mp:
  var i:int=mp[id]
  var q=sk.get_bone_pose_rotation(i).normalized()
  var old:Quaternion=previous[i]
  var angle=2.0*acos(clampf(absf(old.dot(q)),0,1))
  var max_rate=750.0
  if id in [1,2,3,29]: max_rate=450.0
  elif id in [4,5]: max_rate=300.0
  elif id in [8,11]: max_rate=780.0
  elif id in [12,13,14,15,16,17,27,28]: max_rate=850.0
  var limit=deg_to_rad(max_rate)
  var response=56.0 if id in [6,7,9,10] else 36.0
  if first and id in [1,2,3,29,6,7,9,10,12,13,14,15,16,17]: response=90.0
  var w=minf(1.0-exp(-dt*response),limit*dt/maxf(.00001,angle))
  sk.set_bone_pose_rotation(i,old.slerp(q,w).normalized())
 sk.force_update_all_bone_transforms()
 hand=sk.get_bone_global_pose(int(mp[11]))
 frame=P.world_basis839(body,sk)*hand.basis.orthonormalized()*right.frame
 # Same palm axes used by aim_hand839: width is blade axis, normal is edge.
 var z=frame.x.normalized()
 var x=frame.z.normalized()
 var actual_blade=Basis(x,z.cross(x).normalized(),z).orthonormalized()
 real_palm=P.body_point839(body,sk,int(mp[11]))+frame.y.normalized()*float(right.length)
 # The rendered sword stays attached to the actual palm. No second
 # velocity-driven wrist override: the arm and grip are the motion source.
 state.tip847=body.to_global(real_palm+z*(1.25*scale_weapon))
 state.blade=actual_blade
 weapon.transform=Transform3D(actual_blade.scaled(Vector3.ONE*scale_weapon),real_palm+actual_blade.z*(.09*scale_weapon))
 var grip=lerpf(float(state.get("grip",.80)),.88 if active else .83,1.0-exp(-dt*12.0))
 var off=lerpf(float(state.get("off",.26)),.70 if support>.5 else .26,1.0-exp(-dt*10.0))
 state.grip=grip
 state.off=off
 P.grip839(sk,right,grip)
 P.grip839(sk,left,off)
 sk.force_update_all_bone_transforms()
 var labels=["akane_cut_down","akane_cut_up","akane_cut_cross","akane_q","akane_q_reverse","akane_guard","akane_dash","akane_dash_reverse","akane_whirl","akane_focus"]
 state.name="akane_fall" if dead else (labels[int(state.action)] if active else ("akane_run" if walk>.08 else "akane_guard_idle"))
 if recovery: state.name="recovery:"+str(state.name)
 m.authored846=state
 # Used by diagnostics only; no external animation bank.
 return true
