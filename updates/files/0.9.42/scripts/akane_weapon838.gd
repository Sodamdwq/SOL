extends RefCounted
# Artist-designed section meshes: asymmetric shinogi blade, flattened oval
# grip with woven flat ribbons, beveled petal guard and hollow lacquer saya.
static var steel:StandardMaterial3D
static var edge:StandardMaterial3D
static var gold:StandardMaterial3D
static var lacquer:StandardMaterial3D
static var cloth:StandardMaterial3D
static var red:StandardMaterial3D
static var weapon_template:Node3D
static var sheath_template:Node3D

static func mat840(c:Color,metallic:float,rough:float)->StandardMaterial3D:
 var m=StandardMaterial3D.new()
 m.albedo_color=c
 m.metallic=metallic
 m.roughness=rough
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 return m

static func add840(n:Node3D,st:SurfaceTool,m:Material):
 st.generate_normals()
 var mi=MeshInstance3D.new()
 mi.mesh=st.commit()
 mi.material_override=m
 n.add_child(mi)

static func begin840()->SurfaceTool:
 var s=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 return s

static func v840(st:SurfaceTool,p:Vector3,uv:Vector2):
 st.set_uv(uv)
 st.add_vertex(p)

static func quad840(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3):
 v840(st,a,Vector2(0,0)); v840(st,b,Vector2(1,0)); v840(st,c,Vector2(1,1))
 v840(st,a,Vector2(0,0)); v840(st,c,Vector2(1,1)); v840(st,d,Vector2(0,1))

static func section840(z:float,w:float,h:float,x:float,sides:int,power:float=0.70)->Array:
 var r=[]
 for j in range(sides):
  var a=TAU*float(j)/float(sides)
  var ca=cos(a)
  var sa=sin(a)
  r.append(Vector3(x+w*signf(ca)*pow(absf(ca),power),h*signf(sa)*pow(absf(sa),power),z))
 return r

static func connect840(st:SurfaceTool,a:Array,b:Array,inside:bool=false):
 for j in range(a.size()):
  var k=(j+1)%a.size()
  if inside: quad840(st,a[j],a[k],b[k],b[j])
  else: quad840(st,a[j],b[j],b[k],a[k])

static func cap840(st:SurfaceTool,r:Array,p:Vector3,back:bool):
 for j in range(r.size()):
  var k=(j+1)%r.size()
  v840(st,p,Vector2(.5,.5))
  v840(st,r[j] if back else r[k],Vector2(0,0))
  v840(st,r[k] if back else r[j],Vector2(1,0))

static func shell840(n:Node3D,rows:Array,m:Material,sides:int=32,power:float=.70):
 var st=begin840()
 var first=section840(rows[0][0],rows[0][1],rows[0][2],rows[0][3],sides,power)
 var last=first
 for j in range(1,rows.size()):
  var r:Array=rows[j]
  var next=section840(r[0],r[1],r[2],r[3],sides,power)
  connect840(st,last,next)
  last=next
 cap840(st,first,Vector3(rows[0][3],0,rows[0][0]),true)
 cap840(st,last,Vector3(rows[-1][3],0,rows[-1][0]),false)
 add840(n,st,m)

# Flat ribbons follow actual surface tangents with overlapping ends.
static func ribbon840(st:SurfaceTool,points:Array,width:float,depth:float,side:float):
 for j in range(points.size()-1):
  var a:Vector3=points[j]
  var b:Vector3=points[j+1]
  var dir=(b-a).normalized()
  var normal=Vector3(0,side,0)
  var d=dir.cross(normal).normalized()*width*.5
  var offset=normal*depth
  quad840(st,a-d,b-d,b+d,a+d)
  quad840(st,a-d+offset,a-d,b-d,b-d+offset)
  quad840(st,a+d,b+d,b+d+offset,a+d+offset)
  quad840(st,a-d+offset,b-d+offset,b+d+offset,a+d+offset)

static func blade_row840(t:float)->Array:
 var z=.175+1.39*t
 var curve=.10*t*t
 var w=lerpf(.043,.029,t)
 var thick=lerpf(.016,.0095,t)
 # Distinct kissaki instead of tapering an entire cylinder to a needle.
 var tip=smoothstep(.84,1.0,t)
 var cutting=curve-w+2.0*w*tip
 var spine=curve+w
 var ridge=lerpf(curve+.0085,spine,tip)
 thick*=1.0-tip*.98
 return [Vector3(cutting,0,z),Vector3(lerpf(cutting,ridge,.74),thick*.83,z),Vector3(ridge,thick,z),Vector3(spine,thick*.42,z),Vector3(spine,-thick*.42,z),Vector3(ridge,-thick,z),Vector3(lerpf(cutting,ridge,.74),-thick*.83,z)]

static func blade840(n:Node3D):
 var panels=[]
 for i in range(7): panels.append(begin840())
 var prev=blade_row840(0.0)
 for i in range(1,73):
  var curr=blade_row840(float(i)/72.0)
  for j in range(7):
   var k=(j+1)%7
   quad840(panels[j],prev[j],curr[j],curr[k],prev[k])
  prev=curr
 for j in range(7): add840(n,panels[j],edge if j in [0,6] else steel)
 var hamon=begin840()
 for side in [-1,1]:
  var a_idx=1 if side>0 else 6
  for i in range(70):
   var t0=float(i)/72.0
   var t1=float(i+1)/72.0
   var a=blade_row840(t0)
   var b=blade_row840(t1)
   var w0=.49+.11*sin(t0*TAU*8.0)+.035*sin(t0*TAU*21.0)
   var w1=.49+.11*sin(t1*TAU*8.0)+.035*sin(t1*TAU*21.0)
   var a0:Vector3=a[0].lerp(a[a_idx],w0)
   var b0:Vector3=b[0].lerp(b[a_idx],w1)
   var a1:Vector3=a[0].lerp(a[a_idx],w0+.045)
   var b1:Vector3=b[0].lerp(b[a_idx],w1+.045)
   var off=Vector3(0,side*.0008,0)
   quad840(hamon,a0+off,b0+off,b1+off,a1+off)
 add840(n,hamon,edge)

# Four petal lobes and inset stepped rim, no round disc primitive.
static func guard840(n:Node3D):
 var st=begin840()
 var prev=[]
 for j in range(4):
  var z=[.060,.072,.099,.112][j]
  var scale=[.90,1.,1.,.90][j]
  var r=[]
  for k in range(64):
   var a=TAU*float(k)/64.0
   var lobe=.90+.10*cos(a*4.0)
   r.append(Vector3(cos(a)*.119*lobe*scale,sin(a)*.081*lobe*scale,z))
  if j>0: connect840(st,prev,r)
  if j==0 or j==3: cap840(st,r,Vector3(0,0,z),j==0)
  prev=r
 add840(n,st,gold)
 var inset=begin840()
 for side in [-1,1]:
  var z=.059 if side<0 else .113
  for j in range(4):
   var a=TAU*j/4.0
   var mid=Vector3(cos(a)*.063,sin(a)*.044,z)
   var u=Vector3(cos(a),sin(a),0)
   var v=Vector3(-sin(a),cos(a),0)
   quad840(inset,mid-u*.021,mid-v*.012,mid+u*.030,mid+v*.012)
 add840(n,inset,lacquer)

static func init838():
 if is_instance_valid(weapon_template): return
 steel=mat840(Color("aebbd0"),.68,.22)
 edge=mat840(Color("e5eef9"),.52,.16)
 edge.emission_enabled=true
 edge.emission=Color("8ea8cb")
 edge.emission_energy_multiplier=.10
 gold=mat840(Color("c6a06a"),.67,.28)
 lacquer=mat840(Color("241b28"),.14,.23)
 cloth=mat840(Color("282332"),0,.89)
 red=mat840(Color("9e233d"),.04,.52)
 weapon_template=Node3D.new()
 var n=weapon_template
 shell840(n,[[-.34,.048,.032,0],[-.327,.062,.041,0],[-.300,.062,.041,0],[-.287,.052,.035,0]],gold)
 shell840(n,[[-.29,.050,.033,0],[-.24,.054,.037,0],[-.10,.051,.036,0],[.02,.058,.039,0],[.047,.060,.041,0]],red)
 # Dense diagonal textile folds with flattened cross section, not tubes.
 var wrap=begin840()
 for i in range(7):
  var z=-.285+i*.044
  for side in [-1,1]:
   for direction in [-1,1]:
    var pts=[]
    for k in range(11):
     var t=float(k)/10.0
     var x=lerpf(-.052,.052,t)*direction
     var y=side*(.024+.016*sin(PI*t))
     pts.append(Vector3(x,y,z+t*.044))
    ribbon840(wrap,pts,.023,.0035,side)
 add840(n,wrap,cloth)
 shell840(n,[[.026,.060,.040,0],[.032,.066,.046,0],[.056,.066,.046,0],[.065,.058,.040,0]],gold)
 guard840(n)
 shell840(n,[[.110,.051,.028,0],[.118,.054,.029,0],[.171,.047,.022,0],[.175,.043,.019,0]],gold,24,.48)
 blade840(n)
 sheath_template=Node3D.new()
 n=sheath_template
 var saya=begin840()
 var outer=[]
 var inner=[]
 for i in range(65):
  var t=float(i)/64.0
  var taper=1.0-.56*smoothstep(.93,1.0,t)
  outer.append(section840(1.46*t,lerpf(.064,.049,t)*taper,lerpf(.032,.025,t)*taper,.10*t*t,32,.58))
  inner.append(section840(.012+1.37*t,lerpf(.052,.037,t)*taper,lerpf(.020,.015,t)*taper,.10*t*t,32,.58))
  if i>0:
   connect840(saya,outer[i-1],outer[i])
   if i<9: connect840(saya,inner[i-1],inner[i],true)
 connect840(saya,inner[0],outer[0])
 cap840(saya,outer[-1],Vector3(.10,0,1.46),false)
 cap840(saya,inner[8],Vector3(.002,0,.18),true)
 add840(n,saya,lacquer)
 for z in [0.015,.18,.44,1.38]:
  var t=z/1.46
  var x=.10*t*t
  var w=lerpf(.066,.052,t)
  var h=lerpf(.035,.028,t)
  shell840(n,[[z,w-.004,h-.003,x],[z+.007,w+.003,h+.002,x],[z+.027,w+.003,h+.002,x],[z+.035,w-.004,h-.003,x]],gold,32,.58)
 var stripe=begin840()
 for side in [-1,1]:
  for i in range(48):
   var a=float(i)/48.0
   var b=float(i+1)/48.0
   var x0=.10*a*a
   var x1=.10*b*b
   var y0=side*(lerpf(.032,.025,a)+.001)
   var y1=side*(lerpf(.032,.025,b)+.001)
   quad840(stripe,Vector3(x0-.017,y0,.10+a*1.24),Vector3(x1-.017,y1,.10+b*1.24),Vector3(x1+.012,y1,.10+b*1.24),Vector3(x0+.012,y0,.10+a*1.24))
 add840(n,stripe,red)
 var cords=begin840()
 for i in range(5):
  for side in [-1,1]:
   var pts=[]
   for k in range(11):
    var t=float(k)/10.0
    pts.append(Vector3(lerpf(-.060,.060,t),side*(.022+.013*sin(t*PI)),.19+i*.037+t*.028))
   ribbon840(cords,pts,.024,.004,side)
 for side in [-1,1]:
  var pts=[]
  for k in range(17):
   var t=float(k)/16.0
   pts.append(Vector3(-.063-side*.026*sin(PI*t),.011-.050*sin(PI*t),.25+.23*t))
  ribbon840(cords,pts,.025,.005,1.0)
 add840(n,cords,red)
 var crest=begin840()
 for side in [-1,1]:
  for i in range(3):
   var center=Vector3(.004,side*.032,.60+i*.075)
   quad840(crest,center+Vector3(-.021,0,0),center+Vector3(0,0,.031),center+Vector3(.021,0,0),center+Vector3(0,0,-.031))
 add840(n,crest,gold)

# Separate geometry for the default skin. Local +Z and the hand origin stay fixed.
static func forge942(saya:bool)->Node3D:
 var root=Node3D.new()
 var surfaces={}
 for mat in [gold,cloth,lacquer,steel,edge,red]: surfaces[mat]=begin840()
 var count=80
 var last=[]
 for i in range(count+1):
  var t=float(i)/count
  var z=1.455*t if saya else .157+1.408*t
  var x=.087*t*t
  var row=[]
  if saya:
   var w=(.049-.009*t)*(1.-.28*smoothstep(.986,1.,t))
   for j in range(24):
    var a=TAU*j/24.
    row.append(Vector3(x+w*cos(a),.027*sin(a),z))
  else:
   var taper=1.-.994*pow(t,24.)
   var w=(.036-.01*t)*taper
   x+=.023*(1.-taper)
   for point in [Vector2(-1,0),Vector2(-.53,.52),Vector2(.42,1),Vector2(1,.65),Vector2(1,-.65),Vector2(.42,-1),Vector2(-.53,-.52)]:
    row.append(Vector3(x+w*point.x,.009*point.y*taper,z))
  if i:
   for j in range(row.size()):
    var next=(j+1)%row.size()
    var mat=gold if saya and (i<=3 or i>=76) else lacquer if saya else edge if j==0 or j==6 else steel
    quad840(surfaces[mat],last[j],row[j],row[next],last[next])
  if saya and (i==0 or i==count): cap840(surfaces[lacquer],row,Vector3(x,0,z),i==0)
  last=row
 if saya:
  for i in range(8):
   var z=.167+i*.018
   shell840(root,[[z,.052,.031,.002],[z+.009,.054,.033,.002],[z+.018,.052,.031,.002]],red,16)
  for sign942 in [-1,1]:
   for k in range(3):
    var z=1.05+k*.083
    var center=Vector3(.087*pow(z/1.455,2),.028*sign942,z)
    for j in range(5):
     var u=Vector3(cos(TAU*j/5.),0,sin(TAU*j/5.))
     var v=Vector3(-u.z,0,u.x)
     quad840(surfaces[gold],center,center+.016*u+.01*v,center+.033*u,center+.016*u-.01*v)
   var cord=[]
   var tie=[]
   for j in range(25):
    var t=j/24.
    cord.append(Vector3(-.045-.124*sin(t*PI),-.029-.015*sin(t*PI),.239+.056*sign942*sin(TAU*t)+.051*sin(PI*t)*sign942))
    tie.append(Vector3(-.046-.037*t+sign942*.024*sin(t*2.6),-.032,.239+t*(.34+sign942*.063)))
   ribbon840(surfaces[red],cord,.015,.005,1.)
   ribbon840(surfaces[red],tie,.013,.005,1.)
 else:
  shell840(root,[[-.34,.041,.03,0],[-.333,.053,.036,0],[-.307,.053,.036,0],[-.3,.047,.033,0]],gold)
  shell840(root,[[-.302,.046,.031,0],[-.14,.043,.03,0],[.041,.049,.033,0]],cloth)
  for i in range(9):
   var z=-.299+.0375*i
   for side in [-1,1]:
    var c=Vector3(0,.034*side,z+.018)
    quad840(surfaces[gold],c-.014*Vector3.RIGHT,c+.012*Vector3.BACK,c+.014*Vector3.RIGHT,c-.012*Vector3.BACK)
    for s in [-1,1]:
     var pts=[]
     for j in range(13):
      var t=j/12.
      pts.append(Vector3(s*.047*(2.*t-1.),side*(.01+.026*sin(t*PI)),z+.0375*t))
     ribbon840(surfaces[lacquer],pts,.012,.003,side)
  shell840(root,[[.035,.05,.036,0],[.042,.056,.039,0],[.066,.056,.039,0]],gold)
  for i in range(5):
   var row=[]
   for j in range(80):
    var a=TAU*j/80.
    var r=(.9+.1*cos(5*a))*[.86,1.,1.,.92,.86][i]
    row.append(Vector3(.106*r*cos(a),.079*r*sin(a),.066+.009*i))
   if i>0: connect840(surfaces[gold if i!=2 else lacquer],last,row)
   if i==0 or i==4: cap840(surfaces[gold],row,Vector3(0,0,.066+.009*i),i==0)
   last=row
  shell840(root,[[.1,.045,.022,0],[.13,.044,.019,0],[.16,.037,.016,0]],gold,16)
 for mat in surfaces:
  if (saya and mat in [red,gold,lacquer]) or (not saya and mat in [gold,lacquer,steel,edge]):
   add840(root,surfaces[mat],mat)
 return root

static func attach838(parent:Node3D,is_sheath:bool,classic:bool=false)->Node3D:
 init838()
 var n:Node3D=forge942(is_sheath) if classic else (sheath_template if is_sheath else weapon_template).duplicate()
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
