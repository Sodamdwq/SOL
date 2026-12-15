extends RefCounted
# Experimental private/evaluation character asset. Keep the original rig as a
# fallback and animation driver. Never require a network connection to play.
const DRIVER = preload("res://scripts/akane_rig836.gd")
const V837 = preload("res://scripts/visual.gd")
const MODEL_URL = "https://cdn.creativeclaw.co/u/0f037137/3d-models/43c728c6-8f34-4cbe-a640-ee48a220bb17.glb"
const CACHE = "user://akane_rigged_837.glb"
const LOCAL = "res://assets/akane_rigged_837.glb"
const MODEL_BYTES = 1968712
static var template837:Node3D
static var requested837=false

static func valid837(bytes:PackedByteArray,expected:int=0)->bool:
 return bytes.size()>=20 and bytes.size()<=8*1024*1024 and (expected==0 or bytes.size()==expected) and bytes.decode_u32(0)==0x46546C67 and bytes.decode_u32(4)==2 and bytes.decode_u32(8)==bytes.size()

static func load837(path:String,expected:int=0)->bool:
 if not FileAccess.file_exists(path): return false
 var bytes=FileAccess.get_file_as_bytes(path)
 if not valid837(bytes,expected): return false
 var doc=GLTFDocument.new()
 var state=GLTFState.new()
 if doc.append_from_file(path,state)!=OK: return false
 var root=doc.generate_scene(state)
 if not root is Node3D:
  if is_instance_valid(root): root.free()
  return false
 template837=root
 print("SOL Akane: textured GLB loaded")
 return true

static func start837(host:Node):
 if requested837: return
 requested837=true
 if load837(LOCAL) or load837(CACHE,MODEL_BYTES): return
 var req=HTTPRequest.new()
 req.timeout=45.0
 req.body_size_limit=8*1024*1024
 host.add_child(req)
 req.request_completed.connect(func(result:int,status:int,_headers:PackedStringArray,bytes:PackedByteArray):
  if result==HTTPRequest.RESULT_SUCCESS and status==200 and valid837(bytes,MODEL_BYTES):
   var f=FileAccess.open(CACHE,FileAccess.WRITE)
   if f!=null:
    f.store_buffer(bytes)
    f.close()
    if not load837(CACHE,MODEL_BYTES): push_warning("Akane GLB import failed; retaining original character.")
  else: push_warning("Akane GLB download failed; retaining original character.")
  req.queue_free()
 )
 if req.request(MODEL_URL)!=OK:
  req.queue_free()
  push_warning("Akane GLB download could not start; retaining original character.")

static func gather837(node:Node,skeletons:Array,meshes:Array):
 if node is Skeleton3D: skeletons.append(node)
 if node is MeshInstance3D and node.mesh!=null: meshes.append(node)
 if node is AnimationPlayer: node.stop()
 if node is Camera3D: node.current=false
 if node is Light3D: node.hide()
 for c in node.get_children(): gather837(c,skeletons,meshes)

static func clean837(s:String)->String:
 var n=s.to_lower().replace("mixamorig","").replace("armature","").replace("bip001","").replace("bip01","")
 var out=""
 for c in n:
  if c in "abcdefghijklmnopqrstuvwxyz0123456789": out+=c
 return out

static func bone837(sk:Skeleton3D,aliases:Array)->int:
 for alias in aliases:
  for i in range(sk.get_bone_count()):
   if clean837(sk.get_bone_name(i))==alias: return i
 for alias in aliases:
  if String(alias).length()<4: continue
  for i in range(sk.get_bone_count()):
   if clean837(sk.get_bone_name(i)).ends_with(alias): return i
 return -1

static func mapping837(sk:Skeleton3D)->Dictionary:
 var a={
  1:["hips","pelvis","hip","hipcenter","rootpelvis"],
  2:["spine","spine0","spine01","lowerback","abdomen","spine1"],
  3:["upperchest","chest","spine2","spine02","spine03","upperback","spine3","spine1"],
  4:["neck","neck1","neck01"],
  5:["head","head1","head01"],
  6:["leftarm","leftupperarm","upperarml","lupperarm","upperarmleft","arml","larm","leftshoulderjoint"],
  7:["leftforearm","leftlowerarm","forearml","lforearm","lowerarml","llowerarm","leftelbow","elbowleft"],
  8:["lefthand","handl","lhand","leftwrist","wristl"],
  9:["rightarm","rightupperarm","upperarmr","rupperarm","upperarmright","armr","rarm","rightshoulderjoint"],
  10:["rightforearm","rightlowerarm","forearmr","rforearm","lowerarmr","rlowerarm","rightelbow","elbowright"],
  11:["righthand","handr","rhand","rightwrist","wristr"],
  12:["leftupleg","leftupperleg","leftthigh","thighl","lthigh","upperlegl","lupperleg","leftlegupper"],
  13:["leftleg","leftlowerleg","leftshin","calfl","lcalf","shinl","lshin","lowerlegl","leftknee"],
  14:["leftfoot","footl","lfoot","leftankle","anklel"],
  15:["rightupleg","rightupperleg","rightthigh","thighr","rthigh","upperlegr","rupperleg","rightlegupper"],
  16:["rightleg","rightlowerleg","rightshin","calfr","rcalf","shinr","rshin","lowerlegr","rightknee"],
  17:["rightfoot","footr","rfoot","rightankle","ankler"],
  18:["ponytail","ponytail1","hair1","hairbase"],
  19:["ponytail2","hair2","hairmid"],
  20:["ponytail3","hair3","hairtip"],
  21:["coatl","leftcoat","skirtl","leftskirt"],
  22:["coatr","rightcoat","skirtr","rightskirt"]
 }
 var m={}
 for i in a:
  var b=bone837(sk,a[i])
  if b>=0 and not b in m.values(): m[i]=b
 return m

static func depth837(sk:Skeleton3D,i:int)->int:
 var depth=0
 while i>=0 and depth<256:
  i=sk.get_bone_parent(i)
  depth+=1
 return depth

static func rest_point837(body:Node3D,sk:Skeleton3D,i:int)->Vector3:
 return body.to_local(sk.to_global(sk.get_bone_global_rest(i).origin))

static func bounds837(body:Node3D,meshes:Array)->Dictionary:
 var lo=Vector3(INF,INF,INF)
 var hi=Vector3(-INF,-INF,-INF)
 for item in meshes:
  var mi:MeshInstance3D=item
  var box=mi.get_aabb()
  for k in range(8):
   var p=body.to_local(mi.to_global(box.get_endpoint(k)))
   lo=lo.min(p); hi=hi.max(p)
 return {"lo":lo,"hi":hi}

# Separate rigid weapon: a solid, double-sided, high-contrast katana for the
# overhead gameplay camera. All dimensions are in the normalized body space.
static func katana838(weapon:Node3D):
 V837.box(weapon,Vector3(0,0,-.10),Vector3(.09,.08,.33),Color("25202b"))
 for i in range(5):
  var wrap=V837.box(weapon,Vector3(0,0,-.23+i*.06),Vector3(.10,.09,.027),Color("c7a365"))
  wrap.rotation.z=.35 if i%2==0 else -.35
 V837.box(weapon,Vector3(0,0,-.28),Vector3(.115,.105,.047),Color("e2bd73"))
 V837.box(weapon,Vector3(0,0,.085),Vector3(.25,.13,.065),Color("ad843e"))
 V837.box(weapon,Vector3(0,0,.145),Vector3(.12,.071,.08),Color("e9d08d"))
 # Extruded diamond cross sections with a swept tip, no dependency on the
 # imported character's materials or skin weights.
 var rings=[
  [Vector3(-.075,0,.18),Vector3(0,.032,.18),Vector3(.075,0,.18),Vector3(0,-.032,.18)],
  [Vector3(-.074,0,.86),Vector3(0,.027,.86),Vector3(.067,0,.86),Vector3(0,-.027,.86)],
  [Vector3(-.048,0,1.37),Vector3(.015,.020,1.37),Vector3(.075,0,1.37),Vector3(.015,-.020,1.37)]
 ]
 var tip=Vector3(.10,0,1.59)
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var colors=[Color("eef7ff"),Color("9baac5"),Color("75829c"),Color("d3e4f4")]
 for k in range(rings.size()-1):
  for j in range(4):
   var n=(j+1)%4
   st.set_color(colors[j])
   for p in [rings[k][j],rings[k+1][j],rings[k+1][n],rings[k][j],rings[k+1][n],rings[k][n]]:
    st.add_vertex(p)
 for j in range(4):
  st.set_color(colors[j])
  for p in [rings[2][j],tip,rings[2][(j+1)%4]]: st.add_vertex(p)
 st.generate_normals()
 var blade=MeshInstance3D.new()
 blade.mesh=st.commit()
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.roughness=.45
 blade.material_override=mat
 weapon.add_child(blade)
 V837.segment(weapon,Vector3(-.073,.002,.19),Vector3(-.048,.002,1.37),.014,.010,Color("f4fbff"),.24,6)
 V837.segment(weapon,Vector3(-.048,.002,1.37),tip,.010,.003,Color("f4fbff"),.24,6)
 for child in weapon.get_children():
  if child is MeshInstance3D and child.material_override is BaseMaterial3D:
   child.material_override=child.material_override.duplicate()
   child.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED

static func install837(m:Dictionary)->bool:
 if m.has("mesh837"): return true
 if m.get("mesh_rejected837",false) or not is_instance_valid(template837): return false
 var body:Node3D=m.body
 var source:Skeleton3D=m.rig836
 var holder=Node3D.new()
 holder.name="AkaneTexturedModel"
 holder.hide()
 body.add_child(holder)
 var imported=template837.duplicate()
 holder.add_child(imported)
 var skeletons:Array=[]
 var meshes:Array=[]
 gather837(imported,skeletons,meshes)
 var sk:Skeleton3D
 var mapping:Dictionary={}
 for item in skeletons:
  var candidate:Skeleton3D=item
  var found=mapping837(candidate)
  if found.size()>mapping.size(): sk=candidate; mapping=found
 var required=[1,5,6,7,8,9,10,11,12,13,14,15,16,17]
 var ok=is_instance_valid(sk) and not meshes.is_empty()
 for i in required:
  if not mapping.has(i): ok=false
 if not ok:
  if is_instance_valid(sk):
   var names:Array=[]
   for j in range(sk.get_bone_count()): names.append(sk.get_bone_name(j))
   push_warning("Akane retarget: unsupported bone layout: "+str(names))
  else: push_warning("Akane retarget: no usable humanoid skeleton.")
  m.mesh_rejected837=true
  holder.queue_free()
  return false
 sk.reset_bone_poses()
 # Align the visual forward direction using toes when available, otherwise
 # the left/right hip line (anatomical left is +X for a +Z-facing humanoid).
 var axis=rest_point837(body,sk,int(mapping[12]))-rest_point837(body,sk,int(mapping[15]))
 axis.y=0
 var yaw=atan2(axis.z,axis.x)
 var toe_l=bone837(sk,["lefttoebase","lefttoe","toel","ltoe","lefttoes"])
 var toe_r=bone837(sk,["righttoebase","righttoe","toer","rtoe","righttoes"])
 if toe_l>=0 and toe_r>=0:
  var f=(rest_point837(body,sk,toe_l)-rest_point837(body,sk,int(mapping[14])))+(rest_point837(body,sk,toe_r)-rest_point837(body,sk,int(mapping[17])))
  f.y=0
  if f.length_squared()>.000001: yaw=-atan2(f.x,f.z)
 holder.rotation.y=yaw
 # Match existing SOL proportions and ground level without changing hitboxes.
 var bounds=bounds837(body,meshes)
 var lo:Vector3=bounds.lo
 var hi:Vector3=bounds.hi
 var height=hi.y-lo.y
 if not is_finite(height) or height<=.001:
  m.mesh_rejected837=true
  holder.queue_free()
  return false
 var scale_factor=2.20/height
 holder.scale=Vector3.ONE*scale_factor
 var center=(lo+hi)*.5
 holder.position=Vector3(-center.x*scale_factor,-lo.y*scale_factor,-center.z*scale_factor)
 # The legacy rig's left/right identifiers describe screen-side, so match
 # their actual positions rather than imposing a mirrored humanoid.
 if rest_point837(body,sk,int(mapping[9])).x<rest_point837(body,sk,int(mapping[6])).x:
  for pair in [[6,9],[7,10],[8,11],[12,15],[13,16],[14,17],[21,22]]:
   if mapping.has(pair[0]) and mapping.has(pair[1]):
    var temp=mapping[pair[0]]
    mapping[pair[0]]=mapping[pair[1]]
    mapping[pair[1]]=temp
 var order=mapping.keys()
 order.sort_custom(func(a,b): return depth837(sk,int(mapping[a]))<depth837(sk,int(mapping[b])))
 var conversion=(body.global_transform.affine_inverse()*sk.global_transform).basis.orthonormalized()
 var corrections={}
 # Bring a generated T/A pose into the original rig's rest limb directions
 # before applying the authored combat rotations; do not change bone lengths.
 var chain={6:7,7:8,9:10,10:11,12:13,13:14,15:16,16:17}
 for i in chain:
  var j:int=chain[i]
  if not mapping.has(i) or not mapping.has(j): continue
  var from_dir=conversion*(sk.get_bone_global_rest(int(mapping[j])).origin-sk.get_bone_global_rest(int(mapping[i])).origin)
  var to_dir=source.get_bone_global_rest(j).origin-source.get_bone_global_rest(i).origin
  if from_dir.length_squared()>.0000001 and to_dir.length_squared()>.0000001:
   corrections[i]=Basis(Quaternion(from_dir.normalized(),to_dir.normalized()))
 for pair in [[8,7],[11,10],[14,13],[17,16]]:
  if corrections.has(pair[1]): corrections[pair[0]]=corrections[pair[1]]
 var weapon=Node3D.new()
 weapon.name="AkaneKatana"
 body.add_child(weapon)
 katana838(weapon)
 weapon.show()
 var mats:Array=[]
 for item in meshes:
  var mi:MeshInstance3D=item
  var surfaces:Array=[]
  for j in range(mi.mesh.get_surface_count()):
   surfaces.append({"override":mi.get_surface_override_material(j),"base":mi.get_active_material(j)})
  mats.append({"mesh":mi,"surfaces":surfaces})
 m.mesh837=holder
 m.mesh_skeleton837=sk
 m.mesh_mapping837=mapping
 m.mesh_order837=order
 m.mesh_convert837=conversion
 m.mesh_correction837=corrections
 m.mesh_base837=holder.transform
 m.mesh_weapon837=weapon
 m.mesh_mats837=mats
 m.mesh_alpha837=-1.0
 source.hide()
 holder.show()
 print("SOL Akane: GLB humanoid retarget installed, mapped bones ",mapping.size())
 return true

static func alpha837(m:Dictionary,alpha:float):
 if is_equal_approx(float(m.mesh_alpha837),alpha): return
 m.mesh_alpha837=alpha
 for entry in m.mesh_mats837:
  var mesh:MeshInstance3D=entry.mesh
  for i in range(entry.surfaces.size()):
   var surface:Dictionary=entry.surfaces[i]
   if alpha>=.99: mesh.set_surface_override_material(i,surface.override)
   elif surface.base is BaseMaterial3D:
    var mat:BaseMaterial3D=surface.base.duplicate()
    mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    var tint=mat.albedo_color
    tint.a=alpha
    mat.albedo_color=tint
    mesh.set_surface_override_material(i,mat)

static func update837(m:Dictionary,alpha:float=1.0):
 if not install837(m): return
 var source:Skeleton3D=m.rig836
 var sk:Skeleton3D=m.mesh_skeleton837
 var body:Node3D=m.body
 var holder:Node3D=m.mesh837
 var mapping:Dictionary=m.mesh_mapping837
 var conv:Basis=m.mesh_convert837
 var corrections:Dictionary=m.mesh_correction837
 var base:Transform3D=m.mesh_base837
 source.force_update_all_bone_transforms()
 var root_pose=source.get_bone_global_pose(0)
 var turn=root_pose.basis.orthonormalized()
 holder.transform=Transform3D(turn*base.basis,turn*base.origin+root_pose.origin)
 for key in m.mesh_order837:
  var i=int(key)
  var j=int(mapping[i])
  var motion=turn.inverse()*source.get_bone_global_pose(i).basis.orthonormalized()*source.get_bone_global_rest(i).basis.orthonormalized().inverse()
  var correction:Basis=corrections.get(i,Basis.IDENTITY)
  var desired=conv.inverse()*motion*correction*conv*sk.get_bone_global_rest(j).basis.orthonormalized()
  var parent=sk.get_bone_parent(j)
  var parent_basis=Basis.IDENTITY if parent<0 else sk.get_bone_global_pose(parent).basis.orthonormalized()
  sk.set_bone_pose_rotation(j,(parent_basis.inverse()*desired).orthonormalized().get_rotation_quaternion())
 sk.force_update_all_bone_transforms()
 var weapon:Node3D=m.mesh_weapon837
 var hand=sk.get_bone_global_pose(int(mapping[11]))
 var elbow=sk.get_bone_global_pose(int(mapping[10]))
 var wrist=body.to_local(sk.to_global(hand.origin))
 var forearm=wrist-body.to_local(sk.to_global(elbow.origin))
 # The imported hand bone usually marks the wrist, not the center of its grip.
 var palm=wrist+forearm.normalized()*.075
 var pose_basis=source.get_bone_global_pose(11).basis.orthonormalized()
 # Tilt the weapon away from the body, preserving the animated swing.
 var grip_basis=pose_basis*Basis(Vector3.RIGHT,.45)*Basis(Vector3.UP,.38)
 weapon.transform=Transform3D(grip_basis,palm)
 weapon.visible=alpha>.02
 for child in weapon.get_children():
  if child is MeshInstance3D and child.material_override is BaseMaterial3D:
   var mat:BaseMaterial3D=child.material_override
   if not is_equal_approx(mat.albedo_color.a,alpha):
    mat.transparency=BaseMaterial3D.TRANSPARENCY_DISABLED if alpha>=.99 else BaseMaterial3D.TRANSPARENCY_ALPHA
    var c=mat.albedo_color
    c.a=alpha
    mat.albedo_color=c
 alpha837(m,alpha)
