extends "res://scripts/shop_v73.gd"

# Original synthesis is a fallback only; licensed recordings are cached once.
const AUDIO_DIR81="user://sol_audio81/"
const AUDIO_PACKS81=[
 ["menu.mp3","https://opengameart.org/sites/default/files/FantasyOrchestralTheme_1.mp3"],
 ["battle.ogg","https://opengameart.org/sites/default/files/heartfelt-battle_loop.ogg"],
 ["swing.zip","https://opengameart.org/sites/default/files/sword_-_starninjas_1.zip"],
 ["clash.zip","https://opengameart.org/sites/default/files/sword_clash_-_starninjas_0.zip"],
 ["rpg.zip","https://opengameart.org/sites/default/files/rpg_sound_pack.zip"]
]
var music81:AudioStreamPlayer
var music_tracks81={}
var fx81={}
var fx_pool81:Array[AudioStreamPlayer]=[]
var fx_last81={}
var fx_batch81=[]
var fx_batch_timer81=0.0
var fx_gain81=.7
var music_gain81=.42
var music_key81=""
var request81:HTTPRequest
var asset_next81=0
var audio_random81=RandomNumberGenerator.new()
var audio_ready81=false
var audio_defer81:Array=[]

func _ready():
 super._ready()
 audio_random81.randomize()
 setup_audio81()
 if DisplayServer.get_name()!="headless": call_deferred("next_audio_asset81")

func setup_audio81():
 music81=AudioStreamPlayer.new()
 add_child(music81)
 for i in range(8):
  var player=AudioStreamPlayer.new()
  add_child(player)
  fx_pool81.append(player)
 for key in ["slash","heavy","shot","arcane","ice","fire","shield","heal","dash","ultimate","tower","minion","impact"]:
  var variants=[]
  for i in range(3): variants.append(fallback_fx81(key,i))
  fx81[key]=variants
 DirAccess.make_dir_recursive_absolute(AUDIO_DIR81)
 var config_audio=ConfigFile.new()
 if config_audio.load("user://sol_audio_settings.cfg")==OK:
  music_gain81=clampf(float(config_audio.get_value("audio","music",.42)),0,1)
  fx_gain81=clampf(float(config_audio.get_value("audio","effects",.7)),0,1)
 audio_ready81=true
 var settings=pause_panel.get_child(0)
 var original: HSlider
 for child in settings.get_children():
  if child is HSlider:
   original=child
   break
 if original!=null:
  original.value=fx_gain81
  original.value_changed.connect(func(v): fx_gain81=v; save_audio81())
 var music_label=Label.new()
 music_label.text="배경음 음량"
 settings.add_child(music_label)
 var slider=HSlider.new()
 slider.min_value=0
 slider.max_value=1
 slider.step=.05
 slider.value=music_gain81
 settings.add_child(slider)
 settings.move_child(music_label,maxi(0,settings.get_child_count()-4))
 settings.move_child(slider,maxi(0,settings.get_child_count()-3))
 slider.value_changed.connect(func(v): music_gain81=v; save_audio81())
 pause_panel.offset_top-=35
 pause_panel.offset_bottom+=35
 for pack in AUDIO_PACKS81:
  var name:String=pack[0]
  var local="res://assets/audio81/"+name
  if FileAccess.file_exists(local): install_audio81(name,local)
  elif FileAccess.file_exists(AUDIO_DIR81+name): install_audio81(name,AUDIO_DIR81+name)
 update_music81(1.0)

func save_audio81():
 var cfg=ConfigFile.new()
 cfg.set_value("audio","music",music_gain81)
 cfg.set_value("audio","effects",fx_gain81)
 cfg.save("user://sol_audio_settings.cfg")

func load_clip81(data:PackedByteArray,ext:String)->AudioStream:
 if ext=="ogg": return AudioStreamOggVorbis.load_from_buffer(data)
 if ext=="wav": return AudioStreamWAV.load_from_buffer(data)
 if ext=="mp3":
  var clip=AudioStreamMP3.new()
  clip.data=data
  return clip
 return null

func install_audio81(name:String,path:String)->bool:
 if name.ends_with(".zip"):
  var reader=ZIPReader.new()
  if reader.open(path)!=OK: return false
  var files=reader.get_files()
  files.sort()
  var groups={}
  for f in files:
   var base=f.get_file().to_lower()
   var ext=base.get_extension()
   if ext not in ["ogg","wav"]: continue
   var keys=[]
   if name=="swing.zip": keys=["slash","dash"]
   elif name=="clash.zip": keys=["impact","heavy","shield"]
   elif base.begins_with("spell"): keys=["arcane","ultimate","fire"]
   elif base.begins_with("magic"): keys=["arcane","heal","ice"]
   elif base.begins_with("swing"): keys=["dash","slash"]
   elif base.begins_with("metal-small"): keys=["impact","minion"]
   elif base.begins_with("wood-small"): keys=["minion","tower"]
   if keys.is_empty(): continue
   var clip=load_clip81(reader.read_file(f),ext)
   if clip==null: continue
   for key in keys:
    if not groups.has(key): groups[key]=[]
    if groups[key].size()<5: groups[key].append(clip)
  reader.close()
  if groups.is_empty(): return false
  for key in groups:
   if name=="rpg.zip" and key in ["slash","dash"] and fx81[key].size()>3: continue
   fx81[key]=groups[key]
  return true
 var clip=load_clip81(FileAccess.get_file_as_bytes(path),name.get_extension())
 if clip==null or clip.get_length()<5.0: return false
 if clip is AudioStreamMP3 or clip is AudioStreamOggVorbis: clip.loop=true
 music_tracks81["menu" if name=="menu.mp3" else "battle"]=clip
 return true

func next_audio_asset81():
 if request81!=null or asset_next81>=AUDIO_PACKS81.size(): return
 if playing:
  # Never unpack large audio archives in the middle of a match.
  return
 var pack=AUDIO_PACKS81[asset_next81]
 asset_next81+=1
 var name:String=pack[0]
 var path=AUDIO_DIR81+name
 if FileAccess.file_exists("res://assets/audio81/"+name) or FileAccess.file_exists(path):
  call_deferred("next_audio_asset81")
  return
 request81=HTTPRequest.new()
 add_child(request81)
 request81.use_threads=true
 request81.timeout=40
 request81.body_size_limit=18000000
 request81.download_file=path+".part"
 request81.request_completed.connect(func(result,code,_headers,_body):
  var old_request=request81
  request81=null
  if is_instance_valid(old_request): old_request.queue_free()
  if result==HTTPRequest.RESULT_SUCCESS and code==200:
   if playing: audio_defer81.append([name,path])
   else: finish_asset81(name,path)
  else:
   DirAccess.remove_absolute(path+".part")
  if not playing: call_deferred("next_audio_asset81")
 )
 if request81.request(pack[1])!=OK:
  request81.queue_free()
  request81=null
  call_deferred("next_audio_asset81")

func finish_asset81(name:String,path:String):
 if install_audio81(name,path+".part"):
  DirAccess.rename_absolute(path+".part",path)
 else: DirAccess.remove_absolute(path+".part")

func fallback_fx81(key:String,variant:int)->AudioStreamWAV:
 # Layered filtered noise, resonant impacts and short transients, not the old beep.
 var rate=24000
 var duration=.26
 if key in ["arcane","fire","ice","heal","shield"]: duration=.46
 elif key=="ultimate": duration=.82
 elif key in ["heavy","tower"]: duration=.40
 elif key=="shot": duration=.19
 var length=ceili(rate*duration)
 var data=PackedByteArray()
 data.resize(length*2)
 var low=0.0
 var slower=0.0
 var seed_rng=RandomNumberGenerator.new()
 seed_rng.seed=1000+variant*97+key.hash()
 var ratio=1.0+variant*.035
 for i in range(length):
  var t=float(i)/rate
  var n=seed_rng.randf_range(-1,1)
  low=lerpf(low,n,.18)
  slower=lerpf(slower,low,.05)
  var high=n-low
  var attack=minf(t*350,1.0)
  var value=0.0
  match key:
   "slash","dash":
    var env=pow(sin(PI*clampf(t/duration,0,1)),1.8)
    value=(high*.26+low*.70)*env+sin(TAU*(760*t-980*t*t)*ratio)*exp(-t*15)*.07
   "shot":
    value=high*.38*exp(-t*90)+low*.45*exp(-t*22)+sin(TAU*(115*t-130*t*t))*exp(-t*34)*.50
   "heavy","tower","minion","impact":
    var base=90.0 if key in ["heavy","tower"] else 165.0
    value=sin(TAU*(base*t-50*t*t)*ratio)*exp(-t*24)*.48+low*exp(-t*22)*.45+high*exp(-t*46)*.20
    value+=sin(TAU*1100*t*ratio)*exp(-t*22)*.065
   "fire":
    value=low*.65*sin(PI*t/duration)+high*.13*exp(-t*6)+sin(TAU*(110*t+95*t*t))*exp(-t*9)*.22
   "ice","heal","shield":
    var f=440.0 if key=="heal" else 690.0
    value=(sin(TAU*f*t*ratio)+.55*sin(TAU*f*1.503*t)+.22*sin(TAU*f*2.4*t))*exp(-t*7)*.18+high*.12*exp(-t*19)
   _:
    var env=exp(-t*(4.2 if key=="ultimate" else 8.0))
    value=(sin(TAU*(190*t+380*t*t)*ratio)*.23+sin(TAU*(420*t+160*t*t))*.13+low*.50+slower*.24)*env
  value*=attack*minf((duration-t)*80,1.0)
  data.encode_s16(i*2,int(clampf(value,-.95,.95)*18000))
 var clip=AudioStreamWAV.new()
 clip.format=AudioStreamWAV.FORMAT_16_BITS
 clip.mix_rate=rate
 clip.data=data
 return clip

func update_music81(dt:float):
 if not is_instance_valid(music81): return
 var wanted="battle" if playing else "menu"
 var target_gain=music_gain81*(.45 if cue_active80!="" else 1.0)
 if ended and playing: target_gain*=.35
 if wanted!=music_key81:
  if music81.playing and music81.volume_db>-44:
   music81.volume_db=move_toward(music81.volume_db,-48,dt*32)
   return
  music81.stop()
  music_key81=wanted
  if music_tracks81.has(wanted):
   music81.stream=music_tracks81[wanted]
   music81.volume_db=-48
   music81.play()
 elif not music81.playing and music_tracks81.has(wanted):
  music81.stream=music_tracks81[wanted]
  music81.volume_db=-48
  music81.play()
 music81.volume_db=move_toward(music81.volume_db,linear_to_db(maxf(.0001,target_gain*.45)),dt*20)

func play_fx81(key:String,p:Vector3,importance:int):
 if not audio_ready81 or not playing or ended or fx_gain81<=0.001 or not fx81.has(key): return
 var distance=camera_focus.distance_to(p)
 if distance>23.0: return
 var now=Time.get_ticks_msec()*.001
 var gap=.10 if importance>=2 else .20
 if now-float(fx_last81.get(key,-100.0))<gap: return
 var player:AudioStreamPlayer
 for candidate in fx_pool81:
  if not candidate.playing:
   player=candidate
   break
 if player==null: return
 fx_last81[key]=now
 var bank:Array=fx81[key]
 if bank.is_empty(): return
 player.stream=bank[audio_random81.randi_range(0,bank.size()-1)]
 player.pitch_scale=audio_random81.randf_range(.91,1.09)
 var atten=clampf(1.0-distance/27.0,.10,1.0)
 var gain=(.34 if importance>=2 else .13)*fx_gain81*atten
 if cue_active80!="": gain*=.75
 player.volume_db=linear_to_db(maxf(.0001,gain))
 player.play()

func emit_fx81(key:String,p:Vector3,importance:int):
 play_fx81(key,p,importance)
 if online and hosting:
  if fx_batch81.size()<16: fx_batch81.append([key,p,importance])
  elif importance>=2:
   for i in range(fx_batch81.size()):
    if fx_batch81[i][2]<2:
     fx_batch81[i]=[key,p,importance]
     break

@rpc("authority","call_remote","unreliable")
func receive_fx81(batch:Array):
 if hosting or not playing: return
 for entry in batch:
  if entry.size()==3: play_fx81(entry[0],entry[1],entry[2])

func sound(k:String):
 if k in ["hit","cast"]: return
 super.sound(k)

func basic_attack(u:Dictionary,v:Dictionary):
 var p:Vector3=u.pos
 var key="minion"
 var level=1
 if u.kind=="tower": key="tower"
 elif u.kind=="hero":
  level=2
  key=["slash","shot","heavy","arcane","slash","arcane","heavy","heavy","slash","arcane","shot","arcane"][u.hero]
 super.basic_attack(u,v)
 emit_fx81(key,p,level)
 if u.kind=="hero" and u["range"]<=3.0: emit_fx81("impact",v.pos,1)

func damage(id:int,src:int,raw:float,dtype:String):
 var v=units.get(id,{})
 var a=units.get(src,{})
 var before=float(v.get("hp",0.0))+float(v.get("shield",0.0))
 super.damage(id,src,raw,dtype)
 if projectile_source and not v.is_empty() and not a.is_empty() and a.kind=="hero" and before>float(v.hp)+float(v.shield):
  emit_fx81("impact" if dtype=="physical" else "arcane",v.pos,1)

func cast(u:Dictionary,i:int,p:Vector3):
 if i<0 or i>=6: return
 var before=float(u.cd[i])
 super.cast(u,i,p)
 if u.cd[i]<=before: return
 var key="arcane"
 if i<4:
  var choices=[
   ["slash","shield","dash","ultimate"],
   ["shot","shield","dash","ultimate"],
   ["heavy","shield","dash","ultimate"],
   ["fire","ice","dash","ultimate"],
   ["slash","shield","dash","ultimate"],
   ["arcane","heal","shield","ultimate"],
   ["heavy","shield","dash","ultimate"],
   ["heavy","slash","shield","ultimate"],
   ["arcane","shield","dash","ultimate"],
   ["arcane","ice","arcane","ultimate"],
   ["shot","heavy","dash","ultimate"],
   ["arcane","heal","heavy","ultimate"]
  ]
  key=choices[u.hero][i]
 else: key=["dash","heal","fire","shield","heal","dash","arcane","ice","heal"][u.spells[i-4]]
 emit_fx81(key,u.pos,2)
 if i==3 and key=="ultimate" and u.hero in [0,2,6,7,10]: emit_fx81("heavy",u.pos,2)

func _process(dt):
 super._process(dt)
 if not audio_ready81: return
 update_music81(dt)
 if not playing:
  if not audio_defer81.is_empty():
   var pending_asset=audio_defer81.pop_front()
   finish_asset81(pending_asset[0],pending_asset[1])
  if request81==null and asset_next81<AUDIO_PACKS81.size() and DisplayServer.get_name()!="headless":
   next_audio_asset81()
 fx_batch_timer81-=dt
 if fx_batch_timer81<=0:
  fx_batch_timer81=.10
  if online and hosting and not fx_batch81.is_empty(): receive_fx81.rpc(fx_batch81)
  fx_batch81.clear()

func clear_match():
 fx_batch81.clear()
 fx_last81.clear()
 for player in fx_pool81: player.stop()
 super.clear_match()

# Explicit objective tiers: two equal-tier nexus turrets never protect each other.
func tier81(v:Dictionary)->int:
 if v.kind=="core": return 4
 if v.get("fountain",false): return 5
 if v.get("inhibitor",false): return 2
 if v.get("twin81",false) or absf(v.pos.x)>55.0: return 3
 return 0 if absf(v.pos.x)<30.0 else 1

func begin_match(c:Dictionary):
 super.begin_match(c)
 for t in [0,1]:
  var sign_x=-1.0 if t==0 else 1.0
  var core={}
  var twins=[]
  for v in units.values():
   if v.team!=t: continue
   if v.kind=="core": core=v
   elif v.kind=="tower" and not v.get("fountain",false) and not v.get("inhibitor",false) and absf(v.pos.x)>55.0: twins.append(v)
  twins.sort_custom(func(a,b): return a.pos.z<b.pos.z)
  if not core.is_empty():
   for i in range(twins.size()):
    var v=twins[i]
    v.twin81=true
    v.pos=Vector3(core.pos.x-sign_x*4.0,0,-3.65 if i==0 else 3.65)
    v.dest=v.pos
    v["range"]=7.2
 rebuild_cells78()

func protected_structure(v:Dictionary)->bool:
 if v.kind!="tower": return false
 var tier=tier81(v)
 if tier==5: return true
 var twin_fallen=false
 if tier==3:
  for a in units.values():
   if a.team==v.team and a.kind=="tower" and tier81(a)==3 and a.dead: twin_fallen=true
 for a in units.values():
  if a.team!=v.team or a.kind!="tower" or a.dead or a.id==v.id: continue
  var other=tier81(a)
  if other<tier and not (tier==3 and other==2 and twin_fallen): return true
 return false

func protected_core(t:int)->bool:
 for v in units.values():
  if v.team==t and v.kind=="tower" and not v.dead and tier81(v)!=5: return true
 return false

func objective81(u:Dictionary,hero:bool)->Dictionary:
 var best={}
 var best_score=INF
 for v in structures78:
  if v.team==u.team or v.dead or protected_structure(v): continue
  if v.kind=="core" and protected_core(v.team): continue
  if v.kind not in ["tower","core"]: continue
  var d=u.pos.distance_to(v.pos)
  var score=d
  if hero:
   var approach=v.pos+(u.pos-v.pos).normalized()*maxf(0.5,attack_distance(u,v)-.15)
   if not unsafe_tower(u,approach).is_empty(): continue
  if v.id==u.target: score-=.7
  if score<best_score: best_score=score; best=v
 return best

func minion_ai(u:Dictionary):
 super.minion_ai(u)
 if pending.has(u.id): return
 if u.target!=0 and units.has(u.target) and not units[u.target].dead: return
 var obj=objective81(u,false)
 if not obj.is_empty():
  # Advance through the lane until the objective is near enough to engage.
  if u.pos.distance_to(obj.pos)<=12.0 or u.pos.x*(1.0 if u.team==0 else -1.0)>52.0:
   u.target=obj.id
   u.dest=obj.pos
  else:
   u.target=0
   u.dest=Vector3(obj.pos.x,0,0)

func hero_ai(u:Dictionary):
 super.hero_ai(u)
 if match_time<15.0 or u.get("portal70",false) or u.get("portal_until",0.0)>match_time or pending.has(u.id) or pending_casts.has(u.id) or u.has("cast75"): return
 var side=1.0 if u.team==0 else -1.0
 if u.pos.x*side<46.0 or u.hp/u.maxhp<.25 or not unsafe_tower(u,u.pos).is_empty(): return
 if u.target!=0 and units.has(u.target) and not units[u.target].dead and units[u.target].kind not in ["tower","core"]: return
 for v in neighbors78(u.pos,8.0):
  if v.team!=u.team and v.kind=="hero" and not v.dead and visible_to(v,u.team) and u.pos.distance_to(v.pos)<6.0: return
 var obj=objective81(u,true)
 if obj.is_empty(): return
 u.target=obj.id
 u.dest=obj.pos
 u.attack_move=false
