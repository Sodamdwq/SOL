extends RefCounted

static var template:PackedScene

static func install(m:Dictionary):
 if template==null:
  var compressed=PackedByteArray()
  for i in range(4):
   var path="res://assets/kane_model912_%d.b64"%i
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
 m.player912=player
 m.muzzle912=tip
 for key in ["Run","Idle","Fan"]:
  player.get_animation(key).loop_mode=Animation.LOOP_LINEAR
 player.play("Idle")
