extends RefCounted

# Continuous joints in the original painted single-piece armor. Two influences
# straddle each seam; equipment is parented to the same pivot as the hand.
static var weighted={}
static func hinge(mesh:MeshInstance3D,key:String,center:float,span:float,above:bool,parts:Array):
 var origin=Vector3.UP*center
 var joint=Node3D.new()
 joint.name=key
 mesh.add_child(joint)
 joint.position=origin
 for part in parts:
  var pos=part.position
  part.reparent(joint,false)
  part.position=pos-origin
 if not weighted.has(key):
  var a=mesh.mesh.surface_get_arrays(0)
  var vertices=a[Mesh.ARRAY_VERTEX]
  var bones=PackedInt32Array()
  var weights=PackedFloat32Array()
  for v in vertices:
   var w=smoothstep(center-span,center+span,v.y)
   if not above: w=1.-w
   bones.append_array(PackedInt32Array([0,1,0,0]))
   weights.append_array(PackedFloat32Array([1.-w,w,0.,0.]))
  a[Mesh.ARRAY_BONES]=bones
  a[Mesh.ARRAY_WEIGHTS]=weights
  var surface=ArrayMesh.new()
  surface.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
  surface.surface_set_material(0,mesh.mesh.surface_get_material(0))
  weighted[key]=surface
 var sk=Skeleton3D.new()
 mesh.add_child(sk)
 sk.add_bone("Base")
 sk.add_bone(key)
 sk.set_bone_parent(1,0)
 sk.set_bone_rest(1,Transform3D(Basis.IDENTITY,origin))
 sk.reset_bone_poses()
 mesh.mesh=weighted[key]
 mesh.skin=sk.create_skin_from_rest_transforms()
 mesh.skeleton=mesh.get_path_to(sk)
 mesh.extra_cull_margin=.4
 return [joint,sk]

static func rotate(pair,q):
 pair[0].quaternion=q
 if pair[1]!=null: pair[1].set_bone_pose_rotation(1,q)

static func armor(m):
 var r=m.rig921
 # New forged armor has physically separated rigid pieces and actual joint pivots.
 # Keep the existing IK/pose interface without bending metal plates.
 if m.get("kairon992",false):
  m.spine930=[r.UpperSpine,null]
  m.hand930=[r.WristR,null]
  m.guard930=[r.WristL,null]
  m.soles930=[[r.AnkleR,null],[r.AnkleL,null]]
  m.chains930=[[r.LegR,r.KneeR,r.AnkleR],[r.LegL,r.KneeL,r.AnkleL]]
  return
 m.spine930=hinge(r.Chest,"UpperSpine",.245,.172,true,[r.ArmR,r.ArmL,r.Head,r.Mantle])
 m.hand930=hinge(r.ForeR,"SwordWrist",-.325,.048,false,[r.ToolR])
 m.guard930=hinge(r.ForeL,"ShieldWrist",-.325,.048,false,[r.Shield])
 m.soles930=[hinge(r.KneeR,"AnkleR",-.566,.062,false,[]),hinge(r.KneeL,"AnkleL",-.566,.062,false,[])]
 m.chains930=[[r.LegR,r.KneeR,m.soles930[0][0]],[r.LegL,r.KneeL,m.soles930[1][0]]]

# One cycle is two steps. The planted section travels backwards at ground
# velocity, and the return curve matches that velocity at both boundaries.
static func clock(m,move,speed,dt,lock=false):
 var now=m.node.global_position
 var delta=now-m.get("last930",now)
 m.last930=now
 var blend=move_toward(float(m.get("blend930",0.)),1. if move else 0.,dt*(9. if move else 7.))
 if lock: blend=0.
 var distance=delta.length()
 if distance>maxf(.65,dt*12.): distance=0.
 var pace=clampf(speed,1.8,8.)
 var cycle=clampf(1.65+.215*pace,2.,2.84)
 var phase=m.get("step930",.175)
 if move and not lock:
  phase=fposmod(phase+(distance if distance>.00001 else dt*pace)/cycle,1.)
 m.step930=phase
 m.blend930=blend
 m.cycle930=cycle
 m.swing930=sin(TAU*(phase-.175))*blend
 m.weight930=cos(TAU*(phase-.175))*blend

static func foot(m,side,knight):
 var p=fposmod(m.step930+side*.5,1.)
 var stride=m.cycle930
 var stance=.35
 var z=(stance*.5-p)*stride
 var h=0.
 if p>stance:
  var x=(p-stance)/(1.-stance)
  z+=stride*smoothstep(.045,.94,x)
  h=.325*pow(sin(PI*x),1.55)*(1.+.32*cos(PI*x))
 var sign_x=(1. if side==0 else -1.)*(1. if knight else -1.)
 return Vector3(sign_x*(.166 if knight else .194),h,z+.028) + Vector3.UP*(.161 if knight else .1734)

# Analytic two-link solve in body coordinates. The forward pole avoids a knee
# flip at near full extension. Use each model's actual (non-axial) rest offsets.
static func solve(m,side,target,basis,weight,knight):
 var chain=m.chains930[side] if knight else m.legs914[side]
 var thigh=chain[0]
 var shin=chain[1]
 var ankle=chain[2]
 var local=m.body.global_transform.affine_inverse()*thigh.get_parent().global_transform
 var delta=target-local*thigh.position
 var a=shin.position.length()
 var b=ankle.position.length()
 var d=clampf(delta.length(),absf(a-b)+.001,a+b-.001)
 var axis=delta.normalized()
 var pole=(Vector3.BACK+Vector3.RIGHT*signf(thigh.position.x)*.085).slide(axis).normalized()
 var length_a=(a*a-b*b+d*d)/(2.*d)
 var knee=axis*length_a+pole*sqrt(maxf(0.,a*a-length_a*length_a))
 var up=Quaternion(shin.position.normalized(),knee.normalized())
 var down=Quaternion(ankle.position.normalized(),(axis*d-knee).normalized())
 var hip=local.basis.orthonormalized().get_rotation_quaternion()
 thigh.quaternion=thigh.quaternion.slerp(hip.inverse()*up,weight)
 shin.quaternion=shin.quaternion.slerp(up.inverse()*down,weight)
 var q=down.inverse()*basis.get_rotation_quaternion()
 if knight: rotate(m.soles930[side],q)
 else: ankle.quaternion=ankle.quaternion.slerp(q,weight)

static func legs(m,knight,brace=0.,lunge=0.,rush=0.,hold=0.):
 var w=m.blend930
 for i in 2:
  var p=fposmod(m.step930+i*.5,1.)
  var x=clampf((p-.35)/.65,0.,1.)
  var toe=.69*pow(sin(PI*x),2.)*(1.+.66*cos(PI*x))-.105*pow(sin(PI*x),2.)*x
  var side=1. if i==0 else -1.
  var at=foot(m,i,knight)
  if knight:
   var plant=Vector3(side*(.264+.062*brace+.034*hold),.161,side*(-.225-.065*hold-.42*lunge)+.26*maxf(0.,-lunge))
   at=plant.lerp(at,w)
   if rush>.001:
    var phase=m.rush930+i*PI
    at=at.lerp(Vector3(side*.18,.161+.28*maxf(0.,sin(phase)),.40*cos(phase)),rush)
  var yaw=side*(.145-.095*w)*(1. if knight else -1.)+(.19*hold if i==0 else .075*hold)
  solve(m,i,at,Basis.from_euler(Vector3(toe*w,yaw,0.)),1. if knight else w,knight)
