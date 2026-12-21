extends RefCounted
const V=preload("res://scripts/visual.gd")
const C=[Color("ff4817"),Color("177cff"),Color("62ecff"),Color("bc74ff")]
const Y=Vector3.UP
static func polar(a,r,h=0.):return Vector3(cos(a)*r,h,sin(a)*r)
static func make(world,k,p,d):
 var n=V.pivot(world,p+Y*.13)
 n.rotation.y=atan2(d.x,d.z)
 var c=C[k%4] if k<8 else Color({8:"ff7312",9:"30baff",10:"ff3211",11:"ffaf8b",12:"ff53a8",14:"197cd7",15:"a9ffff",18:"55cfff"}.get(k,"ffffff"))
 var life=[.563,1.054,4.,6.,1.16,1.,1.06][k] if k<7 else (.94 if k==15 else .48)
 var pieces=[]
 if k in [0,1]:
  var r=.49 if k==0 else .74
  V.ball(n,Vector3.ZERO,Vector3.ONE*r*1.12,Color("ffe57c") if k==0 else Color("66ecff"),1.)
  V.ball(n,Vector3.ZERO,Vector3.ONE*r*1.85,Color(c,.59),.52)
  for i in 8:
   var a=i*TAU/8.
   var q=Vector3(sin(a),cos(a),0)
   if k==0: V.segment(n,q*.26,q*(.45+.18*(i%2))-Vector3.BACK*(.96+.24*(i%3)),.156,.01,c,.9,6)
   else: V.ball(n,q*.52-Vector3.BACK*(i%3)*.31,Vector3.ONE*(.12+.055*(i%3)),Color("93f6ff"),.8)
  V.ring(n,Vector3.ZERO,r*.85,Color.WHITE,.019).rotation.x=PI*.36
 elif k==2:
  V.box(n,Vector3(0,0,3.75),Vector3(2.8,.032,7.5),Color("49bcff64"),.36)
  for x in [-1.38,1.38]: V.box(n,Vector3(x,0,3.75),Vector3(.038,.045,7.5),c,.55)
  for j in 18:
   var center=Vector3(sin(j*13.)*.98,.035,.25+j*.4)
   V.box(n,center,Vector3(.046,.022,.77),Color("c2ffffbd"),.5).rotation.y=sin(j*2.3)*1.4
   if j%2==0: V.cylinder(n,Vector3(1.24*(-1 if j%4 else 1),.12,center.z),0,.15,.37,c,.48,5)
 elif k==3:
  for j in 3:
   var b=V.pivot(n,polar(j*TAU/3.,.95))
   V.ball(b,Vector3.ZERO,Vector3.ONE*.23,C[j],1.)
   V.ring(b,Vector3.ZERO,.21,C[j],.024).rotation.x=1.1
   pieces.append(b)
 elif k==4:
  V.ring(n,Vector3.ZERO,2.4,c,.05)
  V.ring(n,Y*.03,1.88,Color("ffce53"),.032)
  for i in 6: V.segment(n,polar(i*PI/3.,2.2),polar((i+2)*PI/3.,2.2),.026,.026,c,.9)
  for j in 11:
   var h=5.5 if j==0 else 2.4+1.6*absf(sin(j*3.6))
   var q=V.pivot(n,polar(j*2.4,0. if not j else 1.45))
   V.cylinder(q,Y*h*.5,.03,.88,h,Color("ff6a16bc"),1.,7)
   V.cylinder(q,Y*h*.35,0,.48,h*.76,Color("ffdf62"),1.,6)
   q.scale.y=.002
   pieces.append(q)
 elif k==5:
  for i in 11:
   var strip=V.pivot(n,Vector3((i-5)*.32,0,0))
   V.ball(strip,Vector3(0,.69,-.25),Vector3(.58,1.6,1.15),Color("137ae7be"),.48)
   V.ball(strip,Vector3(0,1.42,.14),Vector3(.59,.82,1.1),Color("39cafed6"),.45)
   V.ball(strip,Vector3(0,1.66,.45),Vector3(.51,.36,.68),Color("ccffff"),.72)
   V.ball(strip,Vector3(.09,2.02,.51),Vector3.ONE*.13,c,.65)
   pieces.append(strip)
 elif k==6:
  for j in 17:
   var q=V.pivot(n,Vector3(sin(j*4.)*.91,0,.25+j*.5))
   V.cylinder(q,Y*.97,.01,.57,2.15,Color("5adeffdc"),.58,5)
   V.cylinder(q,Y*.69,.04,.32,1.65,Color("ecffff"),.8,4)
   q.rotation.z=sin(j*4.)*.42
   q.rotation.x=.29
   q.scale.y=.001
   pieces.append(q)
 else:
  var radius=2.5 if k in [9,10] else 1.
  V.ring(n,Vector3.ZERO,radius,c,.055)
  for i in 9:
   var a=i*TAU/9.
   var q=V.pivot(n,polar(a,radius*.65))
   if k in [15,18]:
    V.cylinder(q,Y*.73,0,.32,1.9,c,.63,5)
   elif k==11: V.ball(q,Y*.9,Vector3.ONE*.57,Color("ffe0d483"),.45)
   elif k==14: V.ring(q,Y*.44,.19,c,.025)
   else: V.segment(q,Vector3.ZERO,polar(a,.44,.8+.7*cos(i*3.)),.16,.01,c,.9)
   pieces.append(q)
 return {"node":n,"p":p,"d":d,"k":k,"age":0.,"life":life,"pieces":pieces}

static func draw(f,dt,units):
 f.age+=dt
 if f.age>=f.life:return true
 var t=f.age/f.life
 var n=f.node
 match f.k:
  0,1:
   n.position=f.p+Y+f.d*f.age*(16. if f.k==0 else 9.5)
   n.rotate_object_local(Vector3.BACK,dt*9.)
  2: n.scale.x=1.-.99*smoothstep(.91,1.,t)
  3:
   var u=units.get(f.id,{})
   if u.is_empty() or u.dead or (f.age>.23 and u.get("burst961",0.)<=0.): return true
   n.position=u.pos+Y
   n.rotation.y+=dt*3.6
   for i in 3: f.pieces[i].position.y=.33*sin(i*2.1+f.age*5.)
  4:
   n.rotation.y+=dt*1.5
   for q in f.pieces: q.scale.y=maxf(.002,sin(PI*clampf((f.age-.6)/.56,0.,1.)))
  5:
   n.position=f.p+Y*.1+f.d*11.*f.age
   for i in 11: f.pieces[i].scale.y=.87+.2*sin(i*1.3+t*12.)
  6:
   for q in f.pieces:
    var h=f.age-q.position.z/19.
    q.scale.y=.001+smoothstep(0.,.09,h)*(1.-smoothstep(.26,.6,h))
  _:
   n.scale=Vector3.ONE*(.15+.85*smoothstep(0.,.42,t))*(1.-.96*smoothstep(.72,1.,t))
   if f.k==11:n.position.y=t*1.5
 return false

static func marks(g,cache):
 for id in cache.keys():
  var v=g.units.get(id,{})
  if v.is_empty() or v.dead or v.get("until961",0.)<=g.match_time or v.get("elem961",-1)!=cache[id].get_meta("element"):
   cache[id].queue_free()
   cache.erase(id)
 for id in g.units:
  var u=g.units[id]
  if u.dead or u.get("until961",0.)<=g.match_time:continue
  var k=u.elem961
  if not cache.has(id):
   var n=V.pivot(g.world,u.pos)
   n.set_meta("element",k)
   V.ring(n,Y*.17,.61,C[k],.026)
   for j in 3:
    var p=polar(TAU*j/3.,.61,.28)
    if k==1: V.ball(n,p,Vector3.ONE*.16,C[k],.85)
    else: V.cylinder(n,p,0,.11,.39,C[k],.94,4 if k==2 else 8)
   cache[id]=n
  cache[id].visible=g.models.has(id) and g.models[id].node.visible
  cache[id].position=u.pos
  cache[id].rotation.y=g.match_time*2.
