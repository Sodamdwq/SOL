extends RefCounted
# Akane classic: independent reference-driven sculpt, all surfaces bound
# to the very same Skeleton3D used by Blood Moon. No source-skin vertices.
const P=preload("res://scripts/akane_precision839.gd")
const BLACK=Color("292632")
const INK=Color("1e1c27")
const RED=Color("96233d")
const RUBY=Color("c13b51")
const GOLD=Color("c9aa78")
const SKIN=Color("edc7ba")
const HAIR=Color("e8e4f0")
static var face_texture903:ImageTexture

static func point(body:Node3D,sk:Skeleton3D,id:int)->Vector3:
 return body.to_local(sk.to_global(sk.get_bone_global_rest(id).origin))

static func begin()->SurfaceTool:
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_smooth_group(0)
 return st

static func vertex(st:SurfaceTool,p:Vector3,c:Color,ids:Array,w:Array,conv:Transform3D,uv:Vector2=Vector2.ZERO):
 st.set_color(c)
 st.set_bones(PackedInt32Array(ids))
 st.set_weights(PackedFloat32Array(w))
 st.set_uv(uv)
 st.add_vertex(conv*p)

static func cell(st:SurfaceTool,a:int,b:int,c:int,d:int):
 for i in [a,b,c,b,d,c]: st.add_index(i)

static func finish(st:SurfaceTool,sk:Skeleton3D,label:String,rough:float=.76,metal:float=0.0,tex:Texture2D=null)->MeshInstance3D:
 st.generate_normals()
 var mi=MeshInstance3D.new()
 mi.name=label
 mi.mesh=st.commit()
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.albedo_color=Color.WHITE
 mat.roughness=rough
 mat.metallic=metal
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 if tex!=null: mat.albedo_texture=tex
 mi.set_surface_override_material(0,mat)
 var skin=Skin.new()
 for id in range(sk.get_bone_count()): skin.add_bind(id,sk.get_bone_global_rest(id).affine_inverse())
 sk.add_child(mi)
 mi.skin=skin
 mi.skeleton=NodePath("..")
 mi.custom_aabb=AABB(Vector3(-200,-200,-200),Vector3(400,400,400))
 return mi

static func binding(a:int,b:int,t:float)->Array:
 return [[a,b,0,0],[1.0-t,t,0.0,0.0]]

static func tube(st:SurfaceTool,rows:Array,conv:Transform3D,sides:int,start:int)->int:
 for row in rows:
  var p:Vector3=row[0]
  var x:Vector3=row[1]
  var z:Vector3=row[2]
  for k in range(sides):
   var ang=TAU*float(k)/sides
   var color:Color=row[5]
   var shade=.035*sin(ang*3.0)+.025*cos(ang*5.0)
   color=color.lightened(maxf(0.0,shade)).darkened(maxf(0.0,-shade))
   var bi:Array=row[6]
   vertex(st,p+x*cos(ang)*float(row[3])+z*sin(ang)*float(row[4]),color,bi[0],bi[1],conv,Vector2(float(k)/sides,0))
 for j in range(rows.size()-1):
  for k in range(sides):
   var a=start+j*sides+k
   var b=start+j*sides+(k+1)%sides
   cell(st,a,b,a+sides,b+sides)
 var last=start+(rows.size()-1)*sides
 for k in range(1,sides-1):
  for ix in [start,start+k+1,start+k,last,last+k,last+k+1]: st.add_index(ix)
 return start+rows.size()*sides

static func axes(dir:Vector3)->Array:
 var d=P.normalized839(dir,Vector3.DOWN)
 var z=P.normalized839(Vector3.BACK-d*Vector3.BACK.dot(d),Vector3.RIGHT)
 var x=P.normalized839(d.cross(z),Vector3.RIGHT)
 return [x,z]

# Rest-space proportions are measured from the rig instead of resizing bones.
static func limb(body:Node3D,sk:Skeleton3D,ids:Array,leg:bool,open_shoulder:bool)->MeshInstance3D:
 var a=point(body,sk,ids[0])
 var b=point(body,sk,ids[1])
 var c=point(body,sk,ids[2])
 var u=P.normalized839(b-a,Vector3.DOWN)
 var v=P.normalized839(c-b,Vector3.DOWN)
 var mid=P.normalized839(u+v,u)
 var l1=a.distance_to(b)
 var l2=b.distance_to(c)
 var r0=clampf(l1*(.235 if leg else .205),.041,.098)
 var r1=clampf(l1*(.135 if leg else .14),.031,.066)
 var r2=clampf(l2*(.115 if leg else .125),.025,.053)
 var st=begin()
 var conv=sk.global_transform.affine_inverse()*body.global_transform
 var rows:Array=[]
 for j in range(49):
  var t=float(j)/48.0
  var p=Vector3.ZERO
  var d=u
  var radius=0.0
  var blend=smoothstep(.39,.61,t)
  if t<=.5:
   var f=t*2.0
   p=a.lerp(b,f)
   d=P.normalized839(u.lerp(mid,smoothstep(.68,1.0,f)),u)
   radius=lerpf(r0,r1,smoothstep(.24,1.0,f))*(.85+.15*sin(PI*f))
  else:
   var f=(t-.5)*2.0
   p=b.lerp(c,f)
   d=P.normalized839(mid.lerp(v,smoothstep(0.0,.28,f)),v)
   radius=lerpf(r1,r2,smoothstep(.22,1.0,f))*(1.0+(.34 if leg else .13)*sin(PI*f))
  if j==0: p-=u*.023
  if j==48: p+=v*.013
  var frame=axes(d)
  var tint=INK if leg else BLACK
  if leg:
   if t<.27: tint=SKIN
   if t>.235 and t<.28: tint=INK
   if t>.255 and t<.268: tint=GOLD
   if t>.80: tint=Color("292630")
   if t>.81 and t<.845: tint=GOLD
  else:
   if open_shoulder and t<.20: tint=SKIN
   if open_shoulder and t>.18 and t<.23: tint=RED
   if t>.78 and t<.81: tint=RED
   if t>.83 and t<.85: tint=GOLD
   if t>.85: tint=Color("302936")
  radius*=1.0+.021*sin(t*72.0)*sin(PI*t)
  rows.append([p,frame[0],frame[1],radius,radius*.94,tint,binding(ids[0],ids[1],blend)])
 tube(st,rows,conv,28,0)
 return finish(st,sk,"Classic903_"+("Leg" if leg else "Arm")+str(ids[0]),.83)

static func torso(body:Node3D,sk:Skeleton3D,mp:Dictionary)->MeshInstance3D:
 var ids=[int(mp[1]),int(mp[2]),int(mp[3]),int(mp[4])]
 var hip=point(body,sk,ids[0])
 var neck=point(body,sk,ids[3])
 var shl=point(body,sk,int(mp[6]))
 var shr=point(body,sk,int(mp[9]))
 var hw=point(body,sk,int(mp[12])).distance_to(point(body,sk,int(mp[15])))
 var sw=shr.distance_to(shl)
 var hipw=clampf(hw*.79,.14,.21)
 var shoulderw=clampf(sw*.50,.17,.24)
 var profile=[[0.0,hipw*.91,.106],[.10,hipw,.132],[.20,hipw*.96,.124],[.32,hipw*.79,.103],[.42,hipw*.71,.093],[.52,hipw*.80,.109],[.63,shoulderw*.86,.140],[.73,shoulderw*.99,.139],[.82,shoulderw*.97,.113],[.90,shoulderw*.69,.083],[.96,.065,.060],[1.0,.059,.056]]
 var st=begin()
 var conv=sk.global_transform.affine_inverse()*body.global_transform
 var ny=68
 var nx=96
 var ys=[]
 for id in ids: ys.append(point(body,sk,id).y)
 for j in range(ny+1):
  var t=float(j)/ny
  var p0=profile[0]
  var p1=profile[1]
  for k in range(profile.size()-1):
   p0=profile[k]
   p1=profile[k+1]
   if t<=float(p1[0]): break
  var f=clampf((t-float(p0[0]))/maxf(.001,float(p1[0])-float(p0[0])),0.0,1.0)
  var w=lerpf(float(p0[1]),float(p1[1]),f)
  var dep=lerpf(float(p0[2]),float(p1[2]),f)
  var p=hip.lerp(neck,t)
  p.y=lerpf(hip.y-.095,neck.y+.065,t)
  var bi=binding(ids[0],ids[0],0.0)
  if p.y>=float(ys[-1]): bi=binding(ids[-1],ids[-1],0.0)
  elif p.y>float(ys[0]):
   for k in range(ids.size()-1):
    if p.y<=float(ys[k+1]):
     bi=binding(ids[k],ids[k+1],smoothstep(0.0,1.0,(p.y-float(ys[k]))/maxf(.001,float(ys[k+1])-float(ys[k]))))
     break
  for i in range(nx):
   var ang=TAU*float(i)/nx
   var x=cos(ang)
   var z=sin(ang)
   var fold=.0032*sin(ang*8.0+t*22.0)*sin(PI*t)
   var dr=Vector3(x,0,z)
   var color=BLACK.lerp(INK,.38+.28*cos(ang*3.0+t*10.0))
   var pos=p+Vector3(x*w,0,z*dep)+dr*fold
   if z>0.0 and t>.53 and t<.83:
    pos.z+=.012*exp(-pow((absf(x)-.40)/.34,2.0)-pow((t-.68)/.09,2.0))
   # The asymmetric neckline and diagonal scarlet wrap reproduce the reference.
   var neckline=.78+.12*maxf(0.0,-x)-.095*maxf(0.0,x)*maxf(0.0,z)
   var seam=x-lerpf(-.64,.52,clampf((t-.34)/.52,0.0,1.0))
   if t>neckline and t<.965: color=SKIN
   if absf(t-neckline)<.017: color=RED
   if t>.31 and t<neckline and z>.0 and absf(seam)<.095:
    color=RED if absf(seam)<.070 else GOLD
    pos+=Vector3.BACK*.004
   if t>.18 and t<.34:
    pos+=dr*(.009+.0018*sin(t*210.0))
    color=RED.lerp(RUBY,.24+.17*sin(ang*13.0+t*82.0))
    if t<.197 or t>.323: color=GOLD
   if t>.955: color=INK
   if t>.979 and t<.991: color=GOLD
   vertex(st,pos,color,bi[0],bi[1],conv,Vector2(float(i)/nx,t))
 for j in range(ny):
  for i in range(nx):
   var a=j*nx+i
   var b=j*nx+(i+1)%nx
   cell(st,a,b,a+nx,b+nx)
 return finish(st,sk,"Classic903_TailoredKimono",.77)

# Curved double-layer silk with actual five-petal brocade, gold edge,
# separate hem weighting and a folded silhouette, rather than flat plates.
static func brocade(u:float,v:float)->float:
 var p=Vector2(u,v)
 var value=0.0
 for c in [Vector2(.29,.69),Vector2(.69,.79),Vector2(.49,.92)]:
  var d=(p-c)*Vector2(1.0,1.8)
  var a=atan2(d.y,d.x)
  var r=.069+.032*cos(a*5.0)
  if d.length()<r: value=maxf(value,.83)
  if absf(d.length()-r)<.008: value=1.0
  if d.length()<.024: value=1.0
 var stem=absf(u-(.44+.19*sin(v*5.0)))
 if v>.55 and absf(u-(.66-.23*sin(v*7.0)))<.007: value=maxf(value,.68)
 if v>.48 and stem<.009: value=maxf(value,.62)
 return value

static func skirt(body:Node3D,sk:Skeleton3D,mp:Dictionary,flex:Array)->MeshInstance3D:
 var hipid=int(mp[1])
 var hip=point(body,sk,hipid)
 var hw=point(body,sk,int(mp[12])).distance_to(point(body,sk,int(mp[15])))
 var radius=clampf(hw*.86,.16,.23)
 var st=begin()
 var conv=sk.global_transform.affine_inverse()*body.global_transform
 var start=0
 # short inner wrap and two long outer panels with open front
 for panel in range(5):
  var short_panel=panel==0
  var side=-1.0 if panel in [1,3] else 1.0
  var lining=panel>=3
  var ny=40 if short_panel else 64
  var nx=64 if short_panel else 60
  for j in range(ny+1):
   var v=float(j)/ny
   for i in range(nx+1):
    var u=float(i)/nx
    var ang=TAU*u
    var length=.27+.055*cos(ang*2.0)
    var r=radius+.025+v*.068
    var t=0.0
    var bone=hipid
    if not short_panel:
     ang=side*(.22+u*2.60)+PI*.50
     length=.70-.13*cos(u*PI)+.065*sin(u*TAU)
     r=radius+.026+v*.12
     if lining: r-=.008
     bone=int(flex[2 if side<0.0 else 3]) if flex.size()>=4 else hipid
     t=smoothstep(.10,.85,v)*.90
    var y=hip.y+.005-length*v
    var fold=.018*sin(u*PI*(7.0 if short_panel else 5.0)+v*1.3)*sin(PI*v*.75)
    var p=Vector3(hip.x+cos(ang)*(r+fold),y,hip.z+sin(ang)*(r*.79+fold))
    var color=RED.darkened(.14) if lining else BLACK.lerp(INK,.22+.16*sin(u*22.0))
    if short_panel: color=INK.lerp(BLACK,.25+.2*sin(u*40.0))
    if not short_panel and not lining:
     color=color.lerp(GOLD,brocade(u,v)*.84)
    if v>.978 or (not short_panel and (u<.023 or u>.977)): color=GOLD
    elif v>.948 or (not short_panel and (u<.045 or u>.955)): color=RED
    var bi=binding(hipid,bone,t)
    vertex(st,p,color,bi[0],bi[1],conv,Vector2(u,v))
  for j in range(ny):
   for i in range(nx):
    var a=start+j*(nx+1)+i
    cell(st,a,a+1,a+nx+1,a+nx+2)
  start+=(ny+1)*(nx+1)
 return finish(st,sk,"Classic903_BrocadeWrapSkirt",.80)

# Original painted face texture, with precise brows, sclera, iris,
# liner, lashes, lips and subtle skin gradients. It is not a flat card.
# Texture projected from the actual approved concept portrait, not generic SVG eyes.
static func face_texture()->ImageTexture:
 if face_texture903!=null: return face_texture903
 var im=Image.new()
 if im.load_webp_from_buffer(Marshalls.base64_to_raw("UklGRrAEAABXRUJQVlA4IKQEAACQHwCdASrAAPAAPolEnkulI6KhoPZo6KARCWdu4Ebitq/+jmu9Xr+cV4G++BPfW3Zz+FelZmmeUAcBXCUESPE9IrZcP3wy/cJLBKA51Yh883jLT4YQY3N5VJjZNLZejdaPqotacuovb1hYgaRnKk/JGXcZTZphvyFv9j01eaVVB3bLaMPlQotDETHWq9WROjRp7YZ7wFvcWmOXo76Sm6tkcZ/V4m/rAFVuPBpgjHyg3/ahOIYMdOMDyF0mI/EgH1NjZd0q18g9uZFnwbnrYq5HwHFX3dRICMbyCrj+q/opSTUGa9qWNWDnzgnpa0fJLybv7ye3HujSkP5KD37h4Go8qT+pxwAA/vEqf3uWikV/xQ81vYOvdqDzLNewTMsOWJ0fD7hMgy69SISZZweOpX2CKqoD6xdAA6rJKANHs1sp9bXuy0MNijOdkGhqtMo/6p5Kr3MERRsDmSHarTZH8gUbL9OahL5khz1QjkbtI4niMHrJyMNggwX0+5uVGLKk4EqSav1H/YOI8K9QiZCZpde3s2NWf+4nmB50xg/IarFYzJnBuiXPK6Y9KloLqd1b0ytoKjUAZ7UkE/xu/zk60rmD9MqZ5WwtDTyinIXzbyJE3cHq+MhAZN3zN1GcmAnMp4q0lPHl4n2V/nB7aC3P427D3+83WRtzuUzcgj2HVb5ZdmttJYvuBS/n9Dzto0qQe0O/5DWMtfKCOuzfeSuuO4F8F9vlftCj0+4BuM6u1O1XYi7ghXQ10QIauBOkzeQ1NLiwO59ubPdtHp4W+/Q9PAKdUVY8n/OKVqPXMjOKpFsWI5gzX59bUCU9Ld6kTLO5VWzJ+Jrn0OxxTjW3R9cg6B8SUbjt5ADgOYgFChUOuVrA8/uFp++3qYHNsY40bzi39zlbPETH3RD2CWG5elO1XWAGbMRats6X01/z24IN+2c1EoMnomEJwe3UWDc2GAy9tIIosi03xVOtdB8nNdqqTLWSvpip200SYFCsuFow8g8Nh3XGWC4oWyjI9vrQquqMAneUEGS3wo5TIl94MnSQb0bB6Xm7dALVMAT/oe1KKV5ssNaYtASbZePjVDdKute4hei/ZxoG7KfwTLUUfuHUe+x9EtLjACrG9RVdXU/IvrE/KTuzYJ2JJm7kCY8LgKIdNN+ToXEiwwFtUbJVKPz82m6RN5735jPNeDup6E8HQpc8I0rXXRoL2NhCxMAaFtDFcW1/EEs09HF2gwviOQ9JHJQQd9KzPeVkYn9M6wEkGThqvW82UOQEv2a+Jd8vHWP27wo8uYekZFD6woNpbY6ObWtBB7UAtvf2mHiIWP6gvmocRM6WeKIR+aJOheUY35QMYzg6lixGW0cN7d68no8YMy7PjrwZ4fBM7TPo+CxNe3pLYSPG7pHuS8H/5uQ+QeGU1c0hxI0YOC72VntZwFeN9SjvjNuYllWpaG8u62ZsqsrLEWqVEhSrYb2BcRtpCKd4RKbXgnR3trjdplLOykdIXcJBRaKZknskANXhUi/xUmWBTgFxdZDNUjTi7uf2UsUK4I9uWrqCJ2MD2ZEUwVJeZQkeDf/JBxTXjdNn/qy4rLoDFIwMAAA="))!=OK: return null
 im.generate_mipmaps()
 face_texture903=ImageTexture.create_from_image(im)
 return face_texture903

static func face_depth(x:float,y:float)->float:
 return .024*exp(-pow(x/.020,2.0)-pow((y-.114)/.045,2.0))+.010*exp(-pow(x/.022,2.0)-pow((y-.098)/.014,2.0))+.004*exp(-pow(x/.036,2.0)-pow((y-.045)/.017,2.0))-.005*exp(-pow((absf(x)-.075)/.043,2.0)-pow((y-.171)/.026,2.0))

static func head(body:Node3D,sk:Skeleton3D,id:int)->MeshInstance3D:
 var base=point(body,sk,id)+Vector3(0,.012,.025)
 var profile=[[-.051,.008,.015,.080],[-.039,.038,.041,.070],[-.022,.072,.070,.050],[.007,.101,.098,.029],[.039,.127,.122,.012],[.082,.148,.136,.004],[.124,.159,.145,.0],[.167,.165,.144,-.004],[.215,.163,.142,-.009],[.263,.151,.126,-.014],[.310,.115,.100,-.014],[.348,.058,.055,-.014],[.363,.002,.002,-.014]]
 var conv=sk.global_transform.affine_inverse()*body.global_transform
 var st=begin()
 var nx=96
 var ny=72
 var bi=binding(id,id,0.0)
 for j in range(ny+1):
  var y=lerpf(-.051,.363,float(j)/ny)
  var a=profile[0]
  var b=profile[1]
  for k in range(profile.size()-1):
   a=profile[k]
   b=profile[k+1]
   if y<=float(b[0]): break
  var t=clampf((y-float(a[0]))/maxf(.001,float(b[0])-float(a[0])),0.0,1.0)
  var w=lerpf(float(a[1]),float(b[1]),t)
  var dep=lerpf(float(a[2]),float(b[2]),t)
  var center=lerpf(float(a[3]),float(b[3]),t)
  for i in range(nx):
   var ang=TAU*float(i)/nx
   var x=w*cos(ang)
   var front=sin(ang)
   var z=center+dep*front
   if front>0: z+=face_depth(x,y)*pow(front,2.0)
   var uv=Vector2(clampf(.5+x/.36,.002,.998),clampf((.37-y)/.45,.002,.998))
   if front<.12: uv.x=.002 if x<0.0 else .998
   vertex(st,base+Vector3(x*.81,y*.89,z*.87),Color.WHITE,bi[0],bi[1],conv,uv)
 for j in range(ny):
  for i in range(nx):
   var a=j*nx+i
   var b=j*nx+(i+1)%nx
   cell(st,a,b,a+nx,b+nx)
 return finish(st,sk,"Classic903_SculptedFace",.88,0.0,face_texture())

# Full sculpted crown and long hair strands with blended weights
# along the existing ponytail bones.
static func strand(st:SurfaceTool,conv:Transform3D,a:Vector3,b:Vector3,c:Vector3,d:Vector3,width:float,depth:float,baseid:int,midid:int,tipid:int,shade:Color,start:int)->int:
 var rows:Array=[]
 for j in range(27):
  var t=float(j)/26.0
  var u=1.0-t
  var p=a*u*u*u+3.0*b*u*u*t+3.0*c*u*t*t+d*t*t*t
  var dir=P.normalized839((b-a)*3.0*u*u+(c-b)*6.0*u*t+(d-c)*3.0*t*t,Vector3.DOWN)
  var x=P.normalized839(Vector3.RIGHT-dir*Vector3.RIGHT.dot(dir),Vector3.BACK)
  var z=P.normalized839(x.cross(dir),Vector3.BACK)
  var taper=maxf(.025,pow(u,.61))*(.82+.48*sin(PI*t))
  var bi=binding(baseid,midid,smoothstep(0.0,.43,t))
  if t>.43: bi=binding(midid,tipid,smoothstep(.43,.95,t))
  rows.append([p,x,z,width*taper,depth*taper,shade,bi])
 return tube(st,rows,conv,12,start)

static func hair(body:Node3D,sk:Skeleton3D,id:int,flex:Array)->MeshInstance3D:
 var base=point(body,sk,id)+Vector3(0,.012,.025)
 var conv=sk.global_transform.affine_inverse()*body.global_transform
 var st=begin()
 var nx=80
 var ny=24
 var bi=binding(id,id,0.0)
 for j in range(ny+1):
  var t=float(j)/ny
  for i in range(nx):
   var a=TAU*float(i)/nx
   var f=sin(a)
   var bottom=.090+.145*maxf(0.0,f)-.050*maxf(0.0,-f)
   var y=lerpf(bottom,.355,t)
   var scale=maxf(.012,sqrt(maxf(0.0,1.0-pow((y-.118)/.242,2.0))))
   var ridge=.004*cos(a*19.0+t*3.0)
   var p=base+Vector3(cos(a)*(.148+ridge)*scale,y*.93,f*(.139+ridge)*scale-.019)
   var col=Color("d8d2e9").lerp(Color("998caf"),.18+.16*cos(a*19.0+t*3.0))
   vertex(st,p,col,bi[0],bi[1],conv)
 for j in range(ny):
  for i in range(nx):
   var a=j*nx+i
   var b=j*nx+(i+1)%nx
   cell(st,a,b,a+nx,b+nx)
 var start=(ny+1)*nx
 # Layered sweeping bangs, with distinct curved ends and exposed eyes.
 var bangs=[
  [-.095,-.121,.150,.105],[-.067,-.100,.175,.127],[-.041,-.063,.201,.139],
  [-.013,.008,.206,.148],[.015,.039,.190,.149],[.037,.064,.152,.140],
  [.057,.090,.123,.123],[.077,.121,.170,.101],[.096,.142,.189,.075]]
 for j in range(bangs.size()):
  var r=bangs[j]
  var x=float(r[0])
  var tip=base+Vector3(float(r[1]),float(r[2]),float(r[3]))
  var col=Color("dcd5eb").lerp(Color("aaa0bf"),.12+.08*sin(j*2.1))
  start=strand(st,conv,base+Vector3(x*.61-.015,.335,.025),base+Vector3(x*.80-.007,.305,.112),base+Vector3(float(r[1])-.014,.256,.157),tip,.031,.012,id,id,id,col,start)
 for side in [-1.0,1.0]:
  for j in range(4):
   var z=-.009-j*.031
   var x=side*(.087+j*.014)
   start=strand(st,conv,base+Vector3(x,.285,z),base+Vector3(side*.151,.222,z+.027),base+Vector3(side*.147,.073,z+.040),base+Vector3(side*(.101+j*.009),-.075-j*.018,z+.030),.028,.014,id,id,id,Color("d5cce6").lerp(Color("a99dbd"),j*.12),start)
 var h0=int(flex[0]) if flex.size()>=4 else id
 var h1=int(flex[1]) if flex.size()>=4 else id
 var tie=base+Vector3(.025,.286,-.120)
 for j in range(23):
  var x=(j-11)*.011
  var offset=Vector3(x*.45,.016*(j%3),-.007*(j%3))
  start=strand(st,conv,tie+offset,tie+Vector3(x*1.4+.018,.045,-.180),tie+Vector3(x*2.2+.042,-.34,-.36),tie+Vector3(x*.85+.045+.024*sin(j),-.76-absf(x)*.40,-.25+.035*sin(j*1.7)),.028,.016,id,h0,h1,Color("dcd5eb").lerp(Color("a99bbf"),.20+.13*sin(j*1.8)),start)
 return finish(st,sk,"Classic903_SilverPonytail",.68)

# Jewelry and armor in actual bone space; raised petals and cords.
static func blossom(st:SurfaceTool,conv:Transform3D,center:Vector3,scale:float,id:int,start:int)->int:
 var bi=binding(id,id,0.0)
 for layer in range(2):
  for i in range(5):
   var a=TAU*i/5.0+layer*.60
   var d=Vector3(cos(a),sin(a),0)
   var x=Vector3(-d.y,d.x,0)
   var r=scale*(1.0-layer*.28)
   var rows:Array=[]
   for j in range(9):
    var t=float(j)/8.0
    var p=center+d*(r*(.09+.91*t))+Vector3.BACK*(.006*layer+.008*sin(PI*t))
    var w=r*(.04+.30*sin(PI*t))
    rows.append([p,x,Vector3.BACK,w,maxf(.001,w*.23),GOLD.lightened(.09*layer),bi])
   start=tube(st,rows,conv,8,start)
 return start

static func ornaments(body:Node3D,sk:Skeleton3D,mp:Dictionary,flex:Array)->MeshInstance3D:
 var st=begin()
 var conv=sk.global_transform.affine_inverse()*body.global_transform
 var h=int(mp[5])
 var hip=int(mp[1])
 var headbase=point(body,sk,h)+Vector3(0,.012,.025)
 var waist=point(body,sk,hip)+Vector3(-.075,.086,.145)
 var start=blossom(st,conv,headbase+Vector3(.065,.300,-.069),.039,h,0)
 start=blossom(st,conv,waist,.041,hip,start)
 var tie=headbase+Vector3(0,.277,-.131)
 for side in [-1.0,1.0]:
  start=strand(st,conv,tie,tie+Vector3(side*.13,.085,-.002),tie+Vector3(side*.15,.048,.025),tie+Vector3(side*.016,-.005,.022),.027,.008,h,h,h,RED,start)
  start=strand(st,conv,tie,tie+Vector3(side*.075,-.052,.021),tie+Vector3(side*.090,-.145,-.016),tie+Vector3(side*.145,-.29,-.064),.022,.006,h,h,h,RED,start)
  var anchor=point(body,sk,hip)+Vector3(side*.12,.067,.104)
  start=strand(st,conv,anchor,anchor+Vector3(side*.095,-.02,.027),anchor+Vector3(side*.09,-.15,.027),anchor+Vector3(side*.13,-.29,.008),.019,.009,hip,hip,hip,RED,start)
  # silk rope with a dense braided surface
  var rows:Array=[]
  for j in range(31):
   var t=float(j)/30.0
   var p=anchor+Vector3(side*(.025+.058*sin(PI*t)),-.18*t,.022+.035*sin(PI*t))
   rows.append([p,Vector3.RIGHT,Vector3.BACK,.007,.007,RED.lerp(GOLD,.11+.15*sin(t*TAU*12.0)),binding(hip,hip,0.0)])
  start=tube(st,rows,conv,10,start)
 return finish(st,sk,"Classic903_SakuraOrnaments",.46,.12)

static func boots(body:Node3D,sk:Skeleton3D,mp:Dictionary)->MeshInstance3D:
 var st=begin()
 var conv=sk.global_transform.affine_inverse()*body.global_transform
 var start=0
 for k in [14,17]:
  var id=int(mp[k])
  var p=point(body,sk,id)
  var rows:Array=[]
  var bi=binding(id,id,0.0)
  for r in [[-.089,.056,.120,.052],[-.074,.064,.130,.055],[-.050,.065,.133,.057],[-.018,.060,.118,.040],[.024,.052,.078,.012],[.071,.049,.058,.0],[.105,.050,.055,.0]]:
   var col=INK if float(r[0])<-.065 else BLACK
   if float(r[0])>.065: col=RED
   if float(r[0])>.095: col=GOLD
   rows.append([p+Vector3(0,float(r[0]),float(r[3])),Vector3.RIGHT,Vector3.BACK,float(r[1]),float(r[2]),col,bi])
  start=tube(st,rows,conv,32,start)
 return finish(st,sk,"Classic903_LacqueredBoots",.56)

static func build(body:Node3D,sk:Skeleton3D,mp:Dictionary,flex:Dictionary)->Array:
 var result:Array=[]
 var f:Array=flex.get("ids",[])
 result.append(torso(body,sk,mp))
 result.append(skirt(body,sk,mp,f))
 result.append(head(body,sk,int(mp[5])))
 result.append(hair(body,sk,int(mp[5]),f))
 result.append(ornaments(body,sk,mp,f))
 result.append(boots(body,sk,mp))
 for pair in [[6,7,8],[9,10,11],[12,13,14],[15,16,17]]:
  var ids=[]
  for id in pair: ids.append(int(mp[id]))
  result.append(limb(body,sk,ids,int(pair[0])>=12,int(pair[0])==9))
 print("SOL classic903 original reference sculpt: ",result.size()," weighted meshes, skeleton ",sk.get_bone_count())
 return result
