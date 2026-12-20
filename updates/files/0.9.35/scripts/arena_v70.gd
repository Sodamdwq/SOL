extends "res://scripts/hud_v62.gd"

# Separate ingredient pouch, one finished item per equipment slot.
const PARTS=[["강철 검편","마력 결정","날카로운 단검"],["마력 두건","철판","집중석"],["생명 천","마법 섬유","강철 판금"],["날렵한 장갑","룬 조각","강화 가죽"],["가죽 밑창","철제 굽","질풍 깃털"],["생명 수정","마력 수정","영혼 파편"]]
const PART_COST=[300,350,400]
const PING_NAMES=["지원 요청","위험","공격","후퇴","적 사라짐","이동 중"]
const PING_COLORS=[Color("7edfff"),Color("ffbf59"),Color("ff6268"),Color("ffa550"),Color("f8da75"),Color("75dbae")]
var chat_box:PanelContainer
var chat_log:RichTextLabel
var chat_edit:LineEdit
var chat_all=false
var chat_until=0.0
var pings=[]
var ping_menu
var ping_pos=Vector3.ZERO
var cursor_images=[]
var cursor_kind=-1
var cursor_scale=1.0
var cursor_skin=0
var cursor_custom:Texture2D
var cursor_cfg="user://sol_cursor.cfg"
var status_art=[]
var part_icons={}
var move_mark:Node3D
var attack_mark:Node3D
var cursor_dialog:FileDialog
var chat_rates={}
var ping_rates={}
var pending_casts={}

func in_base(u:Dictionary)->bool:
	return absf(u.pos.x)>70 and (u.pos.x<0)==(u.team==0)

func portal_access(u:Dictionary)->bool:
	return (u.pos.x<0)==(u.team==0) and absf(u.pos.x)>=49

func build_world():
	super.build_world()
	for t in [0,1]:
		portals[t].position=Vector3(-56.8 if t==0 else 56.8,0,3.9 if t==0 else -3.9)
	move_mark=Node3D.new(); cursor_marker.add_child(move_mark); attack_mark=Node3D.new(); cursor_marker.add_child(attack_mark)
	for i in range(4):
		var a=i*PI/2; var n=Node3D.new(); move_mark.add_child(n); n.rotation.y=a
		V.segment(n,Vector3(-.22,.18,.64),Vector3(0,.18,.29),.035,.035,Color("93ec7c"),.7,4); V.segment(n,Vector3(.22,.18,.64),Vector3(0,.18,.29),.035,.035,Color("93ec7c"),.7,4)
	V.ring(attack_mark,Vector3(0,.19,0),.64,Color("ff5c59"),.065); overlay_material(move_mark); overlay_material(attack_mark); attack_mark.hide()

func begin_match(c:Dictionary):
	super.begin_match(c)
	for t in [0,1]:
		var u=base_unit(t,"tower",Vector3(-77.8 if t==0 else 77.8,0,0),1000000.0)
		u.fountain=true; u["range"]=13.0; u.ad=1100; u["as"]=2.5; u.armor=1000; u.mr=1000

func portal_destination(t:int)->Vector3:
	var best={}
	for v in units.values():
		if v.team!=t or v.dead or v.kind!="tower" or v.get("inhibitor",false) or v.get("fountain",false): continue
		if best.is_empty() or absf(v.pos.x)<absf(best.pos.x): best=v
	if best.is_empty(): return Vector3(-65.0 if t==0 else 65.0,0,0)
	return clamp_pos(best.pos+Vector3(-2.8 if t==0 else 2.8,0,0))

func unsafe_tower(u:Dictionary,p:Vector3)->Dictionary:
	for v in units.values():
		if v.get("fountain",false) and v.team!=u.team and p.distance_to(v.pos)<v["range"]+0.8: return v
	return super.unsafe_tower(u,p)

func hero_ai(u:Dictionary):
	if u.get("portal_until",0.0)>match_time: u.target=0; u.dest=u.pos; return
	if u.get("portal70",false): return
	if in_base(u) and u.hp/u.maxhp>0.7 and portal_destination(u.team).distance_to(u.pos)>15:
		apply_action(u,"move",portals[u.team].position); return
	super.hero_ai(u)

func protected_core(t:int)->bool:
	for v in units.values():
		if v.team==t and v.kind=="tower" and not v.dead and not v.get("fountain",false): return true
	return false

func protected_structure(v:Dictionary)->bool:
	return v.get("fountain",false) or super.protected_structure(v)

func blocked(u:Dictionary,p:Vector3,origin:Vector3)->bool:
	if super.blocked(u,p,origin): return true
	for v in units.values():
		if v.kind!="tower" or not v.dead: continue
		var r=radius(u)+1.45
		if p.distance_squared_to(v.pos)<r*r and p.distance_squared_to(v.pos)<=origin.distance_squared_to(v.pos): return true
	return false

func recalc(u:Dictionary,full:bool=false):
	super.recalc(u,full)
	u.speed*=0.72
	var bonus_hp=0.0; var bonus_mp=0.0
	# Ingredients grant modest stats until consumed.
	for s in range(6):
		for j in u.get("parts",[[],[],[],[],[],[]])[s]:
			match s:
				0: 
					if j==1: u.ap+=12
					else: u.ad+=6
				1: u.haste+=4 if j==2 else 0; u.armor+=5 if j==1 else 0; bonus_mp+=55 if j==0 else 0
				2: u.armor+=5 if j==2 else 0; u.mr+=5 if j==1 else 0; bonus_hp+=65 if j==0 else 0
				3: u["as"]+=0.055 if j!=1 else 0; u.ap+=8 if j==1 else 0
				4: u.speed+=0.12 if j!=1 else 0; u.armor+=4 if j==1 else 0
				5: u.ap+=7 if j==1 else 0; u.ad+=3 if j==2 else 0; bonus_hp+=45 if j==0 else 0
	u.part_hp=bonus_hp; u.part_mp=bonus_mp; u.maxhp+=bonus_hp; u.maxmp+=bonus_mp
	if not u.dead: u.hp=u.maxhp if full else clampf(u.hp+bonus_hp,1,u.maxhp)
	u.mp=u.maxmp if full else clampf(u.mp+bonus_mp,0,u.maxmp)

func spawn_hero(t:int,slot:int,hero_index:int,owner:int,d:int,f:int)->Dictionary:
	var u=super.spawn_hero(t,slot,hero_index,owner,d,f); u.parts=[[],[],[],[],[],[]]; return u

func spawn_wave():
	var first=next_id; super.spawn_wave(); var counts=[0,0]
	for id in range(first,next_id):
		var u=units[id]; var side=-1 if u.team==0 else 1
		u.pos=Vector3(side*(58.5+counts[u.team]*1.25),0,0); u.dest=u.pos; u.speed=2.55; counts[u.team]+=1

func minion_ai(u:Dictionary):
	super.minion_ai(u)
	if u.target==0: u.dest.z=0

func recipe(j:int)->Array:
	if j<2: return []
	if j<8: return [j%3,(j+1)%3]
	return [j%3,(j+1)%3,(j+2)%3]

func parent_item(_index:int)->int:
	return -1

func price_for(u:Dictionary,slot:int,j:int)->float:
	if j<0 or u.items[slot]==j: return 0
	var have=u.get("parts",[[],[],[],[],[],[]])[slot].duplicate(); var credit=0
	for p in recipe(j):
		if not p in have: return -1
		have.erase(p); credit+=PART_COST[p]
	var old=u.items[slot]; var sale=floorf(D.ITEMS[slot][old][1]*0.7) if old>=0 else 0.0
	return maxf(0,float(D.ITEMS[slot][j][1])-credit-sale)

func buy_part(u:Dictionary,s:int,j:int)->bool:
	if s<0 or s>=6 or j<0 or j>=3 or (not u.dead and not in_base(u)): return false
	if not u.has("parts"): u.parts=[[],[],[],[],[],[]]
	if u.parts[s].size()>=3 or j in u.parts[s] or u.gold<PART_COST[j]: return false
	u.gold-=PART_COST[j]; u.parts[s].append(j); recalc(u); return true

func buy(u:Dictionary,slot:int,index:int):
	if slot<0 or slot>=6 or index<-1 or index>=D.ITEMS[slot].size() or (not u.dead and not in_base(u)): return
	if index<0: super.buy(u,slot,index); return
	if index==u.items[slot]: return
	var cost=price_for(u,slot,index)
	if cost<0 or u.gold<cost: return
	for p in recipe(index): u.parts[slot].erase(p)
	u.gold-=cost; u.items[slot]=index; recalc(u)
	if u.id==local_id: sound("buy")

func recommend(hero:int,slot:int,old:int)->int:
	var magic=hero in [3,5,9,11]; var tank=hero in [2,6]
	var builds=[14,12,10,14,12,12] if not magic else [15,10,15,11,13,15]
	if tank: builds=[12,14,14,12,14,8]
	return old if old>=8 else builds[slot]

func bot_shop(u:Dictionary):
	if not u.dead and not in_base(u): return
	for s in range(6):
		var j=recommend(u.hero,s,u.items[s])
		if j==u.items[s]: continue
		if not u.has("parts"): u.parts=[[],[],[],[],[],[]]
		for p in recipe(j):
			if not p in u.parts[s]: buy_part(u,s,p)
		buy(u,s,j)

func item_text(slot:int,j:int)->String:
	var a=D.ITEMS[slot][j]; var names=[]; var credit=0
	for p in recipe(j): names.append(PARTS[slot][p]); credit+=PART_COST[p]
	return "%s\n%s +%s\n%s\n총 가격 %d G" % [a[0],D.STAT_NAMES.get(a[2],a[2]),str(a[3]),D.EFFECT_NAMES.get(a[4],a[4]),a[1]]+("\n재료: "+" + ".join(names)+"\n조합비 %d G" % (a[1]-credit) if not names.is_empty() else "")

func part_icon(s:int,j:int)->Texture2D:
	var k=s*3+j
	if not part_icons.has(k):
		var paths=["M5 25L26 4L23 15L12 29Z","M16 3L28 16L16 29L4 16Z M16 3L12 16L16 29","M6 25L24 6L27 8L12 28Z M5 19L13 27","M6 26L5 15Q5 4 16 4Q27 4 27 15L26 26Z","M4 8L28 8L26 26L6 26Z M7 13H25","M16 3L27 10L24 24L16 29L8 24L5 10Z","M5 5L27 9L25 27L6 24Z","M4 10L28 6L28 24L4 27Z M6 16L25 12","M4 5L28 5L25 27L7 27Z","M7 26L5 15L10 7L13 13L16 4L22 9L27 18L25 27Z","M16 3L26 10L26 24L16 29L6 24L6 10Z M12 12L20 20M20 12L12 20","M5 8L27 8L25 25L7 25Z M8 12L24 12","M4 21L25 21L28 28L4 28Z","M5 7L25 7L23 23L28 23V28H4L7 22Z","M5 27Q11 5 29 4Q23 21 5 27Z M5 27L24 9","M16 3L28 15L16 29L4 15Z M16 7V25","M16 3L28 15L16 29L4 15Z M10 15H22","M16 3L24 9L21 19L29 24L13 29L4 20L9 11Z"]
		part_icons[k]=line_icon(paths[k],[Color("b9c9db"),Color("86b9ee"),Color("d4ad79")][j])
	return part_icons[k]

func refresh_shop():
	super.refresh_shop()
	if not units.has(local_id): return
	var u=units[local_id]; var pouch=u.get("parts",[[],[],[],[],[],[]])
	for ch in shop_rows.get_children():
		if ch is Label and "하위 장비" in ch.text: ch.text="재료를 2~3개 구입한 뒤 완성 장비를 조합하세요."
	var original=shop_rows.get_children()
	var s=0
	for ch in original:
		if not ch is GridContainer: continue
		while not shop_recommended and shop_filter>=0 and s!=shop_filter: s+=1
		if s>=6: break
		var row=HBoxContainer.new(); shop_rows.add_child(row); shop_rows.move_child(row,ch.get_index()); label(row,"재료",13)
		for j in range(3):
			var b=button(row,PARTS[s][j]+(" ✓" if j in pouch[s] else " %d G"%PART_COST[j]),func():send_action("part",[s,j])); b.disabled=j in pouch[s] or u.gold<PART_COST[j] or (not u.dead and not in_base(u)); b.icon=part_icon(s,j); b.add_theme_constant_override("icon_max_width",22); b.tooltip_text=PARTS[s][j]+" · 조합 재료"
		for b in ch.get_children():
			if b is Button: b.text=b.text.replace("하위 장비 필요","재료 필요")
		s+=1

func tower_ai(u:Dictionary):
	if u.get("fountain",false):
		u.target=0; var best=float(u["range"])
		for v in units.values():
			if not v.dead and v.team!=u.team and v.kind=="hero" and v.pos.distance_to(u.pos)<best: u.target=v.id; best=v.pos.distance_to(u.pos)
		return
	super.tower_ai(u)

func basic_attack(u:Dictionary,v:Dictionary):
	if u.kind=="tower" and u.get("fountain",false):
		attack_source=true; damage(v.id,u.id,maxf(1100.,v.maxhp*.42),"true"); attack_source=false
		laser_fx(u.pos,v.pos,Color("ffbf75")); if_online_laser(u.pos,v.pos); return
	if u.kind=="tower" and v.kind=="hero":
		var count=mini(4,int(u.get("ramp",0))+1) if u.get("ramp_target",0)==v.id and match_time-u.get("ramp_time",-100.0)<4 else 0
		u.ramp=count; u.ramp_target=v.id; u.ramp_time=match_time; var base=u.ad; u.ad*=1.0+count*0.35; super.basic_attack(u,v); u.ad=base; return
	super.basic_attack(u,v)

func if_online_laser(a:Vector3,b:Vector3):
	if hosting: laser_fx.rpc(a,b,Color("ffbf75"))

@rpc("authority","call_remote","unreliable")
func laser_fx(a:Vector3,b:Vector3,c:Color):
	if a.distance_to(b)<0.01: return
	var n=V.pivot(world,a+Vector3.UP*3.4)
	var end=b+Vector3.UP-n.position
	V.segment(n,Vector3.ZERO,end,.18,.14,Color(1.,.18,.04,.45),1.4,10)
	V.segment(n,Vector3.ZERO,end,.066,.061,Color("fff8cd"),2.3,10)
	V.ball(n,end,Vector3.ONE*.34,c,2.)
	V.ring(n,end-Vector3.UP*.88,.48,c,.046)
	var tween=n.create_tween()
	tween.tween_interval(.27)
	tween.tween_callback(n.queue_free)

func damage(id:int,src:int,raw:float,dtype:String):
	if units.has(id) and units[id].get("fountain",false): return
	super.damage(id,src,raw,dtype)

func heal(u:Dictionary,value:float):
	super.heal(u,value*0.6 if u.ignite>0 else value)

func pick_enemy(u:Dictionary,p:Vector3)->int:
	var id=0; var best=INF
	for v in units.values():
		if v.dead or v.team==u.team or not visible_to(v,u.team) or protected_structure(v) or (v.kind=="core" and protected_core(v.team)): continue
		var d=v.pos.distance_to(p); var r=1.65 if v.kind=="hero" else (1.55 if v.kind in ["tower","core"] else 0.8)
		if d>r: continue
		var score_v=d/r-(0.22 if v.kind=="hero" else 0.0)
		if score_v<best: best=score_v; id=v.id
	return id

func screen_target(u:Dictionary)->Vector3:
	var p=ground_point(); var best=INF; var result=p
	for v in units.values():
		if v.kind!="hero" or v.dead or v.team==u.team or not visible_to(v,u.team): continue
		var a=camera.unproject_position(v.pos+Vector3.UP*1.0); var b=camera.unproject_position(v.pos+Vector3.UP*2.15); var m=get_viewport().get_mouse_position(); var d=minf(a.distance_to(m),b.distance_to(m))
		if d<25 and d<best: best=d; result=v.pos
	return result

func apply_action(u:Dictionary,kind:String,value):
	if u.has("cast75") and kind in ["move","attackmove","stop"] and u.cast75.get("channel",false): cancel_skill75(u)
	if kind=="part":
		if value is Array and value.size()==2: buy_part(u,int(value[0]),int(value[1]))
		return
	if kind=="chat":
		if value is Array and value.size()==2 and value[0] is bool and value[1] is String: server_chat(u,value[0],value[1])
		return
	if kind=="ping":
		if value is Array and value.size()==2 and value[0] is int and value[1] is Vector3 and value[1].is_finite(): server_ping(u,value[0],clamp_pos(value[1]))
		return
	if kind in ["move","attackmove","stop","cast"]: pending_casts.erase(u.id); u.portal70=false
	if kind=="move" and value is Vector3 and not u.dead and portal_access(u) and value.distance_to(portals[u.team].position)<1.8:
		if u.portal_until>match_time: return
		u.portal70=true; u.dest=portals[u.team].position; u.target=0; u.attack_move=false; cancel_attack(u); return
	if kind in ["move","attackmove"] and value is Vector3 and value.is_finite() and not u.dead:
		var target=pick_enemy(u,value); var old=u.target
		super.apply_action(u,kind,value)
		if target!=0: u.target=target; u.dest=units[target].pos
		if old!=u.target: cancel_attack(u)
		return
	super.apply_action(u,kind,value)

# Per-champion windup (seconds). Zero = deliberately instant mobility or defense.
const CAST_TIMES75=[
	[0.25,0.0,0.10,0.48],
	[0.0,0.0,0.46,0.80],
	[0.20,0.38,0.24,0.50],
	[0.28,0.38,0.0,0.82],
	[0.18,0.0,0.0,0.24],
	[0.26,0.30,0.12,0.58],
	[0.36,0.0,0.20,0.85],
	[0.42,0.30,0.0,0.40],
	[0.18,0.0,0.0,0.35],
	[0.30,0.48,0.32,0.78],
	[0.42,0.32,0.0,1.15],
	[0.24,0.28,0.28,0.62]
]
func skill_cast_time75(hero:int,slot:int)->float:
	if slot<0 or slot>=4: return 0.0
	return float(CAST_TIMES75[hero][slot])

func cancel_skill75(u:Dictionary):
	var a:Dictionary=u.get("cast75",{})
	if a.is_empty(): return
	if a.get("channel",false) and not u.dead:
		u.cd[a.i]=maxf(u.cd[a.i],1.5)
	u.erase("cast75")
	u.anim72_end=match_time

func start_skill75(u:Dictionary,i:int,p:Vector3,target:int)->bool:
	var duration=skill_cast_time75(int(u.hero),i)
	if duration<=0.0 or u.get("release75",false): return false
	if u.stun>0: return true
	cancel_attack(u)
	pending_casts.erase(u.id)
	u.cast75={"i":i,"p":p,"target":target,"start":match_time,"end":match_time+duration,"channel":duration>=0.70}
	u.dest=u.pos; u.target=0; u.attack_move=false; u.moving=false
	var dir=p-u.pos
	if dir.length_squared()>0.01: u.yaw=atan2(dir.x,dir.z)
	return true

func act_unit(u:Dictionary,dt:float):
	if u.has("cast75"):
		u.moving=false
		return
	super.act_unit(u,dt)

func release_skills75():
	for id in units.keys():
		if not units.has(id): continue
		var u=units[id]
		if not u.has("cast75"): continue
		var a:Dictionary=u.cast75
		if u.dead or u.stun>0:
			cancel_skill75(u)
			continue
		if match_time<a.end: continue
		u.erase("cast75")
		var i=int(a.i)
		var p:Vector3=a.p
		if int(a.target)!=0:
			if not units.has(a.target): continue
			var v=units[a.target]
			if v.dead or not visible_to(v,u.team) or u.pos.distance_to(v.pos)>float(RANGES[u.hero][i]): continue
			p=v.pos
		if AIM_KIND[u.hero][i]=="area" and u.pos.distance_to(p)>float(RANGES[u.hero][i]): continue
		u.release75=true
		cast(u,i,p)
		u.erase("release75")

func revolver_cast912(_u:Dictionary,_i:int,_p:Vector3):
	pass

func cast(u:Dictionary,i:int,p:Vector3):
	if u.hero==1 and i>=0 and i<4:
		revolver_cast912(u,i,p)
		return
	if i<4 and u.has("cast75") and not u.get("release75",false): return
	if i<0 or i>5 or u.dead or u.cd[i]>0 or (i<4 and (skill_rank(u,i)==0 or u.mp<D.HEROES[u.hero].cost[i])): return
	var mode=AIM_KIND[u.hero][i] if i<4 else ("target" if u.spells[i-4] in [2,6] else "self")
	var r=float(RANGES[u.hero][i]) if i<4 else float(SPELL_RANGES[u.spells[i-4]])
	var cast_target75=0
	if mode=="target":
		var id=0; var best=1.75
		var friendly=i<4 and u.hero in [5,11]
		for v in units.values():
			if v.dead or v.kind!="hero" or (v.team==u.team)!=friendly or not visible_to(v,u.team): continue
			var d=v.pos.distance_to(p)
			if d<best: best=d; id=v.id
		if id==0: return
		cast_target75=id
		p=units[id].pos
		if u.pos.distance_to(p)>r:
			if u.owner!=0: pending_casts[u.id]={"i":i,"id":id,"p":p}; u.target=0; u.attack_move=false; u.dest=p; cancel_attack(u)
			return
	elif mode=="area" and u.pos.distance_to(p)>r:
		if u.owner!=0: pending_casts[u.id]={"i":i,"id":0,"p":p}; u.target=0; u.attack_move=false; u.dest=u.pos.move_toward(p,u.pos.distance_to(p)-r+0.12); cancel_attack(u)
		return
	if i<4 and start_skill75(u,i,p,cast_target75): return
	super.cast(u,i,p)

func aim_update():
	super.aim_update()
	if aim<0 or aim>=6 or not aim_ring.visible or not units.has(local_id): return
	var u=units[local_id]; var kind=AIM_KIND[u.hero][aim] if aim<4 else ("target" if u.spells[aim-4] in [2,6] else "line")
	if kind in ["target","area"] and target_ring.visible: target_ring.position=ground_point()


func simulate(dt:float):
	for u in units.values():
		if u.kind!="hero": continue
		if u.dead: pending_casts.erase(u.id); u.portal70=false; continue
		if u.get("portal70",false):
			if not portal_access(u): u.portal70=false
			elif u.pos.distance_to(portals[u.team].position)<1.6:
				u.portal70=false; u.portal_until=match_time+2.0; u.dest=u.pos; u.target=0; u.attack_move=false
		if pending_casts.has(u.id):
			var a=pending_casts[u.id]; var i=int(a.i); var p=a.p
			if a.id!=0:
				if not units.has(a.id) or units[a.id].dead or not visible_to(units[a.id],u.team): pending_casts.erase(u.id); continue
				p=units[a.id].pos
			var r=float(RANGES[u.hero][i]) if i<4 else float(SPELL_RANGES[u.spells[i-4]])
			if u.pos.distance_to(p)<=r: pending_casts.erase(u.id); u.dest=u.pos; cast(u,i,p)
			else: u.dest=u.pos.move_toward(p,u.pos.distance_to(p)-r+0.15)
	super.simulate(dt)
	release_skills75()

func make_model(u:Dictionary)->Dictionary:
	var m=super.make_model(u)
	if u.get("fountain",false):
		V.cylinder(m.body,Vector3(0,2.5,0),0.4,0.85,1.4,Color("d7bc81"),0.1,6); V.ball(m.body,Vector3(0,3.4,0),Vector3(0.68,0.68,0.68),Color("ffe3a0"),1.4)
	if u.kind=="hero":
		var row=Node3D.new(); m.bar_pivot.add_child(row); row.position.y=0.62; m.status_row=row; m.status_icons=[]
		for i in range(7):
			var n=Sprite3D.new(); row.add_child(n); n.texture=status_art[i] if status_art.size()>i else spell_icon(2); n.pixel_size=0.006; n.no_depth_test=true; n.render_priority=110; n.hide(); m.status_icons.append(n)
		m.fire_ring=V.ring(m.body,Vector3(0,0.16,0),0.7,Color("ff6a26"),0.075); m.fire_ring.hide()
	return m

func update_unit_bars(m:Dictionary,u:Dictionary):
	super.update_unit_bars(m,u)
	if not m.has("status_icons"): return
	var active=[u.ignite>0,u.exhaust>0,u.shield>0,u.stun>0,u.buff>0,u.reflect_spell>0,u.slow>0]; var j=0
	for i in range(7):
		var n=m.status_icons[i]; n.visible=active[i]
		if active[i]: n.position.x=-0.75+j*0.32; j+=1
	m.fire_ring.visible=u.ignite>0

func build_ui():
	super.build_ui()
	chat_box=PanelContainer.new(); hud.add_child(chat_box); chat_box.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); chat_box.offset_left=8; chat_box.offset_right=326; chat_box.offset_top=-270; chat_box.offset_bottom=-116; chat_box.add_theme_stylebox_override("panel",hud_style(Color(0.02,0.04,0.06,0.76))); chat_box.mouse_filter=Control.MOUSE_FILTER_PASS
	var v=VBoxContainer.new(); chat_box.add_child(v); chat_log=RichTextLabel.new(); v.add_child(chat_log); chat_log.bbcode_enabled=false; chat_log.scroll_following=true; chat_log.custom_minimum_size.y=108; chat_log.add_theme_font_size_override("normal_font_size",13); chat_log.mouse_filter=Control.MOUSE_FILTER_IGNORE
	chat_edit=LineEdit.new(); v.add_child(chat_edit); chat_edit.max_length=160; chat_edit.text_submitted.connect(submit_chat); chat_edit.hide(); chat_box.hide()
	ping_menu=preload("res://scripts/ping_wheel935.gd").new()
	hud.add_child(ping_menu)
	ping_menu.z_index=100
	ping_menu.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ping_menu.face=korean_font
	ping_menu.names=PING_NAMES
	ping_menu.colors=PING_COLORS
	ping_menu.hide()
	get_window().focus_exited.connect(ping_menu.hide)
	var col=bind_panel.get_child(0); var row=HBoxContainer.new(); col.add_child(row); col.move_child(row,col.get_child_count()-2); label(row,"커서 크기",14)
	var s=HSlider.new(); row.add_child(s); s.min_value=0.75; s.max_value=2; s.step=0.25; s.value=cursor_scale; s.custom_minimum_size.x=100; s.value_changed.connect(func(x):cursor_scale=x; setup_cursors())
	var opt=OptionButton.new(); row.add_child(opt); opt.add_item("판타지"); opt.add_item("클래식"); opt.select(cursor_skin); opt.item_selected.connect(func(i):cursor_skin=i; setup_cursors())
	cursor_dialog=FileDialog.new(); add_child(cursor_dialog); cursor_dialog.file_mode=FileDialog.FILE_MODE_OPEN_FILE; cursor_dialog.access=FileDialog.ACCESS_FILESYSTEM; cursor_dialog.filters=PackedStringArray(["*.png ; PNG"]); cursor_dialog.file_selected.connect(load_cursor_png); button(row,"PNG 커서",func():cursor_dialog.popup_centered_ratio(0.7)); button(row,"초기화",func():cursor_custom=null; DirAccess.remove_absolute("user://sol_custom_cursor.png"); setup_cursors())
	var stat_names=["공격력 · 평타와 물리 계수","주문력 · 마법 피해 및 회복 계수","방어력 · 물리 피해 감소","마법 저항력 · 마법 피해 감소","공격 속도 · 초당 공격 횟수","이동 속도 · 초당 이동 거리","치명타 확률 · 강화 기본 공격 확률","스킬 가속 · 재사용 대기시간 감소","물리 관통력 · 적 방어력 일부 무시","마법 관통력 · 적 마법 저항력 일부 무시"]
	var symbols=["M5 27L26 6L25 17L13 29Z M4 20L13 29","M16 3L20 12L29 16L20 20L16 29L12 20L3 16L12 12Z","M16 4L27 9V19Q25 27 16 30Q7 27 5 19V9Z","M16 4L27 9V19Q25 27 16 30Q7 27 5 19V9Z M16 9L22 17L16 23L10 17Z","M3 8L13 16L3 24M12 8L22 16L12 24M22 8L30 16L22 24","M4 25H27V29H4Z M7 5H18L16 16L26 20L27 25H5L9 16Z","M16 3V9M16 23V29M3 16H9M23 16H29M16 9A7 7 0 1 1 15.99 9Z","M16 5A11 11 0 1 1 15.99 5Z M16 9V17L23 21","M4 25L27 5M18 5H27V14M4 10L12 6V19L4 23","M16 3L28 16L16 29L4 16Z M4 27L28 5"]
	for i in range(compact_stats.size()):
		var r=compact_stats[i].get_parent(); r.tooltip_text=stat_names[i]; r.mouse_filter=Control.MOUSE_FILTER_PASS; r.get_child(0).texture=line_icon(symbols[i],Color("e8d5ab")); r.get_child(0).tooltip_text=stat_names[i]; compact_stats[i].tooltip_text=stat_names[i]

func line_icon(path:String,color:Color)->Texture2D:
	var im=Image.new(); im.load_svg_from_string("<svg xmlns='http://www.w3.org/2000/svg' width='32' height='32' viewBox='0 0 32 32'><path d='%s' fill='none' stroke='#%s' stroke-width='2.4' stroke-linecap='round' stroke-linejoin='round'/></svg>" %[path,color.to_html(false)]); return ImageTexture.create_from_image(im)

func _ready():
	var cfg=ConfigFile.new(); if cfg.load(cursor_cfg)==OK: cursor_scale=clampf(cfg.get_value("cursor","size",1.0),0.75,2.0); cursor_skin=clampi(cfg.get_value("cursor","skin",0),0,1)
	if FileAccess.file_exists("user://sol_custom_cursor.png"):
		var im=Image.load_from_file("user://sol_custom_cursor.png")
		if im!=null and not im.is_empty(): cursor_custom=ImageTexture.create_from_image(im)
	super._ready(); setup_cursors()
	for pair in [["M16 29Q2 26 8 15L13 4L15 15L21 9Q33 26 16 29Z",Color("ff8651")],["M5 8L16 22L27 8M5 17L16 30L27 17",Color("bf93e8")],["M16 4L27 9V20L16 30L5 20V9Z",Color("e8d997")],["M16 3V29M3 16H29M6 6L26 26M26 6L6 26",Color("ffe98e")],["M3 25L16 5L29 25M8 26L16 15L24 26",Color("7be4d0")],["M4 24L25 5M18 5H25V12M28 8L7 27M14 27H7V20",Color("bbd9f8")],["M4 13L16 25L28 13M4 4L16 16L28 4",Color("96dfff")]]: status_art.append(line_icon(pair[0],pair[1]))

func load_cursor_png(path:String):
	var im=Image.new(); if im.load(path)!=OK or im.is_empty(): return
	im.resize(32,32,Image.INTERPOLATE_LANCZOS); im.save_png("user://sol_custom_cursor.png"); cursor_custom=ImageTexture.create_from_image(im); setup_cursors()

func setup_cursors():
	cursor_images.clear(); cursor_kind=-1
	var colors=["f1d49b","ff6a65","83dfff","92f2b8","f5c65a"]
	for i in range(5):
		var col="#"+colors[i]; var shape="<path d='M4 2 L26 20 L15 21 L20 30 L15 32 L10 23 L4 28 Z'/>"
		if i==1: shape="<path d='M29 3L25 15 11 29 5 23 19 9Z M3 19L15 31'/>"
		elif i==2: shape="<circle cx='16' cy='16' r='10' fill='none'/><path d='M16 1V11M16 21V31M1 16H11M21 16H31'/>"
		elif i==3: shape="<path d='M12 4H20V12H28V20H20V28H12V20H4V12H12Z'/>"
		elif i==4: shape="<path d='M16 2L29 16 16 30 3 16Z'/><circle cx='16' cy='16' r='4' fill='#17263b'/>"
		var im=Image.new(); im.load_svg_from_string("<svg xmlns='http://www.w3.org/2000/svg' width='34' height='34' viewBox='0 0 34 34'><g fill='%s' stroke='#172334' stroke-width='%s' stroke-linejoin='round'>%s</g></svg>"%[col if cursor_skin==0 or i!=0 else "#ffffff","2",shape],cursor_scale)
		if i==0 and cursor_custom!=null: im=cursor_custom.get_image(); im.resize(int(32*cursor_scale),int(32*cursor_scale))
		cursor_images.append(ImageTexture.create_from_image(im))
	var cfg=ConfigFile.new(); cfg.set_value("cursor","size",cursor_scale); cfg.set_value("cursor","skin",cursor_skin); cfg.save(cursor_cfg)
	set_cursor_kind(0)

func set_cursor_kind(k:int):
	if cursor_kind==k or cursor_images.is_empty(): return
	cursor_kind=k; var tex=cursor_images[k]; Input.set_custom_mouse_cursor(tex,Input.CURSOR_ARROW,Vector2(2,2) if k<2 else tex.get_size()/2)

func submit_chat(s:String):
	chat_edit.clear(); chat_edit.release_focus(); chat_edit.hide(); chat_until=Time.get_ticks_msec()/1000.0+8
	if not s.strip_edges().is_empty(): send_action("chat",[chat_all,s.strip_edges().substr(0,160)])

func server_chat(u:Dictionary,all:bool,s:String):
	if match_time-chat_rates.get(u.id,-100.0)<0.65: return
	chat_rates[u.id]=match_time; s=s.replace("\n"," ").replace("\r"," ").substr(0,160); var line=("[전체] " if all else "[팀] ")+D.HEROES[u.hero].name+": "+s
	if all or u.team==local_team: receive_chat(line)
	if hosting:
		for v in units.values():
			if v.kind=="hero" and v.owner>1 and (all or v.team==u.team): receive_chat.rpc_id(v.owner,line)

@rpc("authority","call_remote","reliable")
func receive_chat(s:String):
	chat_log.append_text(s+"\n"); if chat_log.get_paragraph_count()>30: chat_log.remove_paragraph(0)
	chat_until=Time.get_ticks_msec()/1000.0+8; chat_box.show()

func server_ping(u:Dictionary,k:int,p:Vector3):
	if k<0 or k>=6 or match_time-ping_rates.get(u.id,-100.0)<0.65: return
	ping_rates[u.id]=match_time
	if u.team==local_team: receive_ping(k,p,u.hero)
	if hosting:
		for v in units.values():
			if v.kind=="hero" and v.owner>1 and v.team==u.team: receive_ping.rpc_id(v.owner,k,p,u.hero)

@rpc("authority","call_remote","reliable")
func receive_ping(k:int,p:Vector3,hero:int):
	var n=Node3D.new(); world.add_child(n); n.position=p; V.ring(n,Vector3(0,0.2,0),1.1,PING_COLORS[k],0.07); overlay_material(n)
	var l=Label3D.new(); n.add_child(l); l.text=PING_NAMES[k]; l.font=korean_font; l.font_size=40; l.pixel_size=0.014; l.billboard=BaseMaterial3D.BILLBOARD_ENABLED; l.no_depth_test=true; l.position.y=1.0; l.modulate=PING_COLORS[k]
	l.outline_size=9
	pings.append({"node":n,"pos":p,"kind":k,"life":1.35,"label":l})
	call("play_fx81","summon935_"+str(13+k),camera_focus,2)

func can_ping935():
	return playing and load_left<=0 and not ended and not shop.visible and not pause_panel.visible and not bind_panel.visible and units.has(local_id) and not chat_edit.has_focus()

func _input(event):
	if is_instance_valid(ping_menu) and ping_menu.visible:
		if not can_ping935(): ping_menu.hide()
		elif event is InputEventMouseMotion:
			ping_menu.choose(event.position)
			get_viewport().set_input_as_handled()
			return
		elif event is InputEventMouseButton or event is InputEventKey:
			if event is InputEventKey and not event.pressed and event.physical_keycode!=KEY_G and event.keycode!=KEY_G:
				super._input(event)
				return
			var key=0
			if event is InputEventKey: key=event.physical_keycode if event.physical_keycode!=0 else event.keycode
			if key==KEY_G and not event.pressed:
				ping_menu.hide()
				if ping_menu.selected>=0: send_action("ping",[ping_menu.selected,ping_pos])
			elif key==KEY_ESCAPE or event is InputEventMouseButton: ping_menu.hide()
			get_viewport().set_input_as_handled()
			return
	if playing and is_instance_valid(chat_edit) and chat_edit.has_focus():
		if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE: chat_edit.release_focus(); chat_edit.hide(); get_viewport().set_input_as_handled()
		return
	super._input(event)

func _unhandled_input(event):
	if playing and load_left<=0 and not ended and not shop.visible and not pause_panel.visible and not bind_panel.visible and units.has(local_id):
		if event is InputEventKey and event.pressed and not event.echo:
			var k=event.physical_keycode if event.physical_keycode!=0 else event.keycode
			if k==KEY_ENTER or k==KEY_KP_ENTER:
				chat_all=event.shift_pressed; chat_box.show(); chat_edit.show(); chat_edit.placeholder_text="전체 채팅" if chat_all else "팀 채팅"; chat_edit.grab_focus(); get_viewport().set_input_as_handled(); return
			if k==KEY_G and not k in keys:
				ping_pos=ground_point()
				if minimap.is_visible_in_tree() and minimap.get_global_rect().has_point(get_viewport().get_mouse_position()):
					ping_pos=minimap.map_world75(minimap.get_local_mouse_position())
				mouse_hold=false
				ping_menu.open_at(get_viewport().get_mouse_position())
				get_viewport().set_input_as_handled()
				return
			if k==KEY_V and not k in keys: send_action("ping",[3,ground_point()]); return
		if event is InputEventMouseButton and event.pressed and event.alt_pressed and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]: send_action("ping",[1 if event.button_index==MOUSE_BUTTON_RIGHT else 0,ground_point()]); get_viewport().set_input_as_handled(); return
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT and aim<0:
			var u=units[local_id]; var p=screen_target(u); var gate=portals[u.team].position
			if not u.dead and portal_access(u) and (ground_point().distance_to(gate)<2.0 or camera.unproject_position(gate+Vector3.UP*1.4).distance_to(event.position)<25): p=gate
			if not u.dead: mouse_hold=true; hold_timer=0.12; hold_point=ground_point(); var attacking=pick_enemy(u,p)!=0; move_mark.visible=not attacking; attack_mark.visible=attacking; send_action("move",p); cursor_marker.position=p; cursor_marker.show(); cursor_timer=0.5; get_viewport().set_input_as_handled(); return
	super._unhandled_input(event)

func _process(dt):
	super._process(dt)
	if ping_menu.visible and not can_ping935(): ping_menu.hide()
	if not playing or not units.has(local_id): set_cursor_kind(0); return
	var u=units[local_id]
	if not chat_edit.has_focus() and Time.get_ticks_msec()/1000.0>chat_until: chat_box.hide()
	var k=0
	if not shop.visible and not score.visible and not pause_panel.visible and not bind_panel.visible and not u.dead:
		if aim>=0: k=3 if aim<4 and AIM_KIND[u.hero][aim]=="target" and u.hero in [5,11] else 2
		elif pick_enemy(u,screen_target(u))!=0: k=1
		elif portal_access(u) and ground_point().distance_to(portals[u.team].position)<2: k=4
		else:
			for n in relic_nodes:
				if n.visible and ground_point().distance_to(n.position)<1.2: k=4; break
	set_cursor_kind(k)
	for i in range(pings.size()-1,-1,-1):
		pings[i].life-=dt
		if pings[i].life<=0: pings[i].node.queue_free(); pings.remove_at(i)
		else:
			var e=pings[i]
			var t=1.35-e.life
			var fade=smoothstep(0.,.28,e.life)
			e.node.scale=Vector3.ONE*(.52+.48*smoothstep(0.,.16,t)+.09*sin(13*t))*maxf(.03,fade)
			e.label.position.y=1.45+.36*exp(-4*t)*sin(t*16)
			e.label.modulate.a=fade

func clear_match():
	if is_instance_valid(ping_menu): ping_menu.hide()
	for p in pings: p.node.queue_free()
	pings.clear(); chat_rates.clear(); ping_rates.clear(); pending_casts.clear()
	if is_instance_valid(chat_box): chat_log.clear(); chat_edit.hide(); chat_box.hide()
	super.clear_match()
