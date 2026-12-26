extends RefCounted

static var templates={}

static func install(m:Dictionary,h:int):
 if not templates.has(h):
  var packed_bytes=PackedByteArray()
  for part in (5 if h==3 else 7 if h==2 else 3):
   var file="res://assets/kairon997_%d.b64"%part if h==2 else "res://assets/hero922_%d_%d.b64"%[h,part]
   if h==3: file="res://assets/alice961_%d.b64"%part
   if not FileAccess.file_exists(file): return
   packed_bytes.append_array(Marshalls.base64_to_raw(FileAccess.get_file_as_string(file)))
  var data=packed_bytes.decompress_dynamic(6291456 if h==2 else 4194304,FileAccess.COMPRESSION_GZIP)
  var doc=GLTFDocument.new()
  var state=GLTFState.new()
  if data.is_empty() or doc.append_from_buffer(data,"",state)!=OK: return
  var root=doc.generate_scene(state)
  if root==null: return
  if h==2:
   for part in root.find_children("*","MeshInstance3D",true,false):
    for i in part.mesh.get_surface_count():
     var material=part.mesh.surface_get_material(i) as StandardMaterial3D
     if material==null: continue
     if material.albedo_texture!=null:
      if part.name.begins_with("Head"):
       material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
      else:
       material.diffuse_mode=BaseMaterial3D.DIFFUSE_TOON
       material.roughness=.95
       material.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
       material.emission_enabled=true
       material.emission=Color.WHITE
       material.emission_texture=material.albedo_texture
       material.emission_energy_multiplier=.15
      material.vertex_color_use_as_albedo=false
      material.cull_mode=BaseMaterial3D.CULL_DISABLED
     elif part.name.begins_with("Head"):
      material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
      if material.resource_name!="Jaw and cheek shadow": material.albedo_color=Color("e7b9ac")
     elif part.name.begins_with("Hair"):
      material.diffuse_mode=BaseMaterial3D.DIFFUSE_TOON
      material.emission_enabled=true
      material.emission=material.albedo_color
      material.emission_energy_multiplier=.14
      material.roughness=.7
      material.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
     else:
      material.diffuse_mode=BaseMaterial3D.DIFFUSE_TOON
      if material.metallic>.3 and material.roughness<.55:
       material.roughness=.29 if material.metallic>.4 else .39
  var packed=PackedScene.new()
  var result=packed.pack(root)
  root.free()
  if result!=OK: return
  templates[h]=packed
 var model=templates[h].instantiate()
 var rig={}
 for key in ["Chest","Head","Mantle","ArmL","ArmR","LegL","LegR","KneeL","KneeR","ForeL","ForeR","ToolR","Drone","Hair","Shield","ToolL"]:
  rig[key]=model.find_child(key,true,false)
  if rig[key]==null and key not in ["Drone","Shield","ToolL"]:
   model.free()
   return
 if h==2:
  for key in ["UpperSpine","WristR","WristL","AnkleR","AnkleL"]:
   rig[key]=model.find_child(key,true,false)
   if rig[key]==null:
    model.free()
    return
  m.kairon992=true
 for child in m.body.get_children():
  if child is Node3D and child!=m.get("fire_ring"): child.free()
 m.body.scale=Vector3.ONE
 m.body.add_child(model)
 for part in model.find_children("*","MeshInstance3D",true,false):
  if part.mesh.get_surface_count()==1: part.material_override=part.mesh.surface_get_material(0)
 if h==3:
  for key in ["Hip","HandR","HandL","FootR","FootL"]: rig[key]=model.find_child(key,true,false)
  m.alice961=true
 m.rig921=rig
 m.arms=[rig.ArmL,rig.ArmR]
 m.legs=[rig.LegL,rig.LegR]
 m.cape=rig.Mantle
 rig.LegL.rotation.z=-.065 if h!=3 else -.024
 rig.LegR.rotation.z=-rig.LegL.rotation.z
 rig.ArmL.rotation.z=-.22
 rig.ArmR.rotation.z=.22
 if h in [3,5,9,11]: rig.ToolR.rotation.z=-.35
 if h==2: rig.Shield.rotation.z=.21
 if h==10: rig.ToolR.rotation.z=.04
 if h==2: rig.ForeL.rotation.x=-.38

static func pose(m,u,t,dt):
 if m.has("alice961"):
  preload("res://scripts/alice_pose961.gd").pose(m,u,t,dt)
  return
 var r=m.rig921
 var moving=u.moving
 var attack=u.attack_anim>0 or u.get("anim72_end",0.)>t
 var step=minf(1.,dt*14.)
 var breath=sin(t*3.+u.id)
 var twist=clampf((r.LegR.rotation.x-r.LegL.rotation.x)*.21,-.24,.24)
 if not attack:
  var spread=.18 if u.hero in [2,6,7] else .22
  r.ArmR.rotation.z=lerpf(r.ArmR.rotation.z,spread,step)
  r.ArmL.rotation.z=lerpf(r.ArmL.rotation.z,-spread,step)
 if u.hero in [3,5,9,11]:
  r.ToolR.rotation.z=-r.ArmR.rotation.z-.13
 if u.hero in [3,5,9,11,10]:
  r.Hair.rotation.x=lerpf(r.Hair.rotation.x,(-.15 if moving else -.02)+.026*breath,step)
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
