extends RefCounted
# Experimental private/evaluation character asset. Keep the original rig as a
# fallback and animation driver. Never require a network connection to play.
const DRIVER = preload("res://scripts/akane_rig836.gd")
const WEAPON838 = preload("res://scripts/akane_weapon838.gd")
const PRECISION839 = preload("res://scripts/akane_precision839.gd")
const CHOREO846 = preload("res://scripts/akane_choreography846.gd")
const FLEX845 = preload("res://scripts/akane_flex845.gd")
const MODEL_URL = "https://cdn.creativeclaw.co/u/0f037137/3d-models/43c728c6-8f34-4cbe-a640-ee48a220bb17.glb"
const CACHE = "user://akane_rigged_837.glb"
const LOCAL = "res://assets/akane_rigged_837.glb"
const MODEL_BYTES = 1968712
static var template837:Node3D
static var requested837=false
static var default_textures884:Dictionary={}
static var default_materials884:Dictionary={}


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
 CHOREO846.cleanup846()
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

# A separate classic outfit on the identical humanoid rig: navy cloth,
# muted crimson piping, an ivory shoulder mantle and a tied waist sash.
# The original textured skin and its materials are never mutated.
static func classic_color884(c:Color)->Color:
 var lum=c.get_luminance()
 var warm=c.r>c.g*1.14 and c.g>c.b*1.04
 # Preserve skin tones and neutral silver hair; redesign dark cloth and
 # saturated crimson fabrics while retaining the baked surface shading.
 if warm and lum>.33 and c.s<.58: return c
 if lum>.68 and c.s<.24: return c
 if c.r>c.g*1.45 and c.r>c.b*1.22:
  return Color(c.r*.64+.045,c.g*.78+.035,c.b*.82+.065,c.a)
 if lum<.48:
  var tint=Color(.12,.19,.31).lerp(Color(.35,.47,.63),clampf(lum/.48,0.0,1.0))
  var result=c.lerp(tint,.72)
  result.a=c.a
  return result
 return c

static func classic_material884(original:BaseMaterial3D)->BaseMaterial3D:
 var id=original.get_instance_id()
 if default_materials884.has(id): return default_materials884[id]
 var mat:BaseMaterial3D=original.duplicate()
 var tex=original.albedo_texture
 if tex!=null:
  var tid=tex.get_instance_id()
  if not default_textures884.has(tid):
   var img=tex.get_image()
   if img!=null and not img.is_empty():
    if img.is_compressed(): img.decompress()
    img.convert(Image.FORMAT_RGBA8)
    if maxi(img.get_width(),img.get_height())>768:
     var factor=768.0/float(maxi(img.get_width(),img.get_height()))
     img.resize(maxi(1,roundi(img.get_width()*factor)),maxi(1,roundi(img.get_height()*factor)),Image.INTERPOLATE_LANCZOS)
    for y in range(img.get_height()):
     for x in range(img.get_width()): img.set_pixel(x,y,classic_color884(img.get_pixel(x,y)))
    img.generate_mipmaps()
    default_textures884[tid]=ImageTexture.create_from_image(img)
  if default_textures884.has(tid): mat.albedo_texture=default_textures884[tid]
 else:
  mat.albedo_color=classic_color884(original.albedo_color)
 default_materials884[id]=mat
 return mat

static func outfit_anchor884(body:Node3D,sk:Skeleton3D,bone:int)->Node3D:
 var rest=body.global_transform.affine_inverse()*sk.global_transform*sk.get_bone_global_rest(bone)
 var attachment=BoneAttachment3D.new()
 sk.add_child(attachment)
 attachment.bone_idx=bone
 var pivot=Node3D.new()
 attachment.add_child(pivot)
 pivot.transform=rest.affine_inverse()*Transform3D(Basis.IDENTITY,rest.origin)
 return pivot

static func cloth884(parent:Node3D,points:Array,faces:Array,color:Color)->MeshInstance3D:
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for face in faces:
  for i in face: surface.add_vertex(points[int(i)])
 surface.generate_normals()
 var mi=MeshInstance3D.new()
 mi.mesh=surface.commit()
 var mat=StandardMaterial3D.new()
 mat.albedo_color=color
 mat.roughness=.91
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mi.set_surface_override_material(0,mat)
 parent.add_child(mi)
 return mi

static func classic_outfit884(body:Node3D,sk:Skeleton3D,meshes:Array)->Array:
 for item in meshes:
  var mi:MeshInstance3D=item
  for j in range(mi.mesh.get_surface_count()):
   var original=mi.get_active_material(j)
   if original is BaseMaterial3D: mi.set_surface_override_material(j,classic_material884(original))
 var chest=sk.find_bone("Spine2")
 var hips=sk.find_bone("Hips")
 var ls=sk.find_bone("LeftArm")
 var rs=sk.find_bone("RightArm")
 if mini(mini(chest,hips),mini(ls,rs))<0: return []
 var w=clampf(rest_point837(body,sk,ls).distance_to(rest_point837(body,sk,rs))*.62,.24,.38)
 var coat=outfit_anchor884(body,sk,chest)
 var belt=outfit_anchor884(body,sk,hips)
 var added=[]
 # Short asymmetrical ivory back mantle. Shoulder-length so it cannot
 # interfere with the sword arms, and attached directly to the chest.
 var mantle=[Vector3(-w,.12,-.10),Vector3(w*.58,.15,-.10),Vector3(w*.78,-.04,-.21),Vector3(w*.36,-.32,-.22),Vector3(-w*.82,-.40,-.24),Vector3(-w*1.04,-.07,-.17)]
 added.append(cloth884(coat,mantle,[[0,1,2],[0,2,5],[5,2,3],[5,3,4]],Color("c7c7c4")))
 # Folded collar / crossing cloth, distinct from the premium outfit.
 var lapel=[Vector3(-w*.66,.15,.135),Vector3(-w*.32,.18,.15),Vector3(w*.05,-.20,.215),Vector3(-w*.20,-.24,.21)]
 added.append(cloth884(coat,lapel,[[0,1,2],[0,2,3]],Color("d5c9b1")))
 var sash=[Vector3(-w*.70,.02,.19),Vector3(w*.70,.025,.19),Vector3(w*.72,-.085,.19),Vector3(-w*.72,-.09,.19)]
 added.append(cloth884(belt,sash,[[0,1,2],[0,2,3]],Color("95364b")))
 var knot=[Vector3(-.05,-.04,.205),Vector3(.12,-.04,.205),Vector3(.19,-.19,.215),Vector3(.03,-.15,.215)]
 added.append(cloth884(belt,knot,[[0,1,2],[0,2,3]],Color("bd5364")))
 return added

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
 sk.force_update_all_bone_transforms()
 # Center the actual skeletal root, not the off-center hair/clothing AABB.
 var pelvis_center=rest_point837(body,sk,int(mapping[1]))
 holder.position-=Vector3(pelvis_center.x,0.0,pelvis_center.z)
 sk.force_update_all_bone_transforms()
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
 var weapon=WEAPON838.attach838(body,false)
 weapon.name="AkaneKatana"
 var sheath=WEAPON838.attach838(body,true)
 sheath.name="AkaneSaya"
 m.mesh837=holder
 m.mesh_skeleton837=sk
 m.mesh_mapping837=mapping
 m.mesh_order837=order
 m.mesh_convert837=conversion
 m.mesh_correction837=corrections
 m.mesh_base837=holder.transform
 m.mesh_weapon837=weapon
 m.mesh_sheath838=sheath
 FLEX845.install(m,meshes)
 # Flex weights must be prepared on the original rigged meshes only.
 var classic=int(m.get("akane_skin884",1))==0
 var extra:Array=[]
 if classic: extra=classic_outfit884(body,sk,meshes)
 m.skin_outfit884=extra.size()
 m.skin_id884=0 if classic else 1
 var mats:Array=[]
 for item in meshes+extra:
  var mi:MeshInstance3D=item
  var surfaces:Array=[]
  for j in range(mi.mesh.get_surface_count()):
   surfaces.append({"override":mi.get_surface_override_material(j),"base":mi.get_active_material(j)})
  mats.append({"mesh":mi,"surfaces":surfaces})
 m.mesh_mats837=mats
 m.mesh_alpha837=-1.0
 # Capture anatomical left at bind time, not from the turning shoulders.
 var anatomical_left=bone837(sk,["leftupleg","leftupperleg","leftthigh","thighl","lthigh","upperlegl","lupperleg"])
 var anatomical_right=bone837(sk,["rightupleg","rightupperleg","rightthigh","thighr","rthigh","upperlegr","rupperleg"])
 var hip_width=rest_point837(body,sk,int(mapping[12])).distance_to(rest_point837(body,sk,int(mapping[15])))
 m.saya_offset843=clampf(hip_width*.65,.15,.24)
 m.saya_side843=-1.0
 if anatomical_left>=0 and anatomical_right>=0:
  m.saya_side843=signf(rest_point837(body,sk,anatomical_left).x-rest_point837(body,sk,anatomical_right).x)
 PRECISION839.init839(m)
 source.hide()
 holder.show()
 print("SOL Akane: GLB humanoid retarget installed, mapped bones ",mapping.size()," skin ",int(m.get("akane_skin884",1)))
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
 var weapon:Node3D=m.mesh_weapon837
 var dt=maxf(.001,float(m.get("motion839",{}).get("dt",.016)))
 var using_clip=CHOREO846.drive(m,weapon,dt)
 if not using_clip:
  m.erase("authored846")
  m.erase("clip_sheath_side842")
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
  var hand=sk.get_bone_global_pose(int(mapping[11]))
  var elbow=sk.get_bone_global_pose(int(mapping[10]))
  var wrist=body.to_local(sk.to_global(hand.origin))
  var forearm=wrist-body.to_local(sk.to_global(elbow.origin))
  var hand_basis=source.get_bone_global_pose(11).basis.orthonormalized()
  var palm=wrist+forearm.normalized()*.055
  # Preserve original swordplay axes, with a small guard clearance.
  var grip=hand_basis*Basis(Vector3.UP,.15)
  var weapon_scale=clampf(float(m.get("weapon_scale841",.65)),.57,.76)
  # This fallback transform is only needed during death. Active animation
  # owns the single persistent weapon and never resets it to the proxy.
  if not m.ik839.has("last_blade") or bool(m.get("motion839",{}).get("dead",false)):
   weapon.transform=Transform3D(grip.scaled(Vector3.ONE*weapon_scale),palm+grip.z*(.09*weapon_scale))
  PRECISION839.apply839(m,weapon,maxf(.001,float(m.get("motion839",{}).get("dt",.016))))
 var sheath:Node3D=m.mesh_sheath838
 var pelvis=sk.get_bone_global_pose(int(mapping[1]))
 var pelvis_origin=body.to_local(sk.to_global(pelvis.origin))
 # Both animation paths use the rendered pelvis orientation relative to
 # bind, not the direction the proxy happens to be facing this frame.
 var cb=(body.global_transform.affine_inverse()*sk.global_transform).basis.orthonormalized()
 var rest_pelvis=sk.get_bone_global_rest(int(mapping[1])).basis.orthonormalized()
 var hips=cb*pelvis.basis.orthonormalized()*rest_pelvis.inverse()*conv.inverse()
 var sheath_side=float(m.get("saya_side843",-1.0))
 if is_zero_approx(sheath_side): sheath_side=-1.0
 # Saya mouth at the front/upper part of the left hip; closed tip extends
 # back and slightly down, cutting edge up in the traditional obi carry.
 var axis=(hips*Vector3(.09*sheath_side,-.18,-.98)).normalized()
 var up=hips*Vector3.UP
 var edge_down=-(up-axis*up.dot(axis)).normalized()
 var saya_basis=Basis(edge_down,axis.cross(edge_down).normalized(),axis).orthonormalized()
 var mouth=pelvis_origin+hips*Vector3(float(m.saya_offset843)*sheath_side,.075,.105)
 var target_saya=Transform3D(saya_basis.scaled(Vector3.ONE*float(m.get("weapon_scale841",.65))),mouth)
 sheath.transform=target_saya
 FLEX845.step(m,dt)
 WEAPON838.fade838(weapon,alpha)
 WEAPON838.fade838(sheath,alpha)
 alpha837(m,alpha)
