extends RefCounted

const WARDEN=preload("res://scripts/warden997.gd")
const CAPE=preload("res://scripts/cape932.gd")
const D=preload("res://scripts/data.gd")
const MOTION=preload("res://scripts/motion930.gd")
const V=preload("res://scripts/visual.gd")
const GOLD=Color("ffd06b")
const HOT=Color("fffae1")
const ICE=Color("68e9ff")
const AZURE=Color("326bff")
static var ward_mat:ShaderMaterial
const GLOW=preload("res://scripts/knight_glow970.gd")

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
 float longitude=atan(pt.z,pt.x+0.00001);
 float filigree=pow(max(0.,cos(longitude*8.)),10.);
 float crest=exp2(-abs(abs(pt.y)-.64-.27*filigree)/.018);
 float shine=pow(max(0.,cos(pt.y*3.-TIME*4.)),14.);
 ALBEDO=mix(vec3(.02,.19,.84),vec3(.27,.81,1.),rim)+vec3(1.,.54,.08)*crest;
 ALPHA=clamp(.03+.58*rim+.51*crest+.11*shine,0.,.94);
}"""
  ward_mat=ShaderMaterial.new()
  ward_mat.shader=shader
 var dome=V.ball(parent,Vector3.ZERO,Vector3(2.38,2.9,2.38),AZURE)
 dome.material_override=ward_mat

static func star(n,p,s):
 for angle in [0.,PI*.5]:
  var ray=V.box(n,p,Vector3(.036*s,.78*s,.035*s),HOT,2.)
  ray.rotation.z=angle
 var core=V.box(n,p,Vector3(.18,.18,.08)*s,GOLD,1.1)
 core.rotation.z=.7854

static func build(m):
 var a={}
 for key in ["cut","jab","sprint","guard","surge","spark","ready","raise","pulse","edge","nova"]:
  var fx=V.pivot(m.node,Vector3.ZERO)
  fx.hide()
  a[key]=fx
 a.guard.position.y=1.18
 ward(a.guard)
 a.slash970=GLOW.layer(a.cut,0,D.K_SWEEP925,.87)
 a.edge970=GLOW.layer(a.edge,1,2.14,1.25)
 a.thrust970=GLOW.layer(a.jab,2,D.K_JAB925,1.14)
 a.wake970=GLOW.layer(a.sprint,5,3.2,.29)
 a.nova.top_level=true
 a.nova970=GLOW.layer(a.nova,3,D.K_NOVA933,.17)
 a.banner970=GLOW.layer(a.surge,4,D.K_BANNER930,.115)
 GLOW.layer(a.spark,6,1.36,0.)
 a.spark.get_child(0).rotation.x=PI*.5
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
 a.ready.position=Vector3(0,.14,.207 if m.get("kairon992",false) else .13)
 star(a.ready,Vector3.ZERO,.76)
 for s in [-1,1]:
  V.segment(a.raise,Vector3(0,.2,0),Vector3(s*.35,3.4,0),.18,.006,Color("ffcf6955"),1.4,6)
 V.segment(a.surge,Vector3.ZERO,Vector3.UP*3.47,.068,.041,GOLD,1.)
 V.segment(a.surge,Vector3.UP*3.37,Vector3.UP*3.82,.154,.003,HOT,1.)
 a.cloth=V.pivot(a.surge,Vector3.UP*3.25)
 GLOW.standard(a.cloth)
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
  a.banner970.set_shader_parameter("phase",since*.25)
  a.cloth.position.y=3.25+1.5*(1.-smoothstep(0.,.09,since))
 if u.dead or not m.node.visible:
  for node in [a.guard,a.nova,a.cut,a.jab,a.spark,a.ready,a.raise,a.edge,a.sprint,a.pulse]: node.hide()
  return
 var nova=t-u.get("nova929",-10.)
 show_fx(a.nova,nova>=0. and nova<.37)
 if a.nova.visible:
  a.nova.global_position=u.get("wave_origin970",u.pos)
  a.nova970.set_shader_parameter("phase",nova/.37)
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
 WARDEN.pose(m,u,t,dt,slot,active,load,age,(swinging or elapsed<.32),swinging,prep,elapsed,shield_hit,reverse,guarding,charged,crash,nova)
 if not m.has("fabric932"):m.fabric932=CAPE.new(r.Mantle)
 m.fabric932.step(m.body,r.Mantle,t,dt)
 var rush=1. if slot==2 and (active or age<.32) else 0.
 show_fx(a.ready,charged,.94+.16*sin(t*9.))
 show_fx(a.guard,guarding,clampf((2.-(u.get("wall923",0.)-t))*8.,.08,1.))
 show_fx(a.pulse,active or guarding or rush>.1,1.+.05*sin(t*12.))
 a.guard.rotation.y=t*.54
 a.sprint.rotation.y=u.yaw
 show_fx(a.sprint,not active and slot==2 and age<.36 and crash>.36)
 if a.sprint.visible: a.wake970.set_shader_parameter("phase",age/.36)
 show_fx(a.raise,active and slot==3,load)
 var flash=minf(crash,elapsed if shield_hit else 10.)
 show_fx(a.spark,flash<.24,sin(PI*clampf(flash/.24,0.,1.)))
 if a.spark.visible:
  a.spark.global_position=u.impact923+Vector3.UP*1.15
  a.spark.global_basis=m.bar_pivot.global_basis.orthonormalized().scaled(Vector3.ONE*maxf(.01,sin(PI*flash/.24)))
 show_fx(a.edge,not swinging and not shield_hit and elapsed<.21)
 if a.edge.visible:
  a.edge970.set_shader_parameter("phase",elapsed/.21)
  a.edge970.set_shader_parameter("side",-1. if reverse else 1.)
 a.edge.rotation.y=u.yaw+(-1. if reverse else 1.)*(.53-elapsed*7.) if a.edge.visible else 0.
 a.edge.rotation.z=-.17 if reverse else .17
 var skill_age=t-post.get("at",-10.)
 var kind=post.get("i",-1)
 show_fx(a.cut,kind==0 and skill_age>=0 and skill_age<.24)
 if a.cut.visible: a.slash970.set_shader_parameter("phase",skill_age/.24)
 show_fx(a.jab,kind==0 and skill_age>=.22 and skill_age<.43)
 if a.jab.visible: a.thrust970.set_shader_parameter("phase",(skill_age-.22)/.21)
 if a.cut.visible or a.jab.visible:
  a.cut.rotation.y=atan2(post.dir.x,post.dir.z)
  a.jab.rotation.y=atan2(post.dir.x,post.dir.z)
