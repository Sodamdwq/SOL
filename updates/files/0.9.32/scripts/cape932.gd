extends RefCounted

# A pinned 5 x 7 spring lattice drives the continuous pleated mesh.
static var cloth:ArrayMesh
var sk:Skeleton3D
var pos:Array[Vector3]=[]
var vel:Array[Vector3]=[]
var previous:Vector3
var facing:float
var speed=0.
var stamp=-100.

func _init(mesh:MeshInstance3D):
 if cloth==null:
  var a=mesh.mesh.surface_get_arrays(0)
  var ids=PackedInt32Array()
  var weights=PackedFloat32Array()
  for v in a[Mesh.ARRAY_VERTEX]:
   var depth=clampf((.032-v.y)/1.52,0.,1.)
   var x=clampf(2.+2.*v.x/(.235+.299*pow(depth,.84)),0.,4.)
   var y=depth*6.
   var i=mini(3,int(x))
   var j=mini(5,int(y))
   var b=j*5+i
   x-=i
   y-=j
   ids.append_array(PackedInt32Array([b,b+1,b+5,b+6]))
   weights.append_array(PackedFloat32Array([(1.-x)*(1.-y),x*(1.-y),y*(1.-x),x*y]))
  a[Mesh.ARRAY_BONES]=ids
  a[Mesh.ARRAY_WEIGHTS]=weights
  cloth=ArrayMesh.new()
  cloth.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
  cloth.surface_set_material(0,mesh.mesh.surface_get_material(0))
 sk=Skeleton3D.new()
 mesh.add_child(sk)
 for i in 35: sk.add_bone("Fold%d"%i)
 sk.reset_bone_poses()
 mesh.mesh=cloth
 mesh.skin=sk.create_skin_from_rest_transforms()
 mesh.skeleton=mesh.get_path_to(sk)
 mesh.extra_cull_margin=1.5
 pos.resize(35)
 vel.resize(35)

func step(body:Node3D,mesh:MeshInstance3D,t:float,dt:float):
 if dt<=0.:return
 var basis=body.global_basis.orthonormalized()
 var yaw=atan2(basis.z.x,basis.z.z)
 var distance=body.global_position.distance_to(previous)
 var reset=distance>2. or dt>.16 or t-stamp>.2 or t<stamp
 var turn=clampf(angle_difference(facing,yaw),-.8,.8)
 var now=minf(11.,distance/dt)
 if reset:
  pos.fill(Vector3.ZERO)
  vel.fill(Vector3.ZERO)
  now=0.
  speed=0.
  turn=0.
 previous=body.global_position
 facing=yaw
 stamp=t
 # Counter the trunk pitch so a deep lunge doesn't pull the hem through the legs.
 var frame=body.global_transform.affine_inverse()*mesh.global_transform
 var rot=frame.basis.orthonormalized()
 var inv=rot.transposed()
 var run=minf(1.48,now*.202)
 var wind=run*(.8+.2*run)
 var steps=ceili(minf(.08,dt)*100.)
 var h=minf(.08,dt)/steps
 for j in range(1,7):
  var f=j/6.
  var wave=t*(4.+minf(now,5.)*1.9)-6.*f
  for c in 5:
   var n=j*5+c
   var side=(c-2)*.5
   var flap=sin(wave+side*2.2)
   vel[n]+=Vector3(turn*4.2,.032*absf(turn),-.23*(now-speed)+side*turn*1.25)*f
   var back=wind*(.58+.085*flap+.045*side*side)
   var goal=Vector3((.014+.083*run)*sin(wave*.86+side),.05+back*back*.44+.038*run*flap,-.046-back+.018*flap)*f
   for k in steps:
    var neighbors=pos[n-5]-pos[n]
    if j<6:neighbors+=pos[n+5]-pos[n]
    if c>0:neighbors+=pos[n-1]-pos[n]
    if c<4:neighbors+=pos[n+1]-pos[n]
    vel[n]+=((goal-pos[n])*(126.-60.*f)+neighbors*46.-vel[n]*(17.-7.*f))*h
    pos[n]+=vel[n]*h
   pos[n].z=minf(.035*f,pos[n].z)
   pos[n].x=clampf(pos[n].x,-.56*f,.56*f)
   var rest=Vector3(side*(.235+.299*pow(f,.84)),.032-f*(1.555-.151*pow(absf(side),5.)+.040*cos(3.*PI*side)),-.105-.27*f+.08*side*side)
   var p=rot*rest
   var target=p.lerp(rest,smoothstep(0.,.65,f))+pos[n]
   target.y=maxf(target.y,.115-frame.origin.y)
   target.z=minf(target.z,-.12-.22*f-frame.origin.z)
   sk.set_bone_pose_position(n,inv*(target-p))
 speed=now
