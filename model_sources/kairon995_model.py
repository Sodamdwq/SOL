import bpy, math, os
from mathutils import Vector
from math import pi,sin,cos
from collections import defaultdict
from pathlib import Path
OUTPUT=Path(os.environ.get("SOL_MODEL_OUTPUT",str(Path.cwd()/"kairon995_build")))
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
steel=mat('Frost tempered steel','d4dbe9',.36,.38)
edge=mat('Polished steel bevel','f3f2fa',.32,.39)
blue=mat('Midnight enamel','243d8a',.23,.48)
blue2=mat('Cobalt enamel highlights','4264bc',.26,.44)
dark=mat('Blackened iron joints','344056',.32,.6)
leather=mat('Charcoal padded gambeson','202936',.05,.78)
gold=mat('Pale antique brass','d7ad62',.49,.29)
goldhi=mat('Gilded bevel','f4d697',.42,.28)
cloth=mat('Woven midnight blue','203a99',.0,.81)
skin=mat('Warm porcelain','f2cabc',.0,.89)
skinsh=mat('Jaw and cheek shadow','cd9791',0,.7)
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
  mod=o.modifiers.new('Forged edge bevel','BEVEL');mod.width=bevel;mod.segments=1;mod.limit_method='ANGLE';mod.angle_limit=.34;mod.affect='EDGES'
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
 pivot('Arm'+side,'UpperSpine',(sgn*.263,.303,0))
 pivot('Fore'+side,'Arm'+side,(0,-.362,.012))
 pivot('Wrist'+side,'Fore'+side,(0,-.354,0))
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
smooth_obj(loft('Slender neck',P,[(-.131,0,0,.073,.078),(-.055,0,-.015,.060,.052),(.015,0,-.012,.065,.052)],skinsh,24,0))
face_rows=[(-.056,.018,.083,-.021),(-.034,.052,.088,-.052),(-.009,.079,.094,-.067),(.029,.093,.099,-.082),(.064,.110,.106,-.099),(.105,.115,.108,-.112),(.136,.115,.101,-.119),(.159,.113,.106,-.122),(.19,.111,.109,-.121),(.22,.100,.102,-.107),(.25,.076,.081,-.083),(.273,.036,.043,-.046)]
def lerp_row(y):
 for a,b in zip(face_rows,face_rows[1:]):
  if y<=b[0]:
   t=max(0,min(1,(y-a[0])/(b[0]-a[0])))
   return tuple(a[i]*(1-t)+b[i]*t for i in range(1,4))
 return face_rows[-1][1:]
def nose(x,y):
 return (.008*math.exp(-((x/.022)**2+((y-.123)/.05)**2))+.014*math.exp(-((x/.0175)**2+((y-.077)/.020)**2))+.003*math.exp(-((x/.032)**2+((y-.055)/.015)**2)))
def face_z(x,y):
 w,front,back=lerp_row(y)
 return (front+back)/2+(front-back)/2*max(0,1-(x/w)**2)**.35+nose(x,y)
v=[];f=[];N=88;H=60
for j in range(H+1):
 y=-.056+j/H*.329;w,front,back=lerp_row(y)
 for i in range(N):
  a=2*pi*i/N;x=w*sin(a);c=cos(a)
  z=face_z(x,y) if c>=0 else (front+back)/2+(front-back)/2*c
  v.append((x,y,z))
 for i in range(N):
  if j<H:f.append((j*N+i,j*N+(i+1)%N,(j+1)*N+(i+1)%N,(j+1)*N+i))
f.extend([tuple(range(N-1,-1,-1)),tuple(range(H*N,(H+1)*N))])
mesh('Smooth face',P,v,f,skin,0,True)
# Continuous curved strips share the face surface. Each eye has one clipped iris.
for sgn in [-1,1]:
 smooth_obj(loft('Ear',P,[(.048,sgn*.11,-.008,.007,.008),(.075,sgn*.117,-.012,.016,.018),(.109,sgn*.12,-.016,.018,.021),(.123,sgn*.118,-.016,.009,.013)],skin,14,0))
# Multi-layer lavender silver hairstyle with an asymmetrical profile part and sculpted sweeping locks.
P='Hair'
# Swept ribbons. Each tuft has a curved spine, folded cross section, shaded underside and taper.
ink=mat('Violet roots','4d435e',0,.79)
mid=mat('Lilac half tone','9484a5',0,.68)
light=mat('Pearl hair highlight','e8dfed',0,.63)
hairsh=mat('Ash lilac shade','736581',0,.74)
hair=mat('Silver lilac','c5b8d2',0,.69)
hairhi=mat('Pale strands','d4c8df',0,.64)
smooth_obj(loft('Crown foundation',P,[(.065,0,-.074,.093,.056),(.135,0,-.045,.127,.104),(.205,0,-.027,.137,.124),(.255,0,-.021,.111,.101),(.278,0,-.01,.057,.061)],hairsh,28,0))
def tuft(points,w,base=hair,normal=(0,0,1),glint=True):
 pts=list(map(Vector,points));v=[];f=[];indices=[]
 def curve(t):
  return sum((math.comb(len(pts)-1,i)*t**i*(1-t)**(len(pts)-1-i)*a for i,a in enumerate(pts)),Vector())
 cross=[(-1,0),(-.76,.26),(-.5,.39),(-.38,.43),(.1,.5),(.68,.22),(1,0),(.35,-.26),(-.55,-.18)]
 N=len(cross);K=15
 for i in range(K+1):
  t=i/K;c=curve(t);d=(curve(min(t+.004,1))-curve(max(t-.004,0))).normalized()
  right=d.cross(Vector(normal)).normalized()
  if i and right.dot(prev)<0:right=-right
  prev=right;out=right.cross(d).normalized()
  radius=w*(.54+.65*sin(pi*t))*(1-t**1.43)**.91+.00018
  for j,(u,z) in enumerate(cross):
   v.append(tuple(c+radius*(right*u+out*z)))
   if i<K:
    a=i*N+j;b=i*N+(j+1)%N;f.append((a,b,b+N,a+N))
    indices.append(3 if glint and j==2 and 3<=i<=9 else 2 if j in (6,7,8) else 1 if j==5 or i==0 else 0)
 f+=[tuple(range(N)),tuple(range(K*N,K*N+N))];indices+=[2,2]
 o=mesh('Tapered lock',P,v,f,base,0,True)
 for ma in [mid,hairsh,light]:o.data.materials.append(ma)
 for a,i in zip(o.data.polygons,indices):a.material_index=i
for side in (-1,1):
 for i in range(5):
  z=.056-i*.041
  tuft([(.004,.249,z),(side*.043,.34-i*.005,z+.018),(side*.129,.266,z),(side*.161,.197+i*.007,z-.023)],.034,[hairhi,hair,mid,hair,hairsh][i],(side*.4,.6,.74))
 for i in range(5):
  y=.236-.032*i
  tuft([(side*.081,y+.028,.016),(side*.134,y+.007,.021),(side*.142,y-.084,-.041),(side*(.175-.004*i),y-.04,-.113)],.032-.002*i,[hairhi,hair,mid,hair,hairsh][i],(side,.14,.27))
 for i in range(6):
  x=side*(i*.020+.008)
  tuft([(x,.234,-.086),(x*1.45,.16,-.17),(x*1.5,.052,-.134),(x*1.15,.006+.011*(i%3),-.097)],.031,hair if i%2 else mid,(side*.3,0,-1))
 for i in range(4):
  y=.28-.032*i
  tuft([(side*.008,y,-.080-i*.016),(side*.07,y+.012,-.166),(side*.107,y-.09,-.142),(side*.153,y-.047,-.089)],.032,hairhi if not i else hair,(side*.32,.15,-1))
 for i in range(3):
  tuft([(side*.084,.21,.063),(side*.123,.16,.083),(side*.093,.113,.071),(side*(.115-.016*i),.06+.01*i,.048+.016*i)],.019,hair if i else mid,(side*.56,0,1))
for i in range(5):
 y=.241-i*.023
 tuft([(.005-i*.016,.267-i*.009,.071),(-.038-i*.014,.323-i*.037,.152),(-.073-i*.019,y-.057,.135),(-.168-.013*sin(i*3),y+.022-.009*i,.034-i*.008)],.035-i*.002,[hairhi,hair,hairhi,hair,mid][i])
for i in range(3):
 tuft([(.008,.265,.065),(.055+i*.022,.324,.124),(.097+i*.018,.179,.114),(.117+i*.019,.092+i*.039,.044)],.032,hair if i!=1 else hairhi)
tuft([(.005,.244,.102),(-.035,.331,.133),(-.081,.21,.159),(-.028,.18,.142),(.023,.131,.133)],.025,hairhi)
tuft([(.01,.234,.105),(.042,.322,.163),(.107,.237,.164),(.063,.172,.153),(-.032,.113,.142)],.030,hair)
tuft([(.016,.26,.096),(.077,.32,.123),(.089,.21,.15),(.073,.16,.126),(.088,.126,.103)],.015,hairhi)
for sign in [-1,1]:
 tuft([(sign*.009,.259,.08),(sign*.055,.343,.09),(sign*.108,.281,.073),(sign*.142,.264,.016)],.006,hairhi)
 tuft([(sign*.103,.18,.069),(sign*.152,.174,.062),(sign*.166,.134,.043),(sign*.193,.174,-.023)],.006,hairhi)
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
# UV islands follow the shaped surface of each separate component.
sheet=bpy.data.images.load(str(Path(__file__).with_name('kairon994_sheet.jpg')))
atlas=mat('Kairon ink atlas','ffffff',0,.97)
atlas.use_backface_culling=False
tree=atlas.node_tree;tex=tree.nodes.new('ShaderNodeTexImage');tex.image=sheet
tree.links.new(tex.outputs[0],tree.nodes.get('Principled BSDF').inputs['Base Color'])
def paint(o,fn):
 d=o.data;uv=d.uv_layers.new(name='UVMap')
 for l in d.loops:
  x,z,y=d.vertices[l.vertex_index].co
  u,v=fn(x,y,-z,l.vertex_index)
  uv.data[l.index].uv=(u/1536,1-v/1024)
 d.materials.clear();d.materials.append(atlas)
def sample(t,keys):
 for (a,v),(b,w) in zip(keys,keys[1:]):
  if t<=b:return v+(w-v)*max(0,(t-a)/(b-a))
 return keys[-1][1]
faceobj=next(o for o in pieces['Head'] if o.name.startswith('Smooth face'))
faceart=mat('Kairon portrait diffuse','ffffff',0,.99)
ft=faceart.node_tree;ftx=ft.nodes.new('ShaderNodeTexImage')
ftx.image=bpy.data.images.load(str(Path(__file__).with_name('kairon994_face.jpg')))
ft.links.new(ftx.outputs[0],ft.nodes.get('Principled BSDF').inputs['Base Color'])
d=faceobj.data;uv=d.uv_layers.new(name='UVMap')
for poly in d.polygons:
 for li in poly.loop_indices:
  x,z,y=d.vertices[d.loops[li].vertex_index].co
  v=sample(y,[(-.056,1214),(-.02,1122),(.024,972),(.058,833),(.122,562),(.165,415),(.223,212),(.28,135)])
  maxw=sample(y,[(-.056,72),(-.02,201),(.024,306),(.06,356),(.13,460),(.21,431),(.28,231)])
  u=627+min(maxw,max(-maxw,x*sample(y,[(-.056,3200),(.024,3920),(.058,4080),(.122,4450),(.2,3900)])))
  if poly.center.y>0:u,v=400,320
  uv.data[li].uv=(u/1254,1-v/1254)
d.materials.clear();d.materials.append(faceart)
# Separate fabric panel floats in front of tassets; folds and a pointed hem.
vx=[];fx=[];nx=14;ny=23
for j in range(ny+1):
 t=j/ny
 for i in range(nx+1):
  u=2*i/nx-1
  vx.append((u*(.108-.017*t),.076-t*(.829-.092*abs(u)),.188+.098*t+.014*cos(2*pi*u+.6*t)))
  if i<nx and j<ny:
   a=j*(nx+1)+i;fx.append((a,a+1,a+nx+2,a+nx+1))
tab=mesh('Tabard','Chest',vx,fx,atlas,0,True)
paint(tab,lambda x,y,z,i:(260+32*(2*(i%15)/14-1),362+int(i/15)/23*(303-38*abs(2*(i%15)/14-1))))
# Texture mapped folded back with star and embroidered trim.
paint(cape,lambda x,y,z,i:(892+(2*(i%39)/38-1)*sample((i//39)/32,[(0,46),(.17,67),(.5,96),(1,139)]),216+635*(i//39)/32))
for o in pieces['UpperSpine']:
 if o.name.startswith('Continuous folded'):
  paint(o,lambda x,y,z,i:(266+72*(x+.235)/.47,162+33*(x+.235)/.47+((i%23)/22-.5)*11))
 if o.name.startswith('Raised pectoral'):
  paint(o,lambda x,y,z,i:(257+x*232,248-y*218))
for o in pieces['Shield']:
 if o.name.startswith('Inner shield field'):
  paint(o,lambda x,y,z,i:(1254+x*sample(y,[(-.58,140),(-.32,235),(.2,350),(.45,355)]),773-y*301))
for sign in [-1,1]:
 for o in pieces['Knee'+('L' if sign<0 else 'R')]:
  if o.name.startswith('Angular poleyn inset'):
   paint(o,lambda x,y,z,i:(165+x*227,684-y*275))
# Sapphire belt clasp
gemshape('Belt gilded surround','Chest',0, .105,.20,.06,.071,.015,goldhi)
gemshape('Cut sapphire','Chest',0, .105,.218,.043,.053,.016,blue2)

# Tailored silhouette: skin and head sized together, high belt, slimmer bracers and fitted waist.
for joint,objs in list(pieces.items()):
 for o in objs[:]:
  if joint=='Chest' and o.name.startswith(('Overlapping waist','Metal girdle','Angular belt','Buckle device','Leather sword')):
   objs.remove(o);bpy.data.objects.remove(o,do_unlink=True);continue
  for v in o.data.vertices:
   x,depth,y=v.co
   if joint in ('Head','Hair') and not o.name.startswith('Slender neck'):
    v.co=(x*.87,depth*.91,.012+(y-.012)*.895)
   if joint.startswith('Arm'):v.co=(x*.89,depth*.91,y*1.15)
   if joint.startswith('Fore'):v.co=(x*.93,depth*.94,y*1.09)
   if joint.startswith('Wrist'):v.co=(x*.95,depth,y*1.18)
   if joint=='UpperSpine':
    v.co.x*=.94
    if o.name.startswith('Continuous folded'):
     v.co.z+=.054-.10*x
     v.co.y*=.82
   if joint=='Chest' and o.name.startswith(('Independent hip','Rear hip','Forged rivet')):
    v.co.z+=.11;v.co.x*=.92
   if joint.startswith('Leg'):v.co.x*=.9;v.co.y*=.93
   if joint.startswith('Knee'):v.co.x*=.87;v.co.y*=.91
   if joint.startswith('Ankle'):v.co.x*=.88
   if joint=='Shield':v.co.x*=.86;v.co.z*=.90
   if joint=='ToolR':v.co.x*=.81
# High girdle, sculpted breastplate seams, raised fleur motifs.
P='Chest'
loft('Cinched belt',P,[(.065,0,0,.210,.166),(.142,0,0,.205,.162)],leather,20,.003)
for y in [.066,.135]:loft('Belt piping',P,[(y,0,0,.213,.171),(y+.009,0,0,.213,.171)],gold,20,.002)
for sign in [-1,1]:
 stripe(P,[(sign*.046,.107,.18),(sign*.151,.071,.134),(sign*.224,.003,.095)],.009,gold)
for j in range(3):
 y=.148+.055*j;w=.185+j*.01
 layered('Abdominal chevron',P,[(-w,y+.083),(0,y+.008),(w,y+.083),(w,y+.008),(0,y-.055),(-w,y+.008)],lambda x,y:.181-.22*abs(x),steel,gold,.012,.87)
def lily(p,x,y,z,r):
 gemshape('Lily center',p,x,y,z,.016*r,.049*r,.009,goldhi)
 for sg in [-1,1]:
  stripe(p,[(x,y-.021*r,z+.006),(x+sg*.017*r,y+.004*r,z+.007),(x+sg*.033*r,y+.011*r,z),(x+sg*.046*r,y+.001*r,z-.004)],.006*r,gold)
lily('UpperSpine',0,.11,.265,1.55)
for side,sign in [('L',-1),('R',1)]:
 lily('Chest',sign*.146,-.053,.169,.88)
 lily('Fore'+side,0,-.18,.124,.9)
 lily('Arm'+side,sign*.054,.034,.144,1.2)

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
bpy.ops.export_scene.gltf(filepath=str(OUTPUT/"kairon995.glb"),export_format='GLB',export_apply=True,export_yup=True,export_lights=False,export_cameras=False,export_animations=False)
print('GLB_READY',os.path.getsize(str(OUTPUT/"kairon995.glb")),flush=True)
# Save editable model too in project working directory; no applied texture images.
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=str(OUTPUT/'kairon995.blend'),compress=True)
# Studio preview. Pose arms so the shield and sword read as distinct equipment.
nodes['ArmR'].rotation_euler=(math.radians(-18),0,math.radians(17));nodes['ArmL'].rotation_euler=(math.radians(-10),0,math.radians(-16))
nodes['ForeR'].rotation_euler=(math.radians(-27),0,0);nodes['ForeL'].rotation_euler=(math.radians(-30),0,0)
nodes['ToolR'].rotation_euler=(math.radians(28),math.radians(0),math.radians(-5))
def light(n,p,power,color,size):
 bpy.ops.object.light_add(type='AREA',location=p);o=bpy.context.object;o.name=n;o.data.energy=power;o.data.color=color;o.data.shape='DISK';o.data.size=size;o.rotation_euler=(Vector((0,0,1.2))-o.location).to_track_quat('-Z','Y').to_euler()
light('Key',(-3,-4,5),260,(.83,.91,1),4);light('Warm fill',(4,-2,3.3),155,(1,.8,.58),3);light('Rim',(0,3,4),530,(.55,.77,1),3)
s.world.color=(.06,.08,.13);s.world.use_nodes=True;s.world.node_tree.nodes.get('Background').inputs[0].default_value=(.02,.032,.063,1)
bpy.ops.object.camera_add(location=(3.25,-5.0,3.05));cam=bpy.context.object;cam.rotation_euler=(Vector((0,0,1.17))-cam.location).to_track_quat('-Z','Y').to_euler();s.camera=cam;cam.data.type='ORTHO';cam.data.ortho_scale=3.2
s.render.engine='CYCLES';s.cycles.samples=32;s.cycles.use_denoising=False;s.render.resolution_x=840;s.render.resolution_y=940;s.render.resolution_percentage=100
s.render.image_settings.file_format='JPEG';s.render.image_settings.quality=94;s.render.filepath=str(OUTPUT/"kairon995_preview.jpg")
s.view_settings.view_transform="Standard"
em=ft.nodes.new('ShaderNodeEmission');ft.links.new(ftx.outputs[0],em.inputs[0]);ft.links.new(em.outputs[0],ft.nodes.get('Material Output').inputs['Surface'])
for key in ["Head","Hair"]:
 for m in bpy.data.objects[key+"_geometry"].data.materials:
  if m==faceart:continue
  if m==atlas or key=='Hair':continue
  if m and m.node_tree.nodes.get("Emission")==None:
   e=m.node_tree.nodes.new("ShaderNodeEmission");e.inputs[0].default_value=m.diffuse_color
   m.node_tree.links.new(e.outputs[0],m.node_tree.nodes.get("Material Output").inputs["Surface"])
bpy.ops.render.render(write_still=True)

s.render.filepath="//Kairon.jpg";bpy.ops.wm.save_as_mainfile(filepath=str(OUTPUT/"Kairon_0.9.95.blend"),compress=True)
cam.location=(-.86,-2.8,2.19)
cam.rotation_euler=(Vector((0,0,2.14))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.ortho_scale=.59
s.render.resolution_x=860;s.render.resolution_y=860;s.cycles.samples=48
s.render.filepath=str(OUTPUT/"kairon995_portrait.jpg")
bpy.ops.render.render(write_still=True)
