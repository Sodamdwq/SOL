extends RefCounted

const D=preload("res://scripts/data.gd")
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
 for key in ["cut","jab","sprint","guard","surge","spark","ready","raise","pulse","edge"]:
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
 a.surge.top_level=true
 var shield=m.rig921.Shield
 a.ready.reparent(shield,false)
 a.ready.position=Vector3(0,.05,.13)
 star(a.ready,Vector3.ZERO,.76)
 for s in [-1,1]:
  for j in 4:
   var p=Vector3(s*(.58+.11*j),.22+.31*j,.4)
   V.segment(a.sprint,p,p+Vector3(s*.15,-.19,-1.45-j*.38),.074,.004,ICE if j%2 else GOLD,1.45,5)
  for j in 3:
   var center=Vector3(0,.14+.13*j,-.47*j)
   var tip=Vector3(s*3.4,.18+.13*j,-.47*j-.50)
   V.segment(a.surge,center,tip,.112,.025,[HOT,ICE,AZURE][j],1.42,5)
  var pole=Vector3(3.06*s,0,-.48)
  V.segment(a.surge,pole,pole+Vector3.UP*1.91,.035,.018,GOLD,1.6)
  var flag=V.box(a.surge,pole+Vector3(-s*.32,1.4,0),Vector3(.65,.81,.045),Color("214dda"),.45)
  flag.rotation.z=.08*s
  star(a.surge,flag.position+Vector3(0,0,.05),.75)
  for j in 8:
   var start=Vector3(s*(j+.5)*.41,.17,-j*.061)
   V.segment(a.surge,start,start+Vector3(0,.12+.32*sin(j*4.),-1.72),.056,.002,Color("ffd97baf") if j%2 else Color("498affbf"),1.,5)
  V.segment(a.raise,Vector3(0,.2,0),Vector3(s*.35,3.4,0),.18,.006,Color("ffcf6955"),1.4,6)
 star(a.raise,Vector3(0,2.89,0),1.22)
 V.ring(a.pulse,Vector3(0,.09,0),1.14,GOLD,.025)
 V.ring(a.pulse,Vector3(0,.10,0),1.,ICE,.022)
 m.fx923=a

static func show_fx(n,visible_now,scale_now=1.):
 n.visible=visible_now
 if visible_now: n.scale=Vector3.ONE*maxf(.01,scale_now)

static func draw(m,u,t,dt):
 if u.dead or not m.node.visible: return
 var r=m.rig921
 if not m.has("fx923"): build(m)
 var a=m.fx923
 var cast=u.get("cast75",{})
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
 var gait=sin(t*9.8+u.id) if moving else 0.
 var chest=.14*gait
 var lean=.11 if moving else .025
 var left=-.67-.27*gait-(.34 if guarding or charged else 0.)
 var right=-.28+.32*gait
 var outward=.18
 var sword=-.42
 var shield_y=.13
 var guard_x=-.39
 var bend=-.24
 var lift=0.
 var brace=0.
 var advance=0.
 var pivot=0.
 var rush=0.
 var blade_roll=.17
 var aa=swinging or elapsed<.29
 if active or (slot>=0 and age<[.55,.33,.47,.46][slot]):
  var release=0. if active else 1.-smoothstep(0.,[.55,.33,.47,.46][slot],age)
  var strength=smoothstep(0.,1.,load) if active else release
  match slot:
   0:
    var load_up=smoothstep(0.,.49,load) if active else release
    var sweep=smoothstep(.45,.96,load) if active else 1.-smoothstep(.07,.24,age)
    var stab=0. if active else smoothstep(.085,.234,age)*(1.-smoothstep(.294,.54,age))
    var wind=load_up*(1.-sweep)*(1.-stab)
    chest+=-.63*wind+.81*sweep-.58*stab
    pivot=.18*sweep-.13*stab
    left-=.47*wind+1.03*sweep-.23*stab
    guard_x+=.29*sweep-.34*wind
    shield_y+=.88*wind-.94*sweep+.38*stab
    right+=.56*load_up-1.87*stab
    outward+=.27*sweep-.26*stab
    bend+=.14*stab-.51*sweep
    sword-=.94*load_up-.72*stab
    lean+=.16*sweep+.39*stab
    brace=.52*wind+.55*sweep+.93*stab
    advance=.085*sweep+.29*stab
    lift=.31*sweep-.44*stab
   1:
    var lock=0. if active else exp(-15.*age)*sin(32.*age)
    brace=.88*strength
    left-=1.16*strength-.38*lock
    guard_x+=.20*strength
    bend-=.62*strength
    lift=.23*strength
    pivot=.14*strength
    right-=.33*strength
    lean+=.24*strength
    shield_y+=.56*strength
    chest+=.3*strength
    sword-=.68*strength
   2:
    rush=strength if active else 1.-smoothstep(.32,.47,age)
    lean+=rush*.44
    left-=1.11*rush
    right+=rush*.75
    sword+=rush*.95
    chest+=.27*rush
    var phase=(t-cast.start if active else age+.24)*24.
    gait=sin(phase)*1.22*rush
    brace=.63*rush
    pivot=.13*gait
    guard_x+=.31*rush
    bend-=.35*rush
    advance=.13*rush
   3:
    var drive=0. if active else smoothstep(0.,.124,age)*(1.-smoothstep(.16,.46,age))
    brace=.56*strength+.55*drive
    lift=.36*drive
    pivot=-.15*strength+.37*drive
    lean+=.46*drive
    chest+=.87*drive
    right-=2.76*strength-1.47*drive
    bend+=.25*strength
    sword+=.37*strength
    chest-=.58*strength
    left-=.41*strength
    outward+=.4*strength
    lean-=.22*strength
 elif aa:
  var force=prep if swinging else 1.-smoothstep(0.,.29,elapsed)
  var contact=(smoothstep(.56,1.,prep) if swinging else force)
  brace=.42*force
  advance=.13*contact
  pivot=.15*force-.32*contact
  lift=.22*contact
  if shield_hit:
   left+=.19*force-1.29*contact
   right+=.42*force
   chest+=-.36*force+.91*contact
   shield_y+=.74*contact
   lean+=.27*contact
  else:
   chest+=.67*force-1.18*contact
   right-=1.74*force-.48*contact
   outward+=.81*force-.96*contact
   blade_roll+=.78*force-1.6*contact
   sword-=.65*force-.84*contact
   lean+=.19*contact
 var mix=1.-exp(-dt*34.)
 var offset=Vector3(0.,-.067*brace-.13*lift*lift,advance)
 if not m.has("root925"):
  m.root925=r.Chest.get_parent()
  m.bind925=m.root925.position
 m.root925.position=m.root925.position.lerp(m.bind925+offset,mix)
 var pose=[Vector3(lean,chest,-chest*.12),Vector3(-lean*.54,-chest*.68,0),Vector3(left,shield_y,-.18),Vector3(right,0,outward),Vector3(guard_x,0,0),Vector3(bend,0,0),Vector3(-left-guard_x-.12,-shield_y*.46,.18),Vector3(sword,0,blade_roll),Vector3(-.36*gait-lift-.34*brace,pivot,-.074-.11*brace),Vector3(.36*gait+lift-.34*brace,pivot,.074+.11*brace),Vector3(.1+maxf(0.,-gait)*.48+.52*brace+.29*lift,0,0),Vector3(.1+maxf(0.,gait)*.48+.52*brace-.29*lift,0,0),Vector3(-.11-.22*absf(gait)-.31*rush,0,.12*chest)]
 var joints=[r.Chest,r.Head,r.ArmL,r.ArmR,r.ForeL,r.ForeR,r.Shield,r.ToolR,r.LegL,r.LegR,r.KneeL,r.KneeR,r.Mantle]
 if not m.has("angles923"):m.angles923=pose.duplicate()
 for j in joints.size():
  var rot=m.angles923[j].lerp(pose[j],mix)
  m.angles923[j]=rot
  joints[j].rotation=rot
 m.body.rotation.x=0.
 m.body.rotation.z=-.05*gait
 if active or u.has("combo923"): m.body.rotation.y=u.yaw
 # Rotate the held blade around its grip, keeping the tip on the centerline at contact.
 if slot==0 and not active and age<.48:
  var thrust=smoothstep(.06,.238,age)*(1.-smoothstep(.31,.48,age))
  var destination=m.body.global_position+Vector3.UP*1.14+post.dir*D.K_JAB925
  var axis=(destination-r.ToolR.global_position).normalized()
  var grip=r.ToolR.global_basis.orthonormalized()
  var align=Quaternion(-grip.y,axis)
  r.ToolR.global_basis=Basis(Quaternion.IDENTITY.slerp(align,thrust))*grip
 show_fx(a.ready,charged,.94+.16*sin(t*9.))
 show_fx(a.guard,guarding,clampf((3.-(u.get("wall923",0.)-t))*8.,.08,1.))
 show_fx(a.pulse,active or guarding or rush>.1,1.+.05*sin(t*12.))
 a.guard.rotation.y=t*.54
 a.sprint.rotation.y=u.yaw
 show_fx(a.sprint,not active and slot==2 and age<.36,rush)
 show_fx(a.raise,active and slot==3,load)
 show_fx(a.spark,not swinging and shield_hit and elapsed<.24,sin(PI*clampf(elapsed/.24,0.,1.)))
 if a.spark.visible: a.spark.global_position=u.impact923+Vector3.UP*1.15
 show_fx(a.edge,not swinging and not shield_hit and elapsed<.16,1.-elapsed*1.6)
 a.edge.rotation.y=u.yaw+.76-elapsed*7. if a.edge.visible else 0.
 var skill_age=t-post.get("at",-10.)
 var kind=post.get("i",-1)
 show_fx(a.cut,kind==0 and skill_age>=0 and skill_age<.23,1.-smoothstep(.13,.23,skill_age))
 show_fx(a.jab,kind==0 and skill_age>=.22 and skill_age<.43,smoothstep(.22,.26,skill_age)*(1.-smoothstep(.31,.43,skill_age)))
 if a.cut.visible or a.jab.visible:
  a.cut.rotation.y=atan2(post.dir.x,post.dir.z)-.23*smoothstep(.02,.2,skill_age)
  a.jab.rotation.y=atan2(post.dir.x,post.dir.z)
 var wave=u.get("standard923",{})
 var wave_age=t-wave.get("at",-30.)
 show_fx(a.surge,wave_age>=0 and wave_age<.79)
 if a.surge.visible:
  a.surge.global_position=wave.pos+wave.dir*minf(11.,wave_age*15.)
  a.surge.rotation.y=atan2(wave.dir.x,wave.dir.z)
