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

static func geometry836(h:Array,include_weapon:bool=true):
 var pelvis:Node3D=h[1]
 section836(pelvis,[[-.10,.21,.16],[.04,.22,.18],[.16,.17,.14]],BLACK)
 section836(pelvis,[[.08,.225,.188],[.17,.19,.16]],CRIMSON)
 V.box(pelvis,Vector3(0,.125,.183),Vector3(.16,.10,.044),GOLD)
 V.box(pelvis,Vector3(0,.125,.211),Vector3(.075,.052,.022),DARK)
 # Lacquered scabbard at left hip.
 if include_weapon:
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
 if include_weapon: blade836(h[11])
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

# Classic skin: smooth hand-built geometry. All dimensions are in the
# original sculpt's local bone space, not the imported GLB vertex space.
static var quality_mats886:Dictionary={}

static func material886(c:Color,metal:float=0.0,rough:float=.72)->StandardMaterial3D:
 var key=str(c)+":"+str(metal)+":"+str(rough)
 if quality_mats886.has(key): return quality_mats886[key]
 var m=StandardMaterial3D.new()
 m.albedo_color=c
 m.roughness=rough
 m.metallic=metal
 m.diffuse_mode=BaseMaterial3D.DIFFUSE_BURLEY
 quality_mats886[key]=m
 return m

static func shape886(n:Node3D,mesh:Mesh,p:Vector3,c:Color,metal:float=0.0,rough:float=.72)->MeshInstance3D:
 var mi=MeshInstance3D.new()
 mi.mesh=mesh
 mi.material_override=material886(c,metal,rough)
 n.add_child(mi)
 mi.position=p
 return mi

static func oval886(n:Node3D,p:Vector3,size:Vector3,c:Color,metal:float=0.0,rough:float=.72)->MeshInstance3D:
 var m=SphereMesh.new()
 m.radius=.5
 m.height=1.0
 m.radial_segments=28
 m.rings=14
 var mi=shape886(n,m,p,c,metal,rough)
 mi.scale=size
 return mi

# Rows: y, half-width, half-depth, optional z centre.
# Indexed smooth loft, with caps and continuous normals.
static func loft886(n:Node3D,rows:Array,c:Color,steps:int=28,metal:float=0.0,rough:float=.72)->MeshInstance3D:
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_smooth_group(0)
 for row in rows:
  for i in range(steps):
   var angle=TAU*float(i)/float(steps)
   st.add_vertex(Vector3(cos(angle)*float(row[1]),float(row[0]),sin(angle)*float(row[2])+(float(row[3]) if row.size()>3 else 0.0)))
 for j in range(rows.size()-1):
  for i in range(steps):
   var a=j*steps+i
   var b=j*steps+(i+1)%steps
   var d=(j+1)*steps+i
   var e=(j+1)*steps+(i+1)%steps
   for ix in [a,b,d,b,e,d]: st.add_index(ix)
 var lo=rows[0]
 var hi=rows[-1]
 var bottom=rows.size()*steps
 st.add_vertex(Vector3(0,float(lo[0]),float(lo[3]) if lo.size()>3 else 0.0))
 st.add_vertex(Vector3(0,float(hi[0]),float(hi[3]) if hi.size()>3 else 0.0))
 for i in range(steps):
  var j=(i+1)%steps
  var top=(rows.size()-1)*steps
  for ix in [bottom,j,i,bottom+1,top+i,top+j]: st.add_index(ix)
 st.generate_normals()
 return shape886(n,st.commit(),Vector3.ZERO,c,metal,rough)

# Tapered elliptical spline locks and trim. A single smooth mesh per lock,
# instead of stacked cones or disconnected hair segments.
static func lock886(n:Node3D,a:Vector3,b:Vector3,c:Vector3,d:Vector3,width:float,depth:float,tint:Color,steps:int=10,sides:int=10,metal:float=0.0)->MeshInstance3D:
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_smooth_group(0)
 for j in range(steps+1):
  var t=float(j)/steps
  var v=1.0-t
  var p=a*v*v*v+b*3.0*v*v*t+c*3.0*v*t*t+d*t*t*t
  var tangent=(b-a)*3.0*v*v+(c-b)*6.0*v*t+(d-c)*3.0*t*t
  if tangent.length_squared()<.000001: tangent=Vector3.DOWN
  tangent=tangent.normalized()
  var x=tangent.cross(Vector3.BACK)
  if x.length_squared()<.00001: x=tangent.cross(Vector3.UP)
  x=x.normalized()
  var z=x.cross(tangent).normalized()
  var taper=maxf(.035,pow(1.0-t,.57))*(.78+.38*sin(PI*t))
  for k in range(sides):
   var ang=TAU*k/sides
   st.add_vertex(p+x*cos(ang)*width*taper+z*sin(ang)*depth*taper)
 for j in range(steps):
  for k in range(sides):
   var i=j*sides+k
   var next=j*sides+(k+1)%sides
   for ix in [i,next,i+sides,next,next+sides,i+sides]: st.add_index(ix)
 st.generate_normals()
 var mi=shape886(n,st.commit(),Vector3.ZERO,tint,metal,.57)
 # The hair has thin tips; two-sided rendering avoids losing the back edge.
 var mat:StandardMaterial3D=mi.material_override.duplicate()
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mi.material_override=mat
 return mi

static func panel886(n:Node3D,rows:Array,tint:Color,lining:Color)->void:
 # Each row holds [x, y, z, half_width]. Folded center and curved edges.
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_smooth_group(0)
 for r in rows:
  for i in range(5):
   var u=(i-2)*.5
   st.add_vertex(Vector3(r[0]+u*r[3],r[1],r[2]+absf(u)*.025))
 for j in range(rows.size()-1):
  for i in range(4):
   var a=j*5+i
   for ix in [a,a+1,a+5,a+1,a+6,a+5]: st.add_index(ix)
 st.generate_normals()
 var mi=shape886(n,st.commit(),Vector3.ZERO,tint)
 var mat:StandardMaterial3D=mi.material_override.duplicate()
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mi.material_override=mat
 for sign_x in [-1,1]:
  for j in range(rows.size()-1):
   var a=rows[j]
   var b=rows[j+1]
   var p=Vector3(a[0]+sign_x*a[3],a[1],a[2]+.028)
   var q=Vector3(b[0]+sign_x*b[3],b[1],b[2]+.028)
   V.segment(n,p,q,.008,.007,lining,0,8)

static func quality_geometry886(h:Array):
 var cloth=Color("252b3a")
 var soft=Color("343b4b")
 var leather=Color("171c27")
 var red=Color("95283e")
 var light_red=Color("c54a5b")
 var brass=Color("bba070")
 var pale=Color("efc8b7")
 var hair=Color("e0e2ea")
 var hair_dark=Color("a9b2c8")
 var hair_light=Color("f3f3f7")
 var pelvis:Node3D=h[1]
 loft886(pelvis,[[-.15,.16,.13],[-.10,.206,.161],[.035,.216,.168],[.13,.176,.139],[.18,.165,.13]],cloth)
 loft886(pelvis,[[.045,.213,.169],[.075,.222,.178],[.13,.190,.155],[.151,.183,.15]],red,28,0.0,.84)
 loft886(pelvis,[[.065,.224,.180],[.077,.226,.182]],brass,28,.35,.48)
 oval886(pelvis,Vector3(0,.099,.181),Vector3(.124,.083,.031),brass,.55,.42)
 oval886(pelvis,Vector3(0,.10,.198),Vector3(.073,.046,.019),leather)
 for side in [-1,1]:
  oval886(pelvis,Vector3(side*.186,.03,.06),Vector3(.10,.19,.17),leather)
  V.segment(pelvis,Vector3(side*.14,.072,.158),Vector3(side*.20,-.02,.084),.014,.012,brass,0,10)
 var waist:Node3D=h[2]
 loft886(waist,[[-.13,.177,.143],[-.065,.169,.139],[.025,.153,.127],[.13,.171,.139],[.24,.213,.151],[.28,.215,.151]],cloth)
 for side in [-1,1]:
  lock886(waist,Vector3(side*.13,-.10,.109),Vector3(side*.13,.02,.132),Vector3(side*.15,.12,.137),Vector3(side*.18,.23,.116),.012,.006,red,8,8)
 var chest:Node3D=h[3]
 loft886(chest,[[-.15,.208,.148],[-.07,.221,.165],[.015,.240,.182,.008],[.09,.239,.166,.004],[.16,.202,.132],[.205,.125,.105],[.245,.087,.078]],cloth,32)
 loft886(chest,[[.18,.113,.098],[.23,.114,.1],[.259,.099,.091]],leather,28)
 # Crossed, tailored kimono lapels and inset armor.
 panel886(chest,[[-.077,.221,.099,.026],[-.105,.137,.156,.036],[-.057,.044,.185,.037],[.032,-.08,.173,.027]],Color("c9c0ad"),brass)
 panel886(chest,[[.083,.222,.101,.025],[.109,.137,.157,.038],[.061,.046,.187,.034],[-.025,-.084,.174,.022]],red,brass)
 for side in [-1,1]:
  var armor=oval886(chest,Vector3(side*.165,.025,.125),Vector3(.13,.17,.075),soft,.12,.64)
  armor.rotation.z=side*.18
 oval886(chest,Vector3(0,-.085,.18),Vector3(.078,.097,.033),brass,.52,.38)
 oval886(chest,Vector3(0,-.08,.20),Vector3(.046,.063,.022),Color("a82a47"),.16,.42)
 loft886(h[4],[[-.07,.081,.078],[.015,.077,.073],[.096,.078,.078],[.145,.090,.085]],pale)
 var head:Node3D=h[5]
 # Feminine face with a continuous jaw, cheek plane, small chin, nose
 # bridge and soft side-profile. No oversized spherical facial pieces.
 loft886(head,[[-.066,.035,.052,.017],[-.039,.076,.087,.011],[.001,.112,.112,.008],[.051,.143,.137,.002],[.109,.164,.151],[.167,.171,.153],[.23,.170,.148],[.285,.158,.131],[.33,.122,.110],[.366,.064,.061],[.38,.004,.005]],pale,40,0.0,.78)
 for side in [-1,1]:
  oval886(head,Vector3(side*.166,.120,-.010),Vector3(.055,.092,.060),pale)
  oval886(head,Vector3(side*.176,.12,.008),Vector3(.027,.055,.022),Color("c48d82"))
  # Eye layers sit on the actual cheek/forehead curvature. Dark rim,
  # restrained ivory, ruby iris, pupil and tiny specular highlight.
  var ep=Vector3(side*.073,.165,.145)
  var rim=oval886(head,ep,Vector3(.098,.045,.020),Color("3a2734"))
  rim.rotation.z=side*.10
  var white=oval886(head,ep+Vector3(0,-.001,.010),Vector3(.087,.035,.012),Color("f9e9e3"))
  white.rotation.z=side*.10
  oval886(head,ep+Vector3(-side*.006,0,.017),Vector3(.041,.036,.010),Color("9b2745"),0,.43)
  oval886(head,ep+Vector3(-side*.007,0,.023),Vector3(.016,.027,.005),Color("291825"))
  oval886(head,ep+Vector3(-side*.013,.010,.026),Vector3(.010,.009,.003),Color("fff7ee"))
  lock886(head,ep+Vector3(-side*.048,.011,.013),ep+Vector3(-side*.020,.023,.018),ep+Vector3(side*.020,.026,.016),ep+Vector3(side*.055,.014,.003),.006,.004,Color("3b2733"),8,8)
  lock886(head,Vector3(side*.032,.222,.148),Vector3(side*.059,.238,.153),Vector3(side*.102,.239,.137),Vector3(side*.132,.224,.115),.007,.004,Color("817e91"),8,8)
  oval886(head,Vector3(side*.169,.071,.013),Vector3(.018,.029,.018),brass,.55,.38)
  V.segment(head,Vector3(side*.171,.064,.013),Vector3(side*.175,.018,.011),.007,.005,brass,0,10)
 oval886(head,Vector3(0,.119,.148),Vector3(.025,.080,.032),pale)
 oval886(head,Vector3(0,.083,.164),Vector3(.037,.030,.032),pale.lightened(.025))
 lock886(head,Vector3(-.029,.031,.124),Vector3(-.013,.039,.139),Vector3(.014,.038,.139),Vector3(.031,.031,.124),.0045,.004,Color("a96670"),10,8)
 # Smooth scalp and individually curved, flattened silver locks.
 oval886(head,Vector3(0,.255,-.031),Vector3(.373,.292,.324),hair_dark)
 oval886(head,Vector3(-.009,.293,-.039),Vector3(.365,.257,.326),hair)
 for j in range(9):
  var x=(j-4)*.034
  var shift=.035+.018*cos(float(j)*.8)
  var tip_y=.205+.045*absf(x)/.136
  lock886(head,Vector3(x*.54-.028,.363,.012),Vector3(x*.82-.012,.355,.094),Vector3(x+shift,.288,.163),Vector3(x+shift,tip_y,.155-absf(x)*.19),.034,.018,hair_light if j%3==0 else (hair if j%3==1 else Color("cbd0df")),14,12)
 for side in [-1,1]:
  for j in range(3):
   var z=-.034-float(j)*.045
   lock886(head,Vector3(side*(.116+j*.01),.329,z),Vector3(side*.187,.26,z+.038),Vector3(side*(.193+j*.009),.085,z+.05),Vector3(side*(.162+j*.016),-.095-float(j)*.034,z+.004),.037,.025,hair if j%2==0 else hair_dark,16,12)
  for j in range(3):
   var x=side*(.05+j*.039)
   lock886(head,Vector3(x*.45,.36,-.04),Vector3(x,.326,-.145),Vector3(x*1.15,.19,-.18),Vector3(x*1.15,.045,-.116),.048,.032,hair if j%2==0 else hair_dark,12,12)
 var pony:Node3D=h[18]
 oval886(pony,Vector3(0,.005,-.075),Vector3(.20,.16,.20),hair_dark)
 for j in range(7):
  var x=(j-3)*.027
  lock886(pony,Vector3(x,.025,0),Vector3(x*1.5,.015,-.12),Vector3(x*1.55,-.046,-.23),Vector3(x*1.25,-.12,-.33),.042,.033,hair_light if j%3==0 else hair,14,10)
  lock886(h[19],Vector3(x*1.2,.015,.007),Vector3(x*1.45,-.11,-.032),Vector3(x*1.16,-.25,-.087),Vector3(x*.85,-.36,-.12),.043,.029,hair if j%2==0 else hair_dark,14,10)
  lock886(h[20],Vector3(x*.82,.025,.008),Vector3(x*.95,-.10,-.025),Vector3(x*.63,-.24,-.054),Vector3(x*.32,-.36,-.075),.038,.022,hair,14,10)
 oval886(pony,Vector3(0,.018,.03),Vector3(.12,.09,.09),red)
 for j in range(5):
  var a=TAU*j/5.0
  var petal=oval886(pony,Vector3(cos(a)*.045,sin(a)*.045,.075),Vector3(.061,.036,.019),light_red)
  petal.rotation.z=a
 oval886(pony,Vector3(0,0,.089),Vector3(.035,.035,.018),brass,.55,.43)
 for i in [23,24]:
  var side=-1.0 if i==23 else 1.0
  panel886(h[i],[[0,0,0,.030],[side*.063,-.05,-.07,.034],[side*.13,-.15,-.16,.030],[side*.16,-.27,-.21,.017]],red,light_red)
 # Fitted upper arms and layered gauntlets, overlapping joint seams.
 for i in [6,9]:
  var side=-1.0 if i==6 else 1.0
  var upper:Node3D=h[i]
  loft886(upper,[[-.326,.064,.065],[-.28,.073,.073],[-.19,.084,.08],[-.07,.092,.089],[.024,.096,.089],[.069,.057,.056]],cloth if i==6 else pale)
  oval886(upper,Vector3(0,-.009,0),Vector3(.186,.184,.180),cloth if i==6 else pale)
  if i==6:
   for j in range(3):
    var plate=oval886(upper,Vector3(side*(.043+j*.005),.027-j*.057,.027),Vector3(.216-j*.018,.112,.205-j*.018),red if j==0 else soft,.22,.49)
    plate.rotation.z=side*.18
    oval886(upper,Vector3(side*.08,.041-j*.055,.112),Vector3(.019,.019,.017),brass,.5,.38)
  else:
   loft886(upper,[[-.194,.089,.085],[-.17,.093,.089],[-.145,.09,.087]],red,24)
  var fore:Node3D=h[i+1]
  oval886(fore,Vector3(0,.002,0),Vector3(.144,.148,.145),cloth)
  loft886(fore,[[-.294,.056,.06],[-.245,.064,.069],[-.175,.077,.081],[-.07,.086,.081],[.036,.068,.067]],leather)
  loft886(fore,[[-.25,.071,.075],[-.23,.074,.078],[-.075,.088,.09],[-.046,.086,.087]],soft,24,.10,.58)
  for y in [-.23,-.075]:
   loft886(fore,[[y-.012,.082 if y>-.1 else .073,.084 if y>-.1 else .077],[y+.012,.083 if y>-.1 else .074,.085 if y>-.1 else .078]],brass,24,.45,.45)
  oval886(fore,Vector3(0,-.145,.075),Vector3(.108,.148,.047),red,.18,.54)
  var hand:Node3D=h[i+2]
  oval886(hand,Vector3(0,-.027,.006),Vector3(.113,.136,.091),leather)
  for j in range(4):
   var x=(j-1.5)*.023
   oval886(hand,Vector3(x,-.068,.023),Vector3(.024,.051,.041),soft)
  oval886(hand,Vector3(-side*.042,-.035,.041),Vector3(.045,.077,.046),leather)
 # Tall soft leather boots with fitted shin guards, no floating cuffs.
 for i in [12,15]:
  var thigh:Node3D=h[i]
  loft886(thigh,[[-.46,.074,.079],[-.34,.094,.096],[-.23,.109,.106],[-.09,.121,.114],[.055,.127,.12]],cloth)
  lock886(thigh,Vector3(.064,-.035,.091),Vector3(.071,-.14,.100),Vector3(.064,-.27,.091),Vector3(.05,-.405,.064),.009,.005,red)
  var shin:Node3D=h[i+1]
  oval886(shin,Vector3(0,.006,.005),Vector3(.163,.165,.171),leather)
  loft886(shin,[[-.415,.073,.083],[-.33,.078,.09],[-.22,.091,.1],[-.10,.104,.108],[-.016,.088,.093],[.038,.071,.071]],leather)
  oval886(shin,Vector3(0,-.028,.08),Vector3(.153,.159,.067),red,.14,.58)
  oval886(shin,Vector3(0,-.19,.088),Vector3(.121,.251,.045),soft,.22,.47)
  loft886(shin,[[-.30,.089,.098],[-.277,.090,.099]],brass,24,.42,.50)
  var foot:Node3D=h[i+2]
  loft886(foot,[[-.103,.082,.145,.063],[-.073,.089,.158,.074],[-.024,.091,.158,.067],[.043,.079,.101,.016],[.078,.070,.082]],leather,28)
  loft886(foot,[[-.114,.086,.151,.063],[-.097,.089,.156,.066]],Color("0e1219"),28)
  oval886(foot,Vector3(0,-.037,.145),Vector3(.152,.079,.152),soft,.14,.52)
 # Split embroidered coat tails: a curved cloth surface rather than
 # inflated solid cones. Driven by the existing hem bones.
 for i in [21,22]:
  var side=-1.0 if i==21 else 1.0
  var coat:Node3D=h[i]
  panel886(coat,[[0,.065,-.075,.105],[side*.035,-.10,-.092,.14],[side*.074,-.28,-.10,.144],[side*.094,-.45,-.085,.126],[side*.105,-.60,-.045,.069],[side*.12,-.665,-.025,.014]],cloth,brass)
  panel886(coat,[[side*.018,.045,-.052,.078],[side*.05,-.12,-.070,.107],[side*.084,-.29,-.078,.113],[side*.102,-.46,-.06,.088],[side*.117,-.59,-.028,.034]],red,light_red)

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

# Artist-authored pose keys in degrees. Interpolate in quaternion space and
# keep attack hit timing in the combat layer; this script is visual only.
static func frame838(values:Dictionary,lift:float=0.0,twist:float=0.0,shift:Vector3=Vector3.ZERO)->Dictionary:
 return {"angles":values,"lift":lift,"twist":twist,"shift":shift}

static func radians838(a:Vector3)->Vector3:
 return a*PI/180.0

static func mix838(a:Dictionary,b:Dictionary,t:float)->Dictionary:
 var vals={}
 for i in range(1,BONES.size()):
  var qa=Quaternion.from_euler(radians838(a.angles.get(i,Vector3.ZERO)))
  var qb=Quaternion.from_euler(radians838(b.angles.get(i,Vector3.ZERO)))
  vals[i]=qa.slerp(qb,t).get_euler()*180.0/PI
 return frame838(vals,lerpf(a.lift,b.lift,t),lerpf(a.twist,b.twist,t),a.shift.lerp(b.shift,t))

static func sample838(keys:Array,t:float)->Dictionary:
 for j in range(1,keys.size()):
  if t<=float(keys[j][0]):
   var p=clampf((t-float(keys[j-1][0]))/maxf(.001,float(keys[j][0])-float(keys[j-1][0])),0,1)
   return mix838(keys[j-1][1],keys[j][1],p*p*(3.0-2.0*p))
 return keys[-1][1]

static func idle838(t:float,awake:bool)->Dictionary:
 var b=sin(t*2.7)
 return frame838({1:Vector3(0,-7,2),2:Vector3(3,-5,-3),3:Vector3(-3,12,1),5:Vector3(-2+b, -5,1),6:Vector3(-10,0,-15),7:Vector3(-35,0,-8),8:Vector3(5,8,0),9:Vector3(-29 if awake else -22,-14,19),10:Vector3(-60 if awake else -49,0,-5),11:Vector3(9,-9,8),12:Vector3(-12,0,-7),13:Vector3(20,0,0),14:Vector3(-8,0,0),15:Vector3(7,0,8),16:Vector3(12,0,0),17:Vector3(-8,0,0),18:Vector3(3+b*2,0,b*3),19:Vector3(4+b*3,0,b*4),20:Vector3(3+b*4,0,b*5),21:Vector3(-4,0,-5),22:Vector3(-4,0,5)},-.025+b*.008)

static func run838(t:float,weight:float,awake:bool)->Dictionary:
 var phase=t*(14.7 if awake else 13.2)
 var s=sin(phase)
 var c=cos(phase)
 var left=sin(phase+.35)
 var right=-left
 var k=absf(s)
 var vals={1:Vector3(7,s*9,-s*4),2:Vector3(12,-s*7,s*4),3:Vector3(3,-s*10,-s*3),4:Vector3(-6,0,0),5:Vector3(-9,s*3,0),6:Vector3(-18-37*s,0,-14),7:Vector3(-61-15*maxf(0,s),0,-6),8:Vector3(6,0,4),9:Vector3(17+12*s,-17,25),10:Vector3(-36-10*maxf(0,-s),0,0),11:Vector3(-36,-10,14),12:Vector3(left*49-8,0,-4),13:Vector3(maxf(0,-left)*78+12,0,0),14:Vector3(-maxf(0,-left)*23+c*9,0,0),15:Vector3(right*49-8,0,4),16:Vector3(maxf(0,-right)*78+12,0,0),17:Vector3(-maxf(0,-right)*23-c*9,0,0),18:Vector3(-20,c*7,s*8),19:Vector3(-18,s*8,c*12),20:Vector3(-12,c*9,s*16),21:Vector3(-17-10*maxf(0,s),0,-12),22:Vector3(-17-10*maxf(0,-s),0,12)}
 return mix838(idle838(t,awake),frame838(vals,-.055+.085*k,0,Vector3(s*.022,0,0)),weight)

static func cut838(base:Dictionary,p:float,reverse:bool,heavy:bool)->Dictionary:
 var d=-1.0 if reverse else 1.0
 var wind=frame838({1:Vector3(2,-27*d,4*d),2:Vector3(7,-22*d,-7*d),3:Vector3(-4,-30*d,4*d),5:Vector3(-3,18*d,0),6:Vector3(-35,10*d,-24),7:Vector3(-66,0,0),9:Vector3(-63,-58*d,29),10:Vector3(-75,0,-10*d),11:Vector3(22,-35*d,14*d),12:Vector3(-24,0,-12),13:Vector3(35,0,0),15:Vector3(10,0,12),16:Vector3(30,0,0),18:Vector3(-8,-14*d,10*d),19:Vector3(-6,-16*d,16*d),21:Vector3(-18,0,-14),22:Vector3(-14,0,14)},-.085,-.18*d,Vector3(-.045*d,0,-.045))
 var hit=frame838({1:Vector3(5,24*d,-5*d),2:Vector3(10,25*d,8*d),3:Vector3(0,31*d,-4*d),5:Vector3(-9,-13*d,0),6:Vector3(-46,-18*d,-35),7:Vector3(-44,0,0),9:Vector3(-91,51*d,36),10:Vector3(-13,0,4),11:Vector3(-8,26*d,-15*d),12:Vector3(-31,0,-9),13:Vector3(44,0,0),15:Vector3(20,0,13),16:Vector3(26,0,0),18:Vector3(-13,12*d,-18*d),19:Vector3(-20,25*d,-24*d),20:Vector3(-12,31*d,-30*d),21:Vector3(-24,0,-19),22:Vector3(-24,0,19)},-.045,.27*d,Vector3(.04*d,0,.09))
 var follow=frame838({1:Vector3(3,20*d,-2*d),2:Vector3(5,18*d,6*d),3:Vector3(4,19*d,0),5:Vector3(-4,-12*d,0),6:Vector3(-31,-12*d,-24),7:Vector3(-58,0,0),9:Vector3(-61,74*d,22),10:Vector3(-37,0,0),11:Vector3(15,24*d,-16*d),12:Vector3(-22,0,-8),13:Vector3(34,0,0),15:Vector3(12,0,8),16:Vector3(24,0,0),18:Vector3(-9,13*d,-21*d),19:Vector3(-11,21*d,-26*d),20:Vector3(-6,25*d,-32*d)},-.060,.22*d)
 if heavy:
  wind.angles[9]=Vector3(-115,-64*d,34)
  hit.angles[9]=Vector3(-98,68*d,41)
  hit.twist=.36*d
 return sample838([[0.0,base],[.19,wind],[.40,hit],[.64,follow],[1.0,base]],p)

static func guard838(base:Dictionary,p:float)->Dictionary:
 var brace=frame838({1:Vector3(3,-12,0),2:Vector3(10,-9,0),3:Vector3(-3,6,0),5:Vector3(-8,4,0),6:Vector3(-73,19,-29),7:Vector3(-100,0,0),8:Vector3(-5,-13,10),9:Vector3(-72,-34,29),10:Vector3(-88,0,0),11:Vector3(8,34,-47),12:Vector3(-28,0,-13),13:Vector3(49,0,0),14:Vector3(-16,0,0),15:Vector3(-20,0,13),16:Vector3(40,0,0),17:Vector3(-14,0,0),18:Vector3(-13,0,0),19:Vector3(-9,0,0)},-.14,-.08)
 var absorb=brace.duplicate(true)
 absorb.lift=-.175
 absorb.angles[2]=Vector3(19,-11,0)
 absorb.angles[11]=Vector3(17,29,-53)
 return sample838([[0.0,base],[.15,brace],[.36,absorb],[.52,brace],[.76,brace],[1.0,base]],p)

static func dash838(base:Dictionary,p:float,second:bool)->Dictionary:
 var dash=frame838({1:Vector3(16,-12,0),2:Vector3(28,-15,0),3:Vector3(13,8,0),5:Vector3(-23,0,0),6:Vector3(-76,0,-27),7:Vector3(-69,0,0),9:Vector3(35 if not second else -92,-35 if not second else 58,42),10:Vector3(-15,0,0),11:Vector3(-66 if not second else 15,0,17),12:Vector3(-48,0,-7),13:Vector3(73,0,0),15:Vector3(47,0,8),16:Vector3(36,0,0),18:Vector3(-45,0,9),19:Vector3(-42,0,15),20:Vector3(-30,0,18),21:Vector3(-42,0,-15),22:Vector3(-42,0,15)},-.15,0,Vector3(0,0,.035))
 var finish=frame838({1:Vector3(8,22,0),2:Vector3(12,19,0),3:Vector3(5,23,0),5:Vector3(-10,-8,0),6:Vector3(-52,0,-30),7:Vector3(-52,0,0),9:Vector3(-89,67,36),10:Vector3(-18,0,0),11:Vector3(4,25,-20),12:Vector3(-32,0,-10),13:Vector3(42,0,0),15:Vector3(12,0,10),16:Vector3(33,0,0),18:Vector3(-30,15,-22),19:Vector3(-25,23,-30),20:Vector3(-20,25,-35)},-.10,.18)
 return sample838([[0.0,base],[.12,dash],[.54,dash],[.78,finish],[1.0,base]],p)

static func charge838(base:Dictionary,p:float)->Dictionary:
 var ready=frame838({1:Vector3(0,-19,0),2:Vector3(-5,-17,0),3:Vector3(-8,-20,0),5:Vector3(-4,10,0),6:Vector3(-67,18,-30),7:Vector3(-91,0,0),9:Vector3(-151,-27,37),10:Vector3(-49,0,0),11:Vector3(-15,10,29),12:Vector3(-24,0,-12),13:Vector3(46,0,0),15:Vector3(-22,0,12),16:Vector3(42,0,0),18:Vector3(-12,-9,0),19:Vector3(-10,-12,0),21:Vector3(-14,0,-12),22:Vector3(-14,0,12)},-.14,-.16)
 return mix838(base,ready,smoothstep(0.0,.25,p))

static func spin838(base:Dictionary,p:float)->Dictionary:
 var ready=charge838(base,1.0)
 var slash=frame838({1:Vector3(0,12,0),2:Vector3(-5,12,4),3:Vector3(2,18,0),5:Vector3(-5,5,0),6:Vector3(-48,-15,-49),7:Vector3(-46,0,0),9:Vector3(-86,70,43),10:Vector3(-14,0,0),11:Vector3(0,12,-14),12:Vector3(-23,0,-9),13:Vector3(30,0,0),15:Vector3(14,0,12),16:Vector3(22,0,0),18:Vector3(-35,9,28),19:Vector3(-28,17,39),20:Vector3(-20,23,49),21:Vector3(-28,0,-35),22:Vector3(-28,0,35)},.09)
 var land=frame838({1:Vector3(6,12,0),2:Vector3(18,18,0),3:Vector3(6,10,0),5:Vector3(-12,-8,0),6:Vector3(-40,0,-25),7:Vector3(-68,0,0),9:Vector3(-60,53,33),10:Vector3(-32,0,0),11:Vector3(12,14,-8),12:Vector3(-39,0,-10),13:Vector3(61,0,0),15:Vector3(-25,0,10),16:Vector3(50,0,0),18:Vector3(-18,18,25),19:Vector3(-15,20,29)},-.16)
 var f=sample838([[0.0,ready],[.14,ready],[.30,slash],[.62,slash],[.79,land],[1.0,base]],p)
 f.twist=TAU*smoothstep(.09,.74,p)
 return f

# Pelvis starts the kinetic chain, chest follows, neck counter-rotates.
# Layer weight transfer and compression over the existing authored poses.
static func body840(f:Dictionary,kind:int,p:float,reverse:bool,variant:int,w:float):
 if kind<0: return f
 var sign_dir=-1.0 if reverse else 1.0
 var load=sin(PI*clampf(p/.38,0.0,1.0))
 var hip=smoothstep(.10,.49,p)
 var chest=smoothstep(.17,.61,p)
 var release=1.0-smoothstep(.70,1.0,p)
 var entry=smoothstep(0.0,.17,p)
 var sweep=lerpf(-1.0,1.0,hip)*release*entry
 var upper=lerpf(-1.0,1.0,chest)*release*entry
 if kind in [0,5]:
  var rise=sin(PI*clampf((p-.20)/.67,0.0,1.0))
  var vertical=1.0 if variant==1 or reverse else -1.0
  f.angles[1]=Vector3(4.0+5.0*load,-18.0*sweep*sign_dir,6.0*sweep*sign_dir)
  f.angles[2]=Vector3(6.0+5.0*load,-14.0*upper*sign_dir,-4.0*sweep*sign_dir)
  f.angles[3]=Vector3(-5.0*vertical*rise,-13.0*upper*sign_dir,-7.0*upper*sign_dir)
  f.angles[4]=Vector3(-2.0,9.0*upper*sign_dir,2.0*sweep*sign_dir)
  f.angles[5]=Vector3(-3.0,12.0*upper*sign_dir,2.0*sweep*sign_dir)
  f.lift=-.055-.045*load+.035*rise*vertical
  f.shift=Vector3(.062*sweep*sign_dir,0,.065*rise)
  f.twist=.14*sweep*sign_dir
 elif kind==1:
  f.lift-=.028*sin(PI*p)
  f.angles[4]=Vector3(-7,4,0)
  f.angles[5]=Vector3(-4,-3,0)
  f.shift=Vector3(0,0,-.035*sin(PI*p))
 elif kind==2:
  var impulse=sin(PI*clampf(p/.66,0.0,1.0))
  f.angles[1]=Vector3(17*impulse,-13*sign_dir*release,3*sign_dir*release)
  f.angles[2]=Vector3(18*impulse,-9*sign_dir*release,0)
  f.angles[4]=Vector3(-12*impulse,0,0)
  f.angles[5]=Vector3(-13*impulse,4*sign_dir,0)
  f.shift=Vector3(0,0,.075*impulse)
 elif kind==3:
  f.angles[1]=Vector3(5*sin(PI*p),-14*release,5*release)
  f.angles[2]=Vector3(4,-12*release,-5*release)
  f.angles[4]=Vector3(-4,9*release,0)
  f.angles[5]=Vector3(-5,13*release,0)
 elif kind==4:
  f.angles[4]=Vector3(-6,10*load,0)
  f.angles[5]=Vector3(-5,10*load,0)
 return f

static func pose836(m:Dictionary,u:Dictionary,t:float,dt:float,death:float=-1.0):
 var sk:Skeleton3D=m.rig836
 var body:Node3D=m.body
 var awake=float(u.get("akane_awake_until820",0.0))>t
 var moving=bool(u.get("moving",false))
 var w=lerpf(float(m.get("run_weight838",0.0)),1.0 if moving else 0.0,1.0-exp(-dt*13.0))
 m.run_weight838=w
 var phase=float(m.get("gait_clock838",0.0))+dt*maxf(.35,w)
 m.gait_clock838=phase
 var base=run838(phase,w,awake)
 if w<.01: base=idle838(t,awake)
 var until=float(u.get("akane_pose_until814",0.0))
 var kind=int(u.get("akane_pose814",-1)) if until>t else -1
 var start=float(u.get("akane_pose_from814",t))
 var p=clampf((t-start)/maxf(.01,until-start),0.0,1.0)
 var attack=float(u.get("attack_anim",0.0))
 var skill_residue=bool(m.get("skill_residue841",false))
 # Explicit visual attack ID: damage application must never restart the clip.
 var serial=int(u.get("akane_visual_attack_id867",-1))
 var serial_known=serial>=0
 var new_attack=(serial!=int(m.get("akane_visual_seen867",-1))) if serial_known else (attack>0.0 and float(m.rig_attack_prev836)<=0.0)
 if serial_known: m.akane_visual_seen867=serial
 if attack<=0.0 or (kind<0 and new_attack): skill_residue=false
 if kind>=0 or u.has("akane_dash831") or int(u.get("cast75",{}).get("i",-1))==3: skill_residue=true
 m.skill_residue841=skill_residue
 if kind<0 and not skill_residue and attack>0.0 and new_attack:
  m.rig_attack_start836=float(u.get("akane_visual_attack_start867",t)) if serial_known else t
  m.rig_attack_duration836=maxf(.12,float(u.get("akane_visual_attack_duration867",attack)) if serial_known else attack)
  m.rig_attack_alt836=not bool(m.rig_attack_alt836)
  m.combo839=(int(m.get("combo839",-1))+1)%3
 if skill_residue: m.rig_attack_start836=-1.0
 m.rig_attack_prev836=attack
 if attack<=0.0: m.rig_attack_start836=-1.0
 var charge:Dictionary=u.get("cast75",{})
 var f=base
 var motion_kind=kind
 var motion_p=p
 var motion_reverse=bool(u.get("akane_pose_reverse820",false))
 if int(charge.get("i",-1))==3:
  motion_kind=4
  motion_p=clampf((t-float(charge.get("start",t)))/maxf(.01,float(charge.get("end",t))-float(charge.get("start",t))),0.0,1.0)
  f=charge838(base,motion_p)
 elif u.has("akane_dash831") or kind==2:
  var dash:Dictionary=u.get("akane_dash831",{})
  motion_kind=2
  if not dash.is_empty(): m.e_reverse880=bool(dash.get("second",false))
  elif p<.15: m.e_reverse880=bool(u.get("akane_pose_reverse820",false))
  motion_reverse=bool(m.get("e_reverse880",false))
  f=dash838(base,p,motion_reverse)
 elif kind==0: f=cut838(base,p,bool(u.get("akane_pose_reverse820",false)),true)
 elif kind==1: f=guard838(base,p)
 elif kind==3: f=spin838(base,p)
 elif attack>0.0 and float(m.rig_attack_start836)>=0.0:
  motion_kind=5
  motion_p=clampf((t-float(m.rig_attack_start836))/float(m.rig_attack_duration836),0.0,1.0)
  motion_reverse=int(m.get("combo839",0))==1
  f=cut838(base,motion_p,motion_reverse,false)
  if int(m.get("combo839",0))==2:
   f.angles[1]=Vector3(3,lerpf(-30.0,35.0,smoothstep(.12,.72,motion_p)),0)
   f.angles[2]=Vector3(4,lerpf(-25.0,28.0,smoothstep(.18,.76,motion_p)),0)
 # Existing simulation records this timestamp only on a successful W.
 # Extend the visual counter without altering the gameplay lock window.
 var block_age=t-float(u.get("akane_block_frame820",-999.0))
 var w_counter=-1.0
 var block_in_current_guard=kind==1 and float(u.get("akane_block_frame820",-999.0))>=start
 if block_age>=0.0 and (block_age<.34 or block_in_current_guard) and (kind in [-1,1]) and int(charge.get("i",-1))!=3:
  motion_kind=1
  motion_p=maxf(.24,p if kind==1 else 1.0)
  w_counter=clampf(block_age/.34,0.0,1.0)
  f=guard838(base,motion_p)
 elif kind==1:
  w_counter=-1.0
 if death<0.0:
  f=body840(f,motion_kind,motion_p,motion_reverse,int(m.get("combo839",0)),w)
  # Preserve the common stance at both ends of the animation. The
  # torso/head do not snap to an unrelated pose when a skill begins.
  if motion_kind>=0 and motion_kind!=3 and motion_kind!=4:
   var action_weight=smoothstep(0.0,.13,motion_p)*(1.0-smoothstep(.79,1.0,motion_p))
   f=mix838(base,f,action_weight)
  if motion_kind in [0,5]:
   f.twist*=.65
   f.shift*=.72
 if death>=0.0:
  var fallen=frame838({1:Vector3(38,0,12),2:Vector3(48,0,18),3:Vector3(28,0,5),5:Vector3(27,0,15),6:Vector3(-18,0,-42),7:Vector3(-30,0,0),9:Vector3(-20,0,46),10:Vector3(-25,0,0),12:Vector3(-55,0,-13),13:Vector3(100,0,0),15:Vector3(-65,0,13),16:Vector3(112,0,0)},-.58,0,Vector3(0,0,-.08))
  f=mix838(base,fallen,smoothstep(0.0,1.0,death))
 m.motion839={"kind":motion_kind,"p":motion_p,"w_counter880":w_counter,"reverse":motion_reverse,"variant":int(m.get("combo839",0)),"move":w,"dead":death>=0.0,"t":t,"dt":dt}
 body.position.y=0
 body.rotation.x=0
 body.rotation.z=0
 var blend=1.0-exp(-maxf(.001,dt)*(35.0 if motion_kind>=0 else 17.0))
 sk.set_bone_pose_position(0,sk.get_bone_pose_position(0).lerp(Vector3(0,float(f.lift),0)+f.shift,blend))
 var old_yaw=float(m.get("yaw841",0.0))
 if motion_kind==3 and int(m.get("yaw_kind841",-1))!=3: old_yaw=wrapf(old_yaw,-PI,PI)
 m.yaw_kind841=motion_kind
 var target_yaw=float(f.twist)
 # Track a full spin as an unwrapped scalar while maintaining smooth
 # orientation when returning to the common guard.
 var yaw=lerpf(old_yaw,target_yaw,1.0-exp(-dt*32.0)) if motion_kind==3 else lerp_angle(old_yaw,target_yaw,1.0-exp(-dt*18.0))
 m.yaw841=yaw
 sk.set_bone_pose_rotation(0,Quaternion(Vector3.UP,yaw))
 for i in range(1,BONES.size()):
  var q=Quaternion.from_euler(radians838(f.angles.get(i,Vector3.ZERO)))
  sk.set_bone_pose_rotation(i,sk.get_bone_pose_rotation(i).slerp(q,blend))
 sk.force_update_all_bone_transforms()
