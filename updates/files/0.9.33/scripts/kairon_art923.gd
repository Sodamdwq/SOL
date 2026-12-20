extends RefCounted

const CAPE=preload("res://scripts/cape932.gd")
const D=preload("res://scripts/data.gd")
const MOTION=preload("res://scripts/motion930.gd")
const V=preload("res://scripts/visual.gd")
const GOLD=Color("ffd06b")
const HOT=Color("fffae1")
const ICE=Color("68e9ff")
const AZURE=Color("326bff")
static var ward_mat:ShaderMaterial
static var slash_mesh={}

static func strip(parent,radius,width,height,angle,c):
 var key=[radius,width,height,angle,c]
 if not slash_mesh.has(key):
  var st=SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)
  for j in 48:
   for k in [0,1,3,0,3,2]:
    var t=(j+(k&1))/48.
    var a=angle*(t-.5)
    var edge=k>1
    var r=radius-(width*sin(t*PI) if edge else 0.)
    var tint=c
    tint.a=(.05 if edge else .94)*sin(t*PI)**.4
    st.set_color(tint)
    st.add_vertex(Vector3(sin(a)*r,height+(t-.5)*.32,cos(a)*r))
  var mat=StandardMaterial3D.new()
  mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  mat.vertex_color_use_as_albedo=true
  mat.cull_mode=BaseMaterial3D.CULL_DISABLED
  mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
  st.set_material(mat)
  slash_mesh[key]=st.commit()
 var n=MeshInstance3D.new()
 n.mesh=slash_mesh[key]
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(n)
 return n

static func ward(parent):
 if ward_mat==null:
  var shader=Shader.new()
  shader.code="""
shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never;
varying vec3 pt;
void vertex(){pt=VERTEX;}
void fragment(){
 float rim=pow(1.0-abs(dot(normalize(NORMAL),normalize(VIEW))),2.2);
 vec2 p=vec2(atan(pt.z,pt.x)*3.82,pt.y*3.7);
 vec2 s=vec2(1.,1.73205);
 vec2 a=mod(p,s)-s*.5;
 vec2 b=mod(p+s*.5,s)-s*.5;
 vec2 q=abs(dot(a,a)<dot(b,b)?a:b);
 float line=smoothstep(.448,.492,max(q.x,dot(q,vec2(.5,.866025))));
 float shine=pow(max(0.,cos(pt.y*3.-TIME*4.)),12.);
 ALBEDO=mix(vec3(.025,.19,1.),vec3(.29,.9,1.),rim+line*.32);
 ALPHA=clamp(.055+.69*rim+.2*line+.15*shine,0.,.91);
}"""
  ward_mat=ShaderMaterial.new()
  ward_mat.shader=shader
 var dome=V.ball(parent,Vector3.ZERO,Vector3(2.38,2.9,2.38),AZURE)
 dome.material_override=ward_mat
 for v in [-1.,1.]:
  var hoop=V.ring(parent,Vector3.ZERO,1.2,Color("75dfffab"),.012)
  hoop.rotation.z=v*.67

static func star(n,p,s):
 for angle in [0.,PI*.5]:
  var ray=V.box(n,p,Vector3(.036*s,.78*s,.035*s),HOT,2.)
  ray.rotation.z=angle
 var core=V.box(n,p,Vector3(.18,.18,.08)*s,GOLD,1.1)
 core.rotation.z=.7854

static func build(m):
 var a={}
 for key in ["cut","jab","sprint","guard","surge","spark","ready","raise","pulse","edge","nova","standardPulse"]:
  var fx=V.pivot(m.node,Vector3.ZERO)
  fx.hide()
  a[key]=fx
 a.guard.position.y=1.18
 ward(a.guard)
 strip(a.cut,D.K_SWEEP925,.94,.83,PI,AZURE)
 strip(a.cut,D.K_SWEEP925-.04,.29,.85,PI,GOLD)
 strip(a.cut,D.K_SWEEP925-.28,.11,.82,PI,ICE)
 strip(a.edge,2.14,.47,1.29,2.25,GOLD)
 strip(a.edge,1.96,.20,1.3,2.25,ICE)
 var jab=a.jab
 for s in [-1,1]:
  V.segment(jab,Vector3(s*.51,1.14,.7),Vector3(0,1.14,D.K_JAB925),.082,.006,ICE,1.45,6)
  V.segment(jab,Vector3(s*.29,1.1,.56),Vector3(0,1.14,D.K_JAB925-.04),.103,.004,GOLD,1.4,6)
 V.segment(jab,Vector3(0,1.14,.51),Vector3(0,1.14,D.K_JAB925),.15,.006,HOT,2.,8)
 star(jab,Vector3(0,1.14,D.K_JAB925-.15),1.)
 for j in 12:
  var t=j*TAU/12.
  var ray=Vector3(cos(t),sin(t),.21*cos(3*t))
  V.segment(a.spark,ray*.08,ray*(.56 if j%2 else .9),.069,.002,GOLD if j%2 else HOT,1.7,5)
 a.spark.top_level=true
 # The standard outlives the caster and must remain visible throughout its pulses.
 if not m.get("showcase932",false): a.surge.reparent(m.node.get_parent(),false)
 a.surge.top_level=true
 if not m.get("showcase932",false): m.node.tree_exiting.connect(a.surge.queue_free,CONNECT_ONE_SHOT)
 a.warning=V.pivot(m.node,Vector3.ZERO)
 a.warning.top_level=true
 a.warning.hide()
 V.ring(a.warning,Vector3.UP*.10,D.K_BANNER930,Color("ffe289bf"),.045)
 V.ring(a.warning,Vector3.UP*.12,.54,HOT,.023)
 var shield=m.rig921.Shield
 a.ready.reparent(shield,false)
 a.ready.position=Vector3(0,.05,.13)
 star(a.ready,Vector3.ZERO,.76)
 for s in [-1,1]:
  for j in 4:
   var p=Vector3(s*(.58+.11*j),.22+.31*j,.4)
   V.segment(a.sprint,p,p+Vector3(s*.15,-.19,-1.45-j*.38),.074,.004,ICE if j%2 else GOLD,1.45,5)
  V.segment(a.raise,Vector3(0,.2,0),Vector3(s*.35,3.4,0),.18,.006,Color("ffcf6955"),1.4,6)
 a.standardPulse.reparent(a.surge,false)
 V.ring(a.surge,Vector3.UP*.085,D.K_BANNER930,GOLD,.045)
 V.ring(a.surge,Vector3.UP*.09,D.K_BANNER930-.14,ICE,.017)
 V.ring(a.standardPulse,Vector3.UP*.13,D.K_BANNER930-.18,Color("68e9ffac"),.034)
 V.segment(a.surge,Vector3.ZERO,Vector3.UP*3.47,.068,.041,GOLD,1.)
 V.segment(a.surge,Vector3.UP*3.37,Vector3.UP*3.82,.154,.003,HOT,1.)
 a.cloth=V.pivot(a.surge,Vector3.UP*3.25)
 for j in 7:
  var h=1.09-.20*sin(j*1.21)
  var panel=V.box(a.cloth,Vector3(.094+.18*j,-h*.5,.09*sin(j*.91)),Vector3(.19,h,.062),Color("184eb3"),.32)
  panel.rotation.y=-.38*cos(j*.91)
  V.box(a.cloth,Vector3(.094+.18*j,-h,.09*sin(j*.91)),Vector3(.19,.06,.076),GOLD,.6)
 star(a.cloth,Vector3(.56,-.51,.20),.92)
 V.ring(a.nova,Vector3.UP*.17,D.K_NOVA933,ICE,.065)
 V.ring(a.nova,Vector3.UP*.26,D.K_NOVA933-.16,GOLD,.035)
 for j in 12:
  var dir=Vector3(sin(j*TAU/12.),0,cos(j*TAU/12.))
  V.segment(a.nova,dir*(D.K_NOVA933-.94)+Vector3.UP*.56,dir*(D.K_NOVA933-.03)+Vector3.UP*.18,.12,.006,ICE if j%2 else HOT,1.)
  var rune=V.box(a.surge,dir*(D.K_BANNER930-.08)+Vector3.UP*.115,Vector3(.16,.048,.32),GOLD,.56)
  rune.rotation.y=j*TAU/12.
 star(a.raise,Vector3(0,2.89,0),1.22)
 V.ring(a.pulse,Vector3(0,.09,0),1.14,GOLD,.025)
 V.ring(a.pulse,Vector3(0,.10,0),1.,ICE,.022)
 m.fx923=a

static func show_fx(n,visible_now,scale_now=1.):
 n.visible=visible_now
 if visible_now: n.scale=Vector3.ONE*maxf(.01,scale_now)

static func draw(m,u,t,dt):
 var r=m.rig921
 if not m.has("fx923"): build(m)
 var a=m.fx923
 var cast=u.get("cast75",{})
 a.warning.visible=not u.dead and cast.get("i",-1)==3 and cast.has("p")
 if a.warning.visible: a.warning.global_position=cast.p
 if not a.has("teamMark"):
  a.teamMark=V.ring(a.surge,Vector3.UP*.105,D.K_BANNER930-.28,Color("5ecfff") if u.get("team",0)==0 else Color("ff5356"),.052)
 var banner=u.get("standard923",{})
 var since=t-banner.get("at",-20.)
 show_fx(a.surge,since>=0. and since<4.)
 if a.surge.visible:
  a.surge.global_position=banner.pos
  a.cloth.rotation.y=.28*sin(since*5.)-.44
  a.standardPulse.scale=Vector3.ONE*(.05+.95*fmod(since,1.))
 if u.dead or not m.node.visible:
  for node in [a.guard,a.nova,a.cut,a.jab,a.spark,a.ready,a.raise,a.edge,a.sprint,a.pulse]: node.hide()
  return
 var nova=t-u.get("nova929",-10.)
 show_fx(a.nova,nova<.24,.32+.68*smoothstep(0.,.12,nova))
 var crash=t-u.get("crash929",-20.)
 var reverse=u.get("reverse929",false)
 var active=not cast.is_empty()
 var post=u.get("pose923",{})
 var slot=cast.i if active else post.get("i",-1)
 var age=t-post.get("at",-20.)
 var load=clampf((t-cast.start)/maxf(.01,cast.end-cast.start),0.,1.) if active else 0.
 var elapsed=t-u.get("hit923",-20.)
 var swinging=u.get("swing923",-40.)>u.get("hit923",-20.) and u.attack_anim>0 and t-u.swing923<=u.wind923
 var prep=clampf((t-u.swing923)/u.wind923,0.,1.) if swinging else 0.
 var shield_hit=u.get("bashing923",false) if swinging else u.get("slam923",false)
 var guarding=u.get("wall923",0.)>t and u.shield>0
 var charged=u.get("bash_until924",0.)>t
 var moving=u.moving
 if not m.has("chains930"): MOTION.armor(m)
 var speed=u.get("speed",4.9)*(1.30 if u.get("buff",0.)>0 else 1.)
 if u.get("slow",0.)>0.: speed*=.81 if guarding else .62
 MOTION.clock(m,moving,speed,dt)
 var gait=m.swing930
 var walk=m.blend930
 var breath=sin(t*2.68+u.id)
 var shift=sin(t*1.56+u.id*.79)
 # Let the guard yield to the windup, then catch the recovery on the lead leg.
 var aa=swinging or elapsed<.32
 var effort=0.
 if active: effort=smoothstep(0.,.54,load)
 elif slot>=0: effort=1.-smoothstep([.29,.05,.30,.14][slot],[.55,.33,.47,.46][slot],age)
 if aa: effort=maxf(effort,smoothstep(0.,.5,prep) if swinging else 1.-smoothstep(.055,.32,elapsed))
 var hold=(1.-walk)*(1.-effort)
 var guard_load=hold*(1. if guarding or charged else 0.)
 var settle=hold*(.5+.5*shift)
 var ready_low=.112*hold+.022*guard_load
 var bounce=lerpf(-.051+.012*breath,-.118+.055*cos(2.*TAU*m.step930+1.0),walk)
 var chest=-.245*gait+.025*breath+.215*hold+.043*settle
 var lean=.055+.156*walk+.017*breath+.161*hold+.037*settle
 var left=-.64+.31*gait-.405*hold-.125*guard_load-.03*breath*hold
 var right=-.32-.38*gait+.11*walk+.30*hold-.045*settle
 var outward=.36+.09*hold
 var sword=-1.43
 var shield_y=.13-.065*hold
 var guard_x=-.39-.16*hold
 var bend=-.79+.13*gait-.42*hold-.045*settle
 var lift=0.
 var brace=0.
 var advance=0.
 var pivot=0.
 var rush=0.
 var aim_weight=0.
 var blade=Vector3.BACK
 var blade_roll=.24+.09*breath
 if active or (not swinging and slot>=0 and age<[.55,.33,.47,.46][slot]):
  var release=0. if active else 1.-smoothstep(0.,[.55,.33,.47,.46][slot],age)
  var strength=smoothstep(0.,1.,load) if active else release
  match slot:
   0:
    var draw=smoothstep(0.,.32,load) if active else 1.-smoothstep(.024,.166,age)
    var cut=smoothstep(.31,1.,load) if active else 1.
    var reach=0. if active else smoothstep(.09,.233,age)*(1.-smoothstep(.296,.55,age))
    var pull=0. if active else smoothstep(.012,.121,age)*(1.-smoothstep(.121,.21,age))
    chest+=(.66-1.36*cut)*draw+.27*pull-.48*reach
    pivot=(.15-.35*cut)*draw-.19*reach
    left+=.24*draw+.33*reach
    shield_y-=.36*draw
    guard_x-=.19*draw
    right-=(1.09+.16*cut)*draw+1.61*reach-.29*pull
    outward+=(.72-.99*cut)*draw-.17*reach
    bend+=.53*draw+.65*reach-.54*pull
    lean+=.24*cut*draw+.42*reach
    brace=.54*draw+.41*pull+.92*reach
    advance=.13*draw*cut-.08*pull+.38*reach
    lift=.24*draw*cut-.38*reach
    var angle=(1.45-2.61*cut)*draw
    blade=Vector3(sin(angle),(.21-.31*cut)*draw+.17*pull,cos(angle))
    aim_weight=smoothstep(0.,.28,load) if active else 1.-smoothstep(.30,.544,age)
    blade_roll+=1.08*draw
   1:
    var lock=0. if active else exp(-15.*age)*sin(32.*age)
    advance=.14*strength-.16*lock
    outward+=.43*strength
    blade=Vector3(.38,.85,.36)
    aim_weight=strength
    brace=1.04*strength+.13*lock
    left-=1.16*strength-.38*lock
    guard_x+=.20*strength
    bend-=.62*strength
    lift=.23*strength
    pivot=.14*strength
    right-=.33*strength
    lean+=.24*strength
    shield_y+=.56*strength
    chest+=.3*strength
    sword+=.31*strength
   2:
    rush=strength if active else (1.-smoothstep(.32,.47,age))*(1.-smoothstep(0.,.12,crash) if crash<.5 else 1.)
    blade=Vector3(.54,-.26,-.91)
    aim_weight=rush
    outward+=.36*rush
    lean+=rush*.54
    left-=1.11*rush
    right+=rush*.75
    sword+=rush*.36
    chest+=.27*rush
    var phase=(t-cast.start if active else age+.24)*24.
    gait=sin(phase)*1.22*rush
    brace=.63*rush
    pivot=.13*gait+.19*rush
    guard_x+=.31*rush
    bend-=.35*rush
    advance=.13*rush
   3:
    var drive=0. if active else smoothstep(0.,.124,age)*(1.-smoothstep(.16,.46,age))
    blade=Vector3(.24,cos(2.82*drive),.18+sin(2.82*drive))
    aim_weight=maxf(strength,drive)
    advance=.31*drive-.07*strength
    brace=.56*strength+.55*drive
    lift=.36*drive
    pivot=-.15*strength+.37*drive
    lean+=.61*drive
    chest+=1.12*drive
    right-=2.76*strength-1.47*drive
    bend+=.25*strength
    sword+=.96*strength
    chest-=.58*strength
    left-=.41*strength
    outward+=.4*strength
    lean-=.22*strength
 elif aa:
  var coil=smoothstep(0.,.53,prep) if swinging else 1.-smoothstep(0.,.26,elapsed)
  var contact=smoothstep(.52,.96,prep) if swinging else 1.-smoothstep(.04,.32,elapsed)
  var sign_cut=-1. if reverse else 1.
  var follow=0. if swinging else sin(PI*clampf(elapsed/.28,0.,1.))
  brace=.42*coil+.32*contact
  advance=.21*contact-.07*follow
  pivot=(.23*coil-.44*contact)*sign_cut
  lift=.30*contact*sign_cut
  if shield_hit:
   left+=.36*coil-1.54*contact
   right+=.59*coil
   guard_x+=.31*contact
   chest+=-.51*coil+1.15*contact
   shield_y+=.91*contact
   lean+=.35*contact
   advance+=.14*contact
  else:
   var sweep=sign_cut*(.68*coil-1.29*contact-.24*follow)
   blade=Vector3(sin(1.57*sweep),.5*coil-.68*contact,cos(1.57*sweep))
   aim_weight=maxf(coil,contact)
   chest+=sweep
   left-=.29*coil-.41*contact
   right-=1.15*coil+.24*contact-.48*follow
   outward+=sweep*.92+.24*coil
   blade_roll+=1.19*sweep
   bend-=.19*coil-.65*contact
   sword+=.51*coil+.46*contact
   lean+=.28*contact
 if crash<.22 and not active:
  var recoil=sin(PI*crash/.22)
  lean-=.22*recoil
  brace+=.58*recoil
  left-=.48*recoil
  outward+=.28*recoil
  advance-=.12*recoil
 if nova<.31 and not active and not aa:
  var counter=sin(PI*nova/.31)
  chest-=.35*counter
  left-=.63*counter
  brace+=.38*counter
  advance+=.15*counter
 var mix=1.-exp(-dt*34.)
 var offset=Vector3(.045*m.weight930-.039*settle,bounce-ready_low-.055*effort-.108*brace-.19*lift*lift,advance+.048*hold+.027*settle)
 if not m.has("root925"):
  m.root925=r.Chest.get_parent()
  m.bind925=m.root925.position
 m.root925.rotation=m.root925.rotation.lerp(Vector3(.035*walk+.055*hold,.66*pivot+.14*gait+.122*hold,-.052*m.weight930+.035*hold),mix)
 m.root925.position=m.root925.position.lerp(m.bind925+offset,mix)
 var pose=[Vector3(lean*.57,chest*.48,-chest*.065),Vector3(-lean*.54-.094*hold,-chest*.68-.162*hold,0),Vector3(left,shield_y,-.18),Vector3(right,0,outward),Vector3(guard_x,0,0),Vector3(bend,0,0),Vector3(-left-guard_x-.12,-shield_y*.46,.18),Vector3(sword,.18,blade_roll),Vector3(-.56*gait-lift-.34*brace,pivot,-.074-.11*brace),Vector3(.56*gait+lift-.34*brace,pivot,.074+.11*brace),Vector3(.1+maxf(0.,-gait)*.48+.52*brace+.29*lift,0,0),Vector3(.1+maxf(0.,gait)*.48+.52*brace-.29*lift,0,0),Vector3(-.40*lean,0,.12*chest)]
 var joints=[r.Chest,r.Head,r.ArmL,r.ArmR,r.ForeL,r.ForeR,r.Shield,r.ToolR,r.LegL,r.LegR,r.KneeL,r.KneeR,r.Mantle]
 if not m.has("angles923"):m.angles923=pose.duplicate()
 for j in joints.size():
  var rot=m.angles923[j].lerp(pose[j],mix)
  m.angles923[j]=rot
  joints[j].rotation=rot
 m.body.rotation.x=0.
 m.body.rotation.z=0.
 m.body.position.y=0.
 var upper=Quaternion.from_euler(Vector3(.43*lean,.52*chest,-.055*chest+.035*m.weight930))
 MOTION.rotate(m.spine930,m.spine930[0].quaternion.slerp(upper,mix))
 var wrist=Quaternion.from_euler(Vector3(.075*breath-.135*gait,.105*gait,.15*blade_roll))
 MOTION.rotate(m.hand930,m.hand930[0].quaternion.slerp(wrist,mix))
 MOTION.rotate(m.guard930,Quaternion.from_euler(Vector3(.09*gait,-.10*shield_y,.038*breath)))
 m.rush930=(age if not active else t-cast.start-.24)*24.
 MOTION.legs(m,true,brace,lift,rush,hold)
 if active or u.has("combo923"): m.body.rotation.y=u.yaw
 # Keep the idle blade outside the shins and carry it clear of the shield.
 m.ready930=move_toward(m.get("ready930",1.-effort),1.-effort,dt*16.)
 if m.ready930>0.:
  var carry=Vector3(.84+.14*gait-.33*hold,1.62-.92*walk-.47*hold+.085*breath,.62+.53*walk+.54*hold).normalized()
  var q=r.ToolR.global_basis.orthonormalized()
  var turn=Quaternion(-q.y,m.body.global_basis.orthonormalized()*carry)
  r.ToolR.global_basis=Basis(Quaternion.IDENTITY.slerp(turn,m.ready930))*q*Basis(Vector3.UP,.38*m.ready930)
 if not m.has("fabric932"):m.fabric932=CAPE.new(r.Mantle)
 m.fabric932.step(m.body,r.Mantle,t,dt)
 if aim_weight>0.:
  var base=r.ToolR.global_basis.orthonormalized()
  var direction=m.body.global_basis.orthonormalized()*blade.normalized()
  r.ToolR.global_basis=Basis(Quaternion.IDENTITY.slerp(Quaternion(-base.y,direction),aim_weight))*base
 # Rotate the held blade around its grip, keeping the tip on the centerline at contact.
 if slot==0 and not active and age<.48:
  var thrust=smoothstep(.06,.238,age)*(1.-smoothstep(.31,.48,age))
  var destination=m.body.global_position+Vector3.UP*1.14+post.dir*D.K_JAB925
  var axis=(destination-r.ToolR.global_position).normalized()
  var grip=r.ToolR.global_basis.orthonormalized()
  var align=Quaternion(-grip.y,axis)
  r.ToolR.global_basis=Basis(Quaternion.IDENTITY.slerp(align,thrust))*grip
 # Scale about the grip without altering the guard or extending hit detection.
 r.ToolR.scale=Vector3(1.27,1.16,1.04)
 show_fx(a.ready,charged,.94+.16*sin(t*9.))
 show_fx(a.guard,guarding,clampf((2.-(u.get("wall923",0.)-t))*8.,.08,1.))
 show_fx(a.pulse,active or guarding or rush>.1,1.+.05*sin(t*12.))
 a.guard.rotation.y=t*.54
 a.sprint.rotation.y=u.yaw
 show_fx(a.sprint,not active and slot==2 and age<.36,rush)
 show_fx(a.raise,active and slot==3,load)
 var flash=minf(crash,elapsed if shield_hit else 10.)
 show_fx(a.spark,flash<.24,sin(PI*clampf(flash/.24,0.,1.)))
 if a.spark.visible: a.spark.global_position=u.impact923+Vector3.UP*1.15
 show_fx(a.edge,not swinging and not shield_hit and elapsed<.16,1.-elapsed*1.6)
 a.edge.rotation.y=u.yaw+(-1. if reverse else 1.)*(.53-elapsed*7.) if a.edge.visible else 0.
 a.edge.rotation.z=-.17 if reverse else .17
 var skill_age=t-post.get("at",-10.)
 var kind=post.get("i",-1)
 show_fx(a.cut,kind==0 and skill_age>=0 and skill_age<.23,1.-smoothstep(.13,.23,skill_age))
 show_fx(a.jab,kind==0 and skill_age>=.22 and skill_age<.43,smoothstep(.22,.26,skill_age)*(1.-smoothstep(.31,.43,skill_age)))
 if a.cut.visible or a.jab.visible:
  a.cut.rotation.y=atan2(post.dir.x,post.dir.z)-.23*smoothstep(.02,.2,skill_age)
  a.jab.rotation.y=atan2(post.dir.x,post.dir.z)
