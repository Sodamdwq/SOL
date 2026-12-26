extends RefCounted
const M=preload("res://scripts/motion930.gd")
# All targets live in the facing frame. Pin a grip, solve its two rigid segments, then orient the weapon.
static func arm(m,right:bool,goal:Vector3,pole:Vector3,orientation:Basis,blend:float):
 var r=m.rig921
 var a=r.ArmR if right else r.ArmL
 var b=r.ForeR if right else r.ForeL
 var hand=r.WristR if right else r.WristL
 var item=r.ToolR if right else r.Shield
 var field=m.body.global_transform
 var local=field.affine_inverse()*a.global_transform
 var from=local.origin
 var key="blade997" if right else "guard997"
 # Choreography uses positive distances on the sword side. The knight looks along +Z.
 goal.x=-goal.x
 pole.x=-pole.x
 orientation=Basis.FLIP_X*orientation*Basis.FLIP_X
 var change=m.get(key,Transform3D(orientation,goal))
 var dst=change.origin.lerp(goal,blend)
 var turn=change.basis.get_rotation_quaternion().slerp(orientation.get_rotation_quaternion(),blend)
 m[key]=Transform3D(Basis(turn),dst)
 var target=dst-from
 var direction=target.normalized()
 var top=b.position.length()
 var lower=hand.position.length()
 var length=clampf(target.length(),.125,top+lower-.001)
 var forward=(top*top-lower*lower+length*length)/(2.*length)
 var outward=pole.slide(direction).normalized()
 var elbow=direction*forward+outward*sqrt(maxf(.0,top*top-forward*forward))
 var up=Quaternion(b.position.normalized(),elbow.normalized())
 var down=Quaternion(hand.position.normalized(),(direction*length-elbow).normalized())
 a.global_basis=field.basis*Basis(up)
 b.quaternion=up.inverse()*down
 hand.quaternion=Quaternion.IDENTITY
 item.global_basis=field.basis*Basis(turn)

static func feet(m,brace,lunge,reach,walk):
 for i in 2:
  var sign_x=-1. if i==0 else 1.
  var p=fposmod(m.step930+i*.5,1.)
  var x=clampf((p-.35)/.65,0.,1.)
  var toe=.69*pow(sin(PI*x),2.)*(1.+.66*cos(PI*x))-.105*pow(sin(PI*x),2.)*x
  var step=M.foot(m,i,true)
  step.x=-step.x
  var stride=sign_x*.275+(.92*lunge if i==1 else -.08*lunge)
  var set_at=Vector3(sign_x*(.291+.043*brace),.169,stride)
  var target=set_at.lerp(step,walk)
  var yaw=sign_x*(.145-.095*walk)-(.19 if i==0 else .075)*(1.-walk)
  if reach>.001:
   var phase=m.rush930+i*PI
   target=target.lerp(Vector3(sign_x*.18,.169+.28*maxf(0.,sin(phase)),.40*cos(phase)),reach)
  M.solve(m,i,target,Basis.from_euler(Vector3(toe*walk,yaw,0.)),1.,true)

static func pose(m,u,t,dt,slot,active,load,age,aa,swinging,prep,elapsed,shield_hit,reverse,guarding,charged,crash,nova):
 var r=m.rig921
 var walk=m.blend930
 var swing=m.swing930
 var breath=sin(t*2.26+u.id)
 var sway=sin(t*1.14+.7*u.id)
 var mix=1.-exp(-dt*37.)
 var brace=0.
 var rush=0.
 var drive=0.
 var lunge=0.
 var hip=.15-.19*swing
 var twist=.19-.12*swing
 var pitch=.095+.22*walk+.017*breath
 var side=.046*m.weight930
 var lift=.015*breath-.118-.031*walk+.053*walk*cos(2.*TAU*m.step930+.82)
 var sh=Vector3(-.355+.092*walk,1.23+.021*breath+.073*walk+.058*swing,.474+.083*walk-.066*swing)
 var guard=Vector3(-.09,-.35+.19*walk,.052)
 var grip=Vector3(.506+.026*sway,1.157+.024*breath+.064*walk-.075*swing,.182-.44*walk+.205*swing)
 var yaw=1.03+1.72*walk-.14*swing
 var elevation=-.72+.39*walk+.037*breath+.1*swing
 var roll=.23+.08*swing
 var banner=0.
 var jab=0.
 var block=0.
 var recoil=0.
 
 var reach=0.
 var recovering=slot>=0 and slot<4 and age<[.56,.41,.49,.54][slot]
 var rest=not active and not aa and not recovering
 if rest and m.get("showcase932",false):
  sh+=Vector3(-.104,-.05,-.116)
  hip=.06
  twist=.07
  lift+=.051
  grip.y+=.07
 if rest and (guarding or charged):
  block=.84 if guarding else .35
 if active or (not swinging and recovering):
  match slot:
   0:
    # Q: drive the first edge across the arc, re-chamber, then thrust down the cast line.
    var coil=smoothstep(0.,.38,load) if active else 1.-smoothstep(.035,.147,age)
    var cut=smoothstep(.40,1.10,load) if active else 1.
    var pull=0. if active else smoothstep(.025,.107,age)*(1.-smoothstep(.115,.20,age))
    jab=0. if active else smoothstep(.112,.216,age)*(1.-smoothstep(.296,.56,age))
    var set_up=smoothstep(0.,.32,load) if active else 1.-smoothstep(.28,.54,age)
    hip+=(.22-.52*cut)*coil-.55*jab
    twist+=(.57-1.35*cut)*coil-.71*jab+.25*pull
    drive=.16*cut*coil-.063*pull+.30*jab
    pitch+=.175*cut*coil+.34*jab
    brace=.58*coil+.51*pull+1.02*jab
    sh=sh.lerp(Vector3(-.686,1.18,.088),set_up)
    guard=guard.lerp(Vector3(.08,-.94,-.21),set_up)
    var path=Vector3(.79-.86*cut,1.46-.235*cut,.29+.49*cut+.17*sin(PI*cut))
    grip=grip.lerp(Vector3(.47,1.28,-.19),set_up).lerp(path,coil).lerp(Vector3(.51,1.25,-.12),pull).lerp(Vector3(.065,1.193,1.205),jab)
    yaw=lerpf(yaw,-.08+(1.65-2.67*cut)*coil,set_up)
    elevation=lerpf(elevation,(.232-.38*cut)*coil+.075*pull,set_up)
    roll+=1.22*set_up
    lunge=.084*coil*cut+.324*jab
   1:
    block=smoothstep(0.,.72,load) if active else lerpf(1.,.84,smoothstep(.15,.41,age)) if guarding else 1.-smoothstep(.14,.41,age)
    if not active:recoil=.097*exp(-11.*age)*sin(age*32.)
   2:
    rush=smoothstep(.0,1.,load) if active else (1.-smoothstep(.32,.49,age))*(1.-smoothstep(0.,.14,crash) if crash<=age+.001 else 1.)
    var launch=0. if active else rush
    twist+=.18*rush
    pitch+=.525*rush
    drive=-.106*rush+.294*launch
    brace=.86*rush
    sh=sh.lerp(Vector3(-.126,1.31,1.05),rush)
    guard=guard.lerp(Vector3(-.206,-.09,.04),rush)
    grip=grip.lerp(Vector3(.55,1.17,-.414),rush)
    yaw=lerpf(yaw,2.81,rush)
    elevation=lerpf(elevation,-.29,rush)
    reach=launch
   3:
    var take=smoothstep(0.,.31,load) if active else 1.-smoothstep(.20,.51,age)
    banner=smoothstep(.18,.86,load) if active else 1.-smoothstep(.14,.49,age)
    var dip=take*(1.-banner)
    var stomp=0. if active else sin(PI*clampf(age/.33,0.,1.))
    drive=-.066*take+.13*stomp
    lift+=.098*banner
    brace=.62*dip+.56*stomp
    pitch+=.12*dip-.21*banner
    twist-=.47*banner
    hip-=.16*banner
    sh=sh.lerp(Vector3(-.645,1.182,.32),take)
    guard=guard.lerp(Vector3(.012,-.69,-.22),take)
    grip=grip.lerp(Vector3(.78,1.38,.33),take).lerp(Vector3(.425,2.67,.103),banner)
    yaw=lerpf(yaw,1.27,take)
    elevation=lerpf(elevation,1.494,banner)
    roll+=.34*banner
 elif aa:
  var wind=smoothstep(.0,.52,prep) if swinging else 1.-smoothstep(.08,.31,elapsed)
  var cut=smoothstep(.51,.98,prep) if swinging else 1.-smoothstep(.068,.316,elapsed)
  var exit=0. if swinging else sin(PI*clampf(elapsed/.287,0.,1.))
  var s=-1. if reverse else 1.
  brace=.37*wind+.29*cut
  drive=-.067*wind+.236*cut-.043*exit
  pitch+=.214*cut
  lunge=.12*cut
  if shield_hit:
   twist+=-.48*wind+1.06*cut
   hip+=-.27*wind+.53*cut
   sh=sh.lerp(Vector3(-.57,1.18,.25),wind).lerp(Vector3(-.02,1.35,1.13),cut)
   guard=guard.lerp(Vector3(-.09,.115,-.076),cut)
   grip.z-=.42*wind
   yaw+=1.29*wind
  else:
   var arc=s*(.76*wind-1.31*cut-.23*exit)
   hip+=arc*.46
   twist+=arc*.73
   grip=grip.lerp(Vector3(.43+.329*s,1.54+.114*s,.516-.22*s),wind).lerp(Vector3(.284-.246*s,1.244-.13*s,.78),cut)
   sh=sh.lerp(Vector3(-.653,1.15,.114),wind)
   guard.y-=.62*wind
   yaw=lerpf(yaw,s*1.63,wind)-s*(2.03*cut+.42*exit)
   elevation=lerpf(elevation,s*.56,wind)-s*.79*cut
   roll+=1.17*wind
 if crash<.27:
  var stop=sin(PI*clampf(crash/.27,0.,1.))
  recoil+=.141*stop
  brace+=.59*stop
  pitch-=.21*stop
  block=maxf(block,.81*stop)
 if nova<.34 and rest:
  var burst=sin(PI*clampf(nova/.34,0.,1.))
  sh.z+=.31*burst
  twist+=.48*burst
  brace+=.45*burst
  drive+=.12*burst
 if block>0.:
  brace+=1.39*block
  pitch+=.366*block
  hip+=.12*block
  twist+=.163*block
  sh=sh.lerp(Vector3(-.022,1.155,.79),block)
  guard=guard.lerp(Vector3(-.107,-.026,0),block)
  grip=grip.lerp(Vector3(.464,1.01,.365),block)
  yaw=lerpf(yaw,.396,block)
  elevation=lerpf(elevation,-.713,block)
 if not m.has("root925"):
  m.root925=r.Chest.get_parent()
  m.bind925=m.root925.position
 var core=m.root925
 var bias=Vector3(-side,lift-.19*brace,drive-recoil)
 core.position=core.position.lerp(m.bind925+bias,mix)
 core.rotation=core.rotation.lerp(Vector3(.025*walk,-hip,.032*m.weight930),mix)
 r.Chest.rotation=r.Chest.rotation.lerp(Vector3(.57*pitch,-.42*twist,.073*twist),mix)
 r.UpperSpine.rotation=r.UpperSpine.rotation.lerp(Vector3(.43*pitch,-.58*twist,.035*twist),mix)
 r.Head.rotation=r.Head.rotation.lerp(Vector3(-.76*pitch-.16*banner-.055,.78*(hip+twist),-.054*twist),mix)
 r.Mantle.rotation=r.Mantle.rotation.lerp(Vector3(-.45*pitch,0,-.1*twist),mix)
 m.body.position.y=0.
 m.body.rotation.x=0.
 m.body.rotation.z=0.
 if active or u.has("combo923"):m.body.rotation.y=u.yaw
 m.rush930=(age if not active else t-u.cast75.start-.24)*22.
 feet(m,brace,lunge,reach,walk)
 var d=Vector3(sin(yaw)*cos(elevation),sin(elevation),cos(yaw)*cos(elevation))
 if jab>0.:
  d=d.lerp((Vector3(0,1.20,2.45)-grip).normalized(),jab).normalized()
 var axis=Vector3(cos(yaw),0,-sin(yaw))
 var blade=Basis(axis,-d,axis.cross(-d)).orthonormalized()*Basis(Vector3.UP,roll)
 arm(m,true,grip,Vector3(.95,-.64,-.62),blade,mix)
 arm(m,false,sh-Vector3(0,0,recoil),Vector3(-.96,-.65,-.4),Basis.from_euler(guard),mix)
