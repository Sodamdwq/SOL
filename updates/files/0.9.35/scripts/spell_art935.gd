extends RefCounted
const A=preload("res://scripts/combat_art917.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const O=Vector3.ZERO
const W=Color("fffdeb")
const COLORS=["ffcb33","54ffaa","ff5921","ffb736","83faff","48bfff","bd70ff","84e7ff","469fff","a4faff","79c9ff","cbfcff"]
const LIFE=[.32,.80,1.12,1.1,.55,1.15,1.12,.28,.94,.48,.52,.47]
static func mesh(k):
 var key="summon"+str(k)
 if A.cache.has(key): return A.cache[key]
 var m=A.new()
 var c=Color(COLORS[k%20])
 var pale=c.lightened(.65)
 if k==22:
  m.rod(Z*.22,-Z*.18,.015,.20,W,8)
  m.rod(-Z*.18,-Z*1.18,.22,0.,c,8)
  for i in 5:
   var d=Vector3(cos(i*TAU/5),sin(i*TAU/5),0)
   m.rod(d*.11,d*.28-Z*(.5+i*.13),.08,0.,Color("ff962a"))
 elif k==26:
  for i in 5:
   m.hoop(-Z*i*.21,.145,pale if i%2 else c,.04,0.,TAU,i%2==0,8)
  m.rod(O,Z*.29,.2,.0,Color("ffbe56"))
 else:
  var n=6 if k in [3,7,9,10,11] else 10
  for i in n:
   var angle=TAU*i/n
   var d=X*cos(angle)+Z*sin(angle)
   var side=d.cross(Y)
   var h=.7+.34*(i%4)
   match k:
    0:
     var p=Y*.95
     m.rod(p,p+d*h+Y*(i%3-1)*.43,.15,.001,c)
     m.rod(p,p+d*h*.8+Y*(i%3-1)*.38,.089,0.,W)
     m.rod(p+d*.84,p+d*1.48+side*.11,.047,.0,pale)
    1:
     if i%2: continue
     var p=d*.73+Y*h
     m.rod(p-Y*.23,p+Y*.23,.066,.066,pale)
     m.rod(p-side*.22,p+side*.22,.064,.064,c)
     m.rod(d*.94,d*.79+Y*(h-.3),.035,0.,c)
    2:
     var p=d*.53+Y*.15
     m.rod(p,p+Y*h+side*.31,.155,0.,c)
     m.rod(p,p+Y*h*.62+side*.17,.098,0.,Color("ffda52"))
     m.rod(p+Y*h,p+Y*(h+.26),.05,0.,pale)
    3:
     var p=d*.87+Y*1.04
     m.path([p-Y*.69,p-side*.41-Y*.19,p-side*.41+Y*.38,p+Y*.66,p+side*.41+Y*.38,p+side*.41-Y*.19,p-Y*.69],.038,c)
     m.rod(p-Y*.38,p+Y*.27,.085,.006,W)
    4:
     m.hoop(d*.97+Y*h,.19,c,.036,angle,4.8,true,9)
     m.rod(d*.75+Y*.9,d*1.56+Y*h,.073,.0,W)
    5:
     if i%2: continue
     m.hoop(Y*h*.78,.57+.06*(i%3),c,.04,angle,1.17,false,9)
     m.rod(d*.69+Y*h*.78,d*.61+Y*(h+.6)+side*.32,.065,0.,pale)
    6:
     m.hoop(d*.69+Y*(.91+.28*sin(2*angle)),.24,c if i%2 else Color("ffb444"),.045,0.,TAU,i%2==0,8)
     m.rod(d*.83+Y*1.93,d*.83+Y*1.48,.088,0.,pale)
    7,9,10,11:
     var p=Y*(.81 if k in [7,10] else .16)
     m.rod(p,p+d*1.16,.057,.008,c)
     for signum in [-1,1]:
      m.rod(p+d*.59,p+d*.87+side*.26*signum,.04,.006,W)
     m.rod(p+d*.86,p+d*1.11+Y*h*.77,.088,0.,pale)
    8:
     var p=d*.73+Y*h
     m.rod(p-Y*.17,p,.0,.116,c)
     m.rod(p,p+Y*.26,.116,.0,pale)
     m.rod(d*.7,d*.73+Y*(h-.19),.04,.004,c)
  if k==0:
   m.rod(Y*.88,Y*2.85,.18,0.,W)
   m.rod(Y*.88,O,.15,0.,W)
  m.hoop(Y*.1,.96,c,.036,0.,TAU,false,24)
 return m.finish(key)

static func add(g,k,a,b,id):
 var n=MeshInstance3D.new()
 n.mesh=mesh(k)
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 g.world.add_child(n)
 n.position=a
 g.live935.append({"node":n,"id":id,"k":k,"a":a,"b":b,"time":0.,"life":LIFE[k%20] if k<20 else clampf(a.distance_to(b)/36.,.06,.16)})

static func spawn(g,k,a,b,id):
 if k==0: add(g,0,a,a,0)
 if k in [2,6]: add(g,20+k,a,b,id)
 add(g,k,b,b,0 if k in [0,7,11] else id)

static func step(g,dt):
 for i in range(g.live935.size()-1,-1,-1):
  var e=g.live935[i]
  var n=e.node
  e.time+=dt
  var t=e.time/e.life
  if t>=1.:
   n.queue_free()
   g.live935.remove_at(i)
   continue
  var k=e.k
  if e.id and g.models.has(e.id):
   var model=g.models[e.id].node
   n.visible=model.visible
   e.b=model.position
  if k>=20:
   n.position=e.a.lerp(e.b,t)+Y*(1.+.41*sin(PI*t))
   var d=e.b-e.a
   n.rotation.y=atan2(d.x,d.z)
   continue
  n.position=e.b
  n.rotation.y=t*(1. if k in [0,1,3,6] else 3.8)
  var size=(.48+.52*smoothstep(0.,.17,t))*(1.-smoothstep(.69,1.,t))
  if k in [0,4,7,9,11]: size=(.44+1.36*t)*(1.-smoothstep(.48,1.,t))
  if k in [1,8]: n.position.y+=t*.86
  if k==10: size*=.69
  n.scale=Vector3.ONE*maxf(.005,size)
 if not g.units.has(g.local_id): return
 for u in g.units.values():
  if u.kind!="hero" or not g.models.has(u.id): continue
  var m=g.models[u.id]
  if u.mark_timer>0 and g.models.has(u.marked) and (u.id==g.local_id or u.marked==g.local_id):
   if not m.has("ice935"):
    var marker=MeshInstance3D.new()
    marker.mesh=mesh(9)
    marker.scale=Vector3.ONE*.47
    marker.rotation.x=PI*.34
    g.world.add_child(marker)
    m.ice935=marker
   var target=g.models[u.marked].node
   m.ice935.visible=target.visible
   m.ice935.position=target.position+Y*(2.96+.09*sin(g.match_time*8))
   m.ice935.rotation.y=g.match_time*2.
  elif m.has("ice935"):
   m.ice935.queue_free()
   m.erase("ice935")
