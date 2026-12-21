extends RefCounted
# Local +Z is the attack axis. The floor and weapon passes share a shader.
static var shader970:Shader
static func layer(parent,kind,radius,y):
 if shader970==null:
  shader970=Shader.new()
  shader970.code="""
shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, cull_disabled;
uniform int kind;
uniform float phase;
uniform float side=1.0;
varying vec2 local_pos;
void vertex(){local_pos=VERTEX.xz;}
float glow(float x,float width){return exp2(-abs(x)/width);}
float rays(float angle,float count){return max(0.0,cos(angle*count));}
void fragment(){
 vec2 p=local_pos;
 float r=length(p);
 float a=atan(p.x*side,p.y+0.00001);
 float t=clamp(phase,0.0,1.0);
 vec3 gold=vec3(1.0,0.57,0.135);
 vec3 blue=vec3(0.055,0.33,1.0);
 vec3 white=vec3(0.9,0.98,1.0);
 vec3 light=vec3(0.0);
 if(kind==0 || kind==1){
  float arc=kind==0?1.5708:1.12;
  float f=a/(2.0*arc)+0.5;
  float head=mix(-0.08,1.23,smoothstep(0.0,0.72,t));
  float d=head-f;
  float mask=smoothstep(0.0,0.055,f)*(1.0-smoothstep(0.93,1.0,f));
  float trail=smoothstep(-0.055,0.0,d)*exp2(-max(d,0.0)*2.3);
  float w=max(0.001,1.0-r);
  float streak=pow(rays(w+0.04*sin(3.0*a+t*4.0),105.0),5.0);
  light=blue*glow(w,0.135)*(0.68+streak*0.38)+gold*glow(r-0.986,0.011)*1.65+white*glow(r-0.961,0.012);
  light*=mask*trail*(1.0-smoothstep(0.86,1.0,t))*(1.0-smoothstep(0.995,1.0,r));
  light+=white*glow(r-0.96,0.04)*glow(d,0.037)*mask;
 }else if(kind==2){
  float z=p.y;
  float tip=smoothstep(0.0,0.19,t);
  float w=abs(p.x);
  float ray=glow(w,0.024)*1.2+glow(w,0.006);
  light=white*ray+blue*glow(w,0.075)+gold*glow(w-0.098*max(0.0,tip-z),0.006);
  light*=smoothstep(0.025,0.16,z)*(1.0-smoothstep(tip-0.02,tip,z))*(1.0-smoothstep(0.23,1.0,t));
 }else if(kind==3 || kind==4){
  bool banner=kind==4;
  float pulse=banner?fract(4.0*t):t;
  float crest=1.0-pow(1.0-pulse,3.0);
  float edge=glow(r-crest,0.014);
  float dust=pow(rays(a+0.012*sin(25.0*r),48.0),9.0)*glow(r-crest+0.082,0.063);
  light=(blue*glow(r-crest,0.09)+white*edge+gold*dust)*(1.0-smoothstep(0.35,1.0,pulse));
  if(banner){
   float petal=pow(rays(a,4.0),12.0);
   float star=0.14+0.48*petal+0.15*pow(rays(a,8.0),14.0);
   float trim=glow(r-0.949+0.033*pow(rays(a,12.0),15.0),0.0036);
   light*=t<0.25?1.15:0.26;
   light+=gold*(0.65*trim+0.52*glow(r-star,0.006)+glow(r-0.995,0.004));
   light+=blue*(0.12+0.13*petal+0.25*glow(r-0.92,0.066));
   light+=white*glow(r-0.966,0.018)*pow(rays(a-t*2.6,4.0),18.0);
   light*=1.0-smoothstep(0.94,1.0,t);
  }else{
   light+=gold*glow(r-0.99,0.008)*(1.0-smoothstep(0.4,1.0,t));
  }
  light*=1.0-smoothstep(0.997,1.0,r);
 }else if(kind==5){
  float x=abs(p.x);
  float z=-p.y;
  float rail=x-0.235-0.048*sin(z*3.3+t*4.0);
  light=blue*glow(rail,0.08)+gold*glow(rail-0.031,0.009)+white*glow(rail+0.024,0.013);
  light*=smoothstep(-0.12,0.07,z)*(1.0-smoothstep(0.1,1.0,z))*(1.0-smoothstep(0.78,1.0,t));
 }else{
  float x=abs(p.x);
  float z=abs(p.y);
  light=gold*glow(r,0.21)+white*(glow(x,0.027)*glow(z,0.29)+glow(z,0.016)*glow(x,0.46));
  light+=blue*glow(r-0.45,0.082)*pow(rays(a,8.0),12.0);
  light*=1.0-smoothstep(0.68,1.0,r);
 }
 ALBEDO=light;
 ALPHA=1.0;
}"""
 var mesh=PlaneMesh.new()
 mesh.size=Vector2(2.,2.)
 var mat=ShaderMaterial.new()
 mat.shader=shader970
 mat.set_shader_parameter("kind",kind)
 var n=MeshInstance3D.new()
 n.mesh=mesh
 n.material_override=mat
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 n.position.y=y
 n.scale=Vector3.ONE*radius
 parent.add_child(n)
 return mat

static var silk970:ShaderMaterial
static func standard(parent):
 if silk970==null:
  var shader=Shader.new()
  shader.code="""
shader_type spatial;
render_mode cull_disabled,unshaded;
varying float fold;
void vertex(){
 float u=UV.x;
 float wave=u*8.0-TIME*5.3+UV.y*0.9;
 fold=sin(wave);
 VERTEX.z+=u*(fold*.17+.05*sin(wave*1.8));
 VERTEX.y+=u*(.08*cos(wave)+.09*sin(TIME*3.5)-.09);
 VERTEX.x-=.32*(1.0-abs(2.0*UV.y-1.0))*u*u;
}
void fragment(){
 vec2 p=abs(UV-vec2(.395,.50));
 float crest=1.0-smoothstep(.011,.015,p.x*p.y+.045*length(p));
 float edge=min(min(UV.x,1.0-UV.x),min(UV.y,1.0-UV.y));
 float hem=1.0-smoothstep(.032,.042,edge);
 float seam=1.0-smoothstep(.004,.011,abs(edge-.071));
 vec3 silk=mix(vec3(.012,.038,.26),vec3(.034,.19,.79),UV.y);
 ALBEDO=mix(silk,vec3(1.,.65,.14),max(max(hem,seam),crest))*(.84+.18*fold);
}"""
  silk970=ShaderMaterial.new()
  silk970.shader=shader
 var cloth=MeshInstance3D.new()
 var flag=QuadMesh.new()
 flag.size=Vector2(1.62,1.02)
 flag.subdivide_width=23
 flag.subdivide_depth=7
 cloth.position=Vector3(.81,-.51,0.)
 cloth.mesh=flag
 cloth.material_override=silk970
 cloth.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(cloth)
