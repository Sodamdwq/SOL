extends RefCounted
# One immutable, vertex-coloured surface per design, +Z nose at the hit position.
static var cache={}
static var mat:StandardMaterial3D
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const O=Vector3.ZERO
const WHITE=Color("fffbe2")
var verts=PackedVector3Array()
var colors=PackedColorArray()

static func kind(u,target,dtype,speed):
 if dtype=="true": return 6
 if u.kind=="tower": return 7
 if u.kind=="siege": return 8
 if u.kind!="hero": return 9
 if u.hero==10 and speed>30: return 52
 return (10 if target else 30)+u.hero

static func style(s):
 if s.get("akane_reflected812",false): return 5 if s.get("perfect885",false) else 4
 if s.get("item_secondary821",false): return 53
 if s.get("lead913",0)>0: return s.lead913
 return s.get("art917",0)

func tri(a,b,c,col,shade):
 verts.append(a)
 verts.append(b)
 verts.append(c)
 colors.append(col)
 colors.append(col)
 colors.append(shade)

func rod(a:Vector3,b:Vector3,r:float,q:float,col:Color,n=5):
 var axis=(b-a).normalized()
 var x=axis.cross(Y if absf(axis.y)<.95 else X).normalized()
 var y=axis.cross(x)
 var prev=x
 for i in range(1,n+1):
  var angle=TAU*i/n
  var next=x*cos(angle)+y*sin(angle)
  var tint=col.darkened(.25*(1.-cos(angle)))
  if r>0.: tri(a+r*prev,a+r*next,b+q*next,tint,col)
  if q>0.: tri(b+q*next,b+q*prev,a+r*prev,col,tint)
  prev=next

func path(points,w,c):
 for i in range(1,points.size()): rod(points[i-1],points[i],w,w*.79,c,4)

func hoop(p,r,c,w=.023,start=0.,span=TAU,vertical=false,steps=16):
 var last=p+X*r*cos(start)+(Y if vertical else Z)*r*sin(start)
 for i in range(1,steps+1):
  var a=start+span*i/steps
  var tip=p+X*r*cos(a)+(Y if vertical else Z)*r*sin(a)
  rod(last,tip,w,w,c,4)
  last=tip

func finish(key):
 if mat==null:
  mat=StandardMaterial3D.new()
  mat.vertex_color_use_as_albedo=true
  mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 var arr=[]
 arr.resize(Mesh.ARRAY_MAX)
 arr[Mesh.ARRAY_VERTEX]=verts
 arr[Mesh.ARRAY_COLOR]=colors
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
 mesh.surface_set_material(0,mat)
 cache[key]=mesh
 return mesh

static func bullet(id,team):
 var key=id*2+team
 if cache.has(key): return cache[key]
 var art=new()
 art.make_shot(id,Color("50caff") if team==0 else Color("ff545c"))
 return art.finish(key)

func make_shot(id,team):
 var h=id-30 if id>=30 else id-10
 var c=Color("ffb044")
 var p=-Z*.31
 var skill=id>=30
 if id==57:
  c=Color("67dfff")
  for j in 8:
   var a=PI*j/8
   var b=PI*(j+1)/8
   rod(p+Z*.30*cos(a),p+Z*.30*cos(b),.30*sin(a),.30*sin(b),WHITE if j<5 else c,10)
  for j in 6:
   var d=X*cos(j*PI/3)+Y*sin(j*PI/3)
   rod(p+d*.20,p+d*.43-Z*.06,.068,.005,c)
   rod(p+d*.22-Z*.1,p+d*.31-Z*(.73+.26*(j%3)),.06,.002,c.lightened(.22*j/6))
  hoop(p,.34,c,.025,0.,TAU,true,12)
 elif id in [1,2,3,11,31]:
  c=Color("41ffef") if id==2 else Color("ff8030" if id==3 else "ffd156")
  # Rounded copper jacket, brass bearing surface and crimped base.
  rod(-Z*.18,O,.162,.015,Color("ffb06c"),12)
  rod(-Z*.49,-Z*.18,.166,.162,Color("ffcd56"),12)
  rod(-Z*.54,-Z*.49,.188,.188,Color("aa5224"),12)
  rod(-Z*.58,-Z*.54,.13,.188,WHITE,12)
  rod(-Z*(2.04 if id==3 else 1.43),-Z*.58,0.,.136,c)
  rod(-Z*.52+Y*.157,-Z*.16+Y*.157,.018,.013,WHITE)
  if id in [2,3]:
   for side in [-1,1]: rod(-Z*1.29+X*.23*side,-Z*.55+X*.14*side,0.,.044,c)
 elif id in [4,5] or h==7:
  c=Color("ff2859" if id in [4,5] else "cf532f")
  for i in range(-7,7):
   var a=X*i*.083-Z*.009*i*i
   var b=X*(i+1)*.083-Z*.009*(i+1)*(i+1)
   tri(a,b,-Z*.64,c,c.darkened(.68))
   rod(a,b,.024,.024,WHITE if id==5 else c.lightened(.46))
  if h==7: path([O,-Z*.42+X*.36,-Z*.79+X*.26,-Z*.69],.055,WHITE)
 elif id==53:
  # Twin wind blades with a bright spine and split blue wake.
  for side in [-1,1]:
   var outer=p+X*.29*side
   var end=-Z*.85+X*.19*side
   tri(O,outer,end,Color("41dcff"),Color("3559ff"))
   path([O,outer,end],.042,WHITE)
   rod(end,-Z*1.52+X*.34*side,.052,0.,Color("439cff"))
  rod(-Z*.97,O,.035,.012,Color("c6fcff"))
 elif id in [20,40,52]:
  c=Color("66faff")
  rod(-Z*(2.65 if id==52 else 1.54),O,.005,.055,c)
  rod(-Z*.44,O,.135,0.,WHITE)
  for side in [-1,1]:
   tri(-Z*.34,-Z*.97+X*.23*side,-Z*.66,c,WHITE)
  if id==52:
   for j in 3: hoop(-Z*(.38+j*.38),.19+j*.045,c,.025,0.,TAU,true)
 elif h==3:
  for i in 6:
   var a=i*TAU/6
   var v=X*cos(a)+Y*sin(a)
   rod(p+v*.13,-Z*(.85+.17*(i%3))+v*.32,.092,.001,Color("ff5019"))
  rod(-Z*(1.58 if skill else .81),p,.005,.25,Color("ff9224"))
  rod(p,O,.25,0.,WHITE)
 elif h==4:
  for side in [-1,1]:
   tri(O,-Z*.47+X*.32*side,-Z*.72,Color("a675ff"),Color("31134e"))
   rod(-Z*.47+X*.32*side,O,.037,0.,Color("dfaaff"))
  rod(-Z*1.18,-Z*.63,.039,.085,Color("6544be"))
 elif h==5:
  hoop(p,.31,Color("ffc340"),.037,0.,TAU,true)
  for v in [X,Y,-X,-Y]: rod(p,p+v*.43,.11,0.,WHITE)
  rod(-Z*1.06,O,0.,.08,Color("ffcb47"))
 elif h==6:
  for i in range(-1,3): rod(-Z*.48+X*(i-.5)*.147,-Z*.05+X*(i-.5)*.147,.102,.09,Color("e1e9ff"))
  rod(p,p+X*.34-Z*.14,.11,.125,Color("8198bd"))
  rod(-Z*.69,-Z*.44,.26,.31,Color("3d65b7"),8)
  for side in [-1,1]: rod(-Z*.68+X*side*.15,-Z*1.38+X*side*.18,.112,0.,Color("32cfff"))
 elif h==8:
  for j in 3:
   for side in [-1,1]:
    rod(-Z*j*.35,-Z*(j*.35+.32)+X*.27*side,.064,.018,Color("ff45e7") if j==1 else Color("52efff"))
 elif h==9:
  rod(p,O,.246,0.,Color("be85ff"),8)
  for i in 3:
   var last=p
   for j in range(1,10):
    var a=TAU*i/3.+.44*j
    var tip=p-Z*.12*j+(X*cos(a)+Y*sin(a))*.24
    rod(last,tip,.093-.009*j,.08-.008*j,Color("9140ff") if i else Color("82ffb9"))
    last=tip
 elif h==11:
  for side in [-1,1]:
   path([O,p+X*.24*side,p-Z*.12-X*.07*side,-Z*.75+X*.24*side,-Z*1.23],.052,Color("43eaff") if side==1 else WHITE)
  rod(-Z*.67,p,.004,.16,Color("4e9bff"),4)
 else:
  var r=.31 if id in [7,8] else .185
  rod(-Z*.7,p,.005,r,team,8)
  rod(p,O,r,.004,WHITE if id==6 else team.lightened(.5),8)
  if id==7: hoop(p,.38,team,.052,0.,TAU,true,6)
  if id==8: rod(-Z*.81,-Z*.26,.22,.22,Color("a8a7af"),8)
 # Team-coloured tracer at the rear, independent of the weapon palette.
 rod(-Z*1.32,-Z*.55,.003,.068,team)

# Each row is a family. The index selects the accent, number of facets and orbit.
const FAMILIES=[
 ["barrier","spellguard821","bloodguard76","ward76","blessing76","groupward83","lifeline821","maw821","manashield821","shockguard83","eclipse821","overheal821"],
 ["heal","teamheal76","rootheal76","sustain83","aid76","reap76","pot220","pot221","cleanse83","tide822","regen","heal_amp"],
 ["lifesteal","drain","siphon83","heart821","sunder821"],
 ["wound_ad821","wound_ap821","wound_crit821","wound","bramble83"],
 ["thorn821","furnace821","thorns","bulwark76","fortress83","plate83","anticrit821","spellward821","veil83","allyguard76","resolve76","impact979"],
 ["chill76","frost76","glacier821","stasis","tenacity83"],
 ["poison822","venom89","apburn821","ember83"],
 ["charged89","quick76","arcbolt89","magic_hit","luden","echo821","balance821","rapid83","void76","antimagic76"],
 ["hydra821","raven821","cleave83","multishot821","phantom821","salvo83"],
 ["sprint","teamrush83","blink","fleet83","ultdrive821","rage76"],
 ["pot222","mana76","manawell76","manaedge83","reservoir83","solar822","focus821","glory821"],
 ["carve821","mshred821","shieldcut821","shieldshot89","shieldbreak76","tankhunter76","tankbolt89","giant83"],
 ["third821","execute821","finish76","hexfinish83","moonhunt89","opening83","piercer76","ambush76","spellblade76","blade821","sun76","titan76","onhit_hp","duel76","crit_amp"],
 ["pulse951","hammer951","chime951","crescent951","lotus958"]
]
const PALETTE=["5bceff","53ffb2","ff3857","ff3462","ff985f","82eeff","96f52c","83caff","ff9952","69ffe1","478cff","ffcc45","ff6c48"]
static var codes={}
static func code(tag):
 if codes.is_empty():
  for i in FAMILIES.size():
   for j in FAMILIES[i].size(): codes[FAMILIES[i][j]]=i*16+j
 return codes.get(tag,-1)

static func badge(k):
 if cache.has(1000+k): return cache[1000+k]
 var art=new()
 art.emblem(k>>4,k%16)
 return art.finish(1000+k)

func emblem(f,j):
 if f==13:
  gear958(j)
  return
 var c=Color(PALETTE[f])
 c=Color.from_hsv(fposmod(c.h+(.032*j if j%2 else -.019*j),1.),.78,1.)
 if f==6 and j>=2: c=Color("ff6217" if j==2 else "ffb024")
 if f==5 and j==3: c=Color("ffda67")
 var r=.44+.046*(j%4)
 var count=3+j%5
 var gold=WHITE.lerp(c,.42)
 match f:
  0:
   for i in count:
    var a=TAU*i/count
    var p=Vector3(sin(a),0,cos(a))*.74
    var side=Vector3(cos(a),0,-sin(a))*.29
    path([p-Y*.5,p+side,p+side+Y*.32,p+Y*.49,p-side+Y*.32,p-side,p-Y*.5],.042,c)
    rod(p-Y*.24,p+Y*.34,.056,.008,gold)
  1:
   for i in 2+j%3:
    var p=Vector3(cos(i*2.4),.22*i,sin(i*2.4))*.53
    rod(p-X*.15,p+X*.15,.041,.041,c)
    rod(p-Y*.16,p+Y*.16,.048,.048,gold)
   hoop(O,r,c,.031,.6,4.9)
  2:
   for i in count:
    var a=TAU*i/count
    var p=Vector3(cos(a),.11*i,sin(a))*.69
    rod(p-Y*.20,p,.005,.097,c)
    rod(p,p+Y*.11,.097,.003,gold)
  3:
   for s in [-1,1]:
    var d=X*.43+Y*.48*s
    rod(-d,d,.094,.003,c)
    rod(-d*.66,d*.72,.032,.003,WHITE)
   for i in j+1: rod(X*(i*.11-.16)-Y*.4,X*(i*.11-.16)-Y*.67,.032,.001,c)
  4,5:
   for i in count+2:
    var a=TAU*i/(count+2)
    var d=Vector3(cos(a),0,sin(a))
    var p=d*.58
    var peak=p+d*(.42 if f==4 else .09)+Y*(.31 if f==4 else .81)
    rod(p-Y*.33,p,.001,.103,c)
    rod(p,peak,.103,.003,gold,4)
   if f==5: hoop(O,.62,c,.035)
  6:
   for i in count:
    var p=Vector3(cos(i*2.4),.13*i,sin(i*2.4))*r
    if j<2: hoop(p,.09+i*.012,c,.023,0.,TAU,true,7)
    else: path([p-Y*.35,p+X*.14,p-X*.04+Y*.35,p+Y*.56],.063,c)
  7:
   for i in count:
    var d=Vector3(cos(i*TAU/count),0,sin(i*TAU/count))
    path([d*.14,d*r+Y*.25,d*.38-Y*.08,d*.91+Y*.21],.043,c)
  8:
   for i in 2+j%3:
    hoop(Y*(i-.5)*.15,r+i*.22,c,.056,i*2.7,3.85)
    hoop(Y*(i-.5)*.15,r+i*.22+.06,gold,.019,i*2.7,2.61)
  9:
   for i in 2+j%3:
    for s in [-1,1]: rod(Z*(.4-i*.36),X*.48*s-Z*i*.36,.076,.003,c)
  10:
   for i in count:
    var a=TAU*i/count
    var p=Vector3(cos(a),.13*(i%2),sin(a))*r
    rod(p-Y*.24,p,.003,.11,c,4)
    rod(p,p+Y*.24,.11,.003,gold,4)
  11:
   for s in [-1,1]:
    path([Y*.5+X*.09*s,Y*.35+X*r*s,-Y*.12+X*.38*s,-Y*.49+X*.14*s],.064,c)
    path([X*.09*s+Y*.5,X*.22*s+Y*.14,X*.04*s-Y*.04,X*.14*s-Y*.49],.03,gold)
  12:
   for i in count:
    var a=TAU*i/count
    var v=X*cos(a)+Y*sin(a)
    rod(v*.23,v*(r+.32),.082,0.,c)
   hoop(O,r*.71,gold,.027,0.,TAU,true,8)
 if j>0:
  for i in 1+j%4:
   var a=i*TAU/(1+j%4)+j*.6
   hoop(-Y*.11,r+.21+.014*j,gold,.019,a,.39+j*.035,false,5)

func gear958(j):
 var c=Color(["ff3354","ff5a12","ffcc57","bf69ff","4afac4"][j])
 var light=WHITE.lerp(c,.22)
 match j:
  0:
   for sign_x in [-1,1]:
    var d=X*sign_x
    path([O,d*.23+Y*.23,d*.47+Y*.19,d*.54-Y*.04,d*.44-Y*.24,-Y*.59],.057,c)
    for i in 3:
     rod(d*(.55-.07*i)-Y*.12*i,d*(.91-.09*i)+Y*(.29-.19*i),.079,.003,light)
   path([-X*.43,-X*.15,Y*.17,X*.12-Y*.22,X*.22,X*.43],.026,WHITE)
  1:
   hoop(O,.64,c,.034)
   for i in 7:
    var d=X*cos(i*TAU/7.)+Z*sin(i*TAU/7.)
    var side=d.cross(Y)*.14
    path([O,d*.44+side,d*.63,d*1.16+side],.038,c)
    rod(d*.61,d*.8+Y*(.37+.13*(i%3)),.093,.002,light)
  2,4:
   for i in 6:
    var d=X*cos(i*TAU/6.)+Z*sin(i*TAU/6.)
    var side=d.cross(Y)*.18
    var tip=d*.79+Y*.32
    path([O,d*.45+side+Y*.1,tip,d*.45-side+Y*.1,O],.031,c)
    rod(O,tip,.049,.003,light)
   if j==4:
    rod(Y*.42,Y*.93,.068,.068,c)
    rod(Y*.67-X*.21,Y*.67+X*.21,.068,.068,light)
  3:
   for i in 3:
    var p=X*(i-1)*.27
    var last=p-Y*.51-X*.54
    for h in range(1,10):
     var t=h/9.
     var point=p+(X+Y)*(t-.5)*1.08+X*.31*sin(PI*t)
     rod(last,point,.008+.051*sin(PI*t),.006+.048*sin(PI*t),light if i==1 else c)
     last=point
