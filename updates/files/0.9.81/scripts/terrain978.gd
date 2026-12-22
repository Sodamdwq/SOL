extends RefCounted
const V=preload("res://scripts/visual.gd")
const FLOOR=preload("res://scripts/causeway933.gd")
# One geometry definition shared by playable boundaries, brush layout and fog.
# Negative Z is the far/upper rail; positive Z is the lower rail.
# Geometry in world coordinates: a crescent indentation on the far bank
# and a much deeper, round pocket on the near bank.
static func width(x:float,side:float=1.)->float:
 var a=absf(x)
 var base=9.2 if side>=0. else 8.0
 var curve=10.2*sqrt(maxf(0.,1.-pow(a/10.8,2.))) if side>=0. else -3.7*.5*(1.+cos(PI*clampf(a/12.8,0.,1.)))
 return base+curve+(19.5-base)*clampf((a-54.)/5.,0.,1.)

static func regions()->Array:
 return [
  Rect2(Vector2(-9.9,-4.7),Vector2(4.3,1.9)),
  Rect2(Vector2(5.6,-4.7),Vector2(4.3,1.9)),
  Rect2(Vector2(-15.6,6.9),Vector2(4.3,1.9)),
  Rect2(Vector2(11.3,6.9),Vector2(4.3,1.9)),
  Rect2(Vector2(-.4,10.15),Vector2(2.55,1.8))
 ]

static func wall_rect()->Rect2:
 return Rect2(Vector2(-1.6,8.65),Vector2(2.85,1.25))

static func relic_positions()->Array:
 return [Vector3(-17,0,7.9),Vector3(17,0,7.9),Vector3(-34,0,7.9),Vector3(34,0,7.9),Vector3(0,0,16.7)]

static func extend(g):
 # Remove underlying rectangular lane slabs, rails and objects that would
 # otherwise remain visible beyond the narrowed bank or inside the new pocket.
 for n in g.arena.get_children():
  if not n is MeshInstance3D: continue
  var p=n.position*g.arena.scale
  if n.mesh is BoxMesh and n.mesh.size.x>100. and absf(p.z)<.01 and p.y> -2. and p.y<0.:
   n.hide()
  elif n.mesh is BoxMesh and n.mesh.size.x>60. and absf(p.z)>7. and p.y>=0. and p.y<.05:
   n.hide()
  elif p.y>=0. and absf(p.x)<=55. and absf(absf(p.z)-8.7*g.arena.scale.z)<1.5:
   n.hide()
  elif p.y>=0. and absf(p.x)<53. and absf(p.z)>width(p.x,signf(p.z))-.25 and absf(p.z)<24.:
   n.hide()
  elif absf(p.x)<13. and p.z>8.5 and p.z<22.:
   n.hide()
 for n in g.world.get_children():
  if n is MeshInstance3D and absf(n.position.x)<13.5 and n.position.z>8.6 and n.position.z<21.:
   n.hide()
 var root=Node3D.new()
 root.name="Frostbank978"
 g.world.add_child(root)
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var rim=SurfaceTool.new()
 rim.begin(Mesh.PRIMITIVE_TRIANGLES)
 # The main floor itself follows the new outline. It is not an addition
 # laid over the previous rectangular bridge.
 for k in range(-108,108):
  var a=k*.5
  var b=a+.5
  var lo_a=-width(a,-1.)-.40
  var lo_b=-width(b,-1.)-.40
  var hi_a=width(a,1.)+.40
  var hi_b=width(b,1.)+.40
  for row in range(-8,8):
   var z=float(row)*2.7
   var a0=clampf(z,lo_a,hi_a)
   var a1=clampf(z+2.7,lo_a,hi_a)
   var b0=clampf(z,lo_b,hi_b)
   var b1=clampf(z+2.7,lo_b,hi_b)
   if a1-a0<.0001 and b1-b0<.0001: continue
   var offset=1.5 if posmod(row,2)==1 else 0.
   var col=Color("71899a").lightened(.012*posmod(floori((a+offset)/4.5)+row,4))
   FLOOR.quad(st,Vector3(a,.013,a0),Vector3(b,.013,b0),Vector3(b,.013,b1),Vector3(a,.013,a1),col)
   var seam_a=minf(a1,a0+.033)
   var seam_b=minf(b1,b0+.033)
   FLOOR.quad(st,Vector3(a,.017,a0),Vector3(b,.017,b0),Vector3(b,.017,seam_b),Vector3(a,.017,seam_a),Color("526878"))
   if posmod(k+roundi(offset*2.),9)==0:
    FLOOR.quad(st,Vector3(a,.017,a0),Vector3(a+.026,.017,lerpf(a0,b0,.052)),Vector3(a+.026,.017,lerpf(a1,b1,.052)),Vector3(a,.017,a1),Color("526878"))
  for side in [-1.,1.]:
   var aa=Vector3(a,0.,side*(width(a,side)+.35))
   var bb=Vector3(b,0.,side*(width(b,side)+.35))
   var out=Vector3(0,0,side*.56)
   FLOOR.quad(rim,aa-Vector3.UP*1.45,bb-Vector3.UP*1.45,bb,aa,Color("394d61"))
   FLOOR.quad(rim,aa,bb,bb+Vector3.UP*.72,aa+Vector3.UP*.72,Color("50697c"))
   FLOOR.quad(rim,aa+Vector3.UP*.72,bb+Vector3.UP*.72,bb+Vector3.UP*.72+out,aa+Vector3.UP*.72+out,Color("9aafb9"))
   FLOOR.quad(rim,aa+out,bb+out,bb+out+Vector3.UP*.72,aa+out+Vector3.UP*.72,Color("415a70"))
   if k%10==0:
    V.box(root,aa+Vector3.UP*.48,Vector3(.63,.96,.63),Color("5a7387"))
    V.box(root,aa+Vector3.UP*.98,Vector3(.76,.15,.78),Color("a2b3bd"))
 for side in [-1.,1.]:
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
 # Permanent plinth; the three-hit crystal itself is a neutral unit.
 var shrine=Node3D.new()
 shrine.name="DawnShrine981"
 g.world.add_child(shrine)
 shrine.position=relic_positions()[4]
 V.cylinder(shrine,Vector3(0,.09,0),1.35,1.48,.18,Color("43556d"),0,12)
 V.cylinder(shrine,Vector3(0,.22,0),1.12,1.32,.15,Color("b08743"),.10,10)
 V.ring(shrine,Vector3(0,.32,0),1.18,Color("ffdb83"),.045)
 V.ring(shrine,Vector3(0,.32,0),.85,Color("aa863c"),.03)
 g.relic_nodes.append(shrine)
 g.relics.append(120.)
 var floor=FLOOR.draw_mesh(root,st,"CovePaving978")
 floor.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
 var wall=FLOOR.draw_mesh(root,rim,"CoveParapet978")
 wall.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
