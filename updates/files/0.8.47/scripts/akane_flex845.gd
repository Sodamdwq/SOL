extends RefCounted
# Supplemental skin weights for the verified 52-bone imported humanoid.
# Geometry-based masks only: conservatively exclude face, arms and legs.
# This is a lightweight damped spring rig, not full cloth simulation.
static func rest_body(body:Node3D,sk:Skeleton3D,i:int)->Vector3:
 return body.to_local(sk.to_global(sk.get_bone_global_rest(i).origin))

static func add_flex(sk:Skeleton3D,body:Node3D,parent:int,label:String,p:Vector3)->int:
 var idx=sk.get_bone_count()
 sk.add_bone(label)
 sk.set_bone_parent(idx,parent)
 var pr=sk.get_bone_global_rest(parent)
 var origin=sk.to_local(body.to_global(p))
 sk.set_bone_rest(idx,Transform3D(Basis.IDENTITY,pr.affine_inverse()*origin))
 sk.set_bone_pose_position(idx,sk.get_bone_rest(idx).origin)
 sk.set_bone_pose_rotation(idx,Quaternion.IDENTITY)
 sk.set_bone_pose_scale(idx,Vector3.ONE)
 return idx

static func bind_bone(sk:Skeleton3D,skin:Skin,i:int)->int:
 var b=skin.get_bind_bone(i)
 if b>=0: return b
 return sk.find_bone(String(skin.get_bind_name(i)))

static func segment_distance(p:Vector3,a:Vector3,b:Vector3)->float:
 var d=b-a
 return p.distance_to(a+d*clampf((p-a).dot(d)/maxf(.000001,d.length_squared()),0.0,1.0))

static func install(m:Dictionary,meshes:Array):
 var sk:Skeleton3D=m.mesh_skeleton837
 var body:Node3D=m.body
 var mp:Dictionary=m.mesh_mapping837
 var head:int=mp[5]
 var hips:int=mp[1]
 var h=rest_body(body,sk,head)
 var hip=rest_body(body,sk,hips)
 var thighs=[rest_body(body,sk,int(mp[12])),rest_body(body,sk,int(mp[15]))]
 var knees=[rest_body(body,sk,int(mp[13])),rest_body(body,sk,int(mp[16]))]
 var side_width=maxf(.13,absf(thighs[1].x-thighs[0].x)*.5)
 var hair0=add_flex(sk,body,head,"SOL_Flex_Pony_Base",h+Vector3(0,.10,-.12))
 var hair1=add_flex(sk,body,head,"SOL_Flex_Pony_Tip",h+Vector3(0,.08,-.33))
 var coat0=add_flex(sk,body,hips,"SOL_Flex_Hem_L",hip+Vector3(-side_width,-.08,-.06))
 var coat1=add_flex(sk,body,hips,"SOL_Flex_Hem_R",hip+Vector3(side_width,-.08,-.06))
 var ids=[hair0,hair1,coat0,coat1]
 sk.reset_bone_poses()
 sk.force_update_all_bone_transforms()
 var counts=[0,0,0,0]
 for item in meshes:
  var mi:MeshInstance3D=item
  if mi.skin==null or mi.mesh==null or mi.mesh.get_blend_shape_count()>0: continue
  var old_skin:Skin=mi.skin
  var old_mesh:Mesh=mi.mesh
  var binds=[]
  var old_head=-1
  var old_hips=-1
  for i in range(old_skin.get_bind_count()):
   var b=bind_bone(sk,old_skin,i)
   binds.append(b)
   if b==head: old_head=i
   if b==hips: old_hips=i
  if old_head<0 or old_hips<0: continue
  var skin:Skin=old_skin.duplicate()
  var new_binds=[]
  var valid_bind=true
  for j in range(4):
   var anchor=head if j<2 else hips
   var orig=old_head if j<2 else old_hips
   new_binds.append(skin.get_bind_count())
   var inverse=sk.get_bone_rest(ids[j]).affine_inverse()*old_skin.get_bind_pose(orig)
   var old_pose=sk.get_bone_global_pose(anchor)*old_skin.get_bind_pose(orig)
   var new_pose=sk.get_bone_global_pose(ids[j])*inverse
   if not old_pose.is_equal_approx(new_pose):
    valid_bind=false
   if old_skin.get_bind_name(orig)!=StringName():
    skin.add_named_bind(sk.get_bone_name(ids[j]),inverse)
   else: skin.add_bind(ids[j],inverse)
  if not valid_bind:
   push_warning("SOL flex: skipped incompatible skin to prevent mesh stretching.")
   continue
  var replacement=ArrayMesh.new()
  var touched=0
  for si in range(old_mesh.get_surface_count()):
   var arr=old_mesh.surface_get_arrays(si)
   var vertices:PackedVector3Array=arr[Mesh.ARRAY_VERTEX]
   var bone_ids=arr[Mesh.ARRAY_BONES]
   var weights=arr[Mesh.ARRAY_WEIGHTS]
   var slots=0
   if vertices.size()>0 and bone_ids!=null and weights!=null: slots=int(bone_ids.size()/vertices.size())
   if slots in [4,8] and weights.size()==bone_ids.size():
    for vi in range(vertices.size()):
     var p=body.to_local(mi.to_global(vertices[vi]))
     var hw=0.0
     var cw=0.0
     var smallest=vi*slots
     for j in range(slots):
      var ix=vi*slots+j
      var bi=int(bone_ids[ix])
      if bi>=0 and bi<binds.size():
       if binds[bi]==head: hw+=weights[ix]
       if binds[bi] in [hips,mp[12],mp[15]]: cw+=weights[ix]
      if weights[ix]<weights[smallest]: smallest=ix
     var flex=-1
     var w=0.0
     var back=h.z-p.z
     # Head-weighted vertices behind the skull, including the ponytail.
     if hw>.60 and back>.16 and absf(p.x-h.x)<.43 and p.y>h.y-.30:
      flex=0 if back<.36 else 1
      w=hw*smoothstep(.16,.33,back)*.88
     elif cw>.55 and p.y<hip.y-.12 and p.y>minf(knees[0].y,knees[1].y)-.10:
      var distance=minf(segment_distance(p,thighs[0],knees[0]),segment_distance(p,thighs[1],knees[1]))
      var outer=maxf(absf(p.x-hip.x)-side_width,hip.z-p.z-.035)
      # Avoid the actual legs: only sufficiently separated hem geometry.
      if distance>.14 and outer>.085:
       flex=2 if p.x<hip.x else 3
       w=cw*smoothstep(.14,.25,distance)*smoothstep(.085,.20,outer)*smoothstep(.12,.40,hip.y-p.y)*.72
     if flex<0 or w<.035: continue
     var remainder=1.0-float(weights[smallest])
     if remainder<.001: continue
     for j in range(slots):
      var ix=vi*slots+j
      if ix!=smallest: weights[ix]=float(weights[ix])/remainder*(1.0-w)
     weights[smallest]=w
     bone_ids[smallest]=new_binds[flex]
     counts[flex]+=1
     touched+=1
    arr[Mesh.ARRAY_BONES]=bone_ids
    arr[Mesh.ARRAY_WEIGHTS]=weights
   var flags=Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if slots==8 else 0
   replacement.add_surface_from_arrays(old_mesh.surface_get_primitive_type(si),arr,[],{},flags)
   replacement.surface_set_material(si,old_mesh.surface_get_material(si))
  if touched>0:
   mi.mesh=replacement
   mi.skin=skin
 m.flex845={"ids":ids,"counts":counts,"angles":[Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO],"velocity":[Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO],"initialized":false}
 print("SOL flexible mesh vertices (pony base/tip, hem L/R): ",counts)

static func step(m:Dictionary,dt:float):
 if not m.has("flex845"): return
 var f:Dictionary=m.flex845
 var sk:Skeleton3D=m.mesh_skeleton837
 var body:Node3D=m.body
 var pos=body.global_position
 var q=body.global_transform.basis.orthonormalized().get_rotation_quaternion()
 # Measure rendered parent rotation including the holder's full-body turn.
 var model_basis=(body.global_transform.affine_inverse()*sk.global_transform).basis.orthonormalized()
 var head_q=(model_basis*sk.get_bone_global_pose(int(m.mesh_mapping837[5])).basis.orthonormalized()).get_rotation_quaternion()
 var hip_q=(model_basis*sk.get_bone_global_pose(int(m.mesh_mapping837[1])).basis.orthonormalized()).get_rotation_quaternion()
 if not bool(f.initialized):
  f.last_pos=pos
  f.last_q=q
  f.last_head=head_q
  f.last_hip=hip_q
  f.last_speed=Vector3.ZERO
  f.initialized=true
 dt=clampf(dt,.001,.05)
 var old_pos:Vector3=f.last_pos
 var speed=(pos-old_pos)/dt
 if speed.length()>30.0: speed=Vector3.ZERO
 var last_speed:Vector3=f.last_speed
 var local=body.global_transform.basis.orthonormalized().inverse()
 var accel=(local*((speed-last_speed)/dt)).limit_length(45.0)
 var move=local*speed
 var turn_q:Quaternion=f.last_q
 var turn=(turn_q.inverse()*q).get_euler()/dt
 var old_head:Quaternion=f.last_head
 var old_hip:Quaternion=f.last_hip
 var head_turn=(head_q*old_head.inverse()).normalized().get_euler()/dt
 var hip_turn=(hip_q*old_hip.inverse()).normalized().get_euler()/dt
 head_turn=head_turn.limit_length(20.0)
 hip_turn=hip_turn.limit_length(20.0)
 var smooth_accel:Vector3=f.get("accel847",Vector3.ZERO)
 accel=smooth_accel.lerp(accel,1.0-exp(-dt*12.0))
 f.accel847=accel
 var phase=float(m.get("authored846",{}).get("gait",0.0))
 var move_weight=clampf(move.length()/5.8,0.0,1.0)
 f.last_pos=pos
 f.last_q=q
 f.last_head=head_q
 f.last_hip=hip_q
 f.last_speed=speed
 for i in range(4):
  var target=Vector3.ZERO
  if i<2:
   target=Vector3(clampf(move.z*.050+accel.z*.010-.035*head_turn.x+.055*sin(phase*2.0)*move_weight,-.40,.40),clampf(-turn.y*.040-.045*head_turn.y-accel.x*.010,-.45,.45),clampf(-.028*head_turn.z+accel.x*.010+.035*cos(phase)*move_weight,-.32,.32))
   if i==1:
    var base_angle:Vector3=f.angles[0]
    target=target*.82+base_angle*.46
  else:
   var side=-1.0 if i==2 else 1.0
   target=Vector3(clampf(move.z*.041+accel.z*.007+.035*sin(phase+side*.8)*move_weight,-.30,.30),clampf(-turn.y*.026-.024*hip_turn.y,-.28,.28),clampf(side*absf(move.z)*.016+accel.x*.005,-.22,.22))
  var angle:Vector3=f.angles[i]
  var vel:Vector3=f.velocity[i]
  var stiffness=[85.0,55.0,110.0,110.0][i]
  var damping=[12.0,9.5,16.0,16.0][i]
  var sub=mini(6,maxi(1,ceili(dt/.009)))
  var h=dt/sub
  for k in range(sub):
   vel+=((target-angle)*stiffness-vel*damping)*h
   angle+=vel*h
  f.angles[i]=angle
  f.velocity[i]=vel
  var bone:int=f.ids[i]
  var parent=sk.get_bone_parent(bone)
  var parent_basis=model_basis*sk.get_bone_global_pose(parent).basis.orthonormalized()
  # Springs live in body axes. Convert to the actual parent bone axes.
  var local_rotation=parent_basis.inverse()*Basis.from_euler(angle)*parent_basis
  sk.set_bone_pose_rotation(bone,local_rotation.orthonormalized().get_rotation_quaternion())
 sk.force_update_all_bone_transforms()
