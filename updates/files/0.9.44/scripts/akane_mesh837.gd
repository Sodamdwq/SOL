extends RefCounted
# Experimental private/evaluation character asset. Keep the original rig as a
# fallback and animation driver. Never require a network connection to play.
const DRIVER = preload("res://scripts/akane_rig836.gd")
const CLASSIC903 = preload("res://scripts/akane_classic903.gd")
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
static var camellia905:Node3D
static var tried905=false

static func outfit905()->Node3D:
 if tried905: return camellia905
 tried905=true
 var archive=PackedByteArray()
 for i in range(10):
  var path="res://assets/akane944_%02d.json"%i
  if not FileAccess.file_exists(path): return null
  var part=JSON.parse_string(FileAccess.get_file_as_string(path))
  if not part is String: return null
  archive.append_array(Marshalls.base64_to_raw(part))
 var bytes=archive.decompress(7252492,FileAccess.COMPRESSION_GZIP)
 if not valid837(bytes,7252492): return null
 var doc=GLTFDocument.new()
 var state=GLTFState.new()
 if doc.append_from_buffer(bytes,"",state)!=OK: return null
 camellia905=doc.generate_scene(state) as Node3D
 return camellia905



static func valid837(bytes:PackedByteArray,expected:int=0)->bool:
 return bytes.size()>=20 and bytes.size()<=maxi(8*1024*1024,expected) and (expected==0 or bytes.size()==expected) and bytes.decode_u32(0)==0x46546C67 and bytes.decode_u32(4)==2 and bytes.decode_u32(8)==bytes.size()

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

# The original hand-sculpted SOL model is a separate collection of
# procedural meshes, never a recolour of the imported GLB. Attach those
# meshes to the same normalized humanoid bones used by the current FK.
# One continuous weighted textile mesh from shoulder to wrist or hip to
# ankle. The elbow and knee rings blend adjacent bones instead of
# displaying disconnected rigid cylinders through bent joints.
static func limb_mesh891(body:Node3D,sk:Skeleton3D,ids:Array,leg:bool,bare_shoulder:bool=false)->MeshInstance3D:
 var a=rest_point837(body,sk,int(ids[0]))
 var b=rest_point837(body,sk,int(ids[1]))
 var c=rest_point837(body,sk,int(ids[2]))
 var u=(b-a).normalized()
 var v=(c-b).normalized()
 var mid=(u+v).normalized()
 if mid.length_squared()<.001: mid=u
 var l1=a.distance_to(b)
 var l2=b.distance_to(c)
 var upper= .096 if leg else .068
 var joint= .060 if leg else .048
 var end= .056 if leg else .043
 var rows=[
  [a-u*.035,u,upper*.79,0.0],
  [a+u*l1*.07,u,upper,0.0],
  [a+u*l1*.35,u,upper*.96,0.0],
  [a+u*l1*.67,u,lerpf(upper,joint,.65),.0],
  [b-u*l1*.17,u,joint*1.08,.10],
  [b-u*l1*.07,(u+mid).normalized(),joint,.28],
  [b,mid,joint,.50],
  [b+v*l2*.08,(v+mid).normalized(),joint,.72],
  [b+v*l2*.20,v,joint*1.07,.92],
  [b+v*l2*.39,v,joint*1.09,1.0],
  [b+v*l2*.68,v,lerpf(joint,end,.5),1.0],
  [c-v*.014,v,end,1.0],
  [c+v*.021,v,end*.96,1.0]]
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_smooth_group(0)
 var count=24
 var to_skeleton=sk.global_transform.affine_inverse()*body.global_transform
 for row in rows:
  var center:Vector3=row[0]
  var axis:Vector3=row[1]
  var depth=Vector3.BACK-axis*Vector3.BACK.dot(axis)
  if depth.length_squared()<.0001: depth=Vector3.RIGHT-axis*Vector3.RIGHT.dot(axis)
  depth=depth.normalized()
  var across=axis.cross(depth).normalized()
  var w=float(row[3])
  for i in range(count):
   var ang=TAU*i/count
   var p=center+across*cos(ang)*float(row[2])+depth*sin(ang)*float(row[2])*.92
   var tint=Color("2b2938")
   var sleeve_t=center.distance_to(a)/maxf(.001,l1)
   if bare_shoulder and sleeve_t<.26: tint=Color("e6bfae")
   elif bare_shoulder and sleeve_t<.36: tint=Color("a82e45")
   if not leg and sleeve_t>1.55: tint=tint.lerp(Color("403446"),.35)
   st.set_color(tint)
   st.set_bones(PackedInt32Array([int(ids[0]),int(ids[1]),0,0]))
   st.set_weights(PackedFloat32Array([1.0-w,w,0.0,0.0]))
   st.add_vertex(to_skeleton*p)
 for j in range(rows.size()-1):
  for i in range(count):
   var p=j*count+i
   var q=j*count+(i+1)%count
   for ix in [p,q,p+count,q,q+count,p+count]: st.add_index(ix)
 st.generate_normals()
 var mi=MeshInstance3D.new()
 mi.name=("ContinuousLeg891_" if leg else "ContinuousSleeve891_")+str(ids[0])
 mi.mesh=st.commit()
 var mat=StandardMaterial3D.new()
 mat.albedo_color=Color.WHITE
 mat.vertex_color_use_as_albedo=true
 mat.roughness=.86
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mi.set_surface_override_material(0,mat)
 var skin=Skin.new()
 for i in range(sk.get_bone_count()): skin.add_bind(i,sk.get_bone_global_rest(i).affine_inverse())
 sk.add_child(mi)
 mi.skin=skin
 mi.skeleton=NodePath("..")
 mi.custom_aabb=AABB(Vector3(-200,-200,-200),Vector3(400,400,400))
 return mi

# A continuous, fitted wrap tunic with real skin weights through the
# waist and chest. The neckline, sash and lapel are part of the surface,
# not floating boxes or disconnected cylinders.
static func torso899(body:Node3D,sk:Skeleton3D,mp:Dictionary)->MeshInstance3D:
 var ids=[int(mp[1]),int(mp[2]),int(mp[3]),int(mp[4])]
 var hip=rest_point837(body,sk,ids[0])
 var neck=rest_point837(body,sk,ids[3])
 var shoulder_l=rest_point837(body,sk,int(mp[6]))
 var shoulder_r=rest_point837(body,sk,int(mp[9]))
 var side=(shoulder_r-shoulder_l)
 side.y=0.0
 side=side.normalized()
 if side.length_squared()<.001: side=Vector3.RIGHT
 var front=Vector3.BACK-side*side.dot(Vector3.BACK)
 front=front.normalized()
 var span=shoulder_l.distance_to(shoulder_r)
 var hw=rest_point837(body,sk,int(mp[12])).distance_to(rest_point837(body,sk,int(mp[15])))
 var hip_r=clampf(hw*.78,.145,.205)
 var shoulder_radii=clampf(span*.53,.18,.245)
 var bottom=hip.y-.095
 var top=neck.y+.045
 var profile=[
  [0.0,hip_r*.89,.105],[.10,hip_r,.128],[.22,hip_r*.96,.127],
  [.34,hip_r*.81,.107],[.44,hip_r*.77,.105],[.54,hip_r*.87,.118],
  [.66,shoulder_radii*.88,.142],[.76,shoulder_radii,.132],
  [.84,shoulder_radii*.91,.115],[.91,shoulder_radii*.66,.091],
  [.96,.080,.073],[1.0,.070,.068]]
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_smooth_group(0)
 var count=72
 var height_steps=72
 var to_skeleton=sk.global_transform.affine_inverse()*body.global_transform
 var rest_y=[]
 for id in ids: rest_y.append(rest_point837(body,sk,id).y)
 for j in range(height_steps+1):
  var t=float(j)/height_steps
  var row=profile[0]
  var nxt=profile[1]
  for i in range(profile.size()-1):
   row=profile[i]
   nxt=profile[i+1]
   if t<=float(nxt[0]): break
  var u=clampf((t-float(row[0]))/maxf(.001,float(nxt[0])-float(row[0])),0.0,1.0)
  var w=lerpf(float(row[1]),float(nxt[1]),u)
  var d=lerpf(float(row[2]),float(nxt[2]),u)
  var y=lerpf(bottom,top,t)
  var center=hip.lerp(neck,t)
  center.y=y
  var b0=ids[0]
  var b1=ids[0]
  var blend=0.0
  if y>=float(rest_y[-1]):
   b0=ids[-1]
   b1=b0
  elif y>float(rest_y[0]):
   for i in range(ids.size()-1):
    if y<=float(rest_y[i+1]):
     b0=ids[i]
     b1=ids[i+1]
     blend=smoothstep(0.0,1.0,(y-float(rest_y[i]))/maxf(.001,float(rest_y[i+1])-float(rest_y[i])))
     break
  for i in range(count):
   var ang=TAU*float(i)/count
   var x=cos(ang)
   var z=sin(ang)
   var p=center+side*x*w+front*z*d
   # Subtle fabric volume and diagonal folds around the waist.
   var fold=.0045*sin(ang*5.0+t*14.0)*sin(PI*t)+.0028*sin(ang*9.0-t*20.0)*exp(-pow((t-.41)/.25,2.0))
   p+= (side*x+front*z)*fold
   var tint=Color("343345").lerp(Color("21212e"),.5+.5*cos(ang*3.0+t*8.0))
   if t>.23 and t<.34:
    tint=Color("8d233d").lerp(Color("c13b50"),.5+.5*sin(ang*9.0+t*72.0))
    p+=(side*x+front*z)*(.007+.002*sin(t*115.0))
    if t>.315 or t<.244: tint=Color("c1a071")
   elif t>=.34:
    # Asymmetrical wrap top: one shoulder and clavicle are uncovered.
    var cutoff=.77+.15*maxf(0.0,-x)-.065*maxf(0.0,x)*maxf(0.0,z)
    if t>cutoff and t<.97: tint=Color("e6bfae")
    if absf(t-cutoff)<.018: tint=Color("a92e44")
    if z>0.0 and t<cutoff and t>.34:
     var seam=x-lerpf(-.57,.24,clampf((t-.34)/.48,0.0,1.0))
     if absf(seam)<.088:
      tint=Color("ad3047")
      p+=front*.005
     if absf(seam+.11)<.027: tint=Color("c4a274")
     # Restrained embroidery follows the wrapped fabric.
     if t>.43 and t<.70 and absf(seam-.18)<.12:
      var petal=absf(sin((t-.43)*42.0))*absf(sin((seam-.18)*23.0))
      if petal>.87: tint=tint.lerp(Color("8f5a71"),.72)
   if t>.958: tint=Color("23202c")
   if t>.975 and t<.991: tint=Color("bfa074")
   st.set_color(tint)
   st.set_bones(PackedInt32Array([b0,b1,0,0]))
   st.set_weights(PackedFloat32Array([1.0-blend,blend,0,0]))
   st.add_vertex(to_skeleton*p)
 for j in range(height_steps):
  for i in range(count):
   var p=j*count+i
   var q=j*count+(i+1)%count
   for ix in [p,q,p+count,q,q+count,p+count]: st.add_index(ix)
 st.generate_normals()
 var mi=MeshInstance3D.new()
 mi.name="ClassicFittedTunic899"
 mi.mesh=st.commit()
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.albedo_color=Color.WHITE
 mat.roughness=.82
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mi.set_surface_override_material(0,mat)
 var skin=Skin.new()
 for i in range(sk.get_bone_count()): skin.add_bind(i,sk.get_bone_global_rest(i).affine_inverse())
 sk.add_child(mi)
 mi.skin=skin
 mi.skeleton=NodePath("..")
 mi.custom_aabb=AABB(Vector3(-200,-200,-200),Vector3(400,400,400))
 return mi

# Independent classic hand geometry, built in the imported skeleton's
# bind pose. Every finger uses the exact same joint IDs and skinning
# transforms as Blood Moon; no vertices or materials are copied.
static func hand_chains901(sk:Skeleton3D,hand:int)->Dictionary:
 var chains={}
 for label in ["thumb","index","middle","ring","pinky"]:
  var chain=[]
  for i in range(sk.get_bone_count()):
   if i==hand or not PRECISION839.descendant839(sk,i,hand): continue
   var n=PRECISION839.name839(sk.get_bone_name(i))
   if n.contains("tip") or n.ends_with("end"): continue
   if n.contains(label) or (label=="pinky" and n.contains("little")): chain.append(i)
  chain.sort_custom(func(a,b): return PRECISION839.depth839(sk,a)<PRECISION839.depth839(sk,b))
  chains[label]=chain.slice(0,3)
 return chains

# Each ring stores a center, two cross-section directions, radii,
# and two actual skeleton bone IDs with a normalized blend weight.
static func hand_tube901(st:SurfaceTool,rows:Array,conversion:Transform3D,sides:int,start:int)->int:
 for row in rows:
  var center:Vector3=row[0]
  var x:Vector3=row[1]
  var z:Vector3=row[2]
  for j in range(sides):
   var ang=TAU*float(j)/float(sides)
   var p=center+x*cos(ang)*float(row[3])+z*sin(ang)*float(row[4])
   var blend=float(row[7])
   st.set_bones(PackedInt32Array([int(row[5]),int(row[6]),0,0]))
   st.set_weights(PackedFloat32Array([1.0-blend,blend,0.0,0.0]))
   st.set_color(row[8])
   st.add_vertex(conversion*p)
 for k in range(rows.size()-1):
  for j in range(sides):
   var a=start+k*sides+j
   var b=start+k*sides+(j+1)%sides
   for ix in [a,b,a+sides,b,b+sides,a+sides]: st.add_index(ix)
 var last=start+(rows.size()-1)*sides
 for j in range(1,sides-1):
  for ix in [start,start+j+1,start+j,last,last+j,last+j+1]: st.add_index(ix)
 return start+rows.size()*sides

static func classic_hand901(body:Node3D,sk:Skeleton3D,hand:int,forearm:int)->MeshInstance3D:
 var info=PRECISION839.hand_info839(body,sk,hand,forearm)
 var chains=hand_chains901(sk,hand)
 var wrist=rest_point837(body,sk,hand)
 var frame=PRECISION839.world_basis839(body,sk)*sk.get_bone_global_rest(hand).basis.orthonormalized()*info.frame
 var width=frame.x.normalized()
 var long=frame.y.normalized()
 var normal=frame.z.normalized()
 var middle:Array=chains.middle
 var length=float(info.length)/.67
 if not middle.is_empty():
  length=maxf(.018,(rest_point837(body,sk,int(middle[0]))-wrist).dot(long))
 var index:Array=chains.index
 var pinky:Array=chains.pinky
 var half_width=length*.48
 if not index.is_empty() and not pinky.is_empty():
  half_width=absf((rest_point837(body,sk,int(index[0]))-rest_point837(body,sk,int(pinky[0]))).dot(width))*.5+length*.11
 half_width=clampf(half_width,length*.30,length*.72)
 var depth=length*.24
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_smooth_group(0)
 var conversion=sk.global_transform.affine_inverse()*body.global_transform
 var cloth=Color("2d2735")
 var trim=Color("8d293f")
 var pale=Color("e6bfae")
 var palm_rows=[
  [wrist-long*length*.16,width,normal,half_width*.66,depth*.76,forearm,hand,.60,cloth],
  [wrist,width,normal,half_width*.70,depth*.85,hand,hand,0.0,trim],
  [wrist+long*length*.18,width,normal,half_width*.83,depth,hand,hand,0.0,cloth],
  [wrist+long*length*.52,width,normal,half_width,depth,hand,hand,0.0,cloth],
  [wrist+long*length*.82,width,normal,half_width*.98,depth*.80,hand,hand,0.0,cloth],
  [wrist+long*length*1.02,width,normal,half_width*.88,depth*.57,hand,hand,0.0,cloth]]
 var start=hand_tube901(st,palm_rows,conversion,16,0)
 var used=0
 for label in chains:
  var chain:Array=chains[label]
  if chain.is_empty(): continue
  var points:Array=[]
  for id in chain: points.append(rest_point837(body,sk,int(id)))
  var tail=int(chain[-1])
  var tip=PRECISION839.child839(sk,tail)
  var end_dir=long
  var end_len=length*.25
  if points.size()>1:
   end_dir=PRECISION839.normalized839(points[-1]-points[-2],long)
   end_len=clampf(points[-1].distance_to(points[-2])*.76,length*.12,length*.48)
  var end:Vector3=points[-1]+end_dir*end_len
  if tip>=0:
   var candidate=rest_point837(body,sk,tip)
   if candidate.distance_to(points[-1])>length*.055 and candidate.distance_to(points[-1])<length*.68: end=candidate
  points.append(end)
  var rows:Array=[]
  var radius=half_width*.225
  if label=="thumb": radius*=1.12
  elif label=="pinky": radius*=.78
  for j in range(chain.size()):
   var p:Vector3=points[j]
   var q:Vector3=points[j+1]
   var dir=PRECISION839.normalized839(q-p,long)
   var x=PRECISION839.normalized839(width-dir*width.dot(dir),normal.cross(dir))
   var z=PRECISION839.normalized839(x.cross(dir),normal)
   var id=int(chain[j])
   var previous=hand if j==0 else int(chain[j-1])
   var rad=radius*(1.0-.15*j)
   var tint=cloth if j==0 else pale
   if j==0:
    rows.append([p-(q-p)*.15,x,z,rad,rad*.83,previous,id,.18,cloth])
   rows.append([p,x,z,rad,rad*.86,previous,id,.50,tint])
   rows.append([p.lerp(q,.23),x,z,rad,rad*.83,id,id,0.0,tint])
   rows.append([p.lerp(q,.78),x,z,rad*.88,rad*.76,id,id,0.0,pale])
   if j==chain.size()-1:
    rows.append([q,x,z,rad*.53,rad*.50,id,id,0.0,pale])
  start=hand_tube901(st,rows,conversion,10,start)
  used+=chain.size()
 st.generate_normals()
 var mi=MeshInstance3D.new()
 mi.name="ClassicRiggedHand901_"+str(hand)
 mi.mesh=st.commit()
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.albedo_color=Color.WHITE
 mat.roughness=.77
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mi.set_surface_override_material(0,mat)
 var skin=Skin.new()
 for i in range(sk.get_bone_count()): skin.add_bind(i,sk.get_bone_global_rest(i).affine_inverse())
 sk.add_child(mi)
 mi.skin=skin
 mi.skeleton=NodePath("..")
 mi.custom_aabb=AABB(Vector3(-200,-200,-200),Vector3(400,400,400))
 mi.set_meta("finger_bones901",used)
 print("SOL classic independent hand ",hand," finger joints ",used)
 return mi

static func classic_model885(body:Node3D,sk:Skeleton3D,_source:Skeleton3D,mapping:Dictionary,flex:Dictionary)->Array:
 var result=CLASSIC903.build(body,sk,mapping,flex)
 # Reuse the same independent, weighted hands already attached to
 # the verified wrist and finger bones. No hand or animation edits.
 for id in [8,11]:
  result.append(classic_hand901(body,sk,int(mapping[id]),int(mapping[id-1])))
 return result

static func install837(m:Dictionary)->bool:
 if m.has("mesh837"): return true
 if m.get("mesh_rejected837",false): return false
 var native905=int(m.get("akane_skin884",1))==0 and is_instance_valid(outfit905())
 var chosen905=camellia905 if native905 else template837
 if not is_instance_valid(chosen905): return false
 var body:Node3D=m.body
 var source:Skeleton3D=m.rig836
 var holder=Node3D.new()
 holder.name="AkaneTexturedModel"
 holder.hide()
 body.add_child(holder)
 var imported=chosen905.duplicate()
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
 holder.rotation.y=0.0 if native905 else yaw
 # Match existing SOL proportions and ground level without changing hitboxes.
 var bounds=bounds837(body,meshes)
 var lo:Vector3=bounds.lo
 var hi:Vector3=bounds.hi
 var height=2.23534718 if native905 else hi.y-lo.y # Fixed body calibration, independent of hairstyle.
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
 if native905:
  m.camellia905=true
  for id in range(18,25):
   var bone=sk.find_bone(DRIVER.BONES[id][0])
   if bone>=0: mapping[id]=bone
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
 var weapon:Node3D=m.mesh_weapon837 if m.get("hidden906",false) else WEAPON838.attach838(body,false,native905)
 weapon.name="AkaneKatana"
 var sheath:Node3D=m.mesh_sheath838 if m.get("hidden906",false) else WEAPON838.attach838(body,true,native905)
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
 if not native905: FLEX845.install(m,[] if m.get("hidden906",false) else meshes)
 var classic=int(m.get("akane_skin884",1))==0
 var visible_meshes:Array=[] if m.get("hidden906",false) else meshes
 if classic and not native905:
  for item in meshes: item.hide()
  visible_meshes=classic_model885(body,sk,source,mapping,m.get("flex845",{}))
  m.independent_rigged_hands901=true
 m.skin_outfit884=visible_meshes.size() if classic else 0
 m.skin_id884=0 if classic else 1
 var mats:Array=[]
 for item in visible_meshes:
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

# Use the same FK solver, contact correction, blade, sheath and release
# timing as Blood Moon. Only the visible mesh and its bind axes differ.
# Work in skeleton coordinates. Swing follows the joint endpoints; a second
# projected landmark fixes roll. Preserve the distal world pose in both cases.
static func align908(sk:Skeleton3D,id:int,end:int,reference:Vector3,wanted:Vector3,weight:float):
 var start=sk.get_bone_global_pose(id)
 var finish=sk.get_bone_global_pose(end)
 var rest=sk.get_bone_global_rest(id)
 var axis=(finish.origin-start.origin).normalized()
 var bind=(sk.get_bone_global_rest(end).origin-rest.origin).normalized()
 if axis.length_squared()<.9 or bind.length_squared()<.9: return
 var rotation=start.basis.orthonormalized()*rest.basis.orthonormalized().inverse()
 var swing=Basis(Quaternion((rotation*bind).normalized(),axis))*rotation
 var normal=(swing*reference).slide(axis)
 var goal=wanted.slide(axis)
 if goal.length_squared()>.0001 and normal.length_squared()>.0001:
  var twist=normal.normalized().signed_angle_to(goal.normalized(),axis)
  var blend=weight*smoothstep(.06,.42,goal.length())
  swing=Basis(axis,twist*blend)*swing
 var pose=Transform3D(swing*rest.basis.orthonormalized(),start.origin)
 write908(sk,id,pose)
 write908(sk,end,finish)

static func write908(sk:Skeleton3D,id:int,pose:Transform3D):
 var parent=sk.get_bone_parent(id)
 var local=pose if parent<0 else sk.get_bone_global_pose(parent).affine_inverse()*pose
 sk.set_bone_pose_rotation(id,local.basis.orthonormalized().get_rotation_quaternion())
 sk.set_bone_pose_position(id,local.origin)

static func roll908(sk:Skeleton3D,mp:Dictionary,hands:Dictionary,bind_axes:Basis,native:bool):
 for i in [13,16]:
  var foot=sk.get_bone_global_pose(mp[i+1])
  var foot_rest=sk.get_bone_global_rest(mp[i+1])
  var toe=bind_axes.inverse()*Vector3.BACK
  if not native:
   var idx:int=mp[27 if i==13 else 28]
   var delta=sk.get_bone_global_rest(idx).origin-foot_rest.origin
   if delta.length_squared()>.000001: toe=delta.normalized()
  var forward=foot.basis.orthonormalized()*foot_rest.basis.orthonormalized().inverse()*toe
  var rest_front=bind_axes.inverse()*Vector3.BACK
  var knee=sk.get_bone_global_pose(mp[i]).origin
  var thigh=sk.get_bone_global_pose(mp[i-1]).origin
  var down=(foot.origin-knee).normalized()
  var bend=(knee-thigh).normalized().slide(down)
  var hint=forward.slide(down)
  if bend.length()>.12 and bend.dot(hint)>0.0: hint=hint.lerp(bend.normalized(),.23)
  align908(sk,mp[i],mp[i+1],rest_front,hint,1.0)
 for i in [7,10]:
  var hand:Dictionary=hands["left" if i==7 else "right"]
  var wrist=sk.get_bone_global_pose(mp[i+1])
  var rest=sk.get_bone_global_rest(mp[i+1])
  var elbow=sk.get_bone_global_pose(mp[i]).origin
  var shoulder=sk.get_bone_global_pose(mp[i-1]).origin
  var axis=(wrist.origin-elbow).normalized()
  var frame:Basis=wrist.basis.orthonormalized()*hand.frame
  var bind_frame:Basis=rest.basis.orthonormalized()*hand.frame
  var thumb=frame.x.slide(axis)
  var across=axis.cross(frame.z)
  thumb=thumb.lerp(across,1.0-smoothstep(.05,.45,thumb.length()))
  var fold=(wrist.origin-elbow).normalized().slide((elbow-shoulder).normalized())
  if native and fold.length()>.015:
   align908(sk,mp[i-1],mp[i],bind_axes.inverse()*Vector3.BACK,fold.normalized(),smoothstep(.015,.19,fold.length()))
  align908(sk,mp[i],mp[i+1],bind_frame.x,thumb,1.0)

# Anchor the shoulder on the new torso; solve the elbow in the original
# bend plane, keeping the hand on its independently animated sword socket.
static func arm908(sk:Skeleton3D,mp:Dictionary,i:int):
 var a:int=mp[i]
 var b:int=mp[i+1]
 var c:int=mp[i+2]
 var chest=sk.get_bone_global_pose(mp[3])
 var bind=sk.get_bone_global_rest(mp[3])
 var upper=sk.get_bone_global_pose(a)
 var lower=sk.get_bone_global_pose(b)
 var hand=sk.get_bone_global_pose(c)
 var socket=chest*(bind.affine_inverse()*sk.get_bone_global_rest(a).origin)
 var delta=(upper.origin-socket).limit_length(.032)
 var start=socket+delta*.45
 var reach=hand.origin-start
 var length=reach.length()
 if length<.0001:return
 var axis=reach/length
 var pole=(lower.origin-start).slide(axis)
 if pole.length()<.001: pole=(chest.basis*Vector3.DOWN).slide(axis)
 var u=sk.get_bone_global_rest(a).origin.distance_to(sk.get_bone_global_rest(b).origin)
 var v=sk.get_bone_global_rest(b).origin.distance_to(sk.get_bone_global_rest(c).origin)
 var scale=maxf(1.0,length/((u+v)*.999))
 u*=scale
 v*=scale
 var along=clampf((u*u-v*v+length*length)/(2.0*length),0.0,length)
 var mid=start+axis*along+pole.normalized()*sqrt(maxf(0.0,u*u-along*along))
 upper.origin=start
 lower.origin=mid
 write908(sk,a,upper)
 write908(sk,b,lower)
 write908(sk,c,hand)

static func follow906(m:Dictionary,alpha:float)->bool:
 if not is_instance_valid(template837) or m.get("unsupported906",false): return false
 var driver:Dictionary=m.get("driver906",{})
 var body:Node3D=m.body
 var dst:Skeleton3D=m.mesh_skeleton837
 var dm:Dictionary=m.get("links906",m.mesh_mapping837)
 if driver.is_empty():
  driver={"body":body,"rig836":m.rig836,"akane_skin884":1,"hidden906":true,"mesh_weapon837":m.mesh_weapon837,"mesh_sheath838":m.mesh_sheath838}
  if not install837(driver):
   m.unsupported906=true
   return false
  driver.mesh837.hide()
  var initial=CHOREO846.initialize(driver)
  if initial.is_empty():
   driver.mesh837.queue_free()
   m.unsupported906=true
   return false
  driver.authored846=initial
  m.driver906=driver
  var ref:Skeleton3D=driver.mesh_skeleton837
  dm=dm.duplicate()
  var right_side=rest_point837(body,dst,dm[9]).x-rest_point837(body,dst,dm[6]).x
  if right_side*float(initial.side)<0.0:
   for pair in [[6,9],[7,10],[8,11],[12,15],[13,16],[14,17]]:
    var tmp=dm[pair[0]]
    dm[pair[0]]=dm[pair[1]]
    dm[pair[1]]=tmp
  m.links906=dm
  m.hands906={"right":PRECISION839.hand_info839(body,dst,dm[11],dm[10]),"left":PRECISION839.hand_info839(body,dst,dm[8],dm[7])}
  var offsets={}
  var axes:Basis=driver.mesh_convert837
  var native:Basis=m.mesh_convert837
  for i in range(1,18):
   var a:int=initial.map[i]
   var b:int=dm[i]
   var src_rest=axes*ref.get_bone_global_rest(a).basis.orthonormalized()
   var dst_rest=native*dst.get_bone_global_rest(b).basis.orthonormalized()
   if i in [6,7,9,10,12,13,15,16]:
    var ref_dir=rest_point837(body,ref,initial.map[i+1])-rest_point837(body,ref,a)
    var dst_dir=rest_point837(body,dst,dm[i+1])-rest_point837(body,dst,b)
    dst_rest=Basis(Quaternion(dst_dir.normalized(),ref_dir.normalized()))*dst_rest
   offsets[i]=src_rest.inverse()*dst_rest
  m.offsets906=offsets
  m.independent_rigged_hands901=true
 driver.motion839=m.get("motion839",{})
 update837(driver,alpha)
 var state:Dictionary=driver.authored846
 m.authored846=state
 m.weapon_scale841=driver.weapon_scale841
 var src:Skeleton3D=driver.mesh_skeleton837
 var sm:Dictionary=state.map
 var holder:Node3D=m.mesh837
 holder.transform=driver.mesh837.transform*driver.mesh_base837.affine_inverse()*m.mesh_base837
 var rot=PRECISION839.world_basis839(body,src)
 var inv=PRECISION839.world_basis839(body,dst).inverse()
 var convert=dst.global_transform.affine_inverse()*src.global_transform
 for i in range(1,18):
  var j:int=dm[i]
  var pose=src.get_bone_global_pose(sm[i])
  var basis:Basis=inv*rot*pose.basis.orthonormalized()*m.offsets906[i]
  var pos=convert*pose.origin
  if i==8 or i==11:
   var old:Dictionary=state.hand_right if i==11 else state.hand_left
   var hand:Dictionary=m.hands906.right if i==11 else m.hands906.left
   var frame:Basis=rot*pose.basis.orthonormalized()*old.frame
   var palm=PRECISION839.body_point839(body,src,sm[i])+frame.y*float(old.length)
   # Fit the elliptical grip, with the index toward the guard. Fade out
   # on the released hand and during the death animation.
   var strength=float(state.grip if i==11 else state.off)
   var contact=smoothstep(.36,.89,strength)
   if bool(driver.motion839.get("dead",false)): contact=0.0
   var blade:Basis=state.blade
   var hilt:Vector3=m.mesh_weapon837.position
   var scale_factor=float(driver.weapon_scale841)
   var radial=(-frame.z*float(hand.palm_sign892)).slide(blade.z)
   if radial.length_squared()>.00001 and contact>0.0:
    radial=radial.normalized()
    var lengthwise=(-radial*float(hand.palm_sign892)).cross(blade.z).normalized()
    var seat=Basis(blade.z,lengthwise,blade.z.cross(lengthwise)).orthonormalized()
    var radius=scale_factor*sqrt(pow(.053*radial.dot(blade.x),2)+pow(.038*radial.dot(blade.y),2))
    var point=hilt+blade.z*scale_factor*(-.055 if i==11 else -.232)+radial*(radius+.011)
    palm=palm.lerp(point,contact)
    frame=Basis(frame.get_rotation_quaternion().slerp(seat.get_rotation_quaternion(),contact))
   basis=inv*frame*hand.frame.inverse()
   palm-=frame.y*float(hand.length)
   pos=PRECISION839.local_point839(body,dst,palm)
  var parent=dst.get_bone_global_pose(dst.get_bone_parent(j))
  dst.set_bone_pose_rotation(j,(parent.basis.inverse()*basis).orthonormalized().get_rotation_quaternion())

  if i==1 or i>=6: dst.set_bone_pose_position(j,parent.affine_inverse()*pos)
 for i in [6,9]: arm908(dst,dm,i)
 roll908(dst,dm,m.hands906,m.mesh_convert837,true)
 for side in ["right","left"]:
  var old:Dictionary=state["hand_"+side]
  var hand:Dictionary=m.hands906[side]
  for k in range(mini(old.joints.size(),hand.joints.size())):
   var source_joint:Dictionary=old.joints[k]
   var joint:Dictionary=hand.joints[k]
   var delta:Quaternion=source_joint.rest.inverse()*src.get_bone_pose_rotation(source_joint.i)
   var angle=absf(wrapf(delta.get_angle(),-PI,PI))
   if k<3: angle*=[1.14,1.03,.88][k]
   dst.set_bone_pose_rotation(joint.i,joint.rest*Quaternion(joint.axis,angle))
 for pair in [[18,0],[19,1],[21,2],[22,3]]:
  var j:int=dm[pair[0]]
  var parent=dst.get_bone_global_pose(dst.get_bone_parent(j)).basis.orthonormalized()
  var local=parent.inverse()*inv*Basis.from_euler(driver.flex845.angles[pair[1]])*inv.inverse()*parent
  dst.set_bone_pose_rotation(j,(local*dst.get_bone_rest(j).basis).orthonormalized().get_rotation_quaternion())
 dst.force_update_all_bone_transforms()
 alpha837(m,alpha)
 return true

static func update837(m:Dictionary,alpha:float=1.0):
 if not install837(m): return
 if m.get("camellia905",false) and follow906(m,alpha): return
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
 var using_clip=not m.get("camellia905",false) and CHOREO846.drive(m,weapon,dt)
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
 if using_clip:
  var fk:Dictionary=m.authored846
  roll908(sk,fk.map,{"left":fk.hand_left,"right":fk.hand_right},conv,false)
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

static func release932():
 for source in [template837,camellia905,WEAPON838.weapon_template,WEAPON838.sheath_template]:
  if is_instance_valid(source):source.free()
 template837=null
 camellia905=null
 WEAPON838.weapon_template=null
 WEAPON838.sheath_template=null
 requested837=false
 tried905=false
