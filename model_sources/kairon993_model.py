import bpy, math, os
from mathutils import Vector
from math import pi,sin,cos
from collections import defaultdict
from pathlib import Path
OUTPUT=Path(os.environ.get("SOL_MODEL_OUTPUT",str(Path.cwd()/"kairon993_build")))
OUTPUT.mkdir(parents=True,exist_ok=True)
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
s=bpy.context.scene
def gam(p):return (p[0],-p[2],p[1])
def lin(v):return v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4
def mat(n,c,metal=0,rough=.55,em=0):
 m=bpy.data.materials.new(n);m.use_nodes=True
 c=tuple(lin(int(c[i:i+2],16)/255) for i in (0,2,4))
 m.diffuse_color=(*c,1)
 p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*c,1);p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough
 if em:
  p.inputs['Emission Color'].default_value=(*c,1);p.inputs['Emission Strength'].default_value=em
 return m
steel=mat('Frost tempered steel','d4dbe9',.36,.43)
edge=mat('Polished steel bevel','f3f2fa',.32,.39)
blue=mat('Midnight enamel','243d8a',.23,.48)
blue2=mat('Cobalt enamel highlights','4264bc',.26,.44)
dark=mat('Blackened iron joints','344056',.32,.6)
leather=mat('Charcoal padded gambeson','202936',.05,.78)
gold=mat('Pale antique brass','d7ad62',.49,.39)
goldhi=mat('Gilded bevel','f4d697',.42,.37)
cloth=mat('Woven midnight blue','203a99',.0,.81)
skin=mat('Warm porcelain','ecc0af',.0,.67)
skinsh=mat('Jaw and cheek shadow','bb8581',0,.7)
hair=mat('Ash silver hair','aaa4c1',.04,.53)
hairhi=mat('Silver streaks','cbc5dd',.03,.48)
hairsh=mat('Hair shadow','726d8e',.04,.61)
eyes=mat('Deep slate iris','243d4e',.07,.55)
black=mat('Eye and mouth shadows','51404a',0,.68)
gem=mat('Glacier enamel','79c8e2',.38,.26,.14)
pieces=defaultdict(list);nodes={}
def pivot(n,p,loc):
 o=bpy.data.objects.new(n,None);s.collection.objects.link(o)
 if p:o.parent=nodes[p]
 o.location=gam(loc);nodes[n]=o;return o
def mesh(n,p,v,f,m,bevel=0,smooth=False):
 me=bpy.data.meshes.new(n);me.from_pydata([gam(x) for x in v],[],f);me.update()
 o=bpy.data.objects.new(n,me);s.collection.objects.link(o);o.parent=nodes[p];me.materials.append(m)
 bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
 bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.normals_make_consistent(inside=False);bpy.ops.object.mode_set(mode='OBJECT')
 if bevel:
  mod=o.modifiers.new('Forged edge bevel','BEVEL');mod.width=bevel;mod.segments=2;mod.limit_method='ANGLE';mod.angle_limit=.34;mod.affect='EDGES'
  bpy.ops.object.modifier_apply(modifier=mod.name)
  mod=o.modifiers.new('Face weighted normals','WEIGHTED_NORMAL');mod.keep_sharp=True;mod.weight=45
  bpy.ops.object.modifier_apply(modifier=mod.name)
 if smooth:
  for poly in o.data.polygons:poly.use_smooth=True
 pieces[p].append(o);return o
def box(n,p,c,dim,m,b=.008):
 x,y,z=c;dx,dy,dz=[a/2 for a in dim]
 v=[(x+i*dx,y+j*dy,z+k*dz) for k in (-1,1) for j in (-1,1) for i in (-1,1)]
 return mesh(n,p,v,[(0,2,3,1),(4,5,7,6),(0,1,5,4),(2,6,7,3),(0,4,6,2),(1,3,7,5)],m,b)
def loft(n,p,rows,m,segments=10,b=.008,phase=0):
 # Cross sections around Y, rows (y,xcenter,zcenter,halfwidth,halfdepth)
 v=[];f=[]
 for y,x,z,w,d in rows:
  for i in range(segments):
   a=2*pi*i/segments+phase;v.append((x+w*sin(a),y,z+d*cos(a)))
 f.append(tuple(reversed(range(segments))))
 for j in range(len(rows)-1):
  for i in range(segments):
   k=j*segments+i;q=j*segments+(i+1)%segments;f.append((k,q,q+segments,k+segments))
 f.append(tuple(range((len(rows)-1)*segments,len(rows)*segments)))
 return mesh(n,p,v,f,m,b)
def plate(n,p,outline,z,depth,m,rise=0,b=.007):
 # Thick plate with a raised inner faceted face (never just painted ornament).
 pts=[(x,y,float(z(x,y) if callable(z) else z)) for x,y in outline]
 cx=sum(v[0] for v in pts)/len(pts);cy=sum(v[1] for v in pts)/len(pts)
 cz=sum(v[2] for v in pts)/len(pts)
 v=[(x,y,zz-depth) for x,y,zz in pts]+pts+[(cx+(x-cx)*.79,cy+(y-cy)*.79,zz+rise) for x,y,zz in pts]+[(cx,cy,cz+rise+.006)]
 q=len(pts);f=[tuple(reversed(range(q)))]
 for i in range(q):
  j=(i+1)%q;f.extend([(i,j,q+j,q+i),(q+i,q+j,2*q+j,2*q+i),(2*q+i,2*q+j,3*q)])
 return mesh(n,p,v,f,m,b)
def inset(outline,factor):
 cx=sum(x for x,y in outline)/len(outline);cy=sum(y for x,y in outline)/len(outline)
 return [(cx+(x-cx)*factor,cy+(y-cy)*factor) for x,y in outline]
def layered(n,p,o,z,m=blue,trim=steel,rise=.025,f=.85):
 plate(n+' rim',p,o,z,.036,trim,.008,.005)
 plate(n+' inset',p,inset(o,f),lambda x,y:(z(x,y) if callable(z) else z)+.016,.020,m,rise,.004)
def gemshape(n,p,x,y,z,w,h,d,m=gem):
 return plate(n,p,[(x,y+h),(x+w,y),(x,y-h),(x-w,y)],z,.014,m,d,.002)
def tube(n,p,a,b,r1,r2,m,N=8):
 # oriented rivet, metal rod or tapered hair strand
 a=Vector(a);b=Vector(b);d=(b-a).normalized();ref=Vector((0,0,1)) if abs(d.z)<.9 else Vector((0,1,0))
 e=d.cross(ref).normalized();g=d.cross(e).normalized()
 v=[tuple(o+r*(cos(2*pi*i/N)*e+sin(2*pi*i/N)*g)) for o,r in [(a,r1),(b,r2)] for i in range(N)]
 f=[tuple(range(N-1,-1,-1)),tuple(range(N,N*2))]+[(i,(i+1)%N,(i+1)%N+N,i+N) for i in range(N)]
 return mesh(n,p,v,f,m,min(r1,r2)*.18)
def rivet(p,x,y,z,r=.013,m=goldhi):
 tube('Forged rivet',p,(x,y,z),(x,y,z+.013),r,r*.72,m,8)
def stripe(p,pts,width,m):
 for a,b in zip(pts,pts[1:]):tube('Inlaid metal seam',p,a,b,width,width,m,6)
# Rig: actual rigid plates follow articulated joints.
pivot('Core',None,(0,0,0));pivot('Chest','Core',(0,1.326,0))
pivot('UpperSpine','Chest',(0,.245,0))
pivot('Head','UpperSpine',(0,.46,0))
pivot('Hair','Head',(0,0,0))
for side,sgn in [('R',1),('L',-1)]:
 pivot('Arm'+side,'UpperSpine',(sgn*.329,.313,0))
 pivot('Fore'+side,'Arm'+side,(0,-.315,.012))
 pivot('Wrist'+side,'Fore'+side,(0,-.325,0))
 pivot('Leg'+side,'Core',(sgn*.154,1.326,0))
 pivot('Knee'+side,'Leg'+side,(0,-.598,0))
 pivot('Ankle'+side,'Knee'+side,(0,-.566,0))
pivot('ToolR','WristR',(0,-.068,.025))
pivot('Shield','WristL',(0,-.067,.18))
# waist, layered fauld and hip protection
loft('Fitted waist undercoat','Chest',[(-.13,0,0,.175,.145),(.08,0,0,.195,.135),(.27,0,0,.185,.13)],leather,12,.009)
loft('Metal girdle','Chest',[(-.045,0,.002,.227,.15),(.025,0,.003,.218,.165),(.075,0,0,.198,.15)],dark,10,.008)
for k in range(3):
 y=.18-k*.075; w=.205+.014*k
 o=[(-w,y+.045),(-w-.012,y-.026),(0,y-.054),(w+.012,y-.026),(w,y+.045),(0,y+.018)]
 layered('Overlapping waist lame','Chest',o,lambda x,y:.17-.16*abs(x),steel,dark,.009,.88)
box('Leather sword belt','Chest',(0,-.018,0),(.45,.065,.34),leather,.012)
plate('Angular belt buckle','Chest',[(-.065,.024),(.065,.024),(.075,-.016),(.048,-.053),(-.048,-.053),(-.075,-.016)],.185,.027,gold,.012,.005)
gemshape('Buckle device','Chest',0,-.014,.212,.021,.022,.013,blue2)
for sign in [-1,1]:
 o=[(sign*x,y) for x,y in [(.035,-.070),(.218,-.065),(.265,-.24),(.18,-.36),(.061,-.29)]]
 layered('Independent hip tasset','Chest',o,lambda x,y:.17-.17*abs(x),steel,gold,.024,.82)
 for x,y in [(sign*.07,-.103),(sign*.185,-.103)]:rivet('Chest',x,y,.182,.011)
 # side skirt flaps, with solid back undercoat
 o=[(sign*x,y) for x,y in [(.15,-.045),(.235,-.058),(.259,-.27),(.177,-.30)]]
 plate('Rear hip plate','Chest',o,-.07,.045,steel,.005,.006)
# breastplate anatomy, planar front, back wrap and real collar
P='UpperSpine'
loft('Tailored torso foundation',P,[(-.045,0,0,.178,.141),(.095,0,0,.222,.164),(.225,0,0,.267,.17),(.31,0,0,.272,.142),(.363,0,0,.164,.108)],leather,12,.01)
loft('Raised gorget',P,[(.283,0,0,.184,.133),(.35,0,0,.132,.114),(.40,0,0,.107,.103)],steel,10,.008)
loft('Gorget lip',P,[(.374,0,0,.112,.11),(.389,0,0,.11,.107)],gold,16,.003)
# broad angular breastplate: split into forged plates, neither inflated nor rounded
o=[(-.235,.265),(-.175,.322),(0,.274),(.175,.322),(.235,.265),(.219,.087),(.149,-.055),(0,-.083),(-.149,-.055),(-.219,.087)]
layered('Ivory forged cuirass',P,o,lambda x,y:.172-.23*abs(x),steel,gold,.038,.86)
for side in [-1,1]:
 o=[(side*x,y) for x,y in [(.011,.236),(.166,.280),(.212,.229),(.188,.137),(.082,.09),(.011,.128)]]
 plate('Raised pectoral plate',P,o,lambda x,y:.223-.22*abs(x),.022,edge,.019,.007)
 for x,y in [(side*.194,.229),(side*.162,.111)]:rivet(P,x,y,.217-.18*abs(x),.011)
 stripe(P,[(side*.022,.031,.222),(side*.124,.077,.187),(side*.181,.114,.151)],.008,gold)
 o=[(side*x,y) for x,y in [(.188,.105),(.234,.205),(.261,.16),(.235,.03),(.165,-.034)]]
 plate('Rib wing plate',P,o,.103,.053,dark,.012,.008)
gemshape('Cuirass oath crest',P,0,.173,.254,.036,.051,.019,gold)
gemshape('Crest center',P,0,.173,.279,.017,.025,.009,gem)
loft('Back plate',P,[(.015,0,-.043,.18,.136),(.22,0,-.042,.245,.142),(.31,0,-.025,.23,.115)],blue,10,.008)
for sign in [-1,1]:
 # cape clasps physically mounted on breast
 plate('Mantle fastening',P,[(sign*.174,.32),(sign*.22,.32),(sign*.238,.268),(sign*.198,.241),(sign*.154,.27)],.155,.036,gold,.021,.005)
 rivet(P,sign*.198,.283,.195,.017,edge)
# Contiguous sculpted shoulder scarf: actual fabric fold geometry and continuous hem.
P='UpperSpine'
scarf_mat=mat('Royal blue woven scarf','ffffff',0,.83)
scarf_mat.use_backface_culling=False
pnode=scarf_mat.node_tree.nodes.get('Principled BSDF')
vc=scarf_mat.node_tree.nodes.new('ShaderNodeVertexColor');vc.layer_name='ScarfColor';scarf_mat.node_tree.links.new(vc.outputs['Color'],pnode.inputs['Base Color'])
v=[];f=[];colors=[];N=42;H=22
for inner in [False,True]:
 for i in range(N+1):
  t=i/N;x=-.235+.47*t
  center=.275+.026*cos(pi*t)-.037*sin(pi*t)
  width=.105+.047*sin(pi*t)
  for j in range(H+1):
   u=j/H-.5
   y=center+u*width
   z=.344-.078*(abs(x)/.235)**1.3+.014*sin(pi*t)+.012*cos(u*5*pi+t*.8)-.053*max(0,(abs(x)-.21)/.025)**1.4-(.014 if inner else 0.)
   v.append((x,y,z))
   crest=(cos(u*5*pi+t*.8)+1)/2
   ca=[lin(int('18367f'[k:k+2],16)/255) for k in (0,2,4)]
   cb=[lin(int('375aae'[k:k+2],16)/255) for k in (0,2,4)]
   colors.append(tuple(a*(1-crest)+b*crest for a,b in zip(ca,cb))+(1,))
stride=H+1;total=(N+1)*stride
for i in range(N):
 for j in range(H):
  a=i*stride+j;f.extend([(a,a+1,a+stride+1,a+stride),(total+a+stride,total+a+stride+1,total+a+1,total+a)])
perimeter=list(range(stride))+[i*stride+H for i in range(1,N+1)]+[N*stride+j for j in range(H-1,-1,-1)]+[i*stride for i in range(N-1,0,-1)]
for a,b in zip(perimeter,perimeter[1:]+perimeter[:1]):f.append((a,b,total+b,total+a))
scarf=mesh('Continuous folded royal blue shoulder scarf',P,v,f,scarf_mat,0,True)
col=scarf.data.color_attributes.new(name='ScarfColor',type='FLOAT_COLOR',domain='POINT')
for i,c in enumerate(colors):col.data[i].color=c
# Tall dark blue standing collar with narrow gold edging, rather than a solid gold ring.
loft('Blue collar lining',P,[(.352,0,0,.121,.108),(.398,0,0,.100,.094),(.417,0,0,.094,.089)],blue,18,.004)
loft('Narrow collar gold rim',P,[(.403,0,0,.100,.094),(.415,0,0,.098,.092)],gold,18,.002)
# Anime-style sculpted face: smooth continuous jaw, cheeks, nose bridge and lips.
P='Head'
def smooth_obj(o):
 for poly in o.data.polygons:poly.use_smooth=True
 return o
smooth_obj(loft('Slender neck',P,[(-.131,0,0,.073,.078),(-.055,0,.009,.071,.076),(.015,0,.01,.080,.077)],skin,24,0))
face_rows=[(-.047,.025,.070,-.021),(-.034,.052,.088,-.052),(-.009,.079,.094,-.067),(.029,.100,.099,-.082),(.064,.110,.106,-.099),(.105,.115,.108,-.112),(.136,.115,.101,-.119),(.159,.113,.106,-.122),(.19,.111,.109,-.121),(.22,.100,.102,-.107),(.25,.076,.081,-.083),(.273,.036,.043,-.046)]
def lerp_row(y):
 for a,b in zip(face_rows,face_rows[1:]):
  if y<=b[0]:
   t=max(0,min(1,(y-a[0])/(b[0]-a[0])))
   return tuple(a[i]*(1-t)+b[i]*t for i in range(1,4))
 return face_rows[-1][1:]
def nose(x,y):
 return (.021*math.exp(-((x/.022)**2+((y-.123)/.05)**2))+.047*math.exp(-((x/.0175)**2+((y-.077)/.020)**2))+.011*math.exp(-((x/.032)**2+((y-.055)/.015)**2)))
def face_z(x,y):
 w,front,back=lerp_row(y)
 return (front+back)/2+(front-back)/2*max(0,1-(x/w)**2)**.24+nose(x,y)
v=[];f=[];N=88;H=70
for j in range(H+1):
 y=-.047+j/H*.320;w,front,back=lerp_row(y)
 for i in range(N):
  a=2*pi*i/N;x=w*sin(a);c=cos(a)
  z=face_z(x,y) if c>=0 else (front+back)/2+(front-back)/2*c
  v.append((x,y,z))
 for i in range(N):
  if j<H:f.append((j*N+i,j*N+(i+1)%N,(j+1)*N+(i+1)%N,(j+1)*N+i))
f.extend([tuple(range(N-1,-1,-1)),tuple(range(H*N,(H+1)*N))])
face_m=mat('Face sculpt natural color','ffffff',0,.69)
face_m.use_backface_culling=False
shader=face_m.node_tree.nodes.get('Principled BSDF')
vc=face_m.node_tree.nodes.new('ShaderNodeVertexColor');vc.layer_name='Complexion';face_m.node_tree.links.new(vc.outputs['Color'],shader.inputs['Base Color'])
face=mesh('Continuous anime face sculpt',P,v,f,face_m,0,True)
colors=face.data.color_attributes.new(name='Complexion',type='FLOAT_COLOR',domain='POINT')
base=[lin(int('ecc0af'[k:k+2],16)/255) for k in (0,2,4)]
shade=[lin(int('bd8f90'[k:k+2],16)/255) for k in (0,2,4)]
for i,(x,y,z) in enumerate(v):
 warm=.30*math.exp(-((abs(x)-.076)/.035)**2-((y-.075)/.044)**2) if z>0 else 0.
 jaw=.20*math.exp(-((y+.032)/.027)**2)
 lip_shadow=.10*math.exp(-((x/.039)**2+((y-.006)/.012)**2))
 blend=min(.55,warm+jaw+lip_shadow)
 colors.data[i].color=tuple(a*(1-blend)+b*blend for a,b in zip(base,shade))+(1,)

def face_patch(n,points,material,offset=.002,rise=.001):
 if any(k in n for k in ['eyelid','almond eye','Iris','iris','Pupil','catchlight']):
  # Mature narrow eye silhouette with iris held inside the upper lid.
  points=[(x,.134+(y-.134)*.70+.052*(abs(x)-.058)) for x,y in points]
 x=sum(a for a,b in points)/len(points);y=sum(b for a,b in points)/len(points)
 vs=[(a,b,face_z(a,b)+offset) for a,b in points]+[(x,y,face_z(x,y)+offset+rise)]
 return mesh(n,P,vs,[(i,(i+1)%len(points),len(points)) for i in range(len(points))],material,0,True)
def eye_oval(cx,cy,rx,ry,n=24):return [(cx+rx*cos(i*2*pi/n),cy+ry*sin(i*2*pi/n)) for i in range(n)]
sclera=mat('Soft ivory sclera','f2e9e7',0,.45)
iris=mat('Bright blue iris','397fca',.02,.35,.07)
iris_light=mat('Pale blue iris glint','8bcaff',0,.4,.13)
pupil=mat('Deep blue pupils','111e3d',0,.45)
brow=mat('Slate ash eyebrows','575467',0,.62)
lip=mat('Natural rosy lips','b4807e',0,.78)
inner_ear=mat('Warm ear cartilage','d59992',0,.79)
for side in [-1,1]:
 # narrow, lifted anime eye; dark upper lashes and a recessed outer corner.
 o=[(side*x,y) for x,y in [(.023,.133),(.031,.144),(.048,.149),(.064,.149),(.081,.145),(.098,.15),(.09,.134),(.078,.125),(.061,.122),(.043,.121),(.03,.125)]]
 face_patch('Sculpted upper and lower eyelid',o,black,.003,.001)
 o=[(side*x,y) for x,y in [(.026,.133),(.036,.141),(.052,.144),(.068,.144),(.087,.143),(.08,.133),(.069,.127),(.05,.126),(.035,.128)]]
 face_patch('Anime almond eye',o,sclera,.005,.001)
 cx=side*.058;cy=.134
 face_patch('Iris limbal ring',eye_oval(cx,cy,.0108,.0101),pupil,.007,.001)
 face_patch('Blue iris',eye_oval(cx,cy,.0088,.0088),iris,.009,.001)
 face_patch('Iris lower blue',[(cx+.008*cos(i*pi/15),cy-.006*sin(i*pi/15)) for i in range(16)],iris_light,.0105,.001)
 face_patch('Pupil',eye_oval(cx,cy,.0040,.0052),pupil,.012,.001)
 face_patch('Eye catchlight',eye_oval(cx-.0035,cy+.003,.002,.002,12),sclera,.013,.001)
 # deliberate dark brows, taper towards temple, same stern look as profile.
 o=[(side*x,y) for x,y in [(.019,.165),(.042,.173),(.061,.178),(.086,.175),(.101,.168),(.079,.168),(.060,.168),(.039,.163),(.022,.157)]]
 face_patch('Tapered ash brow',o,brow,.003,.001)
 # A lightly sculpted nostril integrated into the nose wing.
 face_patch('Nostril',[(side*.012,.053),(side*.021,.056),(side*.019,.050),(side*.012,.050)],skinsh,.002,.0004)
 # Visible anatomical ears, not metal cheek guards.
 def ear(n,center,radii,m):
  x,y,z=center;rx,ry,rz=radii;vs=[];faces=[];nseg=20;nr=14
  for j in range(nr+1):
   th=math.pi*(.001+.998*j/nr)
   for i in range(nseg):
    a=2*pi*i/nseg;vs.append((x+rx*sin(th)*cos(a),y+ry*cos(th),z+rz*sin(th)*sin(a)))
  for j in range(nr):
   for i in range(nseg):faces.append((j*nseg+i,j*nseg+(i+1)%nseg,(j+1)*nseg+(i+1)%nseg,(j+1)*nseg+i))
  mesh(n,P,vs,faces,m,0,True)
 ear('Rounded ear cartilage',(side*.110,.097,-.014),(.023,.039,.023),skin)
 ear('Ear concha',(side*.124,.098,.000),(.012,.026,.012),inner_ear)
 ear('Ear tragus',(side*.116,.089,.010),(.008,.013,.006),skin)
face_patch('Soft lower lip',[(-.032,.019),(-.015,.014),(0,.012),(.016,.015),(.032,.022),(.016,.023),(0,.020),(-.017,.023)],lip,.002,.002)
face_patch('Mouth expression',[(-.033,.023),(-.015,.026),(0,.025),(.016,.027),(.033,.028),(.015,.023),(0,.022),(-.015,.023)],black,.004,.0008)
# Multi-layer lavender silver hairstyle with an asymmetrical profile part and sculpted sweeping locks.
P='Hair'
smooth_obj(loft('Uneven hair volume cap',P,[(.091,0,-.066,.099,.064),(.153,0,-.061,.116,.088),(.217,0,-.038,.123,.098),(.266,0,-.025,.097,.086),(.290,0,-.011,.058,.065)],hairsh,28,0))
def lock(n,pts,w,material,depth=.56,steps=17):
 p=[Vector(a) for a in pts];v=[];f=[];N=10
 def get(t):
  return sum((math.comb(len(p)-1,i)*(1-t)**(len(p)-1-i)*t**i *a for i,a in enumerate(p)),Vector())
 def radius(t):
  q=t*(len(w)-1);i=min(int(q),len(w)-2);u=q-i
  return w[i]*(1-u)+w[i+1]*u
 for k in range(steps+1):
  t=k/steps;a=get(t);tangent=(get(min(1,t+.012))-get(max(0,t-.012))).normalized()
  # flattened long leaf-like strips have a rounded outer crest, unlike cylinders.
  e=tangent.cross(Vector((0,0,1))).normalized()
  if e.length<.4:e=tangent.cross(Vector((0,1,0))).normalized()
  z=tangent.cross(e).normalized();r=radius(t)*(.79 if n not in ['Fine hair crest highlight','Wind swept crown tuft'] else 1.)
  for i in range(N):
   q=i*2*pi/N;v.append(tuple(a+r*(cos(q)*e+depth*sin(q)*z)))
 for k in range(steps):
  for i in range(N):f.append((k*N+i,k*N+(i+1)%N,(k+1)*N+(i+1)%N,(k+1)*N+i))
 f.extend([tuple(range(N-1,-1,-1)),tuple(range(steps*N,(steps+1)*N))])
 return mesh(n,P,v,f,material,0,True)
# Long feathered back/nape, fan out and then turn back in at the ends.
for side in [-1,1]:
 for i in range(5):
  x=side*(.02+i*.021)
  lock('Nape layered pointed lock',[(x,.231,-.078),(x+side*.035,.155,-.141),(x+side*.057,.066,-.102),(x+side*.033,.007+.006*i,-.081)],[.033,.037,.023,.002],hair if i%2 else hairsh,.72)
 for i in range(3):
  yy=.176+i*.036
  lock('Temple swept feather',[(side*.052,yy+.068,-.054),(side*.132,yy+.035,-.035),(side*.163,yy-.063,.004),(side*(.183+.004*i),yy-.047+.013*(i%2),-.024)],[.039,.038,.024,.0016],hair if i%2 else hairhi,.56)
 # Fanned side silhouette, longer behind exposed ear
 lock('Sideburn feather',[(side*.084,.206,.035),(side*.133,.150,.048),(side*.142,.078,.018),(side*.129,.035,.03)],[.029,.025,.016,.0015],hair,.64)
 # crown strands travel laterally in a long gentle S curve from the part
 for i in range(4):
  x0=side*.009+i*.005*side
  lock('Swept crown lock',[(x0,.285-i*.009,-.015-i*.017),(side*.057,.316-i*.006,.011-i*.02),(side*.142,.254-i*.004,.02-i*.026),(side*(.151+i*.01),.201+i*.013,-.006-i*.02)],[.032,.043,.033,.0017],hairhi if i==1 else hair,.65)
# Asymmetrical forehead: the central divide and long silver fringe are deliberately prominent.
frontlocks=[
 ([(-.012,.29,.065),(-.060,.30,.134),(-.095,.213,.135),(-.142,.198,.075)],[.037,.045,.033,.0017],hairhi),
 ([(-.032,.277,.085),(-.075,.265,.155),(-.105,.182,.137),(-.144,.155,.086)],[.033,.038,.026,.0018],hair),
 ([(-.066,.245,.078),(-.105,.235,.132),(-.127,.161,.10),(-.153,.137,.049)],[.030,.032,.018,.0014],hairhi),
 ([(.008,.292,.044),(.06,.293,.125),(.115,.224,.157),(.116,.137,.113)],[.033,.042,.029,.0017],hair),
 ([(.022,.286,.072),(.074,.267,.155),(.057,.194,.155),(.027,.123,.123)],[.032,.040,.024,.0016],hairhi),
 ([(.058,.261,.079),(.115,.25,.144),(.130,.18,.138),(.142,.112,.069)],[.032,.035,.024,.0014],hair),
 ([(.091,.23,.064),(.137,.203,.125),(.127,.13,.08),(.136,.091,.043)],[.028,.031,.022,.0014],hairsh),
]
for i,(pts,w,ma) in enumerate(frontlocks):lock('Profile-matched sculpted fringe',pts,w,ma,.52)
# Thin, smooth tapered highlights echo selected main clumps, never painted onto the face.
for pts,w,ma in frontlocks[2:3]:
 pts2=[(x+.006,y+.004,z+.014) for x,y,z in pts]
 lock('Fine hair crest highlight',pts2,[.005,.007,.004,.0007],hairhi,.40,13)
# swept back stray tufts
lock('Wind swept crown tuft',[(-.027,.274,-.011),(-.053,.328,-.015),(-.112,.316,-.026),(-.126,.277,-.035)],[.019,.018,.010,.001],hairhi,.55)
lock('Wind swept crown tuft',[(.044,.268,-.035),(.082,.302,-.04),(.134,.282,-.04),(.152,.260,-.08)],[.022,.018,.011,.001],hair,.60)


# Longer separated crown and temple feathers fill out the portrait's windswept silhouette.
for side in [-1,1]:
 for i in range(2):
  yy=.212-i*.069
  lock('Airy tapered temple feather',[(side*.075,yy+.045,-.025),(side*.135,yy+.015,.025),(side*.163,yy-.05,.018),(side*(.180-.004*i),yy-.037,-.022)],[.021,.025,.017,.0007],hair if i%2 else hairsh,.42,20)
 for i in range(1):
  yy=.251-i*.025
  lock('Fine layered nape tuft',[(side*.075,yy,-.055),(side*.130,yy-.042,-.111),(side*.14,yy-.105,-.10),(side*.156,yy-.102,-.08)],[.022,.019,.012,.0007],hair,.49,20)
# armor arms: compact articulated articulated pauldrons and vambraces
for side,sgn in [('R',1),('L',-1)]:
 P='Arm'+side
 loft('Padded upper arm',P,[(.03,0,0,.088,.098),(-.07,sgn*.015,0,.12,.112),(-.225,0,0,.083,.082),(-.315,0,0,.067,.069)],leather,10,.007)
 # Carefully curved, thin forged pauldron shells with attached sculpted lower lames.
 def forged_shell(n,layer,material,sgn):
  nx=18;na=24
  verts=[];faces=[];mats=[]
  for inner in [False,True]:
   for j in range(nx+1):
    u=j/nx
    x=sgn*(-.084+u*(.288-layer*.022))
    center_y=.029-layer*.060-.080*u**1.6
    ry=.109*(1-.34*u)-layer*.017+.018*sin(pi*u)
    rz=.111+.047*sin(pi*u)-.035*u-layer*.010
    for i in range(na+1):
     a=-1.57+3.14*i/na
     # distinct outer lip and sloping shoulder, thinner on the inside
     r=1.-(.12 if inner else 0.)
     y=center_y+r*ry*cos(a)
     z=r*rz*sin(a)
     verts.append((x,y,z))
  stride=na+1;total=(nx+1)*stride
  for j in range(nx):
   for i in range(na):
    a=j*stride+i
    # border is actual inset edge strip, not a flat painted decal.
    metal=1 if (i in (0,na-1) or j in (0,nx-1)) and layer==0 else 0
    faces.append((a,a+1,a+1+stride,a+stride));mats.append(metal)
    faces.append((total+a+stride,total+a+stride+1,total+a+1,total+a));mats.append(0)
  perimeter=list(range(stride))+[j*stride+na for j in range(1,nx+1)]+[nx*stride+i for i in range(na-1,-1,-1)]+[j*stride for j in range(nx-1,0,-1)]
  for a,b in zip(perimeter,perimeter[1:]+perimeter[:1]):
   faces.append((a,b,total+b,total+a));mats.append(1 if layer==0 else 0)
  o=mesh(n,P,verts,faces,material,0,True);o.data.materials.append(gold)
  for p,m in zip(o.data.polygons,mats):p.material_index=m
 for layer in range(2,-1,-1):forged_shell('Sculpted curved shoulder shell',layer,edge if layer==0 else steel,sgn)
 # real relief on the foremost plate, a small heraldic three-pronged emblem.
 crest_x=sgn*.073
 gemshape('Regal shoulder relief',P,crest_x,.038,.155,.024,.040,.012,gold)
 for sign2 in [-1,1]:
  stripe(P,[(crest_x,.026,.17),(crest_x+sign2*.025,.046,.165),(crest_x+sign2*.040,.073,.148)],.006,gold)
 o=[(-.075,-.165),(.075,-.165),(.069,-.265),(0,-.298),(-.069,-.265)]
 layered('Bicep armour plate',P,o,.089,steel,gold,.012,.78)
 P='Fore'+side
 loft('Elbow articulation',P,[(.040,0,0,.076,.078),(-.035,0,0,.081,.082),(-.08,0,0,.07,.074)],dark,10,.006)
 loft('Tapered vambrace',P,[(-.045,0,0,.08,.081),(-.135,0,0,.098,.096),(-.255,0,0,.073,.078),(-.321,0,0,.058,.063)],steel,8,.007)
 o=[(-.072,-.085),(0,-.052),(.072,-.085),(.064,-.235),(0,-.296),(-.064,-.235)]
 layered('Faceted gauntlet bracer',P,o,.096,steel,gold,.023,.79)
 for y in [-.10,-.24]:rivet(P,0,y,.131,.011)
 P='Wrist'+side
 loft('Articulated gauntlet hand',P,[(.019,0,0,.055,.06),(-.046,0,.009,.07,.062),(-.101,0,.021,.066,.054),(-.126,0,.019,.046,.038)],dark,8,.005)
 for k in range(4):
  x=-.048+k*.031
  box('Individual knuckle plate',P,(x,-.064,.062),(.027,.052,.023),steel,.004)
 box('Thumb protection',P,(sgn*.062,-.041,.038),(.034,.067,.042),steel,.006)
# leg armor: no rounded tube silhouettes, fully layered cuisses, poleyn, greaves and boots
for side,sgn in [('R',1),('L',-1)]:
 P='Leg'+side
 loft('Underarmoured thigh',P,[(.045,0,0,.126,.115),(-.11,0,0,.125,.125),(-.35,0,0,.102,.101),(-.57,0,0,.073,.076)],leather,10,.008)
 for k in range(2):
  dy=-.055-k*.177
  o=[(-.095,dy+.018),(.102,dy+.026),(.111,dy-.065),(.075,dy-.174),(-.068,dy-.177),(-.10,dy-.085)]
  layered('Banded cuisse plate',P,o,.125-k*.006,steel,gold if not k else dark,.018,.86)
 loft('Upper thigh side shell',P,[(-.08,0,0,.128,.118),(-.30,0,0,.106,.106),(-.48,0,0,.08,.077)],steel,8,.007)
 P='Knee'+side
 loft('Knee pivot armor',P,[(.067,0,0,.092,.09),(-.017,0,0,.113,.098),(-.101,0,0,.083,.083)],dark,10,.006)
 o=[(-.11,.045),(0,.104),(.11,.045),(.087,-.059),(0,-.121),(-.087,-.059)]
 layered('Angular poleyn',P,o,.101,steel,gold,.036,.81)
 loft('Segmented boot greave',P,[(-.105,0,0,.09,.082),(-.25,0,0,.104,.095),(-.39,0,0,.078,.081),(-.535,0,0,.064,.065)],steel,8,.007)
 o=[(-.077,-.123),(0,-.098),(.077,-.123),(.085,-.28),(.056,-.473),(0,-.53),(-.056,-.473),(-.085,-.28)]
 layered('Ridged greave',P,o,.099,steel,gold,.025,.83)
 stripe(P,[(0,-.16,.137),(0,-.34,.135),(0,-.46,.125)],.008,edge)
 P='Ankle'+side
 loft('Ankle joint',P,[(.046,0,0,.065,.073),(-.032,0,.007,.071,.084)],dark,8,.005)
 # articulated solid shoe and steel toe with real wedge
 v=[(-.079,-.153,-.079),(.079,-.153,-.079),(.09,-.153,.225),(-.09,-.153,.225),(-.068,-.045,-.075),(.068,-.045,-.075),(.079,-.073,.192),(-.079,-.073,.192),(-.05,-.098,.239),(.05,-.098,.239)]
 mesh('Forged sabaton',P,v,[(0,3,2,1),(0,1,5,4),(0,4,7,3),(1,2,6,5),(4,5,6,7),(7,6,9,8),(3,7,8),(2,9,6),(3,8,9,2)],steel,.009)
 box('Dark boot sole',P,(0,-.155,.071),(.169,.028,.304),dark,.007)
 for z in [.032,.091,.15]:
  box('Overlapping toe segment',P,(0,-.061-z*.19,z),(.156,.017,.042),edge,.004)
# shield: central spine, raised separate rim, blue enamel insets and solid back grip
P='Shield'
outline=[(-.248,.437),(-.31,.28),(-.272,-.225),(-.202,-.444),(0,-.687),(.202,-.444),(.272,-.225),(.31,.28),(.248,.437),(0,.515)]
z=lambda x,y:.055+.06*(1-abs(x)/.31)
plate('Forged shield body',P,outline,z,.077,dark,.024,.009)
plate('Raised gold perimeter',P,inset(outline,.96),lambda x,y:z(x,y)+.024,.038,gold,.016,.006)
plate('Deep enamel field',P,inset(outline,.85),lambda x,y:z(x,y)+.042,.024,blue,.027,.006)
plate('Inner shield field',P,inset(outline,.73),lambda x,y:z(x,y)+.067,.015,blue2,.015,.004)
# central heraldry — clean geometric four-point spear, substantial metal relief
o=[(0,.313),(.062,.108),(.176,.016),(.075,-.054),(0,-.345),(-.075,-.054),(-.176,.016),(-.062,.108)]
plate('Raised heraldic spear',P,o,.195,.028,gold,.024,.005)
gemshape('Shield crest steel core',P,0,.034,.227,.042,.087,.016,edge)
for sign in [-1,1]:
 stripe(P,[(sign*.213,.31,.169),(sign*.239,.20,.154),(sign*.199,-.216,.166),(sign*.133,-.395,.183)],.012,gold)
 for y,x in [(.33,.22),(.20,.244),(-.18,.214),(-.36,.154)]:rivet(P,sign*x,y,.151,.014,edge)
# distinct back arm straps and grip
for y in [.16,-.12]:
 box('Shield back forearm strap',P,(0,y,-.055),(.24,.071,.032),leather,.008)
tube('Shield grip',P,(-.084,-.06,-.073),(.084,-.06,-.073),.026,.026,dark,9)
# sword straight long diamond section cutting edges, separate substantial guard
P='ToolR'
tube('Sword grip',P,(0,.118,0),(0,-.095,0),.034,.034,leather,10)
for k in range(5):tube('Grip metal braid',P,(0,.091-k*.037,0),(0,.076-k*.037,0),.037,.037,gold,10)
loft('Sword pommel',P,[(.112,0,0,.045,.037),(.167,0,0,.064,.046),(.202,0,0,.037,.029)],gold,8,.006)
# hilt turns are bevelled shaped ends
o=[(-.181,-.065),(-.156,-.125),(-.07,-.099),(0,-.135),(.07,-.099),(.156,-.125),(.181,-.065),(.148,-.046),(.07,-.057),(0,-.075),(-.07,-.057),(-.148,-.046)]
plate('Forged crossguard',P,o,.048,.096,gold,.016,.008)
# Blade diamond cross section, narrow fullered core, hard bright cutting faces
rows=[(-.117,.059,.032),(-.205,.085,.035),(-.32,.083,.029),(-.88,.068,.023),(-1.08,.041,.016),(-1.235,.001,.001)]
v=[];f=[]
for y,w,d in rows:v.extend([(-w,y,0),(0,y,d),(w,y,0),(0,y,-d)])
for j in range(len(rows)-1):
 for i in range(4):f.append((j*4+i,j*4+(i+1)%4,(j+1)*4+(i+1)%4,(j+1)*4+i))
f.extend([(0,1,2,3),(20,23,22,21)])
sword=mesh('Diamond-section longsword',P,v,f,steel,.0015)
sword.data.materials.append(edge)
for i,p in enumerate(sword.data.polygons):
 if i%4 in [1,3]:p.material_index=1
plate('Forged blade fuller',P,[(-.012,-.225),(.012,-.225),(.01,-.91),(0,-1.033),(-.01,-.91)],.034,.006,blue2,0,.002)
gemshape('Hilt blue crest',P,0,-.088,.082,.023,.024,.013,gem)
# Long real pleated cloth, one skinnable surface with vertex color hem.
P='Mantle';pivot(P,'UpperSpine',(0,.2999,-.1348))
cape_mat=mat('Woven dyed cape','ffffff',0,.86)
cape_mat.use_backface_culling=False
p=cape_mat.node_tree.nodes.get('Principled BSDF')
vc=cape_mat.node_tree.nodes.new('ShaderNodeVertexColor');vc.layer_name='CapeColor';cape_mat.node_tree.links.new(vc.outputs['Color'],p.inputs['Base Color'])
v=[];f=[];cols=[]
ny=32;nx=38
for j in range(ny+1):
 t=j/ny
 for i in range(nx+1):
  u=2*i/nx-1;w=.235+.299*t**.84
  y=.032-t*(1.555-.151*abs(u)**5+.040*cos(3*pi*u))
  z=-.105-.27*t+.08*u*u+(.014+.036*t)*cos(5*pi*u+.3*t)
  v.append((u*w,y,z))
  hard=t>.946 or abs(u)>.947
  c='d4aa67' if hard else ('334fb0' if cos(5*pi*u+.3*t)>.2 else '1c3289')
  if .86<t<.896:c='5978ce'
  cols.append(tuple(lin(int(c[k:k+2],16)/255) for k in (0,2,4))+(1,))
  if j<ny and i<nx:
   a=j*(nx+1)+i;f.append((a,a+1,a+nx+2,a+nx+1))
cape=mesh('Mantle cloth',P,v,f,cape_mat,0,True)
col=cape.data.color_attributes.new(name='CapeColor',type='FLOAT_COLOR',domain='POINT')
for i,c in enumerate(cols):col.data[i].color=c
# Merge by rig pivot; surfaces retain proper metal/material properties, keeping draw calls reasonable.
for p,objs in pieces.items():
 bpy.ops.object.select_all(action='DESELECT')
 for o in objs:o.select_set(True)
 bpy.context.view_layer.objects.active=objs[0]
 if len(objs)>1:bpy.ops.object.join()
 o=bpy.context.object;o.name=p+'_geometry'
 if p=='Mantle':
  # Cape physics expects the rig node itself to be the MeshInstance3D.
  old=nodes['Mantle'];o.parent=old.parent;o.location=old.location;bpy.data.objects.remove(old,do_unlink=True);o.name='Mantle';nodes['Mantle']=o
# GLB first, before lighting/camera; originals are named pivots.
bpy.ops.export_scene.gltf(filepath=str(OUTPUT/"kairon993.glb"),export_format='GLB',export_apply=True,export_yup=True,export_lights=False,export_cameras=False,export_animations=False)
print('GLB_READY',os.path.getsize(str(OUTPUT/"kairon993.glb")),flush=True)
# Save editable model too in project working directory; no applied texture images.
bpy.ops.wm.save_as_mainfile(filepath=str(OUTPUT/"kairon993.blend"))
# Studio preview. Pose arms so the shield and sword read as distinct equipment.
nodes['ArmR'].rotation_euler=(math.radians(-18),0,math.radians(17));nodes['ArmL'].rotation_euler=(math.radians(-10),0,math.radians(-16))
nodes['ForeR'].rotation_euler=(math.radians(-27),0,0);nodes['ForeL'].rotation_euler=(math.radians(-30),0,0)
nodes['ToolR'].rotation_euler=(math.radians(28),math.radians(0),math.radians(-5))
def light(n,p,power,color,size):
 bpy.ops.object.light_add(type='AREA',location=p);o=bpy.context.object;o.name=n;o.data.energy=power;o.data.color=color;o.data.shape='DISK';o.data.size=size;o.rotation_euler=(Vector((0,0,1.2))-o.location).to_track_quat('-Z','Y').to_euler()
light('Key',(-3,-4,5),390,(.83,.91,1),4);light('Warm fill',(4,-2,3.3),280,(1,.8,.58),3);light('Rim',(0,3,4),530,(.55,.77,1),3)
s.world.color=(.17,.17,.17)
bpy.ops.object.camera_add(location=(3.25,-5.0,3.05));cam=bpy.context.object;cam.rotation_euler=(Vector((0,0,1.17))-cam.location).to_track_quat('-Z','Y').to_euler();s.camera=cam;cam.data.type='ORTHO';cam.data.ortho_scale=3.2
s.render.engine='CYCLES';s.cycles.samples=64;s.cycles.use_denoising=False;s.render.resolution_x=840;s.render.resolution_y=940;s.render.resolution_percentage=100
s.render.image_settings.file_format='JPEG';s.render.image_settings.quality=94;s.render.filepath=str(OUTPUT/"kairon993_preview.jpg")
s.view_settings.view_transform='AgX'
bpy.ops.render.render(write_still=True)

cam.location=(.95,-2.8,2.58)
cam.rotation_euler=(Vector((0,0,2.14))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.ortho_scale=.83
s.render.resolution_x=860;s.render.resolution_y=860;s.cycles.samples=72
s.render.filepath=str(OUTPUT/"kairon993_portrait.jpg")
bpy.ops.render.render(write_still=True)
