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

# Classic 0.8.87: cohesive faceted armor and fitted textile surfaces.
# Face markings follow the surface rather than floating as spheres.
const FACE887=[
 [-.052,.028,.031,.082],[-.043,.067,.056,.069],[-.023,.108,.086,.047],
 [.009,.131,.116,.031],[.046,.149,.137,.019],[.081,.161,.148,.015],
 [.127,.168,.154,.014],[.166,.169,.153,.008],[.225,.172,.150,0],
 [.282,.159,.132,0],[.333,.118,.106,0],[.366,.062,.057,0],[.382,.003,.004,0]
]

# Continuous jaw with a forward chin, cheek ridge and modeled nose.
static func face_relief890(x:float,y:float)->float:
 var nose=.020*exp(-pow(x/.025,2.0)-pow((y-.103)/.048,2.0))
 var tip=.008*exp(-pow(x/.029,2.0)-pow((y-.083)/.021,2.0))
 var lips=.005*exp(-pow(x/.047,2.0)-pow((y-.048)/.018,2.0))
 return nose+tip+lips

static func face_mesh890(n:Node3D,c:Color):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_smooth_group(0)
 var count=64
 var rows=FACE887.size()
 for row in FACE887:
  for j in range(count):
   var angle=TAU*j/count
   var x=float(row[1])*cos(angle)
   var y=float(row[0])
   var z=float(row[3])+float(row[2])*sin(angle)
   if sin(angle)>0.0: z+=face_relief890(x,y)*pow(sin(angle),3.0)
   st.add_vertex(Vector3(x,y,z))
 for i in range(rows-1):
  for j in range(count):
   var a=i*count+j
   var b=i*count+(j+1)%count
   var d=a+count
   var e=b+count
   for ix in [a,b,d,b,e,d]: st.add_index(ix)
 var bottom=rows*count
 st.add_vertex(Vector3(0,-.054,.082))
 st.add_vertex(Vector3(0,.383,0))
 for j in range(count):
  var k=(j+1)%count
  for ix in [bottom,k,j,bottom+1,(rows-1)*count+j,(rows-1)*count+k]: st.add_index(ix)
 st.generate_normals()
 shape886(n,st.commit(),Vector3.ZERO,c,0.0,.85)

static func face_front887(x:float,y:float)->float:
 var row=FACE887[0]
 var next=FACE887[1]
 for i in range(FACE887.size()-1):
  row=FACE887[i]
  next=FACE887[i+1]
  if y<=float(next[0]): break
 var t=clampf((y-float(row[0]))/maxf(.001,float(next[0])-float(row[0])),0.0,1.0)
 var w=lerpf(float(row[1]),float(next[1]),t)
 var d=lerpf(float(row[2]),float(next[2]),t)
 var z=lerpf(float(row[3]),float(next[3]),t)
 var front=sqrt(maxf(0.0,1.0-pow(x/maxf(.001,w),2.0)))
 return z+d*front+face_relief890(x,y)*pow(front,3.0)

static func face_patch887(n:Node3D,points:Array,c:Color,offset:float=.0025):
 # Tessellated into triangles so the eye follows the head curvature.
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var center=Vector2.ZERO
 for p in points: center+=p
 center/=float(points.size())
 for i in range(points.size()):
  var a:Vector2=points[i]
  var b:Vector2=points[(i+1)%points.size()]
  var ab=(a+b)*.5
  var ca=(center+a)*.5
  var cb=(center+b)*.5
  for p in [center,ca,cb,ca,a,ab,cb,ab,b,ca,ab,cb]:
   st.add_vertex(Vector3(p.x,p.y,face_front887(p.x,p.y)+offset))
 st.generate_normals()
 var mi=shape886(n,st.commit(),Vector3.ZERO,c,0.0,.83)
 var mat:StandardMaterial3D=mi.material_override.duplicate()
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mi.material_override=mat

static func eye887(n:Node3D,side:float):
 var x=side*.073
 var y=.179
 # Almond outline with angular corners, then iris and highlights.
 var outline=[Vector2(x-side*.049,y-.004),Vector2(x-side*.029,y+.015),Vector2(x+side*.014,y+.019),Vector2(x+side*.047,y+.008),Vector2(x+side*.025,y-.014),Vector2(x-side*.022,y-.014)]
 face_patch887(n,outline,Color("3a2b39"),.003)
 var inner=[]
 for p in outline: inner.append(Vector2(x,y)+ (p-Vector2(x,y))*.80)
 face_patch887(n,inner,Color("f5e9e3"),.005)
 for j in range(3):
  var pts=[]
  var cx=x-side*.003 if j<2 else x-side*.009
  var cy=y if j<2 else y+.006
  var rx=[.019,.008,.004][j]
  var ry=[.017,.013,.004][j]
  for i in range(16):
   var a=TAU*i/16.0
   pts.append(Vector2(cx+cos(a)*rx,cy+sin(a)*ry))
  face_patch887(n,pts,[Color("b8404b"),Color("321a27"),Color("fff7ec")][j],.007+.0015*j)
 face_patch887(n,[Vector2(x-.046,y+.051),Vector2(x-.014,y+.059),Vector2(x+.022,y+.057),Vector2(x+.047,y+.049),Vector2(x+.020,y+.052),Vector2(x-.013,y+.054)],Color("9991a4"),.003)

# Beveled polygon plate: flat quadrilateral/triangular faces, not an
# ellipsoid. The front outline is expressed in local XYZ bone space.
static func plate887(n:Node3D,outline:Array,tint:Color,edge:Color,depth:float=.018):
 var center=Vector3.ZERO
 for p in outline: center+=p
 center/=float(outline.size())
 var inner=[]
 for p in outline: inner.append(center+(p-center)*.84+Vector3(0,0,depth))
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in range(outline.size()):
  var k=(j+1)%outline.size()
  for p in [center+Vector3(0,0,depth),inner[j],inner[k]]: st.add_vertex(p)
 st.generate_normals()
 var mi=shape886(n,st.commit(),Vector3.ZERO,tint,.16,.60)
 var mat:StandardMaterial3D=mi.material_override.duplicate()
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mi.material_override=mat
 var rim=SurfaceTool.new()
 rim.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in range(outline.size()):
  var k=(j+1)%outline.size()
  for p in [outline[j],outline[k],inner[j],outline[k],inner[k],inner[j]]: rim.add_vertex(p)
 rim.generate_normals()
 var ri=shape886(n,rim.commit(),Vector3.ZERO,edge,.24,.62)
 var rm:StandardMaterial3D=ri.material_override.duplicate()
 rm.cull_mode=BaseMaterial3D.CULL_DISABLED
 ri.material_override=rm

static func quality_geometry886(h:Array):
 var cloth=Color("24212d")
 var dark=Color("191b24")
 var leather=Color("24212b")
 var red=Color("c52e47")
 var red_dark=Color("85213a")
 var metal=Color("444754")
 var edge=Color("757785")
 var brass=Color("c4a274")
 var pale=Color("e6bfae")
 var hair=Color("ded9e8")
 var hair_dark=Color("aaa3be")
 var pelvis:Node3D=h[1]
 loft886(pelvis,[[-.16,.162,.127],[-.09,.203,.157],[.035,.211,.164],[.125,.178,.137],[.19,.162,.131]],cloth,24)
 loft886(pelvis,[[.019,.211,.168],[.069,.220,.177],[.112,.211,.169],[.154,.189,.153]],red_dark,24)
 loft886(pelvis,[[.059,.222,.179],[.073,.224,.181]],red,24)
 plate887(pelvis,[Vector3(-.065,.037,.184),Vector3(.065,.037,.184),Vector3(.061,.116,.175),Vector3(-.061,.116,.175)],dark,brass,.008)
 # Tied sash ends overlap the left hip.
 panel886(pelvis,[[-.135,.087,.145,.040],[-.204,.035,.128,.047],[-.224,-.10,.103,.036],[-.191,-.22,.095,.017]],red,red_dark)
 var waist:Node3D=h[2]
 loft886(waist,[[-.15,.178,.140],[-.055,.170,.135],[.035,.158,.128],[.14,.176,.14],[.26,.213,.15],[.30,.218,.15]],cloth,24)
 var chest:Node3D=h[3]
 loft886(chest,[[-.19,.194,.142],[-.10,.210,.154],[.02,.227,.171],[.105,.219,.157],[.165,.180,.126],[.218,.111,.095],[.255,.084,.079]],pale,32)
 loft886(chest,[[-.19,.199,.147],[-.10,.215,.159],[.02,.231,.176],[.076,.226,.164],[.097,.215,.155]],cloth,32)
 # Asymmetric neck wrap: covered sword-arm shoulder and exposed opposite
 # shoulder. The portrait shows a black off-shoulder sleeve with red trim.
 panel886(chest,[[-.093,.223,.107,.043],[-.113,.155,.149,.067],[-.097,.080,.174,.082],[-.020,-.13,.168,.076]],cloth,red_dark)
 panel886(chest,[[-.061,.224,.116,.017],[-.055,.157,.166,.019],[.012,.080,.187,.019],[.072,-.13,.171,.018]],red,red_dark)
 panel886(chest,[[.15,.100,.119,.043],[.104,.079,.161,.059],[.045,.026,.180,.054],[-.025,-.14,.161,.051]],cloth,red)
 loft886(chest,[[.209,.098,.089],[.254,.099,.090]],dark,24)
 loft886(chest,[[.233,.101,.092],[.245,.101,.092]],brass,24,.35,.55)
 plate887(chest,[Vector3(-.027,.212,.100),Vector3(.027,.212,.100),Vector3(.019,.245,.095),Vector3(-.019,.245,.095)],brass,red_dark,.009)
 # Fine red wrap seam runs into the obi.
 panel886(waist,[[.088,.23,.145,.015],[.052,.11,.140,.018],[-.027,.02,.137,.019],[-.10,-.10,.145,.018]],red_dark,red)
 loft886(h[4],[[-.11,.085,.080],[.010,.073,.069],[.095,.072,.072],[.158,.087,.084]],pale,24)
 var head:Node3D=h[5]
 face_mesh890(head,pale)
 for side in [-1,1]:
  # Angular ear shell, not a detached sphere.
  plate887(head,[Vector3(side*.152,.081,.014),Vector3(side*.180,.095,-.003),Vector3(side*.18,.153,-.009),Vector3(side*.154,.171,.006)],pale,Color("d4a497"),.004)
  eye887(head,side)
 # Small nose ridge and mouth are shallow face-conforming facets.
 # Nose is sculpted into the face; the lower lip lies above the chin.
 face_patch887(head,[Vector2(-.026,.048),Vector2(-.010,.052),Vector2(0,.050),Vector2(.010,.052),Vector2(.026,.048),Vector2(.010,.045),Vector2(-.010,.045)],Color("9d626a"),.0028)
 face_patch887(head,[Vector2(-.016,.042),Vector2(0,.038),Vector2(.016,.042),Vector2(0,.044)],Color("dba795"),.0027)
 # A continuous sculpted cap rather than a stack of bright spheres.
 loft886(head,[[.198,.173,.145,-.024],[.255,.184,.164,-.028],[.303,.173,.153,-.028],[.352,.125,.110,-.027],[.389,.052,.052,-.026],[.402,.002,.003,-.022]],hair,36)
 for j in range(7):
  var x=(j-3)*.042
  var tip=Vector3(x+.037,.200+.047*absf(x)/.13+.023*cos(j*.90),.160-absf(x)*.22)
  lock886(head,Vector3(x*.62-.043,.378,.021),Vector3(x*.88-.030,.365,.119),Vector3(x+.024,.291,.184),tip,.043,.012,hair if j%3!=0 else Color("c6bfd5"),17,8)
 for side in [-1,1]:
  for j in range(3):
   var z=-.025-j*.043
   lock886(head,Vector3(side*(.112+j*.014),.327,z),Vector3(side*.182,.25,z+.014),Vector3(side*.180,.105,z+.016),Vector3(side*(.148+j*.012),-.056-j*.037,z-.02),.039,.025,hair if j!=2 else hair_dark,16,8)
  lock886(head,Vector3(side*.05,.362,-.06),Vector3(side*.11,.28,-.15),Vector3(side*.143,.14,-.176),Vector3(side*.13,.049,-.128),.068,.035,hair_dark,16,10)
 # Portrait silhouette: high, long silver ponytail, red silk bow and
 # dark floral hairpin. Hair is swept back in multiple flat-tapered locks.
 var pony:Node3D=h[18]
 loft886(pony,[[-.035,.065,.061],[.008,.080,.070],[.048,.058,.052]],red_dark,16)
 for j in range(9):
  var x=(j-4)*.024
  var spread=x*1.80
  lock886(pony,Vector3(x*.55,.014,-.014),Vector3(spread,.04,-.19),Vector3(spread*1.09,-.31,-.40),Vector3(x*.61,-.74-absf(x)*.45,-.26),.040,.025,hair if j%3!=0 else hair_dark,28,9)
 # Folded ribbon loops and two long pointed ends.
 for side in [-1,1]:
  panel886(pony,[[side*.02,.026,.054,.018],[side*.092,.067,.058,.041],[side*.161,.078,.043,.042],[side*.189,.032,.028,.012]],red,red_dark)
  panel886(pony,[[side*.03,.015,.060,.018],[side*.065,-.071,.045,.024],[side*.095,-.189,.008,.024],[side*.162,-.326,-.063,.004]],red,red_dark)
 # Small layered red blossom at the side of the tie, with a gold center.
 for j in range(5):
  var angle=TAU*j/5.0
  var c=Vector3(-.056,.039,.087)
  var d=Vector3(cos(angle),sin(angle),0)
  var t=Vector3(-d.y,d.x,0)
  plate887(pony,[c+d*.012+t*.009,c+d*.054+t*.020,c+d*.070,c+d*.054-t*.020,c+d*.012-t*.009],red,red_dark,.005)
 plate887(pony,[Vector3(-.068,.030,.098),Vector3(-.043,.030,.098),Vector3(-.043,.047,.098),Vector3(-.068,.047,.098)],brass,red_dark,.004)
 # Fitted continuous sleeves and forearms, with beveled armor faces.
 for i in [6,9]:
  var side=-1.0 if i==6 else 1.0
  var upper:Node3D=h[i]
  # Black sleeve with crimson seam on the covered arm; low sleeve edge
  # starts below the uncovered shoulder on the opposite arm.
  if i==6:
   plate887(upper,[Vector3(-.068,.034,.074),Vector3(.063,.034,.074),Vector3(.075,-.030,.079),Vector3(.053,-.060,.079),Vector3(-.059,-.060,.079),Vector3(-.078,-.026,.075)],cloth,red_dark,.008)
  else:
   loft886(upper,[[-.116,.083,.079],[-.094,.086,.081]],red,24)
   # tiny embroidered diamond on the black sleeve, matching portrait.
   plate887(upper,[Vector3(0,-.144,.080),Vector3(.023,-.174,.078),Vector3(0,-.204,.078),Vector3(-.023,-.174,.078)],red,red_dark,.003)
  var fore:Node3D=h[i+1]
  plate887(fore,[Vector3(-.055,-.247,.062),Vector3(.055,-.247,.062),Vector3(.075,-.067,.072),Vector3(.039,-.023,.074),Vector3(-.039,-.023,.074),Vector3(-.075,-.067,.072)],metal,edge,.016)
  plate887(fore,[Vector3(-.056,-.248,.075),Vector3(.056,-.248,.075),Vector3(.058,-.220,.078),Vector3(-.058,-.220,.078)],red_dark,brass,.007)
  var hand:Node3D=h[i+2]
  loft886(hand,[[-.098,.034,.026],[-.073,.052,.041],[-.025,.055,.043],[.03,.041,.035]],leather,16)
  # The two palms have opposite chirality in the index-side frame.
  var curl_side=1.0 if i==6 else -1.0
  for j in range(4):
   var x=(j-1.5)*.022
   var finger=V.box(hand,Vector3(x,-.073,.027*curl_side),Vector3(.019,.035,.025),dark)
   finger.rotation.x=-.48*curl_side
   var tip=V.box(hand,Vector3(x,-.084,.048*curl_side),Vector3(.018,.021,.021),dark)
   tip.rotation.x=-1.05*curl_side
  var thumb=V.box(hand,Vector3(.042,-.038,.034*curl_side),Vector3(.025,.048,.028),leather)
  thumb.rotation.z=-.60
  thumb.rotation.x=-.42*curl_side
 # Slim, connected trousers and boots. No separate knee balls.
 for i in [12,15]:
  var thigh:Node3D=h[i]
  var shin:Node3D=h[i+1]
  # Slim shin wrap, with one restrained guard and no mechanical knee balls.
  plate887(shin,[Vector3(-.053,-.049,.096),Vector3(.053,-.049,.096),Vector3(.050,-.254,.096),Vector3(0,-.30,.088),Vector3(-.050,-.254,.096)],metal,red_dark,.009)
  loft886(shin,[[-.32,.085,.091],[-.297,.087,.094]],red_dark,20)
  var foot:Node3D=h[i+2]
  loft886(foot,[[-.103,.084,.144,.061],[-.074,.091,.156,.069],[-.024,.087,.149,.066],[.042,.076,.095,.015],[.082,.071,.079]],leather,24)
  loft886(foot,[[-.114,.087,.15,.063],[-.095,.090,.155,.066]],dark,24)
  # Tabi-like soft boots with a subtle front seam.
  panel886(foot,[[0,-.018,.186,.006],[0,-.045,.217,.006],[0,-.080,.219,.004]],dark,leather)
 # Flat overlapping split skirt panels, shaped with triangular hems.
 for i in [21,22]:
  var side=-1.0 if i==21 else 1.0
  var coat:Node3D=h[i]
  panel886(coat,[[0,.065,-.058,.12],[side*.027,-.09,-.079,.151],[side*.051,-.26,-.092,.153],[side*.065,-.43,-.078,.132],[side*.078,-.58,-.049,.105],[side*.09,-.65,-.041,.071]],cloth,red_dark)
  panel886(coat,[[side*.015,.044,-.045,.033],[side*.034,-.10,-.060,.038],[side*.056,-.26,-.075,.037],[side*.072,-.43,-.057,.032],[side*.085,-.60,-.037,.015]],red_dark,red)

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
