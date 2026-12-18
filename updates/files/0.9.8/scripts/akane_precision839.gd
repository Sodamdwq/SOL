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
 var is_left=name839(sk.get_bone_name(hand)).contains("left")
 # Width points from little finger toward index, long toward fingertips.
 # Their cross product points INTO the right palm, OUT of the left.
 var palm_sign=-1.0 if is_left else 1.0
 # Camellia is a palms-down T pose. The rig uses screen-side suffixes.
 if String(sk.get_bone_name(hand)) in ["hand_l","hand_r"]:
  var down=world_basis839(body,sk).inverse()*Vector3.DOWN
  palm_sign=1.0 if normal.dot(down)>=0.0 else -1.0
 var palm_normal=normal*palm_sign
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
   var inward=palm_normal
   if label=="thumb": inward=-width*.78+palm_normal*.63
   var axis=dir.cross(inward)
   if axis.length_squared()<.000001: axis=width
   joints.append({"i":i,"axis":r.basis.orthonormalized().inverse()*axis.normalized(),"rest":sk.get_bone_rest(i).basis.orthonormalized().get_rotation_quaternion(),"angle":([33.0,48.0,33.0] if label=="thumb" else [65.0,84.0,42.0])[mini(j,2)]})
 return {"frame":local_frame,"length":clampf(palm_length,.025,.105),"joints":joints,"palm_sign892":palm_sign}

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
 var secondary=[]
 for i in range(sk.get_bone_count()):
  if i in mp.values(): continue
  var n=name839(sk.get_bone_name(i))
  var category=""
  if n.contains("twist") or n.contains("roll"):
   for pair in [[6,7],[7,8],[9,10],[10,11],[12,13],[15,16]]:
    if descendant839(sk,i,int(mp[pair[0]])) and not descendant839(sk,int(mp[pair[1]]),i) and not descendant839(sk,i,int(mp[pair[1]])):
     secondary.append({"i":i,"driver":int(mp[pair[0]]),"type":"twist"})
     break
   continue
  if n.contains("hair") or n.contains("pony") or n.contains("ribbon"): category="hair"
  elif n.contains("skirt") or n.contains("coat") or n.contains("cape") or n.contains("cloth"): category="cloth"
  if category!="":
   secondary.append({"i":i,"type":category,"depth":depth839(sk,i)})
 m.ik839={"right":right,"left":left,"feet":feet,"clavicles":extras,"secondary":secondary,"last_kind":-99,"smooth":0.0}
 print("SOL Akane secondary joints: ",secondary.size())
 print("SOL Akane precision rig: weighted finger joints ",right.joints.size()+left.joints.size(),", toe joints ",int(feet[0].toe>=0)+int(feet[1].toe>=0),", clavicles ",extras.size())

static func grip839(sk:Skeleton3D,info:Dictionary,strength:float):
 for j in info.joints:
  var q:Quaternion=j.rest
  var axis:Vector3=j.axis
  sk.set_bone_pose_rotation(int(j.i),q*Quaternion(axis,deg_to_rad(float(j.angle)*strength)))

# Each key contains time, blade azimuth, elevation, grip height and reach.
# Three different physical cuts, rather than one arm swing played backwards.
# Compact cuts. All begin and end in a low guard with the blade already in hand.
static func key839(kind:int,variant:int,reverse:bool)->Array:
 if kind==1:
  return [[0.,32.,-18.,1.00,.30],[.20,18.,42.,1.18,.34],[.44,14.,35.,1.15,.30],[.76,20.,37.,1.17,.32],[1.,32.,-18.,1.00,.30]]
 if kind==2:
  if reverse: return [[0.,32.,-18.,1.00,.30],[.19,-66.,-20.,.96,.23],[.48,-64.,-18.,.96,.24],[.75,55.,18.,1.13,.43],[1.,32.,-18.,1.00,.30]]
  return [[0.,32.,-18.,1.00,.30],[.19,78.,-12.,.95,.23],[.48,76.,-12.,.96,.24],[.75,-52.,-24.,1.07,.43],[1.,32.,-18.,1.00,.30]]
 if kind==3:
  return [[0.,76.,31.,1.24,.25],[.18,66.,28.,1.22,.30],[.40,23.,12.,1.15,.40],[.65,-44.,-9.,1.10,.40],[.83,-48.,-20.,1.03,.32],[1.,32.,-18.,1.00,.30]]
 if kind==4:
  return [[0.,32.,-18.,1.00,.30],[.44,76.,31.,1.24,.25],[1.,76.,31.,1.24,.25]]
 if kind==0: variant=1 if reverse else 0
 if variant==1:
  return [[0.,32.,-18.,1.00,.30],[.20,-65.,-35.,.94,.25],[.34,-48.,-28.,1.00,.34],[.56,34.,24.,1.20,.43],[.76,66.,37.,1.25,.32],[1.,32.,-18.,1.00,.30]]
 if variant==2:
  return [[0.,32.,-18.,1.00,.30],[.20,76.,4.,1.11,.25],[.36,59.,5.,1.13,.36],[.56,-40.,3.,1.12,.43],[.76,-64.,-8.,1.06,.32],[1.,32.,-18.,1.00,.30]]
 return [[0.,32.,-18.,1.00,.30],[.20,73.,47.,1.28,.25],[.36,52.,36.,1.25,.35],[.56,-33.,-17.,1.07,.43],[.76,-63.,-34.,.96,.32],[1.,32.,-18.,1.00,.30]]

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

# A planted foot stays at a world-space contact until its swing phase.
# Foot positions are solved before the torso/arms and remain length limited.
static func feet839(m:Dictionary,body:Node3D,sk:Skeleton3D,kind:int,p:float,weight:float,dt:float):
 var state:Dictionary=m.ik839
 var phase=float(m.get("gait_clock838",0.0))*13.2
 var running=weight>.08 and kind<0
 var spinning=kind==3
 var reverse=bool(m.motion839.get("reverse",false))
 var turn=Basis(Vector3.UP,TAU*smoothstep(.09,.74,p)) if spinning else Basis.IDENTITY
 for j in range(2):
  var f:Dictionary=state.feet[j]
  var side=-1.0 if j==0 else 1.0
  var current=body_point839(body,sk,int(f.foot))
  var rest:Vector3=f.rest
  var cyc=fposmod(phase/TAU+.5*j,1.0)
  var stride=.32*weight
  var target=Vector3(rest.x*1.18,rest.y,rest.z+side*.11)
  var planted=true
  var pitch=0.0
  if running:
   if cyc<.58:
    target.z+=lerpf(stride,-stride,cyc/.58)
    pitch=lerpf(-.13,.30,cyc/.58)
   else:
    var swing=(cyc-.58)/.42
    target.z+=lerpf(-stride,stride,smoothstep(0.0,1.0,swing))
    target.y+=sin(PI*swing)*.17*weight
    pitch=lerpf(.30,-.13,swing)
    planted=false
  elif kind==2:
   target.z+=side*.23
   target.y+=.10*sin(PI*p) if j==1 else 0.0
   pitch=.30*side
   planted=false
  elif spinning:
   target=turn*target
   target.y+=.035*sin(PI*p) if j==1 else 0.0
   pitch=.12*sin(PI*p)
   planted=false
  elif kind in [0,5]:
   var lead=0 if not reverse else 1
   if j==lead:
    var step=smoothstep(.12,.39,p)
    target.z+=.19*step
    target.y+=.065*sin(PI*step)
    planted=not (p>.12 and p<.39)
   else:
    pitch=.30*sin(PI*clampf((p-.12)/.60,0,1))
  elif kind==1 or kind==4:
   pitch=.05
  var world=body.to_global(target)
  if planted:
   if not f.has("anchor") or not bool(f.get("planted",false)) or world.distance_to(f.anchor)>.37:
    f.anchor=world
   target=body.to_local(f.anchor)
  else:
   f.erase("anchor")
  f.planted=planted
  target.y=maxf(rest.y-.016,target.y)
  limb839(body,sk,int(f.upper),int(f.lower),int(f.foot),target,target+turn*Vector3(side*.075,.18,.50),.94)
  var foot:int=f.foot
  var rest_b=sk.get_bone_global_rest(foot).basis.orthonormalized()
  var conv=world_basis839(body,sk)
  var roll_axis=conv.inverse()*Vector3.RIGHT
  var yaw_axis=conv.inverse()*Vector3.UP
  var yaw=side*.10 if kind<0 else side*.12+(.22*sin(PI*p) if reverse else -.22*sin(PI*p))
  # Holder already rotates during R: only local ankle adjustments here.
  var desired=Basis(Quaternion(yaw_axis,yaw))*Basis(Quaternion(roll_axis,pitch))*rest_b
  set_global_basis839(sk,foot,desired)
  if int(f.toe)>=0:
   var toe:int=f.toe
   var q=sk.get_bone_rest(toe).basis.orthonormalized().get_rotation_quaternion()
   var toe_axis=sk.get_bone_global_rest(toe).basis.orthonormalized().inverse()*roll_axis
   sk.set_bone_pose_rotation(toe,q*Quaternion(toe_axis.normalized(),-pitch*.74))

# Smooth Hermite interpolation of the authored swing points. Velocity is
# continuous across interior keys; endpoints ease to and from the stance.
static func path840(keys:Array,p:float)->Vector4:
 for j in range(1,keys.size()):
  if p<=float(keys[j][0]):
   var a:Array=keys[j-1]
   var b:Array=keys[j]
   var prev:Array=keys[maxi(0,j-2)]
   var nxt:Array=keys[mini(keys.size()-1,j+1)]
   var span=maxf(.001,float(b[0])-float(a[0]))
   var t=clampf((p-float(a[0]))/span,0,1)
   var av=Vector4(a[1],a[2],a[3],a[4])
   var bv=Vector4(b[1],b[2],b[3],b[4])
   var pv=Vector4(prev[1],prev[2],prev[3],prev[4])
   var nv=Vector4(nxt[1],nxt[2],nxt[3],nxt[4])
   var da=Vector4.ZERO if j==1 else (bv-pv)*span/maxf(.001,float(b[0])-float(prev[0]))
   var db=Vector4.ZERO if j==keys.size()-1 else (nv-av)*span/maxf(.001,float(nxt[0])-float(a[0]))
   var t2=t*t
   var t3=t2*t
   return av*(2.0*t3-3.0*t2+1.0)+da*(t3-2.0*t2+t)+bv*(-2.0*t3+3.0*t2)+db*(t3-t2)
 var last:Array=keys[-1]
 return Vector4(last[1],last[2],last[3],last[4])

static func grip_path840(v:Vector4,reach:float)->Vector3:
 return Vector3(sin(deg_to_rad(v.x))*.29*reach,(v.z-1.22)*reach,v.w*reach)

static func spin_turn840(kind:int,p:float)->Basis:
 return Basis(Vector3.UP,TAU*smoothstep(.09,.74,p)) if kind==3 else Basis.IDENTITY

# Sample the actual cutting region (monouchi), not just the tip angle.
# P(t) = hand(t) + R(t) * blade direction * distance. Its derivative
# includes hand translation and the ultimate's whole-body rotation.
static func cutting_point840(keys:Array,p:float,kind:int,reach:float,weapon_scale:float)->Vector3:
 var v=path840(keys,p)
 return spin_turn840(kind,p)*(grip_path840(v,reach)+dir839(v)*(1.16*weapon_scale))

static func secondary840(m:Dictionary,sk:Skeleton3D,kind:int,p:float,moving:float,dt:float):
 var state:Dictionary=m.ik839
 var phase=float(m.get("gait_clock838",0.0))*13.2
 var energy=sin(PI*p) if kind>=0 else 0.0
 var reverse=-1.0 if bool(m.motion839.get("reverse",false)) else 1.0
 for e in state.secondary:
  var i:int=e.i
  var rest=sk.get_bone_rest(i).basis.orthonormalized().get_rotation_quaternion()
  if e.type=="twist":
   var d:int=e.driver
   var q0=sk.get_bone_rest(d).basis.orthonormalized().get_rotation_quaternion()
   var q1=sk.get_bone_pose_rotation(d)
   sk.set_bone_pose_rotation(i,rest*Quaternion.IDENTITY.slerp(q0.inverse()*q1,.22))
  else:
   var delay=float(e.depth)*.21
   var a=Vector3(-.10*moving-.19*energy,.07*sin(phase*.5-delay)*moving,.10*energy*reverse+.06*sin(phase-delay)*moving)
   if e.type=="hair": a*=1.45
   var desired=rest*Quaternion.from_euler(a)
   sk.set_bone_pose_rotation(i,sk.get_bone_pose_rotation(i).slerp(desired,1.0-exp(-dt*12.0)))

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
  state.erase("path841")
  state.erase("palm841")
  state.erase("prev_cut")
  for f in state.feet: f.erase("anchor")
  return
 var variant=int(info.get("variant",0))
 var reverse=bool(info.get("reverse",false))
 var active=kind>=0
 var keys=key839(kind,variant,reverse) if active else []
 var v=Vector4(32.,-18.,1.00,.30)
 if active: v=path840(keys,p)
 elif moving>.02:
  v=Vector4(lerpf(32.,74.,moving),lerpf(-18.,-23.,moving),lerpf(1.00,.96,moving),lerpf(.30,.22,moving))
 else: v.y+=sin(float(info.get("t",0.0))*2.4)*1.7
 # Preserve the previous frame's actual blade and hand through state changes.
 # Smooth the authored path before solving IK, never reset to rest on attack.
 var last:Vector4=state.get("path841",v)
 var rate=1.0-exp(-dt*(32.0 if active else 12.0))
 v=last.lerp(v,rate)
 state.path841=v
 var turn:Basis=m.rig836.get_bone_global_pose(0).basis.orthonormalized()
 var cut=active and kind in [0,2,3,5] and p>.20 and p<.82
 # Support chain first. Do not reset clavicles to global rest; rotate in
 # their animated parent frame so they follow chest, pelvis and neck.
 feet839(m,body,sk,kind,p,moving,dt)
 for e in state.clavicles:
  var i:int=e.i
  var side:float=e.side
  var q=sk.get_bone_rest(i).basis.orthonormalized().get_rotation_quaternion()
  var twist=.10*sin(deg_to_rad(v.x))*side
  sk.set_bone_pose_rotation(i,q*Quaternion.from_euler(Vector3(-.09*sin(PI*p) if active else 0.0,twist,-side*.07)))
 sk.force_update_all_bone_transforms()
 var rshoulder=body_point839(body,sk,int(mp[9]))
 var lshoulder=body_point839(body,sk,int(mp[6]))
 var center=(rshoulder+lshoulder)*.5
 var arm_length=rshoulder.distance_to(body_point839(body,sk,int(mp[10])))+body_point839(body,sk,int(mp[10])).distance_to(body_point839(body,sk,int(mp[11])))
 var reach=clampf(arm_length/.55,.75,1.15)
 var rinfo:Dictionary=state.right
 var linfo:Dictionary=state.left
 var weapon_scale=clampf(float(rinfo.length)/.085,.57,.76)
 m.weapon_scale841=weapon_scale
 var direction=(turn*dir839(v)).normalized()
 var tangent=turn*Vector3(-1,-.3,0)
 if active:
  var a=maxf(0.0,p-.006)
  var b=minf(1.0,p+.006)
  tangent=(cutting_point840(keys,b,kind,reach,weapon_scale)-cutting_point840(keys,a,kind,reach,weapon_scale))/maxf(.001,b-a)
 # Derivative of the sampled cutting path is projected perpendicular to the
 # blade axis. Local -X is the modeled sharp edge, not +Y or the flat face.
 var lateral=tangent-direction*tangent.dot(direction)
 var edge_axis=normalized839(-lateral,turn*Vector3.RIGHT)
 var prior:Basis=state.get("last_blade",sword_basis839(direction,tangent))
 var prior_edge=prior.x-direction*prior.x.dot(direction)
 if prior_edge.length_squared()>.000001:
  prior_edge=prior_edge.normalized()
  var delta=prior_edge.signed_angle_to(edge_axis,direction)
  # Continuous axial rotation on every frame, including the cutting phase.
  var roll_speed=18.0 if cut else 8.0
  edge_axis=prior_edge.rotated(direction,clampf(delta,-dt*roll_speed,dt*roll_speed)).normalized()
 var blade=Basis(edge_axis,direction.cross(edge_axis).normalized(),direction).orthonormalized()
 var palm=center+turn*grip_path840(v,reach)
 # Keep palm travel continuous when a basic attack interrupts movement.
 var old_palm:Vector3=state.get("palm841",palm)
 palm=old_palm.lerp(palm,1.0-exp(-dt*(34.0 if active else 14.0)))
 state.palm841=palm
 var arm_dir=normalized839(palm-rshoulder,Vector3.BACK)
 var palm_long=normalized839(arm_dir-direction*arm_dir.dot(direction),blade.y)
 var wrist=palm-palm_long*float(rinfo.length)
 limb839(body,sk,int(mp[9]),int(mp[10]),int(mp[11]),wrist,rshoulder+turn*Vector3(.38,-.38,.14),1.0)
 # Recompute the real grip after IK clamping. The moving hand and root
 # produce a different edge trajectory than the requested key alone.
 var actual=body_point839(body,sk,int(mp[11]))
 var fore=body_point839(body,sk,int(mp[10]))
 var actual_long=normalized839((actual-fore)-direction*(actual-fore).dot(direction),blade.y)
 var actual_palm=actual+actual_long*float(rinfo.length)
 var cutting=actual_palm+direction*(1.16*weapon_scale)
 if cut and state.get("last_kind",-99)==kind and state.has("prev_cut") and p>float(state.get("prev_p",0.0)):
  var prev_cut:Vector3=state.prev_cut
  var vel=(cutting-prev_cut)/maxf(.001,dt)
  # Include actual shoulder, elbow, hip and root movement without letting
  # network teleports or a paused frame reverse the cutting edge.
  var slide=vel-direction*vel.dot(direction)
  if slide.length()>.10 and slide.length()<60.0 and slide.dot(lateral)>0.0:
   var target_edge=-slide.normalized()
   var err=edge_axis.signed_angle_to(target_edge,direction)
   var x=edge_axis.rotated(direction,clampf(err,-dt*9.0,dt*9.0)).normalized()
   blade=Basis(x,direction.cross(x).normalized(),direction).orthonormalized()
 state.prev_cut=cutting
 state.prev_p=p
 state.last_kind=kind
 state.last_blade=blade
 aim_hand839(body,sk,int(mp[11]),int(mp[10]),rinfo,blade,1.0,1.0)
 # Attach to the actual posed palm frame, including wrist orientation.
 var posed_hand=sk.get_bone_global_pose(int(mp[11]))
 var palm_frame=world_basis839(body,sk)*posed_hand.basis.orthonormalized()*rinfo.frame
 actual_palm=body_point839(body,sk,int(mp[11]))+palm_frame.y.normalized()*float(rinfo.length)
 weapon.transform=Transform3D(blade.scaled(Vector3.ONE*weapon_scale),actual_palm+blade.z*(.09*weapon_scale))
 var support=.0
 if active: support=.88 if kind in [0,1,3,4] else (.48 if kind==5 else .08)
 elif moving<.15: support=.22
 state.smooth=lerpf(float(state.smooth),support,1.0-exp(-dt*14.0))
 var left_palm=weapon.transform*Vector3(0,0,-.255)
 var left_dir=normalized839(left_palm-lshoulder,Vector3.BACK)
 var left_long=normalized839(left_dir-blade.z*left_dir.dot(blade.z),-blade.y)
 var left_wrist=left_palm-left_long*float(linfo.length)
 limb839(body,sk,int(mp[6]),int(mp[7]),int(mp[8]),left_wrist,lshoulder+turn*Vector3(-.38,-.38,.16),float(state.smooth))
 aim_hand839(body,sk,int(mp[8]),int(mp[7]),linfo,blade,float(state.smooth),-1.0)
 var tight=.73 if not active else .74+.26*sin(PI*p)
 grip839(sk,rinfo,tight)
 grip839(sk,linfo,lerpf(.20,tight,float(state.smooth)))
 secondary840(m,sk,kind,p,moving,dt)
 sk.force_update_all_bone_transforms()
