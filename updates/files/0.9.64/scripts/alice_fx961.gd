extends RefCounted
const V=preload("res://scripts/visual.gd")
const C=[Color("ff5822"),Color("2372ff"),Color("a6ffff"),Color("bc74ff")]
const Y=Vector3.UP
static var art=[]
static var meshes={}
static var shader:Shader
const SPLASH=3.0
const BURN=3.25
const PILLAR=2.4
static var edge_shader:Shader
static var edge_quad:PlaneMesh
const EDGE="""
shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform vec2 extent;
uniform bool circular;
uniform vec4 tone:source_color;
uniform float strength=1.0;
uniform float warning=0.0;
void fragment(){
 vec2 pos=(UV*2.-1.)*(extent+.12);
 vec2 d=abs(pos)-extent;
 float sd=circular?length(pos)-extent.x:max(d.x,d.y);
 float aa=clamp(fwidth(sd),.008,.055);
 float ink=1.-smoothstep(.041,.067+aa,abs(sd));
 float rim=1.-smoothstep(.014,.026+aa,abs(sd+.014));
 float fill=(1.-smoothstep(-aa,aa,sd))*(.105+.18*exp(-abs(sd)*4.));
 float crest=warning*(1.-smoothstep(.02,.08,abs(sd+(1.-warning)*extent.x)));
 ALBEDO=mix(mix(tone.rgb,vec3(.035,.052,.105),ink),mix(tone.rgb,vec3(1.),.5),rim);
 ALPHA=strength*max(max(ink*.92,fill),crest*.64);
}
"""
# Parameterized surfaces. Each patch is a strip, a shell, a crystal or a particle.
# The GPU animates all patches of the same effect in one draw.
const SOURCE="""
shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never;
uniform float age;
uniform float blast;
uniform float life;
uniform int effect;
uniform int element;
varying vec4 tint;
varying vec2 path;
varying float ice;
varying float halo;
const float FULL=6.2831853;
float hash1(float x){return fract(sin(x*91.78+19.1)*4375.46);}
vec2 dir(float a){return vec2(cos(a),sin(a));}
vec3 radial(float a,float r,float h){return vec3(r*cos(a),h,r*sin(a));}
vec3 hue(int e,float h){
 vec3 dark=vec3(.96,.055,.008), mid=vec3(1.,.49,.025);
 if(e==1){dark=vec3(.012,.13,.88);mid=vec3(.04,.79,1.);}
 if(e==2){dark=vec3(.14,.41,.91);mid=vec3(.48,.96,1.);}
 if(e==3){dark=vec3(.31,.04,.89);mid=vec3(.87,.43,1.);}
 return mix(mix(dark,mid,smoothstep(.0,.66,h)),vec3(1.,.98,.92),smoothstep(.63,1.,h));
}
void vertex(){
 float u=VERTEX.x, v=VERTEX.y, j=VERTEX.z;
 int mode=int(UV.x+.5);
 float count=UV.y;
 float f=j/count;
 float seed=hash1(j+1.), seed2=hash1(j+11.);
 float p=clamp(age/life,0.,1.);
 float a=FULL*f;
 float w=2.*v-1.;
 float fade=1.-smoothstep(.72,1.,p);
 float energy=.65,alpha=1.;
 vec3 q=vec3(0.);
 int e=element;
 path=vec2(u,v);ice=0.;halo=0.;
 if(mode==0){
  // Moving core and caustic bands on the surface of the water drop.
  float b=FULL*u, lat=3.14159*v;
  float ripple=sin(b*4.+lat*3.-age*16.)*.45+sin(7.*lat+age*12.)*.55;
  float r=(e==0?.33:.54)*(1.+.095*ripple);
  q=vec3(cos(b)*sin(lat),cos(lat),sin(b)*sin(lat))*r;
  energy=e==0?.83+.16*ripple:.22+.43*v+.43*smoothstep(.44,.8,ripple);
  alpha=e==0?.99:.85;
 }else if(mode==1){
  // Twisting fire jets, or short sheets of water wrapping the orb.
  float b=a+u*(e==0?2.1:4.6)+age*(e==0?8.:-6.)+.22*sin(12.*u-age*21.+a);
  float r=(e==0?.30:.57)*(1.-.8*u*u)+.07*sin(9.*u-17.*age+a);
  b+=w*(1.-u)*.64;
  q=vec3(r*cos(b),r*sin(b)+u*u*.36,.16-u*(e==0?2.28:1.35)*(.65+seed*.5));
  energy=.84-.79*u+.24*sin(14.*u+a-21.*age);
  alpha=(1.-u*u)*(.98-.56*abs(w));
 }else if(mode==2){
  // Ice floor with an uneven travelling edge.
  float z=u*min(age*17.,8.5);
  q=vec3(w*(1.65-.024*abs(sin(z*9.))),.014*sin(z*4.+w),z);
  path=q.xz;ice=1.;
  alpha=(1.-smoothstep(.89,1.,p))*(.69+.23*abs(w));
 }else if(mode==3){
  // Independent faceted spires. Unequal heights and staggered emergence.
  float z=effect==6?.24+8.52*f:8.5*f;
  float h=age-z/(effect==6?19.:17.);
  float grow=smoothstep(0.,.094,h);
  float lift=grow*(effect==6?1.-smoothstep(.25,.59,h):1.-smoothstep(.86,1.,p));
  float x=effect==6?sin(2.4*j)*1.17+(seed-.5)*.5:(mod(j,2.)-.5)*(2.85+seed*.32);
  float b=u*FULL+seed*4.;
  float r=(effect==6?.38+.29*seed:.09+.12*seed)*lift*(1.-v*v);
  float height=(effect==6?.82+seed2*2.24:.08+seed2*.48)*lift;
  q=vec3(x+cos(b)*r+v*height*(seed-.5)*.82,height*v,z+r*sin(b)+height*v*(.12+seed*.28));
  energy=.12+.65*v+.25*cos(b*2.)+.13*sin(b*5.);
  alpha=.94*lift;
 }else if(mode==4){
  // Rolled breaking surf. The lip curls in the direction of travel.
  float x=(u-.5)*3.58;
  float crest=1.66+.21*sin(x*4.+age*9.)+.12*sin(x*7.-age*15.)-.18*x*x;
  float b=v*3.95;
  q=vec3(x,(1.-cos(b))*.53*crest-.08*j,-.72*sin(b)-.18*j+.22*cos(3.*x+age*8.)+.1*sin(4.*x+age*12.+v*6.));
  q.y*=smoothstep(0.,.13,p)*(1.-smoothstep(.89,1.,p));
  float foam=smoothstep(.60,.85,v+.09*sin(x*16.+age*19.)+.06*cos(23.*x-age*17.));
  energy=.13+.51*v+.44*foam+.09*sin(x*13.+age*14.-v*17.);
  alpha=.86-.25*j;
 }else if(mode==5){
  // Firestorm. Narrow strands chase the expanding foot of the column.
  float t=age-.6;
  float h=smoothstep(0.,.115,t)*(1.-smoothstep(.26,.57,t));
  float b=a+u*3.9+age*6.+sin(u*8.-age*21.+a)*.38+w*(1.-u)*.45;
  float r=(.32+1.64*seed)*(1.-.82*u)+.26*sin(7.*u-14.*age+a);
  q=radial(b,r,.08+h*u*(5.9-2.9*seed+.55*sin(a+age*19.)));
  energy=.95-.74*u-.23*seed+.17*sin(10.*u-26.*age+a);
  alpha=h*(1.-u*u)*(.96-.42*abs(w));
 }else if(mode==6){
  // Ribbons around a caster, a marked unit, a cast windup or a pillar telegraph.
  bool aura=effect>=30;
  bool prep=effect>=20 && effect<30;
  bool pillar=effect==4;
  if(effect==3)e=int(mod(j,3.));
  float b=a+age*(aura?3.8:5.4)-u*(pillar?2.45:1.96);
  float r=aura?.59:prep?1.12-.62*p:pillar?2.34:1.03;
  float high=aura?.31:prep?.14+.6*p:pillar?.045:.89;
  float width=(aura?.065:.14)*sin(3.14159*u);
  r+=.059*sin(3.*b-age*5.);
  if(aura){
   if(e==0){high+=.27*u+.09*sin(b*6.+age*10.);r-=u*.21;}
   if(e==1){high+=.16*sin(age*6.+a);r+=.12*sin(b+age*5.);}
   if(e==2){high-=.16;b=a+age*.9-u*1.54;}
  }
  q=radial(b,r+w*width,high+(pillar?.025:.23)*sin(2.*b+age*3.)+width*w);
  energy=.36+.62*(1.-u);
  alpha=(1.-u*u)*(pillar?1.-smoothstep(.59,.76,age):.91);
 }else if(mode==7){
  // Tapered sprays and shock fronts.
  float t=1.-(1.-p)*(1.-p);
  float b=a+.46*u+seed*.36+t*.53;
  float reach=(effect==9||effect==10)?blast*.94:effect==8?.91:1.36;
  float r=reach*(.35+.65*seed)*t*(.36+.64*u);
  if(effect==19)r=(1.-p)*.87;
  if(effect==14)b+=p*3.;
  q=radial(b+w*(1.-u)*.28,r,.08+sin(p*2.86)*(.45+seed2*1.78)*u);
  if(effect==15||effect==18)q=radial(a+w*.29*(1.-u),.48+.26*u,sin(p*3.14)*u*(1.46+seed));
  if(effect==11){q.y+=1.28*p;q.xz*=.66;alpha*=.38;energy=.97;}
  if(effect==19)q.y=.19+1.28*p;
  if(effect==12 && mod(j,2.)==0.)e=0;
  energy=.98-.65*u;
  alpha=fade;
 }else if(mode==9){
  // Soft light volumes and ground glints. No painted frames.
  halo=1.;
  float r=1.18, height=1.;
  float offset=0.;
  alpha=.48;
  if(effect<2){offset=-.24;alpha=.56;}
  if(effect==2){offset=min(8.5,age*17.);r=1.85;height=.6;alpha=.59*(1.-smoothstep(.48,.65,age));}
  if(effect==6){offset=min(9.,age*19.);r=2.;height=1.35;alpha=.55*fade;}
  if(effect==4){r=2.72;height=3.42;alpha=.65*smoothstep(.49,.66,age)*fade;}
  if(effect==5){r=2.31;height=1.65;alpha=.4;}
  if(effect>=8){r=(effect==9||effect==10)?blast:1.71;height=1.65;alpha=.7*fade;}
  float radius=r*v;
  q=radial(u*FULL,radius,height*.13);
  q.z+=offset;
  energy=.74;
  if(effect==11){q.y+=p*1.29;energy=.99;}
  if(effect==4 && j>0.){q.y=.054;q.xz=dir(u*FULL)*v*2.4;alpha=.43+.37*sin(p*7.);halo=2.;}
 }else{
  // Short ballistic sparks, foam and frost splinters.
  float t=fract(age*(1.42+seed)+seed2);
  float size=.012+.047*seed;
  q=radial(a,.36+t*(.55+seed),t*(2.9+seed)-2.4*t*t);
  if(effect<2){q=vec3(cos(a)*(.25+t*.45),sin(a)*(.2+.55*t)+t*t*.38,-t*(1.34+seed2*1.36));}
  if(effect==5){q=vec3((f-.5)*3.58,1.34+3.23*t-3.9*t*t+.32*seed,t*.96-.32);}
  if(effect==2||effect==6){q.z+=min(age*(effect==2?17.:19.),effect==2?8.5:9.);q.x*=1.2;}
  if(effect==4){q.y=t*4.72;q.xz*=1.52;}
  if(effect>=30){q=radial(a+age*3.,.4+.18*seed,.09+t*(.88+.4*seed));size*=.68;}
  if(effect==3)e=int(mod(j,3.));
  if(effect==19){q=radial(a+age*3.,.8*(1.-p),.12+p*1.6);}
  q+=radial(u*FULL,size*sin(v*3.14159),size*(v-.5)*(e==0?5.:2.6));
  alpha=sin(t*3.14159);
  if(effect==4)alpha*=smoothstep(.53,.65,age);
  if(effect==2)alpha*=1.-smoothstep(.47,.69,age);
  if(effect<20 && effect!=3)alpha*=fade;
  energy=.48+seed2*.52;
 }
 VERTEX=q;
 tint=vec4(hue(e,energy),alpha);
}
vec2 noise2(vec2 p){
 return fract(sin(vec2(dot(p,vec2(127.1,311.7)),dot(p,vec2(269.5,183.3))))*4375.5453);
}
void fragment(){
 vec3 color=tint.rgb;
 float opacity=tint.a;
 if(ice>.5){
  vec2 coords=path*1.76;
  vec2 cell=floor(coords);
  vec2 offset=fract(coords);
  float lo=10.,hi=10.;
  for(int x=-1;x<=1;x++){
   for(int y=-1;y<=1;y++){
    vec2 n=vec2(float(x),float(y));
    vec2 d=n+noise2(cell+n)-offset;
    float dist=dot(d,d);
    hi=min(hi,max(lo,dist));
    lo=min(lo,dist);
   }
  }
  float line=1.-smoothstep(.006,.057,hi-lo);
  float edge=1.-smoothstep(.0,.48,abs(path.y-age*17.));
  color=mix(vec3(.055,.31,.69),vec3(.42,.85,1.),.24+.44*lo+.18*sin(path.y*3.-age*3.));
  color=mix(color,vec3(.85,1.,1.),max(edge,line));
 }
 if(halo>.5){
  float g=1.-smoothstep(.0,1.,path.y);
  opacity*=halo>1.5?(.32+.68*smoothstep(.73,1.,path.y)):g*g*.85;
 }
 if(opacity<.012)discard;
 ALBEDO=color;
 ALPHA=opacity;
}
"""
static func load_art():
 if shader!=null:return
 edge_shader=Shader.new()
 edge_shader.code=EDGE
 edge_quad=PlaneMesh.new()
 edge_quad.size=Vector2(2.,2.)
 shader=Shader.new()
 shader.code=SOURCE
 var bank=JSON.parse_string(FileAccess.get_file_as_string("res://assets/alice_vfx962_0.json"))
 for j in 3:
  var im=Image.new()
  im.load_webp_from_buffer(Marshalls.base64_to_raw(bank[j]))
  im.generate_mipmaps()
  art.append(ImageTexture.create_from_image(im))

static func mesh_for(k):
 var key=k if k<20 else (20 if k<30 else 30)
 if meshes.has(key):return meshes[key]
 var parts=[]
 match key:
  0,1: parts=[[0,1,24,15],[1,10,16,2],[8,28,5,3]]
  2: parts=[[2,1,46,6],[3,34,6,4],[8,41,4,2]]
  3: parts=[[6,6,28,2],[8,30,5,3]]
  4: parts=[[6,5,28,2],[5,34,24,2],[8,58,4,2]]
  5: parts=[[4,2,42,19],[8,71,5,3]]
  6: parts=[[3,27,6,5],[8,34,4,2]]
  20:parts=[[6,4,24,2],[8,16,4,2]]
  30:parts=[[6,3,15,2],[8,9,4,2]]
  _:parts=[[7,21,10,2],[8,28,4,2]]
 if key<20 and key!=3:parts.append([9,2 if key==4 else 1,24,14])
 var verts=PackedVector3Array()
 var uv=PackedVector2Array()
 var ids=PackedInt32Array()
 for patch in parts:
  var nx=patch[2]
  var ny=patch[3]
  for j in patch[1]:
   var base=verts.size()
   for y in ny+1:
    for x in nx+1:
     verts.append(Vector3(float(x)/nx,float(y)/ny,j))
     uv.append(Vector2(patch[0],patch[1]))
     if x<nx and y<ny:
      var a=base+y*(nx+1)+x
      ids.append_array(PackedInt32Array([a,a+1,a+nx+1,a+1,a+nx+2,a+nx+1]))
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=verts
 arrays[Mesh.ARRAY_TEX_UV]=uv
 arrays[Mesh.ARRAY_INDEX]=ids
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 mesh.custom_aabb=AABB(Vector3(-3,-1,-3),Vector3(6,9,14))
 meshes[key]=mesh
 return mesh

static func surface(parent,k,life):
 var node=MeshInstance3D.new()
 var mat=ShaderMaterial.new()
 mat.shader=shader
 mat.set_shader_parameter("effect",k)
 mat.set_shader_parameter("life",life)
 mat.set_shader_parameter("age",0.)
 mat.set_shader_parameter("element",k%4 if k<8 or k>=20 else {8:0,9:1,10:0,11:1,12:2,14:1,15:2,18:2,19:1}[k])
 node.mesh=mesh_for(k)
 node.material_override=mat
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(node)
 return node

static func footprint(f):
 var k=f.k
 if k not in [0,1,2,4,5,6,9,10]:return
 var node=MeshInstance3D.new()
 node.mesh=edge_quad
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var mat=ShaderMaterial.new()
 mat.shader=edge_shader
 mat.render_priority=3
 mat.set_shader_parameter("circular",k in [0,1,4,9,10])
 mat.set_shader_parameter("tone",C[0 if k==10 else (1 if k==9 else k%4)])
 node.material_override=mat
 f.node.add_child(node)
 f.edge=node
 if k in [9,10]:f.node.material_override.set_shader_parameter("blast",SPLASH if k==9 else BURN)
 trace(f)

static func trace(f):
 if not f.has("edge"):return
 var k=f.k
 var h=f.age
 var radius={0:.5,1:.75,2:1.65,4:PILLAR,5:1.75,6:1.8,9:SPLASH,10:BURN}[k]
 var length=radius*2.
 var center=0.
 var fade=1.
 var mat=f.edge.material_override
 if k==2:
  length=minf(8.5,h*17.)
  center=length*.5
 elif k==5 or k==6:
  var head=minf(9.,h*19.) if k==6 else 0.
  length=minf(head,.76) if k==6 else .62
  center=head-length*.5
  if k==6 and h>=9./19.:fade=0.
 elif k==4:
  mat.set_shader_parameter("warning",minf(1.,h/.6))
  fade=1.-smoothstep(.63,.86,h)
 elif k in [9,10]:
  fade=1.-smoothstep(.21,.48,h)
 var edge=f.edge
 edge.visible=length>.001 and fade>0.
 if not edge.visible:return
 edge.position=Vector3(0.,f.p.y+.17-f.node.position.y,center)
 edge.scale=Vector3(radius+.12,1.,length*.5+.12)
 mat.set_shader_parameter("extent",Vector2(radius,length*.5))
 mat.set_shader_parameter("strength",fade)

static func make(world,k,p,d):
 var life=[.563,1.054,4.,6.,1.16,1.,1.08][k] if k<7 else (.94 if k==15 else .54)
 var n=surface(world,k,life)
 n.position=p+Y*(1. if k<2 else .13)
 n.rotation.y=atan2(d.x,d.z)
 var f={"node":n,"p":p,"d":d,"k":k,"age":0.,"life":life}
 footprint(f)
 return f

static func draw(f,dt,units):
 f.age+=dt
 if f.age>=f.life:return true
 var n=f.node
 n.material_override.set_shader_parameter("age",f.age)
 match f.k:
  0,1: n.position=f.p+Y+f.d*f.age*(16. if f.k==0 else 9.5)
  3,19:
   var u=units.get(f.id,{})
   if u.is_empty() or u.dead or (f.k==3 and f.age>.23 and u.get("burst961",0.)<=0.):return true
   n.position=u.pos+Y*.13
  5:n.position=f.p+Y*.11+f.d*11.*f.age
 trace(f)
 return false

static func charge(g):
 for id in g.models:
  var m=g.models[id]
  if not m.has("alice961") or not g.units.has(id):continue
  var u=g.units[id]
  var a=u.get("cast75",{})
  if a.is_empty() or u.dead:
   if m.has("charge962"):m.charge962.hide()
   continue
  if not m.has("charge962"):
   m.charge962=surface(m.node,20,1.)
   m.charge962.position=Y*.13
  m.charge962.show()
  var mat=m.charge962.material_override
  mat.set_shader_parameter("element",int(a.i))
  mat.set_shader_parameter("age",maxf(0.,g.match_time-a.start))
  mat.set_shader_parameter("life",maxf(.01,a.end-a.start))

static func marks(g,cache):
 for id in cache.keys():
  var v=g.units.get(id,{})
  if v.is_empty() or v.dead or v.get("until961",0.)<=g.match_time or v.get("elem961",-1)!=cache[id].get_meta("element"):
   cache[id].queue_free()
   cache.erase(id)
 for id in g.units:
  var u=g.units[id]
  if u.dead or u.get("until961",0.)<=g.match_time or not g.models.has(id):continue
  var k=u.elem961
  var m=g.models[id]
  if not cache.has(id):
   var n=V.pivot(g.world,m.node.position)
   n.set_meta("element",k)
   var aura=surface(n,30+k,6.)
   aura.material_override.set_shader_parameter("element",int(k))
   if u.kind!="hero":aura.scale=Vector3.ONE*.64
   var badge=V.pivot(n,Vector3.ZERO)
   var size=.37 if u.kind=="hero" else .26
   for j in 2:
    var icon=Sprite3D.new()
    icon.texture=art[k]
    icon.pixel_size=size*(1.23 if j==0 else 1.)/art[k].get_width()
    icon.no_depth_test=true
    icon.render_priority=102+j
    icon.shaded=false
    icon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    if j==0:icon.modulate=Color(.025,.034,.08,.98)
    badge.add_child(icon)
   cache[id]=n
  var mark=cache[id]
  mark.visible=m.node.is_visible_in_tree()
  if not mark.visible:continue
  mark.position=m.node.global_position
  var remain=u.until961-g.match_time
  mark.get_child(0).material_override.set_shader_parameter("age",6.-remain)
  var badge_node=mark.get_child(1)
  badge_node.global_transform=m.bar_pivot.global_transform
  badge_node.translate_object_local(Vector3(.82,.34,.11) if u.kind=="hero" else Vector3(0,.24,.11))
  badge_node.visible=m.bar_pivot.visible
  if remain<1.:badge_node.scale*=1.+.10*sin(remain*16.)
