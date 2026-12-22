extends "res://scripts/upgrade.gd"

const COEFF=[
 ["1타 35/53/71/89/107 + 공격력 55%, 2타 45/67/89/111/133 + 공격력 68% + 추가 체력 4%(최대 70). 2타 회복 25/35/45/55/65 + 추가 공격력 25%. 강화 2타 피해·각도 30% 증가, 방어력 25% 무시.","반격 45/67/89/111/133 + 공격력 62% × 1.5. 완벽한 패링 150% 및 보호막 80/95/110/125/140 + 추가 공격력 40%.","물리 피해 35/55/75/95/115 + 공격력 50% + 추가 공격력 14% (즉시 60%, 출혈 3회 40%). 첫 챔피언 기절 0.85초. 강화 재돌진 피해 140%, 기절 없음.","물리 피해 85/155/225 + 공격력 72%. 낙인 대상 각성 평타 25/35/45 + 공격력 15% 추가."],
 ["물리 피해 35/55/75/95/115 + 공격력 90% · 치명타 및 평타 적중 효과 미적용","초당 5/5.25/5.5/5.75/6발 고정 연사","0.46초 구르기 · 이동 종료 후 장전","대상별 첫 탄 물리 피해 180/310/440 + 공격력 115% · 같은 대상 추가 탄은 10% 피해"],
 ["횡베기 48/64/80/96/112 + 추가 방어력 65% · 찌르기 72/94/116/138/160 + 추가 공격력 85% + 추가 체력 3.5% + 챔피언이 잃은 체력 7%(최대 160) 물리 피해","보호막 70/95/120/145/170 + 최대 체력 9% · 충격파 물리 피해 48/65/82/99/116 + 추가 체력 3.5% · 1.25초 38% 둔화","물리 피해 58/75/92/109/126 + 추가 체력 4% · 양쪽 저항력 +16/20/24/28/32 · 공중에 뜸 0.85초","사거리 7.5 · 반경 7.0 · 물리 피해 165/245/325 + 추가 체력 4% · 대상 최대 체력의 1.5/2/2.5%씩 최대 4회 회복"],
 ["70~210 + 주문력 60% · 화상 10~30 + 주문력 10%","55~175 + 주문력 50%","50~170 + 주문력 40%","1/6/11/16레벨 자동 강화 · 40/35/30/25초"],
 ["물리 피해 45 + 공격력 115%","1.7초 피해 55% 감소 · 3.5초 가속","물리 피해 50 + 공격력 80% · 반경 1.8","물리 피해 140 + 공격력 170% + 대상 잃은 체력 13%"],
 ["마법 피해 68 + 주문력 78% + 레벨×4 · 둔화 1.2초","회복 95 + 주문력 55% + 레벨×5","보호막 100 + 주문력 60% + 레벨×4 · 가속 2.8초","회복 160 + 주문력 80% + 레벨×8 · 보호막 110 + 주문력 35% · 정화 · 마법 피해 100/140/180 + 주문력 35%"],
 ["물리 피해 65 + 공격력 70% + 추가 방어력 55% + 직격 챔피언이 잃은 체력 8%(최대 180) · 둔화 1.3초","보호막 200 + 최대 체력 13% · 4초","물리 피해 80 + 공격력 55% + 추가 체력 4% · 기절 0.9초 · 반경 2.6","마법 피해 140/190/240 + 주문력 60% + 추가 체력 5.5% · 기절 1.2초 · 끌어당김"],
 ["물리 피해 65 + 공격력 120% + 추가 체력 4%","물리 피해 55 + 공격력 90% · 둔화 2초","보호막 110 + 공격력 65% · 3초","9초 가속 · 최대 체력 22% 회복 · 물리 피해 100 + 공격력 130% + 추가 체력 5.5%"],
 ["물리 피해 48 + 공격력 100%","1.5초 피해 55% 감소 · 3초 가속","물리 피해 45 + 공격력 80% · 반경 2.2","마법 피해 155 + 공격력 160% + 주문력 70% + 표식 보너스"],
 ["마법 피해 75 + 주문력 74%","마법 피해 80 + 주문력 55% · 기절 0.85초","마법 피해 55 + 주문력 60% · 둔화 2.6초","마법 피해 180 + 주문력 105% · 외곽 피해 최대 30% 감소 · 회복 125 + 주문력 70%"],
 ["물리 피해 82 + 공격력 112%","물리 피해 65 + 공격력 40% · 기절 0.6초 · 둔화 1.5초","마우스 반대 방향으로 4.5 거리 후퇴","물리 피해 230 + 공격력 185% · 관통"],
 ["마법 피해 60 + 주문력 80% + 레벨×3 · 둔화 1.1초","회복 75 + 주문력 45% · 보호막 75 + 주문력 40%","마법 피해 65 + 주문력 70% + 레벨×2 · 기절 0.3초 · 밀쳐냄","보호막 180 + 주문력 70% · 5초 가속 · 마법 피해 100/140/180 + 주문력 35%"]]
const WIDTHS=[0.28,0.16,0.4,0.4,0.25,0.35,0.45,0.55,0.22,0.35,0.18,0.35]
const WINDUP=[0.24,0.20,0.29,0.25,0.19,0.25,0.31,0.30,0.18,0.27,0.34,0.23]
var pending={}
var shop_filter=-1
var shop_filters:HBoxContainer
var score_content:VBoxContainer
var score_signature=""
var score_live={}
var preview_shape:Node3D
var preview_key=""

func build_world():
	super.build_world()
	# A frozen stone bridge with separate rear platforms and original geometry.
	for ch in arena.get_children():
		if ch is MeshInstance3D and ch.material_override is StandardMaterial3D:
			var c=ch.material_override.albedo_color
			if absf(c.r-c.g)<0.17 and c.b<0.55 and c.g<0.58:
				ch.material_override=V.mat(c.lerp(Color("8397b2"),0.42))
	for side in [-1,1]:
		var x=side*54.9
		V.box(arena,Vector3(x,-0.8,0),Vector3(12,1.6,19),Color("42536b"))
		V.box(arena,Vector3(x,-0.09,0),Vector3(12,0.12,17.8),Color("8193a6"))
		for z in [-8.6,8.6]:
			V.box(arena,Vector3(x,0.5,z),Vector3(12,1,0.85),Color("63758b"))
			for px in [49,56,60]:
				V.cylinder(arena,Vector3(side*px,1.45,z),0.44,0.68,2.9,Color("64798d"),0,6)
				V.cylinder(arena,Vector3(side*px,3.1,z),0,0.56,0.7,Color("b3deed"),0.2,5)
		for z in [-5.9,5.9]:
			for j in range(4):
				V.cylinder(arena,Vector3(side*(29+j*0.55),0.5+j*0.12,z),0,0.38,1+j*0.24,Color("91bfdf"),0.12,5)
	relic_nodes[0].position=Vector3(-12,0,-6.0); relic_nodes[1].position=Vector3(12,0,6.0)
	for side in [-1,1]:
		var n=Node3D.new(); world.add_child(n); n.position=Vector3(side*31,0,-side*6.0)
		V.cylinder(n,Vector3(0,0.07,0),0.70,0.82,0.14,Color("334e4b"),0,12)
		V.cylinder(n,Vector3(0,0.53,0),0,0.29,0.64,Color("70cba2"),0.6,5)
		V.ring(n,Vector3(0,0.13,0),0.68,Color("85d5a7"),0.035); relic_nodes.append(n); relics.append(0.0)
	preview_shape=Node3D.new(); world.add_child(preview_shape); preview_shape.hide()

func clamp_pos(p:Vector3)->Vector3:
	return Vector3(clampf(p.x,-80,80),0,clampf(p.z,-10.2,10.2))

func in_base(u:Dictionary)->bool:
	return u.pos.x<-70 if u.team==0 else u.pos.x>70

func spawn_hero(t:int,slot:int,hero_index:int,owner:int,d:int,f:int)->Dictionary:
	var u=super.spawn_hero(t,slot,hero_index,owner,d,f)
	u.pos.x=-76 if t==0 else 76; u.dest=u.pos; u.cs=0
	return u

func respawn(u:Dictionary):
	super.respawn(u); u.pos.x=-76 if u.team==0 else 76; u.dest=u.pos; pending.erase(u.id); u.atk=0

func begin_match(c:Dictionary):
	super.begin_match(c)
	for t in [0,1]:
		spawn_structure(t,"tower",Vector3(-37.8 if t==0 else 37.8,0,0),1250)
		var u=units[next_id-1]; u.inhibitor=true; u["range"]=0; u.ad=0

func spawn_wave():
	var first=next_id
	super.spawn_wave()
	for id in range(first,next_id):
		var u=units[id]
		for v in units.values():
			if v.team!=u.team and v.get("inhibitor",false) and v.dead and u.kind=="siege":
				u.maxhp+=500; u.hp=u.maxhp; u.ad+=35; break

func protected_structure(v:Dictionary)->bool:
	if v.kind!="tower": return false
	var x=absf(v.pos.x)
	for a in units.values():
		if a.dead or a.team!=v.team or a.kind!="tower" or a.id==v.id: continue
		if absf(a.pos.x)<x-0.8: return true
	return false

func nearest(u:Dictionary,radius:float,heroes_only:bool=false,prefer_minion:bool=false)->int:
	var best=0; var dist=radius
	for v in units.values():
		if v.dead or v.team==u.team or (heroes_only and v.kind!="hero"): continue
		if (v.kind=="core" and protected_core(v.team)) or protected_structure(v): continue
		var d=u.pos.distance_to(v.pos)+(3.0 if prefer_minion and v.kind=="hero" else 0.0)
		if d<dist: dist=d; best=v.id
	return best

func radius(u:Dictionary)->float:
	if u.kind=="core": return 1.9
	if u.kind=="tower": return 1.25
	if u.kind=="hero": return 0.53*float(u.get("size979",1.))
	return 0.38 if u.kind!="siege" else 0.48

func blocked(u:Dictionary,p:Vector3,origin:Vector3)->bool:
	var r=radius(u)
	for o in obstacles:
		var extent=o.size+Vector2(r,r)
		if absf(p.x-o.pos.x)<extent.x and absf(p.z-o.pos.z)<extent.y: return true
	for v in units.values():
		if v.id==u.id or v.dead or (u.get("phase932",0.)>match_time and v.kind in ["melee","caster","siege"]) or (u.ghost and v.kind not in ["tower","core"]): continue
		var limit=r+radius(v)
		var d=p.distance_squared_to(v.pos)
		if d<limit*limit and d<=origin.distance_squared_to(v.pos)+0.00001: return true
	return false

func move_unit(u:Dictionary,goal:Vector3,dt:float):
	if u.speed<=0: return
	var delta=goal-u.pos; delta.y=0
	if delta.length()<0.10: return
	var speed=u.speed*move_slow923(u)*(1.30 if u.buff>0 else 1.0)
	var step=minf(delta.length(),speed*dt); var direction=delta.normalized()
	var side=float(u.get("avoid_side",1 if u.id%2==0 else -1))
	for angle in [0,32*side,60*side,88*side,115*side,145*side,-32*side,-60*side,-88*side,-115*side]:
		var p=clamp_pos(u.pos+direction.rotated(Vector3.UP,deg_to_rad(angle))*step)
		if p.distance_squared_to(u.pos)<0.000001 or blocked(u,p,u.pos): continue
		if u.kind=="hero" and u.owner==0:
			var tower=unsafe_tower(u,p)
			if not tower.is_empty() and p.distance_to(tower.pos)<u.pos.distance_to(tower.pos): continue
		var actual=p-u.pos; u.pos=p; u.moving=true; u.attack_anim=0; u.yaw=atan2(actual.x,actual.z)
		if angle!=0: u.avoid_side=1 if angle>0 else -1
		return

func minion_ai(u:Dictionary):
	if pending.has(u.id): return
	var target=nearest(u,8.2,false,true); u.target=target
	if target==0: u.dest=Vector3(65 if u.team==0 else -65,0,clampf(u.pos.z,-2.5,2.5))

func hero_ai(u:Dictionary):
	if pending.has(u.id): return
	super.hero_ai(u)

func tower_ai(u:Dictionary):
	if u.get("inhibitor",false): u.target=0; return
	if pending.has(u.id): return
	super.tower_ai(u)

func attack_distance(u:Dictionary,v:Dictionary)->float:
	var reach=float(u["range"])+radius(v)+(0.7 if u.hero==10 and not u.moving else 0.0)
	# Every attack on a firing turret must start inside its own targeting
	# circle. Keep the champion's full range against other targets.
	if v.kind=="tower" and not v.get("inhibitor",false) and not v.get("fountain",false) and v["range"]>0.:
		reach=minf(reach,maxf(0.,float(v["range"])-.30))
	return reach

func cancel_attack(u:Dictionary):
	if pending.has(u.id):
		pending.erase(u.id); u.attack_anim=0; u.atk=minf(u.atk,0.12)

func act_unit(u:Dictionary,dt:float):
	u.moving=false
	if u.get("inhibitor",false): return
	if pending.has(u.id):
		var a=pending[u.id]; a.time-=dt
		if a.time>0: return
		pending.erase(u.id)
		if units.has(a.target):
			var v=units[a.target]
			# Commit a started attack through normal target movement, but not a
			# blink far outside the leash, death or protected structures.
			var leash=0.02 if v.kind=="tower" and not v.get("inhibitor",false) else float(a.get("leash882",.65))
			if not v.dead and u.pos.distance_to(v.pos)<=attack_distance(u,v)+leash and not protected_structure(v) and not (v.kind=="core" and protected_core(v.team)):
				u.yaw=atan2(v.pos.x-u.pos.x,v.pos.z-u.pos.z)
				var remaining=u.atk
				var visual_remaining=float(u.attack_anim)
				basic_attack(u,v)
				u.atk=remaining
				u.attack_anim=visual_remaining if u.kind=="hero" and u.hero==0 else minf(0.16,remaining)
			elif not v.dead:
				# A genuinely escaped target should be pursued immediately;
				# do not consume a full attack period without a hit.
				u.atk=minf(u.atk,.10)
				u.attack_anim=0.0
		return
	if u.target!=0 and (not units.has(u.target) or units[u.target].dead): u.target=0
	if u.target!=0 and protected_structure(units[u.target]): u.target=0
	if u.attack_move and u.target==0: u.target=nearest(u,maxf(4.0,u["range"]+0.6))
	if u.target!=0:
		var v=units[u.target]
		if u.pos.distance_to(v.pos)<=attack_distance(u,v):
			u.yaw=atan2(v.pos.x-u.pos.x,v.pos.z-u.pos.z)
			if u.atk<=0 and not (v.kind=="core" and protected_core(v.team)):
				var period=1.0/maxf(0.1,u["as"]*kane_rate912(u))
				var wind=period*(WINDUP[u.hero] if u.kind=="hero" else 0.3)
				var leash=.65
				if u.kind=="hero":
					# Scale the grace by windup and expected target movement.
					# No extra range is granted when starting the attack.
					leash=clampf(.55+float(v.get("speed",0.0))*wind,1.05,2.60 if u["range"]<3.0 else 1.90)
				pending[u.id]={"target":v.id,"time":wind,"leash882":leash}; u.atk=period; u.attack_anim=wind+0.12
				if u.kind=="hero" and u.hero==0:
					u.akane_visual_attack_id867=int(u.get("akane_visual_attack_id867",0))+1
					u.akane_visual_attack_start867=match_time
					u.akane_visual_attack_duration867=wind+0.12
			return
		if u.speed>0: move_unit(u,v.pos,dt)
		return
	if u.speed>0: move_unit(u,u.dest,dt)

func simulate(dt:float):
	for id in pending.keys():
		if not units.has(id): pending.erase(id)
		elif units[id].dead or units[id].stun>0: cancel_attack(units[id])
	super.simulate(dt)

func apply_action(u:Dictionary,kind:String,value):
	var old_target=u.target
	super.apply_action(u,kind,value)
	if kind in ["move","attackmove","stop"] and (kind=="stop" or u.target!=old_target or u.target==0): cancel_attack(u)
	if u.target!=0 and units.has(u.target) and protected_structure(units[u.target]): u.target=0

func cast(u:Dictionary,i:int,p:Vector3):
	if i<0 or i>5: return
	var before=u.cd[i]
	super.cast(u,i,p)
	if before<=0 and u.cd[i]>0:
		var anim=u.attack_anim; cancel_attack(u); u.attack_anim=anim

func dash(u:Dictionary,p:Vector3,r:float):
	var start=u.pos; var delta=p-start
	u.phase932=match_time+.42
	if delta.length()<0.001: return
	var end=start+delta.normalized()*minf(r,delta.length())
	# Dashes may pass units but may not finish inside a wall or structure.
	for j in range(20,-1,-1):
		var q=clamp_pos(start.lerp(end,j/20.0))
		if not blocked(u,q,start): super.dash(u,q,r); return

func projectile(u:Dictionary,point:Vector3,raw:float,dtype:String,target:int=0,pierce:bool=false,speed:float=16.0,width:float=0.25,slow:float=0.0):
	var before=shots.size(); super.projectile(u,point,raw,dtype,target,pierce,speed,width,slow)
	if target==0 and shots.size()>before and vfx_skill>=0 and vfx_skill<4 and u.kind=="hero":
		shots[-1].life=maxf(0.05,(RANGES[u.hero][vfx_skill]-0.45)/speed)

func recalc(u:Dictionary,full:bool=false):
	super.recalc(u,full)
	u.armor_pen=12.0 if u.items[3]==4 else 0.0; u.magic_pen=12.0 if u.items[0]==5 else 0.0

func damage(id:int,src:int,raw:float,dtype:String):
	if not units.has(id): return
	var v=units[id]
	if protected_structure(v): return
	if not v.has("fortified933") and units.has(src) and dtype in ["physical","magic"]:
		var a=units[src]; var defense=v.armor if dtype=="physical" else v.mr
		var pen=a.get("armor_pen",0.0) if dtype=="physical" else a.get("magic_pen",0.0)
		raw*= (100.0+maxf(0,defense))/(100.0+maxf(0,defense-pen))
	super.damage(id,src,raw,dtype)

func kill(v:Dictionary,src:int):
	if not v.dead and v.kind in ["melee","caster","siege"] and units.has(src) and units[src].kind=="hero": units[src].cs=units[src].get("cs",0)+1
	pending.erase(v.id); super.kill(v,src)

func make_model(u:Dictionary)->Dictionary:
	var m=super.make_model(u)
	if u.get("inhibitor",false):
		m.body.hide(); V.cylinder(m.node,Vector3(0,0.3,0),1.25,1.5,0.6,Color("4c6178"),0,8); V.cylinder(m.node,Vector3(0,1.3,0),0,0.65,1.6,team_color(u.team),0.9,6)
	if u.kind=="hero": m.name_label.font_size=36; m.name_label.pixel_size=0.0085
	return m

func build_ui():
	super.build_ui()
	stat_label.get_parent().get_parent().offset_top=-208
	# Replace the old text-only scoreboard with aligned, two-team equipment rows.
	var old=score.get_child(0); score.remove_child(old); old.queue_free()
	score.offset_left=-535; score.offset_right=535; score.offset_top=-278; score.offset_bottom=278
	score_content=VBoxContainer.new(); score.add_child(score_content)
	shop_filters=HBoxContainer.new(); shop_rows.get_parent().get_parent().add_child(shop_filters); shop_rows.get_parent().get_parent().move_child(shop_filters,2)
	for i in range(-1,6):
		var b=button(shop_filters,"전체" if i<0 else D.SLOTS[i],func(): shop_recommended=false; shop_filter=i; refresh_shop()); b.size_flags_horizontal=Control.SIZE_EXPAND_FILL

func _input(event):
	super._input(event)
	if playing and load_left<=0 and bind_index<0 and not bind_panel.visible and not pause_panel.visible and event is InputEventKey:
		var k=event.physical_keycode if event.physical_keycode!=0 else event.keycode
		if k==keys[17]:
			score.visible=event.pressed
			if event.pressed: update_score()
			get_viewport().set_input_as_handled()

func score_cell(row:HBoxContainer,txt:String,w:float,c:Color=Color.WHITE)->Label:
	var l=label(row,txt,14); l.custom_minimum_size.x=w; l.modulate=c; l.clip_text=true; l.mouse_filter=Control.MOUSE_FILTER_PASS; l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; return l

func update_score():
	if not is_instance_valid(score_content): return
	var heroes=[]
	for u in units.values():
		if u.kind=="hero": heroes.append([u.id,u.hero,u.team,u.level,u.kills,u.deaths,u.assists,u.get("cs",0),u.items,u.dead,u.spells])
	var sig=str(heroes)+str(team_kills)
	if sig==score_signature:
		for id in score_live:
			if not units.has(id): continue
			var u=units[id]; var cells=score_live[id]
			cells[0].text=D.HEROES[u.hero].name+(" · %d초" % ceili(u.respawn) if u.dead else "")
			cells[1].text=str(int(u.gold))
		return
	score_signature=sig; score_live.clear()
	for ch in score_content.get_children(): score_content.remove_child(ch); ch.queue_free()
	label(score_content,"청팀 %d  :  %d 홍팀   ·   TAB을 떼면 닫기" % team_kills,22).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	for t in [0,1]:
		var hd=HBoxContainer.new(); score_content.add_child(hd)
		score_cell(hd,"청팀" if t==0 else "홍팀",150,team_color(t)); score_cell(hd,"레벨",44); score_cell(hd,"K / D / A",80); score_cell(hd,"CS",42); score_cell(hd,"스펠",105); score_cell(hd,"장착 장비  ·  무기 / 머리 / 몸통 / 팔 / 다리 / 장신구",435); score_cell(hd,"골드",75)
		for u in units.values():
			if u.kind!="hero" or u.team!=t: continue
			var panel=PanelContainer.new(); score_content.add_child(panel); panel.add_theme_stylebox_override("panel",panel_style(Color("1c303f") if u.id==local_id else Color("101c28")))
			var row=HBoxContainer.new(); panel.add_child(row); row.add_theme_constant_override("separation",4)
			var name=score_cell(row,D.HEROES[u.hero].name+ (" · %d초" % ceili(u.respawn) if u.dead else ""),150,D.HEROES[u.hero].color.lightened(0.4)); name.tooltip_text=D.HEROES[u.hero].role
			score_cell(row,str(u.level),44); score_cell(row,"%d / %d / %d" % [u.kills,u.deaths,u.assists],80); score_cell(row,str(u.get("cs",0)),42); score_cell(row,D.SPELLS[u.spells[0]]+" / "+D.SPELLS[u.spells[1]],105)
			for i in range(6):
				var it=u.items[i]; var col=Color("8695a5") if it<0 else Color("e8c486") if it>=4 else Color("c3b7ef") if it>=2 else Color.WHITE
				var icon=TextureRect.new(); icon.texture=glyph(str(i+1),col); icon.custom_minimum_size=Vector2(30,30); icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				var item_box=HBoxContainer.new(); item_box.custom_minimum_size.x=70; row.add_child(item_box); item_box.add_child(icon)
				var l=label(item_box,"—" if it<0 else D.ITEMS[i][it][0].left(4),12); l.modulate=col; l.clip_text=true; l.custom_minimum_size.x=33
				icon.mouse_filter=Control.MOUSE_FILTER_PASS; l.mouse_filter=Control.MOUSE_FILTER_PASS
				icon.tooltip_text=D.SLOTS[i] if it<0 else D.ITEMS[i][it][0]+"\n"+item_text(i,it); l.tooltip_text=icon.tooltip_text
			score_live[u.id]=[name,score_cell(row,str(int(u.gold)),75,Color("e6c47b"))]

func item_text(slot:int,j:int)->String:
	var s=super.item_text(slot,j)
	if slot==3 and j==4: s+="\n물리 관통력 +12 (적 방어력 12 무시)"
	if slot==0 and j==5: s+="\n마법 관통력 +12 (적 마법 저항력 12 무시)"
	return s

func refresh_shop():
	if is_instance_valid(shop_filters):
		shop_filters.visible=not shop_recommended
		for i in range(shop_filters.get_child_count()): shop_filters.get_child(i).modulate=Color("f1cf83") if i==shop_filter+1 else Color.WHITE
	if shop_recommended: super.refresh_shop(); return
	shop_tab.text="추천 장비 보기"
	for ch in shop_rows.get_children(): shop_rows.remove_child(ch); ch.queue_free()
	if not units.has(local_id): return
	var u=units[local_id]; label(shop_rows,"전체 장비 · %s · %d G" % ["모든 부위" if shop_filter<0 else D.SLOTS[shop_filter],int(u.gold)],20)
	for i in range(6):
		if shop_filter>=0 and i!=shop_filter: continue
		var h=HBoxContainer.new(); shop_rows.add_child(h); var l=label(h,D.SLOTS[i],18); l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var sell=button(h,"판매",func(): send_action("buy",[i,-1])); sell.disabled=u.items[i]<0 or (not u.dead and not in_base(u))
		var grid=GridContainer.new(); grid.columns=3; shop_rows.add_child(grid)
		for j in range(D.ITEMS[i].size()):
			var it=D.ITEMS[i][j]; var old=u.items[i]; var price=float(it[1])
			if old>=0: price-=D.ITEMS[i][old][1] if j>old and j%2==old%2 else floorf(D.ITEMS[i][old][1]*0.7)
			var b=button(grid,it[0]+("  · 장착 중" if old==j else "  · %d G" % int(price))+"\n"+item_text(i,j),func(): send_action("buy",[i,j])); b.custom_minimum_size=Vector2(284,85); b.add_theme_font_size_override("font_size",13); b.icon=glyph(str(i+1),Color("e6c17d") if j>=4 else Color("c3b7ef") if j>=2 else Color("b8cadc")); b.expand_icon=true; b.add_theme_constant_override("icon_max_width",30); b.disabled=old==j or u.gold<price or (not u.dead and not in_base(u)); b.tooltip_text=item_text(i,j)

func double_cd920(u:Dictionary)->float:
	return (D.HEROES[1].cd[0]-.5*maxi(0,skill_rank(u,0)-1))*100./(100.+u.haste)

func update_hud():
	super.update_hud()
	if not units.has(local_id): return
	var u=units[local_id]
	stat_label.text+="\n물리 관통 %.0f  마법 관통 %.0f" % [u.get("armor_pen",0),u.get("magic_pen",0)]
	stat_label.mouse_filter=Control.MOUSE_FILTER_PASS
	stat_label.tooltip_text="물리 관통력 %.0f / 마법 관통력 %.0f\n생명력 흡수 %.0f%% / 마법 흡혈 %.0f%%" % [u.get("armor_pen",0),u.get("magic_pen",0),u.lifesteal*100,u.drain*100]
	for i in range(4):
		if u.hero==2:
			var h=D.HEROES[2]
			var rank=skill_rank(u,i)
			var cd=(h.cd[i]-[.5,1.,1.,15.][i]*maxi(0,rank-1))*100./(100.+u.haste)
			skill_buttons[i].tooltip_text="%s · 레벨 %d\n%s\n%s\n마나 %d · 재사용 %.1f초"%[h.skills[i],rank,h.desc[i],COEFF[2][i],h.cost[i],cd]
			continue
		if u.hero==1 and i==0:
			skill_buttons[i].tooltip_text="더블 액션 · 레벨 %d\n%s\n%s\n사거리 11 · 마나 30\n재사용 6/5.5/5/4.5/4초 · 현재 %.2f초" % [skill_rank(u,0),D.HEROES[1].desc[0],COEFF[1][0],double_cd920(u)]
			continue
		skill_buttons[i].tooltip_text+="\n\n"+COEFF[u.hero][i]+"\n공격력/주문력 계수는 스킬 레벨에 따라 각각 5.5%%/6.5%% 증가합니다.\n현재 공격력 %.0f · 주문력 %.0f · 실제 재사용 %.1f초" % [u.ad,u.ap,D.HEROES[u.hero].cd[i]*100/(100+u.haste)]

func aim_update():
	super.aim_update()
	preview_shape.hide()
	if aim<0 or aim>=4 or not aim_ring.visible or not units.has(local_id): return
	var u=units[local_id]; var kind=AIM_KIND[u.hero][aim]; var r=RANGES[u.hero][aim]
	var enhanced=u.hero==3 and aim<3 and u.get("burst961",0.)>match_time
	if enhanced:
		r=[8.5,11.,9.][aim]
		aim_ring.scale=Vector3(r,1,r)
		if aim==0:
			aim_line.hide()
			target_ring.show()
			target_ring.position=u.pos.move_toward(ground_point(),r)
			target_ring.scale=Vector3(2.4,1,2.4)
			return
	if kind=="self" and r>0: aim_ring.scale=Vector3(r,1,r)
	if aim==2 and u.hero in [0,2,4,6,8]:
		var radii={0:2.0,2:2.5,4:1.8,6:2.6,8:2.2}; var ar=float(radii[u.hero]); target_ring.scale=Vector3(ar,1,ar)
	if kind not in ["cone","line"]: return
	var key=str(u.hero)+":"+str(aim)+str(enhanced)
	if key!=preview_key:
		preview_key=key
		preview_shape.scale=Vector3.ONE
		for ch in preview_shape.get_children(): preview_shape.remove_child(ch); ch.queue_free()
		var c=Color("8be5fa")
		if u.hero==2 and aim==0:
			for x in [-.65,.65]: V.box(preview_shape,Vector3(x,.19,r*.5),Vector3(.04,.03,r),Color("ffdd85"),.75)
			V.box(preview_shape,Vector3(0,.19,r),Vector3(1.3,.03,.04),Color("ffdd85"),.75)
			r=D.K_SWEEP925
		if kind=="cone":
			var angle=PI/2 if u.hero==2 else (1.318 if u.hero!=1 else PI/4)
			for j in range(18):
				var a=-angle+2*angle*j/18; var b=-angle+2*angle*(j+1)/18
				V.segment(preview_shape,Vector3(sin(a)*r,0.20,cos(a)*r),Vector3(sin(b)*r,0.20,cos(b)*r),0.025,0.025,c,0.6,4)
			for a in [-angle,angle]: V.segment(preview_shape,Vector3(0,0.20,0),Vector3(sin(a)*r,0.20,cos(a)*r),0.025,0.025,c,0.6,4)
		else:
			var w=(3.4 if aim==3 else .95) if u.hero==2 else WIDTHS[u.hero]
			if u.hero==3:
				w=([2.4,1.75,1.8] if enhanced else [.5,.75,1.65])[aim]
				V.box(preview_shape,Vector3(0,.20,r),Vector3(2.*w,.025,.042),c,.7)
			for x in [-w,w]: V.box(preview_shape,Vector3(x,0.20,r/2),Vector3(0.035,0.025,r),c,0.6)
	preview_shape.position=u.pos; var d=ground_point()-u.pos; preview_shape.rotation.y=atan2(d.x,d.z); preview_shape.show(); aim_line.hide()
	if u.hero==2:
		target_ring.hide()
		if aim==2:
			var length=minf(5.2,d.length())
			preview_shape.scale.z=length/5.2
			target_ring.position=u.pos+d.normalized()*length
			target_ring.scale=Vector3(.95,1.,.95)
			target_ring.show()
		else: preview_shape.scale.z=1.
		return
	if u.hero==1 and aim==2:
		var dir=Vector3(sin(u.yaw),0,cos(u.yaw)) if d.length_squared()<.001 else d.normalized()
		preview_shape.rotation.y=atan2(dir.x,dir.z)
		target_ring.position=kane_landing913(u,dir)
		target_ring.scale=Vector3(.5,1.,.5)
		target_ring.show()
		return
	if aim!=2 or u.hero not in [0,2,4,6,8]: target_ring.hide()

func _process(dt):
	super._process(dt)
	for id in tower_rings:
		if not units.has(id) or not units.has(local_id): tower_rings[id].hide(); continue
		var v=units[id]; var u=units[local_id]
		tower_rings[id].visible=not v.dead and not v.get("inhibitor",false) and not u.dead and v.pos.distance_to(u.pos)<v["range"]+3.0

@rpc("authority","call_remote","unreliable")
func skill_fx(hero:int,i:int,start:Vector3,end:Vector3,c:Color):
	var n=Node3D.new(); world.add_child(n); n.position=start
	var delta=end-start; var dir=delta.normalized() if delta.length()>0.01 else Vector3(1,0,0)
	var kind=AIM_KIND[hero][i]; var color=c.lightened(0.25); var reach=RANGES[hero][i]
	if kind=="cone":
		var spread=1.318 if hero!=1 else PI/4
		for j in range(14):
			var a=dir.rotated(Vector3.UP,-spread+2*spread*j/14); var b=dir.rotated(Vector3.UP,-spread+2*spread*(j+1)/14)
			V.segment(n,a*reach+Vector3(0,0.55,0),b*reach+Vector3(0,0.55,0),0.12,0.055,color,0.9,5)
		if hero==1:
			for a in [-PI/4,PI/4]: V.segment(n,Vector3(0,0.9,0),dir.rotated(Vector3.UP,a)*reach+Vector3(0,0.9,0),0.05,0.015,color,0.8,4)
	elif kind=="line":
		if i==2:
			for j in range(5): V.ball(n,delta*j/4.0+Vector3(0,0.65,0),Vector3(0.4,1.1,0.4),color.darkened(j*0.08),0.7)
		else:
			var w=WIDTHS[hero]; V.segment(n,Vector3(0,0.95,0),dir*minf(2.2,reach)+Vector3(0,0.95,0),w*0.75,0.02,color,0.8,5)
			V.ball(n,Vector3(0,0.95,0),Vector3(w*2.5,w*2.5,w*2.5),color.lightened(0.35),1.0)
	elif kind=="area":
		var r=float(AREA_RADII.get(str(hero)+":"+str(i),2.0))
		V.ring(n,delta+Vector3(0,0.16,0),r,color,0.075)
		for j in range(8 if hero==3 else 5):
			var a=TAU*j/(8 if hero==3 else 5); var h=1.4 if hero==3 else 0.8
			V.cylinder(n,delta+Vector3(cos(a)*r*0.8,h/2,sin(a)*r*0.8),0,0.26,h,Color("9ee5ff") if hero==3 and i==1 else color,0.65,5)
	elif kind=="target":
		V.ring(n,delta+Vector3(0,0.15,0),0.85,color,0.08)
		if delta.length()>0.1: V.segment(n,Vector3(0,0.8,0),delta+Vector3(0,0.8,0),0.05,0.02,color,0.6,5)
	else:
		var r=reach if reach>0 else 1.15
		V.ring(n,Vector3(0,0.17,0),r,color,0.07)
		if i==3:
			for j in range(10):
				var a=TAU*j/10; V.cylinder(n,Vector3(cos(a)*r*0.8,0.6,sin(a)*r*0.8),0.02,0.15,1.2,color,0.55,5)
		else: V.ball(n,Vector3(0,0.8,0),Vector3(2.0,2.1,2.0),Color(color.r,color.g,color.b,0.16),0.1)
	effects.append({"node":n,"life":0.36 if i!=3 else 0.56,"total":0.36 if i!=3 else 0.56})

func clear_match():
	pending.clear(); score_signature=""; score_live.clear(); super.clear_match()
	relics.resize(relic_nodes.size()); relics.fill(0.0)
