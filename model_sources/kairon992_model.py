import bpy, math, os
from mathutils import Vector
from math import pi,sin,cos
from collections import defaultdict
from pathlib import Path
OUTPUT=Path(os.environ.get("SOL_MODEL_OUTPUT",str(Path.cwd()/"kairon992_build")))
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
steel=mat('Frost tempered steel','9baec4',.72,.31)
edge=mat('Polished steel bevel','d8e5ee',.62,.25)
blue=mat('Midnight enamel','244b80',.48,.35)
blue2=mat('Cobalt enamel highlights','426da0',.5,.32)
dark=mat('Blackened iron joints','263441',.48,.57)
leather=mat('Charcoal padded gambeson','202936',.05,.78)
gold=mat('Pale antique brass','cba563',.68,.38)
goldhi=mat('Gilded bevel','eccd91',.65,.31)
cloth=mat('Woven midnight blue','203d64',.0,.86)
skin=mat('Warm porcelain','cfaa91',.0,.62)
skinsh=mat('Jaw and cheek shadow','ae826f',0,.66)
hair=mat('Ash silver hair','abbacb',.12,.43)
hairhi=mat('Silver streaks','dae4e8',.12,.38)
hairsh=mat('Hair shadow','65778c',.12,.63)
eyes=mat('Deep slate iris','243d4e',.07,.55)
black=mat('Eye and mouth shadows','413a3d',0,.68)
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
 layered('Independent hip tasset','Chest',o,lambda x,y:.17-.17*abs(x),blue,steel,.024,.82)
 for x,y in [(sign*.07,-.103),(sign*.185,-.103)]:rivet('Chest',x,y,.182,.011)
 # side skirt flaps, with solid back undercoat
 o=[(sign*x,y) for x,y in [(.15,-.045),(.235,-.058),(.259,-.27),(.177,-.30)]]
 plate('Rear hip plate','Chest',o,-.07,.045,steel,.005,.006)
# breastplate anatomy, planar front, back wrap and real collar
P='UpperSpine'
loft('Tailored torso foundation',P,[(-.045,0,0,.178,.141),(.095,0,0,.222,.164),(.225,0,0,.267,.17),(.31,0,0,.272,.142),(.363,0,0,.164,.108)],leather,12,.01)
loft('Raised gorget',P,[(.283,0,0,.184,.133),(.35,0,0,.132,.114),(.40,0,0,.107,.103)],steel,10,.008)
loft('Gorget lip',P,[(.382,0,0,.109,.107),(.415,0,0,.108,.105)],gold,12,.004)
# broad angular breastplate: split into forged plates, neither inflated nor rounded
o=[(-.235,.265),(-.175,.322),(0,.274),(.175,.322),(.235,.265),(.219,.087),(.149,-.055),(0,-.083),(-.149,-.055),(-.219,.087)]
layered('Forged cuirass',P,o,lambda x,y:.172-.23*abs(x),blue,steel,.044,.87)
for side in [-1,1]:
 o=[(side*x,y) for x,y in [(.011,.236),(.166,.280),(.212,.229),(.188,.137),(.082,.09),(.011,.128)]]
 plate('Raised pectoral plate',P,o,lambda x,y:.223-.22*abs(x),.022,steel,.019,.007)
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
# sculpted head, face and silver hair
P='Head'
loft('Neck',P,[(-.117,0,0,.077,.078),(-.015,0,0,.077,.08),(.025,0,0,.083,.076)],skin,12,.006)
loft('Angular face',P,[(-.027,0,.013,.049,.056),(.007,0,.012,.079,.08),(.052,0,.006,.105,.096),(.104,0,-.006,.106,.11),(.158,0,-.009,.103,.109),(.199,0,-.012,.085,.088),(.222,0,-.015,.047,.05)],skin,16,.005)
# Sharp wedge nose, lips, expression, eyelids (actual geometry)
mesh('Nose bridge',P,[(-.018,.105,.093),(.018,.105,.093),(-.019,.044,.099),(.019,.044,.099),(0,.065,.135),(0,.041,.128),(0,.118,.099)],[(0,1,6),(0,6,4),(1,4,6),(0,4,2),(1,3,4),(2,4,5),(3,5,4),(2,5,3)],skin,.002)
plate('Mouth',P,[(-.027,.019),(0,.024),(.027,.019),(.004,.015),(-.021,.015)],.091,.003,black,0,.001)
for side in [-1,1]:
 x=side*.049
 plate('Eye socket',P,[(x-.027,.112),(x+.024,.109),(x+.023,.093),(x-.021,.091)],.096,.004,black,.002,.001)
 plate('Eye white',P,[(x-.021,.105),(x+.018,.106),(x+.015,.098),(x-.019,.100)],.101,.003,edge,.001,.001)
 plate('Slate iris',P,[(x-.007,.107),(x+.005,.107),(x+.008,.098),(x-.006,.098)],.105,.002,eyes,.001,.001)
 plate('Silver brow',P,[(x-.026,.129),(x+.026,.125),(x+.022,.115),(x-.025,.119)],.103,.006,hairsh,.001,.001)
 # helmet like angular ear/cheek guard, open face maintains original identity.
 o=[(side*x,y) for x,y in [(.087,.175),(.122,.169),(.124,.049),(.099,.01),(.087,.058)]]
 layered('Open cheek guard',P,o,lambda x,y:.069-.25*(abs(x)-.09),steel,gold,.011,.79)
P='Hair'
loft('Sculpted hair cap',P,[(.129,0,-.027,.107,.104),(.190,0,-.018,.116,.11),(.248,0,-.012,.096,.093),(.273,0,-.012,.059,.06)],hair,12,.006)
# overlapping swept hair locks, ridges are geometry, not texture
def lock(n,points,widths,material):
 # tapered angular path, cross section follows sweep
 v=[];f=[];N=7
 for k,point in enumerate(points):
  a=Vector(point);t=(Vector(points[min(k+1,len(points)-1)])-Vector(points[max(0,k-1)])).normalized()
  e=t.cross(Vector((0,0,1))).normalized()
  if e.length<.5:e=t.cross(Vector((0,1,0))).normalized()
  g=t.cross(e).normalized()
  r=widths[k]
  for i in range(N):v.append(tuple(a+r*(cos(i*2*pi/N)*e+.65*sin(i*2*pi/N)*g)))
 for k in range(len(points)-1):
  for i in range(N):f.append((k*N+i,k*N+(i+1)%N,(k+1)*N+(i+1)%N,(k+1)*N+i))
 f.extend([tuple(range(N-1,-1,-1)),tuple(range((len(points)-1)*N,len(points)*N))])
 mesh(n,P,v,f,material,.003)
for i in range(6):
 x=-.092+i*.035
 lock('Swept silver forelock',[(x,.226,.025),(x-.022,.244,.087),(x+.025,.194,.117),(x+.04,.132+.015*abs(i-2),.1)],[.037,.035,.026,.004],hairhi if i%3==0 else hair)
for i in range(5):
 x=-.08+i*.039
 lock('Layered nape lock',[(x,.231,-.065),(x+.012,.170,-.117),(x,.074,-.11),(x-.018,.024,-.07)],[.033,.037,.027,.005],hair if i%2 else hairsh)
# armor arms: compact articulated articulated pauldrons and vambraces
for side,sgn in [('R',1),('L',-1)]:
 P='Arm'+side
 loft('Padded upper arm',P,[(.03,0,0,.088,.098),(-.07,sgn*.015,0,.12,.112),(-.225,0,0,.083,.082),(-.315,0,0,.067,.069)],leather,10,.007)
 # angular asymmetrical shoulders, larger shield side
 w=.166 if side=='L' else .149
 for k in range(3):
  dy=-k*.062; ww=w-k*.027;z=.117-k*.011
  o=[(-ww*.70,dy+.059),(sgn*.012-ww*.43,dy+.105),(sgn*.07+ww*.70,dy+.075),(sgn*.063+ww*.79,dy-.026),(ww*.41,dy-.071),(-ww*.52,dy-.056)]
  layered('Overlapped shoulder lame',P,o,lambda x,y:z-.13*abs(x),blue if k==0 else steel,edge if k==0 else dark,.026,.83)
 loft('Shoulder outer armor',P,[(.055,sgn*.035,-.004,.151,.137),(-.025,sgn*.052,-.002,.176,.137),(-.107,sgn*.045,0,.122,.109)],steel,8,.009)
 o=[(-.075,-.165),(.075,-.165),(.069,-.265),(0,-.298),(-.069,-.265)]
 layered('Bicep armour plate',P,o,.089,blue,steel,.012,.78)
 P='Fore'+side
 loft('Elbow articulation',P,[(.040,0,0,.076,.078),(-.035,0,0,.081,.082),(-.08,0,0,.07,.074)],dark,10,.006)
 loft('Tapered vambrace',P,[(-.045,0,0,.08,.081),(-.135,0,0,.098,.096),(-.255,0,0,.073,.078),(-.321,0,0,.058,.063)],steel,8,.007)
 o=[(-.072,-.085),(0,-.052),(.072,-.085),(.064,-.235),(0,-.296),(-.064,-.235)]
 layered('Faceted gauntlet bracer',P,o,.096,blue,dark,.023,.79)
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
  layered('Banded cuisse plate',P,o,.125-k*.006,steel if k else blue,dark,.018,.89)
 loft('Upper thigh side shell',P,[(-.08,0,0,.128,.118),(-.30,0,0,.106,.106),(-.48,0,0,.08,.077)],steel,8,.007)
 P='Knee'+side
 loft('Knee pivot armor',P,[(.067,0,0,.092,.09),(-.017,0,0,.113,.098),(-.101,0,0,.083,.083)],dark,10,.006)
 o=[(-.11,.045),(0,.104),(.11,.045),(.087,-.059),(0,-.121),(-.087,-.059)]
 layered('Angular poleyn',P,o,.101,steel,gold,.036,.81)
 loft('Segmented boot greave',P,[(-.105,0,0,.09,.082),(-.25,0,0,.104,.095),(-.39,0,0,.078,.081),(-.535,0,0,.064,.065)],steel,8,.007)
 o=[(-.077,-.123),(0,-.098),(.077,-.123),(.085,-.28),(.056,-.473),(0,-.53),(-.056,-.473),(-.085,-.28)]
 layered('Ridged greave',P,o,.099,blue,dark,.025,.83)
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
plate('Raised silver perimeter',P,inset(outline,.96),lambda x,y:z(x,y)+.024,.038,steel,.016,.006)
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
  c='cda964' if hard else ('30578a' if cos(5*pi*u+.3*t)>.2 else '213d68')
  if .86<t<.896:c='5277a4'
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
bpy.ops.export_scene.gltf(filepath=str(OUTPUT/"kairon992.glb"),export_format='GLB',export_apply=True,export_yup=True,export_lights=False,export_cameras=False,export_animations=False)
print('GLB_READY',os.path.getsize(str(OUTPUT/"kairon992.glb")),flush=True)
# Save editable model too in project working directory; no applied texture images.
bpy.ops.wm.save_as_mainfile(filepath=str(OUTPUT/"kairon992.blend"))
# Studio preview. Pose arms so the shield and sword read as distinct equipment.
nodes['ArmR'].rotation_euler=(math.radians(-18),0,math.radians(17));nodes['ArmL'].rotation_euler=(math.radians(-10),0,math.radians(-16))
nodes['ForeR'].rotation_euler=(math.radians(-27),0,0);nodes['ForeL'].rotation_euler=(math.radians(-30),0,0)
nodes['ToolR'].rotation_euler=(math.radians(28),math.radians(0),math.radians(-5))
def light(n,p,power,color,size):
 bpy.ops.object.light_add(type='AREA',location=p);o=bpy.context.object;o.name=n;o.data.energy=power;o.data.color=color;o.data.shape='DISK';o.data.size=size;o.rotation_euler=(Vector((0,0,1.2))-o.location).to_track_quat('-Z','Y').to_euler()
light('Key',(-3,-4,5),390,(.83,.91,1),4);light('Warm fill',(4,-2,3.3),280,(1,.8,.58),3);light('Rim',(0,3,4),530,(.55,.77,1),3)
s.world.color=(.17,.17,.17)
bpy.ops.object.camera_add(location=(3.25,-5.0,3.05));cam=bpy.context.object;cam.rotation_euler=(Vector((0,0,1.17))-cam.location).to_track_quat('-Z','Y').to_euler();s.camera=cam;cam.data.type='ORTHO';cam.data.ortho_scale=3.2
s.render.engine='CYCLES';s.cycles.samples=30;s.cycles.use_denoising=False;s.render.resolution_x=650;s.render.resolution_y=740;s.render.resolution_percentage=100
s.render.image_settings.file_format='PNG';s.render.filepath=str(OUTPUT/"kairon992_preview.png")
s.view_settings.view_transform='AgX'
bpy.ops.render.render(write_still=True)
