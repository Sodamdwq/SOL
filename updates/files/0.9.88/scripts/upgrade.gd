extends "res://scripts/main.gd"

const MAP_X=1.35
const MAP_Z=1.3
const ACTIONS=["Q","W","E","R","D","F","1","2","3","4","5","6","A","S","Y","SPACE","P","TAB","B"]
const DEFAULT_KEYS=[KEY_Q,KEY_W,KEY_E,KEY_R,KEY_D,KEY_F,KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_A,KEY_S,KEY_Y,KEY_SPACE,KEY_P,KEY_TAB,KEY_B]
const ACTION_NAMES=["Q 스킬","W 스킬","E 스킬","R 궁극기","D 공용 스킬","F 공용 스킬","아이템 1","아이템 2","아이템 3","아이템 4","아이템 5","아이템 6","공격 이동","정지","카메라 고정","내 캐릭터 보기","상점","전적","귀환"]
const RANGES=[[5.0,0,5.5,4.8],[11,0,5.6,20],[D.K_JAB925,3.5,5.2,7.5],[9.,10.,8.5,0.],[12,0,5,6],[10,7,7,6],[12,0,4.8,5],[3.5,9.5,3.7,3.7],[15,0,5.5,8],[10,7,6,5.2],[18,7,4.5,31],[12,7,3.5,6]]
const SPELL_RANGES=[4.5,5,5.5,0,0,0,5.5,13.5,6.0]
const SPELL_DESC=["커서 방향으로 최대 4.5 거리 즉시 순간이동","자신과 가까운 아군의 체력 회복","적에게 지속 고정 피해 및 회복 감소","자신에게 3초 보호막","기절·둔화·점화 해제","5초간 이동 속도 증가 및 미니언 통과","적의 피해와 이동 속도 감소","눈덩이를 13.5 거리까지 던져 처음 맞은 적에게 4초간 표식 부여. 다시 누르면 대상에게 날아가며 새 피해·방해 효과를 무시합니다. 기존 지속 피해와 디버프는 유지됩니다.","자신의 최대 마나 50%, 주변 아군 최대 마나 25% 회복"]
var keys=DEFAULT_KEYS.duplicate()
var modes=[0,0,0,0,0,0]
var bind_index=-1
var bind_buttons=[]
var bind_panel:Control
var home:Control
var setup:Control
var pick:Control
var loading:Control
var loading_rows:VBoxContainer
var loading_title:Label
var load_left=0.0
var load_refresh=0.0
var load_sync=0.0
var pick_status:Label
var host_start:Button
var ready_picks={}
var mode_online=false
var network_rows:VBoxContainer
var aim=-1
var aim_release=false
var aim_ring:Node3D
var target_ring:Node3D
var aim_line:Node3D
var tower_rings={}
var shop_recommended=true
const AIM_KIND=[["cone","self","line","self"],["line","self","line","cone"],["cone","self","line","area"],["line","line","line","self"],["line","self","line","target"],["line","target","target","self"],["line","self","line","self"],["cone","line","line","self"],["line","self","line","target"],["line","area","area","self"],["line","area","line","line"],["line","target","self","self"]]
const AREA_RADII={"2:3":D.K_BANNER930,"3:1":3.0,"3:3":4.5,"9:1":2.4,"9:2":2.8,"10:1":1.9}
var shop_tab:Button
var vfx_hero=-1
var vfx_skill=-1

func build_world():
	super.build_world()
	arena.scale=Vector3(MAP_X,1,MAP_Z)
	for o in obstacles:
		o.pos*=Vector3(MAP_X,1,MAP_Z); o.size*=Vector2(MAP_X,MAP_Z)
	for n in relic_nodes: n.reparent(world,true)
	aim_ring=Node3D.new(); world.add_child(aim_ring); V.ring(aim_ring,Vector3(0,0.17,0),1,Color("a5edff"),0.012); aim_ring.hide()
	target_ring=Node3D.new(); world.add_child(target_ring); V.ring(target_ring,Vector3(0,0.20,0),1,Color("f3d283"),0.025); target_ring.hide()
	aim_line=Node3D.new(); world.add_child(aim_line); V.box(aim_line,Vector3(0,0.19,0.5),Vector3(0.075,0.025,1),Color("a5edff"),0.4); aim_line.hide()

func update_camera(dt:float):
	if playing and units.has(local_id) and camera_lock:
		camera_focus=camera_focus.lerp(units[local_id].pos,minf(1,dt*10))
	elif playing and not camera_lock:
		var m=get_viewport().get_mouse_position(); var s=get_viewport().get_visible_rect().size
		var right=camera.global_transform.basis.x; right.y=0; right=right.normalized()
		var forward=-camera.global_transform.basis.z; forward.y=0; forward=forward.normalized()
		var shift=Vector3.ZERO
		if m.x<10: shift-=right
		if m.x>s.x-10: shift+=right
		if m.y<10: shift+=forward
		if m.y>s.y-10: shift-=forward
		camera_focus=clamp_pos(camera_focus+shift*dt*18)
	camera.position=camera_focus+Vector3(-16,24,25)
	camera.look_at(camera_focus,Vector3.UP)
	camera.size=lerpf(camera.size,camera_size,minf(1,dt*8))

func clamp_pos(p:Vector3)->Vector3:
	return Vector3(clampf(p.x,-70.2,70.2),0,clampf(p.z,-10.2,10.2))

func in_base(u:Dictionary)->bool:
	return u.pos.x < -58.05 if u.team==0 else u.pos.x>58.05

func spawn_hero(t:int,slot:int,hero_index:int,owner:int,d:int,f:int)->Dictionary:
	var u=super.spawn_hero(t,slot,hero_index,owner,d,f)
	u.pos*=Vector3(MAP_X,1,MAP_Z); u.dest=u.pos
	return u

func spawn_structure(t:int,kind:String,p:Vector3,hp:float):
	super.spawn_structure(t,kind,p*Vector3(MAP_X,1,MAP_Z),hp)

func spawn_wave():
	var first=next_id
	super.spawn_wave()
	for id in range(first,next_id):
		var u=units[id]; u.pos*=Vector3(MAP_X,1,MAP_Z); u.dest=u.pos

func respawn(u:Dictionary):
	super.respawn(u); u.pos*=Vector3(MAP_X,1,MAP_Z); u.dest=u.pos

func minion_ai(u:Dictionary):
	super.minion_ai(u)
	if u.target==0: u.dest.x=64.8 if u.team==0 else -64.8

func unsafe_tower(u:Dictionary,p:Vector3)->Dictionary:
	for v in units.values():
		if v.kind!="tower" or v.dead or v.get("inhibitor",false) or v.team==u.team or p.distance_to(v.pos)>v["range"]+0.9: continue
		var cover=false
		for a in units.values():
			if a.team==u.team and not a.dead and a.kind in ["melee","caster","siege"] and a.pos.distance_to(v.pos)<v["range"]-0.3: cover=true; break
		if not cover or v.target==u.id: return v
	return {}

func hero_ai(u:Dictionary):
	if u.gold>=350 and in_base(u):
		for i in range(6):
			var j=recommend(u.hero,i,u.items[i])
			if j!=u.items[i]: buy(u,i,j)
	var danger=unsafe_tower(u,u.pos)
	if not danger.is_empty():
		u.target=0; u.attack_move=false; u.retreat=false; u.dest=clamp_pos(danger.pos+(u.pos-danger.pos+Vector3(-0.01 if u.team==0 else 0.01,0,0)).normalized()*(danger["range"]+2.5)); return
	if u.hp/u.maxhp<0.24:
		var closest=nearest(u,6,true)
		for i in range(2):
			if u.spells[i]==1 and u.cd[i+4]<=0: cast(u,i+4,u.pos)
		if closest!=0:
			u.target=0; u.dest=clamp_pos(u.pos+(u.pos-units[closest].pos).normalized()*5); return
	# Do not let the old fountain-retreat behavior trap injured AI.
	u.retreat=false
	var enemy=nearest(u,11,true)
	if enemy!=0 and not unsafe_tower(u,units[enemy].pos).is_empty():
		u.target=0; u.dest=u.pos
	else:
		super.hero_ai(u)
	if u.retreat: u.retreat=false; u.dest=u.pos
	if u.target==0 and u.dest.x in [-48.0,48.0]: u.dest.x=64.8 if u.team==0 else -64.8
	var goal=units[u.target].pos if units.has(u.target) else u.dest
	var tower=unsafe_tower(u,goal)
	if not tower.is_empty():
		u.target=0; u.attack_move=false; u.dest=clamp_pos(tower.pos+Vector3(-1 if u.team==0 else 1,0,0)*(tower["range"]+2.0))

func move_unit(u:Dictionary,goal:Vector3,dt:float):
	if u.kind=="hero" and u.owner==0:
		var next=u.pos.move_toward(goal,u.speed*dt*1.3)
		var tower=unsafe_tower(u,next)
		if not tower.is_empty() and next.distance_to(tower.pos)<u.pos.distance_to(tower.pos): return
	super.move_unit(u,goal,dt)

func build_ui():
	super.build_ui()
	for ch in menu.get_children():
		if ch is PanelContainer: ch.hide()
	load_controls()
	home=centered_panel(menu,560,420)
	var h=VBoxContainer.new(); home.add_child(h); h.add_theme_constant_override("separation",14)
	label(h,"S O L",62).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label(h,"SODAM OF LEGEND  ·  황혼의 경계  /  v0.4.0",19).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label(h,"플레이할 모드를 선택하세요",16).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	button(h,"AI 대전  /  연습 및 사용자 설정",func(): open_setup(false)).custom_minimum_size.y=64
	button(h,"온라인 대전  /  친구와 직접 연결",func(): open_setup(true)).custom_minimum_size.y=64
	button(h,"환경 설정",func(): pause_panel.show())
	button(h,"게임 종료",func(): get_tree().quit())
	setup=centered_panel(menu,660,550)
	var s=VBoxContainer.new(); setup.add_child(s); s.add_theme_constant_override("separation",10)
	label(s,"경기 설정",28)
	blue_select=count_picker(s,"청팀 인원",3); red_select=count_picker(s,"홍팀 인원",3)
	diff_select=options(s,"AI 난이도",["초급","중급","상급","최상급"]); diff_select.select(1)
	team_select=options(s,"희망 팀",["청팀","홍팀","자동 배정"])
	network_rows=VBoxContainer.new(); s.add_child(network_rows)
	button(network_rows,"방 만들기",func(): host_game(); if hosting: enter_room937())
	var row=HBoxContainer.new(); network_rows.add_child(row)
	address_box=LineEdit.new(); address_box.text="127.0.0.1"; address_box.placeholder_text="방장 IP"; address_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL; row.add_child(address_box)
	button(row,"방 참가",join_game)
	var offline=button(s,"캐릭터 선택으로",open_pick); offline.name="OfflineNext"; offline.custom_minimum_size.y=45
	status=label(s,"",15); status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	button(s,"뒤로",return_menu); setup.hide()
	pick=centered_panel(menu,1060,650)
	var p=VBoxContainer.new(); pick.add_child(p)
	label(p,"캐릭터 및 공용 스킬 선택",28)
	var body=HBoxContainer.new(); p.add_child(body); body.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var left=VBoxContainer.new(); body.add_child(left); left.custom_minimum_size.x=315
	var names=[]
	for hero in D.HEROES: names.append(hero.name+" · "+hero.role)
	hero_select=options(left,"캐릭터",names); make_preview(left)
	var right=VBoxContainer.new(); body.add_child(right); right.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var roster=GridContainer.new(); roster.columns=3; right.add_child(roster)
	for i in range(D.HEROES.size()):
		var b=button(roster,D.HEROES[i].name+"\n"+D.HEROES[i].role,func(): hero_select.select(i); update_hero_preview()); b.custom_minimum_size=Vector2(170,45); b.modulate=D.HEROES[i].color.lightened(0.45)
	hero_detail=label(right,"",15); hero_detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	hero_select.item_selected.connect(update_hero_preview); update_hero_preview()
	spell_d=options(left,"D 공용 스킬",D.SPELLS); spell_f=options(left,"F 공용 스킬",D.SPELLS); spell_f.select(1)
	spell_d.item_selected.connect(func(i): if spell_f.selected==i: spell_f.select((i+1)%D.SPELLS.size()))
	spell_f.item_selected.connect(func(i): if spell_d.selected==i: spell_d.select((i+1)%D.SPELLS.size()))
	pick_status=label(p,"",15)
	var actions=HBoxContainer.new(); p.add_child(actions)
	button(actions,"선택 확정",confirm_pick).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	host_start=button(actions,"방장: 경기 시작",start_host_match); host_start.hide()
	button(actions,"뒤로",return_menu); pick.hide()
	loading=centered_panel(root,1060,610); var l=VBoxContainer.new(); loading.add_child(l)
	loading_title=label(l,"전장에 입장하는 중",30); loading_title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	loading_rows=VBoxContainer.new(); l.add_child(loading_rows); loading_rows.size_flags_vertical=Control.SIZE_EXPAND_FILL; loading.hide()
	var settings=pause_panel.get_child(0); button(settings,"키 지정 및 스킬 시전 방식",func(): pause_panel.hide(); bind_panel.show())
	build_bind_panel()
	var shop_header=shop.get_child(0).get_child(0)
	shop_tab=button(shop_header,"추천 장비",func(): shop_recommended=not shop_recommended; refresh_shop())

func open_setup(net:bool):
	mode_online=net; home.hide(); setup.show(); pick.hide(); network_rows.visible=net
	setup.find_child("OfflineNext",true,false).visible=not net
	status.text="방을 만들거나 친구의 IP로 참가하세요." if net else "팀 인원과 난이도를 정한 뒤 캐릭터를 선택하세요."

func enter_room937():
	pass

func open_pick():
	setup.hide(); home.hide(); pick.show(); host_start.visible=hosting
	pick_status.text="캐릭터와 공용 스킬 2개를 선택하세요."
	update_hero_preview()

func _connected():
	super._connected(); enter_room937()

func confirm_pick():
	if not mode_online: start_offline(); return
	if hosting:
		peers[1]=config(); ready_picks[1]=true
	else: submit_pick.rpc_id(1,config())
	pick_status.text="선택 확정 · 방장의 경기 시작을 기다리는 중"

@rpc("any_peer","call_remote","reliable")
func submit_pick(c:Dictionary):
	if not hosting or playing: return
	var id=multiplayer.get_remote_sender_id()
	if not peers.has(id): return
	peers[id]={"hero":clampi(int(c.get("hero",0)),0,11),"d":clampi(int(c.get("d",0)),0,9),"f":clampi(int(c.get("f",1)),0,9),"team":clampi(int(c.get("team",2)),0,2)}
	if peers[id].d==peers[id].f: peers[id].f=(peers[id].d+1)%10
	ready_picks[id]=true

func start_host_match():
	for id in peers:
		if not ready_picks.has(id): pick_status.text="모든 참가자가 선택을 확정해야 합니다."; return
	super.start_host_match()

func begin_match(c:Dictionary):
	super.begin_match(c)
	for t in [0,1]:
		for z in [-3.4,3.4]: spawn_structure(t,"tower",Vector3((-1 if t==0 else 1)*42,0,z),2200)
	show_loading()

@rpc("authority","call_remote","reliable")
func client_begin(id:int):
	super.client_begin(id); show_loading()

func show_loading():
	load_left=3.5; load_refresh=0; load_sync=0; loading.show(); hud.hide(); update_loading()

func update_loading():
	loading_title.text="전장 입장 준비 중  ·  %d%%" % int(clampf(1-load_left/3.5,0,1)*100)
	for ch in loading_rows.get_children(): loading_rows.remove_child(ch); ch.queue_free()
	for t in [0,1]:
		var title=label(loading_rows,"청팀" if t==0 else "홍팀",20); title.modulate=team_color(t)
		var row=HBoxContainer.new(); loading_rows.add_child(row)
		for u in units.values():
			if u.kind!="hero" or u.team!=t: continue
			var card=PanelContainer.new(); row.add_child(card); card.custom_minimum_size=Vector2(190,120); card.add_theme_stylebox_override("panel",panel_style(Color("182b3a")))
			var col=VBoxContainer.new(); card.add_child(col); label(col,D.HEROES[u.hero].name,21).modulate=D.HEROES[u.hero].color.lightened(0.5)
			label(col,D.HEROES[u.hero].role+" · "+("AI" if u.owner==0 else ("나" if u.id==local_id else "플레이어")),14)
			label(col,D.SPELLS[u.spells[0]]+" / "+D.SPELLS[u.spells[1]],14)

func _physics_process(dt):
	if load_left>0:
		if hosting:
			load_sync-=dt
			if load_sync<=0: load_sync=0.35; push_snapshot()
		return
	super._physics_process(dt)

func load_controls():
	var c=ConfigFile.new()
	if c.load("user://sol_controls.cfg")==OK:
		var saved=c.get_value("keys","bindings",DEFAULT_KEYS)
		var cast_modes=c.get_value("keys","modes",modes)
		if saved is Array and saved.size()==keys.size(): keys=saved.duplicate()
		elif saved is Array and saved.size()==keys.size()-1:
			keys=saved.duplicate()
			for candidate in [KEY_B,KEY_H,KEY_J,KEY_K,KEY_L,KEY_U]:
				if not candidate in keys:
					keys.append(candidate);break
		if cast_modes is Array and cast_modes.size()==6: modes=cast_modes.duplicate()

func save_controls():
	var c=ConfigFile.new(); c.set_value("keys","bindings",keys); c.set_value("keys","modes",modes); c.save("user://sol_controls.cfg")

func key_name(i:int)->String:
	return OS.get_keycode_string(keys[i])

func build_bind_panel():
	bind_panel=centered_panel(root,800,640); var col=VBoxContainer.new(); bind_panel.add_child(col)
	label(col,"키 지정 및 스킬 시전",25); label(col,"버튼을 클릭하고 원하는 키를 누르세요. ESC는 취소. 중복 키는 서로 교체됩니다.",14)
	var scroll=ScrollContainer.new(); col.add_child(scroll); scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var grid=GridContainer.new(); scroll.add_child(grid); grid.columns=2; grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	for i in range(keys.size()):
		var row=HBoxContainer.new(); grid.add_child(row); row.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		label(row,ACTION_NAMES[i],14).custom_minimum_size.x=105
		var b=button(row,key_name(i),func(): bind_index=i; refresh_keys()); b.custom_minimum_size.x=90; bind_buttons.append(b)
		if i<6:
			var o=OptionButton.new(); row.add_child(o); for_mode_options(o,i)
	button(col,"닫기 및 저장",func(): bind_index=-1; save_controls(); bind_panel.hide(); pause_panel.show()); bind_panel.hide()

func for_mode_options(o:OptionButton,i:int):
	for txt in ["즉시 시전","일반 시전","사거리 표시 후 시전"]: o.add_item(txt)
	o.select(clampi(int(modes[i]),0,2)); o.item_selected.connect(func(v): modes[i]=v; save_controls())

func refresh_keys():
	for i in range(bind_buttons.size()): bind_buttons[i].text="입력 대기" if i==bind_index else key_name(i)

func item_slot946(event:InputEventKey)->int:
	var k=event.physical_keycode if event.physical_keycode!=0 else event.keycode
	var action=keys.find(k)
	if action>=6 and action<12: return action-6
	if action!=-1: return -1
	var pad=[KEY_KP_1,KEY_KP_2,KEY_KP_3,KEY_KP_4,KEY_KP_5,KEY_KP_6].find(k)
	if pad>=0 and keys[6+pad]==DEFAULT_KEYS[6+pad]: return pad
	return -1

func use_item_hotkey946(slot:int):
	if not playing or ended or load_left>0 or not units.has(local_id): return
	if pause_panel.visible or bind_panel.visible or bind_index>=0: return
	var focus=get_viewport().gui_get_focus_owner()
	if focus is LineEdit or focus is TextEdit: return
	send_action("item",slot)

func _input(event):
	if playing and event is InputEventKey and event.pressed and not event.echo and bind_index<0 and not bind_panel.visible:
		var slot=item_slot946(event)
		var focus=get_viewport().gui_get_focus_owner()
		if slot>=0 and not (focus is LineEdit or focus is TextEdit):
			use_item_hotkey946(slot)
			get_viewport().set_input_as_handled()
			return
	if bind_index>=0 and event is InputEventKey and event.pressed and not event.echo:
		var k=event.physical_keycode if event.physical_keycode!=0 else event.keycode
		if k!=KEY_ESCAPE and k!=0:
			var previous=keys.find(k)
			if previous>=0: keys[previous]=keys[bind_index]
			keys[bind_index]=k; save_controls()
		bind_index=-1; refresh_keys(); get_viewport().set_input_as_handled()

func _unhandled_input(event):
	if not playing or load_left>0 or bind_panel.visible: return
	if event is InputEventKey:
		var k=event.physical_keycode if event.physical_keycode!=0 else event.keycode
		var i=keys.find(k)
		if not event.pressed:
			if i==aim and aim_release and i>=0 and i<6: send_action("cast",[i,ground_point()]); aim=-1
			return
		if event.echo: return
		if k==KEY_ESCAPE:
			if aim!=-1: aim=-1; return
			super._unhandled_input(event); return
		if pause_panel.visible: return
		if i>=0 and i<6:
			if modes[i]==0 and not event.shift_pressed: send_action("cast",[i,ground_point()]); aim=-1
			else: aim=i; aim_release=modes[i]==2 and not event.shift_pressed
		elif item_slot946(event)>=0: use_item_hotkey946(item_slot946(event))
		elif i==12: aim=12; aim_release=false
		elif i==13: aim=-1; send_action("stop",0)
		elif i==14: camera_lock=not camera_lock
		elif i==15: camera_lock=true
		elif i==16: toggle_shop()
		elif i==17: score.visible=not score.visible; update_score()
		elif i==18:
			aim=-1;send_action("recall986",1 if event.shift_pressed else 0)
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_LEFT and aim!=-1:
			if aim==12: send_action("attackmove",ground_point())
			else: send_action("cast",[aim,ground_point()])
			aim=-1; return
		if event.button_index==MOUSE_BUTTON_RIGHT and aim!=-1: aim=-1
		super._unhandled_input(event)

func aim_update():
	aim_ring.hide(); target_ring.hide(); aim_line.hide()
	if aim<0 or not units.has(local_id) or units[local_id].dead or shop.visible or pause_panel.visible or bind_panel.visible: return
	var u=units[local_id]; var r=0.0
	if aim==12: r=u["range"]+0.22
	elif aim<4: r=RANGES[u.hero][aim]
	else: r=SPELL_RANGES[u.spells[aim-4]]
	var kind="line"
	if aim<4: kind=AIM_KIND[u.hero][aim]
	elif aim>=4 and aim<6: kind="self" if r<=0 or u.spells[aim-4] in [1,8] else ("target" if u.spells[aim-4] in [2,6] else "line")
	if r<=0: r=1.0
	aim_ring.position=u.pos; aim_ring.scale=Vector3(r,1,r); aim_ring.show()
	if aim==12 or kind=="self": return
	var delta=ground_point()-u.pos; var p=u.pos+delta.normalized()*minf(delta.length(),r)
	if aim in [4,5] and u.spells[aim-4]==7:
		if u.mark_timer>0 and units.has(u.marked):
			p=units[u.marked].pos
			delta=p-u.pos
			aim_ring.hide()
		else: p=u.pos+delta.normalized()*r
	var area_r=float(AREA_RADII.get(str(u.hero)+":"+str(aim),0.65))
	target_ring.position=p; target_ring.scale=Vector3(area_r,1,area_r); target_ring.show()
	if delta.length()>0.1 and kind in ["line","cone"]:
		aim_line.position=u.pos; aim_line.rotation.y=atan2(delta.x,delta.z); aim_line.scale=Vector3(1,1,p.distance_to(u.pos)); aim_line.show()

func recommend(hero:int,slot:int,old:int)->int:
	var role=D.HEROES[hero].role
	var low=[0,1,0,0,0,0]; var high=[4,4,2,4,4,4]
	match role:
		"마법사": low=[1,0,1,1,0,1]; high=[5,2,3,3,5,2]
		"서포터": low=[1,0,0,1,0,0]; high=[3,2,2,3,2,2]
		"탱커": low=[0,1,0,0,1,0]; high=[2,3,4,0,3,5]
		"원거리 딜러": low=[0,0,0,0,0,0]; high=[4,4,2,2,2,4]
		"암살자": low=[0,1,0,0,0,0]; high=[4,4,2,4,5,4]
	# Each hero has its own preferred final equipment, not only a class template.
	var builds=[[4,4,2,4,5,4],[4,4,2,2,2,4],[2,3,4,0,3,5],[5,2,3,3,5,2],[4,4,2,4,5,4],[3,2,2,3,2,2],[2,3,4,0,3,5],[2,3,2,4,4,4],[4,4,2,5,5,4],[5,2,5,3,2,2],[4,4,2,4,2,4],[3,2,2,3,5,5]]
	high=builds[hero]
	if old<0: return low[slot]
	if old==high[slot] or high[slot]<2: return old
	if old<2 and high[slot]>=4: return 2+(high[slot]%2)
	return high[slot]

func item_text(slot:int,j:int)->String:
	var it=D.ITEMS[slot][j]
	var value="+%.0f%%" % (it[3]*100) if it[2]=="as" else ("+%.2f" % it[3] if it[2]=="speed" else "+%s" % str(it[3]))
	return "%s  %s\n%s" % [D.STAT_NAMES.get(it[2],it[2]),value,D.EFFECT_NAMES.get(it[4],"없음")]

func refresh_shop():
	if not shop_recommended:
		super.refresh_shop(); shop_tab.text="추천 장비 보기"
		for group in shop_rows.get_children():
			if group is VBoxContainer:
				var grid=group.get_child(1)
				var slot=group.get_index()-2
				if slot>=0 and slot<6:
					for j in range(grid.get_child_count()): grid.get_child(j).tooltip_text=item_text(slot,j)
		return
	shop_tab.text="전체 장비 보기"
	for ch in shop_rows.get_children(): shop_rows.remove_child(ch); ch.queue_free()
	if not units.has(local_id): return
	var u=units[local_id]; label(shop_rows,"%s 추천 빌드  ·  %d G" % [D.HEROES[u.hero].name,int(u.gold)],22)
	label(shop_rows,"역할과 현재 착용 장비를 기준으로 다음 장비를 추천합니다. 전체 장비 탭에서 직접 변경 가능.",14)
	var grid=GridContainer.new(); grid.columns=3; shop_rows.add_child(grid)
	for i in range(6):
		var j=recommend(u.hero,i,u.items[i]); var it=D.ITEMS[i][j]; var old=u.items[i]; var price=float(it[1])
		if old>=0: price-=D.ITEMS[i][old][1] if j>old and j%2==old%2 else floorf(D.ITEMS[i][old][1]*0.7)
		var card=PanelContainer.new(); grid.add_child(card); card.custom_minimum_size=Vector2(285,160); card.add_theme_stylebox_override("panel",panel_style())
		var c=VBoxContainer.new(); card.add_child(c); label(c,D.SLOTS[i],13).modulate=Color("a3b8cc"); label(c,it[0],19).modulate=Color("f1cf83")
		label(c,item_text(i,j),14); label(c,"현재: "+("없음" if old<0 else D.ITEMS[i][old][0]),13)
		var b=button(c,"착용 중" if old==j else "%d G · 구매" % int(price),func(): send_action("buy",[i,j])); b.disabled=old==j or u.gold<price or (not u.dead and not in_base(u))

func update_hud():
	super.update_hud()
	if not units.has(local_id): return
	var u=units[local_id]
	for i in range(6):
		var b=skill_buttons[i]
		if i>=4: b.tooltip_text=SPELL_DESC[u.spells[i-4]]+"\n"+b.tooltip_text
		else: b.tooltip_text=D.HEROES[u.hero].skills[i]+"\n"+b.tooltip_text+"\n사거리 %.1f" % RANGES[u.hero][i]

func make_model(u:Dictionary)->Dictionary:
	var m=super.make_model(u)
	if u.kind=="tower":
		var n=Node3D.new(); world.add_child(n); n.position=u.pos
		V.ring(n,Vector3(0,0.12,0),u["range"],team_color(u.team).darkened(0.1),0.038)
		tower_rings[u.id]=n
	if u.kind=="hero":
		m.name_label.outline_size=14; m.name_label.pixel_size=0.0105
	return m

func cast(u:Dictionary,i:int,p:Vector3):
	if i<0 or i>5: return
	if u.kind=="hero" and u.owner==0 and i==2 and not unsafe_tower(u,u.pos.move_toward(p,5.5)).is_empty(): return
	var before=u.cd[i]; var start=u.pos
	vfx_hero=u.hero; vfx_skill=i
	super.cast(u,i,p)
	if before<=0 and u.cd[i]>0 and i<4 and u.hero!=2:
		var color=D.HEROES[u.hero].color
		var dir=(p-start).normalized()
		if dir.length()<0.01: dir=Vector3(sin(u.yaw),0,cos(u.yaw))
		var end=start+dir*minf(RANGES[u.hero][i],start.distance_to(p))
		if u.pos.distance_to(start)>0.5: end=u.pos
		if RANGES[u.hero][i]<=0: end=start
		if hosting: skill_fx.rpc(u.hero,i,start,end,color)
		skill_fx(u.hero,i,start,end,color)
	vfx_hero=-1; vfx_skill=-1

@rpc("authority","call_remote","unreliable")
func skill_fx(hero:int,i:int,start:Vector3,end:Vector3,c:Color):
	var n=Node3D.new(); world.add_child(n); n.position=start
	var d=end-start; var length=d.length(); var color=c.lightened(0.22)
	match hero:
		0,7:
			var facing=atan2(d.x,d.z); var r=3.1 if i!=3 else 5.0
			for k in range(9):
				var a=facing-0.8+k*0.2; var b=a+0.17
				V.segment(n,Vector3(sin(a)*r,0.55,cos(a)*r),Vector3(sin(b)*r,0.55,cos(b)*r),0.10,0.06,color,0.8,5)
		1,10:
			if length>0.1:
				V.segment(n,Vector3(0,1.0,0),d+Vector3(0,1.0,0),0.06 if hero==1 else 0.15,0.025,color,0.9,5)
				V.ball(n,Vector3(0,1.0,0),Vector3(0.55,0.55,0.55),Color("fff0ae"),1.2)
		2,6:
			var r=2.2 if i!=3 else 4.8
			for k in range(8):
				var a=TAU*k/8; V.cylinder(n,Vector3(cos(a)*r,0.48,sin(a)*r),0.04,0.25,0.96,color,0.5,4)
			V.ring(n,Vector3(0,0.23,0),r,color,0.11)
		3,9:
			for k in range(6):
				var a=TAU*k/6; var p=d+Vector3(cos(a)*1.3,0.85,sin(a)*1.3)
				V.cylinder(n,p,0,0.26,1.7,Color("89dcff") if hero==3 and i==1 else color,0.8,4)
			V.ring(n,d+Vector3(0,0.19,0),2.1,color,0.07)
		4,8:
			for k in range(5):
				var p=d*k/4.0; V.ball(n,p+Vector3(0,0.55,0),Vector3(0.55,1.1,0.55),color.darkened(k*0.09),0.5)
		5,11:
			var r=1.3 if i!=3 else 5.5
			for k in range(6):
				var a=TAU*k/6; V.ball(n,Vector3(cos(a)*r,1.0,sin(a)*r),Vector3(0.28,0.6,0.28),color,0.8)
			V.ring(n,Vector3(0,0.26,0),r,color,0.09)
	effects.append({"node":n,"life":0.42 if i!=3 else 0.65,"total":0.42 if i!=3 else 0.65})

func apply_action(u:Dictionary,kind:String,value):
	super.apply_action(u,kind,value)
	if kind=="attackmove" and value is Vector3 and not u.dead:
		var closest=0; var distance=1.35
		for v in units.values():
			if v.team==u.team or v.dead or (v.kind=="core" and protected_core(v.team)): continue
			var d=v.pos.distance_to(value)
			if d<distance: distance=d; closest=v.id
		u.target=closest

func _process(dt):
	if load_left>0:
		load_left=maxf(0,load_left-dt); load_refresh-=dt
		if load_refresh<=0 or load_left<=0: load_refresh=0.25; update_loading()
		if load_left<=0: loading.hide(); hud.show()
	super._process(dt)
	aim_update()
	for id in tower_rings.keys():
		if not units.has(id) or units[id].dead: tower_rings[id].queue_free(); tower_rings.erase(id)
	if not playing and is_instance_valid(pick_status) and hosting and pick.visible: pick_status.text="선택 확정 %d / %d명" % [ready_picks.size(),peers.size()]

func clear_match():
	for n in tower_rings.values(): n.queue_free()
	tower_rings.clear(); aim=-1; load_left=0
	if is_instance_valid(loading): loading.hide()
	super.clear_match()

func return_menu():
	ready_picks.clear(); aim=-1; bind_panel.hide(); super.return_menu(); home.show(); setup.hide(); pick.hide(); loading.hide()
