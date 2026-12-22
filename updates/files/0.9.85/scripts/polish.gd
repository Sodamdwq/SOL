extends "res://scripts/combat.gd"

var brush_regions=[]
var brush_contours982=[]
var brush_models=[]
var lobby_roster:Label
var pick_spell_info:Label
var pick_skill_info:Label
var lobby_tick=0.0
var cast_preview_time=0.0
var last_preview=-1
var last_preview_point=Vector3.ZERO
var range_hold=false
var a_confirmed=false

func build_world():
	super.build_world()
	# Clear decorative obstacles and oversized ornaments from the playable lane.
	obstacles.clear()
	for n in arena.get_children():
		if not n is MeshInstance3D: continue
		var p=n.position
		var x=absf(p.x); var z=absf(p.z)
		if (absf(x-20)<1.7 and absf(z-6.5)<0.8) or (absf(x-49)<1.2 and absf(z-5.8)<0.6) or (absf(x-48.89)<0.6 and absf(z-6)<0.6) or (x>=28.9 and x<31 and absf(z-5.9)<0.3) or (x>=36 and x<=45 and absf(z-8.6)<0.3):
			arena.remove_child(n); n.queue_free()
		elif x<41 and z>=6.05 and z<7.65 and p.y>0.05 and (absf(x-38)<2 or absf(x-7)<2):
			arena.remove_child(n); n.queue_free()
	var random=RandomNumberGenerator.new(); random.seed=5107
	for side in [-1,1]:
		for x in [-48.0,-12.0,12.0,48.0]:
			var p=Vector3(x,0,side*7.4)
			brush_regions.append(Rect2(Vector2(p.x-3.0,p.z-1.25),Vector2(6,2.5)))
			var n=Node3D.new(); world.add_child(n); n.position=p; brush_models.append(n)
			V.box(n,Vector3(0,0.07,0),Vector3(6,0.07,2.5),Color("304c4a"))
			for j in range(44):
				var h=random.randf_range(0.45,1.12); var bx=random.randf_range(-2.85,2.85); var bz=random.randf_range(-1.10,1.10)
				var leaf=V.cylinder(n,Vector3(bx,h*0.5,bz),0.018,random.randf_range(0.08,0.19),h,Color("254b43").lerp(Color("62977e"),random.randf()),0,4)
				leaf.rotation.z=random.randf_range(-0.30,0.30)
			for j in range(7):
				V.ball(n,Vector3(-2.6+j*0.86,0.22,0.05),Vector3(0.95,0.48,0.88),Color("34594b"))
	# All aim indicators use unlit, depth-independent materials.
	for n in [aim_ring,target_ring,aim_line]: overlay_material(n)

func overlay_material(n:Node):
	if n is MeshInstance3D and n.material_override is StandardMaterial3D:
		var m=n.material_override.duplicate() as StandardMaterial3D
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; m.no_depth_test=true; m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; m.render_priority=100
		n.material_override=m; n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in n.get_children(): overlay_material(c)

func brush_index(p:Vector3)->int:
	for i in range(brush_regions.size()):
		if not brush_regions[i].has_point(Vector2(p.x,p.z)): continue
		if brush_contours982.size()!=brush_regions.size() or Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),brush_contours982[i]): return i
	return -1

func visible_to(v:Dictionary,t:int)->bool:
	if v.team==t or v.kind!="hero": return true
	var b=brush_index(v.pos)
	if b<0 or v.get("reveal_until",0.0)>match_time: return true
	for a in units.values():
		if a.team!=t or a.dead: continue
		if (a.kind=="hero" and brush_index(a.pos)==b) or (a.kind=="tower" and a.pos.distance_to(v.pos)<a["range"]): return true
	return false

func nearest(u:Dictionary,radius:float,heroes_only:bool=false,prefer_minion:bool=false)->int:
	var best=0; var dist=radius
	for v in units.values():
		if v.dead or snow_immune985(v) or v.team==u.team or (heroes_only and v.kind!="hero") or not sees972(u,v): continue
		if (v.kind=="core" and protected_core(v.team)) or protected_structure(v): continue
		var d=u.pos.distance_to(v.pos)+(3.0 if prefer_minion and v.kind=="hero" else 0.0)
		if d<dist: dist=d; best=v.id
	return best

func nearest_to_point(u:Dictionary,p:Vector3,r:float)->int:
	var best=0; var dist=2.2
	for v in units.values():
		if v.dead or snow_immune985(v) or v.team==u.team or v.kind!="hero" or v.pos.distance_to(u.pos)>r or not sees972(u,v): continue
		var d=v.pos.distance_to(p)
		if d<dist: dist=d; best=v.id
	return best

func apply_action(u:Dictionary,kind:String,value):
	super.apply_action(u,kind,value)
	if units.has(u.target) and not sees972(u,units[u.target]): u.target=0

func act_unit(u:Dictionary,dt:float):
	# Save the last actually visible point, never the hidden unit's new position.
	if units.has(u.target):
		var target=units[u.target]
		if not target.dead and sees972(u,target):
			if u.kind=="hero" and u.owner==0 and target.kind=="hero":
				u.seen978={"id":target.id,"p":target.pos,"time":match_time}
		elif not target.dead:
			var last=u.get("seen978",{})
			if u.kind=="hero" and u.owner==0 and last.get("id",0)==u.target:
				u.dest=last.p
			else: u.dest=u.pos
			u.target=0; cancel_attack(u)
	super.act_unit(u,dt)

func basic_attack(u:Dictionary,v:Dictionary):
	if not sees972(u,v): return
	# Actual basic attacks from cover expose the attacker briefly; merely casting
	# a ground-target spell does not expose a concealed champion.
	if u.kind=="hero" and brush_index(u.pos)>=0 and brush_index(u.pos)!=brush_index(v.pos):
		u.reveal_until=match_time+2.0
	super.basic_attack(u,v)

func cast(u:Dictionary,i:int,p:Vector3):
	if i<0 or i>5: return
	super.cast(u,i,p)

func unsafe_tower(u:Dictionary,p:Vector3)->Dictionary:
	for v in units.values():
		if v.kind!="tower" or v.dead or v.team==u.team or v.get("inhibitor",false) or p.distance_to(v.pos)>v["range"]+0.6: continue
		var cover=false
		for a in units.values():
			if a.team==u.team and not a.dead and a.kind in ["melee","caster","siege"] and a.pos.distance_to(v.pos)<v["range"]-0.4: cover=true; break
		if v.target==u.id or not cover: return v
	return {}

func hero_ai(u:Dictionary):
	if pending.has(u.id): return
	var enemy=nearest(u,16,true)
	var e=units.get(enemy,{})
	var danger=unsafe_tower(u,u.pos)
	if not danger.is_empty() or u.hp/u.maxhp<0.27:
		# Fight back with available ranged skills, shields and heals while disengaging.
		if not e.is_empty() and u.pos.distance_to(e.pos)<=RANGES[u.hero][0] and u.cd[0]<=0: cast(u,0,e.pos)
		if u.cd[1]<=0 and AIM_KIND[u.hero][1]=="self": cast(u,1,u.pos)
		for i in range(2):
			if u.cd[i+4]<=0 and u.spells[i] in [1,3,4,5]: cast(u,i+4,u.pos)
		if not danger.is_empty():
			var away=(u.pos-danger.pos).normalized()
			if away.length()<0.1: away=Vector3(-1 if u.team==0 else 1,0,0)
			u.dest=clamp_pos(danger.pos+away*(danger["range"]+2.1)); u.target=0; u.attack_move=false; return
		if not e.is_empty():
			u.dest=clamp_pos(u.pos+(u.pos-e.pos).normalized()*4.0); u.target=0; return
	if not e.is_empty() and not unsafe_tower(u,e.pos).is_empty():
		var dist=u.pos.distance_to(e.pos)
		# Poke from a safe position instead of standing still outside the tower.
		if u.cd[0]<=0 and dist<=RANGES[u.hero][0] and RANGES[u.hero][0]>4: cast(u,0,e.pos)
		if u.cd[3]<=0 and RANGES[u.hero][3]>6 and dist<=RANGES[u.hero][3] and e.hp/e.maxhp<0.65: cast(u,3,e.pos)
		if dist<=attack_distance(u,e) and u["range"]>3:
			u.target=e.id; u.dest=u.pos; return
		var farm=0; var best=12.0
		for v in units.values():
			if v.dead or v.team==u.team or v.kind not in ["melee","caster","siege"]: continue
			var d=u.pos.distance_to(v.pos)
			if d<best and (unsafe_tower(u,v.pos).is_empty() or d<=attack_distance(u,v)): best=d; farm=v.id
		if farm!=0: u.target=farm; return
		var side=1.0 if u.id%2==0 else -1.0
		if absf(u.pos.z)>7.5: side=-signf(u.pos.z)
		var rally=u.pos+Vector3(0,0,side*2.5)
		for a in units.values():
			if a.team==u.team and not a.dead and a.kind in ["melee","caster","siege"] and a.pos.distance_to(u.pos)<12 and (a.pos.x-u.pos.x)*(1 if u.team==0 else -1)>0:
				var p=a.pos+Vector3(-2.2 if u.team==0 else 2.2,0,side*0.8)
				if unsafe_tower(u,p).is_empty(): rally=p; break
		u.target=0; u.dest=clamp_pos(rally); return
	super.hero_ai(u)

func tower_ai(u:Dictionary):
	super.tower_ai(u)
	if u.get("inhibitor",false) or pending.has(u.id): return
	var best=0; var dist=INF
	for v in units.values():
		if v.dead or v.team==u.team or v.kind!="hero" or not sees972(u,v): continue
		if v.pos.distance_to(u.pos)>u["range"]: continue
		for a in units.values():
			if a.team==u.team and a.kind=="hero" and not a.dead and a.pos.distance_to(u.pos)<u["range"]+2 and v.last_hit==a.id and v.last_hit_time>match_time-2.0:
				var d=v.pos.distance_to(u.pos)
				if d<dist: best=v.id; dist=d
	if best!=0: u.target=best

func make_model(u:Dictionary)->Dictionary:
	var m=super.make_model(u)
	if tower_rings.has(u.id): overlay_material(tower_rings[u.id])
	return m

func build_ui():
	super.build_ui()
	var h=home.get_child(0)
	for c in menu.get_children():
		if c is ColorRect: c.color=Color(0.025,0.045,0.08,0.63)
	home.offset_left=-350; home.offset_right=350; home.offset_top=-264; home.offset_bottom=264
	var title=h.get_child(0); title.modulate=Color("e9cb8a")
	h.get_child(1).text="SODAM OF LEGEND  /  v0.5.0"
	var banner=label(h,"황혼의 경계  ·  단일 전장  ·  최대 5 대 5",19); banner.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; h.move_child(banner,2)
	var rule=HSeparator.new(); h.add_child(rule); h.move_child(rule,3)
	var hint=label(h,"코어를 파괴하라   /   캐릭터 12종   /   아이템 6칸",14); hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; hint.modulate=Color("9fb5cd")
	for panel in [home,setup,pick,loading]:
		var style=panel_style(Color("101d30")); style.border_color=Color("a18a61"); style.set_border_width_all(2); style.set_corner_radius_all(10); style.set_content_margin_all(16); panel.add_theme_stylebox_override("panel",style)
	var col=pick.get_child(0); lobby_roster=label(col,"",14); lobby_roster.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; col.move_child(lobby_roster,col.get_child_count()-2)
	var body=col.get_child(1); var left=body.get_child(0); var right=body.get_child(1)
	pick_spell_info=label(left,"",13); pick_spell_info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; pick_spell_info.modulate=Color("b3c8de")
	pick_skill_info=label(right,"",13); pick_skill_info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; pick_skill_info.modulate=Color("d5bc87")
	spell_d.item_selected.connect(func(_i): update_pick_info()); spell_f.item_selected.connect(func(_i): update_pick_info()); hero_select.item_selected.connect(func(_i): update_pick_info())
	update_pick_info()
	var text=label(setup.get_child(0),"코어 파괴 · 부활 가능 · 본진 추가 회복 없음",14); text.modulate=Color("a9c2d8")

func update_pick_info():
	if not is_instance_valid(pick_skill_info): return
	var h=hero_select.selected; var lines=[]
	for i in range(4): lines.append(ACTIONS[i]+"  "+COEFF[h][i])
	pick_skill_info.text="\n".join(lines)
	pick_spell_info.text="D  "+SPELL_DESC[spell_d.selected]+"\nF  "+SPELL_DESC[spell_f.selected]

func update_hero_preview(index:int=0):
	super.update_hero_preview(index); update_pick_info()

func open_pick():
	super.open_pick(); update_lobby(); update_pick_info()

func update_lobby():
	if not is_instance_valid(lobby_roster): return
	if not mode_online:
		lobby_roster.text="청팀 %d명  /  홍팀 %d명   ·   빈자리는 AI로 자동 배정" % [int(blue_select.value),int(red_select.value)]; return
	if not hosting: return
	var rows=[]
	for id in peers:
		var p=peers[id]; rows.append(("방장" if id==1 else "참가자 "+str(id))+" · "+D.HEROES[p.hero].name+" · "+("준비 완료" if ready_picks.has(id) else "선택 중"))
	var s="대기방  %d명  /  %d명\n%s" % [peers.size(),int(blue_select.value+red_select.value),"   |   ".join(rows)]
	lobby_roster.text=s
	lobby_state.rpc(s)

@rpc("authority","call_remote","reliable")
func lobby_state(s:String):
	if is_instance_valid(lobby_roster): lobby_roster.text=s

func _unhandled_input(event):
	if playing and load_left<=0 and not bind_panel.visible and not pause_panel.visible and not shop.visible:
		if event is InputEventKey and not event.echo:
			var k=event.physical_keycode if event.physical_keycode!=0 else event.keycode
			if k==keys[12]:
				range_hold=event.pressed
				if event.pressed: a_confirmed=false
				elif a_confirmed and aim==12: aim=-1
			if not event.pressed and aim>=0 and aim<6 and keys[aim]==k and aim_release:
				last_preview=aim; last_preview_point=ground_point(); cast_preview_time=0.12
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and aim>=0:
			if aim<6 and units.has(local_id):
				var u=units[local_id]; var i=aim
				if not (u.hero==3 and i<4) and (u.dead or u.cd[i]>0 or (i<4 and (u.mp<D.HEROES[u.hero].cost[i] or (i==3 and u.level<6)))): return
			last_preview=aim; last_preview_point=ground_point(); cast_preview_time=0.12
			if aim==12 and range_hold:
				a_confirmed=true; send_action("attackmove",last_preview_point); return
	super._unhandled_input(event)

func aim_update():
	var current=aim
	if aim<0 and cast_preview_time>0: aim=last_preview
	super.aim_update()
	aim=current
	if preview_shape.visible and preview_shape.get_meta("painted","")!=preview_key: overlay_material(preview_shape)
	if preview_shape.visible: preview_shape.set_meta("painted",preview_key)

func _process(dt):
	cast_preview_time=maxf(0,cast_preview_time-dt)
	super._process(dt)
	if not playing:
		lobby_tick-=dt
		if lobby_tick<=0 and pick.visible: lobby_tick=0.6; update_lobby()
		return
	if not units.has(local_id): return
	if is_instance_valid(minimap): minimap.queue_redraw()

func return_menu():
	range_hold=false; cast_preview_time=0; super.return_menu()
