extends RefCounted
# Visual-only sword choreography. The weapon trajectory is authored first;
# the real imported limbs follow it with length-preserving two-bone IK.
# Missing optional weighted joints are skipped, not replaced by fake bones.
static func normalized839(v:Vector3,fallback:Vector3)->Vector3:
 return v.normalized() if v.length_squared()>.000001 else fallback.normalized()

static func name839(s:String)->String:
 var out=""
 for c in s.to_lower():
  if c in "abcdefghijklmnopqrstuvwxyz0123456789": out+=c
 return out

static func descendant839(sk:Skeleton3D,i:int,parent:int)->bool:
 var depth=0
 while i>=0 and depth<128:
  if i==parent: return true
  i=sk.get_bone_parent(i)
  depth+=1
 return false

static func depth839(sk:Skeleton3D,i:int)->int:
 var d=0
 while i>=0 and d<128:
  i=sk.get_bone_parent(i); d+=1
 return d

static func child839(sk:Skeleton3D,i:int)->int:
 for j in range(sk.get_bone_count()):
  if sk.get_bone_parent(j)==i: return j
 return -1

static func body_point839(body:Node3D,sk:Skeleton3D,i:int)->Vector3:
 return body.to_local(sk.to_global(sk.get_bone_global_pose(i).origin))

static func rest_point839(body:Node3D,sk:Skeleton3D,i:int)->Vector3:
 return body.to_local(sk.to_global(sk.get_bone_global_rest(i).origin))

static func local_point839(body:Node3D,sk:Skeleton3D,p:Vector3)->Vector3:
 return sk.to_local(body.to_global(p))

static func world_basis839(body:Node3D,sk:Skeleton3D)->Basis:
 return (body.global_transform.affine_inverse()*sk.global_transform).basis.orthonormalized()

static func set_global_basis839(sk:Skeleton3D,i:int,b:Basis):
 var par=sk.get_bone_parent(i)
 var pb=Basis.IDENTITY if par<0 else sk.get_bone_global_pose(par).basis.orthonormalized()
 sk.set_bone_pose_rotation(i,(pb.inverse()*b.orthonormalized()).get_rotation_quaternion())
 sk.force_update_all_bone_transforms()

static func swing839(sk:Skeleton3D,i:int,from:Vector3,to:Vector3,weight:float):
 if from.length_squared()<.0000001 or to.length_squared()<.0000001: return
 var b=sk.get_bone_global_pose(i).basis.orthonormalized()
 var q=Quaternion(from.normalized(),to.normalized())
 set_global_basis839(sk,i,Basis(Quaternion.IDENTITY.slerp(q,weight))*b)

# Analytic IK: preserve the mesh's existing arm/leg lengths and bend plane.
static func limb839(body:Node3D,sk:Skeleton3D,a:int,b:int,c:int,target:Vector3,pole:Vector3,weight:float):
 if weight<=.001: return
 var p=sk.get_bone_global_pose(a).origin
 var mid=sk.get_bone_global_pose(b).origin
 var end=sk.get_bone_global_pose(c).origin
 var l1=p.distance_to(mid)
 var l2=mid.distance_to(end)
 if minf(l1,l2)<.0001: return
 var goal=end.lerp(local_point839(body,sk,target),clampf(weight,0,1))
 var v=goal-p
 var d=clampf(v.length(),absf(l1-l2)+.0001,(l1+l2)*.992)
 var axis=normalized839(v,end-p)
 var pole_v=local_point839(body,sk,pole)-p
 var bend=pole_v-axis*pole_v.dot(axis)
 if bend.length_squared()<.000001: bend=(mid-p)-axis*(mid-p).dot(axis)
 if bend.length_squared()<.000001: bend=axis.cross(Vector3.UP)
 if bend.length_squared()<.000001: bend=axis.cross(Vector3.RIGHT)
 bend=bend.normalized()
 var along=(l1*l1+d*d-l2*l2)/(2.0*d)
 var height=sqrt(maxf(0.0,l1*l1-along*along))
 var elbow=p+axis*along+bend*height
 swing839(sk,a,mid-p,elbow-p,1.0)
 mid=sk.get_bone_global_pose(b).origin
 end=sk.get_bone_global_pose(c).origin
 swing839(sk,b,end-mid,p+axis*d-mid,1.0)

static func hand_info839(body:Node3D,sk:Skeleton3D,hand:int,forearm:int)->Dictionary:
 var fingers={}
 for label in ["thumb","index","middle","ring","pinky"]:
  var chain=[]
  for i in range(sk.get_bone_count()):
   if i==hand or not descendant839(sk,i,hand): continue
   var n=name839(sk.get_bone_name(i))
   if n.contains("tip") or n.ends_with("end"): continue
   if n.contains(label) or (label=="pinky" and n.contains("little")):
    chain.append(i)
  chain.sort_custom(func(a,b): return depth839(sk,a)<depth839(sk,b))
  if chain.size()>3: chain=chain.slice(0,3)
  fingers[label]=chain
 var rest=sk.get_bone_global_rest(hand)
 var wrist=rest.origin
 var long=normalized839(wrist-sk.get_bone_global_rest(forearm).origin,Vector3.DOWN)
 var width=Vector3.ZERO
 var palm_length=.055
 if not fingers.middle.is_empty():
  var delta=sk.get_bone_global_rest(fingers.middle[0]).origin-wrist
  if delta.length_squared()>.000001:
   long=delta.normalized()
   palm_length=rest_point839(body,sk,hand).distance_to(rest_point839(body,sk,fingers.middle[0]))*.67
 if not fingers.index.is_empty() and not fingers.pinky.is_empty():
  width=sk.get_bone_global_rest(fingers.index[0]).origin-sk.get_bone_global_rest(fingers.pinky[0]).origin
 width-=long*width.dot(long)
 if width.length_squared()<.000001:
  width=rest.basis.x-long*rest.basis.x.dot(long)
 if width.length_squared()<.000001: width=long.cross(Vector3.FORWARD)
 width=normalized839(width,Vector3.RIGHT)
 var normal=width.cross(long).normalized()
 var local_frame=rest.basis.orthonormalized().inverse()*Basis(width,long,normal)
 var joints=[]
 for label in fingers:
  var chain:Array=fingers[label]
  for j in range(chain.size()):
   var i:int=chain[j]
   var r=sk.get_bone_global_rest(i)
   var next=child839(sk,i)
   var dir=long
   if j+1<chain.size(): next=chain[j+1]
   if next>=0: dir=normalized839(sk.get_bone_global_rest(next).origin-r.origin,long)
   elif j>0: dir=normalized839(r.origin-sk.get_bone_global_rest(chain[j-1]).origin,long)
   var inward=-normal
   if label=="thumb": inward=-width*.65-normal*.75
   var axis=dir.cross(inward)
   if axis.length_squared()<.000001: axis=width
   joints.append({"i":i,"axis":r.basis.orthonormalized().inverse()*axis.normalized(),"rest":sk.get_bone_rest(i).basis.orthonormalized().get_rotation_quaternion(),"angle":[58.0,77.0,46.0][mini(j,2)]*(.60 if label=="thumb" else 1.0)})
 return {"frame":local_frame,"length":clampf(palm_length,.025,.105),"joints":joints}

static func init839(m:Dictionary):
 var sk:Skeleton3D=m.mesh_skeleton837
 var body:Node3D=m.body
 var mp:Dictionary=m.mesh_mapping837
 var right=hand_info839(body,sk,int(mp[11]),int(mp[10]))
 var left=hand_info839(body,sk,int(mp[8]),int(mp[7]))
 var feet=[]
 for pair in [[12,13,14],[15,16,17]]:
  var foot:int=mp[pair[2]]
  var toe=-1
  for i in range(sk.get_bone_count()):
   if i!=foot and descendant839(sk,i,foot) and name839(sk.get_bone_name(i)).contains("toe"):
    toe=i
    break
  feet.append({"upper":mp[pair[0]],"lower":mp[pair[1]],"foot":foot,"toe":toe,"rest":rest_point839(body,sk,foot)})
 var extras=[]
 for i in range(sk.get_bone_count()):
  var n=name839(sk.get_bone_name(i))
  if n.contains("clavicle") or n.contains("collar") or n.contains("shoulder"):
   if not i in mp.values():
    if descendant839(sk,int(mp[9]),i): extras.append({"i":i,"side":1.0})
    elif descendant839(sk,int(mp[6]),i): extras.append({"i":i,"side":-1.0})
 m.ik839={"right":right,"left":left,"feet":feet,"clavicles":extras,"last_kind":-99,"smooth":0.0}
 print("SOL Akane precision rig: weighted finger joints ",right.joints.size()+left.joints.size(),", toe joints ",int(feet[0].toe>=0)+int(feet[1].toe>=0),", clavicles ",extras.size())

static func grip839(sk:Skeleton3D,info:Dictionary,strength:float):
 for j in info.joints:
  var q:Quaternion=j.rest
  var axis:Vector3=j.axis
  sk.set_bone_pose_rotation(int(j.i),q*Quaternion(axis,deg_to_rad(float(j.angle)*strength)))

# Each key contains time, blade azimuth, elevation, grip height and reach.
# Three different physical cuts, rather than one arm swing played backwards.
static func key839(kind:int,variant:int,reverse:bool)->Array:
 if kind==1:
  return [[0.,44.,-24.,.99,.31],[.16,9.,72.,1.31,.39],[.40,-8.,58.,1.22,.32],[.73,-8.,63.,1.25,.36],[1.,44.,-24.,.99,.31]]
 if kind==2:
  if reverse: return [[0.,44.,-24.,.99,.31],[.10,-110.,-14.,.97,.19],[.50,-100.,-14.,.97,.19],[.76,72.,31.,1.19,.47],[1.,44.,-24.,.99,.31]]
  return [[0.,44.,-24.,.99,.31],[.10,128.,-13.,.96,.19],[.50,118.,-16.,.96,.19],[.76,-72.,-20.,1.08,.49],[1.,44.,-24.,.99,.31]]
 if kind==3:
  return [[0.,110.,44.,1.33,.22],[.14,95.,39.,1.31,.25],[.34,31.,10.,1.23,.46],[.57,-64.,-9.,1.14,.47],[.78,-112.,-28.,1.02,.30],[1.,44.,-24.,.99,.31]]
 if kind==4:
  return [[0.,44.,-24.,.99,.31],[.30,108.,47.,1.38,.22],[1.,108.,47.,1.38,.22]]
 if kind==0: variant=1 if reverse else 0
 if variant==1:
  return [[0.,44.,-24.,.99,.31],[.16,-112.,-41.,.94,.24],[.34,-62.,-31.,1.03,.42],[.51,26.,23.,1.24,.50],[.72,111.,57.,1.37,.30],[1.,44.,-24.,.99,.31]]
 if variant==2:
  return [[0.,44.,-24.,.99,.31],[.18,117.,8.,1.14,.23],[.36,67.,6.,1.15,.44],[.54,-31.,4.,1.14,.50],[.74,-115.,-5.,1.10,.31],[1.,44.,-24.,.99,.31]]
 return [[0.,44.,-24.,.99,.31],[.16,104.,63.,1.42,.24],[.33,65.,47.,1.39,.40],[.51,-31.,-20.,1.11,.50],[.72,-106.,-48.,.92,.31],[1.,44.,-24.,.99,.31]]

static func sample839(keys:Array,p:float)->Vector4:
 for j in range(1,keys.size()):
  if p<=float(keys[j][0]):
   var a:Array=keys[j-1]
   var b:Array=keys[j]
   var w=clampf((p-float(a[0]))/maxf(.001,float(b[0])-float(a[0])),0,1)
   # Linear angular velocity through the cut; ease only into preparation/recovery.
   if j==1 or j==keys.size()-1: w=w*w*(3.0-2.0*w)
   return Vector4(lerpf(a[1],b[1],w),lerpf(a[2],b[2],w),lerpf(a[3],b[3],w),lerpf(a[4],b[4],w))
 var last:Array=keys[-1]
 return Vector4(last[1],last[2],last[3],last[4])

static func dir839(v:Vector4)->Vector3:
 var a=deg_to_rad(v.x)
 var e=deg_to_rad(v.y)
 return Vector3(sin(a)*cos(e),sin(e),cos(a)*cos(e))

static func sword_basis839(direction:Vector3,tangent:Vector3)->Basis:
 var z=direction.normalized()
 var x=-tangent+z*tangent.dot(z)
 if x.length_squared()<.000001: x=Vector3.UP.cross(z)
 if x.length_squared()<.000001: x=Vector3.RIGHT
 x=x.normalized()
 var y=z.cross(x).normalized()
 return Basis(y.cross(z).normalized(),y,z)

static func aim_hand839(body:Node3D,sk:Skeleton3D,hand:int,fore:int,info:Dictionary,blade:Basis,weight:float,side:float):
 var current=sk.get_bone_global_pose(hand).basis.orthonormalized()
 var direction=body_point839(body,sk,hand)-body_point839(body,sk,fore)
 var across=blade.z*side
 var long=direction-across*direction.dot(across)
 long=normalized839(long,blade.y)
 var normal=across.cross(long).normalized()
 var desired=world_basis839(body,sk).inverse()*Basis(across,long,normal)*info.frame.inverse()
 set_global_basis839(sk,hand,Basis(current.get_rotation_quaternion().slerp(desired.orthonormalized().get_rotation_quaternion(),weight)))

static func feet839(m:Dictionary,body:Node3D,sk:Skeleton3D,kind:int,p:float,weight:float,dt:float):
 var state:Dictionary=m.ik839
 var phase=float(m.get("gait_clock838",0.0))*13.2
 var running=weight>.08 and kind<0
 var turn=kind==3
 for j in range(2):
  var f:Dictionary=state.feet[j]
  var side=-1.0 if j==0 else 1.0
  var current=body_point839(body,sk,int(f.foot))
  var rest:Vector3=f.rest
  var step=sin(phase+PI*j)
  var lift=maxf(0.0,cos(phase+PI*j))
  var target=Vector3(rest.x,rest.y,rest.z+side*.08)
  if running:
   target.z+=step*.24*weight
   target.y+=lift*.18*weight
  elif kind==2:
   target.z+=side*.22
   target.y+=.07 if j==1 else 0.0
  elif turn:
   target=(Basis(Vector3.UP,TAU*smoothstep(.09,.74,p))*target)
   target.y+=.07*sin(PI*p)
  elif kind>=0:
   target.z+=(-side)*.12*sin(PI*p)
  if not running and not turn and kind!=2:
   if not f.has("anchor") or body.to_global(target).distance_to(f.anchor)>.33:
    f.anchor=body.to_global(target)
   target=body.to_local(f.anchor)
  else: f.erase("anchor")
  target.y=maxf(rest.y-.025,target.y)
  # Keep ground contacts without dragging unreachable feet across the map.
  target=current.lerp(target,.82 if not running else .64)
  limb839(body,sk,int(f.upper),int(f.lower),int(f.foot),target,target+Vector3(side*.08,.20,.48),1.0)
  var foot:int=f.foot
  var current_b=sk.get_bone_global_pose(foot).basis.orthonormalized()
  var rest_b=sk.get_bone_global_rest(foot).basis.orthonormalized()
  var pitch=0.0
  if running: pitch=step*.32
  elif kind==2: pitch=.35*side
  elif kind>=0: pitch=.12*sin(PI*p)*side
  var axis=world_basis839(body,sk).inverse()*Vector3.RIGHT
  var desired=Basis(Quaternion(axis,pitch))*rest_b
  set_global_basis839(sk,foot,Basis(current_b.get_rotation_quaternion().slerp(desired.get_rotation_quaternion(),.70)))
  if int(f.toe)>=0:
   var toe:int=f.toe
   var q=sk.get_bone_rest(toe).basis.orthonormalized().get_rotation_quaternion()
   var toe_axis=sk.get_bone_global_rest(toe).basis.orthonormalized().inverse()*axis
   sk.set_bone_pose_rotation(toe,q*Quaternion(toe_axis.normalized(),-pitch*.65))

static func apply839(m:Dictionary,weapon:Node3D,dt:float):
 if not m.has("ik839"): init839(m)
 var state:Dictionary=m.ik839
 var body:Node3D=m.body
 var sk:Skeleton3D=m.mesh_skeleton837
 var mp:Dictionary=m.mesh_mapping837
 var info:Dictionary=m.get("motion839",{})
 var kind=int(info.get("kind",-1))
 var p=clampf(float(info.get("p",0.0)),0,1)
 var moving=float(info.get("move",0.0))
 if bool(info.get("dead",false)):
  state.erase("last_blade")
  for f in state.feet: f.erase("anchor")
  return
 var variant=int(info.get("variant",0))
 var reverse=bool(info.get("reverse",false))
 var active=kind>=0
 var v=Vector4(44.,-24.,.99,.31)
 var tangent=Vector3(-1,-.3,0)
 if active:
  var keys=key839(kind,variant,reverse)
  v=sample839(keys,p)
  tangent=dir839(sample839(keys,minf(1.0,p+.016)))-dir839(sample839(keys,maxf(0.0,p-.016)))
  if tangent.length_squared()<.000001:
   tangent=Vector3.LEFT if not reverse else Vector3.RIGHT
 elif moving>.02:
  v=Vector4(lerpf(44.,138.,moving),lerpf(-24.,-11.,moving),lerpf(.99,.93,moving),lerpf(.31,.17,moving))
 else:
  v.y+=sin(float(info.get("t",0.0))*2.4)*1.7
 var blade=sword_basis839(dir839(v),tangent)
 # Roll the cutting edge continuously rather than flipping the wrist 180
 # degrees when the blade changes direction during the windup or recovery.
 if state.has("last_blade"):
  var last:Basis=state.last_blade
  var old_edge=last.x-blade.z*last.x.dot(blade.z)
  if old_edge.length_squared()>.000001:
   old_edge=old_edge.normalized()
   var roll=old_edge.signed_angle_to(blade.x,blade.z)
   var amount=1.0-exp(-dt*(42.0 if active else 18.0))
   var x=old_edge.rotated(blade.z,roll*amount).normalized()
   blade=Basis(x,blade.z.cross(x).normalized(),blade.z)
 state.last_blade=blade
 # Account for the ultimate's root turn; aim is always in the same space
 # as the rendered character and the hit direction.
 var turn:Basis=m.rig836.get_bone_global_pose(0).basis.orthonormalized()
 blade=turn*blade
 var rshoulder=body_point839(body,sk,int(mp[9]))
 var lshoulder=body_point839(body,sk,int(mp[6]))
 var center=(rshoulder+lshoulder)*.5
 var arm_length=rshoulder.distance_to(body_point839(body,sk,int(mp[10])))+body_point839(body,sk,int(mp[10])).distance_to(body_point839(body,sk,int(mp[11])))
 var reach_scale=clampf(arm_length/.55,.75,1.15)
 var az=deg_to_rad(v.x)
 var local_grip=Vector3(sin(az)*.24*reach_scale,(v.z-1.22)*reach_scale,v.w*reach_scale)
 var palm=center+turn*local_grip
 var rinfo:Dictionary=state.right
 var linfo:Dictionary=state.left
 var arm_dir=normalized839(palm-rshoulder,Vector3.BACK)
 var palm_long=normalized839(arm_dir-blade.z*arm_dir.dot(blade.z),blade.y)
 var wrist=palm-palm_long*float(rinfo.length)
 var shoulder_weight=.75 if active else .63
 # Clavicles lead the arm, with the opposite side opening for clearance.
 for e in state.clavicles:
  var i:int=e.i
  var side:float=e.side
  var b=sk.get_bone_global_rest(i).basis.orthonormalized()
  var axis=world_basis839(body,sk).inverse()*Vector3.UP
  set_global_basis839(sk,i,Basis(Quaternion(axis,-side*.13*shoulder_weight))*b)
 limb839(body,sk,int(mp[9]),int(mp[10]),int(mp[11]),wrist,rshoulder+turn*Vector3(.42,-.40,.14),1.0)
 aim_hand839(body,sk,int(mp[11]),int(mp[10]),rinfo,blade,1.0,1.0)
 var actual=body_point839(body,sk,int(mp[11]))
 var fore=body_point839(body,sk,int(mp[10]))
 var actual_long=normalized839((actual-fore)-blade.z*(actual-fore).dot(blade.z),blade.y)
 var actual_palm=actual+actual_long*float(rinfo.length)
 # Grip center is -0.09 along the blade in the weapon mesh.
 weapon.transform=Transform3D(blade,actual_palm+blade.z*.09)
 var support=0.0
 if active:
  support=.95 if kind in [0,1,3,4,5] else .20
  if kind==2: support=.10
 elif moving<.15: support=.30
 state.smooth=lerpf(float(state.smooth),support,1.0-exp(-dt*45.0))
 var left_palm=weapon.transform*Vector3(0,0,-.255)
 var left_dir=normalized839(left_palm-lshoulder,Vector3.BACK)
 var left_long=normalized839(left_dir-blade.z*left_dir.dot(blade.z),-blade.y)
 var left_wrist=left_palm-left_long*float(linfo.length)
 limb839(body,sk,int(mp[6]),int(mp[7]),int(mp[8]),left_wrist,lshoulder+turn*Vector3(-.42,-.40,.16),float(state.smooth))
 aim_hand839(body,sk,int(mp[8]),int(mp[7]),linfo,blade,float(state.smooth),-1.0)
 var tight=.74 if not active else .78+.22*sin(PI*p)
 grip839(sk,rinfo,tight)
 grip839(sk,linfo,lerpf(.22,tight,float(state.smooth)))
 feet839(m,body,sk,kind,p,moving,dt)
 sk.force_update_all_bone_transforms()
