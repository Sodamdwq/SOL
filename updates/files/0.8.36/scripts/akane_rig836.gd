extends RefCounted
# Akane-specific stylized skinned mesh and procedural skeletal animation.
const V = preload("res://scripts/visual.gd")
# Bone parents are ordered before their children. Local rest axes are +Y up, +Z forward.
const BONES = [
 ["root",-1,Vector3.ZERO],
 ["pelvis",0,Vector3(0,.96,0)],
 ["spine",1,Vector3(0,.20,0)],
 ["chest",2,Vector3(0,.25,0)],
 ["neck",3,Vector3(0,.20,0)],
 ["head",4,Vector3(0,.12,0)],
 ["upper_arm_l",3,Vector3(-.28,.10,0)],
 ["forearm_l",6,Vector3(0,-.30,0)],
 ["hand_l",7,Vector3(0,-.27,0)],
 ["upper_arm_r",3,Vector3(.28,.10,0)],
 ["forearm_r",9,Vector3(0,-.30,0)],
 ["hand_r",10,Vector3(0,-.27,0)],
 ["thigh_l",1,Vector3(-.14,-.015,0)],
 ["shin_l",12,Vector3(0,-.43,0)],
 ["foot_l",13,Vector3(0,-.39,0)],
 ["thigh_r",1,Vector3(.14,-.015,0)],
 ["shin_r",15,Vector3(0,-.43,0)],
 ["foot_r",16,Vector3(0,-.39,0)],
 ["pony_base",5,Vector3(0,.34,-.18)],
 ["pony_mid",18,Vector3(0,-.12,-.32)],
 ["pony_tip",19,Vector3(0,-.36,-.12)],
 ["coat_l",1,Vector3(-.17,-.02,-.08)],
 ["coat_r",1,Vector3(.17,-.02,-.08)],
 ["ribbon_l",18,Vector3(-.08,.02,0)],
 ["ribbon_r",18,Vector3(.08,.02,0)]
]
const BLACK=Color("20202b")
const DARK=Color("12131c")
const CRIMSON=Color("a71935")
const RED=Color("e03951")
const GOLD=Color("cfad6b")
const SKIN=Color("f2c9b9")
const HAIR=Color("e3e0ed")
const SHADOW_HAIR=Color("a9a8c2")
const SILVER=Color("cfdbe7")
static var baked836:Array=[]

static func section836(n:Node3D,rows:Array,c:Color,sides:int=12):
 V.profile(n,Vector3.ZERO,rows,c,sides)

static func strand836(n:Node3D,a:Vector3,b:Vector3,c:Vector3,r:float,tint:Color):
 V.segment(n,a,b,r,r*.72,tint,0,7)
 V.segment(n,b,c,r*.74,.008,tint,0,7)

static func blade836(n:Node3D):
 # Katana guard, woven grip, tapered slightly swept blade and bright cutting edge.
 V.segment(n,Vector3(0,0,-.13),Vector3(0,0,.17),.045,.045,DARK,0,8)
 for j in range(4):
  var p=Vector3(0,0,-.09+j*.065)
  var wrap=V.box(n,p,Vector3(.073,.062,.035),GOLD)
  wrap.rotation.z=.65 if j%2==0 else -.65
 var guard=V.cylinder(n,Vector3(0,0,.19),.12,.12,.035,GOLD,0,10)
 guard.rotation.x=PI/2
 var blade=V.profile(n,Vector3(0,0,.21),[[0,.055,.020],[.69,.045,.015],[1.0,.035,.012],[1.14,.001,.001]],SILVER,6)
 blade.rotation.x=PI/2
 V.segment(n,Vector3(-.044,.012,.24),Vector3(-.035,.012,.92),.012,.010,Color("f6faff"),.08,5)
 V.segment(n,Vector3(-.035,.012,.92),Vector3(0,.0,1.35),.010,.002,Color("f6faff"),.08,5)
 V.segment(n,Vector3(.045,-.012,.25),Vector3(.035,-.012,1.0),.016,.008,Color("727b9c"),0,5)
 V.ball(n,Vector3(0,0,-.145),Vector3(.10,.10,.065),GOLD)

static func geometry836(h:Array):
 var pelvis:Node3D=h[1]
 section836(pelvis,[[-.10,.21,.16],[.04,.22,.18],[.16,.17,.14]],BLACK)
 section836(pelvis,[[.08,.225,.188],[.17,.19,.16]],CRIMSON)
 V.box(pelvis,Vector3(0,.125,.183),Vector3(.16,.10,.044),GOLD)
 V.box(pelvis,Vector3(0,.125,.211),Vector3(.075,.052,.022),DARK)
 # Lacquered scabbard at left hip.
 var sheath=V.profile(pelvis,Vector3(-.23,-.04,-.03),[[-.75,.035,.030],[-.68,.06,.04],[.02,.063,.045],[.12,.065,.045]],DARK,8)
 sheath.rotation.z=-.30; sheath.rotation.x=.58
 V.segment(pelvis,Vector3(-.18,.04,.03),Vector3(-.28,-.09,-.12),.034,.028,GOLD,0,7)
 var spine:Node3D=h[2]
 section836(spine,[[-.10,.19,.15],[0,.17,.135],[.12,.18,.14],[.25,.24,.16]],BLACK)
 for s in [-1,1]:
  V.segment(spine,Vector3(s*.17,-.05,.12),Vector3(s*.13,.15,.14),.018,.012,CRIMSON,0,6)
 var chest:Node3D=h[3]
 section836(chest,[[-.13,.22,.15],[.01,.245,.176],[.10,.245,.16],[.17,.16,.115],[.23,.095,.083]],BLACK,14)
 # High collar and asymmetric red lapels.
 V.cylinder(chest,Vector3(0,.205,0),.108,.132,.11,DARK,0,12)
 for s in [-1,1]:
  V.segment(chest,Vector3(s*.055,.21,.096),Vector3(s*.17,.035,.157),.036,.021,CRIMSON,0,6)
  V.segment(chest,Vector3(s*.052,.208,.119),Vector3(s*.13,.075,.173),.009,.007,GOLD,0,6)
 V.ball(chest,Vector3(0,.08,.178),Vector3(.095,.12,.042),GOLD)
 V.ball(chest,Vector3(0,.08,.204),Vector3(.055,.075,.022),RED,.12)
 V.cylinder(h[4],Vector3(0,.035,0),.081,.090,.16,SKIN,0,12)
 var head:Node3D=h[5]
 # Jaw, cheeks, forehead and slightly flattened face.
 section836(head,[[-.04,.025,.055],[.012,.095,.104],[.07,.148,.138],[.17,.181,.157],[.27,.178,.152],[.34,.133,.113],[.385,.004,.008]],SKIN,18)
 V.ball(head,Vector3(0,.105,.14),Vector3(.048,.076,.062),SKIN.lightened(.045))
 V.ball(head,Vector3(0,.045,.120),Vector3(.070,.015,.022),Color("a96b72"))
 for s in [-1,1]:
  V.ball(head,Vector3(s*.169,.16,-.014),Vector3(.067,.108,.067),SKIN)
  var eye=V.ball(head,Vector3(s*.078,.177,.143),Vector3(.098,.049,.030),Color("fff1ec"))
  eye.rotation.z=-s*.12
  V.ball(head,Vector3(s*.075,.178,.162),Vector3(.046,.049,.012),Color("b52e46"))
  V.ball(head,Vector3(s*.074,.177,.169),Vector3(.020,.033,.009),Color("301723"))
  V.ball(head,Vector3(s*.084,.187,.174),Vector3(.014,.015,.006),Color.WHITE)
  V.segment(head,Vector3(s*.033,.198,.154),Vector3(s*.119,.205,.142),.009,.012,DARK,0,6)
  V.segment(head,Vector3(s*.037,.239,.151),Vector3(s*.121,.253,.132),.008,.007,SHADOW_HAIR,0,6)
 # Sculpted silver hair cap, parted fringe and two long face-framing locks.
 V.ball(head,Vector3(0,.292,-.035),Vector3(.400,.295,.370),SHADOW_HAIR)
 V.ball(head,Vector3(-.015,.323,-.025),Vector3(.390,.265,.350),HAIR)
 for j in range(5):
  var x=(j-2)*.062
  strand836(head,Vector3(x*.60,.365,.052),Vector3(x+.018,.283,.161),Vector3(x+.052,.182+absf(x)*.20,.171-absf(x)*.16),.055,HAIR if j%2==0 else HAIR.darkened(.065))
 for s in [-1,1]:
  strand836(head,Vector3(s*.139,.325,-.01),Vector3(s*.186,.163,.060),Vector3(s*.196,-.085,-.015),.068,HAIR)
  strand836(head,Vector3(s*.120,.318,-.10),Vector3(s*.194,.143,-.10),Vector3(s*.205,-.145,-.07),.063,SHADOW_HAIR)
  V.segment(head,Vector3(s*.16,.112,.002),Vector3(s*.172,.045,.005),.014,.008,GOLD,0,6)
 # Independent ponytail chain and red hair ornament.
 var pony:Node3D=h[18]
 V.ball(pony,Vector3(0,-.018,-.11),Vector3(.26,.235,.37),HAIR)
 for j in range(5):
  var x=(j-2)*.047
  strand836(pony,Vector3(x,.025,0),Vector3(x*1.45,-.03,-.19),Vector3(x*1.25,-.14,-.33),.054,HAIR if j%2==0 else SHADOW_HAIR)
 for j in range(5):
  var x=(j-2)*.048
  strand836(h[19],Vector3(x,0,0),Vector3(x*1.15,-.18,-.095),Vector3(x*.82,-.36,-.12),.054,HAIR if j%2==0 else HAIR.darkened(.09))
 for j in range(4):
  var x=(j-1.5)*.051
  strand836(h[20],Vector3(x,0,0),Vector3(x*.85,-.15,-.055),Vector3(x*.50,-.32,-.04),.045,HAIR)
 V.ball(pony,Vector3(0,.015,.018),Vector3(.15,.10,.14),CRIMSON)
 for j in range(5):
  var a=TAU*j/5.0
  V.ball(pony,Vector3(cos(a)*.072,sin(a)*.072,.070),Vector3(.086,.073,.033),RED)
 V.ball(pony,Vector3(0,0,.09),Vector3(.042,.042,.032),GOLD)
 for idx in [23,24]:
  var s=-1.0 if idx==23 else 1.0
  strand836(h[idx],Vector3.ZERO,Vector3(s*.18,-.08,-.15),Vector3(s*.25,-.32,-.26),.037,CRIMSON)
 # Articulated arms, separate elbow joints and armored gloves.
 for idx in [6,9]:
  var arm:Node3D=h[idx]
  var s=-1.0 if idx==6 else 1.0
  section836(arm,[[-.32,.068,.073],[-.23,.081,.080],[-.10,.097,.087],[.025,.103,.092],[.06,.065,.065]],BLACK if s<0 else SKIN)
  V.ball(arm,Vector3(0,-.015,0),Vector3(.21,.20,.20),BLACK if s<0 else SKIN)
  if s<0:
   var pauldron=V.ball(arm,Vector3(-.036,.025,0),Vector3(.25,.17,.245),CRIMSON)
   pauldron.rotation.z=-.26
   V.segment(arm,Vector3(-.09,.071,.04),Vector3(.035,.04,.095),.017,.010,GOLD,0,6)
  else:
   V.cylinder(arm,Vector3(0,-.17,0),.093,.088,.045,CRIMSON,0,10)
  var fore:Node3D=h[idx+1]
  V.ball(fore,Vector3.ZERO,Vector3(.145,.145,.145),SKIN)
  section836(fore,[[-.28,.058,.062],[-.22,.076,.076],[-.03,.087,.084],[.035,.068,.068]],BLACK)
  V.cylinder(fore,Vector3(0,-.045,0),.087,.087,.040,CRIMSON,0,10)
  V.cylinder(fore,Vector3(0,-.225,0),.073,.073,.035,GOLD,0,10)
  V.ball(fore,Vector3(0,-.13,.066),Vector3(.125,.22,.055),DARK)
  V.ball(h[idx+2],Vector3(0,-.025,.012),Vector3(.122,.148,.114),BLACK)
  V.ball(h[idx+2],Vector3(-s*.045,-.025,.055),Vector3(.06,.09,.06),BLACK)
 blade836(h[11])
 # Fitted trousers, articulated knee pads, black boots with crimson lining.
 for idx in [12,15]:
  section836(h[idx],[[-.45,.078,.085],[-.30,.103,.101],[-.10,.124,.118],[.035,.132,.121]],BLACK)
  V.segment(h[idx],Vector3(0,-.07,.112),Vector3(0,-.35,.095),.013,.010,CRIMSON,0,6)
  V.ball(h[idx+1],Vector3.ZERO,Vector3(.18,.18,.19),BLACK)
  V.ball(h[idx+1],Vector3(0,-.025,.083),Vector3(.18,.20,.082),CRIMSON)
  section836(h[idx+1],[[-.40,.080,.093],[-.32,.092,.092],[-.12,.110,.111],[-.025,.090,.099]],DARK)
  V.cylinder(h[idx+1],Vector3(0,-.14,0),.113,.113,.040,GOLD,0,10)
  V.ball(h[idx+2],Vector3(0,-.038,.074),Vector3(.190,.174,.325),BLACK)
  V.box(h[idx+2],Vector3(0,-.105,.066),Vector3(.168,.041,.27),DARK)
 # Two coat tails with independent swing, deliberately separated from thighs.
 for idx in [21,22]:
  var s=-1.0 if idx==21 else 1.0
  var coat:Node3D=h[idx]
  section836(coat,[[-.66,.04,.032],[-.52,.145,.071],[-.25,.154,.10],[0,.13,.13],[.075,.11,.10]],BLACK,8)
  V.segment(coat,Vector3(s*.095,.01,.07),Vector3(s*.14,-.31,.053),.021,.016,CRIMSON,0,6)
  V.segment(coat,Vector3(s*.14,-.31,.053),Vector3(s*.055,-.63,.025),.016,.006,RED,0,6)

static func bake836(rests:Array):
 if not baked836.is_empty(): return
 var holders:Array=[]
 for i in range(BONES.size()): holders.append(Node3D.new())
 geometry836(holders)
 # Merge the sculpted parts by material into actual GPU-skinned meshes.
 # Four weight slots are supplied for compatibility; the armored pieces use
 # rigid weights, with smooth interpolation on fitted limb and torso seams.
 var groups:Dictionary={}
 for bone in range(holders.size()):
  for child in holders[bone].get_children():
   if not child is MeshInstance3D: continue
   var part:MeshInstance3D=child
   var mat:Material=part.material_override
   if not groups.has(mat):
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    groups[mat]=st
   var tool:SurfaceTool=groups[mat]
   var xf:Transform3D=rests[bone]*part.transform
   var normal_xf:Basis=xf.basis.inverse().transposed()
   for surface in range(part.mesh.get_surface_count()):
    var arrays:Array=part.mesh.surface_get_arrays(surface)
    var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
    var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
    var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX]!=null else PackedInt32Array()
    var count=indices.size() if not indices.is_empty() else vertices.size()
    for k in range(count):
     var j=indices[k] if not indices.is_empty() else k
     var point:Vector3=vertices[j]
     var local:Vector3=part.transform*point
     var other=bone
     var weight=0.0
     # Blend just the flexible fabric/skin close to joint centers.
     if part.mesh is ArrayMesh and bone in [6,9,12,15]:
      var length=.30 if bone in [6,9] else .43
      weight=.40*clampf((-local.y-(length-.075))/.075,0.0,1.0)
      other=bone+1
     elif part.mesh is ArrayMesh and bone in [7,10,13,16]:
      weight=.40*clampf((local.y+.035)/.075,0.0,1.0)
      other=bone-1
     tool.set_bones(PackedInt32Array([bone,other,0,0]))
     tool.set_weights(PackedFloat32Array([1.0-weight,weight,0.0,0.0]))
     tool.set_normal((normal_xf*normals[j]).normalized() if j<normals.size() else Vector3.UP)
     tool.add_vertex(xf*point)
 for mat in groups:
  var tool:SurfaceTool=groups[mat]
  tool.index()
  var mesh=tool.commit()
  baked836.append({"mesh":mesh,"mat":mat})
 for holder in holders: holder.free()

static func install836(m:Dictionary):
 var body:Node3D=m.body
 for child in body.get_children():
  if child is Node3D: child.hide()
 body.scale=Vector3.ONE
 var sk=Skeleton3D.new()
 sk.name="AkaneSkeleton"
 body.add_child(sk)
 var rests:Array=[]
 for i in range(BONES.size()):
  var row:Array=BONES[i]
  sk.add_bone(row[0])
  if int(row[1])>=0: sk.set_bone_parent(i,row[1])
  var rest=Transform3D(Basis.IDENTITY,row[2])
  sk.set_bone_rest(i,rest)
  rests.append(rest if int(row[1])<0 else rests[int(row[1])]*rest)
 sk.reset_bone_poses()
 var skin=Skin.new()
 for i in range(rests.size()): skin.add_bind(i,rests[i].affine_inverse())
 bake836(rests)
 for entry in baked836:
  var mi=MeshInstance3D.new()
  sk.add_child(mi)
  mi.mesh=entry.mesh
  mi.material_override=entry.mat
  mi.skin=skin
  mi.skeleton=NodePath("..")
  mi.custom_aabb=AABB(Vector3(-2,-.5,-2),Vector3(4,3.5,4))
 m.rig836=sk
 m.rig_death836=-1.0
 m.rig_visible836=false
 m.rig_attack_prev836=0.0
 m.rig_attack_start836=-1.0
 m.rig_attack_duration836=.30
 m.rig_attack_alt836=false

static func aim_bone836(sk:Skeleton3D,i:int,angles:Vector3,blend:float):
 var desired=Quaternion.from_euler(angles)
 sk.set_bone_pose_rotation(i,sk.get_bone_pose_rotation(i).slerp(desired,blend))

static func pose836(m:Dictionary,u:Dictionary,t:float,dt:float,death:float=-1.0):
 var sk:Skeleton3D=m.rig836
 var body:Node3D=m.body
 var blend=1.0-exp(-maxf(.001,dt)*32.0)
 var phase=t*13.0+float(u.get("id",0))
 var move=bool(u.get("moving",false))
 var awake=float(u.get("akane_awake_until820",0.0))>t
 var kind=-1
 var progress=0.0
 var until=float(u.get("akane_pose_until814",0.0))
 if until>t:
  kind=int(u.get("akane_pose814",-1))
  progress=clampf((t-float(u.get("akane_pose_from814",t)))/maxf(.01,until-float(u.get("akane_pose_from814",t))),0,1)
 if u.has("akane_dash831"):
  kind=2
  progress=clampf(progress,0,1)
 var charge:Dictionary=u.get("cast75",{})
 if int(charge.get("i",-1))==3:
  kind=4
  progress=clampf((t-float(charge.get("start",t)))/maxf(.01,float(charge.get("end",t))-float(charge.get("start",t))),0,1)
 var attack=float(u.get("attack_anim",0.0))
 if kind<0 and attack>0.0 and (attack>float(m.rig_attack_prev836)+.025 or float(m.rig_attack_start836)<0):
  m.rig_attack_start836=t
  m.rig_attack_duration836=maxf(.12,attack)
  m.rig_attack_alt836=not bool(m.rig_attack_alt836)
 m.rig_attack_prev836=attack
 if attack<=0.0: m.rig_attack_start836=-1.0
 # Base stance, running cycle and dynamic hair/coat follow-through.
 var gait=sin(phase)*.72 if move else 0.0
 var p:Array=[]
 for i in range(BONES.size()): p.append(Vector3.ZERO)
 p[2]=Vector3(.055 if move else 0.0,0,-gait*.07)
 p[3]=Vector3(.04 if move else -.025,gait*.14,0)
 p[5]=Vector3(-.035,0,.025*sin(t*2.5))
 p[6]=Vector3(-gait*.65-.12,0,-.19)
 p[7]=Vector3(-.55-.25*maxf(0,gait),0,0)
 p[9]=Vector3(gait*.26-.35,0,.20)
 p[10]=Vector3(-.64,0,0)
 p[11]=Vector3(.20,-.20,.12)
 p[12]=Vector3(gait,0,-.04)
 p[15]=Vector3(-gait,0,.04)
 p[13]=Vector3(maxf(0,-gait)*1.30,0,0)
 p[16]=Vector3(maxf(0,gait)*1.30,0,0)
 p[14]=Vector3(-gait*.32,0,0)
 p[17]=Vector3(gait*.32,0,0)
 p[18]=Vector3(-.18 if move else .04,.05*sin(phase*.48),.10*sin(phase*.52))
 p[19]=Vector3(-.22 if move else .03,0,.17*sin(phase*.52-.6))
 p[20]=Vector3(-.12,0,.22*sin(phase*.52-1.2))
 p[21]=Vector3(-.20-.18*maxf(0,gait) if move else -.05,0,-.12)
 p[22]=Vector3(-.20-.18*maxf(0,-gait) if move else -.05,0,.12)
 p[23]=Vector3(-.15,0,.18*sin(phase*.5))
 p[24]=Vector3(-.15,0,-.18*sin(phase*.5+.5))
 var lift=.035*absf(gait)+.008*sin(t*3.2)
 var turn=0.0
 if kind==0 or (kind<0 and attack>0.0 and float(m.rig_attack_start836)>=0):
  if kind<0:
   progress=clampf((t-float(m.rig_attack_start836))/float(m.rig_attack_duration836),0.0,1.0)
  var reverse=bool(u.get("akane_pose_reverse820",false)) if kind==0 else bool(m.rig_attack_alt836)
  var side=-1.0 if reverse else 1.0
  var cut=smoothstep(.05,.82,progress)
  var arc=sin(PI*progress)
  var sweep=lerpf(-1.15,1.10,cut)*side
  p[2]=Vector3(-.05,sweep*.44,-side*.10*arc)
  p[3]=Vector3(-.10,sweep*.38,side*.09*arc)
  p[9]=Vector3(-1.18-.38*arc,sweep,.24+.22*arc)
  p[10]=Vector3(-.35-.42*(1.0-cut),0,0)
  p[11]=Vector3(.12,sweep*.32,-.20*side)
  p[6]=Vector3(-.48,0,-.36)
  p[7]=Vector3(-.82,0,0)
  p[12]=Vector3(-.17,0,-.12)
  p[15]=Vector3(.18,0,.12)
  p[13]=Vector3(.24,0,0); p[16]=Vector3(.30,0,0)
  p[18]=Vector3(-.18,0,-sweep*.24)
  p[19]=Vector3(-.16,0,-sweep*.30)
  lift=-.045*arc
 elif kind==1:
  var guard=sin(PI*clampf(progress*1.15,0.0,1.0))
  p[2]=Vector3(.07,-.10,0)
  p[9]=Vector3(-1.10,-.55,.38)
  p[10]=Vector3(-1.05,0,0)
  p[11]=Vector3(.18,.30,-.55)
  p[6]=Vector3(-.90,.32,-.33)
  p[7]=Vector3(-1.0,0,0)
  p[12]=Vector3(-.25,0,-.12); p[15]=Vector3(-.20,0,.12)
  p[13]=Vector3(.40,0,0); p[16]=Vector3(.42,0,0)
  lift=-.09-.02*guard
 elif kind==2:
  p[2]=Vector3(.42,0,0); p[3]=Vector3(.15,-.27,0)
  p[9]=Vector3(.35,-.45,.62); p[10]=Vector3(-.27,0,0); p[11]=Vector3(-.72,0,.30)
  p[6]=Vector3(-.65,0,-.45); p[7]=Vector3(-.65,0,0)
  p[12]=Vector3(-.65,0,-.12); p[15]=Vector3(.75,0,.10)
  p[13]=Vector3(.90,0,0); p[16]=Vector3(.42,0,0)
  p[18]=Vector3(-.55,0,.06); p[19]=Vector3(-.55,0,.10); p[20]=Vector3(-.38,0,.08)
  p[21]=Vector3(-.60,0,-.20); p[22]=Vector3(-.60,0,.20)
  lift=-.13
 elif kind==4:
  p[2]=Vector3(-.10,-.40,0)
  p[9]=Vector3(-1.68,-.45,.45); p[10]=Vector3(-.65,0,0)
  p[11]=Vector3(-.30,0,.35)
  p[6]=Vector3(-.90,0,-.37); p[7]=Vector3(-.80,0,0)
  p[12]=Vector3(-.30,0,-.10); p[15]=Vector3(-.24,0,.10)
  p[13]=Vector3(.45,0,0); p[16]=Vector3(.45,0,0)
  lift=-.10
 elif kind==3:
  var spin=smoothstep(.02,.85,progress)
  turn=TAU*spin
  p[2]=Vector3(-.08,.25,.10)
  p[9]=Vector3(-1.48,1.1,.62); p[10]=Vector3(-.20,0,0)
  p[11]=Vector3(.05,.16,-.20)
  p[6]=Vector3(-.60,-.25,-.75); p[7]=Vector3(-.48,0,0)
  p[12]=Vector3(-.35,0,-.10); p[15]=Vector3(.22,0,.10)
  p[13]=Vector3(.50,0,0); p[16]=Vector3(.33,0,0)
  p[18]=Vector3(-.55,0,.38); p[19]=Vector3(-.35,0,.50)
  p[21]=Vector3(-.30,0,-.55); p[22]=Vector3(-.30,0,.55)
  lift=.12*sin(PI*progress)
 elif awake:
  p[9]=Vector3(-.65,-.22,.27); p[10]=Vector3(-.70,0,0)
  p[11]=Vector3(.10,.0,.12)
 if death>=0.0:
  var f=smoothstep(0.0,1.0,death)
  p[2]=Vector3(.60*f,0,-.25*f)
  p[3]=Vector3(.35*f,0,0)
  p[5]=Vector3(.35*f,0,0)
  p[6]=Vector3(-.20,0,-.55*f); p[9]=Vector3(-.25,0,.55*f)
  p[7]=Vector3(-.38,0,0); p[10]=Vector3(-.35,0,0)
  p[12]=Vector3(-.75*f,0,-.12); p[15]=Vector3(-.85*f,0,.12)
  p[13]=Vector3(1.55*f,0,0); p[16]=Vector3(1.65*f,0,0)
  lift=-.50*f
 body.position.y=0
 body.rotation.x=0; body.rotation.z=0
 sk.set_bone_pose_position(0,Vector3(0,lift,0))
 # The root spin is evaluated directly so a full 360 degree ultimate cannot
 # collapse into a short quaternion interpolation across the wrap point.
 sk.set_bone_pose_rotation(0,Quaternion(Vector3.UP,turn))
 for i in range(1,p.size()): aim_bone836(sk,i,p[i],blend)
