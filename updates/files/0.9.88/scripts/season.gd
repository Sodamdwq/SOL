extends "res://scripts/polish.gd"

const VERSION="0.9.88"
const ZOOM_MIN=14.5
const ZOOM_MAX=20.0
const TOWER_RANGE=12.6
const RECIPE_BRANCH=[[0,1,0,1,2,3,2,3,4,5],[0,1,0,1,2,3,2,3,4,5],[0,1,0,1,2,3,2,3,4,5],[0,1,0,1,2,3,2,3,4,5],[0,1,0,1,2,3,2,3,4,5],[0,1,0,1,2,3,2,3,4,5]]
const SPELL_SYMBOLS=["↯","✚","♨","⬡","✧","➤","↓","◎","↶","◈"]
const SKILL_SYMBOLS=["◒","➤","⬟","✦","◈","✚","◉","✶","◇","☾","⌖","⚙"]
var art:Texture2D
var atlas_tiles={}
var skill_art={}
var selection_buttons=[]
var pick_portrait:TextureRect
var pick_d_icon:TextureRect
var pick_f_icon:TextureRect
var feed:VBoxContainer
var feed_panel:PanelContainer
var announce:Label
var announce_time=0.0
var result_panel:PanelContainer
var result_rows:VBoxContainer
var result_shown=false
var kill_cursor=0
var event_cursor=0
var tower_threat=false
var target_mark:Node3D
var ruins={}
var portals=[]
var mouse_hold=false
var hold_timer=0.0
var hold_point=Vector3(999,0,999)
var was_dead=false
var event_count=0
var roster_refresh=0.0
var final_metric=0
var result_banner:Label
var result_delay=0.0
var brush_alpha={}
var announce_audio:AudioStreamPlayer
var pick_locked=false
var locked_draft:Dictionary={}
var pick_warning_until=0.0
var focus_restore=false
var hud_passive:ProgressBar
var hud_passive_text:Label
var hud_xp:ProgressBar
var hud_hp_text:Label
var hud_shield960:ColorRect
const SHIELD960=Color("b8bec6")

func health_segments960(u:Dictionary)->Vector2:
	var hp=clampf(u.hp,0.,u.maxhp)
	var shield=maxf(0.,u.shield) if not u.dead else 0.
	var total=maxf(maxf(1.,u.maxhp),hp+shield)
	var end=minf(1.,(hp+shield)/total)
	# Keep a narrow strip visible even when only a sliver of shield remains.
	var width=minf(end,maxf(.012,shield/total)) if shield>0. else 0.
	return Vector2(end-width,width)

var hud_mp_text:Label
var rank_buttons:Array[Button]=[]
var rank_info:Label

func _ready():
	var img=Image.new()
	if ResourceLoader.exists("res://assets/atlas.jpg"):
		var imported=load("res://assets/atlas.jpg") as Texture2D
		if imported!=null: img=imported.get_image()
	elif FileAccess.file_exists("res://assets/atlas.b64"):
		img.load_jpg_from_buffer(Marshalls.base64_to_raw(FileAccess.get_file_as_string("res://assets/atlas.b64").strip_edges()))
	if not img.is_empty(): art=ImageTexture.create_from_image(img)
	camera_size=18.0
	super._ready()
	if DisplayServer.get_name()!="headless":
		get_window().content_scale_size=Vector2i(1280,720)
		get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
		get_window().content_scale_factor=1.0
		get_window().mode=Window.MODE_FULLSCREEN
	set_quality(2)
	var opts=[]
	for ch in pause_panel.get_child(0).get_children():
		if ch is CheckButton: ch.set_pressed_no_signal(true)
		if ch is HBoxContainer:
			for child in ch.get_children():
				if child is OptionButton: opts.append(child)
	if opts.size()>=2: opts[0].select(2); opts[1].select(2)

func atlas(i:int)->Texture2D:
	if art==null: return glyph(str(i+1),Color("b8d8ef"))
	if not atlas_tiles.has(i):
		var t=AtlasTexture.new(); t.atlas=art
		var w=art.get_width()/6.0; var h=art.get_height()/4.0
		t.region=Rect2(Vector2((i%6)*w+1,floori(i/6.0)*h+1),Vector2(w-2,h-2)); t.filter_clip=true
		atlas_tiles[i]=t
	return atlas_tiles[i]

func portrait(parent:Node,index:int,w:float)->TextureRect:
	var t=TextureRect.new(); t.texture=atlas(index); t.custom_minimum_size=Vector2(w,w); t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.mouse_filter=Control.MOUSE_FILTER_IGNORE; parent.add_child(t); return t

func gear_icon(slot:int,index:int)->Texture2D:
	if index<0: return glyph("–",Color("647585"))
	var key="gear:"+str(slot)+":"+str(index)
	if not skill_art.has(key):
		var tile=atlas(12+slot*2+index%2); var img=tile.get_image()
		if img==null or img.is_empty(): return tile
		img.convert(Image.FORMAT_RGBA8)
		var col=Color("b3b8c0") if index<2 else (Color("7fc7f2") if index<4 else (Color("c596ff") if index<8 else Color("f7cc75")))
		var size=img.get_size(); var edge=maxi(2,int(size.x/24.0))
		for y in range(size.y):
			for x in range(size.x):
				if x<edge or y<edge or x>=size.x-edge or y>=size.y-edge: img.set_pixel(x,y,col)
		for j in range(floori(index/2.0)+1):
			for y in range(size.y-2*edge-4,size.y-edge):
				for x in range(edge+j*(edge+3),edge+j*(edge+3)+edge):
					if x<size.x: img.set_pixel(x,y,col)
		skill_art[key]=ImageTexture.create_from_image(img)
	return skill_art[key]

func ability_icon(hero:int,i:int)->Texture2D:
	var id=str(hero)+":"+str(i)
	if skill_art.has(id): return skill_art[id]
	var color=D.HEROES[hero].color if i<4 else Color("e6bc78")
	var mark=SKILL_SYMBOLS[hero] if i<4 else SPELL_SYMBOLS[i-4]
	var kind=AIM_KIND[hero][i] if i<4 else "target"
	var shape="<path d='M12 48 L48 12 43 37 20 51Z' fill='%s'/>" % color.to_html(false)
	if kind=="self": shape="<circle cx='32' cy='32' r='18' fill='none' stroke='#%s' stroke-width='6'/>" % color.to_html(false)
	elif kind=="area": shape="<path d='M32 5 L56 32 32 59 8 32Z' fill='none' stroke='#%s' stroke-width='5'/>" % color.to_html(false)
	elif kind=="cone": shape="<path d='M9 15 Q32 0 55 15 L32 57Z' fill='#%s' opacity='.75'/>" % color.to_html(false)
	else: shape=shape.replace("fill='","fill='#")
	var svg="<svg xmlns='http://www.w3.org/2000/svg' width='64' height='64'><rect width='64' height='64' rx='6' fill='#0d1828'/><rect x='2' y='2' width='60' height='60' rx='5' fill='none' stroke='#%s' stroke-width='2'/>%s<circle cx='32' cy='32' r='8' fill='#f4e5b7'/><path d='M10 52 L54 52' stroke='#%s' stroke-width='2'/></svg>" % [color.to_html(false),shape,color.to_html(false)]
	var img=Image.new(); img.load_svg_from_string(svg); var tex=ImageTexture.create_from_image(img); skill_art[id]=tex; return tex

func spell_icon(i:int)->Texture2D:
	var id="spell:"+str(i)
	if not skill_art.has(id):
		var colors=[Color("f5db71"),Color("74e8a4"),Color("f47745"),Color("dcb966"),Color("a9e5f4"),Color("7a9fff"),Color("c0a0dc"),Color("d9e6fa"),Color("86dfdb"),Color("aabcc9")]
		var shapes=["M38 4 L15 34 H30 L25 60 51 27 H35Z","M26 10 H38 V26 H54 V38 H38 V54 H26 V38 H10 V26 H26Z","M32 6 Q60 40 43 53 Q32 63 19 53 Q6 40 32 6Z","M32 7 L53 15 V35 Q51 49 32 58 Q13 49 11 35 V15Z","M32 5 L38 26 59 32 38 38 32 59 26 38 5 32 26 26Z","M8 17 L36 32 8 47 H27 L55 32 27 17Z","M12 10 H52 L32 54Z","M32 8 A24 24 0 1 0 32 56 A24 24 0 1 0 32 8Z","M12 33 A20 20 0 1 1 32 53 L32 42 48 58 32 64 32 55","M32 4 L60 32 32 60 4 32Z"]
		var c=colors[i].to_html(false)
		var svg="<svg xmlns='http://www.w3.org/2000/svg' width='64' height='64'><rect width='64' height='64' rx='6' fill='#142238'/><path d='%s' fill='#%s' stroke='#fff1cc' stroke-width='2'/></svg>" % [shapes[i],c]
		var img=Image.new(); img.load_svg_from_string(svg); skill_art[id]=ImageTexture.create_from_image(img)
	return skill_art[id]

func decorate_button(b:Button,tex:Texture2D,w:int=38):
	b.icon=tex; b.expand_icon=true; b.add_theme_constant_override("icon_max_width",w)

func build_world():
	super.build_world()
	# Replace brush meshes with a dense, exact rectangular footprint. No leaf extends outside its reveal region.
	for n in brush_models: n.queue_free()
	brush_models.clear()
	var r=RandomNumberGenerator.new(); r.seed=602
	for rect in brush_regions:
		var n=Node3D.new(); world.add_child(n); n.position=Vector3(rect.get_center().x,0,rect.get_center().y); brush_models.append(n)
		V.box(n,Vector3(0,0.065,0),Vector3(rect.size.x,0.035,rect.size.y),Color("35564f"))
		for j in range(72):
			var x=r.randf_range(-rect.size.x/2+0.13,rect.size.x/2-0.13); var z=r.randf_range(-rect.size.y/2+0.13,rect.size.y/2-0.13); var h=r.randf_range(0.5,1.28)
			V.cylinder(n,Vector3(x,h/2,z),0.015,0.11,h,Color("294d4b").lerp(Color("92b9a3"),r.randf()),0,5)
		for side in [-1,1]: V.box(n,Vector3(0,0.09,side*(rect.size.y/2-0.04)),Vector3(rect.size.x,0.035,0.055),Color("789e91"))
	# Remove old grass patches whose visual positions differ from the actual brush regions.
	for n in arena.get_children():
		if not n is MeshInstance3D: continue
		var p=n.position*arena.scale
		if p.y>0 and absf(p.z)>7.8 and absf(p.z)<10.2 and (absf(absf(p.x)-9.45)<3.5 or absf(absf(p.x)-51.3)<3.5):
			if n.material_override is StandardMaterial3D:
				var c=n.material_override.albedo_color
				if c.g>c.r*1.08 and c.g>c.b*0.92: n.queue_free()
	# Low-profile floor inlay and ice detail outside the playable path.
	for s in [-1,1]:
		for j in range(22):
			var x=-72+j*6.85
			if absf(x)>54.: continue
			V.cylinder(world,Vector3(x,-0.3,s*11.8),0.08,0.8,1.5+r.randf(),Color("739dbd"),0.14,5)
		var p=Node3D.new(); world.add_child(p); p.position=Vector3(s*76,0,0); portals.append(p)
		V.cylinder(p,Vector3(0,0.045,0),1.5,1.65,0.10,Color("243f60"),0,24)
		V.ring(p,Vector3(0,0.12,0),1.42,team_color(0 if s<0 else 1),0.10)
		V.ring(p,Vector3(0,0.15,0),1.07,Color("b6e5f5"),0.035)
		var l=Label3D.new(); p.add_child(l); l.position=Vector3(0,1.2,0); l.text="전송 장치"; l.font=korean_font; l.font_size=34; l.pixel_size=0.009; l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	for child in get_children():
		if child is WorldEnvironment: child.environment.ambient_light_energy=0.55; child.environment.background_color=Color("213449")
		if child is DirectionalLight3D: child.light_energy=0.95; child.light_color=Color("e7efff")
	target_mark=Node3D.new(); world.add_child(target_mark); V.ring(target_mark,Vector3(0,0.19,0),1.0,Color("ff5263"),0.045); overlay_material(target_mark); target_mark.hide()
	announce_audio=AudioStreamPlayer.new(); add_child(announce_audio); announce_audio.volume_db=-8
	for name in ["alert","kill1","kill2","kill3","kill4","kill5","shutdown","victory","defeat"]: audio_streams[name]=cue(name)

func cue(k:String)->AudioStreamWAV:
	var voice_path="res://assets/voice/"+k+".wav"
	if ResourceLoader.exists(voice_path):
		var voice=load(voice_path) as AudioStreamWAV
		if voice!=null: return voice
	var a=AudioStreamWAV.new(); a.format=AudioStreamWAV.FORMAT_16_BITS; a.mix_rate=22050
	var seq=[440.0,554.0,660.0]; var dur=0.17
	if k=="alert": seq=[880.0,660.0,880.0]; dur=0.10
	elif k=="defeat": seq=[440.0,330.0,220.0]; dur=0.24
	elif k=="victory": seq=[392.0,494.0,587.0,784.0]; dur=0.24
	elif k=="shutdown": seq=[370.0,554.0,740.0]; dur=0.19
	elif k.begins_with("kill"): seq=[]; var count=int(k.substr(4)); for j in range(count+1): seq.append(390.0*pow(1.18,j))
	var count=ceili(dur*22050); var data=PackedByteArray(); data.resize(count*seq.size()*2)
	for j in range(seq.size()):
		for i in range(count):
			var t=i/22050.0; var f=seq[j]; var e=minf(1,t*90)*exp(-t*9)
			data.encode_s16((j*count+i)*2,int((sin(TAU*f*t)+0.26*sin(TAU*f*2*t))*e*7500))
	a.data=data; return a

func play_cue(k:String):
	if audio_streams.has(k): announce_audio.stream=audio_streams[k]; announce_audio.play()

func update_camera(dt:float):
	camera_size=clampf(camera_size,ZOOM_MIN,ZOOM_MAX)
	var old=camera_lock
	if playing and units.has(local_id):
		var dead=units[local_id].dead
		if dead and not was_dead: focus_restore=camera_lock; camera_lock=false
		elif not dead and was_dead: camera_lock=focus_restore
		was_dead=dead
		if Input.is_physical_key_pressed(keys[15]) and not dead: camera_lock=true
		old=camera_lock
		if dead: camera_lock=false
	super.update_camera(dt)
	camera_lock=old

func spawn_hero(t:int,slot:int,hero_index:int,owner:int,d:int,f:int)->Dictionary:
	# Only allies share a champion pool. Humans spawn before bots.
	var taken=[]
	for v in units.values():
		if v.kind=="hero" and v.team==t: taken.append(v.hero)
	if hero_index in taken:
		var pool=[]
		for i in range(D.HEROES.size()):
			if not i in taken: pool.append(i)
		if not pool.is_empty(): hero_index=pool[rng.randi_range(0,pool.size()-1)]
	if d==f: f=(f+1)%D.SPELLS.size()
	var u=super.spawn_hero(t,slot,hero_index,owner,d,f)
	u.ranks=[0,0,0,0];
	if owner==0: spend_bot_points(u)
	u.damage_done=0.0; u.damage_taken=0.0; u.structure_damage=0.0; u.healing_done=0.0; u.streak=0; u.multi=0; u.multi_time=-100.0; u.bounty=0; u.event_serial=0; u.event_text=""; u.event_target=-1; u.event_type=""; u.hero_aggro_until=0.0; u.aggro_towers=[]; u.portal_until=0.0
	return u

func spawn_structure(t:int,kind:String,p:Vector3,hp:float):
	# Keep lane towers, inhibitor, twin turrets and core separated.
	var signx=-1.0 if t==0 else 1.0
	if kind=="tower":
		if absf(p.x)>41: p.x=signx*43.8; p.z=signf(p.z)*3.6
		elif absf(p.x)>36: p.x=signx*37.2
		elif absf(p.x)>30: p.x=signx*30.0
	elif kind=="core": p.x=signx*50.5
	super.spawn_structure(t,kind,p,hp)
	var u=units[next_id-1]
	if kind=="tower": u["range"]=TOWER_RANGE; u.ad=120

func begin_match(c:Dictionary):
	super.begin_match(c)
	# The four relics are reset by combat.clear_match. Keep waves aligned with the lane.
	for v in units.values():
		if v.kind=="hero": v.portal_until=0.0

func respawn(u:Dictionary):
	super.respawn(u); u.portal_until=0.0
	if u.owner==0: bot_shop(u)

func portal_destination(t:int)->Vector3:
	var best:Dictionary={}
	for v in units.values():
		if v.team!=t or v.dead or v.kind!="tower" or v.get("inhibitor",false): continue
		if best.is_empty() or absf(v.pos.x)<absf(best.pos.x): best=v
	if best.is_empty(): return Vector3(-67.0 if t==0 else 67.0,0,0)
	return clamp_pos(best.pos+Vector3(-2.5 if t==0 else 2.5,0,0))

func apply_action(u:Dictionary,kind:String,value):
	if kind=="rank":
		if value is int: rank_up(u,value)
		return
	if kind=="move" and value is Vector3 and not u.dead:
		var p=portals[u.team].position
		if value.distance_to(p)<1.7 and in_base(u) and u.pos.distance_to(p)<5.0 and u.get("portal_until",0.0)<=match_time:
			u.portal_until=match_time+2.0; u.dest=u.pos; u.target=0; cancel_attack(u); return
	if kind in ["move","attackmove","stop","cast"]: u.portal_until=0.0
	super.apply_action(u,kind,value)

func simulate(dt:float):
	for u in units.values():
		if u.kind!="hero": continue
		if u.owner==0: spend_bot_points(u)
		if u.dead and match_time>=60: u.gold+=6.0*dt
		elif u.get("portal_until",0.0)>0 and match_time>=u.portal_until:
			u.portal_until=0.0; var p=portal_destination(u.team); u.pos=p; u.dest=p; u.target=0; effect(p,1.5,team_color(u.team),0.65)
	super.simulate(dt)

func parent_item(index:int)->int:
	if index<2: return -1
	return RECIPE_BRANCH[0][index] if index<10 else -1

func price_for(u:Dictionary,slot:int,j:int)->float:
	var old=u.items[slot]
	if j<0: return 0.0
	if old==j: return 0.0
	var req=parent_item(j)
	if req>=0 and old!=req: return -1.0
	return float(D.ITEMS[slot][j][1])-(float(D.ITEMS[slot][old][1]) if req>=0 else (floorf(D.ITEMS[slot][old][1]*0.7) if old>=0 else 0.0))

func buy(u:Dictionary,slot:int,index:int):
	if slot<0 or slot>5 or index<-1 or index>=D.ITEMS[slot].size() or (not u.dead and not in_base(u)): return
	if index==-1: super.buy(u,slot,index); return
	if index==u.items[slot]: return
	var cost=price_for(u,slot,index)
	if cost<0 or u.gold<cost: return
	u.gold-=cost; u.items[slot]=index; recalc(u)
	if u.id==local_id: sound("buy")

func recommend(hero:int,slot:int,old:int)->int:
	var goal=super.recommend(hero,slot,old)
	if old in [4,5]: return old+4
	if old>=6: return old
	if old>=0 and goal>=2 and parent_item(goal)!=old:
		if old<2: return old+2
		return old+2 if old+2<D.ITEMS[slot].size() else old
	return goal

func item_text(slot:int,j:int)->String:
	var s=super.item_text(slot,j); var req=parent_item(j)
	if req>=0: s+="\n필수 하위 장비: "+D.ITEMS[slot][req][0]+" · 조합비 %d G" % (D.ITEMS[slot][j][1]-D.ITEMS[slot][req][1])
	return s

func bot_shop(u:Dictionary):
	if not u.dead and not in_base(u): return
	for i in range(6):
		var j=recommend(u.hero,i,u.items[i]); var price=price_for(u,i,j)
		if j!=u.items[i] and price>=0 and u.gold>=price: buy(u,i,j)

func hero_ai(u:Dictionary):
	if pending.has(u.id): return
	bot_shop(u)
	var side=1.0 if u.team==0 else -1.0
	var enemy_id=nearest(u,18,true); var e=units.get(enemy_id,{})
	var danger=unsafe_tower(u,u.pos)
	if not danger.is_empty():
		if not e.is_empty() and u.cd[0]<=0 and u.pos.distance_to(e.pos)<=RANGES[u.hero][0]: cast(u,0,e.pos)
		if u.cd[1]<=0 and AIM_KIND[u.hero][1]=="self": cast(u,1,u.pos)
		u.target=0; u.attack_move=false; u.dest=clamp_pos(danger.pos+(u.pos-danger.pos+Vector3(-side*0.05,0,0)).normalized()*(danger["range"]+1.8)); return
	if not e.is_empty():
		var dist=u.pos.distance_to(e.pos); var ratio=u.hp/u.maxhp
		var e_tower=unsafe_tower(u,e.pos)
		var can_attack=dist<=attack_distance(u,e)+0.15
		if ratio<0.24:
			for i in range(2):
				if u.spells[i] in [1,3,4,5] and u.cd[i+4]<=0: cast(u,i+4,u.pos)
			if u.cd[1]<=0 and AIM_KIND[u.hero][1]=="self": cast(u,1,u.pos)
			if dist<5.5: u.target=0; u.dest=clamp_pos(u.pos+(u.pos-e.pos).normalized()*3.2); return
		if u.cd[0]<=0 and dist<=RANGES[u.hero][0] and (dist>2 or can_attack): cast(u,0,e.pos+Vector3(sin(e.yaw),0,cos(e.yaw))*0.4*float(e.moving))
		if u.cd[3]<=0 and u.level>=6 and dist<=RANGES[u.hero][3] and (e.hp/e.maxhp<0.62 or dist<3.8): cast(u,3,e.pos)
		if u.cd[1]<=0 and AIM_KIND[u.hero][1]=="self" and dist<5.0: cast(u,1,u.pos)
		elif u.cd[1]<=0 and AIM_KIND[u.hero][1] in ["line","area"] and dist<=RANGES[u.hero][1]: cast(u,1,e.pos)
		if e_tower.is_empty() and ratio>0.36 and difficulty>0 and u.cd[2]<=0 and dist>u["range"]+0.6 and dist<5.5 and u["range"]<3.0: cast(u,2,e.pos)
		if can_attack and (e_tower.is_empty() or u["range"]>3.0):
			if u["range"]>4.0 and dist<2.6 and u.atk>0.25: u.target=0; u.dest=clamp_pos(u.pos+(u.pos-e.pos).normalized()*2.5)
			else: u.target=e.id; u.dest=u.pos
			return
		if e_tower.is_empty() and ratio>0.40 and dist<7.5: u.target=e.id; return
	# Farm, protect the current allied tower and advance with minion cover.
	var best=0; var value=INF
	for v in units.values():
		if v.dead or v.team==u.team or v.kind not in ["melee","caster","siege","tower","core"] or protected_structure(v) or (v.kind=="core" and protected_core(v.team)): continue
		var dist=u.pos.distance_to(v.pos)
		if dist>22: continue
		if not unsafe_tower(u,v.pos).is_empty() and dist>attack_distance(u,v): continue
		var score_v=dist+(2.5 if v.kind in ["tower","core"] else 0.0)
		if v.hp<u.ad*1.15: score_v-=4.0
		if score_v<value: value=score_v; best=v.id
	if best!=0: u.target=best; u.attack_move=false; return
	var frontier=Vector3(side*65,0,clampf(u.pos.z,-4,4)); var advance=-INF
	for a in units.values():
		if a.team==u.team and not a.dead and a.kind in ["melee","caster","siege"] and a.pos.x*side>advance:
			advance=a.pos.x*side; frontier=a.pos-Vector3(side*1.7,0,0)
	if advance>-INF and frontier.x*side<u.pos.x*side-5: frontier=u.pos+Vector3(side*2,0,0)
	var t=unsafe_tower(u,frontier)
	if not t.is_empty(): frontier=t.pos-Vector3(side*(t["range"]+1.3),0,0)
	u.target=0; u.attack_move=false; u.dest=clamp_pos(frontier)

func tower_ai(u:Dictionary):
	if u.get("inhibitor",false): u.target=0; return
	var chosen=0; var best=INF
	for v in units.values():
		if v.dead or v.team==u.team or v.kind in ["tower","core","shrine"] or v.pos.distance_to(u.pos)>u["range"] or not sees972(u,v): continue
		var priority=v.pos.distance_to(u.pos)+(35.0 if v.kind=="hero" else 0.0)
		if v.kind=="hero" and u.id in v.get("aggro_towers",[]) and v.get("hero_aggro_until",0.0)>match_time: priority-=100.0
		if v.id==u.target: priority-=4.0
		if priority<best: best=priority; chosen=v.id
	if pending.has(u.id):
		if chosen!=0 and chosen!=u.target and best<0: cancel_attack(u)
		else: return
	u.target=chosen

func basic_attack(u:Dictionary,v:Dictionary):
	attack_source=true; super.basic_attack(u,v); attack_source=false

func projectile(u:Dictionary,point:Vector3,raw:float,dtype:String,target:int=0,pierce:bool=false,speed:float=16.0,width:float=0.25,slow:float=0.0):
	var before=shots.size(); super.projectile(u,point,raw,dtype,target,pierce,speed,width,slow)
	if shots.size()>before: shots[-1].structure_ok=attack_source

func area(u:Dictionary,p:Vector3,r:float,raw:float,dtype:String,stun:float=0.0,slow:float=0.0,cone:bool=false):
	var direction=Vector3(sin(u.yaw),0,cos(u.yaw))
	for v in units.values():
		if v.team==u.team or v.dead or snow_immune985(v) or v.kind in ["tower","core"] or v.pos.distance_to(p)>r: continue
		if cone and (v.pos-u.pos).normalized().dot(direction)<0.25: continue
		var before=v.get("block_id937",0)
		var impact=raw
		# Mage ultimates reward centre hits while retaining full crowd control at the edge.
		if u.hero in [3,9] and r>=4.5 and dtype=="magic" and v.kind=="hero":
			impact*=1.-.30*smoothstep(r*.55,r,v.pos.distance_to(p))
		damage(v.id,u.id,impact,dtype)
		if v.get("block_id937",0)!=before: continue
		apply_stun969(v,stun); v.slow=maxf(v.slow,slow)
	effect(p,r,D.HEROES[u.hero].color,0.35)

func damage(id:int,src:int,raw:float,dtype:String):
	if not units.has(id): return
	var v=units[id]; var a=units.get(src,{})
	if v.dead: return
	if v.kind in ["tower","core"] and not (attack_source or projectile_source): return
	var before=v.hp
	super.damage(id,src,raw,dtype)
	var dealt=maxf(0,before-v.hp)
	if dealt<=0: return
	if v.kind=="hero":
		v.damage_taken=v.get("damage_taken",0.0)+dealt
		if not a.is_empty() and a.kind=="hero":
			a.damage_done=a.get("damage_done",0.0)+dealt
			a.aggro_towers=[]; a.hero_aggro_until=match_time+2.5
			for tower in units.values():
				if not tower.dead and tower.kind=="tower" and tower.team==v.team and not tower.get("inhibitor",false) and tower.pos.distance_to(a.pos)<=tower["range"] and tower.pos.distance_to(v.pos)<=tower["range"]+3: a.aggro_towers.append(tower.id)
	elif v.kind in ["tower","core"] and not a.is_empty() and a.kind=="hero": a.structure_damage=a.get("structure_damage",0.0)+dealt

func heal(u:Dictionary,value:float):
	var before=u.hp; super.heal(u,value)
	if u.kind=="hero": u.healing_done=u.get("healing_done",0.0)+maxf(0,u.hp-before)

func kill(v:Dictionary,src:int):
	if v.dead: return
	var bounty=int(v.get("bounty",0)); var a=units.get(src,{})
	if v.kind=="hero":
		v.streak=0; v.bounty=0
		if not a.is_empty() and a.kind=="hero":
			a.streak=int(a.get("streak",0))+1; a.bounty=mini(700,maxi(0,a.streak-2)*100)
			a.multi=mini(5,int(a.get("multi",0))+1) if match_time-a.get("multi_time",-100.0)<=10.0 else 1; a.multi_time=match_time
			event_count+=1; a.event_serial=event_count; a.event_target=v.hero; a.event_type="shutdown" if bounty>0 else "kill"+str(a.multi)
			var title=["","적 처치!","더블 킬!","트리플 킬!","쿼드라 킬!","펜타 킬!"][a.multi]
			if bounty>0: title="연속 킬 차단!  +%d G" % bounty; a.gold+=bounty
			elif a.streak>=3 and a.multi==1: title=["","","","연속 처치!","지배 중!","학살 중!"][mini(5,a.streak)]
			a.event_text=title
			v.feed975={"event_serial":event_count,"id":src,"hero":a.hero,"team":a.team,"victim":v.id,"event_target":v.hero,"event_type":a.event_type,"event_text":title,"assists":v.get("assist975",[]).map(func(id):return units[id].hero)}
		else:
			event_count+=1
			v.feed975={"event_serial":event_count,"id":0,"hero":v.hero,"team":v.team,"victim":v.id,"event_target":v.hero,"event_type":"execution","event_text":D.HEROES[v.hero].name+" 처형당했습니다","assists":[]}
	if v.kind=="tower":
		for ally in units.values():
			if v.get("inhibitor",false) and ally.kind=="hero" and ally.team!=v.team and ally.dead: ally.gold+=65.0
		if v.get("inhibitor",false):
			for ally in units.values():
				if ally.kind=="hero" and ally.team!=v.team: ally.gold+=35.0
	super.kill(v,src)

func build_ui():
	super.build_ui()
	var title=home.get_child(0).get_child(1); title.text="SODAM OF LEGEND  /  v"+VERSION
	var left=pick.get_child(0).get_child(1).get_child(0)
	var right=pick.get_child(0).get_child(1).get_child(1)
	# Put generated portraits into a compact draft grid rather than a list of text buttons.
	var grid=right.get_child(0); grid.columns=4
	for i in range(grid.get_child_count()):
		var b=grid.get_child(i) as Button; selection_buttons.append(b)
		b.custom_minimum_size=Vector2(164,65); b.modulate=Color.WHITE; decorate_button(b,atlas(i),52)
	var sub=left.get_child(1)
	if sub is SubViewportContainer: sub.custom_minimum_size.y=150
	pick_portrait=portrait(left,0,80); left.move_child(pick_portrait,1)
	var sp=HBoxContainer.new(); left.add_child(sp); pick_d_icon=portrait(sp,0,38); pick_f_icon=portrait(sp,1,38)
	pick_d_icon.texture=spell_icon(spell_d.selected); pick_f_icon.texture=spell_icon(spell_f.selected)
	pick.offset_left=-604; pick.offset_right=604; pick.offset_top=-344; pick.offset_bottom=344
	for p in [home,setup,pick,loading]:
		var st=panel_style(Color("0c1928")); st.border_color=Color("bea16e"); st.set_border_width_all(2); st.set_corner_radius_all(6); p.add_theme_stylebox_override("panel",st)
	var p=PanelContainer.new(); hud.add_child(p); p.set_anchors_preset(Control.PRESET_TOP_RIGHT); p.offset_left=-350; p.offset_right=-12; p.offset_top=70; p.offset_bottom=245
	p.mouse_filter=Control.MOUSE_FILTER_IGNORE; p.add_theme_stylebox_override("panel",panel_style(Color(0.05,0.09,0.14,0.56)))
	feed_panel=p; feed=VBoxContainer.new(); p.add_child(feed); feed.mouse_filter=Control.MOUSE_FILTER_IGNORE; p.hide()
	announce=Label.new(); hud.add_child(announce); announce.set_anchors_preset(Control.PRESET_CENTER_TOP); announce.offset_left=-330; announce.offset_right=330; announce.offset_top=94; announce.offset_bottom=145; announce.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; announce.add_theme_font_size_override("font_size",32); announce.add_theme_color_override("font_color",Color("ffe5a3")); announce.add_theme_color_override("font_outline_color",Color("172235")); announce.add_theme_constant_override("outline_size",8); announce.mouse_filter=Control.MOUSE_FILTER_IGNORE; announce.hide()
	result_panel=centered_panel(root,1040,610); result_panel.hide(); var col=VBoxContainer.new(); result_panel.add_child(col)
	result_banner=label(col,"경기 결과",42); result_banner.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var nav=HBoxContainer.new(); col.add_child(nav)
	for i in range(4): button(nav,["챔피언 피해량","받은 피해량","구조물 피해량","회복량"][i],func(): final_metric=i; fill_results()).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var scroll=ScrollContainer.new(); col.add_child(scroll); scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL; result_rows=VBoxContainer.new(); scroll.add_child(result_rows); result_rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button(col,"나가기 · 메인 메뉴",return_menu).custom_minimum_size.y=48
	var bc=hp_bar.get_parent()
	var bottom=bc.get_parent(); bottom.offset_top=-276; bottom.offset_bottom=-10
	var hp_bg=panel_style(Color("101824")); hp_bg.set_corner_radius_all(2); hp_bg.set_content_margin_all(0)
	hp_bar.add_theme_stylebox_override("background",hp_bg); mp_bar.add_theme_stylebox_override("background",hp_bg)
	hp_bar.custom_minimum_size.y=22; mp_bar.custom_minimum_size.y=17
	hud_shield960=ColorRect.new()
	hud_shield960.color=SHIELD960
	hud_shield960.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hp_bar.add_child(hud_shield960)
	hud_shield960.anchor_bottom=1.
	hud_shield960.hide()
	hud_hp_text=bar_text(hp_bar); hud_mp_text=bar_text(mp_bar)
	hud_xp=ProgressBar.new(); hud_xp.show_percentage=false; hud_xp.custom_minimum_size.y=5; bc.add_child(hud_xp); bc.move_child(hud_xp,hp_bar.get_index()); hud_xp.add_theme_stylebox_override("fill",meter_style(Color("ad8cf0"))); hud_xp.add_theme_stylebox_override("background",hp_bg)
	hud_passive=ProgressBar.new(); hud_passive.show_percentage=false; hud_passive.custom_minimum_size.y=15; bc.add_child(hud_passive); bc.move_child(hud_passive,mp_bar.get_index()+1); hud_passive.add_theme_stylebox_override("fill",meter_style(Color("c7a35b"))); hud_passive.add_theme_stylebox_override("background",hp_bg); hud_passive_text=bar_text(hud_passive)
	var skill_row=skill_buttons[0].get_parent()
	var rank_row=HBoxContainer.new(); bc.add_child(rank_row); bc.move_child(rank_row,skill_row.get_index())
	rank_info=label(rank_row,"스킬 포인트 0",12); rank_info.custom_minimum_size.x=78
	for i in range(4):
		var b=button(rank_row,"+",func(): send_action("rank",i)); b.custom_minimum_size=Vector2(76,27); b.size_flags_horizontal=Control.SIZE_EXPAND_FILL; rank_buttons.append(b)
	for i in range(2):
		var spacer=Control.new(); spacer.custom_minimum_size.x=76; spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL; rank_row.add_child(spacer)
	update_pick_info()

func skill_points(u:Dictionary)->int:
	return maxi(0,int(u.level)-int(u.ranks[0]+u.ranks[1]+u.ranks[2]+u.ranks[3]))

func skill_rank(u:Dictionary,i:int)->int:
	return int(u.ranks[i]) if i>=0 and i<4 else 0

func can_rank(u:Dictionary,i:int)->bool:
	if u.kind!="hero" or i<0 or i>=4 or skill_points(u)<=0: return false
	var next=int(u.ranks[i])+1
	if i==3: return next<=3 and u.level>=([6,11,16][next-1])
	return next<=5 and u.level>=2*next-1

func rank_up(u:Dictionary,i:int)->bool:
	if not can_rank(u,i): return false
	u.ranks[i]+=1
	return true

func spend_bot_points(u:Dictionary):
	while skill_points(u)>0:
		var changed=false
		if rank_up(u,3): changed=true
		else:
			for i in [0,1,2]:
				if u.ranks[i]==0 and rank_up(u,i): changed=true; break
			if not changed:
				for i in [0,2,1]:
					if rank_up(u,i): changed=true; break
		if not changed: break

func cast(u:Dictionary,i:int,p:Vector3):
	if i>=0 and i<4 and skill_rank(u,i)==0: return
	super.cast(u,i,p)

func _input(event):
	if playing and not ended and load_left<=0 and not bind_panel.visible and not pause_panel.visible and event is InputEventKey and event.pressed and not event.echo and event.ctrl_pressed:
		var k=event.physical_keycode if event.physical_keycode!=0 else event.keycode
		var i=keys.find(k)
		if i>=0 and i<4:
			send_action("rank",i); get_viewport().set_input_as_handled(); return
	super._input(event)

func meter_style(c:Color)->StyleBoxFlat:
	var s=StyleBoxFlat.new(); s.bg_color=c; s.set_corner_radius_all(2); return s

func bar_text(bar:ProgressBar)->Label:
	var l=Label.new(); bar.add_child(l); l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER; l.mouse_filter=Control.MOUSE_FILTER_IGNORE; l.add_theme_font_size_override("font_size",12); l.add_theme_color_override("font_outline_color",Color("101620")); l.add_theme_constant_override("outline_size",4); return l

func passive_meter(u:Dictionary)->Array:
	if u.hero in [0,4,5,8,11]:
		var cap=3; var current=int(u.stack)%cap
		return [float(current),float(cap-1),"패시브 준비 완료" if current==cap-1 else "패시브  %d/%d" % [current,cap-1]]
	if u.hero==2:
		var cd=maxf(0.,u.get("bash_cd924",0.)-match_time)
		var ready=u.get("bash_until924",0.)-match_time
		if ready>0: return [ready,4.0,"선봉의 맹세 강화 · %.1f초"%ready]
		if cd>0: return [7.-cd,7.0,"선봉의 맹세 재사용 · %.1f초"%cd]
		return [0.,1.,"선봉의 맹세 · Q 또는 E로 적 챔피언 적중 시 활성화"]
	if u.hero==3:
		var left=maxf(0.0,2.5-(match_time-u.last_magic)); return [left,2.5,"원소 연계  %.1f초" % left]
	if u.hero in [6,7]: return [maxf(0.0,1.0-u.hp/u.maxhp),1.0,"잃은 체력  %d%%" % int((1-u.hp/u.maxhp)*100)]
	if u.hero==10: return [0.0 if u.moving else 1.0,1.0,"이동 중" if u.moving else "정밀 조준"]
	return [0.0,0.0,""]

func make_model(u:Dictionary)->Dictionary:
	var m=super.make_model(u)
	if u.kind!="hero": return m
	var p=m.bar_pivot; var w=2.02; m.bar_width=w; m.bar.mesh.size.x=w; m.bar.mesh.size.y=0.15
	p.get_child(0).mesh.size=Vector3(w+0.10,0.22,0.035)
	p.position.y+=.26
	m.name_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	m.name_label.position=Vector3(0,.31,.055); m.name_label.font_size=30; m.name_label.pixel_size=0.009
	var lev_bg=V.box(p,Vector3(-w/2-0.20,0,0.04),Vector3(0.38,0.36,0.025),Color("15212e")); overlay_material(lev_bg)
	var lev=Label3D.new(); p.add_child(lev); lev.position=Vector3(-w/2-0.20,0,0.08); lev.font=korean_font; lev.font_size=36; lev.pixel_size=0.008; lev.no_depth_test=true; lev.outline_size=5; m.level_badge=lev
	m.hp_ticks=[]
	for i in range(1,20):
		var tick=V.box(p,Vector3.ZERO,Vector3(0.012,0.145,0.02),Color("172a2a")); overlay_material(tick); m.hp_ticks.append(tick)
	var resource_bg=V.box(p,Vector3(0,-0.16,0.03),Vector3(w+0.05,0.09,0.025),Color("101824")); overlay_material(resource_bg)
	m.resource=V.box(p,Vector3(0,-0.16,0.06),Vector3(w,0.055,0.02),Color("4a9ee9")); overlay_material(m.resource)
	m.passive_bg=V.box(p,Vector3(0,-0.25,0.03),Vector3(w+0.05,0.075,0.025),Color("101824")); overlay_material(m.passive_bg)
	m.passive_meter=V.box(p,Vector3(0,-0.25,0.06),Vector3(w,0.045,0.02),Color("edbe62")); overlay_material(m.passive_meter)
	m.shield_meter=V.box(p,Vector3(0,0,0.085),Vector3(w,0.145,0.02),SHIELD960); overlay_material(m.shield_meter)
	m.shield_meter.hide()
	overlay_material(m.bar); overlay_material(p.get_child(0))
	# Render stacked health bars above the world, with stable back-to-front layering.
	for n in [p.get_child(0),resource_bg,m.passive_bg,lev_bg]: n.material_override.render_priority=102
	for n in [m.bar,m.resource,m.passive_meter,m.shield_meter]: n.material_override.render_priority=104
	for n in m.hp_ticks: n.material_override.render_priority=106
	lev.render_priority=108; m.name_label.render_priority=108
	return m

func update_unit_bars(m:Dictionary,u:Dictionary):
	if not m.has("level_badge"): return
	m.level_badge.text=str(u.level)
	var w=m.bar_width
	var parts=health_segments960(u)
	var hp_fraction=parts.x
	m.bar.scale.x=maxf(.001,hp_fraction)
	m.bar.position.x=w*(hp_fraction-1.)*.5
	var capacity=maxf(u.maxhp,u.hp+maxf(0.,u.shield))
	var color=Color("59cb82") if u.id==local_id else (Color("59a9e8") if u.team==local_team else Color("e55e68"))
	if m.bar.material_override.albedo_color!=color:
		var mat=m.bar.material_override.duplicate(); mat.albedo_color=color; m.bar.material_override=mat
	for i in range(m.hp_ticks.size()):
		var f=(i+1)*100.0/maxf(1.,capacity); var tick=m.hp_ticks[i]; tick.visible=f<1.0; tick.position=Vector3(-w/2+w*f,0,0.115); tick.scale.x=2.0 if (i+1)%5==0 else 1.0
	var res=clampf(u.mp/maxf(1,u.maxmp),0.0,1.0); m.resource.scale.x=maxf(.001,res); m.resource.position.x=-w*(1-res)/2
	var passive=passive_meter(u); var f=clampf(passive[0]/maxf(1.0,passive[1]),0.0,1.0); m.passive_meter.visible=passive[1]>0; m.passive_bg.visible=passive[1]>0; m.passive_meter.scale.x=maxf(.001,f); m.passive_meter.position.x=-w*(1-f)/2
	var sh=parts.y; m.shield_meter.visible=sh>0.001; m.shield_meter.scale.x=maxf(.001,sh); m.shield_meter.position.x=-w/2+w*(hp_fraction+sh/2)

func draft_taken(hero:int,except:int)->bool:
	for id in ready_picks:
		if int(id)!=except and peers.has(id) and peers[id].team==peers[except].team and peers[id].hero==hero: return true
	return false

func confirm_pick():
	if not mode_online: super.confirm_pick(); return
	if pick_locked: return
	if hero_select.selected in locked_draft.values():
		pick_status.text="우리 팀이 이미 확정한 챔피언입니다. 다른 캐릭터를 골라 주세요."; pick_warning_until=3.0; return
	if hosting and draft_taken(hero_select.selected,1):
		pick_status.text="우리 팀이 이미 확정한 챔피언입니다."; pick_warning_until=3.0; return
	super.confirm_pick()
	if hosting: pick_locked=true; send_draft_state()

@rpc("any_peer","call_remote","reliable")
func submit_pick(c:Dictionary):
	if not hosting or playing or get("draft_phase74")!=1: return
	var id=multiplayer.get_remote_sender_id()
	if not peers.has(id) or ready_picks.has(id): return
	var h=clampi(int(c.get("hero",0)),0,11)
	if draft_taken(h,id):
		draft_reject.rpc_id(id); return
	# Validate and lock on the authoritative host; never silently replace a human's choice.
	peers[id]={"hero":h,"d":clampi(int(c.get("d",0)),0,8),"f":clampi(int(c.get("f",1)),0,8),"team":peers[id].team,"seat936":peers[id].seat936,"akane_skin884":clampi(int(c.get("akane_skin884",0)),0,1)}
	if peers[id].d==peers[id].f: peers[id].f=(peers[id].d+1)%9
	ready_picks[id]=true; send_draft_state()

@rpc("authority","call_remote","reliable")
func draft_reject():
	pick_locked=false; pick_status.text="우리 팀이 먼저 확정했습니다. 다른 캐릭터를 선택하세요."; pick_warning_until=3.0

func send_draft_state():
	pass

func apply_draft_state(taken:Dictionary):
	locked_draft=taken.duplicate(); var id=multiplayer.get_unique_id(); pick_locked=locked_draft.has(id)
	locked_draft.erase(id)
	if pick_locked and taken.has(id): hero_select.select(int(taken[id]))
	update_pick_info()

func start_host_match():
	if not hosting or not ready_picks.has(1) or not pick_locked:
		pick_status.text="먼저 캐릭터를 확정하세요."; pick_warning_until=3.0; return
	# Ensure the host's committed pick, not the current dropdown, is used by the base start routine.
	hero_select.select(peers[1].hero); spell_d.select(peers[1].d); spell_f.select(peers[1].f); team_select.select(peers[1].team)
	super.start_host_match()

func update_pick_info():
	super.update_pick_info()
	if is_instance_valid(pick_portrait): pick_portrait.texture=atlas(hero_select.selected)
	if is_instance_valid(pick_d_icon): pick_d_icon.texture=spell_icon(spell_d.selected); pick_f_icon.texture=spell_icon(spell_f.selected)
	for i in range(selection_buttons.size()):
		var b=selection_buttons[i]; var taken=i in locked_draft.values()
		b.disabled=pick_locked or taken; b.modulate=Color("6c7480") if taken else (Color("f9dba0") if i==hero_select.selected else Color.WHITE)
		if is_instance_valid(hero_select): hero_select.set_item_disabled(i,taken)
	if is_instance_valid(hero_select): hero_select.disabled=pick_locked
	if is_instance_valid(spell_d): spell_d.disabled=pick_locked; spell_f.disabled=pick_locked

func update_loading():
	super.update_loading()
	for row in loading_rows.get_children():
		if not row is HBoxContainer: continue
		for card in row.get_children():
			var col=card.get_child(0); var name=col.get_child(0).text
			for i in range(D.HEROES.size()):
				if D.HEROES[i].name==name:
					var im=portrait(col,i,78); col.move_child(im,0); break

func refresh_shop():
	if not is_instance_valid(shop_filters): return
	shop_filters.visible=true
	shop_tab.text="전체 장비" if shop_recommended else "추천 장비"
	for i in range(shop_filters.get_child_count()): shop_filters.get_child(i).modulate=Color("f1cf83") if i==shop_filter+1 and not shop_recommended else Color.WHITE
	for ch in shop_rows.get_children(): shop_rows.remove_child(ch); ch.queue_free()
	if not units.has(local_id): return
	var u=units[local_id]
	label(shop_rows,(D.HEROES[u.hero].name+" 추천 장비" if shop_recommended else "전체 장비 조합식")+"  ·  %d G" % int(u.gold),22)
	label(shop_rows,"하위 장비를 먼저 장착한 뒤 조합비를 지불하세요. 같은 부위 1개만 착용할 수 있습니다.",14)
	for i in range(6):
		if not shop_recommended and shop_filter>=0 and i!=shop_filter: continue
		var row=HBoxContainer.new(); shop_rows.add_child(row); var l=label(row,D.SLOTS[i]+"  /  "+("미착용" if u.items[i]<0 else D.ITEMS[i][u.items[i]][0]),18); l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button(row,"판매",func(): send_action("buy",[i,-1])).disabled=u.items[i]<0 or (not u.dead and not in_base(u))
		var g=GridContainer.new(); shop_rows.add_child(g); g.columns=3
		var indices=range(D.ITEMS[i].size()) if not shop_recommended else [recommend(u.hero,i,u.items[i])]
		for j in indices:
			if j<0: continue
			var item=D.ITEMS[i][j]; var price=price_for(u,i,j); var text=item[0]+"\n"+("착용 중" if j==u.items[i] else ("하위 장비 필요" if price<0 else "%d G" % int(price)))
			var b=button(g,text,func(): send_action("buy",[i,j])); b.custom_minimum_size=Vector2(279,62); decorate_button(b,gear_icon(i,j),44); b.tooltip_text=item_text(i,j); b.disabled=j==u.items[i] or price<0 or u.gold<price or (not u.dead and not in_base(u))

func update_hud():
	super.update_hud()
	if not units.has(local_id): return
	var u=units[local_id]
	if is_instance_valid(hud_hp_text):
		var parts=health_segments960(u)
		hud_shield960.visible=parts.y>0.
		if hud_shield960.visible:
			hud_shield960.anchor_left=parts.x
			hud_shield960.anchor_right=minf(1.,parts.x+parts.y)
		hud_hp_text.text="%d / %d%s" % [int(u.hp),int(u.maxhp),"  +%d 보호막" % int(u.shield) if u.shield>0 else ""]
		hud_mp_text.text="%d / %d" % [int(u.mp),int(u.maxmp)]
		hud_xp.max_value=180.0+u.level*100.0; hud_xp.value=hud_xp.max_value if u.level>=18 else u.xp; hud_xp.tooltip_text="레벨 %d · 경험치 %d / %d" % [u.level,int(u.xp),int(hud_xp.max_value)]
		var passive=passive_meter(u); hud_passive.visible=passive[1]>0; hud_passive.max_value=maxf(1,passive[1]); hud_passive.value=passive[0]; hud_passive_text.text=passive[2]
	if is_instance_valid(rank_info):
		rank_info.text="포인트 %d" % skill_points(u)
		for i in range(4):
			var rank=skill_rank(u,i); var b=rank_buttons[i]; var available=can_rank(u,i)
			b.text=("+  %d/%d" if available else "%d/%d") % [rank,3 if i==3 else 5]
			b.disabled=not available; b.modulate=Color("ffdc8b") if available else Color("9daab8")
			b.tooltip_text="스킬 강화 · Ctrl + "+key_name(i)
			if rank==0:
				skill_buttons[i].tooltip_text+="\n스킬 포인트로 먼저 습득하세요."
	if u.get("portal_until",0.0)>match_time: top_info.text="전송 준비 중  %.1f초" % (u.portal_until-match_time)


func update_score():
	var previous=score_signature
	super.update_score()
	if previous==score_signature or not is_instance_valid(score_content): return
	var heroes=[]
	for t in [0,1]:
		for u in units.values():
			if u.kind=="hero" and u.team==t: heroes.append(u)
	var index=0
	for panel in score_content.get_children():
		if not panel is PanelContainer or index>=heroes.size(): continue
		var u=heroes[index]; index+=1; var row=panel.get_child(0)
		var face=portrait(row,u.hero,30); row.move_child(face,0); row.get_child(1).custom_minimum_size.x=116
		for slot in range(6):
			var group=row.get_child(6+slot)
			if group is HBoxContainer: group.get_child(0).texture=gear_icon(slot,u.items[slot])

func fill_results():
	if not is_instance_valid(result_rows): return
	for ch in result_rows.get_children(): result_rows.remove_child(ch); ch.queue_free()
	var key=["damage_done","damage_taken","structure_damage","healing_done"][final_metric]; var maxvalue=1.0
	for u in units.values():
		if u.kind=="hero": maxvalue=maxf(maxvalue,u.get(key,0.0))
	for t in [0,1]:
		label(result_rows,"청팀" if t==0 else "홍팀",19).modulate=team_color(t)
		for u in units.values():
			if u.kind!="hero" or u.team!=t: continue
			var row=HBoxContainer.new(); result_rows.add_child(row); portrait(row,u.hero,34)
			var n=label(row,D.HEROES[u.hero].name+"  %d/%d/%d" % [u.kills,u.deaths,u.assists],15); n.custom_minimum_size.x=150
			var bar=ProgressBar.new(); row.add_child(bar); bar.size_flags_horizontal=Control.SIZE_EXPAND_FILL; bar.custom_minimum_size.y=24; bar.max_value=maxvalue; bar.value=u.get(key,0.0); bar.show_percentage=false
			var fill=StyleBoxFlat.new(); fill.bg_color=team_color(t); fill.set_corner_radius_all(3); bar.add_theme_stylebox_override("fill",fill)
			var num=label(row,str(int(u.get(key,0.0))),16); num.custom_minimum_size.x=86

func handle_events():
	if not is_instance_valid(feed): return
	var events=[]
	for u in units.values():
		if u.kind=="hero" and u.get("event_serial",0)>event_cursor: events.append(u)
	events.sort_custom(func(a,b): return a.event_serial<b.event_serial)
	for u in events:
		event_cursor=maxi(event_cursor,u.event_serial)
		feed_panel.show(); var row=HBoxContainer.new(); feed.add_child(row); portrait(row,u.hero,28); label(row,D.HEROES[u.hero].name+"  ▶  ",14).modulate=team_color(u.team)
		if u.event_target>=0: portrait(row,u.event_target,28); label(row,D.HEROES[u.event_target].name,14)
		while feed.get_child_count()>5:
			var first=feed.get_child(0); feed.remove_child(first); first.queue_free()
		announce.text=u.event_text; announce_time=2.8; announce.show(); play_cue(u.event_type)

func create_ruin(u:Dictionary):
	var n=Node3D.new(); world.add_child(n); n.position=u.pos; ruins[u.id]=n
	preload("res://scripts/causeway933.gd").ruin(n,u.id)

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo and playing and not shop.visible and not pause_panel.visible and not bind_panel.visible and units.has(local_id):
		var k=event.physical_keycode if event.physical_keycode!=0 else event.keycode
		var i=keys.find(k)
		if i>=0 and i<4 and skill_rank(units[local_id],i)==0: return
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_RIGHT:
			mouse_hold=event.pressed and playing and not shop.visible and not pause_panel.visible; hold_timer=0.12; hold_point=ground_point()
		if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN] and playing:
			camera_size=clampf(camera_size+(1.0 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1.0),ZOOM_MIN,ZOOM_MAX); return
	super._unhandled_input(event)

func _process(dt):
	super._process(dt)
	if not playing:
		if hosting and pick.visible:
			roster_refresh-=dt
			if roster_refresh<=0: roster_refresh=0.6; send_draft_state()
		if pick_warning_until>0: pick_warning_until-=dt
		return
	if not units.has(local_id): return
	var u=units[local_id]
	if mouse_hold and not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT): mouse_hold=false
	if mouse_hold and not u.dead and not ended and not shop.visible and not pause_panel.visible and load_left<=0:
		hold_timer-=dt
		if hold_timer<=0:
			hold_timer=0.11; var p=ground_point()
			if p.distance_to(hold_point)>0.15 or (u.target==0 and u.dest.distance_to(p)>0.2): send_action("move",p); hold_point=p
	var threatened=false
	for id in tower_rings:
		if not units.has(id): continue
		var t=units[id]; tower_rings[id].visible=t.team!=u.team and not t.dead and not u.dead and t.pos.distance_to(u.pos)<t["range"]+3.0
		if t.team!=u.team and not t.dead and not u.dead and t.target==local_id and not ended: threatened=true
	if threatened and not tower_threat: play_cue("alert")
	tower_threat=threatened
	target_mark.hide()
	if units.has(u.target) and not units[u.target].dead and sees972(u,units[u.target]):
		var v=units[u.target]; target_mark.position=v.pos; var r=radius(v)+0.13; target_mark.scale=Vector3(r,1,r); target_mark.show()
	for id in models:
		if not units.has(id): continue
		var v=units[id]; var m=models[id]
		if v.kind=="hero" and not v.dead:
			update_unit_bars(m,v)
			var alpha=0.45 if brush_index(v.pos)>=0 and sees972(u,v) else 1.0
			if brush_alpha.get(id,-1.0)!=alpha:
				brush_alpha[id]=alpha; set_alpha(m.body,alpha)
		elif v.kind in ["tower","core"] and v.dead and not ruins.has(id): create_ruin(v)
	handle_events()
	announce_time=maxf(0,announce_time-dt)
	if announce_time<=0: announce.hide()
	if ended and not result_shown:
		if result_delay<=0:
			result_delay=2.3; announce.text="승리" if winner==u.team else "패배"; announce_time=3.0; announce.show(); play_cue("victory" if winner==u.team else "defeat")
			for v in units.values():
				if v.kind=="core" and v.dead:
					camera_focus=v.pos; camera_lock=false; spawn_effect(v.pos,5.5,Color("f3b45d"),2.0)
		else:
			result_delay-=dt
			if result_delay<=0:
				result_shown=true; result_banner.text="승리  /  VICTORY" if winner==u.team else "패배  /  DEFEAT"; result_banner.modulate=Color("a8e8ff") if winner==u.team else Color("f3a3a3"); result_panel.show(); shop.hide(); score.hide(); fill_results()

func faded978(original:StandardMaterial3D,alpha:float)->StandardMaterial3D:
	var mat=original.duplicate() as StandardMaterial3D
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	var c=mat.albedo_color
	c.a*=alpha
	mat.albedo_color=c
	return mat

func set_alpha(n:Node,alpha:float):
	# GL Compatibility: fade materials, not Forward+-only instance transparency.
	# Multi-surface imported characters may have no material_override.
	if n is MeshInstance3D:
		if n.material_override is StandardMaterial3D:
			if not n.has_meta("sol_original_material"): n.set_meta("sol_original_material",n.material_override)
			var original=n.get_meta("sol_original_material") as StandardMaterial3D
			if alpha>=.99: n.material_override=original
			else:
				if not n.has_meta("fog_fade978"): n.set_meta("fog_fade978",faded978(original,alpha))
				n.material_override=n.get_meta("fog_fade978")
		elif n.material_override==null and n.mesh!=null:
			if not n.has_meta("fog_surfaces978"):
				var backups=[]
				for i in n.mesh.get_surface_count():
					var old=n.get_surface_override_material(i)
					var base=old if old!=null else n.mesh.surface_get_material(i)
					backups.append({"old":old,"fade":faded978(base,alpha if alpha<.99 else .45) if base is StandardMaterial3D else null})
				n.set_meta("fog_surfaces978",backups)
			var backups=n.get_meta("fog_surfaces978")
			for i in backups.size():
				if backups[i].fade!=null: n.set_surface_override_material(i,backups[i].old if alpha>=.99 else backups[i].fade)
	for ch in n.get_children(): set_alpha(ch,alpha)

func clear_match():
	for n in ruins.values(): n.queue_free()
	ruins.clear(); brush_alpha.clear(); event_cursor=0; event_count=0; result_shown=false; result_delay=0.0; was_dead=false; mouse_hold=false; tower_threat=false; pick_locked=false
	if is_instance_valid(result_panel): result_panel.hide()
	if is_instance_valid(feed):
		for ch in feed.get_children(): feed.remove_child(ch); ch.queue_free()
		feed_panel.hide()
	if is_instance_valid(announce): announce.hide(); announce_time=0
	super.clear_match()

func return_menu():
	locked_draft.clear(); pick_locked=false; update_pick_info()
	if is_instance_valid(result_panel): result_panel.hide()
	super.return_menu()
