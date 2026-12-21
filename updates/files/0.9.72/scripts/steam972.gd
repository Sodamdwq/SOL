extends RefCounted
const RADIUS=1.8
const LIFE=1.5
const SIGHT=2.5
static var shader:Shader
static var patch:PlaneMesh
static func create(world,p):
 if shader==null:
  patch=PlaneMesh.new()
  patch.size=Vector2.ONE*RADIUS*2.2
  shader=Shader.new()
  shader.code="""
shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never;
uniform float age;
uniform float seed;
uniform float height;
float hash2(vec2 p){
 vec3 q=fract(p.xyx*vec3(.1031,.1030,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
float vapor(vec2 p){
 vec2 i=floor(p),f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(hash2(i),hash2(i+vec2(1.,0.)),f.x),mix(hash2(i+vec2(0.,1.)),hash2(i+vec2(1.)),f.x),f.y);
}
void vertex(){
 VERTEX.y+=height*(.55+age*.84+.11*sin(VERTEX.x*3.+age*5.+seed));
}
void fragment(){
 vec2 p=(UV-.5)*2.2;
 float r=length(p);
 vec2 q=p*2.6+vec2(seed+height*7.,-age*1.17);
 q+=vec2(vapor(q+age),vapor(q.yx-age))*.89;
 float cloud=vapor(q)*.59+vapor(q*2.4+age)*.28+vapor(q*5.7-age)*.13;
 float edge=1.-smoothstep(.74,1.05,r+(cloud-.5)*.22+height*.16);
 float density=smoothstep(.13,.78,cloud);
 float warmth=(1.-smoothstep(.0,.42,age))*(1.-r);
 ALBEDO=mix(vec3(.38,.59,.70),vec3(.91,.98,1.),density)+vec3(.42,.08,.0)*max(0.,warmth);
 ALPHA=edge*(.18+.54*density)*(1.-.53*height)*(.22+.78*smoothstep(0.,.10,age))*(1.-smoothstep(.74,1.,age));
}"""
 var node=Node3D.new()
 world.add_child(node)
 node.global_position=p+Vector3.UP*.15
 for j in 3:
  var sheet=MeshInstance3D.new()
  sheet.mesh=patch
  sheet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var mat=ShaderMaterial.new()
  mat.shader=shader
  mat.render_priority=4+j
  mat.set_shader_parameter("height",j*.5)
  mat.set_shader_parameter("seed",p.x*.53+p.z*.77)
  sheet.material_override=mat
  node.add_child(sheet)
 return node
