extends RefCounted
const V=preload("res://scripts/visual.gd")
const FLOOR=preload("res://scripts/causeway933.gd")
# One geometry definition shared by playable boundaries, brush layout and fog.
# Negative Z is the far/upper rail; positive Z is the lower rail.
static func width(x:float,side:float=1.)->float:
 var a=absf(x)
 var base=9.2 if side>=0. else 8.0
 var span=8.2 if side>=0. else 11.
 var depth=4.3 if side>=0. else 1.05
 var pocket=depth*.5*(1.+cos(PI*clampf(a/span,0.,1.)))
 return base+pocket+(19.5-base)*clampf((a-54.)/5.,0.,1.)

static func regions()->Array:
 var out=[]
 for x in [-8.6,8.6]:
  var edge=width(x,-1.)
  out.append(Rect2(Vector2(x-2.4,-edge-.3),Vector2(4.8,2.60)))
 for x in [-11.0,11.0]:
  out.append(Rect2(Vector2(x-2.5,6.75),Vector2(5.,2.78)))
 # Brush beside the wall, within the alcove rather than sealing its entrance.
 out.append(Rect2(Vector2(.6,9.2),Vector2(2.15,2.25)))
 return out

static func wall_rect()->Rect2:
 return Rect2(Vector2(-1.8,7.8),Vector2(3.35,1.35))

static func relic_positions()->Array:
 return [Vector3(-17,0,7.9),Vector3(17,0,7.9),Vector3(-34,0,7.9),Vector3(34,0,7.9),Vector3(0,0,12.0)]

static func extend(g):
 # Retire the straight parapets and old mid-bridge decorations where the new coves are built.
 for n in g.arena.get_children():
  if not n is MeshInstance3D: continue
  var p=n.position*g.arena.scale
  if n.mesh is BoxMesh and n.mesh.size.x>100. and absf(p.z)<.01 and p.y> -2. and p.y<0.:
   n.mesh=n.mesh.duplicate(); n.mesh.size.z=13.8/g.arena.scale.z
  if p.y>=.0 and absf(p.x)<=55. and absf(absf(p.z)-8.7*g.arena.scale.z)<1.35:
   n.hide()
  elif p.y>=.0 and absf(p.x)<53. and absf(p.z)>width(p.x,signf(p.z))-.25 and absf(p.z)<16.:
   n.hide()
 for n in g.world.get_children():
  if n is MeshInstance3D and n.position.y>-.5 and absf(n.position.x)<15. and absf(n.position.z)>10.5 and absf(n.position.z)<15.3:
   n.hide()
 var root=Node3D.new()
 root.name="Frostbank978"
 g.world.add_child(root)
 # Flat, tiled floor extends to each cove. A lower continuous foundation gives the expanded bridge depth.
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var rim=SurfaceTool.new()
 rim.begin(Mesh.PRIMITIVE_TRIANGLES)
 for side in [-1.,1.]:
  for k in range(-54,54):
   var a=float(k)
   var b=a+1.
   var wa=width(a,side)+.47
   var wb=width(b,side)+.47
   var inner=6.9
   var tone=Color("71899a").lightened(.017*posmod(k,5))
   var v0=Vector3(a,.013,side*inner)
   var v1=Vector3(b,.013,side*inner)
   var v2=Vector3(b,.013,side*wb)
   var v3=Vector3(a,.013,side*wa)
   if side>0.: FLOOR.quad(st,v0,v1,v2,v3,tone)
   else: FLOOR.quad(st,v3,v2,v1,v0,tone)
   # Seams follow the same outer contour, not a rectangular invisible collision wall.
   if k%3==0:
    FLOOR.quad(st,Vector3(a,.017,side*inner),Vector3(a+.035,.017,side*inner),Vector3(a+.035,.017,side*wa),Vector3(a,.017,side*wa),Color("536c7c"))
   var aa=Vector3(a,0.,side*(width(a,side)+.35))
   var bb=Vector3(b,0.,side*(width(b,side)+.35))
   var out=Vector3(0,0,side*.58)
   FLOOR.quad(rim,Vector3(a,-1.2,side*wa),Vector3(b,-1.2,side*wb),Vector3(b,.015,side*wb),Vector3(a,.015,side*wa),Color("394d61"))
   FLOOR.quad(rim,aa,bb,bb+Vector3.UP*.72,aa+Vector3.UP*.72,Color("50697c"))
   FLOOR.quad(rim,aa+Vector3.UP*.72,bb+Vector3.UP*.72,bb+Vector3.UP*.72+out,aa+Vector3.UP*.72+out,Color("9aafb9"))
   FLOOR.quad(rim,aa+out,bb+out,bb+out+Vector3.UP*.72,aa+out+Vector3.UP*.72,Color("415a70"))
   if k%6==0 or k in [-13,-8,8,13]:
    V.box(root,aa+Vector3.UP*.48,Vector3(.68,.96,.63),Color("5a7387"))
    V.box(root,aa+Vector3.UP*.98,Vector3(.82,.15,.78),Color("a2b3bd"))
  # connect the bridge rail to the existing rear plazas.
  for flank in [-1.,1.]:
   var a=Vector3(flank*54.,.43,side*(width(54.,side)+.42))
   var b=Vector3(flank*59.,.43,side*(width(59.,side)+.42))
   var wall=V.box(root,(a+b)*.5,Vector3(a.distance_to(b),.86,.70),Color("60788b"))
   wall.rotation.y=atan2(-(b-a).z,(b-a).x)
 # Detached stone island: both ends remain open, with a separate brush at its rear.
 var r=wall_rect()
 var center=r.get_center()
 var wall_center=Vector3(center.x,0,center.y)
 g.obstacles.append({"pos":wall_center,"size":r.size*.5})
 V.box(root,wall_center+Vector3.UP*.68,Vector3(r.size.x,1.36,r.size.y),Color("40586a"))
 V.box(root,wall_center+Vector3.UP*1.43,Vector3(r.size.x+.14,.16,r.size.y+.14),Color("a4b4bf"))
 for x in [r.position.x+.28,r.end.x-.28]:
  V.box(root,Vector3(x,.8,center.y),Vector3(.55,1.6,r.size.y+.1),Color("546e81"))
  V.box(root,Vector3(x,1.66,center.y),Vector3(.64,.12,r.size.y+.16),Color("bac8ce"))
 # Neutral stat shrine, a distinct gilded crystal with no collision. Its cooldown uses
 # the same replicated relic array so both online clients see identical availability.
 var shrine=Node3D.new()
 g.world.add_child(shrine)
 shrine.position=relic_positions()[4]
 V.cylinder(shrine,Vector3(0,.09,0),.88,1.02,.18,Color("43556d"),0,10)
 V.cylinder(shrine,Vector3(0,.22,0),.68,.86,.15,Color("b08743"),.12,8)
 V.ring(shrine,Vector3(0,.33,0),.82,Color("ffdb83"),.045)
 V.cylinder(shrine,Vector3(0,.72,0),.38,0.,.75,Color("ffcd59"),.65,6)
 V.cylinder(shrine,Vector3(0,1.31,0),0.,.38,.45,Color("ffdf90"),.7,6)
 g.relic_nodes.append(shrine)
 g.relics.append(120.)
 var floor=FLOOR.draw_mesh(root,st,"CovePaving978")
 floor.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
 var wall=FLOOR.draw_mesh(root,rim,"CoveParapet978")
 wall.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
