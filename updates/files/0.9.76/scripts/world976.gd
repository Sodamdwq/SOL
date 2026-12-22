extends RefCounted
const V=preload("res://scripts/visual.gd")
const STONE=Color("35434c")
const PALE=Color("9aa7ab")
const GOLD=Color("b89b5a")
const DARK=Color("202a35")
static var prototypes={}
static func crystal976(p,pos,size,c):
 return V.profile(p,pos,[[0,0.005,0.005],[size*.30,size*.29,size*.29],[size*.70,size*.23,size*.23],[size,0.005,0.005]],c,6,.9)
static func plinth(p,r,c):
 V.cylinder(p,Vector3(0,.10,0),r*.96,r,.20,DARK,0,10)
 V.cylinder(p,Vector3(0,.24,0),r*.82,r*.96,.12,PALE,0,10)
 V.cylinder(p,Vector3(0,.36,0),r*.78,r*.82,.12,GOLD,0,10)
 V.cylinder(p,Vector3(0,.47,0),r*.68,r*.78,.10,STONE,0,10)
 V.ring(p,Vector3(0,.48,0),r*.58,c,.037)
static func model(m,u,c):
 var b=m.body
 for n in b.get_children():
  if n is Node3D: n.hide()
  else: n.queue_free()
 for n in m.node.get_children():
  if n!=b and n!=m.bar_pivot and n is Node3D and n is not Label3D: n.hide()
 b.show()
 if u.kind in ["tower","core"]:
  var base=V.pivot(b,Vector3.ZERO)
  if u.get("inhibitor",false):
   plinth(base,1.32,c)
   for i in 5:
    var dir=Vector3(cos(TAU*i/5),0,sin(TAU*i/5))
    V.segment(base,dir*.94+Vector3.UP*.48,dir*.56+Vector3.UP*1.28,.20,.09,PALE,0,5)
    V.segment(base,dir*.56+Vector3.UP*1.28,dir*.77+Vector3.UP*1.50,.12,.01,GOLD,0,5)
   crystal976(base,Vector3(0,.65,0),1.18,c)
   m.bar_pivot.position.y=2.05
  elif u.kind=="core":
   plinth(base,2.15,c)
   V.cylinder(base,Vector3(0,.64,0),1.45,1.60,.24,STONE,0,10)
   var gem=crystal976(base,Vector3(0,.78,0),2.70,c.lightened(.22))
   m.crystal976=gem
   for i in 6:
    var a=TAU*i/6
    var dir=Vector3(cos(a),0,sin(a))
    V.segment(base,dir*1.63+Vector3.UP*.5,dir*1.57+Vector3.UP*1.38,.27,.21,STONE,0,5)
    V.segment(base,dir*1.57+Vector3.UP*1.38,dir*.93+Vector3.UP*2.65,.21,.07,PALE,0,5)
    V.segment(base,dir*.93+Vector3.UP*2.65,dir*.75+Vector3.UP*2.97,.08,.009,GOLD,0,5)
    crystal976(base,dir*1.35+Vector3.UP*1.5,.48,c)
   V.ring(base,Vector3(0,1.03,0),1.23,c,.055)
   m.bar_pivot.position.y=3.78
  else:
   plinth(base,1.36,c)
   V.profile(base,Vector3.ZERO,[[.45,.86,.86],[.73,.72,.72],[1.1,.52,.52],[1.96,.48,.48],[2.16,.72,.72]],STONE,8)
   for i in 4:
    var d=Vector3(cos(PI*.25+i*PI*.5),0,sin(PI*.25+i*PI*.5))
    V.segment(base,d*.72+Vector3.UP*.52,d*.48+Vector3.UP*1.08,.15,.12,PALE,0,5)
    V.segment(base,d*.48+Vector3.UP*1.08,d*.59+Vector3.UP*2.12,.12,.16,PALE,0,5)
    V.segment(base,d*.51+Vector3.UP*1.0,d*.55+Vector3.UP*1.89,.045,.045,c,.6,4)
    V.segment(base,d*.77+Vector3.UP*2.0,d*.89+Vector3.UP*2.37,.13,.035,GOLD,0,5)
   V.cylinder(base,Vector3(0,2.14,0),.86,.65,.28,PALE,0,8)
   V.cylinder(base,Vector3(0,2.32,0),.70,.85,.09,GOLD,0,8)
   var top=V.pivot(b,Vector3(0,2.57,0))
   m.head976=top
   V.cylinder(top,Vector3(0,-.11,0),.56,.63,.2,DARK,0,8)
   var weapon=V.pivot(top,Vector3(0,.05,0))
   m.weapon976=weapon
   V.ball(weapon,Vector3.ZERO,Vector3(.75,.72,.75),c.lightened(.28),.85)
   V.cylinder(weapon,Vector3(0,0,.40),.22,.36,.70,GOLD,0,6).rotation.x=PI*.5
   V.cylinder(weapon,Vector3(0,0,.68),.18,.18,.10,DARK,0,8).rotation.x=PI*.5
   V.ball(weapon,Vector3(0,0,.75),Vector3(.24,.24,.25),c.lightened(.4),1.1)
   var beam=V.cylinder(weapon,Vector3.ZERO,.017,.017,1.,Color(c.r,c.g,c.b,.62),.90,6)
   beam.rotation.x=PI*.5; beam.hide(); m.beam976=beam
   m.bar_pivot.position.y=3.35
  return
 var key=str(u.team)+u.kind
 if prototypes.has(key) and is_instance_valid(prototypes[key]):
  b.add_child(prototypes[key].duplicate());return
 var root=V.pivot(b,Vector3.ZERO)
 prototypes[key]=root
 var cloth=c.darkened(.22)
 if u.kind=="siege":
  V.profile(root,Vector3.ZERO,[[.19,.42,.60],[.35,.47,.57],[.63,.31,.44],[.70,.29,.42]],DARK,8)
  for x in [-.44,.44]:
   for z in [-.32,.32]:
    var wheel=V.cylinder(root,Vector3(x,.28,z),.24,.24,.17,STONE,0,10)
    wheel.rotation.z=PI*.5
    V.cylinder(root,Vector3(x*1.15,.28,z),.11,.11,.08,GOLD,0,8).rotation.z=PI*.5
   V.box(root,Vector3(x,.55,0),Vector3(.10,.24,.68),cloth)
  V.cylinder(root,Vector3(0,.75,0),.27,.35,.20,PALE,0,8)
  V.cylinder(root,Vector3(0,.85,.25),.13,.23,.64,GOLD,0,8).rotation.x=PI*.5
  V.ball(root,Vector3(0,.85,.58),Vector3(.25,.25,.25),c,.9)
 else:
  V.profile(root,Vector3.ZERO,[[.13,.20,.16],[.42,.25,.20],[.69,.23,.16],[.80,.15,.14]],cloth,8)
  for x in [-.14,.14]:
   V.box(root,Vector3(x,.13,.05),Vector3(.16,.24,.27),DARK)
   V.ball(root,Vector3(x*1.65,.66,0),Vector3(.29,.22,.25),PALE)
  V.profile(root,Vector3(0,.73,0),[[0,.21,.21],[.22,.25,.23],[.42,.12,.13],[.45,.01,.01]],DARK,8)
  V.box(root,Vector3(0,.91,.215),Vector3(.23,.07,.04),c.lightened(.3),.8)
  V.cylinder(root,Vector3(0,.69,0),.24,.23,.07,GOLD,0,8)
  if u.kind=="melee":
   V.profile(root,Vector3(-.28,.53,.18),[[-.29,.03,.07],[-.12,.23,.07],[.19,.26,.07],[.31,.12,.06]],PALE,6)
   V.box(root,Vector3(-.28,.56,.25),Vector3(.11,.30,.035),c,.2)
   V.sword(root,Vector3(.31,.45,.12),.65,.12,PALE)
  else:
   V.segment(root,Vector3(.28,.20,.07),Vector3(.28,1.10,.07),.035,.04,GOLD,0,6)
   crystal976(root,Vector3(.28,1.02,.07),.37,c)

static func portal(p,c):
 plinth(p,1.55,c)
 for x in [-1.15,1.15]:
  V.segment(p,Vector3(x,.35,0),Vector3(x,1.50,0),.30,.20,STONE,0,6)
  V.segment(p,Vector3(x,1.50,0),Vector3(x*.65,2.52,0),.20,.12,PALE,0,6)
  V.segment(p,Vector3(x*.65,2.52,0),Vector3(0,2.86,0),.12,.19,GOLD,0,6)
  crystal976(p,Vector3(x,.95,0),.55,c)
 var rotor=V.pivot(p,Vector3(0,1.85,0))
 V.ring(rotor,Vector3.ZERO,1.02,GOLD,.09).rotation.x=PI*.5
 V.ring(rotor,Vector3.ZERO,.87,c,.05).rotation.x=PI*.5
 V.ball(rotor,Vector3.ZERO,Vector3(1.6,1.6,.07),Color(c.r,c.g,c.b,.32),1.1)
 var gem=V.pivot(p,Vector3(0,1.85,0))
 crystal976(gem,Vector3(0,-.50,0),.96,c.lightened(.3))
 return [rotor,gem]
