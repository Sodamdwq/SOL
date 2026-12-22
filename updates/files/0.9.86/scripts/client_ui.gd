extends "res://scripts/season.gd"

const RELEASE="0.9.86"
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
var setup_policy936:OptionButton
var draft_policy936:OptionButton
var room937:PanelContainer
var room_slots937=[]
var room_titles937=[]
var room_start937:Button
var room_hint937:Label
var team_bar936:HBoxContainer
var team_notice936:Label
var joins936=[]
var host_only936=false
var notice_until936=0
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
var skin_hero944=0
var skin_unit944:Dictionary={}
var champion_cards944:Array[Button]=[]
var skin_cam944:Camera3D
var spin944:Button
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
	setup_policy936=options(setcol,"방 생성 시 팀 이동",["자유 이동","방장만 이동"])
	setup_policy936.get_parent().hide()
	network_rows.reparent(setcol); old_setup.find_child("OfflineNext",true,false).reparent(setcol); status.reparent(setcol); status.custom_minimum_size.y=50
	line(rulecol,"전장 규칙",26,GOLD); line(rulecol,"상대 코어 파괴 시 승리",19); line(rulecol,"미니언 · 포탑 · 억제기 · 전송 장치",15,MUTED); line(rulecol,"3레벨 시작 · 수동 스킬 강화",15,MUTED); line(rulecol,"공용 인벤토리 · 아이템 조합",15,MUTED)
	var im=portrait(rulecol,2,200); grow(im); im.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	setup.hide()
	pick=full_panel(menu); var pv=VBoxContainer.new(); pick.add_child(pv); pv.add_theme_constant_override("separation",8)
	title_bar(pv,"챔피언 선택","우리 팀 내 중복 금지   /   상대 팀과 같은 챔피언 선택 가능")
	team_bar936=HBoxContainer.new()
	team_bar936.add_theme_constant_override("separation",12)
	team_notice936=line(team_bar936,"팀 배정 중",15,GOLD)
	team_notice936.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	for t in [0,1]:
		var join=button(team_bar936,"",choose_team936.bind(t))
		join.custom_minimum_size.x=147
		join.modulate=Color("9ad4ff") if t==0 else Color("ffabab")
		joins936.append(join)
	draft_policy936=OptionButton.new()
	team_bar936.add_child(draft_policy936)
	draft_policy936.add_item("팀 이동  ·  자유 이동")
	draft_policy936.add_item("팀 이동  ·  방장만 이동")
	draft_policy936.item_selected.connect(policy936)
	build_room937()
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
			var r=HBoxContainer.new(); slot.add_child(r); var pic=portrait(r,0,43); pic.texture=glyph("P",MUTED); var text=VBoxContainer.new(); r.add_child(text); grow(text); var a=line(text,"선택 대기",15); var b=line(text,"",12,MUTED)
			slots.append([slot,pic,a,b])
		draft_teams.append(slots)
	var top=HBoxContainer.new(); middle.add_child(top); top.add_theme_constant_override("separation",8)
	draft_filter=OptionButton.new(); top.add_child(draft_filter); for role in ["전체 역할","전사","탱커","암살자","마법사","원거리 딜러","서포터"]: draft_filter.add_item(role)
	draft_filter.tooltip_text="AI 대전에서 역할을 먼저 고른 뒤 챔피언을 누르면 해당 역할로 배정됩니다. 전체 역할에서는 자동 배정됩니다."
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
	line(catalog,"챔피언  ·  %d"%D.HEROES.size(),20,GOLD)
	var scroll=ScrollContainer.new()
	catalog.add_child(scroll)
	grow(scroll)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	var grid=GridContainer.new()
	scroll.add_child(grid)
	grid.columns=2
	grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation",6)
	grid.add_theme_constant_override("v_separation",6)
	for h in range(D.HEROES.size()):
		var card=button(grid,D.HEROES[h].name,select_champion944.bind(h))
		card.custom_minimum_size=Vector2(112,64)
		card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		card.add_theme_font_size_override("font_size",14)
		decorate_button(card,atlas(h),39)
		card.clip_text=true
		card.tooltip_text=D.HEROES[h].role
		champion_cards944.append(card)
	var preview=section(row,Color("0b1727"))
	preview.get_parent().size_flags_stretch_ratio=2.5
	var sub=SubViewportContainer.new()
	preview.add_child(sub)
	grow(sub)
	sub.custom_minimum_size=Vector2(330,330)
	sub.stretch=true
	sub.mouse_filter=Control.MOUSE_FILTER_STOP
	sub.mouse_default_cursor_shape=Control.CURSOR_DRAG
	sub.gui_input.connect(orbit944)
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
	skin_cam944=cam
	var controls=HBoxContainer.new()
	preview.add_child(controls)
	controls.alignment=BoxContainer.ALIGNMENT_CENTER
	for i in range(3):
		button(controls,["정면","옆면","후면"][i],set_angle944.bind([0.,PI*.5,PI][i]))
	spin944=button(controls,"자동 회전",toggle_spin944)
	spin944.toggle_mode=true
	spin944.set_pressed_no_signal(true)
	button(controls,"초기화",reset_view944)
	line(preview,"드래그로 회전  ·  휠로 확대 및 축소",13,MUTED).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var info_col=section(row,Color("101e2d"))
	info_col.get_parent().custom_minimum_size.x=245
	info_col.get_parent().size_flags_stretch_ratio=.75
	skin_title884=line(info_col,"",25,GOLD)
	skin_detail884=line(info_col,"",17)
	skin_detail884.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	info_col.add_child(HSeparator.new())
	line(info_col,"보유 스킨",16,GOLD)
	for j in range(SKIN_NAMES884.size()):
		var card=button(info_col,SKIN_NAMES884[j],select_skin884.bind(j))
		card.custom_minimum_size.y=48
		skin_cards884.append(card)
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
	skin_root884.rotation.y=-.32
	select_champion944(skin_hero944)

func close_skin_shop884():
	if is_instance_valid(skin_shop884):
		skin_shop884.hide()
		clear_preview944()
	if is_instance_valid(skin_view884): skin_view884.render_target_update_mode=SubViewport.UPDATE_DISABLED
	home.show()

func reset_view944():
	skin_cam944.size=3.
	skin_cam944.position.y=1.8
	set_angle944(0.)

func set_angle944(angle:float):
	spin944.set_pressed_no_signal(false)
	skin_root884.rotation.y=angle

func toggle_spin944():
	# The toggle state is read by the preview clock.
	spin944.tooltip_text="회전 멈추기" if spin944.button_pressed else "자동 회전 시작"

func orbit944(event:InputEvent):
	if event is InputEventMouseMotion and event.button_mask&MOUSE_BUTTON_MASK_LEFT:
		set_angle944(skin_root884.rotation.y+event.relative.x*.012)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			skin_cam944.size=clampf(skin_cam944.size+(-.22 if event.button_index==MOUSE_BUTTON_WHEEL_UP else .22),1.12,4.2)
			skin_cam944.position.y=1.8+maxf(0.,3.-skin_cam944.size)*.34

func clear_preview944():
	skin_preview884={}
	for child in skin_root884.get_children():
		skin_root884.remove_child(child)
		child.queue_free()

func select_champion944(h:int):
	skin_hero944=clampi(h,0,D.HEROES.size()-1)
	select_skin884(akane_skin884 if skin_hero944==0 else 0)

func select_skin884(i:int):
	skin_preview_id884=clampi(i,0,1) if skin_hero944==0 else 0
	clear_preview944()
	var anchor=V.pivot(skin_root884,Vector3.ZERO)
	var h=skin_hero944
	var m=V.hero(anchor,D.HEROES[h],BLUE)
	m.node=anchor
	m.showcase932=true
	m.ring.hide()
	if h==0:
		AKANE_RIG836.install836(m)
		m.akane_skin884=skin_preview_id884
	elif h==1:
		preload("res://scripts/kane_model912.gd").install(m)
	else:
		preload("res://scripts/roster921.gd").install(m,h)
	skin_preview884=m
	skin_unit944={"hero":h,"id":h,"dead":false,"moving":false,"attack_anim":0.,"yaw":0.,"shield":0.}
	pose_shop944(.016)
	refresh_skin_shop884()

func pose_shop944(dt:float):
	var t=Time.get_ticks_msec()*.001
	var m=skin_preview884
	if m.has("rig836"):
		AKANE_RIG836.pose836(m,{},t,dt)
		AKANE_MESH837.update837(m)
	elif m.has("rig921"):
		if skin_hero944==2:
			preload("res://scripts/kairon_art923.gd").draw(m,skin_unit944,t,dt)
		else:
			preload("res://scripts/roster921.gd").pose(m,skin_unit944,t,dt)

func refresh_skin_shop884():
	if not is_instance_valid(skin_title884): return
	var h=skin_hero944
	var hero=D.HEROES[h]
	skin_title884.text=hero.name
	skin_detail884.text=hero.role
	for j in range(champion_cards944.size()):
		champion_cards944[j].modulate=GOLD if j==h else Color.WHITE
		champion_cards944[j].flat=j!=h
	var selected=akane_skin884 if h==0 else 0
	var owned=SKIN_NAMES884[selected] if h==0 else "기본 "+hero.name
	skin_apply884.disabled=selected==skin_preview_id884
	skin_apply884.text="장착 중" if skin_apply884.disabled else "장착"
	skin_status884.text="현재 장착  ·  "+owned
	for j in range(skin_cards884.size()):
		var card=skin_cards884[j]
		card.visible=h==0 or j==0
		card.text=(SKIN_NAMES884[j] if h==0 else owned)+("  ✓" if j==selected else "")
		card.modulate=GOLD if j==skin_preview_id884 else Color.WHITE

func equip_skin884():
	if skin_hero944!=0: return
	akane_skin884=skin_preview_id884
	var cfg=ConfigFile.new()
	cfg.set_value("akane","selected",akane_skin884)
	cfg.save(SKIN_CONFIG884)
	refresh_skin_shop884()
	update_hero_preview()

func config()->Dictionary:
	var c=super.config()
	c.akane_skin884=akane_skin884
	if hosting and peers.has(1):
		c.team=peers[1].team
		c.seat936=1
	return c

# Build one offline roster for both the preview and the match. A fixed player
# occupies exactly one slot, even when they have more than one role.
var draft_seed950=0
var draft_key950=[]
var draft_plan950=[]
var spawning950=[]
var assigned951=[[],[]]
var requested_role951=""

func team_roles950(size:int,player:String,roll:RandomNumberGenerator)->Array:
	var front="전사" if player=="전사" else "탱커"
	var carry="마법사" if player=="마법사" else "원거리 딜러"
	var flex=player if player in ["전사","암살자"] else ("전사" if roll.randi_range(0,1)==0 else "암살자")
	if player not in ["마법사","원거리 딜러"] and roll.randi_range(0,1)==0: carry="마법사"
	if player=="":
		if roll.randi_range(0,2)==0: front="전사"
	match size:
		1: return [player if player!="" else carry]
		2: return [player if player in ["서포터","암살자"] else front,carry]
		3: return [front,carry,"암살자" if player=="암살자" else "서포터"]
		4: return [front,"원거리 딜러", "암살자" if player=="암살자" else "마법사","서포터"]
	return ["탱커","원거리 딜러","마법사","서포터",flex]

func plan_bots950(counts:Array,team:int,hero:int)->Array:
	var mine=1 if team==1 else 0
	var key=[draft_seed950,counts[0],counts[1],mine,hero,requested_role951]
	if draft_key950==key: return draft_plan950
	var roll=RandomNumberGenerator.new()
	roll.seed=draft_seed950
	var available=D.HEROES[hero].get("roles",[D.HEROES[hero].role])
	var role=requested_role951 if requested_role951 in available else available[roll.randi_range(0,available.size()-1)]
	assigned951=[[],[]]
	var plan=[[],[]]
	var layout=team_roles950(counts[mine],role,roll)
	for t in [mine,1-mine]:
		var roles=layout.duplicate() if counts[t]==counts[mine] else team_roles950(counts[t],"",roll)
		if t==mine:
			plan[t].append(hero)
			assigned951[t].append(role)
			roles.erase(role)
		for wanted in roles:
			var pool=[]
			for i in D.HEROES.size():
				if i in plan[t]: continue
				var h=D.HEROES[i]
				if wanted not in h.get("roles",[h.role]): continue
				pool.append(i)
			if pool.is_empty():
				for i in D.HEROES.size():
					if i not in plan[t]: pool.append(i)
			assigned951[t].append(wanted)
			plan[t].append(pool[roll.randi_range(0,pool.size()-1)])
	draft_key950=key
	draft_plan950=plan
	return plan

func start_offline():
	spawning950=plan_bots950([capacity936(0),capacity936(1)],team_select.selected,hero_select.selected)
	super.start_offline()
	spawning950=[]

func spawn_hero(t:int,slot:int,hero_index:int,owner:int,d:int,f:int)->Dictionary:
	if owner==0 and not spawning950.is_empty(): hero_index=spawning950[t][slot]
	var u=super.spawn_hero(t,slot,hero_index,owner,d,f)
	if not spawning950.is_empty(): u.role951=assigned951[t][slot]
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
	if room_active937() and notice_until936>0 and Time.get_ticks_msec()>=notice_until936:
		notice_until936=0
		refresh_team_slots()
	if not playing and is_instance_valid(skin_shop884) and skin_shop884.visible and not skin_preview884.is_empty():
		if spin944.button_pressed: skin_root884.rotation.y+=dt*.38
		pose_shop944(dt)

var qa_pid844=-1

func launch_animation_qa844():
	if qa_pid844>0 and OS.is_process_running(qa_pid844): return
	var path=ProjectSettings.globalize_path("res://SOL_Animation_QA.ps1")
	if OS.get_name()!="Windows" or not FileAccess.file_exists(path): return
	qa_pid844=OS.create_process("powershell.exe",PackedStringArray(["-NoProfile","-ExecutionPolicy","Bypass","-File",path,"-SkipImport"]),true)
	if qa_pid844<0: push_warning("SOL animation QA launcher could not start.")

func choose_draft(i:int):
	if pick_locked or i in locked_draft.values(): return
	if not mode_online:
		requested_role951=draft_filter.get_item_text(draft_filter.selected) if draft_filter.selected>0 else ""
	hero_select.select(i); update_hero_preview(); refresh_draft()

func refresh_draft():
	if not is_instance_valid(draft_name): return
	var h=hero_select.selected; var d=D.HEROES[h]
	draft_name.text=d.name; draft_role.text=d.role+"  ·  "+preload("res://scripts/skill_tips968.gd").brief(h,-1)+"  ·  Shift 상세 보기"; draft_role.mouse_filter=Control.MOUSE_FILTER_PASS; draft_role.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	for i in range(selection_buttons.size()):
		var b=selection_buttons[i]; var taken=i in locked_draft.values(); var filter=draft_filter.selected
		b.visible=(filter==0 or draft_filter.get_item_text(filter) in D.HEROES[i].get("roles",[D.HEROES[i].role])) and (draft_search.text.is_empty() or D.HEROES[i].name.contains(draft_search.text))
		b.disabled=pick_locked or taken; b.modulate=Color("697481") if taken else Color.WHITE
		var st=panel_color(Color("263246") if i==h else Color("142033"),GOLD if i==h else Color("354c64")); st.set_content_margin_all(3); b.add_theme_stylebox_override("normal",st)
	for i in range(4):
		var b=draft_skill_boxes[i]; decorate_button(b,ability_icon(h,i),34); b.tooltip_text=""; draft_skill_lines[i].mouse_filter=Control.MOUSE_FILTER_PASS
	for i in range(4): draft_skill_lines[i].text=["Q","W","E","R"][i]+"  "+d.skills[i]+"  ·  "+preload("res://scripts/skill_tips968.gd").brief(h,i)
	draft_base.text="체력 %d   공격력 %d   사거리 %.1f" % [d.hp,d.ad,d["range"]]
	pick_portrait.texture=atlas(h); pick_d_icon.texture=spell_icon(spell_d.selected); pick_f_icon.texture=spell_icon(spell_f.selected)
	if is_instance_valid(draft_lock): draft_lock.disabled=pick_locked or h in locked_draft.values(); draft_lock.text="선택 완료" if pick_locked else "선택 확정"
	refresh_team_slots()

func update_pick_info():
	super.update_pick_info(); refresh_draft()

func capacity936(t:int)->int:
	return int(blue_select.value if t==0 else red_select.value)

func count936(t:int)->int:
	var n=0
	for p in peers.values():
		if p.team==t: n+=1
	return n

func assign936(preferred:int)->int:
	var blue=count936(0)
	var red=count936(1)
	if blue>=capacity936(0): return 1 if red<capacity936(1) else -1
	if red>=capacity936(1): return 0
	if preferred in [0,1]: return preferred
	return 0 if blue<=red else 1

func room_active937()->bool:
	return online and mode_online and not playing and room937.visible

func policy936(choice:int):
	if not hosting or not room_active937(): return
	host_only936=choice==1
	setup_policy936.select(choice)
	send_draft_state()

func choose_team936(t:int):
	if not room_active937(): return
	if hosting: move936(1,t)
	else: request_team936.rpc_id(1,t)

@rpc("any_peer","call_remote","reliable")
func request_team936(t:int):
	if not hosting or host_only936 or not room_active937(): return
	move936(multiplayer.get_remote_sender_id(),t)

func move936(id:int,t:int,swap:int=0):
	if not hosting or not room_active937() or t not in [0,1] or not peers.has(id): return
	var old=int(peers[id].team)
	if old==t: return
	if swap!=0 and (not peers.has(swap) or peers[swap].team!=t): return
	if swap==0 and count936(t)>=capacity936(t):
		warn936(id,"이동할 팀의 정원이 찼습니다.")
		return
	peers[id].team=t
	if swap!=0: peers[swap].team=old
	send_draft_state()

func warn936(id:int,message:String):
	if id!=1: team_error936.rpc_id(id,message)
	team_error936(message)

@rpc("authority","call_remote","reliable")
func team_error936(message:String):
	team_notice936.text=message
	notice_until936=Time.get_ticks_msec()+2600

func seat_name936(id:int)->String:
	return "방장" if id==1 else "참가자 %d"%peers[id].seat936

func menu936(btn:MenuButton):
	var pop=btn.get_popup()
	pop.clear()
	if not hosting or not room_active937(): return
	var id=btn.get_meta("peer936",0)
	if not peers.has(id): return
	var t=1-int(peers[id].team)
	pop.set_meta("from936",id)
	pop.set_meta("dest936",t)
	pop.add_item(("청팀" if t==0 else "홍팀")+"으로 이동",0)
	pop.set_item_disabled(0,count936(t)>=capacity936(t))
	for other in peers:
		if peers[other].team==t:
			pop.add_item(seat_name936(other)+"와 교환",other)

func slot_action936(choice:int,pop:PopupMenu):
	move936(pop.get_meta("from936",0),pop.get_meta("dest936",-1),choice)

func open_setup(net:bool):
	super.open_setup(net)
	setup_policy936.get_parent().visible=net

func build_room937():
	room937=full_panel(menu)
	room937.hide()
	var col=VBoxContainer.new()
	room937.add_child(col)
	col.add_theme_constant_override("separation",14)
	title_bar(col,"팀 대기실","01  팀 배정     /     02  챔피언 선택     /     03  전장 입장")
	col.add_child(team_bar936)
	var scroll=ScrollContainer.new()
	col.add_child(scroll)
	grow(scroll)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	var sides=HBoxContainer.new()
	scroll.add_child(sides)
	grow(sides)
	sides.add_theme_constant_override("separation",16)
	for t in [0,1]:
		var tint=Color("91d3ff") if t==0 else Color("ffa3a7")
		var side=section(sides,Color("0e2138") if t==0 else Color("281b2b"))
		var heading=line(side,"",23,tint)
		room_titles937.append(heading)
		side.add_child(HSeparator.new())
		var slots=[]
		for i in 5:
			var panel=PanelContainer.new()
			side.add_child(panel)
			panel.custom_minimum_size.y=62
			var row=HBoxContainer.new()
			panel.add_child(row)
			row.add_theme_constant_override("separation",14)
			line(row,"%02d"%(i+1),17,tint)
			var who=line(row,"",18)
			who.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			var badge=line(row,"",14,GOLD)
			var move=MenuButton.new()
			move.text="이동  ▾"
			move.add_theme_font_size_override("font_size",15)
			move.tooltip_text="팀 이동 또는 자리 교환"
			row.add_child(move)
			move.about_to_popup.connect(menu936.bind(move))
			move.get_popup().id_pressed.connect(slot_action936.bind(move.get_popup()))
			slots.append([panel,who,badge,move])
		room_slots937.append(slots)
		var space=Control.new()
		side.add_child(space)
		grow(space)
	col.add_child(HSeparator.new())
	var footer=HBoxContainer.new()
	col.add_child(footer)
	room_hint937=line(footer,"",16,MUTED)
	room_hint937.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	room_hint937.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	room_start937=button(footer,"챔피언 선택 시작",start_room937)
	room_start937.custom_minimum_size=Vector2(246,52)
	room_start937.add_theme_color_override("font_color",GOLD)

func enter_room937():
	if not online or playing: return
	setup.hide()
	home.hide()
	pick.hide()
	room937.show()
	room_start937.visible=hosting
	room_hint937.text="빈자리는 AI가 채웁니다. 시작하면 팀이 고정됩니다." if hosting else "방장이 시작하면 챔피언 선택 화면으로 넘어갑니다."
	draft_counts=[int(blue_select.value),int(red_select.value)]
	draft_full.clear()
	draft_refresh_key=""
	notice_until936=0
	locked_draft.clear()
	ready_picks.clear()
	pick_locked=false
	host_only936=hosting and setup_policy936.selected==1
	if hosting:
		if peers[1].team==2: peers[1].team=0
		peers[1].seat936=1
		send_draft_state()
	refresh_team_slots()

func start_room937():
	if not hosting or not room_active937(): return
	start_selection937.rpc(draft_full)
	start_selection937(draft_full)

@rpc("authority","call_remote","reliable")
func start_selection937(roster:Dictionary):
	if not room_active937(): return
	full_draft_state(roster)
	room937.hide()
	open_pick()

func open_pick():
	if not mode_online:
		requested_role951=""
		draft_seed950=rng.randi()
		draft_counts=[int(blue_select.value),int(red_select.value)]
		draft_full.clear()
		locked_draft.clear()
		ready_picks.clear()
	super.open_pick()
	refresh_draft()

func draw_room937(teams,counts,me):
	for t in [0,1]:
		var tint=Color("91d3ff") if t==0 else Color("ffa3a7")
		room_titles937[t].text=("%s     %d / %d명"%["청팀" if t==0 else "홍팀",teams[t].size(),counts[t]])
		for i in 5:
			var parts=room_slots937[t][i]
			parts[0].visible=i<counts[t]
			var occupied=i<teams[t].size()
			var p=teams[t][i] if occupied else {}
			var mine=occupied and p.id==me
			parts[0].add_theme_stylebox_override("panel",panel_color(Color("20374c") if mine else Color("101a2a"),tint if mine else Color("354359")))
			parts[1].text=("방장" if p.id==1 else "참가자 %d"%p.seat) if occupied else "빈자리"
			parts[1].modulate=Color.WHITE if occupied else MUTED
			parts[2].text="나" if mine else ("" if occupied else "AI 배정 예정")
			parts[2].modulate=GOLD if mine else MUTED
			parts[3].visible=hosting and occupied
			parts[3].set_meta("peer936",p.get("id",0))

func refresh_team_slots():
	if draft_teams.size()!=2: return
	var me=multiplayer.get_unique_id() if online else 1
	var counts=draft_full.get("counts",draft_counts)
	var roster=draft_full.get("players",[])
	var bots=[]
	if not mode_online:
		counts=[capacity936(0),capacity936(1)]
		bots=plan_bots950(counts,team_select.selected,hero_select.selected)
		roster=[{"id":me,"hero":hero_select.selected,"team":team_select.selected if team_select.selected<2 else 0,"ready":pick_locked,"seat":1}]
	var teams=[[],[]]
	var mine=-1
	for r in roster:
		teams[r.team].append(r)
		if r.id==me: mine=r.team
	var active=room_active937()
	team_bar936.visible=active
	if active: draw_room937(teams,counts,me)
	draft_policy936.visible=hosting
	draft_policy936.select(1 if host_only936 else 0)
	draft_policy936.disabled=not active
	if Time.get_ticks_msec()>=notice_until936:
		team_notice936.text=("팀 배정 중" if mine<0 else ("내 팀  ·  청팀" if mine==0 else "내 팀  ·  홍팀"))+"     /     "+("방장만 이동 가능" if host_only936 else "자유 이동")
		team_notice936.modulate=Color("9ad4ff") if mine==0 else (Color("ffabab") if mine==1 else MUTED)
	for t in [0,1]:
		var join=joins936[t]
		join.visible=mode_online
		var full=teams[t].size()>=counts[t]
		join.disabled=not active or mine<0 or mine==t or full or (host_only936 and not hosting)
		join.text=("청팀" if t==0 else "홍팀")+("  ·  내 팀" if mine==t else ("  ·  정원 마감" if full else "으로 이동"))
		for i in range(5):
			var slot=draft_teams[t][i]
			slot[0].visible=i<counts[t]
			if i>=counts[t]: continue
			if i<teams[t].size():
				var p=teams[t][i]
				var hero=hero_select.selected if p.id==me and not p.ready else int(p.hero)
				slot[1].texture=atlas(hero) if hero>=0 else glyph("P",MUTED)
				slot[2].text=D.HEROES[hero].name if hero>=0 else "선택 중"
				var who="방장" if p.id==1 else "참가자 %d"%p.seat
				slot[3].text=("나" if p.id==me else who)+" · "+("확정" if p.ready else "선택 중")
				if not bots.is_empty(): slot[3].text="나 · "+assigned951[t][i]+(" · 확정" if p.ready else "")
			elif not bots.is_empty():
				var bot=bots[t][i]
				slot[1].texture=atlas(bot)
				slot[2].text=D.HEROES[bot].name
				slot[3].text="AI · "+assigned951[t][i]
			else:
				slot[1].texture=glyph("P",MUTED)
				slot[2].text="AI 배정 예정"
				slot[3].text="팀 내 중복 없이 배정"

func send_draft_state():
	if not hosting or not online or playing or not (room937.visible or pick.visible): return
	var players=[]
	for id in peers:
		var p=peers[id]
		players.append({"id":id,"hero":p.hero if ready_picks.has(id) else -1,"team":p.team,"ready":ready_picks.has(id),"seat":p.get("seat936",1)})
	var data={"players":players,"counts":[capacity936(0),capacity936(1)],"host_only":host_only936}
	var sig=str(data)
	if sig!=draft_refresh_key:
		draft_refresh_key=sig
		full_draft_state(data)
		full_draft_state.rpc(data)
	elif notice_until936>0 and Time.get_ticks_msec()>=notice_until936:
		notice_until936=0
		refresh_team_slots()

@rpc("authority","call_remote","reliable")
func full_draft_state(data:Dictionary):
	if not online or playing: return
	draft_full=data
	host_only936=data.host_only
	var me=multiplayer.get_unique_id()
	var mine=-1
	for p in data.players:
		if p.id==me: mine=p.team
	if mine<0: return
	team_select.select(mine)
	var taken={}
	for p in data.players:
		if p.team==mine and p.ready: taken[p.id]=p.hero
	apply_draft_state(taken)
	refresh_team_slots()

func return_menu():
	if is_instance_valid(room937): room937.hide()
	if is_instance_valid(skin_shop884):
		skin_shop884.hide()
		clear_preview944()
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
	if ratio>0.27 and not last_hit.is_empty() and (threat==0 or u.pos.distance_to(units[threat].pos)>maxf(5.,attack_distance(u,units[threat]))):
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

var relic_pads981=[]

func build_world():
	super.build_world()
	var terrain=preload("res://scripts/terrain978.gd")
	var floor_builder=preload("res://scripts/causeway933.gd")
	brush_regions=terrain.regions()
	brush_contours982=terrain.contours982()
	# One continuous curved mesh per bush; the same contour is used by sight, fog and map.
	for n in brush_models: n.queue_free()
	brush_models.clear()
	var rng2=RandomNumberGenerator.new(); rng2.seed=6140
	var leaf=SurfaceTool.new(); leaf.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in [Vector3(-0.13,0,0),Vector3(0.13,0,0),Vector3(0.045,0.63,0.08),Vector3(-0.13,0,0),Vector3(0.045,0.63,0.08),Vector3(-0.065,0.57,0.08),Vector3(-0.065,0.57,0.08),Vector3(0.045,0.63,0.08),Vector3(0.02,1,0.17)]: leaf.add_vertex(p)
	leaf.generate_normals(); var mesh=leaf.commit()
	var mat=StandardMaterial3D.new(); mat.albedo_color=Color.WHITE; mat.vertex_color_use_as_albedo=true; mat.cull_mode=BaseMaterial3D.CULL_DISABLED; mat.roughness=0.9
	for i in brush_regions.size():
		var rect:Rect2=brush_regions[i]
		var poly:PackedVector2Array=brush_contours982[i]
		var n=Node3D.new(); world.add_child(n); n.name="Brush982_"+str(i); brush_models.append(n)
		var st=SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_color(Color("304b42").srgb_to_linear())
		for index in Geometry2D.triangulate_polygon(poly):
			var p=poly[index]; st.add_vertex(Vector3(p.x,.072,p.y))
		for j in poly.size():
			var a=poly[j]; var b=poly[(j+1)%poly.size()]
			var d=(b-a).normalized(); var inner=Vector2(-d.y,d.x)*.045
			floor_builder.quad(st,Vector3(a.x,.077,a.y),Vector3(b.x,.077,b.y),Vector3(b.x+inner.x,.077,b.y+inner.y),Vector3(a.x+inner.x,.077,a.y+inner.y),Color("739587"))
		var ground=floor_builder.draw_mesh(n,st,"Contour982")
		ground.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
		var mm=MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.use_colors=true; mm.mesh=mesh
		mm.instance_count=roundi(rect.size.x*(terrain.TOP_DEPTH982 if i<2 else rect.size.y)*30.)
		for j in mm.instance_count:
			var h=rng2.randf_range(.48,1.35); var w=rng2.randf_range(.6,1.1); var b=Basis(Vector3.UP,rng2.randf_range(0,TAU)).scaled(Vector3(w,h,w))
			var p=terrain.grass_point982(i,rect,rng2.randf(),rng2.randf())
			mm.set_instance_transform(j,Transform3D(b,p)); mm.set_instance_color(j,Color("234d42").lerp(Color("9ac2a6"),rng2.randf()))
		var grass=MultiMeshInstance3D.new(); n.add_child(grass); grass.multimesh=mm; grass.material_override=mat
		grass.name="Cover978"; grass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	preload("res://scripts/causeway933.gd").build(world)
	# Cliff-side crystal lights sit outside collision bounds.
	for side in [-1,1]:
		for x in [-63,-42,-21,0,21,42,63]:
			var p=Vector3(x,0,side*(20.7 if abs(x)>54 else 12.2))
			V.cylinder(world,p+Vector3(0,-0.15,0),0.52,0.68,0.55,Color("324762"),0,8)
			V.cylinder(world,p+Vector3(0,0.45,0),0,0.34,1.1,Color("8bd0ec"),0.45,5)
	preload("res://scripts/terrain978.gd").extend(self)
	var spots=preload("res://scripts/terrain978.gd").relic_positions()
	for i in mini(relic_nodes.size(),spots.size()):
		relic_nodes[i].position=spots[i]
		var pad=Node3D.new(); world.add_child(pad)
		pad.name="RelicSpawn981_"+str(i)
		pad.position=spots[i]
		var ink=Color("ba9b55") if i==4 else Color("6dbb9a")
		V.cylinder(pad,Vector3(0,.025,0),1.18 if i==4 else .83,1.25 if i==4 else .9,.045,Color("354955"),0,12)
		V.ring(pad,Vector3(0,.08,0),1.15 if i==4 else .82,ink,.046)
		V.ring(pad,Vector3(0,.085,0),.61 if i==4 else .52,ink.darkened(.22),.025)
		for k in 4:
			var d=Vector3.RIGHT.rotated(Vector3.UP,PI*k*.5)
			V.segment(pad,d*.64+Vector3.UP*.09,d*.79+Vector3.UP*.09,.036,.01,ink,.15,4)
		relic_pads981.append(pad)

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
