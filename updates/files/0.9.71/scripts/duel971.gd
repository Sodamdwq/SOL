extends RefCounted
# Camera-independent local coordinates with +Z along the cast.
static var plane:PlaneMesh
static var ink:Shader
static var powder:Shader
static func surface(parent,gun,kind):
 if plane==null:
  plane=PlaneMesh.new()
  plane.size=Vector2(2,2)
 if gun and powder==null:
  powder=Shader.new()
  powder.code=BASE+GUN
 if not gun and ink==null:
  ink=Shader.new()
  ink.code=BASE+MOON
 var n=MeshInstance3D.new()
 n.mesh=plane
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var mat=ShaderMaterial.new()
 mat.shader=powder if gun else ink
 mat.set_shader_parameter("kind",kind)
 n.material_override=mat
 parent.add_child(n)
 return n

const BASE="""
shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled;
uniform int kind;
uniform float phase;
uniform float variant;
uniform float span;
varying vec2 coord;
void vertex(){coord=VERTEX.xz;}
float core(float v,float s){return exp2(-abs(v)/s);}
float hash21(vec2 p){
 vec3 q=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
float noise2(vec2 p){
 vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f);
 return mix(mix(hash21(i),hash21(i+vec2(1.,0.)),f.x),mix(hash21(i+vec2(0.,1.)),hash21(i+vec2(1.)),f.x),f.y);
}
"""
const MOON="""
void fragment(){
 vec2 p=coord;
 float r=length(p);
 float a=atan(p.x,p.y+.00001);
 float t=clamp(phase,0.,1.);
 vec3 blood=vec3(.97,.006,.051);
 vec3 rose=vec3(1.,.148,.325);
 vec3 steel=vec3(.89,.95,1.);
 vec3 c=vec3(0.);
 if(kind==0 || kind==3){
  float f=a/(2.*span)+.5;
  float head=smoothstep(-.05,kind==3?.45:.38,t);
  float d=head-f;
  float trail=smoothstep(-.05,.01,d)*core(d,.34);
  float gate=smoothstep(0.,.035,f)*(1.-smoothstep(.965,1.,f));
  float w=1.-r;
  float vein=noise2(vec2(f*13.-t*5.,w*95.+sin(14.*f)));
  float taper=max(.015,.17*sin(clamp(f,0.,1.)*3.14159));
  float smoke=core(w,taper)*(.27+vein*vein);
  c=blood*smoke+rose*core(w-.036,.021)+steel*core(w-.021,.0065)*1.7;
  c+=steel*core(d,.03)*core(w-.037,.075);
  if(variant>0.) c+=rose*core(w-.142-.051*sin(5.*f),.018)+steel*core(w-.15-.051*sin(5.*f),.005);
  c*=trail*gate*(1.-smoothstep(.41,1.,t));
  if(kind==3){
   float moon=length(p-vec2(.16,.11));
   float rim=.73+.065*sin(a*3.+t*5.);
   float crescent=smoothstep(rim-.06,rim,moon)*(1.-smoothstep(rim-.04,rim,r));
   c+=(blood*crescent*.54+rose*core(r-rim,.016)+steel*core(r-.985,.006))*(1.-smoothstep(.22,.98,t));
  }
  c*=1.-smoothstep(.992,1.,r);
 }else if(kind==1){
  float line=.924+.042*cos(a*5.+t*7.);
  float flare=core(a-1.5+3.*t,.12);
  c=(rose*core(r-line,.06)+steel*core(r-line,.009))*(.34+flare);
  c*=smoothstep(0.,.19,p.y)*(1.-smoothstep(.74,1.,t));
 }else if(kind==2){
  float z=p.y*.5+.5;
  float front=min(1.,t*span);
  float x=p.x-.145*sin(7.*z+t*6.);
  float inkline=noise2(vec2(x*21.,z*4.-t*5.));
  c=blood*(.32+inkline)*core(x,.32)+rose*core(x,.052)+steel*core(x,.013);
  c+=rose*core(p.x+.4*sin(5.*z+t*4.),.024)*(.35+variant*.6);
  c*=smoothstep(0.,.1,z)*(1.-smoothstep(front-.05,front,z))*core(z-front,.47)*(1.-smoothstep(.52,1.,t));
 }else{
  float h=abs(p.x+.4*p.y);
  float v=abs(p.y-.4*p.x);
  vec3 hue=variant>0.?vec3(.42,.83,1.):rose;
  c=hue*core(r,.29)+steel*(core(h,.018)*core(v,.34)+core(v,.012)*core(h,.49));
  c+=hue*core(r-.16-.76*t,.022)*smoothstep(.12,.54,abs(sin(a*3.+t)));
  c*=(1.-smoothstep(.05,.9,t))*(1.-smoothstep(.78,1.,r));
 }
 ALBEDO=c;
 ALPHA=1.;
}
"""
const GUN="""
void fragment(){
 vec2 p=coord;
 float r=length(p);
 float a=atan(p.x,p.y+.00001);
 float t=clamp(phase,0.,1.);
 vec3 copper=vec3(1.,.211,.021);
 vec3 brass=vec3(1.,.62,.15);
 vec3 ivory=vec3(1.,.928,.69);
 vec3 c=vec3(0.);
 float n=noise2(p*6.+vec2(t,-4.*t))*.69+.31*noise2(17.*p-t*6.);
 if(kind==0){
  float z=p.y*.5+.5;
  float flame=abs(p.x)/(max(.04,1.-z)*(.18+.68*n));
  float plume=core(flame,.86)*core(z-.12,.39);
  c=(copper*plume+brass*core(flame,.34)+ivory*core(flame,.15))*smoothstep(.0,.09,z);
  c*=1.-smoothstep(.25,1.,t+z*.43);
  c+=ivory*core(p.y+.64,.032)*core(p.x,.38)*(1.-t);
  if(variant==2.) c=mix(c,c.bgr,.69);
 }else if(kind==1){
  float z=p.y*.5+.5;
  float x=abs(p.x)-.45-.095*sin(6.*z);
  c=copper*n*n*core(x,.32)+brass*core(x,.018)*n;
  c*=smoothstep(.0,.17,z)*(1.-smoothstep(t-.06,t,z))*core(z-t,.41)*(1.-smoothstep(.77,1.,t));
 }else if(kind==2){
  float rot=a+1.0472*(1.-t)*(1.-t);
  float sector=mod(rot+.523599,1.047198)-.523599;
  float chamber=length(vec2(sin(sector)*r,cos(sector)*r-.62));
  float k=floor(mod(rot+.523599,6.283185)/1.047198);
  float fill=clamp(6.*t-k,0.,1.);
  c=brass*core(chamber-.155,.012)+ivory*core(chamber,.078)*fill;
  c+=copper*core(r-.84,.029)+brass*core(r-.884,.008)*smoothstep(.04,.12,abs(sector));
  c+=brass*core(r-.23,.013)*.55;
  if(variant==2.) c=mix(c,c.bgr,.67);
 }else if(kind==3){
  float z=.5-.5*p.y;
  float x=abs(p.x);
  c=(copper*core(x,.37)+brass*core(x,.105)+ivory*core(x,.025))*core(z-.24,.32);
  c*=smoothstep(.03,.27,z)*(1.-smoothstep(.56,1.,z));
  if(variant==2.) c=mix(c,c.bgr,.71);
  if(variant==3.) c+=brass*core(x-.52*z,.023)*sin(3.14159*z);
 }else{
  float shock=.19+.7*(1.-(1.-t)*(1.-t));
  float streak=pow(abs(cos(a*3.+.4)),21.);
  c=copper*core(r-shock,.095)*n+brass*streak*core(r-shock+.21,.16);
  c+=ivory*core(p.y,.014)*core(p.x,.35)+ivory*core(r,.18);
  if(variant==2.) c=mix(c,c.bgr,.68);
  c*=(1.-smoothstep(.04,1.,t))*(1.-smoothstep(.72,1.,r));
 }
 ALBEDO=c;
 ALPHA=1.;
}
"""
