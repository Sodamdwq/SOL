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
 var r0=clampf(l1*(.255 if leg else .23),.045,.107)
 var r1=clampf(l1*(.16 if leg else .155),.033,.075)
 var r2=clampf(l2*(.14 if leg else .14),.026,.059)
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
   radius=lerpf(r1,r2,smoothstep(.22,1.0,f))*(1.0+.15*sin(PI*f))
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
 var hipw=clampf(hw*.83,.15,.22)
 var shoulderw=clampf(sw*.53,.17,.25)
 var profile=[[0.0,hipw*.90,.106],[.10,hipw,.132],[.20,hipw*.99,.132],[.32,hipw*.80,.108],[.42,hipw*.75,.105],[.52,hipw*.83,.115],[.63,shoulderw*.88,.145],[.73,shoulderw,.142],[.82,shoulderw*.97,.120],[.90,shoulderw*.69,.094],[.96,.079,.075],[1.0,.069,.068]]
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
  var r=.088+.034*cos(a*5.0)
  if d.length()<r: value=maxf(value,.83)
  if absf(d.length()-r)<.008: value=1.0
  if d.length()<.024: value=1.0
 var stem=absf(u-(.44+.19*sin(v*5.0)))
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
  var ny=34 if short_panel else 44
  var nx=44 if short_panel else 32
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
     length=.67-.115*cos(u*PI)+.045*sin(u*TAU)
     r=radius+.026+v*.12
     if lining: r-=.008
     bone=int(flex[2 if side<0.0 else 3]) if flex.size()>=4 else hipid
     t=smoothstep(.10,.85,v)*.90
    var y=hip.y+.005-length*v
    var fold=.014*sin(u*PI*(7.0 if short_panel else 5.0)+v*1.3)*sin(PI*v*.75)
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
static func face_texture()->ImageTexture:
 if face_texture903!=null: return face_texture903
 var svg="""<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1280" viewBox="0 0 512 640">
 <defs><radialGradient id="skin"><stop stop-color="#f8d8ca"/><stop offset="1" stop-color="#e1b4aa"/></radialGradient><radialGradient id="blush"><stop stop-color="#c66b79" stop-opacity=".38"/><stop offset="1" stop-color="#c66b79" stop-opacity="0"/></radialGradient><linearGradient id="iris" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#301c31"/><stop offset=".5" stop-color="#a62245"/><stop offset="1" stop-color="#ed6a78"/></linearGradient><linearGradient id="white" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#b9a4b1"/><stop offset=".5" stop-color="#fff4ee"/></linearGradient><linearGradient id="lip" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#985265"/><stop offset="1" stop-color="#e3a3a0"/></linearGradient><clipPath id="eye"><path d="M95 309 Q121 280 154 282 Q185 283 204 307 Q181 324 155 326 Q118 326 95 309Z"/></clipPath><g id="leftEye"><path d="M92 308 Q121 276 153 279 Q187 280 207 307 Q181 331 154 330 Q115 329 92 308Z" fill="#4b2f3d"/><path d="M95 309 Q121 280 154 282 Q185 283 204 307 Q181 324 155 326 Q118 326 95 309Z" fill="url(#white)"/><g clip-path="url(#eye)"><ellipse cx="151" cy="304" rx="23" ry="26" fill="#4e2238"/><ellipse cx="151" cy="305" rx="20" ry="23" fill="url(#iris)"/><ellipse cx="151" cy="302" rx="9" ry="18" fill="#24172a"/><ellipse cx="143" cy="294" rx="6" ry="5" fill="#fff4e8"/><circle cx="162" cy="315" r="2.5" fill="#f5c5c2"/></g><path d="M90 304 Q119 270 153 278 Q188 278 209 306 L199 302 Q180 286 154 287 Q121 286 95 312Z" fill="#362331"/><path d="M94 306 L81 292 Q97 301 111 293Z" fill="#362331"/><path d="M105 270 Q137 251 189 269 Q146 260 105 275Z" fill="#857386"/><path d="M113 334 Q150 345 190 331" fill="none" stroke="#c18d96" stroke-width="2" opacity=".45"/></g></defs>
 <rect width="512" height="640" fill="url(#skin)"/><ellipse cx="115" cy="370" rx="90" ry="70" fill="url(#blush)"/><ellipse cx="397" cy="370" rx="90" ry="70" fill="url(#blush)"/>
 <use href="#leftEye"/><use href="#leftEye" transform="translate(512 0) scale(-1 1)"/>
 <path d="M240 389 Q256 398 272 389" fill="none" stroke="#b67879" stroke-width="3" opacity=".65"/><ellipse cx="242" cy="391" rx="4" ry="2" fill="#a96b71"/><ellipse cx="270" cy="391" rx="4" ry="2" fill="#a96b71"/>
 <path d="M218 458 Q237 448 249 451 Q256 454 263 451 Q276 448 294 458 Q275 469 256 471 Q238 468 218 458Z" fill="url(#lip)"/><path d="M219 458 Q256 462 293 458" stroke="#864c60" stroke-width="1.6" fill="none"/><path d="M243 466 Q255 470 269 465" fill="none" stroke="#f2c1b7" stroke-width="2" opacity=".65"/></svg>"""
 var im=Image.new()
 if im.load_svg_from_string(svg)!=OK: return null
 face_texture903=ImageTexture.create_from_image(im)
 return face_texture903

static func face_depth(x:float,y:float)->float:
 return .031*exp(-pow(x/.021,2.0)-pow((y-.105)/.045,2.0))+.009*exp(-pow(x/.026,2.0)-pow((y-.082)/.016,2.0))+.006*exp(-pow(x/.042,2.0)-pow((y-.039)/.018,2.0))-.007*exp(-pow((absf(x)-.073)/.043,2.0)-pow((y-.170)/.027,2.0))

static func head(body:Node3D,sk:Skeleton3D,id:int)->MeshInstance3D:
 var base=point(body,sk,id)+Vector3(0,.012,.025)
 var profile=[[-.051,.012,.018,.070],[-.039,.055,.049,.061],[-.022,.098,.075,.044],[.007,.126,.105,.028],[.039,.145,.125,.014],[.082,.158,.138,.004],[.124,.164,.145,.0],[.167,.165,.144,-.004],[.215,.163,.142,-.009],[.263,.151,.126,-.014],[.310,.115,.100,-.014],[.348,.058,.055,-.014],[.363,.002,.002,-.014]]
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
   vertex(st,base+Vector3(x*.94,y*.91,z*.94),Color.WHITE,bi[0],bi[1],conv,uv)
 for j in range(ny):
  for i in range(nx):
   var a=j*nx+i
   var b=j*nx+(i+1)%nx
   cell(st,a,b,a+nx,b+nx)
 return finish(st,sk,"Classic903_SculptedFace",.83,0.0,face_texture())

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
   var p=base+Vector3(cos(a)*(.165+ridge)*scale,y, f*(.151+ridge)*scale-.018)
   var col=HAIR.lerp(Color("b6adca"),.13+.11*cos(a*19.0+t*3.0))
   vertex(st,p,col,bi[0],bi[1],conv)
 for j in range(ny):
  for i in range(nx):
   var a=j*nx+i
   var b=j*nx+(i+1)%nx
   cell(st,a,b,a+nx,b+nx)
 var start=(ny+1)*nx
 for j in range(9):
  var x=(j-4)*.031
  var tip=base+Vector3(x+.030,.178+.047*absf(x)/.124+.023*sin(j*.8),.152-absf(x)*.31)
  start=strand(st,conv,base+Vector3(x*.38-.039,.350,.019),base+Vector3(x*.80-.018,.328,.121),base+Vector3(x+.018,.270,.178),tip,.040,.014,id,id,id,HAIR if j%3!=0 else Color("c8bed8"),start)
 for side in [-1.0,1.0]:
  for j in range(4):
   var z=-.013-j*.037
   start=strand(st,conv,base+Vector3(side*(.095+j*.016),.303,z),base+Vector3(side*.171,.241,z+.012),base+Vector3(side*.170,.092,z+.018),base+Vector3(side*(.139+j*.01),-.08-j*.022,z-.018),.032,.017,id,id,id,HAIR if j<2 else Color("c1b9d2"),start)
 var h0=int(flex[0]) if flex.size()>=4 else id
 var h1=int(flex[1]) if flex.size()>=4 else id
 var tie=base+Vector3(0,.277,-.131)
 for j in range(17):
  var x=(j-8)*.013
  var offset=Vector3(x*.45,.016*(j%3),-.007*(j%3))
  start=strand(st,conv,tie+offset,tie+Vector3(x*1.4,.062,-.203),tie+Vector3(x*2.1,-.34,-.47),tie+Vector3(x*.76+.018*sin(j),-.83-absf(x)*.35,-.31),.033,.017,id,h0,h1,HAIR.lerp(Color("bfb6d2"),.16+.15*sin(j*1.8)),start)
 return finish(st,sk,"Classic903_SilverPonytail",.53)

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
 var waist=point(body,sk,hip)+Vector3(0,.086,.145)
 var start=blossom(st,conv,headbase+Vector3(-.045,.278,-.111),.047,h,0)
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
  for r in [[-.089,.064,.128,.055],[-.074,.073,.137,.059],[-.050,.075,.140,.061],[-.018,.071,.124,.040],[.024,.063,.086,.012],[.071,.059,.065,.0],[.105,.060,.062,.0]]:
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
