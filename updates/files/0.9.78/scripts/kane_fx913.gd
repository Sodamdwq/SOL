extends RefCounted
const V=preload("res://scripts/visual.gd")
const HOT=Color("fff4b0")
const GOLD=Color("ff9b2c")
const EMBER=Color("fe4018")
const MINT=Color("82c8ff")
const UP=Vector3.UP
static var material:StandardMaterial3D
var mesh:ImmediateMesh
var origin:Vector3
var eye:Vector3
var drawing=false

static func bullet(parent,kind):
 var color=MINT if kind==2 else GOLD
 var length=1.32 if kind==3 else .93
 V.segment(parent,Vector3(0,0,-length),Vector3.ZERO,.004,.076,color,1.25,6)
 V.segment(parent,Vector3(0,0,-length*.52),Vector3(0,0,.05),.012,.05,HOT,1.8,6)
 for s in [-1.,1.]:
  V.segment(parent,Vector3(.07*s,0,-length*.84),Vector3(.04*s,0,-.09),.002,.013,color,.9,4)

const DUEL=preload("res://scripts/duel971.gd")
var layers={}
func show971(m,key,kind,p,yaw,w,l,t,variant=0.):
 if not layers.has(key): layers[key]=DUEL.surface(m.node,true,kind)
 var n=layers[key]
 n.show()
 n.position=p-origin
 n.rotation.y=yaw
 n.scale=Vector3(w,1.,l)
 n.material_override.set_shader_parameter("phase",t)
 n.material_override.set_shader_parameter("variant",variant)
 return n

func attach(node):
 if material==null:
  material=StandardMaterial3D.new()
  material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  material.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
  material.cull_mode=BaseMaterial3D.CULL_DISABLED
  material.vertex_color_use_as_albedo=true
  material.no_depth_test=false
 var layer=MeshInstance3D.new()
 mesh=ImmediateMesh.new()
 layer.mesh=mesh
 layer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 node.add_child(layer)

func point(p,c,alpha):
 mesh.surface_set_color(Color(c,clampf(alpha,0.,1.)))
 mesh.surface_add_vertex(p-origin)

func strip(a,b,w,v,col,alpha,end_alpha=-1.):
 if a.distance_squared_to(b)<.000001 or alpha<=0.: return
 if not drawing:
  mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,material)
  drawing=true
 var side=(b-a).cross(eye-a).normalized()
 var e=alpha if end_alpha<0. else end_alpha
 point(a-side*w,col,alpha)
 point(a+side*w,col,alpha)
 point(b+side*v,col,e)
 point(a-side*w,col,alpha)
 point(b+side*v,col,e)
 point(b-side*v,col,e)

func arc(center,r,start,span,w,col,alpha,steps):
 var last=center+Vector3(sin(start),0,cos(start))*r
 for j in range(1,steps+1):
  var a=start+span*j/steps
  var next=center+Vector3(sin(a),0,cos(a))*r
  strip(last,next,w,w,col,alpha)
  last=next

func sparks(center,t,scale,col,count):
 if t<0 or t>=1: return
 for i in count:
  var a=2.39996*i
  var dir=Vector3(cos(a),.25+.66*sin(i*1.52),sin(a))
  var tip=center+(dir*(.18+.92*t)*(.76+.24*cos(i*5.7))-UP*.54*t*t)*scale
  strip(tip-dir*.29*scale,tip,.019*scale,.001,col,1.-t,0.)

func reticle(center,t,red):
 var color=EMBER if red else GOLD
 var radius=1.16-.59*smoothstep(0.,1.,t)
 var phase=1.57*(1.-t)*(1.-t)
 for i in 4:
  var a=i*PI/2+phase
  var dir=Vector3(sin(a),0,cos(a))
  arc(center,radius,a+.12,PI/2-.24,.024,color,.84,7)
  strip(center+dir*(radius+.27),center+dir*(radius-.18),.055,.008,HOT,.96)
 arc(center,radius+.14,0.,TAU*t,.018,HOT,.78,32)
 if t>.68:
  strip(center+UP*2.98,center+UP*2.46,.026,.014,color,(t-.68)*3.)
  for s in [-1,1]: strip(center+UP*2.68+Vector3.RIGHT*.23*s,center+UP*2.44,.038,.008,color,.92)

# Camera-facing soft glow, with a radial gradient to the rim.
func glow916(center,radius,color,alpha):
 if alpha<=0. or radius<=0.: return
 var view=(eye-center).normalized()
 var x=view.cross(UP).normalized()*radius
 if x.length_squared()<.000001: x=Vector3.RIGHT*radius
 var y=view.cross(x)
 if not drawing:
  mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,material)
  drawing=true
 var last=center+x
 for i in range(1,13):
  var a=TAU*i/12.
  var edge=center+x*cos(a)+y*sin(a)
  point(center,color,alpha)
  point(last,color,0.)
  point(edge,color,0.)
  last=edge

func dust916(base,t,scale):
 for i in 11:
  var a=2.4*i
  var p=base+Vector3(sin(a),0,cos(a))*scale*(.47+.76*t)*(.88+.16*sin(3.*i))
  p+=UP*(.10+t*(.18+.11*cos(i)))
  glow916(p,scale*(.21+.23*t),Color("df8348"),.27*(1.-t))

func render(g,m,u,action,elapsed,shot,salvo):
 for n in layers.values(): n.hide()
 mesh.clear_surfaces()
 drawing=false
 origin=m.node.global_position
 eye=g.camera.global_position
 var dir=Vector3(sin(u.yaw),0,cos(u.yaw))
 var right=Vector3(dir.z,0,-dir.x)
 if u.has("hit971"):
  var contact=u.hit971
  var progress=(g.match_time-contact[0])/.21
  if progress>=0. and progress<1. and g.fx_point978(contact[1]):
   var point971=contact[1]+UP*.95
   var size971=1.04 if contact[2]==3 else .64
   var pop=show971(m,"contact",4,point971,0.,size971,size971,progress,float(contact[2]))
   pop.basis=g.camera.global_basis*Basis(Vector3.RIGHT,PI*.5)*Basis.from_scale(Vector3(size971,1.,size971))
   sparks(point971,progress,size971,MINT if contact[2]==2 else GOLD,9)
 var tip=m.muzzle912.global_position
 var fan=g.match_time-u.get("fanned912",-10.)<.14
 if shot<.13 and shot>=0.:
  var t=shot/.13
  var color=MINT if fan else GOLD
  var axis=(-m.muzzle912.global_basis.y).normalized()
  var aimed=u.get("double_time920",-200.)==u.get("shot912",-9.)
  var size=1.45 if salvo<.13 else (1.24 if aimed else (.77 if fan else 1.))
  var flash=show971(m,"powder",0,tip+axis*.53*size,u.yaw,.60*size,.71*size,t,2. if fan else 0.)
  var normal=axis.cross(eye-tip).normalized()
  if normal.length_squared()>.01:
   flash.basis=Basis(normal*.60*size,axis.cross(normal),axis*.71*size)
  sparks(tip,t,.55*size,color,7)
  glow916(tip+axis*.19,.82*size,color,.68*(1.-t))
  glow916(tip+axis*.23,.36*size,HOT,.97*(1.-t))
  for i in 7:
   var a=i*2.4+u.shot912*13.
   var side=right*cos(a)+UP*sin(a)
   var start=tip+axis*.09+side*.045
   var reach=(.37+.18*cos(i*3.4))*size
   strip(start,start+(axis+side*.71)*reach*(1.+t),.049*size,.001,color,.81*(1.-t),0.)
  if fan:
   arc(origin+UP*.14,.56+.4*t,u.yaw-1.2,2.4,.028,MINT,1.-t,14)
 elif shot>=.13 and shot<.38:
  var drift=(shot-.13)/.25
  for j in 3:
   glow916(tip+UP*(.11+.45*drift)+dir*(.06+j*.12)+right*sin(drift*5+j)*.08,.16+.23*drift,Color("c8abb1"),.19*(1.-drift))
 if u.get("fan_end",0.)>g.match_time:
  show971(m,"fan",2,origin+UP*.12,u.yaw,.91,.91,u.get("ammo",6)/6.,2.)
 var reload_time=1.5-(u.get("reload_end",0.)-g.match_time)
 if reload_time>.34 and reload_time<1.16 and action<0:
  var t=(reload_time-.34)/.82
  var hub=m.drum913.global_position
  show971(m,"load",2,origin+UP*.115,u.yaw,.84,.84,t)
  for j in 6:
   var a=TAU*j/6.
   var d=right*cos(a)+dir*sin(a)
   var casing=hub+(right*.45+d*.41)*t+UP*(.67*t-2.32*t*t)
   strip(casing,casing+.085*(d*cos(t*14)+UP*sin(t*14)),.016,.013,GOLD,1.-t*.55)
  if t>.75: sparks(hub,(t-.75)*4.,.31,HOT,5)
 if action==2:
  var t=clampf(elapsed/.46,0.,1.)
  var delta=u.to912-u.from912
  show971(m,"wake",1,u.from912+delta*.5+UP*.13,atan2(delta.x,delta.z),1.12,maxf(.1,delta.length()*.5),smoothstep(0.,1.,t))
  for s in [-1.,1.]:
   for i in 2:
    var last=origin
    for j in 11:
     var f=1.-j*.1
     var k=maxf(0.,t-j*.034)
     var p=u.from912.lerp(u.to912,smoothstep(0.,1.,k))
     p+=right*s*(.37+.08*i+.13*sin(k*PI))+UP*(.12+i*.15+.68*sin(k*PI))
     if j>0: strip(last,p,.047*f,.04*f,GOLD if i!=1 else HOT,f*.52)
     last=p
  dust916(origin,t*.7,.93)
  sparks(u.from912+UP*.22,t,1.1,GOLD,14)
 if u.get("land913",-5.)>g.match_time-.29:
  var t=(g.match_time-u.land913)/.29
  arc(u.to912+UP*.12,.35+t*.92,0.,TAU,.027,GOLD,1.-t,32)
  dust916(u.to912,t,1.45)
  sparks(u.to912+UP*.21,t,.9,GOLD,12)
 if action==3 and not u.firing914:
  var reach=g.RANGES[1][3]
  var t=clampf(elapsed/u.wind916,0.,1.)
  var base=origin+UP*.13
  var yaw=u.yaw
  show971(m,"drum",2,base,yaw,1.51,1.51,t)
  if elapsed>u.wind916-.27:
   var draw=(elapsed-u.wind916+.27)/.27
   dust916(origin,draw,1.31)
   glow916(tip,.44,GOLD,.78*sin(PI*draw))
   for j in 3:
    arc(origin+UP*(.18+j*.08),.96+.53*draw+j*.09,yaw+draw*3.+j*2.,1.37,.029,GOLD,1.-draw,14)
  for side in [-1,1]:
   var edge=dir.rotated(UP,side*PI/4)
   strip(base,base+edge*reach,.014,.034,EMBER,.4,.7)
   arc(base,reach,yaw+side*PI/4,-side*t*PI/4,.035,HOT,.8,28)
   arc(base,1.48-t*.6,yaw+side*PI*t,PI*.84,.04,GOLD,.73,26)
  arc(base,reach,yaw-PI/4,PI/2,.028,EMBER,.64,48)
  var marks=[]
  for id in u.locks912:
   if not g.units.has(id): continue
   var v=g.units[id]
   var delta=v.pos-u.pos
   if v.dead or not g.sees972(u,v) or not g.local_sees972(v) or delta.length()>reach or delta.normalized().dot(dir)<.7071067: continue
   marks.append(v)
  marks.sort_custom(func(a,b):return a.hp<b.hp if a.hp!=b.hp else a.id<b.id)
  for v in marks:
   var aim=v.pos+UP
   reticle(v.pos+UP*.15,t,false)
   var age=elapsed-.13*(1+marks.find(v))
   if age>=0. and age<.20:
    glow916(v.pos+UP*2.48,.52,HOT,1.-age/.2)
    arc(v.pos+UP*.18,1.35-age*3.,0.,TAU,.048,GOLD,1.-age/.2,22)
   if t>.94: strip(tip,aim,.011,.018,GOLD,.25+.48*t)
  for i in (8 if t>.9 else 0):
   var a=i*PI/4+t*4.
   var offset=right*cos(a)+UP*sin(a)
   strip(tip+offset*(1.-t)*.8,tip,.018,.032,GOLD,.13,.73*t)
 if salvo>=0. and salvo<.34:
  if m.get("flash914",-1.)!=u.salvo912:
   m.flash914=u.salvo912
   m.ray914=tip
  for index in u.volley914.size():
   var row=u.volley914[index]
   var age=g.match_time-row[0]
   if age<0 or age>=.34 or not g.fx_point978(row[1]): continue
   var t=age/.34
   var end=row[1]
   var hit=end+UP
   var finish=row[2]
   var color=EMBER if finish else GOLD
   if age<.094 and row[0]==u.salvo912:
    var fade=1.-age/.094
    strip(m.ray914,hit,.14*fade,.08*fade,color,.71*fade)
    strip(m.ray914,hit,.04,.027,HOT,fade)
   var last=u.volley914.size()==6 and row[0]==u.salvo912
   var radius=1.77 if last else 1.03
   var blast=show971(m,index,4,hit,0.,radius,radius,t)
   blast.basis=g.camera.global_basis*Basis(Vector3.RIGHT,PI*.5)*Basis(Vector3.UP,index*.79)*Basis.from_scale(Vector3(radius,1.,radius))
   glow916(hit,1.22 if last else .63,color,.58*(1.-t))
   glow916(hit,.57,HOT,.99*(1.-t))
   if last:
    dust916(end,t,1.84)
    for j in 6:
     var a=j*TAU/6.
     var ray=right*cos(a)+UP*sin(a)
     strip(hit+ray*t*.6,hit+ray*(1.2+t*.8),.074,.002,HOT,1.-t,0.)
   sparks(hit,t,2.12 if last else 1.64,color,16)
   if finish:
    strip(hit+UP*3.,end,.04,.18,EMBER,1.-t)
    for s in [-1,1]:
     strip(hit-right*s*.67+UP,hit+right*s*.67-UP,.052,.02,HOT,1.-t)
 if drawing: mesh.surface_end()

static func draw913(g,m,u,action,elapsed,shot,salvo):
 if not m.has("fx913"):
  m.fx913=load("res://scripts/kane_fx913.gd").new()
  m.fx913.attach(m.node)
 m.fx913.render(g,m,u,action,elapsed,shot,salvo)
