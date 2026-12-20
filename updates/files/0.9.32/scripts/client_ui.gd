extends "res://scripts/season.gd"

const RELEASE="0.9.32"
const GOLD=Color("e9c98b")
const MUTED=Color("91a7bd")
var draft_cards:Array=[]
var draft_teams:Array=[]
var draft_name:Label
var draft_role:Label
var draft_skill_boxes:Array=[]
var draft_skill_lines:Array=[]
var draft_base:Label
var draft_lock:Button
var draft_search:LineEdit
var draft_filter:OptionButton
var draft_grid:GridContainer
var draft_full:Dictionary={}
var draft_counts=[3,3]
var draft_refresh_key=""
var old_pick:PanelContainer
var old_home:PanelContainer
var old_setup:PanelContainer
const SKIN_CONFIG884="user://sol_skins884.cfg"
const SKIN_NAMES884=["기본 아카네","혈월 아카네"]
var akane_skin884=0
var skin_preview_id884=0
var skin_shop884:PanelContainer
var skin_root884:Node3D
var skin_preview884:Dictionary={}
var skin_title884:Label
var skin_detail884:Label
var skin_apply884:Button
var skin_status884:Label
var skin_cards884:Array[Button]=[]
var skin_view884:SubViewport
var skin_shop_button884:Button

func stretch(c:Control):
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func panel_color(c:Color,edge:Color=Color("384c63"))->StyleBoxFlat:
	var s=panel_style(c); s.border_color=edge; s.set_border_width_all(1); s.set_corner_radius_all(3); s.set_content_margin_all(12); return s

func section(parent:Node, c:Color=Color("111e30"))->VBoxContainer:
	var p=PanelContainer.new(); parent.add_child(p); p.size_flags_horizontal=Control.SIZE_EXPAND_FILL; p.add_theme_stylebox_override("panel",panel_color(c)); var v=VBoxContainer.new(); p.add_child(v); v.add_theme_constant_override("separation",8); return v

func full_panel(parent:Control)->PanelContainer:
	var p=PanelContainer.new(); parent.add_child(p); stretch(p); p.add_theme_stylebox_override("panel",panel_color(Color("091321"),Color("7e6c4e"))); return p

func line(parent:Node,txt:String,sz:int=16,c:Color=Color.WHITE)->Label:
	var l=label(parent,txt,sz); l.modulate=c; return l

func grow(c:Control):
	c.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	c.size_flags_vertical=Control.SIZE_EXPAND_FILL

func title_bar(v:VBoxContainer,txt:String,sub:String,back:bool=true):
	var r=HBoxContainer.new(); v.add_child(r); r.add_theme_constant_override("separation",16)
	var brand=line(r,"S O L",31,GOLD); brand.custom_minimum_size.x=120
	var l=line(r,txt,24); l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	line(r,sub,14,MUTED)
	if back: button(r,"뒤로",return_menu).custom_minimum_size.x=82
	v.add_child(HSeparator.new())

func main_card(parent:Node,heading:String,desc:String,hero:int,net:bool):
	var p=PanelContainer.new(); parent.add_child(p); grow(p); p.add_theme_stylebox_override("panel",panel_color(Color("142338"),Color("64738a")))
	var v=VBoxContainer.new(); p.add_child(v); v.add_theme_constant_override("separation",9)
	var img=portrait(v,hero,120); img.size_flags_vertical=Control.SIZE_EXPAND_FILL; img.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED; img.custom_minimum_size=Vector2(0,235)
	line(v,heading,30,GOLD); var d=line(v,desc,16,MUTED); d.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var b=button(v,"플레이  ›",func(): open_setup(net)); b.custom_minimum_size.y=50

func build_ui():
	var cfg=ConfigFile.new()
	if cfg.load(SKIN_CONFIG884)==OK:
		akane_skin884=clampi(int(cfg.get_value("akane","selected",0)),0,1)
	super.build_ui()
	old_home=home; old_setup=setup; old_pick=pick
	old_home.hide(); old_setup.hide(); old_pick.hide()
	# The actual controls are reused so existing networking and settings keep working.
	home=full_panel(menu)
	var h=VBoxContainer.new(); home.add_child(h); h.add_theme_constant_override("separation",12)
	title_bar(h,"플레이","SODAM OF LEGEND  •  "+RELEASE,false)
	var hero_row=HBoxContainer.new(); h.add_child(hero_row); hero_row.size_flags_vertical=Control.SIZE_EXPAND_FILL; hero_row.add_theme_constant_override("separation",12)
	var modes=VBoxContainer.new(); hero_row.add_child(modes); modes.size_flags_horizontal=Control.SIZE_EXPAND_FILL; modes.size_flags_stretch_ratio=3.1
	line(modes,"황혼의 경계",38,GOLD); line(modes,"단일 전장  ·  코어 파괴  ·  팀당 1~5명",17,MUTED)
	var cards=HBoxContainer.new(); modes.add_child(cards); grow(cards); cards.add_theme_constant_override("separation",12)
	main_card(cards,"AI 대전","혼자 또는 AI와 함께 전투를 연습합니다.",0,false)
	main_card(cards,"온라인 대전","친구와 방을 만들고 함께 전장에 입장합니다.",8,true)
	var side=section(hero_row,Color("0e1928")); side.get_parent().custom_minimum_size.x=236; side.get_parent().size_flags_stretch_ratio=1.0
	line(side,"게임 정보",20,GOLD); line(side,"12명의 챔피언",17); line(side,"공용 6칸 · 개별 설계 아이템",17); line(side,"1~5명 사용자 설정",17); side.add_child(HSeparator.new())
	var spacer=Control.new(); side.add_child(spacer); spacer.size_flags_vertical=Control.SIZE_EXPAND_FILL
	skin_shop_button884=button(side,"스킨 상점",open_skin_shop884)
	skin_shop_button884.custom_minimum_size.y=46
	var qa_button=button(side,"애니메이션 검수",launch_animation_qa844)
	qa_button.custom_minimum_size.y=46
	qa_button.tooltip_text="아카네의 모션을 4개 시점에서 자동 검수하고 ZIP으로 저장합니다."
	qa_button.disabled=OS.get_name()!="Windows" or not FileAccess.file_exists("res://SOL_Animation_QA.ps1")
	button(side,"환경 설정",func(): pause_panel.show()).custom_minimum_size.y=46
	button(side,"게임 종료",func(): get_tree().quit()).custom_minimum_size.y=46
	line(h,"SOL  •  개발 버전 "+RELEASE+"   |   증강체 보류",13,MUTED)
	setup=full_panel(menu); var sv=VBoxContainer.new(); setup.add_child(sv); sv.add_theme_constant_override("separation",12)
	title_bar(sv,"사용자 설정 게임","황혼의 경계")
	var setupbody=HBoxContainer.new(); sv.add_child(setupbody); grow(setupbody); setupbody.add_theme_constant_override("separation",16)
	var setcol=section(setupbody); var rulecol=section(setupbody); setcol.get_parent().size_flags_stretch_ratio=1.6
	line(setcol,"경기 및 팀 설정",26,GOLD)
	for control in [blue_select,red_select,diff_select,team_select]: control.get_parent().reparent(setcol)
	network_rows.reparent(setcol); old_setup.find_child("OfflineNext",true,false).reparent(setcol); status.reparent(setcol); status.custom_minimum_size.y=50
	line(rulecol,"전장 규칙",26,GOLD); line(rulecol,"상대 코어 파괴 시 승리",19); line(rulecol,"미니언 · 포탑 · 억제기 · 전송 장치",15,MUTED); line(rulecol,"3레벨 시작 · 수동 스킬 강화",15,MUTED); line(rulecol,"공용 인벤토리 · 아이템 조합",15,MUTED)
	var im=portrait(rulecol,2,200); grow(im); im.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	setup.hide()
	pick=full_panel(menu); var pv=VBoxContainer.new(); pick.add_child(pv); pv.add_theme_constant_override("separation",8)
	title_bar(pv,"챔피언 선택","황혼의 경계   /   중복 선택 금지")
	# Keep the header, status and confirm footer outside the scrollable pick body.
	var pick_body_scroll=ScrollContainer.new()
	pv.add_child(pick_body_scroll); grow(pick_body_scroll)
	pick_body_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	pick_body_scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_AUTO
	var body=HBoxContainer.new(); pick_body_scroll.add_child(body); grow(body); body.add_theme_constant_override("separation",9)
	var left=section(body); left.get_parent().custom_minimum_size.x=202; left.get_parent().size_flags_stretch_ratio=0.85
	var middle=section(body,Color("0b1727")); middle.get_parent().size_flags_stretch_ratio=2.9
	var right=section(body); right.get_parent().custom_minimum_size.x=202; right.get_parent().size_flags_stretch_ratio=0.85
	for t in [0,1]:
		var col=left if t==0 else right; line(col,"청팀" if t==0 else "홍팀",23,Color("8ccaff") if t==0 else Color("ff9e9e")); var slots=[]
		for i in range(5):
			var slot=PanelContainer.new(); col.add_child(slot); slot.add_theme_stylebox_override("panel",panel_color(Color("132136"))); slot.custom_minimum_size.y=60
			var r=HBoxContainer.new(); slot.add_child(r); var pic=portrait(r,0,43); pic.texture=glyph("P",MUTED); var text=VBoxContainer.new(); r.add_child(text); grow(text); var a=line(text,"선택 대기",15); var b=line(text,"",12,MUTED); slots.append([slot,pic,a,b])
		draft_teams.append(slots)
	var top=HBoxContainer.new(); middle.add_child(top); top.add_theme_constant_override("separation",8)
	draft_filter=OptionButton.new(); top.add_child(draft_filter); for role in ["전체 역할","전사","탱커","암살자","마법사","원거리 딜러","서포터"]: draft_filter.add_item(role)
	draft_filter.item_selected.connect(func(_i): refresh_draft())
	draft_search=LineEdit.new(); top.add_child(draft_search); draft_search.placeholder_text="챔피언 검색"; draft_search.size_flags_horizontal=Control.SIZE_EXPAND_FILL; draft_search.text_changed.connect(func(_s): refresh_draft())
	draft_grid=GridContainer.new(); middle.add_child(draft_grid); draft_grid.columns=6; draft_grid.add_theme_constant_override("h_separation",6); draft_grid.add_theme_constant_override("v_separation",5)
	selection_buttons.clear()
	for i in range(D.HEROES.size()):
		var b=button(draft_grid,D.HEROES[i].name,func(): choose_draft(i)); b.icon=atlas(i); b.expand_icon=true; b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER; b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP; b.add_theme_constant_override("icon_max_width",62); b.custom_minimum_size=Vector2(82,86); b.size_flags_horizontal=Control.SIZE_EXPAND_FILL; b.tooltip_text=D.HEROES[i].role; selection_buttons.append(b)
	middle.add_child(HSeparator.new())
	# Long champion skill descriptions must not increase the panel minimum height.
	var detail_scroll=ScrollContainer.new()
	middle.add_child(detail_scroll); grow(detail_scroll)
	detail_scroll.custom_minimum_size.y=110
	detail_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	detail_scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_AUTO
	var detail=HBoxContainer.new(); detail_scroll.add_child(detail); grow(detail); detail.add_theme_constant_override("separation",10)
	pick_portrait=portrait(detail,0,122); pick_portrait.custom_minimum_size=Vector2(122,122); pick_portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var texts=VBoxContainer.new(); detail.add_child(texts); grow(texts); texts.add_theme_constant_override("separation",3); draft_name=line(texts,"",24,GOLD); draft_role=line(texts,"",13,MUTED)
	var skillrow=HBoxContainer.new(); texts.add_child(skillrow)
	for i in range(4):
		var b=button(skillrow,["Q","W","E","R"][i],func(): pass); b.custom_minimum_size=Vector2(57,42); b.focus_mode=Control.FOCUS_NONE; draft_skill_boxes.append(b)
	for i in range(4):
		var info=line(texts,"",12,MUTED); info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; draft_skill_lines.append(info)
	draft_base=line(texts,"",12,GOLD)
	var sp=HBoxContainer.new(); middle.add_child(sp); sp.add_theme_constant_override("separation",4)
	line(sp,"D",14,GOLD)
	pick_d_icon=portrait(sp,0,32); spell_d.reparent(sp); spell_d.custom_minimum_size.x=118
	line(sp,"F",14,GOLD); pick_f_icon=portrait(sp,1,32); spell_f.reparent(sp); spell_f.custom_minimum_size.x=118
	pick_status.reparent(pv); pick_status.custom_minimum_size.y=22; pick_status.modulate=MUTED
	var footer=HBoxContainer.new(); pv.add_child(footer); footer.add_theme_constant_override("separation",12)
	var notice=line(footer,"챔피언과 스펠을 선택한 뒤 확정하세요.",13,MUTED); notice.size_flags_horizontal=Control.SIZE_EXPAND_FILL; notice.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	draft_lock=button(footer,"선택 확정",confirm_pick); draft_lock.custom_minimum_size=Vector2(230,49); draft_lock.add_theme_color_override("font_color",GOLD)
	host_start.reparent(footer); host_start.custom_minimum_size=Vector2(150,49)
	pick.hide(); refresh_draft()
	build_skin_shop884()

func build_skin_shop884():
	skin_shop884=full_panel(menu)
	var v=VBoxContainer.new()
	skin_shop884.add_child(v)
	v.add_theme_constant_override("separation",12)
	var header=HBoxContainer.new()
	v.add_child(header)
	var title=line(header,"스킨 상점",32,GOLD)
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	line(header,"개발 버전 · 무료 체험",16,MUTED)
	button(header,"뒤로",close_skin_shop884).custom_minimum_size=Vector2(100,44)
	v.add_child(HSeparator.new())
	var row=HBoxContainer.new()
	v.add_child(row)
	grow(row)
	row.add_theme_constant_override("separation",16)
	var catalog=section(row,Color("101e2d"))
	catalog.get_parent().custom_minimum_size.x=285
	catalog.get_parent().size_flags_stretch_ratio=.75
	line(catalog,"아카네",24,GOLD)
	line(catalog,"보유 스킨 2종",14,MUTED)
	for i in range(2):
		var card=button(catalog,SKIN_NAMES884[i],func(): select_skin884(i))
		card.custom_minimum_size=Vector2(240,68)
		skin_cards884.append(card)
	var preview=section(row,Color("0b1727"))
	preview.get_parent().size_flags_stretch_ratio=2.5
	var sub=SubViewportContainer.new()
	preview.add_child(sub)
	grow(sub)
	sub.custom_minimum_size=Vector2(330,330)
	sub.stretch=true
	sub.mouse_filter=Control.MOUSE_FILTER_IGNORE
	skin_view884=SubViewport.new()
	sub.add_child(skin_view884)
	skin_view884.own_world_3d=true
	skin_view884.transparent_bg=true
	skin_view884.render_target_update_mode=SubViewport.UPDATE_DISABLED
	var env=WorldEnvironment.new()
	var e=Environment.new()
	e.background_mode=Environment.BG_COLOR
	e.background_color=Color("0e1928")
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("e3ebff")
	e.ambient_light_energy=.64
	env.environment=e
	skin_view884.add_child(env)
	var light=DirectionalLight3D.new()
	skin_view884.add_child(light)
	light.rotation_degrees=Vector3(-40,-25,0)
	light.light_energy=1.1
	var fill=DirectionalLight3D.new()
	skin_view884.add_child(fill)
	fill.rotation_degrees=Vector3(-25,140,0)
	fill.light_color=Color("9bbcff")
	fill.light_energy=.55
	var stage=Node3D.new()
	skin_view884.add_child(stage)
	V.cylinder(stage,Vector3(0,-.12,0),1.08,1.18,.23,Color("26384c"),0,32)
	V.ring(stage,Vector3(0,.02,0),1.02,Color("c7ad7b"),.022)
	skin_root884=Node3D.new()
	skin_view884.add_child(skin_root884)
	var cam=Camera3D.new()
	skin_view884.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=3.0
	cam.position=Vector3(0,1.8,5.5)
	cam.look_at(Vector3(0,1.13,0))
	cam.current=true
	var info_col=section(row,Color("101e2d"))
	info_col.get_parent().custom_minimum_size.x=245
	info_col.get_parent().size_flags_stretch_ratio=.75
	skin_title884=line(info_col,"",25,GOLD)
	skin_detail884=line(info_col,"",17)
	skin_detail884.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	skin_status884=line(info_col,"",14,MUTED)
	skin_status884.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var spacer=Control.new()
	info_col.add_child(spacer)
	spacer.size_flags_vertical=Control.SIZE_EXPAND_FILL
	skin_apply884=button(info_col,"장착",equip_skin884)
	skin_apply884.custom_minimum_size.y=48
	line(info_col,"모션 및 능력치 동일",13,MUTED)
	skin_shop884.hide()

func open_skin_shop884():
	if playing: return
	home.hide()
	skin_shop884.show()
	skin_view884.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	select_skin884(akane_skin884)

func close_skin_shop884():
	if is_instance_valid(skin_shop884): skin_shop884.hide()
	if is_instance_valid(skin_view884): skin_view884.render_target_update_mode=SubViewport.UPDATE_DISABLED
	home.show()

func select_skin884(i:int):
	skin_preview_id884=clampi(i,0,1)
	for child in skin_root884.get_children():
		skin_root884.remove_child(child)
		child.queue_free()
	skin_root884.rotation.y=-.40
	skin_preview884=V.hero(skin_root884,D.HEROES[0],BLUE)
	AKANE_RIG836.install836(skin_preview884)
	skin_preview884.akane_skin884=skin_preview_id884
	if skin_preview884.has("ring"): skin_preview884.ring.hide()
	refresh_skin_shop884()

func refresh_skin_shop884():
	if not is_instance_valid(skin_title884): return
	skin_title884.text=SKIN_NAMES884[skin_preview_id884]
	skin_detail884.text="은백색 포니테일 · 붉은 목도리 · 검은 민소매 겹옷" if skin_preview_id884==0 else "기존 텍스처 3D 모델 · 혈월 전투 의상"
	skin_apply884.disabled=akane_skin884==skin_preview_id884
	skin_apply884.text="장착 중" if skin_apply884.disabled else "장착"
	skin_status884.text="현재 장착: "+SKIN_NAMES884[akane_skin884]+"\n무료 보유 · 모든 전투 모션 공용"
	for i in range(skin_cards884.size()):
		skin_cards884[i].text=SKIN_NAMES884[i]+("  ✓" if i==akane_skin884 else "")
		skin_cards884[i].modulate=Color("ffdf9e") if i==skin_preview_id884 else Color.WHITE

func equip_skin884():
	akane_skin884=skin_preview_id884
	var cfg=ConfigFile.new()
	cfg.set_value("akane","selected",akane_skin884)
	cfg.save(SKIN_CONFIG884)
	refresh_skin_shop884()
	update_hero_preview()

func config()->Dictionary:
	var c=super.config()
	c.akane_skin884=akane_skin884
	return c

func spawn_hero(t:int,slot:int,hero_index:int,owner:int,d:int,f:int)->Dictionary:
	var u=super.spawn_hero(t,slot,hero_index,owner,d,f)
	if int(u.hero)==0:
		u.akane_skin884=akane_skin884 if owner==1 else clampi(int(peers.get(owner,{}).get("akane_skin884",0)),0,1)
	return u

func make_model(u:Dictionary)->Dictionary:
	var m=super.make_model(u)
	if u.kind=="hero" and int(u.hero)==0 and not u.get("practice_dummy87",false):
		m.akane_skin884=clampi(int(u.get("akane_skin884",0)),0,1)
	return m

func update_hero_preview(index:int=0):
	super.update_hero_preview(index)
	if preview_model.has("rig836"): preview_model.akane_skin884=akane_skin884

func _process(dt):
	super._process(dt)
	if not playing and is_instance_valid(skin_shop884) and skin_shop884.visible and skin_preview884.has("rig836"):
		skin_root884.rotation.y+=dt*.38
		AKANE_RIG836.pose836(skin_preview884,{},Time.get_ticks_msec()*.001,dt)
		AKANE_MESH837.update837(skin_preview884)

var qa_pid844=-1

func launch_animation_qa844():
	if qa_pid844>0 and OS.is_process_running(qa_pid844): return
	var path=ProjectSettings.globalize_path("res://SOL_Animation_QA.ps1")
	if OS.get_name()!="Windows" or not FileAccess.file_exists(path): return
	qa_pid844=OS.create_process("powershell.exe",PackedStringArray(["-NoProfile","-ExecutionPolicy","Bypass","-File",path,"-SkipImport"]),true)
	if qa_pid844<0: push_warning("SOL animation QA launcher could not start.")

func choose_draft(i:int):
	if pick_locked or i in locked_draft.values(): return
	hero_select.select(i); update_hero_preview(); refresh_draft()

func refresh_draft():
	if not is_instance_valid(draft_name): return
	var h=hero_select.selected; var d=D.HEROES[h]
	draft_name.text=d.name; draft_role.text=d.role+"  ·  "+D.PASSIVES[h]; draft_role.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	for i in range(selection_buttons.size()):
		var b=selection_buttons[i]; var taken=i in locked_draft.values(); var filter=draft_filter.selected
		b.visible=(filter==0 or draft_filter.get_item_text(filter) in D.HEROES[i].get("roles",[D.HEROES[i].role])) and (draft_search.text.is_empty() or D.HEROES[i].name.contains(draft_search.text))
		b.disabled=pick_locked or taken; b.modulate=Color("697481") if taken else Color.WHITE
		var st=panel_color(Color("263246") if i==h else Color("142033"),GOLD if i==h else Color("354c64")); st.set_content_margin_all(3); b.add_theme_stylebox_override("normal",st)
	for i in range(4):
		var b=draft_skill_boxes[i]; decorate_button(b,ability_icon(h,i),34); b.tooltip_text=["Q","W","E","R"][i]+" · "+d.skills[i]+"\n"+d.desc[i]+"\n"+COEFF[h][i]+"\n재사용 %.1f초 · 사거리 %.1f" % [d.cd[i],RANGES[h][i]]
	for i in range(4): draft_skill_lines[i].text=["Q","W","E","R"][i]+"  "+d.skills[i]+"  ·  "+d.desc[i]
	draft_base.text="체력 %d   공격력 %d   사거리 %.1f" % [d.hp,d.ad,d["range"]]
	pick_portrait.texture=atlas(h); pick_d_icon.texture=spell_icon(spell_d.selected); pick_f_icon.texture=spell_icon(spell_f.selected)
	if is_instance_valid(draft_lock): draft_lock.disabled=pick_locked or h in locked_draft.values(); draft_lock.text="선택 완료" if pick_locked else "선택 확정"
	refresh_team_slots()

func update_pick_info():
	super.update_pick_info(); refresh_draft()

func open_pick():
	draft_counts=[int(blue_select.value),int(red_select.value)]; draft_full.clear(); draft_refresh_key=""
	super.open_pick(); refresh_draft()

func refresh_team_slots():
	if draft_teams.size()!=2: return
	var roster=[]; var me=multiplayer.get_unique_id() if online else 1; var counts=draft_counts.duplicate()
	if not mode_online: roster=[{"id":me,"hero":hero_select.selected,"team":team_select.selected,"ready":pick_locked}]
	elif hosting:
		counts=[int(blue_select.value),int(red_select.value)]
		var ids=peers.keys(); ids.sort()
		for id in ids:
			var p=peers[id]; roster.append({"id":id,"hero":p.hero if ready_picks.has(id) else (hero_select.selected if id==me else -1),"team":p.team,"ready":ready_picks.has(id)})
	else: roster=draft_full.get("players",[]); counts=draft_full.get("counts",counts)
	var teams=[[],[]]
	for r in roster:
		var t=0 if teams[0].size()<counts[0] and (teams[0].size()<=teams[1].size() or teams[1].size()>=counts[1]) else 1
		if r.team in [0,1] and teams[r.team].size()<counts[r.team]: t=r.team
		teams[t].append(r)
	for t in [0,1]:
		for i in range(5):
			var slot=draft_teams[t][i]; slot[0].visible=i<counts[t]
			if i>=counts[t]: continue
			if i<teams[t].size():
				var p=teams[t][i]; var hero=hero_select.selected if p.id==me and not p.ready else int(p.hero); slot[1].texture=atlas(hero) if hero>=0 else glyph("P",MUTED); slot[2].text=D.HEROES[hero].name if hero>=0 else "선택 중"; slot[3].text=("나" if p.id==me else "참가자")+" · "+("확정" if p.ready else "선택 중")
			else: slot[1].texture=glyph("P",MUTED); slot[2].text="AI 배정 예정"; slot[3].text="확정 후 중복 없이 배정"

func send_draft_state():
	super.send_draft_state()
	if not hosting or not online: return
	var players=[]; var ids=peers.keys(); ids.sort()
	for id in ids:
		var p=peers[id]; players.append({"id":id,"hero":p.hero if ready_picks.has(id) else -1,"team":p.team,"ready":ready_picks.has(id)})
	var data={"players":players,"counts":[int(blue_select.value),int(red_select.value)]}
	if str(data)!=draft_refresh_key: draft_refresh_key=str(data); full_draft_state.rpc(data)
	refresh_team_slots()

@rpc("authority","call_remote","reliable")
func full_draft_state(data:Dictionary):
	draft_full=data; refresh_team_slots()

func return_menu():
	if is_instance_valid(skin_shop884): skin_shop884.hide()
	if is_instance_valid(skin_view884): skin_view884.render_target_update_mode=SubViewport.UPDATE_DISABLED
	super.return_menu(); draft_full.clear(); draft_refresh_key=""; refresh_draft()

func parent_item(index:int)->int:
	if index>=10 and index<14: return [8,9,6,7][index-10]
	return super.parent_item(index)

func recommend(hero:int,slot:int,old:int)->int:
	if old in [8,9,6,7]: return {8:10,9:11,6:12,7:13}[old]
	if old>=10: return old
	return super.recommend(hero,slot,old)

func hero_ai(u:Dictionary):
	if u.get("portal_until",0.0)>match_time:
		u.target=0; u.dest=u.pos; return
	if pending.has(u.id): return
	var side=1.0 if u.team==0 else -1.0
	var danger=unsafe_tower(u,u.pos)
	if not danger.is_empty():
		super.hero_ai(u); return
	var ratio=u.hp/u.maxhp
	# Enchanters actively heal/protect a threatened teammate instead of casting on enemies.
	if u.hero in [5,11]:
		var friend:Dictionary={}; var low=0.72
		for a in units.values():
			if a.kind=="hero" and a.team==u.team and not a.dead and a.pos.distance_to(u.pos)<6.5 and a.hp/a.maxhp<low:
				friend=a; low=a.hp/a.maxhp
		if not friend.is_empty():
			if u.cd[1]<=0: cast(u,1,friend.pos)
			if u.hero==5 and u.cd[2]<=0 and low<0.5: cast(u,2,friend.pos)
			if u.cd[3]<=0 and low<0.3 and u.pos.distance_to(friend.pos)<5.0: cast(u,3,friend.pos)
	# A safe last hit is preferred over endlessly waiting for an enemy outside tower range.
	var last_hit:Dictionary={}; var safe_minion:Dictionary={}; var threat=nearest(u,7.5,true)
	var best=INF; var near_best=INF
	for v in units.values():
		if v.dead or v.team==u.team or v.kind not in ["melee","caster","siege"]: continue
		var dist=u.pos.distance_to(v.pos)
		if dist>15.5: continue
		var ar=attack_distance(u,v)
		var goal=u.pos.move_toward(v.pos,maxf(0,dist-ar+0.18))
		if not unsafe_tower(u,goal).is_empty(): continue
		var estimate=u.ad*100.0/(100.0+v.armor)
		if dist<=ar+0.1 and v.hp<=estimate*1.1 and dist<best: last_hit=v; best=dist
		if dist<near_best: safe_minion=v; near_best=dist
	if ratio>0.27 and not last_hit.is_empty():
		u.target=last_hit.id; u.attack_move=false; return
	if ratio>0.36 and not safe_minion.is_empty() and (threat==0 or not unsafe_tower(u,units[threat].pos).is_empty()):
		u.target=safe_minion.id; u.attack_move=false; return
	super.hero_ai(u)
	# Push out of the rear platform when no enemy is available; favor the portal on respawn.
	if in_base(u) and u.target==0 and u.hp/u.maxhp>0.5 and u.pos.distance_to(portals[u.team].position)<5.0:
		if u.portal_until<=0 and portal_destination(u.team).distance_to(u.pos)>12.0:
			apply_action(u,"move",portals[u.team].position)
	elif u.target==0 and u.dest.distance_to(u.pos)<0.6 and ratio>0.4:
		var goal=clamp_pos(u.pos+Vector3(side*4.0,0,0))
		if unsafe_tower(u,goal).is_empty(): u.dest=goal

func build_world():
	super.build_world()
	# Rectangular reveal volumes and grass use the same bounds, including the visible ground border.
	for n in brush_models: n.queue_free()
	brush_models.clear()
	var rng2=RandomNumberGenerator.new(); rng2.seed=6140
	var leaf=SurfaceTool.new(); leaf.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in [Vector3(-0.13,0,0),Vector3(0.13,0,0),Vector3(0.045,0.63,0.08),Vector3(-0.13,0,0),Vector3(0.045,0.63,0.08),Vector3(-0.065,0.57,0.08),Vector3(-0.065,0.57,0.08),Vector3(0.045,0.63,0.08),Vector3(0.02,1,0.17)]: leaf.add_vertex(p)
	leaf.generate_normals(); var mesh=leaf.commit()
	var mat=StandardMaterial3D.new(); mat.albedo_color=Color.WHITE; mat.vertex_color_use_as_albedo=true; mat.cull_mode=BaseMaterial3D.CULL_DISABLED; mat.roughness=0.9
	for rect in brush_regions:
		var n=Node3D.new(); world.add_child(n); n.position=Vector3(rect.get_center().x,0,rect.get_center().y); brush_models.append(n)
		V.box(n,Vector3(0,0.075,0),Vector3(rect.size.x,0.045,rect.size.y),Color("304b42"))
		var mm=MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.use_colors=true; mm.mesh=mesh; mm.instance_count=260
		for j in range(mm.instance_count):
			var h=rng2.randf_range(0.48,1.35); var width=rng2.randf_range(0.6,1.1); var b=Basis(Vector3.UP,rng2.randf_range(0,TAU)).scaled(Vector3(width,h,width)); var p=Vector3(rng2.randf_range(-rect.size.x/2+0.22,rect.size.x/2-0.22),0.11,rng2.randf_range(-rect.size.y/2+0.22,rect.size.y/2-0.22)); mm.set_instance_transform(j,Transform3D(b,p)); mm.set_instance_color(j,Color("234d42").lerp(Color("9ac2a6"),rng2.randf()))
		var grass=MultiMeshInstance3D.new(); n.add_child(grass); grass.multimesh=mm; grass.material_override=mat
		for side in [-1,1]:
			V.box(n,Vector3(0,0.105,side*(rect.size.y/2-0.02)),Vector3(rect.size.x,0.025,0.04),Color("739587"))
			V.box(n,Vector3(side*(rect.size.x/2-0.02),0.105,0),Vector3(0.04,0.025,rect.size.y),Color("739587"))
	# Detailed stone material, no collision changes and no new obstacles in the playable area.
	var shader=Shader.new(); shader.code="""shader_type spatial;
	uniform vec4 base_tint : source_color = vec4(0.42,0.47,0.52,1.0);
	varying vec3 wp;
	float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
	float noise2(vec2 p){vec2 i=floor(p);vec2 f=fract(p);vec2 u=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),u.x),u.y);}
	void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
	void fragment(){vec2 p=wp.xz;float n=noise2(p*3.2)*0.6+noise2(p*12.0)*0.27+noise2(p*38.0)*0.13;float vein=smoothstep(0.025,0.085,abs(noise2(p*0.9)+noise2(p*5.0)*0.10-0.51));ALBEDO=base_tint.rgb*(0.83+n*0.30)*mix(0.82,1.0,vein);ROUGHNESS=0.88;}
	"""
	var mats={}
	for n in arena.get_children():
		if not n is MeshInstance3D or not n.mesh is BoxMesh or not n.material_override is StandardMaterial3D: continue
		if n.mesh.size.y>0.25 or n.mesh.size.x<2.8 or n.mesh.size.x>3.2 or n.mesh.size.z<2.0 or n.mesh.size.z>3.0 or n.position.y<0.0 or n.position.y>0.14: continue
		var color=n.material_override.albedo_color; var key=str(color)
		if not mats.has(key):
			var m=ShaderMaterial.new(); m.shader=shader; m.set_shader_parameter("base_tint",color.lerp(Color("8fa4b7"),0.17)); mats[key]=m
		n.material_override=mats[key]
	# Cliff-side crystal lights sit outside collision bounds.
	for side in [-1,1]:
		for x in [-63,-42,-21,0,21,42,63]:
			var p=Vector3(x,0,side*12.2)
			V.cylinder(world,p+Vector3(0,-0.15,0),0.52,0.68,0.55,Color("324762"),0,8)
			V.cylinder(world,p+Vector3(0,0.45,0),0,0.34,1.1,Color("8bd0ec"),0.45,5)

func apply_action(u:Dictionary,kind:String,value):
	if kind=="move" and value is Vector3 and not u.dead and in_base(u) and match_time>=5.:
		var p=portals[u.team].position
		if value.distance_to(p)<1.7:
			# Holding right-click on an active gate no longer repeatedly cancels the channel.
			if u.get("portal_until",0.0)>match_time: return
			u.portal_requested=true
			super.apply_action(u,kind,value); return
	if kind in ["move","attackmove","stop","cast"]: u.portal_requested=false
	super.apply_action(u,kind,value)

func simulate(dt:float):
	for u in units.values():
		if u.kind!="hero" or not u.get("portal_requested",false): continue
		if u.dead or not in_base(u): u.portal_requested=false; continue
		if u.get("portal_until",0.0)>0.0: u.portal_requested=false; continue
		var p=portals[u.team].position
		if u.pos.distance_to(p)<1.65: super.apply_action(u,"move",p); u.portal_requested=false
	super.simulate(dt)

func update_score():
	super.update_score()
	for id in score_live:
		if not units.has(id): continue
		var u=units[id]; var b=int(u.get("bounty",0)); var l=score_live[id][0]
		l.tooltip_text=D.HEROES[u.hero].role+(" · 현상금 +%d G" % b if b>0 else "")
		if b>0: l.text=D.HEROES[u.hero].name+" · +%d G" % b+(" (사망)" if u.dead else ""); l.modulate=GOLD
		else: l.modulate=Color.WHITE

func item_text(slot:int,j:int)->String:
	if slot<0 or slot>=D.ITEMS.size() or j<0 or j>=D.ITEMS[slot].size(): return "빈 슬롯"
	var a=D.ITEMS[slot][j]
	var stat=str(a[2])
	var stat_name="치명타 확률" if stat=="crit" else str(D.STAT_NAMES.get(stat,stat))
	var val="%.0f%%"%(float(a[3])*100.0) if stat in ["crit","as","lifesteal"] else str(a[3])
	return "%s\n%s +%s\n%s\n총 가격 %d G"%[a[0],stat_name,val,D.EFFECT_NAMES.get(a[4],a[4]),a[1]]
