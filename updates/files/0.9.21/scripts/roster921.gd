extends RefCounted

static var templates={}

static func install(m:Dictionary,h:int):
 if not templates.has(h):
  var file="res://assets/hero921_%d.b64"%h
  if not FileAccess.file_exists(file): return
  var data=Marshalls.base64_to_raw(FileAccess.get_file_as_string(file)).decompress_dynamic(2097152,FileAccess.COMPRESSION_GZIP)
  var doc=GLTFDocument.new()
  var state=GLTFState.new()
  if data.is_empty() or doc.append_from_buffer(data,"",state)!=OK: return
  var root=doc.generate_scene(state)
  if root==null: return
  var packed=PackedScene.new()
  var result=packed.pack(root)
  root.free()
  if result!=OK: return
  templates[h]=packed
 var model=templates[h].instantiate()
 var rig={}
 for key in ["Chest","Head","Mantle","ArmL","ArmR","LegL","LegR","KneeL","KneeR","ForeL","ForeR","ToolR","Drone"]:
  rig[key]=model.find_child(key,true,false)
  if rig[key]==null and key not in ["ToolR","Drone"]:
   model.free()
   return
 for child in m.body.get_children():
  if child is Node3D and child!=m.get("fire_ring"): child.free()
 m.body.scale=Vector3.ONE
 m.body.add_child(model)
 for part in model.find_children("*","MeshInstance3D",true,false):
  if part.mesh.get_surface_count()==1: part.material_override=part.mesh.surface_get_material(0)
 m.rig921=rig
 m.arms=[rig.ArmL,rig.ArmR]
 m.legs=[rig.LegL,rig.LegR]
 m.cape=rig.Mantle
 rig.LegL.rotation.z=-.075
 rig.LegR.rotation.z=.075
 rig.ArmL.rotation.z=-.16
 rig.ArmR.rotation.z=.16
 if h in [3,5,9,11]: rig.ToolR.rotation.z=.19
 if h==10: rig.ToolR.rotation.z=.04
 if h==2: rig.ForeL.rotation.x=-.38

static func pose(m,u,t,dt):
 var r=m.rig921
 var moving=u.moving
 var attack=u.attack_anim>0 or u.get("anim72_end",0.)>t
 var step=minf(1.,dt*14.)
 var breath=sin(t*3.+u.id)
 var twist=clampf((r.LegR.rotation.x-r.LegL.rotation.x)*.21,-.24,.24)
 r.Chest.rotation.y=lerpf(r.Chest.rotation.y,twist+(.32 if attack else .02*breath),step)
 r.Head.rotation.y=-r.Chest.rotation.y*.77
 r.Head.rotation.x=.045*breath
 r.KneeL.rotation.x=lerpf(r.KneeL.rotation.x,.09+maxf(0.,r.LegL.rotation.x)*.87 if moving else .065,step)
 r.KneeR.rotation.x=lerpf(r.KneeR.rotation.x,.09+maxf(0.,r.LegR.rotation.x)*.87 if moving else .065,step)
 r.ForeL.rotation.x=lerpf(r.ForeL.rotation.x,-.56 if u.hero==2 or moving else -.16,step)
 r.ForeR.rotation.x=lerpf(r.ForeR.rotation.x,-.09 if attack else (-.45 if moving else -.17),step)
 if r.ToolR:
  if u.hero in [3,5,9,11]:
   r.ToolR.rotation.x=-(r.ArmR.rotation.x+r.ForeR.rotation.x)*1.14
  elif u.hero==10:
   r.ToolR.rotation.x=-1.56-r.ArmR.rotation.x-r.ForeR.rotation.x if attack else -.26
  elif u.hero in [2,7,8]:
   r.ToolR.rotation.x=lerpf(r.ToolR.rotation.x,-.34 if moving else -.1,step)
 if r.Drone:
  r.Drone.position.y=1.93+.075*sin(t*3.1)
  r.Drone.rotation.y=.39*breath
