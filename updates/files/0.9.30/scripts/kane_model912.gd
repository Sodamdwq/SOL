extends RefCounted

const MOTION=preload("res://scripts/motion930.gd")
static var template:PackedScene

static func install(m:Dictionary):
 if template==null:
  var compressed=PackedByteArray()
  for i in range(3):
   var path="res://assets/kane_model916_%d.b64"%i
   if not FileAccess.file_exists(path): return
   compressed.append_array(Marshalls.base64_to_raw(FileAccess.get_file_as_string(path)))
  var data=compressed.decompress_dynamic(4194304,FileAccess.COMPRESSION_GZIP)
  var doc=GLTFDocument.new()
  var state=GLTFState.new()
  if doc.append_from_buffer(data,"",state)!=OK: return
  var root=doc.generate_scene(state)
  if root==null: return
  var packed=PackedScene.new()
  var result=packed.pack(root)
  root.free()
  if result!=OK: return
  template=packed
 var model=template.instantiate()
 var player=model.find_child("AnimationPlayer",true,false)
 var tip=model.find_child("Muzzle",true,false)
 if not player or not tip:
  model.free()
  return
 for child in m.body.get_children():
  if child is Node3D: child.hide()
 m.body.add_child(model)
 m.drum913=model.find_child("Drum",true,false)
 m.seat913=m.drum913.position
 m.pivot913=model.find_child("Pivot",true,false)
 m.hammer913=model.find_child("Hammer",true,false)
 m.player912=player
 m.muzzle912=tip
 for key in ["Run","Idle","Fan"]:
  player.get_animation(key).loop_mode=Animation.LOOP_LINEAR
 player.play("Idle")

# The game samples the upper clip on the combat clock. Legs and coat retain their own stride.
static func setup913(m):
 var player=m.player912
 player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
 var root=player.get_node(player.root_node)
 var run=player.get_animation("Run")
 m.chest914=root.find_child("Chest",true,false)
 m.legs914=[]
 for suffix in ["R","L"]:
  var thigh=root.find_child("Thigh"+suffix,true,false)
  var shin=root.find_child("Shin"+suffix,true,false)
  var boot=root.find_child("Boot"+suffix,true,false)
  m.legs914.append([thigh,shin,boot])
 m.runArms930=[]
 for side in ["R","L"]:
  m.runArms930.append([root.find_child("Upper"+side,true,false),root.find_child("Lower"+side,true,false),root.find_child("Hand"+side,true,false)])
 m.head930=root.find_child("Head",true,false)
 m.lower913=[]
 m.joints913=[]
 m.phase913=0.
 m.stride913=0.
 m.clip913=""
 m.previous913=[]
 for i in run.get_track_count():
  var path=run.track_get_path(i)
  var joint=root.get_node(path)
  if joint not in m.joints913: m.joints913.append(joint)
  if joint.name in ["Pivot","ThighL","ThighR","ShinL","ShinR","BootL","BootR","TailL","TailR"]:
   m.lower913.append([i,joint])
 for name in ["Drum","Hammer"]:
  var part=root.find_child(name,true,false)
  if part and part not in m.joints913: m.joints913.append(part)
 player.advance(0.)

static func pose913(m,clip,time,move,speed,dt):
 if not m.has("lower913"): setup913(m)
 var player=m.player912
 var run=player.get_animation("Run")
 if m.has("restore930"):
  for entry in m.restore930: entry[0].transform=entry[1]
  m.erase("restore930")
 var full=clip in ["RollForward","Fall","Judgment","Burst","Volley"]
 MOTION.clock(m,move,speed,dt,full)
 m.stride913=m.blend930
 m.phase913=fposmod(m.step930+.32,1.)*run.length
 if clip!=m.clip913:
  m.previous913.clear()
  for n in m.joints913: m.previous913.append(n.transform)
  m.mix913=0. if m.clip913!="" and clip not in ["Volley","Recover"] else 1.
  m.clip913=clip
  player.play(clip,0.)
 if clip=="Run": time=m.phase913
 player.seek(clampf(time,0.,player.get_animation(clip).length),true)
 # The glTF loader strips constant tracks. Reset the weapon seat and roll axis
 # before blending so an interrupted reload cannot leave the cylinder outside the frame.
 if clip!="Reload": m.drum913.position=m.seat913
 if clip not in ["Shoot","Aim","Fan","Judgment","Burst","Volley"]: m.hammer913.quaternion=Quaternion.IDENTITY
 if m.stride913>0. and clip!="Run":
  for track in m.lower913:
   var n=track[1]
   var i=track[0]
   if run.track_get_type(i)==Animation.TYPE_ROTATION_3D:
    n.quaternion=n.quaternion.slerp(run.rotation_track_interpolate(i,m.phase913),m.stride913)
   elif run.track_get_type(i)==Animation.TYPE_POSITION_3D:
    n.position=n.position.lerp(run.position_track_interpolate(i,m.phase913),m.stride913)
 if m.mix913<1.:
  m.mix913=minf(1.,m.mix913+dt/(.055 if clip in ["Shoot","Burst","RollForward","Fan"] else .145))
  for i in m.joints913.size():
   var n=m.joints913[i]
   n.transform=m.previous913[i].interpolate_with(n.transform,smoothstep(0.,1.,m.mix913))


 if full or m.blend930<=0.: return
 var w=m.blend930
 var swing=m.swing930
 var load=m.weight930
 var pivot=m.pivot913
 var chest=m.chest914
 m.restore930=[]
 for n in [pivot,chest,m.head930]:
  m.restore930.append([n,n.transform])
 for chain in m.legs914:
  for n in chain: m.restore930.append([n,n.transform])
 var height=.942+.053*cos(2.*TAU*m.step930+1.)
 var chest_frame=pivot.basis*chest.basis
 pivot.position=pivot.position.lerp(Vector3(-.042*load,height,0.),w)
 pivot.quaternion=pivot.quaternion.slerp(Quaternion.from_euler(Vector3(.029,-.14*swing,.052*load)),w)
 if clip=="Run":
  chest.quaternion=chest.quaternion.slerp(Quaternion.from_euler(Vector3(.222+.032*cos(TAU*2.*m.step930),.32*swing,-.083*load)),w)
  m.head930.quaternion=m.head930.quaternion.slerp(Quaternion.from_euler(Vector3(-.148,-.18*swing,.046*load)),w)
  for i in 2:
   var sign_x=-1. if i==0 else 1.
   var arm=m.runArms930[i]
   for n in arm: m.restore930.append([n,n.transform])
   var beat=sign_x*swing
   arm[0].quaternion=arm[0].quaternion.slerp(Quaternion.from_euler(Vector3(.18+.68*beat,.09*sign_x,.17*sign_x)),w)
   arm[1].quaternion=arm[1].quaternion.slerp(Quaternion.from_euler(Vector3(-1.03+.21*beat,-.09*sign_x,.04*sign_x)),w)
   arm[2].quaternion=arm[2].quaternion.slerp(Quaternion.from_euler(Vector3(.11+.13*beat,-.09*sign_x,.075*load)),w)
 else:
  # Counter the pelvis while keeping the hands together through the reload.
  chest.basis=pivot.basis.inverse()*chest_frame
 MOTION.legs(m,false)
