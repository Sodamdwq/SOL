extends "res://scripts/shop_v73.gd"

# v0.8.4: original fantasy sound banks for combat; licensed music unchanged.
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
 for i in range(14):
  var player=AudioStreamPlayer.new()
  add_child(player)
  fx_pool81.append(player)
 for key in ["slash","heavy","shot","arcane","ice","fire","shield","heal","dash","ultimate","ult_physical","ult_magic","tower","minion","impact","crit","akane_q817","akane_w817","akane_e817","akane_r817","akane_parry817","akane_q2_820","akane_perfect820","akane_ready820","akane_charge820"]:
  var variants=[]
  for i in range(3): variants.append(fallback_fx81(key,i))
  fx81[key]=variants
 var bank916=JSON.parse_string(FileAccess.get_file_as_string("res://assets/kane916.json"))
 if bank916 is Dictionary:
  for key in bank916:
   var clip=AudioStreamWAV.new()
   clip.format=AudioStreamWAV.FORMAT_16_BITS
   clip.mix_rate=24000
   clip.data=Marshalls.base64_to_raw(bank916[key])
   fx81[key]=[clip]
 DirAccess.make_dir_recursive_absolute(AUDIO_DIR81)
 var config_audio=ConfigFile.new()
 if config_audio.load("user://sol_audio_settings.cfg")==OK:
  music_gain81=clampf(float(config_audio.get_value("audio","music",.42)),0,1)
  fx_gain81=clampf(float(config_audio.get_value("audio","effects",.7)),0,1)
 preload("res://scripts/knight_audio925.gd").install(fx81)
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
  # Do not replace the new combat banks with cached metallic recordings.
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
 if name.ends_with(".zip"):
  call_deferred("next_audio_asset81")
  return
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
 if key.begins_with("akane_"): return akane_audio817(key,variant)
 # Original layered fantasy Foley: soft noise transients, low body,
 # moving formants and dark short reflections. No metallic sample reuse.
 var rate=32000
 var duration=.34
 match key:
  "slash","shot","minion","impact": duration=.25
  "dash": duration=.38
  "heavy","tower","crit": duration=.48
  "arcane","fire","ice","shield","heal": duration=.62
  "ultimate","ult_physical","ult_magic": duration=1.02
 var length=ceili(rate*duration)
 var data=PackedByteArray()
 data.resize(length*2)
 var body=0.0
 var air=0.0
 var sub=0.0
 var smooth=0.0
 var history=PackedFloat32Array()
 history.resize(length)
 var seed_rng=RandomNumberGenerator.new()
 seed_rng.seed=81423+variant*171+key.hash()
 var pitch=0.95+variant*.05
 for i in range(length):
  var t=float(i)/rate
  var x=t/duration
  var n=seed_rng.randf_range(-1.0,1.0)
  body=lerpf(body,n,.085)
  air=lerpf(air,n,.28)
  sub=lerpf(sub,body,.024)
  var grit=air-body
  var sweep=pow(maxf(0.0,sin(PI*x)),1.6)
  var value=0.0
  match key:
   "slash","dash":
    var shape=pow(maxf(0.0,sin(PI*clampf(x*1.25,0,1))),2.0)
    value=(body*1.65+grit*.65)*shape+sin(TAU*(180.0*t-85.0*t*t)*pitch)*.18*shape
    if key=="slash": value+=sin(TAU*92.0*t*pitch)*.18*exp(-maxf(0.0,t-.065)*23.0)*clampf((t-.045)*85.0,0,1)
   "shot":
    value=(body*1.2+grit*.65)*exp(-t*27.0)+sin(TAU*(160.0*t-180.0*t*t)*pitch)*.32*exp(-t*26.0)
   "heavy","tower","impact","minion","crit","ult_physical":
    var f=100.0
    if key=="minion": f=138.0
    elif key=="tower" or key=="ult_physical": f=67.0
    elif key=="crit": f=86.0
    var decay=20.0 if key in ["minion","impact"] else 10.0
    value=sin(TAU*(f*t-24.0*t*t)*pitch)*.50*exp(-t*decay)
    value+=body*1.45*exp(-t*18.0)+grit*.50*exp(-t*42.0)
    value+=sin(TAU*(f*2.1*t-40.0*t*t)*pitch)*.16*exp(-t*23.0)
    if key=="crit" or key=="ult_physical":
     var d=maxf(0.0,t-.075)
     value+=(sub*1.9+sin(TAU*72.0*d)*.24)*exp(-d*7.0)*clampf((t-.075)*45.0,0,1)
   "fire":
    value=(body*1.65+grit*.36)*sweep+sin(TAU*(95.0*t+52.0*t*t)*pitch)*.28*exp(-t*6.0)
    value+=sub*1.4*exp(-t*4.0)
   "ice":
    var env=sin(PI*x)*exp(-t*2.0)
    value=(body*.80+grit*.38)*env
    value+=(sin(TAU*(210.0*t-60.0*t*t)*pitch)*.23+sin(TAU*315.0*t*pitch)*.13+sin(TAU*420.0*t*pitch)*.065)*env
   "shield":
    var env=clampf(t*35.0,0,1)*exp(-t*5.0)
    value=(sin(TAU*126.0*t*pitch)*.30+sin(TAU*189.0*t*pitch)*.18+sin(TAU*252.0*t*pitch)*.10+body*.55)*env
   "heal":
    var env=clampf(t*14.0,0,1)*exp(-t*3.7)
    value=(sin(TAU*(174.0*t+18.0*t*t)*pitch)*.21+sin(TAU*261.0*t*pitch)*.14+sin(TAU*348.0*t*pitch)*.075+body*.38)*env
   "ultimate","ult_magic":
    var env=clampf(t*10.0,0,1)*exp(-t*3.5)
    value=(sin(TAU*(100.0*t+42.0*t*t)*pitch)*.32+sin(TAU*(190.0*t+48.0*t*t)*pitch)*.20+body*1.15+sub*.85)*env
    var d=maxf(0.0,t-.19)
    value+=(sin(TAU*(74.0*d-14.0*d*d))*.32+body*.8)*exp(-d*6.0)*clampf((t-.19)*40.0,0,1)
   _:
    var env=clampf(t*24.0,0,1)*exp(-t*5.0)
    value=(sin(TAU*(135.0*t+90.0*t*t)*pitch)*.32+sin(TAU*(205.0*t+35.0*t*t)*pitch)*.17+body*.9+sub*.5)*env
  # Smooth the very top end, then add dark, short reflection taps.
  smooth=lerpf(smooth,value,.30)
  var dry=smooth*minf(t*260.0,1.0)*minf((duration-t)*35.0,1.0)
  history[i]=dry
  var wet=dry
  if i>=1184: wet+=history[i-1184]*.14
  if i>=2336: wet+=history[i-2336]*.09
  if i>=3616: wet+=history[i-3616]*.045
  wet*=minf((duration-t)*28.0,1.0)
  data.encode_s16(i*2,roundi(clampf(tanh(wet*1.15),-.91,.91)*27000.0))
 var clip=AudioStreamWAV.new()
 clip.format=AudioStreamWAV.FORMAT_16_BITS
 clip.mix_rate=rate
 clip.data=data
 return clip

# Dedicated original Akane sound bank. The bright metal resonance is exclusive to successful parries.
func akane_audio817(key:String,variant:int)->AudioStreamWAV:
 var rate=32000
 var duration=.35
 if key=="akane_w817": duration=.26
 elif key=="akane_parry817": duration=.43
 elif key=="akane_r817": duration=.76
 elif key=="akane_perfect820": duration=.50
 elif key=="akane_charge820": duration=.30
 elif key=="akane_ready820": duration=.29
 var n=ceili(rate*duration)
 var data=PackedByteArray()
 data.resize(n*2)
 var random=RandomNumberGenerator.new()
 random.seed=817000+variant*311+key.hash()
 var pitch=.96+variant*.04
 var low=0.0
 var mid=0.0
 var smooth=0.0
 for i in range(n):
  var t=float(i)/rate
  var x=t/duration
  var noise=random.randf_range(-1.0,1.0)
  low=lerpf(low,noise,.075)
  mid=lerpf(mid,noise,.30)
  var air=mid-low
  var sweep=pow(maxf(.0,sin(PI*x)),1.65)
  var v=0.0
  match key:
   "akane_parry817":
    # Clear, short "ting": a struck blade's inharmonic modes and a softened initial transient.
    v=(sin(TAU*1230.0*pitch*t)*.55*exp(-t*11.0)+sin(TAU*2017.0*pitch*t)*.18*exp(-t*18.0)+sin(TAU*3080.0*pitch*t)*.075*exp(-t*30.0))
    v+=air*.30*exp(-t*115.0)+low*.45*exp(-t*36.0)
   "akane_perfect820":
    v=(sin(TAU*1470.0*pitch*t)*.48*exp(-t*8.0)+sin(TAU*2205.0*pitch*t)*.19*exp(-t*16.0)+sin(TAU*3100.0*pitch*t)*.08*exp(-t*24.0))+air*.32*exp(-t*95.0)+low*.48*exp(-t*20.0)
   "akane_ready820":
    v=(sin(TAU*540.0*t)+.45*sin(TAU*810.0*t))*.35*sweep+air*.16*sweep
   "akane_charge820":
    v=(low*.65+sin(TAU*(95.0*t+210.0*t*t))*.42)*x
   "akane_q2_820":
    v=(low*2.0+air*1.15)*sweep+sin(TAU*(265.0*t-190.0*t*t)*pitch)*.32*sweep
   "akane_w817":
    v=(low*1.5+air*.65)*sweep+sin(TAU*(240.0*t+200.0*t*t)*pitch)*.22*sweep
    v+=sin(TAU*410.0*pitch*t)*.10*exp(-t*12.0)
   "akane_q817":
    v=(low*1.75+air*.90)*sweep+sin(TAU*(210.0*t-145.0*t*t)*pitch)*.24*sweep
    v+=low*.9*exp(-maxf(.0,t-.065)*27.0)*clampf((t-.065)*45.0,.0,1.0)
   "akane_e817":
    v=(low*1.8+air*.72)*sweep+sin(TAU*(330.0*t-260.0*t*t)*pitch)*.20*sweep
    v+=sin(TAU*97.0*pitch*t)*.32*exp(-maxf(.0,t-.10)*18.0)*clampf((t-.10)*40.0,.0,1.0)
   "akane_r817":
    var second=maxf(.0,t-.15)
    v=(low*1.7+air*.7)*sweep+sin(TAU*(92.0*t+45.0*t*t)*pitch)*.32*sweep
    v+=(low*.95+sin(TAU*68.0*second)*.36)*exp(-second*6.0)*clampf((t-.15)*55.0,.0,1.0)
  smooth=lerpf(smooth,v,.65 if key=="akane_parry817" else .34)
  var envelope=minf(1.0,t*900.0)*minf(1.0,(duration-t)*40.0)
  data.encode_s16(i*2,roundi(tanh(smooth*1.35)*27000.0*envelope))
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
 var gap=.13 if importance>=2 else .28
 if not key.begins_with("k916_") and now-float(fx_last81.get(key,-100.0))<gap: return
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
 player.pitch_scale=audio_random81.randf_range(.96,1.04)
 var atten=clampf(1.0-distance/27.0,.10,1.0)
 var gain=(.27 if importance>=2 else .075)*fx_gain81*atten
 if key in ["ultimate","ult_physical","ult_magic","crit","akane_r817"]: gain*=1.20
 if key in ["akane_parry817","akane_perfect820"]: gain*=1.28
 if key.begins_with("knight_"): gain*=1.16
 if key in ["k916_r","k916_last"]: gain*=1.12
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
 if k=="buy" and is_instance_valid(audio):
  if fx_gain81<=.001: return
  audio.volume_db=linear_to_db(maxf(.0001,fx_gain81*.65))
 super.sound(k)

func basic_attack(u:Dictionary,v:Dictionary):
 var p:Vector3=u.pos
 var key="minion"
 var level=1
 if u.kind=="tower": key="tower"
 elif u.kind=="hero":
  level=2
  key=["slash","shot","heavy","arcane","slash","arcane","heavy","heavy","slash","arcane","shot","arcane"][u.hero]
  if u.hero==1: key="k916_fan" if u.get("fan_end",0.)>match_time else "k916_basic"
 super.basic_attack(u,v)
 if u.kind=="hero" and u.hero in [0,2]: return
 emit_fx81(key,p,level)
 if u.kind=="hero" and u.get("last_crit84",false): emit_fx81("crit",v.pos,2)
 elif u.kind=="hero" and u["range"]<=3.0: emit_fx81("impact",v.pos,1)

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
 if u.cd[i]<=before or (u.hero==2 and i<4): return
 var key="arcane"
 if i<4:
  var choices=[
   ["slash","shield","dash","ultimate"],
   ["k916_q","k916_cock","k916_roll","k916_holster"],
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
 if i==3 and key=="ultimate":
  key="ult_physical" if u.hero in [0,1,2,4,6,7,10] else "ult_magic"
 emit_fx81(key,u.pos,2)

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
