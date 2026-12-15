extends RefCounted
# Separate, reusable rigid meshes with modeled cross sections and fittings.
const V=preload("res://scripts/visual.gd")
static var steel:StandardMaterial3D
static var edge:StandardMaterial3D
static var gold:StandardMaterial3D
static var lacquer:StandardMaterial3D
static var cloth:StandardMaterial3D
static var red:StandardMaterial3D
static var weapon_template:Node3D
static var sheath_template:Node3D

static func metal(c:Color,m:float,r:float)->StandardMaterial3D:
 var mat=StandardMaterial3D.new()
 mat.albedo_color=c
 mat.metallic=m
 mat.roughness=r
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 return mat

static func add_mesh(n:Node3D,mesh:Mesh,mat:Material,p:Vector3=Vector3.ZERO)->MeshInstance3D:
 var mi=MeshInstance3D.new()
 mi.mesh=mesh
 mi.material_override=mat
 n.add_child(mi)
 mi.position=p
 return mi

# The length axis is +Z. A closed faceted sweep, with independent surface
# normals and a curved centerline. Rows: z, half width, half thickness, x.
static func point(row:Array,j:int,sides:int)->Vector3:
 var a=TAU*float(j)/float(sides)
 return Vector3(float(row[3])+cos(a)*float(row[1]),sin(a)*float(row[2]),float(row[0]))

static func tri(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3):
 st.add_vertex(a); st.add_vertex(b); st.add_vertex(c)

static func sweep(n:Node3D,rows:Array,sides:int,mat:Material,caps:bool=true)->MeshInstance3D:
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for k in range(rows.size()-1):
  for j in range(sides):
   var a=point(rows[k],j,sides)
   var b=point(rows[k],j+1,sides)
   var c=point(rows[k+1],j+1,sides)
   var d=point(rows[k+1],j,sides)
   tri(st,a,c,b); tri(st,a,d,c)
 if caps:
  for j in range(sides):
   var first:Array=rows[0]
   var last:Array=rows[-1]
   tri(st,Vector3(first[3],0,first[0]),point(first,j,sides),point(first,j+1,sides))
   tri(st,Vector3(last[3],0,last[0]),point(last,j+1,sides),point(last,j,sides))
 st.generate_normals()
 return add_mesh(n,st.commit(),mat)

static func tube(n:Node3D,a:Vector3,b:Vector3,r:float,mat:Material,sides:int=8):
 var d=b-a
 if d.length()<.0001: return
 var mesh=CylinderMesh.new()
 mesh.top_radius=r
 mesh.bottom_radius=r
 mesh.height=d.length()
 mesh.radial_segments=sides
 var mi=add_mesh(n,mesh,mat,(a+b)*.5)
 mi.quaternion=Quaternion(Vector3.UP,d.normalized())

# Batch by material so the decorated weapon stays cheap to render in a MOBA.
static func batch838(n:Node3D):
 var groups={}
 for c in n.get_children():
  if not c is MeshInstance3D: continue
  var mat=c.material_override
  if not groups.has(mat):
   var st=SurfaceTool.new()
   st.begin(Mesh.PRIMITIVE_TRIANGLES)
   groups[mat]=st
  for j in range(c.mesh.get_surface_count()):
   groups[mat].append_from(c.mesh,j,c.transform)
  n.remove_child(c)
  c.free()
 for mat in groups:
  add_mesh(n,groups[mat].commit(),mat)

static func init838():
 if is_instance_valid(weapon_template): return
 steel=metal(Color("b5c5dc"),.73,.24)
 edge=metal(Color("f1f8ff"),.35,.20)
 edge.emission_enabled=true
 edge.emission=Color("b6d7ff")
 edge.emission_energy_multiplier=.16
 gold=metal(Color("cfa35b"),.58,.32)
 lacquer=metal(Color("221a28"),.12,.26)
 cloth=metal(Color("25212c"),0,.86)
 red=metal(Color("a52440"),.06,.58)
 weapon_template=Node3D.new()
 var n=weapon_template
 # Full tang silhouette: pommel, oval tsuka, alternating diamond wraps.
 sweep(n,[[-.34,.060,.043,0],[-.31,.068,.047,0],[-.285,.057,.041,0]],16,gold)
 sweep(n,[[-.29,.052,.039,0],[-.13,.055,.040,0],[.04,.060,.043,0]],16,red)
 for k in range(6):
  var z=-.275+k*.052
  for side in [-1,1]:
   for j in range(2):
    var a=Vector3(-.049,side*.028,z+j*.019)
    var b=Vector3(0,side*.043,z+.026+j*.019)
    var c=Vector3(.049,side*.028,z+j*.019)
    tube(n,a,b,.013,cloth)
    tube(n,b,c,.013,cloth)
   tube(n,Vector3(-.048,side*.029,z+.045),Vector3(.048,side*.029,z+.045),.007,cloth)
 sweep(n,[[.025,.064,.047,0],[.065,.070,.051,0]],16,gold)
 # Lobed tsuba with gold rim and a contrasting inset.
 sweep(n,[[.065,.123,.096,0],[.078,.140,.109,0],[.098,.140,.109,0],[.111,.124,.096,0]],16,gold)
 sweep(n,[[.074,.117,.091,0],[.102,.117,.091,0]],16,lacquer)
 for j in range(8):
  var a=TAU*j/8.0
  var dot=SphereMesh.new()
  dot.radius=.010; dot.height=.020; dot.radial_segments=8; dot.rings=4
  add_mesh(n,dot,gold,Vector3(cos(a)*.103,sin(a)*.076,.112))
 sweep(n,[[.11,.065,.041,0],[.175,.065,.037,0]],8,gold)
 # Katana shinogi ridge, one cutting edge, curved spine and separate hamon.
 var blade_rows:Array=[]
 for j in range(19):
  var t=float(j)/18.0
  var w=lerpf(.061,.037,t)
  var x=.093*t*t
  if j==18: w=.001
  blade_rows.append([.175+1.37*t,w,lerpf(.027,.007,t) if j<18 else .001,x])
 sweep(n,blade_rows,8,steel)
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in range(blade_rows.size()-1):
  var a:Array=blade_rows[j]
  var b:Array=blade_rows[j+1]
  for side in [-1,1]:
   var a0=Vector3(a[3]-a[1],0,a[0])
   var b0=Vector3(b[3]-b[1],0,b[0])
   var a1=Vector3(a[3]-a[1]*.64,side*(a[2]*.46+.001),a[0])
   var b1=Vector3(b[3]-b[1]*.64,side*(b[2]*.46+.001),b[0])
   tri(st,a0,b0,b1); tri(st,a0,b1,a1)
   var wav=.008*sin(j*2.1)
   var wav2=.008*sin((j+1)*2.1)
   tube(n,Vector3(a[3]-a[1]*.55+wav,side*(a[2]*.62+.002),a[0]),Vector3(b[3]-b[1]*.55+wav2,side*(b[2]*.62+.002),b[0]),.003,edge,5)
 st.generate_normals()
 add_mesh(n,st.commit(),edge)
 # Saya, curved and slightly larger than the blade. Dark red lacquer panel,
 # gold koiguchi, suspension cord, end cap. Open mouth with black inset.
 sheath_template=Node3D.new()
 n=sheath_template
 var saya:Array=[]
 for j in range(20):
  var t=float(j)/19.0
  saya.append([1.45*t,lerpf(.082,.057,t) if j<19 else .024,lerpf(.046,.036,t) if j<19 else .020,.093*t*t])
 sweep(n,saya,16,lacquer,false)
 sweep(n,[[0,.089,.052,0],[.065,.089,.052,.001]],16,gold,false)
 sweep(n,[[.008,.066,.031,0],[.075,.062,.028,0]],16,cloth)
 sweep(n,[[.13,.085,.049,.001],[.16,.085,.049,.002]],16,gold)
 sweep(n,[[.40,.080,.047,.007],[.43,.080,.047,.008]],16,gold)
 sweep(n,[[1.365,.064,.040,.082],[1.425,.064,.039,.09],[1.47,.024,.020,.095]],16,gold)
 for j in range(12):
  var t=float(j)/12.0
  var u=float(j+1)/12.0
  tube(n,Vector3(.093*t*t,.044-.007*t,.13+1.18*t),Vector3(.093*u*u,.044-.007*u,.13+1.18*u),.012,red)
 for j in range(5):
  var z=.19+j*.038
  tube(n,Vector3(-.082,0,z),Vector3(0,.051,z+.035),.012,red)
  tube(n,Vector3(0,.051,z+.035),Vector3(.082,0,z),.012,red)
 tube(n,Vector3(-.082,0,.20),Vector3(-.13,-.035,.30),.017,red)
 tube(n,Vector3(-.13,-.035,.30),Vector3(-.075,-.01,.43),.017,red)
 tube(n,Vector3(-.12,-.035,.30),Vector3(-.18,-.06,.49),.009,red)
 batch838(weapon_template)
 batch838(sheath_template)

static func attach838(parent:Node3D,is_sheath:bool)->Node3D:
 init838()
 var n:Node3D=(sheath_template if is_sheath else weapon_template).duplicate()
 parent.add_child(n)
 # Per-instance materials so bush fade never changes another champion.
 var copies:Dictionary={}
 for c in n.get_children():
  if c is MeshInstance3D:
   var original=c.material_override
   if not copies.has(original): copies[original]=original.duplicate()
   c.material_override=copies[original]
 n.set_meta("mats838",copies.values())
 return n

static func fade838(n:Node3D,alpha:float):
 if is_equal_approx(float(n.get_meta("alpha838",-1.0)),alpha): return
 n.set_meta("alpha838",alpha)
 n.visible=alpha>.02
 for mat in n.get_meta("mats838",[]):
  mat.transparency=BaseMaterial3D.TRANSPARENCY_DISABLED if alpha>=.99 else BaseMaterial3D.TRANSPARENCY_ALPHA
  var c:Color=mat.albedo_color
  c.a=alpha
  mat.albedo_color=c
