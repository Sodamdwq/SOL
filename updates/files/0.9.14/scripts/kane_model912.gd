extends RefCounted

static var template:PackedScene

static func install(m:Dictionary):
 if template==null:
  var compressed=PackedByteArray()
  for i in range(4):
   var path="res://assets/kane_model913_%d.b64"%i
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
 if move: m.phase913=fmod(m.phase913+dt*clampf(speed/5.3,.25,2.5),run.length)
 var full=clip in ["RollForward","Fall","Judgment","Burst"]
 m.stride913=0. if full else move_toward(m.stride913,1. if move else 0.,dt*10.)
 if clip!=m.clip913:
  m.previous913.clear()
  for n in m.joints913: m.previous913.append(n.transform)
  m.mix913=0. if m.clip913!="" else 1.
  m.clip913=clip
  player.play(clip,0.)
 if clip=="Run": time=m.phase913
 player.seek(clampf(time,0.,player.get_animation(clip).length),true)
 # The glTF loader strips constant tracks. Reset the weapon seat and roll axis
 # before blending so an interrupted reload cannot leave the cylinder outside the frame.
 if clip!="Reload": m.drum913.position=m.seat913
 if clip not in ["RollForward","Fall"]: m.pivot913.quaternion=Quaternion.IDENTITY
 if clip not in ["Shoot","Aim","Fan","Judgment","Burst"]: m.hammer913.quaternion=Quaternion.IDENTITY
 if m.stride913>0. and clip!="Run":
  for track in m.lower913:
   var n=track[1]
   var i=track[0]
   if run.track_get_type(i)==Animation.TYPE_ROTATION_3D:
    n.quaternion=n.quaternion.slerp(run.rotation_track_interpolate(i,m.phase913),m.stride913)
   elif run.track_get_type(i)==Animation.TYPE_POSITION_3D:
    n.position=n.position.lerp(run.position_track_interpolate(i,m.phase913),m.stride913)
 if m.stride913>0.: stride914(m,m.phase913/run.length,m.stride913)
 if m.mix913<1.:
  m.mix913=minf(1.,m.mix913+dt/(.036 if clip in ["Shoot","Burst","RollForward","Fan"] else .108))
  for i in m.joints913.size():
   var n=m.joints913[i]
   n.transform=m.previous913[i].interpolate_with(n.transform,smoothstep(0.,1.,m.mix913))

# Local +Z is forward. Keep the foot planted during stance, then lift the
# heel behind the knee before swinging through. The two legs are half a cycle apart.
static func stride914(m,phase:float,weight:float):
 const STEP=5.3*.54
 const STANCE=.36
 var hip=.913-.048*cos(phase*TAU*2.)
 var height=hip+.174-m.legs914[0][0].position.y
 m.pivot913.position.y=lerpf(m.pivot913.position.y,height,weight)
 for side in 2:
  var leg=m.legs914[side]
  var thigh:Node3D=leg[0]
  var shin:Node3D=leg[1]
  var boot:Node3D=leg[2]
  var t=fposmod(phase+.5*side-.32,1.)
  var z=STEP*(STANCE*.5-t)
  var lift=0.
  var pitch=0.
  if t>STANCE:
   var x=(t-STANCE)/(1.-STANCE)
   var curve=sin(PI*x)
   z+=STEP*smoothstep(0.,1.,x)
   lift=curve*curve*(.33+.135*sin(TAU*x))
   pitch=curve*curve*(.61+.72*sin(TAU*x))
  var h=hip-lift
  var a=Vector2(shin.position.y,shin.position.z).length()
  var b=Vector2(boot.position.y,boot.position.z).length()
  var d=clampf(Vector2(h,z).length(),absf(a-b)+.001,a+b-.001)
  var knee=acos(clampf((d*d-a*a-b*b)/(2.*a*b),-1.,1.))
  var swing=atan2(z,h)+atan2(b*sin(knee),a+b*cos(knee))
  var upper=atan2(shin.position.z,-shin.position.y)-swing
  var lower=atan2(boot.position.z,-boot.position.y)-swing+knee
  thigh.quaternion=thigh.quaternion.slerp(Quaternion(Vector3.RIGHT,upper),weight)
  shin.quaternion=shin.quaternion.slerp(Quaternion(Vector3.RIGHT,lower-upper),weight)
  boot.quaternion=boot.quaternion.slerp(Quaternion(Vector3.RIGHT,pitch-lower),weight)
