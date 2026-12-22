extends Node3D

const D = preload("res://scripts/data.gd")
const V = preload("res://scripts/visual.gd")
const BLUE = Color("5abaff")
const RED = Color("ff657d")
const PORT = 27840
var units = {}
var models = {}
var shots = []
var practice_basic_target960=-1
var practice_dirty960=true
var attack_source=false
var projectile_source=false
var item_secondary821=false
var item_crit822=false
var akane_projectile812=false
var akane_reflected812=false
var effects = []
var next_id = 1
var world: Node3D
var arena: Node3D
var camera: Camera3D
var ui: CanvasLayer
var root: Control
var hud: Control
var menu: Control
var shop: Control
var score: Control
var status: Label
var hp_bar: ProgressBar
var mp_bar: ProgressBar
var info: Label
var top_info: Label
var skill_buttons = []
var item_buttons = []
var hero_select: OptionButton
var blue_select: SpinBox
var red_select: SpinBox
var diff_select: OptionButton
var spell_d: OptionButton
var spell_f: OptionButton
var address_box: LineEdit
var shop_rows: VBoxContainer
var minimap: Control
var hero_detail: Label
var preview_root: Node3D
const AKANE_RIG836=preload("res://scripts/akane_rig836.gd")
const AKANE_MESH837=preload("res://scripts/akane_mesh837.gd")
var preview_model = {}
var pause_panel: Control
var team_select: OptionButton
var passive_label: Label
var stat_label: Label
var cursor_timer = 0.0
var relics = []
var relic_nodes = []
var korean_font: SystemFont
var icon_cache={}
var slot_icons=[]
var local_id = 1
var local_team = 0
var playing = false
var ended = false
var winner = -1
var online = false
var hosting = false
var peers = {}
var match_time = 0.0
var wave_time = 1.0
var wave_num = 0
var snapshot_time = 0.0
var snapshot_serial=0
var received_serial=-1
var bullet_serial932=0
var remote_clock932=0.0
var pending_parts={}
var ai_time = 0.0
var difficulty = 1
var camera_lock = true
var camera_focus = Vector3.ZERO
var camera_size = 16.5
var cursor_world = Vector3.ZERO
var cursor_marker: Node3D
var last_shop_refresh = 0.0
var obstacles = []
var team_kills = [0,0]
var rng = RandomNumberGenerator.new()
var message_time = 0.0
var match_message = ""
var hud_tick = 0.0
var audio: AudioStreamPlayer
var audio_streams = {}

func _ready():
	rng.randomize()
	korean_font = SystemFont.new()
	korean_font.font_names = PackedStringArray(["Malgun Gothic","맑은 고딕","NanumGothic","NanumSquare","UnDotum","Noto Sans CJK KR"])
	build_world()
	build_ui()
	AKANE_MESH837.start837(self)
	multiplayer.peer_connected.connect(_peer_connected)
	multiplayer.peer_disconnected.connect(_peer_disconnected)
	multiplayer.connected_to_server.connect(_connected)
	multiplayer.connection_failed.connect(_connection_failed)
	multiplayer.server_disconnected.connect(_connection_failed)
	camera_focus = Vector3.ZERO
	update_camera(1.0)

func team_color(t: int) -> Color:
	return BLUE if t == 0 else RED

func build_world():
	world = Node3D.new()
	add_child(world)
	arena = Node3D.new()
	world.add_child(arena)
	var env = WorldEnvironment.new()
	var e = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("203746")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("b7c8ea")
	e.ambient_light_energy = 0.45
	env.environment = e
	add_child(env)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55,-28,0)
	sun.light_color = Color("fff2da")
	sun.light_energy = 0.70
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 55.0
	add_child(sun)
	# Twilight Citadel: sandstone causeway above a turquoise gorge.
	V.box(arena,Vector3(0,-0.84,0),Vector3(108,1.6,19),Color("283b48"))
	V.box(arena,Vector3(0,-0.12,0),Vector3(108,0.24,17.8),Color("4e625e"))
	V.box(arena,Vector3(0,-5.2,0),Vector3(150,0.12,75),Color("173a4a"))
	for side in [-1,1]:
		V.box(arena,Vector3(0,0.018,side*7.6),Vector3(82,0.018,0.12),Color("b09c71"))
		V.box(arena,Vector3(0,0.39,side*8.7),Vector3(108,0.82,0.72),Color("40545d"))
		V.box(arena,Vector3(0,0.83,side*8.7),Vector3(108,0.16,0.88),Color("71807b"))
		for x in range(-52,53,6):
			V.box(arena,Vector3(x,0.59,side*8.7),Vector3(0.95,1.18,0.92),Color("394e59"))
			V.box(arena,Vector3(x,1.25,side*8.7),Vector3(1.11,0.22,1.06),Color("839087"))
			if x%12==8 or x%12==0:
				V.cylinder(arena,Vector3(x,1.47,side*8.7),0.20,0.29,0.25,Color("947847"),0,6)
				V.ball(arena,Vector3(x,1.73,side*8.7),Vector3(0.28,0.47,0.28),Color("f4c17f"),0.7)
		for x in [-38,-7,7,38]:
			V.box(arena,Vector3(x,0.08,side*6.8),Vector3(3.5,0.16,1.75),Color("344f42"))
			for j in range(12):
				var xx=x+rng.randf_range(-1.5,1.5); var zz=side*rng.randf_range(6.25,7.4)
				var height=rng.randf_range(0.5,1.3)
				var grass=V.cylinder(arena,Vector3(xx,height/2,zz),0.025,rng.randf_range(0.13,0.29),height,Color("395e49").lightened(rng.randf_range(0,0.28)),0,5); grass.rotation.z=rng.randf_range(-0.22,0.22)
			for j in range(4):
				V.ball(arena,Vector3(x+(j-1.5)*0.83,0.28,side*7.0),Vector3(0.90,0.56,0.85),Color("42694f"))
		for x in [-20,20]:
			var p=Vector3(x,0,side*6.5)
			V.box(arena,p+Vector3(0,0.55,0),Vector3(2.9,1.1,1.35),Color("475b61"))
			V.box(arena,p+Vector3(0,1.16,0),Vector3(3.0,0.14,1.45),Color("87918a"))
			for dx in [-1.35,1.35]: V.cylinder(arena,p+Vector3(dx,0.75,0),0.38,0.47,1.5,Color("6b7a7a"),0,6)
			obstacles.append({"pos":p,"size":Vector2(1.75,0.95)})
	for t in [0,1]:
		var x=-49.0 if t==0 else 49.0
		for z in [-5.8,5.8]:
			V.cylinder(arena,Vector3(x,1.1,z),0.48,0.64,2.2,Color("485b68"),0,8)
			V.cylinder(arena,Vector3(x,2.37,z),0,0.45,0.64,team_color(t),0.55,5)
			var flag=V.box(arena,Vector3(x+(0.60 if t==0 else -0.60),1.65,z),Vector3(1.1,1.3,0.06),team_color(t).darkened(0.25)); flag.rotation.y=0.17
	# Distant cliff silhouettes and broken pillars.
	for i in range(22):
		var x=rng.randf_range(-62,62); var z=rng.randf_range(12,28)*(1 if i%2==0 else -1)
		var height=rng.randf_range(3.5,8.2); var radius=rng.randf_range(1.1,2.6)
		V.cylinder(arena,Vector3(x,-5.0+height*0.35,z),radius,radius*1.5,height,Color("334a52").lightened(rng.randf_range(0,0.13)),0,6)
		if i%3==0:
			V.cylinder(arena,Vector3(x,-2.4+height*0.35,z),0.35,0.49,3.0,Color("65716c"),0,7)
	# Two contested healing relics, respawning periodically.
	for z in [-4.5,4.5]:
		var rp=Vector3(0,0,z); var n=Node3D.new(); arena.add_child(n); n.position=rp
		V.cylinder(n,Vector3(0,0.07,0),0.70,0.82,0.14,Color("334e4b"),0,12)
		var gem=V.cylinder(n,Vector3(0,0.53,0),0,0.29,0.64,Color("70cba2"),0.6,5)
		V.ring(n,Vector3(0,0.13,0),0.68,Color("85d5a7"),0.035)
		relic_nodes.append(n); relics.append(0.0)
	cursor_marker = Node3D.new()
	world.add_child(cursor_marker)
	V.ring(cursor_marker,Vector3(0,0.1,0),0.38,Color("dbf4ac"),0.055)
	cursor_marker.visible = false
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = camera_size
	camera.current = true
	add_child(camera)
	audio = AudioStreamPlayer.new()
	add_child(audio)
	for kind in ["hit","cast","buy"]:
		audio_streams[kind] = make_sound(kind)

func make_sound(kind: String) -> AudioStreamWAV:
	var s = AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = 22050
	var data = PackedByteArray()
	var length = 1900 if kind == "hit" else 3500
	data.resize(length*2)
	for i in range(length):
		var t = float(i)/22050.0
		var f = 170.0 if kind == "hit" else (285.0 if kind == "buy" else 310.0)
		var sample = sin(TAU*(f*t-70.0*t*t))*exp(-t*25.0)
		if kind == "hit":
			sample += rng.randf_range(-0.23,0.23)*exp(-t*50.0)
		data.encode_s16(i*2,int(clampf(sample,-1,1)*6200))
	s.data = data
	return s

func sound(k: String):
	if audio_streams.has(k):
		audio.stream = audio_streams[k]
		audio.play()

func panel_style(c: Color = Color(0.07,0.11,0.17,0.95)) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = c
	s.border_color = Color("586b84")
	s.set_border_width_all(1)
	s.set_corner_radius_all(8)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 9
	s.content_margin_bottom = 9
	return s

func glyph(kind:String,c:Color)->Texture2D:
	var k=kind+str(c)
	if icon_cache.has(k): return icon_cache[k]
	var paths={"Q":"M9 25 L27 7 L25 19 L14 29 Z M9 25 L5 29", "W":"M16 5 L27 10 V19 Q25 27 16 31 Q7 27 5 19 V10 Z", "E":"M4 17 L21 5 L18 15 L30 15 L12 30 L16 20 L4 20 Z", "R":"M16 3 L20 12 L30 16 L20 20 L16 30 L12 20 L3 16 L12 12 Z", "D":"M8 24 L23 9 M17 9 H23 V15 M7 12 L7 6 M7 6 L13 6", "F":"M16 28 L5 16 Q0 5 11 5 Q16 5 16 11 Q16 5 22 5 Q33 5 27 16 Z", "P":"M16 4 L27 11 L27 23 L16 30 L5 23 L5 11 Z M12 16 L20 16 M16 12 L16 20", "1":"M7 28 L26 7 M20 6 L27 6 L26 13 M5 20 L13 28", "2":"M5 24 L5 15 Q5 5 16 5 Q27 5 27 15 V24 L21 28 L21 18 H11 V28 Z", "3":"M6 8 L11 4 L16 8 L21 4 L26 8 L23 28 H9 Z", "4":"M7 25 L7 14 L10 7 L13 15 L13 7 L16 5 L19 16 L21 8 L24 9 L25 24 Z", "5":"M10 5 H23 L20 18 L28 24 L27 28 H7 L5 23 L10 17 Z", "6":"M16 3 L29 15 L16 30 L3 15 Z M16 3 L12 15 L16 30 L20 15 Z"}
	var svg='<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32"><path d="'+paths.get(kind,paths.Q)+'" fill="#'+c.to_html(false)+'" fill-opacity=".27" stroke="#'+c.to_html(false)+'" stroke-width="1.8" stroke-linejoin="round" stroke-linecap="round"/></svg>'
	var im=Image.new(); im.load_svg_from_string(svg); var tex=ImageTexture.create_from_image(im); icon_cache[k]=tex; return tex

func game_theme() -> Theme:
	var t = Theme.new()
	t.default_font = korean_font
	t.default_font_size = 15
	for name in ["Button","OptionButton","LineEdit","SpinBox","Label","CheckButton"]:
		t.set_color("font_color",name,Color("e5eaf2"))
	for name in ["Button","OptionButton"]:
		for state in ["normal","hover","pressed","disabled","focus"]:
			var c = Color("18283b")
			if state=="hover": c=Color("32465d")
			if state=="pressed": c=Color("45596e")
			if state=="disabled": c=Color("151c26")
			var st=panel_style(c)
			st.border_color=Color("ba9b62") if state in ["hover","pressed","focus"] else Color("45576a")
			st.content_margin_top=5; st.content_margin_bottom=5; st.content_margin_left=7; st.content_margin_right=7
			t.set_stylebox(state,name,st)
		t.set_color("font_disabled_color",name,Color("718092"))
	var bg=panel_style(Color("080f1b")); bg.set_content_margin_all(0)
	t.set_stylebox("background","ProgressBar",bg)
	var tooltip_style=panel_style(Color(0.035,0.055,0.085,0.96))
	tooltip_style.border_color=Color("b29561")
	tooltip_style.set_content_margin_all(9)
	tooltip_style.set_corner_radius_all(5)
	t.set_stylebox("panel","TooltipPanel",tooltip_style)
	t.set_color("font_color","TooltipLabel",Color("e7edf4"))
	t.set_font_size("font_size","TooltipLabel",13)
	return t

func panel_at(parent: Control, rect: Rect2) -> PanelContainer:
	var n=PanelContainer.new(); parent.add_child(n)
	n.position=rect.position; n.size=rect.size
	n.add_theme_stylebox_override("panel",panel_style())
	return n

func update_hero_preview(_index: int=0):
	if hero_select==null: return
	var h=D.HEROES[hero_select.selected]
	if hero_detail!=null:
		hero_detail.text="%s  /  %s\n\n패시브  %s\n\nQ  %s\nW  %s\nE  %s\nR  %s\n\n체력 %d  ·  공격력 %d  ·  사거리 %.1f" % [h.name,h.role,D.PASSIVES[hero_select.selected],h.skills[0],h.skills[1],h.skills[2],h.skills[3],int(h.hp),int(h.ad),h["range"]]
	if preview_root!=null:
		for child in preview_root.get_children(): preview_root.remove_child(child); child.queue_free()
		var anchor=V.pivot(preview_root,Vector3.ZERO)
		preview_model=V.hero(anchor,h,BLUE)
		if hero_select.selected==2:
			preview_model.node=anchor
			preview_model.showcase932=true
		if hero_select.selected==0: AKANE_RIG836.install836(preview_model)
		if hero_select.selected==1: preload("res://scripts/kane_model912.gd").install(preview_model)
		if hero_select.selected>=2: preload("res://scripts/roster921.gd").install(preview_model,hero_select.selected)
		preview_model.ring.hide()

func make_preview(parent: Control):
	var sub=SubViewportContainer.new(); parent.add_child(sub)
	sub.custom_minimum_size=Vector2(310,300); sub.stretch=true; sub.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var vp=SubViewport.new(); sub.add_child(vp); vp.own_world_3d=true; vp.transparent_bg=true
	var env=WorldEnvironment.new(); var e=Environment.new(); e.background_mode=Environment.BG_COLOR; e.background_color=Color("101b2b"); e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color=Color("dbe8ff"); e.ambient_light_energy=0.46; env.environment=e; vp.add_child(env)
	var light=DirectionalLight3D.new(); vp.add_child(light); light.rotation_degrees=Vector3(-45,-35,0); light.light_energy=0.72
	var stage=Node3D.new(); vp.add_child(stage); V.cylinder(stage,Vector3(0,-0.12,0),1.15,1.25,0.23,Color("263a53"),0,24); V.ring(stage,Vector3(0,0.02,0),1.03,Color("cfb47c"),0.035)
	preview_root=Node3D.new(); vp.add_child(preview_root); preview_root.rotation.y=-0.55
	var cam=Camera3D.new(); vp.add_child(cam); cam.projection=Camera3D.PROJECTION_ORTHOGONAL; cam.size=3.4; cam.position=Vector3(0,1.9,5.5); cam.look_at(Vector3(0,1.15,0)); cam.current=true

func label(parent: Node, txt: String, size: int = 16) -> Label:
	var l = Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size",size)
	parent.add_child(l)
	return l

# Item tooltips use their own compact layout. Normal controls retain native tooltips.
class ItemTipButton85 extends Button:
	static func make_content85(tip:String,font:Font,width:float,include_title:bool=true)->VBoxContainer:
		var content=VBoxContainer.new()
		content.custom_minimum_size.x=width
		content.add_theme_constant_override("separation",3)
		content.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var lines=tip.split("\n")
		for i in range(lines.size()):
			var line_text=lines[i]
			if i==0 and not include_title: continue
			if line_text.is_empty(): continue
			var heading=line_text in ["능력치","고유 지속 효과","고유 사용 효과","조합 재료"]
			if heading and content.get_child_count()>0:
				var rule=HSeparator.new()
				var rule_style=StyleBoxLine.new()
				rule_style.color=Color(0.54,0.45,0.28,0.55)
				rule_style.thickness=1
				rule.add_theme_stylebox_override("separator",rule_style)
				rule.add_theme_constant_override("separation",6)
				content.add_child(rule)
			var line=Label.new()
			line.text=line_text
			line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			line.custom_minimum_size.x=width
			line.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			line.mouse_filter=Control.MOUSE_FILTER_IGNORE
			if font!=null: line.add_theme_font_override("font",font)
			line.add_theme_font_size_override("font_size",15 if i==0 else (13 if heading else 13))
			line.add_theme_color_override("font_color",Color("f2d390") if i==0 or heading else (Color("a9b7c8") if line_text.begins_with("재사용") or line_text.begins_with("클릭") else Color("e7edf4")))
			content.add_child(line)
		return content

	func _make_custom_tooltip(for_text:String)->Object:
		if not "\n능력치\n" in for_text: return null
		var panel=PanelContainer.new()
		var style=StyleBoxFlat.new()
		style.bg_color=Color(0.035,0.055,0.085,0.96)
		style.border_color=Color("b29561")
		style.set_border_width_all(1)
		style.set_corner_radius_all(5)
		style.set_content_margin_all(11)
		panel.add_theme_stylebox_override("panel",style)
		panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
		panel.add_child(make_content85(for_text,get_theme_font("font","Label"),286.0))
		return panel

func item_tip_content85(tip:String,width:float,include_title:bool=true)->VBoxContainer:
	return ItemTipButton85.make_content85(tip,korean_font,width,include_title)

func button(parent: Node, txt: String, callback: Callable) -> Button:
	var b = ItemTipButton85.new()
	b.text = txt
	b.custom_minimum_size.y = 32
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func centered_panel(parent: Control, width: float, height: float) -> PanelContainer:
	var p = PanelContainer.new()
	parent.add_child(p)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.offset_left = -width/2
	p.offset_right = width/2
	p.offset_top = -height/2
	p.offset_bottom = height/2
	p.add_theme_stylebox_override("panel",panel_style())
	return p

func options(parent: Node, title: String, values: Array) -> OptionButton:
	var r = HBoxContainer.new()
	parent.add_child(r)
	var l = label(r,title)
	l.custom_minimum_size.x = 145
	var o = OptionButton.new()
	o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for value in values:
		o.add_item(str(value))
	r.add_child(o)
	return o

func count_picker(parent: Node, title: String, default: int) -> SpinBox:
	var r = HBoxContainer.new()
	parent.add_child(r)
	var l = label(r,title)
	l.custom_minimum_size.x = 145
	var s = SpinBox.new()
	s.min_value = 1
	s.max_value = 5
	s.value = default
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(s)
	return s

func build_ui():
	ui = CanvasLayer.new()
	add_child(ui)
	root = Control.new()
	ui.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = game_theme()
	menu = Control.new()
	root.add_child(menu)
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shade=ColorRect.new(); menu.add_child(shade); shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); shade.color=Color(0.035,0.065,0.11,0.77); shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var p = centered_panel(menu,1010,646)
	var outer=VBoxContainer.new(); p.add_child(outer); outer.add_theme_constant_override("separation",9)
	var banner=HBoxContainer.new(); outer.add_child(banner)
	var title = label(banner,"SOL",48); title.modulate=Color("eac88a")
	var sub=label(banner,"   SODAM OF LEGEND  /  소담 오브 레전드",20); sub.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	label(banner,"개발 버전 0.2.1",14).modulate=Color("9eafc3")
	var separator=HSeparator.new(); outer.add_child(separator)
	var body=HBoxContainer.new(); outer.add_child(body); body.add_theme_constant_override("separation",18)
	var selection_col=VBoxContainer.new(); body.add_child(selection_col); selection_col.custom_minimum_size.x=325
	label(selection_col,"01  캐릭터 선택",21).modulate=Color("eac88a")
	var names=[]
	for h in D.HEROES: names.append(h.name+" · "+h.role)
	hero_select=options(selection_col,"캐릭터",names)
	make_preview(selection_col)
	hero_detail=label(selection_col,"",13); hero_detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; hero_detail.custom_minimum_size.x=325
	hero_select.item_selected.connect(update_hero_preview)
	var col=VBoxContainer.new(); body.add_child(col); col.size_flags_horizontal=Control.SIZE_EXPAND_FILL; col.add_theme_constant_override("separation",7)
	label(col,"02  사용자 설정 경기",21).modulate=Color("eac88a")
	blue_select=count_picker(col,"청팀 인원",3); red_select=count_picker(col,"홍팀 인원",3)
	diff_select=options(col,"AI 난이도",["초급","중급","상급","최상급"]); diff_select.select(1)
	team_select=options(col,"희망 팀",["청팀","홍팀","자동 배정"])
	spell_d=options(col,"D 공용 스킬",D.SPELLS); spell_f=options(col,"F 공용 스킬",D.SPELLS); spell_f.select(1)
	spell_d.item_selected.connect(func(i): if spell_f.selected==i: spell_f.select((i+1)%D.SPELLS.size()))
	spell_f.item_selected.connect(func(i): if spell_d.selected==i: spell_d.select((i+1)%D.SPELLS.size()))
	var start=button(col,"AI 대전 시작",start_offline); start.custom_minimum_size.y=48; start.add_theme_color_override("font_color",Color("f7dba0"))
	col.add_child(HSeparator.new()); label(col,"03  멀티플레이",19).modulate=Color("eac88a")
	button(col,"방 만들기  ·  직접 IP 접속",host_game)
	var iprow=HBoxContainer.new(); col.add_child(iprow)
	address_box=LineEdit.new(); address_box.text="127.0.0.1"; address_box.placeholder_text="방장 IP 주소"; address_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL; iprow.add_child(address_box)
	button(iprow,"방 참가",join_game); button(col,"방장: 경기 시작",start_host_match)
	status=label(col,"혼자 플레이하거나 친구와 IP로 접속할 수 있습니다.",13); status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; status.custom_minimum_size.y=32
	var footer=HBoxContainer.new(); col.add_child(footer); button(footer,"환경 설정",func(): pause_panel.show()); button(footer,"게임 종료",func(): get_tree().quit())
	update_hero_preview()
	hud = Control.new()
	root.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.hide()
	var top = PanelContainer.new()
	hud.add_child(top)
	top.set_anchors_preset(Control.PRESET_CENTER_TOP)
	top.offset_left = -285; top.offset_right = 285; top.offset_top = 10
	top.add_theme_stylebox_override("panel",panel_style())
	top_info = label(top,"청팀     0 : 0     홍팀",19)
	top_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var bottom = PanelContainer.new()
	hud.add_child(bottom)
	bottom.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bottom.offset_left = -395; bottom.offset_right = 395; bottom.offset_top = -185; bottom.offset_bottom = -10
	bottom.add_theme_stylebox_override("panel",panel_style())
	var bc = VBoxContainer.new()
	bc.add_theme_constant_override("separation",4)
	bottom.add_child(bc)
	info = label(bc,"",15)
	info.modulate=Color("ead19d")
	var row = HBoxContainer.new()
	bc.add_child(row)
	var passive=button(row,"P\n패시브",func(): pass); passive.custom_minimum_size=Vector2(78,52); passive_label=label(bc,"",12); passive_label.hide(); passive.name="Passive"; passive.icon=glyph("P",Color("d6be8a")); passive.expand_icon=false; passive.add_theme_constant_override("icon_max_width",18)
	for i in range(6):
		var key = ["Q","W","E","R","D","F"][i]
		var b = button(row,key,func(): cast_local(i))
		b.custom_minimum_size = Vector2(76,52)
		b.add_theme_font_size_override("font_size",14)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		skill_buttons.append(b)
		b.icon=glyph(key,Color("edce84") if i==3 else (Color("96cced") if i>=4 else Color("e1d0fa"))); b.expand_icon=true; b.add_theme_constant_override("icon_max_width",26)
	hp_bar = ProgressBar.new()
	hp_bar.custom_minimum_size.y = 19
	hp_bar.show_percentage = false
	var hp_style = StyleBoxFlat.new(); hp_style.bg_color = Color("43a976")
	hp_bar.add_theme_stylebox_override("fill",hp_style)
	bc.add_child(hp_bar)
	mp_bar = ProgressBar.new()
	mp_bar.custom_minimum_size.y = 12
	mp_bar.show_percentage = false
	var mp_style = StyleBoxFlat.new(); mp_style.bg_color = Color("4599d7")
	mp_bar.add_theme_stylebox_override("fill",mp_style)
	bc.add_child(mp_bar)
	var ir = HBoxContainer.new()
	bc.add_child(ir)
	for i in range(6):
		var b = button(ir,str(i+1)+" "+D.SLOTS[i],func(): send_action("item",i))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size",12)
		item_buttons.append(b)
		b.icon=glyph(str(i+1),Color("b9c7d6")); b.expand_icon=true; b.add_theme_constant_override("icon_max_width",22)
	var left = PanelContainer.new()
	hud.add_child(left)
	left.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	left.offset_left=10; left.offset_right=225; left.offset_top=-185; left.offset_bottom=-10
	left.add_theme_stylebox_override("panel",panel_style())
	var lc = VBoxContainer.new(); left.add_child(lc)
	stat_label=label(lc,"",13)
	label(lc,"P 상점  /  Tab 전적",12)
	label(lc,"우클릭: 이동 / 공격",13)
	label(lc,"A 공격 이동  |  S 정지",13)
	button(lc,"상점 열기 [P]",toggle_shop)
	var mini = PanelContainer.new()
	hud.add_child(mini)
	mini.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	mini.offset_left=-223; mini.offset_right=-10; mini.offset_top=-185; mini.offset_bottom=-10
	mini.add_theme_stylebox_override("panel",panel_style())
	var mc = VBoxContainer.new(); mini.add_child(mc)
	label(mc,"황혼의 경계",13)
	minimap = preload("res://scripts/minimap.gd").new()
	minimap.game=self
	minimap.custom_minimum_size=Vector2(188,90)
	mc.add_child(minimap)
	button(mc,"설정 [ESC]",func(): pause_panel.show())
	shop = centered_panel(hud,980,565)
	var sc = VBoxContainer.new(); shop.add_child(sc)
	var sr = HBoxContainer.new(); sc.add_child(sr)
	var st = label(sr,"아이템 상점  ·  6칸 공용",23); st.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(sr,"닫기",toggle_shop)
	label(sc,"첫 출발 전 또는 사망 중 구매 · 하위 아이템 자동 조합",13)
	var scroll = ScrollContainer.new(); scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL; sc.add_child(scroll)
	shop_rows = VBoxContainer.new(); shop_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL; scroll.add_child(shop_rows)
	shop.hide()
	score = centered_panel(hud,760,500)
	var soc = VBoxContainer.new(); score.add_child(soc)
	label(soc,"경기 전적",24)
	var sl = label(soc,""); sl.name = "Rows"; sl.add_theme_font_size_override("font_size",17)
	score.hide()
	pause_panel=centered_panel(root,450,390)
	var settings=VBoxContainer.new(); pause_panel.add_child(settings); settings.add_theme_constant_override("separation",10)
	label(settings,"환경 설정",25).modulate=Color("eac88a")
	var resolution=options(settings,"해상도",["1280 × 720","1600 × 900","1920 × 1080"])
	resolution.item_selected.connect(func(i): get_window().size=[Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080)][i])
	var fullscreen=CheckButton.new(); fullscreen.text="전체 화면"; settings.add_child(fullscreen); fullscreen.toggled.connect(func(v): get_window().mode=Window.MODE_FULLSCREEN if v else Window.MODE_WINDOWED)
	var quality=options(settings,"그래픽 품질",["낮음","보통","높음"]); quality.select(1); quality.item_selected.connect(set_quality)
	var fps=options(settings,"최대 FPS",["30","60","120","무제한"]); fps.select(1); fps.item_selected.connect(func(i): Engine.max_fps=[30,60,120,0][i]); Engine.max_fps=60
	var volume=HSlider.new(); volume.min_value=0; volume.max_value=1; volume.step=0.05; volume.value=0.7; settings.add_child(label_for_volume()); settings.add_child(volume); volume.value_changed.connect(func(v): audio.volume_db=linear_to_db(maxf(v,0.001)))
	button(settings,"닫기",func(): pause_panel.hide()); button(settings,"메인 메뉴로",func(): pause_panel.hide(); return_menu()); pause_panel.hide()

func set_quality(i: int):
	get_viewport().msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][i]
	for child in get_children():
		if child is DirectionalLight3D: child.shadow_enabled=i>0

func label_for_volume() -> Label:
	var l=Label.new(); l.text="효과음 음량"; return l

func config() -> Dictionary:
	return {"hero":hero_select.selected,"blue":int(blue_select.value),"red":int(red_select.value),"diff":diff_select.selected,"d":spell_d.selected,"f":spell_f.selected,"team":team_select.selected}

func start_offline():
	close_network()
	peers = {1:config()}
	begin_match(config())

func host_game():
	close_network()
	var p = ENetMultiplayerPeer.new()
	var err = p.create_server(PORT,9)
	if err != OK:
		status.text = "방 생성 실패: "+str(err)
		return
	multiplayer.multiplayer_peer = p
	online = true; hosting = true
	peers = {1:config()}
	status.text = "방 생성 완료 (UDP %d) · 내부 IP: %s · 준비되면 시작하세요." % [PORT,lan_ip()]

func lan_ip() -> String:
	for ip in IP.get_local_addresses():
		if ip.begins_with("192.168.") or ip.begins_with("10.") or ip.begins_with("172."):
			return ip
	return "ipconfig로 확인"

func join_game():
	close_network()
	var p = ENetMultiplayerPeer.new()
	var err = p.create_client(address_box.text.strip_edges(),PORT)
	if err != OK:
		status.text = "연결 오류: "+str(err); return
	multiplayer.multiplayer_peer = p
	online = true; hosting = false
	status.text = "방에 연결 중…"

func close_network():
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	online = false; hosting = false; peers.clear()

func _peer_connected(id: int):
	if hosting and playing:
		multiplayer.multiplayer_peer.disconnect_peer(id)

func _peer_disconnected(id: int):
	if hosting:
		peers.erase(id)
		state_wait976.erase(id); state_sent976.erase(id)
		for u in units.values():
			if u.owner == id:
				u.owner = 0
		status.text = "대기방 · %d명 연결" % peers.size()

func _connected():
	status.text = "연결 완료. 방장의 시작을 기다리는 중."
	register_player.rpc_id(1,config())

func _connection_failed():
	return_menu()
	status.text = "연결 종료 또는 연결 실패."

@rpc("any_peer","call_remote","reliable")
func register_player(c: Dictionary):
	if not hosting or playing: return
	var id = multiplayer.get_remote_sender_id()
	peers[id] = {"hero":clampi(int(c.get("hero",0)),0,D.HEROES.size()-1),"d":clampi(int(c.get("d",0)),0,D.SPELLS.size()-1),"f":clampi(int(c.get("f",1)),0,D.SPELLS.size()-1),"team":clampi(int(c.get("team",2)),0,2),"akane_skin884":clampi(int(c.get("akane_skin884",0)),0,1)}
	status.text = "대기방 · %d명 연결 · 준비되면 시작하세요." % peers.size()

func start_host_match():
	if not hosting:
		status.text = "먼저 방을 생성하세요."; return
	peers[1] = config()
	var c = config()
	if peers.size() > c.blue+c.red:
		status.text = "설정한 팀 인원보다 참가자가 많습니다."; return
	begin_match(c)
	for id in peers:
		if id != 1:
			var hero_id = find_owner(id)
			client_begin.rpc_id(id,hero_id)
	push_snapshot()

@rpc("authority","call_remote","reliable")
func client_begin(id: int):
	clear_match()
	local_id = id
	playing = true; ended = false
	menu.hide(); hud.show()
	camera_lock = true

func find_owner(id: int) -> int:
	for u in units.values():
		if u.owner == id: return u.id
	return 0

const SPELL935=preload("res://scripts/spells935.gd")
const FX935=preload("res://scripts/spell_art935.gd")
var live935=[]
const ART917=preload("res://scripts/combat_art917.gd")
var spare917=[]
var procs917=[]
var stamp917={}
var events917=[]
func take917():
	var n:MeshInstance3D
	if spare917.is_empty():
		n=MeshInstance3D.new()
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world.add_child(n)
	else:
		n=spare917.pop_back()
		if n.has_meta("comet971"): n.get_meta("comet971").hide()
		n.transform=Transform3D.IDENTITY
		n.show()
	return n

func recycle917(n):
	if not is_instance_valid(n): return
	if not n is MeshInstance3D or spare917.size()>=128:
		n.queue_free()
		return
	n.hide()
	spare917.append(n)

func clear_match():
	for e in live935: e.node.queue_free()
	live935.clear()
	for n in spare917: n.queue_free()
	for e in procs917: e.node.queue_free()
	spare917.clear()
	procs917.clear()
	stamp917.clear()
	events917.clear()
	for m in models.values():
		if m.has("ice935"): m.ice935.queue_free()
		m.node.queue_free()
	models.clear(); units.clear()
	for p in shots:
		if is_instance_valid(p.get("node")): p.node.queue_free()
	shots.clear()
	for e in effects:
		if is_instance_valid(e.node): e.node.queue_free()
	effects.clear()
	state_wait976.clear(); state_sent976.clear(); motion_stamp976.clear(); last_net976=0.; last_server976=-1.; next_id = 1; received_serial=-1; remote_clock932=0.; snapshot_time=0.; pending_parts.clear(); match_time = 0; wave_time = 1; wave_num = 0; ended = false; winner = -1
	team_kills = [0,0]
	relics=[0.0,0.0]
	for n in relic_nodes: n.show()
	shop.hide(); score.hide()

func begin_match(c: Dictionary):
	clear_match()
	difficulty = c.diff
	var ids = peers.keys()
	ids.sort()
	var counts = [0,0]
	for id in ids:
		var t = 0 if counts[0] < c.blue and (counts[0] <= counts[1] or counts[1] >= c.red) else 1
		var pc = peers[id]
		var preferred=int(pc.get("team",2))
		if preferred==0 and counts[0]<c.blue: t=0
		elif preferred==1 and counts[1]<c.red: t=1
		var u = spawn_hero(t,counts[t],pc.hero,id,pc.d,pc.f)
		counts[t] += 1
		if id == 1: local_id = u.id
	for t in [0,1]:
		var target_count = c.blue if t == 0 else c.red
		while counts[t] < target_count:
			spawn_hero(t,counts[t],rng.randi_range(0,D.HEROES.size()-1),0,rng.randi_range(0,D.SPELLS.size()-1),rng.randi_range(0,D.SPELLS.size()-1))
			counts[t] += 1
		var sign_x = -1.0 if t == 0 else 1.0
		spawn_structure(t,"tower",Vector3(sign_x*15,0,0),1650.0)
		spawn_structure(t,"tower",Vector3(sign_x*32,0,0),1900.0)
		spawn_structure(t,"core",Vector3(sign_x*48,0,0),3000.0)
	playing = true; menu.hide(); hud.show(); camera_lock = true
	camera_focus = units[local_id].pos
	match_message = "상대 코어를 파괴하세요!"; message_time = 4.0

func base_unit(t: int, kind: String, p: Vector3, hp: float) -> Dictionary:
	var u = {"id":next_id,"team":t,"kind":kind,"pos":p,"dest":p,"hp":hp,"maxhp":hp,"mp":0.0,"maxmp":0.0,"ad":20.0,"ap":0.0,"armor":0.0,"mr":0.0,"range":1.0,"speed":0.0,"as":1.0,"atk":0.0,"target":0,"owner":0,"hero":-1,"yaw":PI/2 if t==0 else -PI/2,"moving":false,"attack_anim":0.0,"dead":false,"respawn":0.0,"stun":0.0,"slow":0.0,"shield":0.0,"shield_time":0.0,"buff":0.0,"guard":0.0,"ignite":0.0,"ignite_src":0,"last_hit":0,"last_hit_time":0.0,"level":1,"xp":0.0,"gold":0.0,"kills":0,"deaths":0,"assists":0,"cd":[0.0,0.0,0.0,0.0,0.0,0.0],"items":[-1,-1,-1,-1,-1,-1],"item_cd":[0.0,0.0,0.0,0.0,0.0,0.0],"spells":[0,1],"attack_move":false,"stack":0,"retreat":false,"crit":0.0,"haste":0.0,"lifesteal":0.0,"drain":0.0,"reflect":false,"regen":false,"chain":false,"ghost":false,"fortify":0.0,"last_magic":-10.0,"last_skill":-1,"ranks":[1,1,1,0],"set_name":"","set_count":0,"exhaust":0.0,"reflect_spell":0.0,"history":[],"history_tick":0.0,"marked":0,"mark_timer":0.0}
	next_id += 1; units[u.id] = u
	return u

func spawn_hero(t: int, slot: int, hero_index: int, owner: int, d: int, f: int) -> Dictionary:
	var h = D.HEROES[hero_index]
	var p = Vector3(-44 if t==0 else 44,0,(slot-2)*2.2)
	var u = base_unit(t,"hero",p,h.hp)
	u.hero = hero_index; u.owner = owner; u.level = 3; u.gold = 1500.0; u.xp = 0.0; u.spells = [d,f]
	recalc(u,true)
	return u

func spawn_structure(t: int, kind: String, p: Vector3, hp: float):
	var u = base_unit(t,kind,p,hp)
	u.armor = 40.0; u.mr = 40.0; u.ad = 105.0 if kind == "tower" else 0.0; u["range"] = 8.8 if kind == "tower" else 0.0; u["as"] = 0.72

func spawn_wave():
	wave_num += 1
	for t in [0,1]:
		for i in range(6 if wave_num%3 != 0 else 7):
			var kind = "melee" if i<3 else ("caster" if i<6 else "siege")
			var side = -1 if t==0 else 1
			var p = Vector3(side*(40+floori(i/3.0)*1.8),0,(i%3-1)*1.4)
			var u = base_unit(t,kind,p,340.0 if kind=="melee" else (240.0 if kind=="caster" else 520.0))
			u.maxhp+=wave_num*5; u.hp=u.maxhp
			u.ad = (18.0 if kind=="melee" else (24.0 if kind=="caster" else 40.0))+wave_num*0.6
			u["range"] = 1.0 if kind=="melee" else 5.3; u.speed=3.5; u["as"]=0.75; u.armor=6.0; u.mr=6.0

func recalc(u: Dictionary, full: bool = false):
	var h = D.HEROES[u.hero]
	var oldhp = u.maxhp; var oldmp = u.maxmp
	u.maxhp=h.hp+(u.level-1)*79.0; u.maxmp=h.mp+(u.level-1)*14.0; u.ad=h.ad+(u.level-1)*3.8; u.ap=0.0; u.armor=h.armor+(u.level-1)*3.0; u.mr=h.mr+(u.level-1)*1.5; u.speed=h.speed; u["range"]=h["range"]; u["as"]=h["as"]+(u.level-1)*0.018; u.crit=0.0; u.haste=0.0; u.lifesteal=0.0; u.drain=0.0; u.reflect=false; u.regen=false; u.chain=false; u.ghost=false
	if u.hero==3:
		var lv=u.level-1
		u.maxhp=560.+100.*lv
		u.maxmp=420.+45.*lv
		u.ad=52.+2.8*lv
		u.armor=22.+4.2*lv
		u.mr=30.+1.3*lv
		u["as"]=.625*(1.+.02*lv)
	for i in range(6):
		if u.items[i]<0: continue
		var item = D.ITEMS[i][u.items[i]]
		var key = {"hp":"maxhp","mp":"maxmp"}.get(item[2],item[2])
		u[key] += item[3]
		match item[4]:
			"lifesteal": u.lifesteal += 0.16
			"haste": u.haste += 18.0
			"crit": u.crit += 0.25
			"hp": u.maxhp += 160.0
			"ap": u.ap += 25.0
			"speed": u.speed += 0.55
			"drain": u.drain+=0.14
			"mp": u.maxmp+=150
			"reflect": u.reflect=true
			"regen": u.regen=true
			"chain": u.chain=true
			"ghost": u.ghost=true
	var groups={"공격":0,"마력":0,"수호":0,"기동":0}
	for i in range(6):
		if u.items[i]<2: continue
		var item=D.ITEMS[i][u.items[i]]; var tag="공격" if item[2] in ["ad","as"] else ("마력" if item[2]=="ap" else ("기동" if item[2]=="speed" else "수호"))
		groups[tag]+=1
	u.set_name=""; u.set_count=0
	for tag in groups:
		var n=groups[tag]
		if n>=2:
			if n>u.set_count: u.set_name=tag; u.set_count=n
			match tag:
				"공격": u.ad+=10; u["as"]+=0.10 if n>=4 else 0.0; u.crit+=0.12 if n>=4 else 0.0
				"마력": u.ap+=18; u.haste+=18 if n>=4 else 0.0
				"수호": u.maxhp+=120; u.armor+=15 if n>=4 else 0; u.mr+=15 if n>=4 else 0
				"기동": u.speed+=0.25
	u.hp = u.maxhp if full else clampf(u.hp+u.maxhp-oldhp,1.0,u.maxhp) if not u.dead else 0.0
	u.mp = u.maxmp if full else clampf(u.mp+u.maxmp-oldmp,0.0,u.maxmp)

func _physics_process(delta):
	if not playing: return
	if not ended and (not online or hosting):
		simulate(delta)
		if hosting:
			snapshot_time += delta
			if snapshot_time >= 0.05:
				snapshot_time-=0.05; push_snapshot()
	elif not ended:
		# Clock slewing protects animation phases from packet jitter.
		remote_clock932+=delta
		match_time+=delta*clampf(1.+(remote_clock932-match_time-delta)*5.,.90,1.10)
		for u in units.values():
			for i in range(6): u.cd[i]=maxf(0,u.cd[i]-delta); u.item_cd[i]=maxf(0,u.item_cd[i]-delta)
			u.attack_anim=maxf(0,u.attack_anim-delta)

func kane_rate912(u:Dictionary)->float:
	if u.kind!="hero" or u.hero!=1 or u.get("fan_end",0.0)<=match_time: return 1.0
	return (4.75+.25*skill_rank(u,1))/maxf(.1,u["as"])

func kane_landing913(u:Dictionary,dir:Vector3)->Vector3:
	return u.pos+dir*5.6

func kairon_release923(_u,_i,_p,_rank):
	pass

func kairon_tick923(_u)->bool:
	return false

# Snowball's recast is immune to new hostile contacts, not to existing DoTs.
var primary_basic986=false
var kane_q_hit988=false
func recall_interrupt986(u:Dictionary):
	if not u.has("recall_end986"):return
	u.erase("recall_end986")
	u.erase("recall_type988")
	if u.owner==0:u.recall_seek988=match_time+9.0
	u.recall_next986=maxf(float(u.get("recall_next986",0.)),match_time+4.0)

func recall_tick986(_u:Dictionary,_dt:float)->bool:
	return false

var periodic_target985:int=-1
func snow_immune985(v:Dictionary)->bool:
	return v.has("snow_flight935")

func periodic_damage985(id:int,src:int,raw:float,dtype:String,_mode:int=0):
	damage(id,src,raw,dtype)

# Keep the winning duration with the unit for remote clients and late visibility.
func air_left980(u:Dictionary)->float:
	return maxf(0.,float(u.get("air_end980",0.))-match_time)

func apply_stun969(v:Dictionary,seconds:float,ice:bool=false):
	if seconds<=0. or v.kind=="shrine" or snow_immune985(v): return
	recall_interrupt986(v)
	if v.stun<=0.: v.erase("frozen969")
	if ice: v.frozen969=match_time+seconds
	if seconds>v.stun:
		v.span969=seconds
		v.stun=seconds

func move_slow923(u)->float:
	if u.get("root961",0.)>match_time: return 0.
	var factor=1.
	if u.slow>0: factor=.81 if u.hero==2 and u.shield>0 and u.get("wall923",0.)>match_time else .62
	if u.get("damp961",0.)>match_time: factor=minf(factor,.75)
	if u.get("iceslow961",0.)>match_time: factor=minf(factor,.7)
	if u.get("frost961",0.)>match_time: factor=minf(factor,.6)
	if u.get("capacitor986",0.)>match_time:factor*=.8
	return factor*(1.25 if u.get("icewalk961",0.)>match_time else 1.)

func kane_tick912(_u:Dictionary)->bool:
	return false

var shrine_id981=0
var shrine_basic_src981=0

func shrine_object981()->Dictionary:
	if units.has(shrine_id981) and units[shrine_id981].kind=="shrine": return units[shrine_id981]
	for v in units.values():
		if v.kind=="shrine":
			shrine_id981=v.id
			return v
	return {}

func create_shrine981():
	if relic_nodes.size()<5: return
	var crystal=base_unit(2,"shrine",relic_nodes[4].position,3.)
	crystal.hp=0.
	crystal.dead=true
	crystal.speed=0.
	crystal["range"]=0.
	shrine_id981=crystal.id

# This reveal is private to the attacking team and does not grant true sight
# through the attacker's own mist/blind status.
func hit_reveal981(v:Dictionary,a:Dictionary,duration:float=2.5):
	if v.dead or a.is_empty() or v.team==a.team or a.team not in [0,1] or v.kind!="hero": return
	var times=v.get("hit_reveal981",[0.,0.])
	times[a.team]=maxf(times[a.team],match_time+duration)
	v.hit_reveal981=times

func shrine_hit981(v:Dictionary,a:Dictionary):
	if v.dead or a.is_empty() or a.kind!="hero" or a.dead or a.team not in [0,1]: return
	v.hp=maxf(0.,v.hp-1.)
	heal(a,minf(90.,a.maxhp*.04))
	a.shield=maxf(a.shield,minf(120.,a.maxhp*.05))
	a.shield_time=maxf(a.shield_time,3.)
	effect(v.pos,1.1,Color("ffda77"),.24)
	if v.hp>0.: return
	v.dead=true
	v.target=0
	relics[4]=120.
	# Lock the adaptive choice when claimed: compare purchased contribution,
	# with a champion role fallback if neither stat is invested in yet.
	var base_ad=float(D.HEROES[a.hero].ad)+(a.level-1)*3.8
	if a.hero==3: base_ad=52.+(a.level-1)*2.8
	var bonus_ad=maxf(0.,a.ad-base_ad-(18. if a.get("shrine_stat981","")=="ad" and a.get("shrine980",0.)>match_time else 0.))
	var bonus_ap=maxf(0.,a.ap-(30. if a.get("shrine_stat981","")=="ap" and a.get("shrine980",0.)>match_time else 0.))
	a.shrine_stat981="ap" if bonus_ap>bonus_ad*1.67 or (bonus_ap<.1 and bonus_ad<.1 and a.hero in [3,5,9,11]) else "ad"
	a.shrine980=match_time+60.
	recalc(a)
	effect(a.pos,1.75,Color("ffd36c"),.8)
	if a.id==local_id:
		match_message="여명 수정 획득 · 적응형 능력치 강화"
		message_time=2.8

func tick_relics979(dt: float):
	for i in range(relics.size()):
		var p: Vector3 = relic_nodes[i].position
		if i==4:
			var crystal=shrine_object981()
			if crystal.is_empty(): continue
			if relics[i]>0.:
				relics[i]=maxf(0.,relics[i]-dt)
			if relics[i]==0. and crystal.dead:
				crystal.dead=false
				crystal.hp=3.
				crystal.pos=p
				crystal.dest=p
				call("rebuild_cells78")
			crystal.pos=p
			crystal.dest=p
			crystal.stun=0.
			crystal.slow=0.
			crystal.target=0
			relic_nodes[i].show()
			continue
		if relics[i]<0.:
			relics[i]+=dt
			if relics[i]>=0.:
				for hero in units.values():
					if hero.kind=="hero" and not hero.dead and hero.pos.distance_to(p)<=8.5:
						heal(hero,(hero.maxhp-hero.hp)*.16)
						if hero.hero!=0: hero.mp=minf(hero.maxmp,hero.mp+(hero.maxmp-hero.mp)*.16)
				effect(p,8.5,Color("90e5a8"),.65)
				relics[i]=90.
		elif relics[i]>0.:
			relics[i]=maxf(0.,relics[i]-dt)
		else:
			for hero in units.values():
				if hero.kind!="hero" or hero.dead or hero.pos.distance_to(p)>=1.25: continue
				heal(hero,(hero.maxhp-hero.hp)*.08)
				if hero.hero!=0: hero.mp=minf(hero.maxmp,hero.mp+(hero.maxmp-hero.mp)*.08)
				relics[i]=-2.5
				effect(p,8.5,Color("77dca9"),2.5)
				break
		relic_nodes[i].visible=relics[i]==0.

func simulate(dt: float):
	match_time += dt; wave_time -= dt; ai_time -= dt
	tick_relics979(dt)
	if wave_time<=0:
		spawn_wave(); wave_time=25.0
	var ai_tick = ai_time<=0
	if ai_tick: ai_time=0.16 if difficulty==3 else (0.22 if difficulty==2 else (0.42 if difficulty==0 else 0.31))
	for u in units.values():
		if u.dead:
			if u.kind=="hero":
				u.respawn-=dt
				for i in range(6): u.cd[i]=maxf(0,u.cd[i]-dt); u.item_cd[i]=maxf(0,u.item_cd[i]-dt)
				if u.respawn<=0: respawn(u)
			continue
		if u.mark_timer>0 and (u.mark_timer<=dt or not units.has(u.marked) or units[u.marked].dead):
			SPELL935.reset(u)
		u.exhaust=maxf(0,u.exhaust-dt); u.reflect_spell=maxf(0,u.reflect_spell-dt); u.mark_timer=maxf(0,u.mark_timer-dt); u.fortify=maxf(0,u.fortify-dt); u.atk=maxf(0,u.atk-dt*minf(.7 if u.get("frost961",0.)>match_time else 1.,.85 if u.get("coldchain986",0.)>match_time else 1.)); u.attack_anim=maxf(0,u.attack_anim-dt); u.stun=maxf(air_left980(u),u.stun-dt); u.slow=maxf(0,u.slow-dt); u.buff=maxf(0,u.buff-dt); u.guard=maxf(0,u.guard-dt); u.shield_time=maxf(0,u.shield_time-dt)
		if u.shield_time<=0: u.shield=0.0
		if u.ignite>0:
			u.ignite=maxf(0,u.ignite-dt); periodic_damage985(u.id,u.ignite_src,22.0*dt,"true")
			if u.dead: continue
		if u.kind=="hero":
			if u.has("shrine980") and match_time>=u.shrine980:
				u.erase("shrine980"); recalc(u)
			for i in range(6):
				u.cd[i]=maxf(0,u.cd[i]-dt); u.item_cd[i]=maxf(0,u.item_cd[i]-dt)
			u.history_tick+=dt
			if u.history_tick>=0.20:
				u.history_tick=0; u.history.append(u.pos)
				if u.history.size()>11: u.history.pop_front()
			u.gold+=6.0*dt if match_time>=60 else 0.0; u.mp=minf(u.maxmp,u.mp+((15.0 if float(u.get("akane_awake_until820",0.0))>match_time else 10.0) if u.hero==0 else ((8.+.8*(u.level-1))/5. if u.hero==3 else u.maxmp*0.003))*dt)
			var base_regen=((5.5+.5*(u.level-1))/5. if u.hero==3 else 1.6)
			u.hp=minf(u.maxhp,u.hp+((4.0 if u.regen else base_regen)+(base_regen if "pulse951" in u.get("v71_effects",[]) else 0.))*dt)
			if recall_tick986(u,dt):continue
			if u.has("snow_flight935"):
				SPELL935.fly(self,u,dt)
				continue
			if u.hero==1 and kane_tick912(u): continue
			if u.hero==2 and kairon_tick923(u): continue
			if ai_tick and u.owner==0 and not u.has("cast75"): hero_ai(u)
		elif u.kind in ["melee","caster","siege"]:
			if ai_tick: minion_ai(u)
		elif u.kind=="tower":
			if ai_tick: tower_ai(u)
		if u.stun>0:
			u.moving=false; continue
		if u.kind not in ["core","shrine"]: act_unit(u,dt)
	for i in range(shots.size()-1,-1,-1):
		var s = shots[i]
		if s.target!=0 and units.has(s.target) and not units[s.target].dead:
			s.dir=(units[s.target].pos-s.pos).normalized()
		var old=s.pos; s.pos+=s.dir*s.speed*(minf(dt,s.life) if s.get("double920",false) or s.has("mark_slot935") else dt); s.life-=dt
		var candidates=[]
		if s.target!=0:
			if units.has(s.target): candidates.append(units[s.target])
		elif not s.pierce and (s.get("akane_reflected812",false) or s.get("double920",false) or s.has("mark_slot935")):
			var nearest_entry=INF
			var nearest_hit=null
			for id in units:
				var other=units[id]
				if other.dead or snow_immune985(other) or other.team==s.team or id in s.hit or (other.kind=="shrine" and not s.get("shrine_basic981",false)): continue
				if other.kind in ["tower","core"] and not s.get("structure_ok",false): continue
				if other.kind=="core" and protected_core(other.team): continue
				var entry=shot_entry884(other,old,s.pos,s.width)
				if entry>=nearest_entry: continue
				var rr=(.65*float(other.get("size979",1.)) if other.kind=="hero" else (1.25 if other.kind in ["tower","core"] else .43))+s.width
				if segment_dist(other.pos,old,s.pos)<rr:
					nearest_hit=other
					nearest_entry=entry
			if nearest_hit!=null: candidates.append(nearest_hit)
		else: candidates=units.values()
		for v in candidates:
			if v.dead or v.team==s.team or v.id in s.hit or (v.kind=="shrine" and not s.get("shrine_basic981",false)): continue
			if s.target!=0 and v.id!=s.target: continue
			if v.kind in ["tower","core"] and not s.get("structure_ok",false): continue
			if s.target==0 and v.kind=="core" and protected_core(v.team): continue
			var radius=0.65*float(v.get("size979",1.)) if v.kind=="hero" else (1.25 if v.kind in ["tower","core"] else 0.43)
			if segment_dist(v.pos,old,s.pos)<radius+s.width:
				if snow_immune985(v):
					if s.target!=0: s.life=0.0; break
					continue
				if s.get("akane_reflected812",false):
					var entry=shot_entry884(v,old,s.pos,float(s.width))
					if is_finite(entry): s.pos=old+s.dir.normalized()*entry
					# Stop both the projectile and its attached trail at first contact.
					if is_instance_valid(s.get("node")): s.node.hide()
					effect(s.pos,.68,Color("ff557e"),.18)
				var parried=akane_parry812(v,int(s.src),float(s.damage),str(s.dtype),-s.dir)
				if parried:
					s.life=0.0
					break
				item_secondary821=bool(s.get("item_secondary821",false))
				item_crit822=bool(s.get("crit822",false))
				projectile_source=s.get("structure_ok",false) or item_secondary821
				akane_projectile812=true
				akane_reflected812=bool(s.get("akane_reflected812",false))
				var impact=s.damage
				if s.get("support949",false) and v.kind!="hero": impact*=.5
				if s.get("rocket949",false) and v.kind=="hero": impact+=minf(180.,.08*maxf(0.,v.maxhp-v.hp))
				if v.get("practice_dummy87",false) and s.get("structure_ok",false) and not item_secondary821 and not s.get("double920",false):
					practice_basic_target960=v.id
				var before971=v.hp+v.shield
				if s.get("shrine_basic981",false): shrine_basic_src981=s.src
				primary_basic986=s.get("structure_ok",false) and s.target!=0 and not item_secondary821
				kane_q_hit988=bool(s.get("kane_q988",false))
				damage(v.id,s.src,impact,s.dtype); s.hit.append(v.id)
				kane_q_hit988=false
				primary_basic986=false
				shrine_basic_src981=0
				if s.get("lead913",0)>0 and units.has(s.src) and (v.dead or v.hp+v.shield<before971):
					var at971=shot_entry884(v,old,s.pos,s.width)
					var contact971=old+s.dir.normalized()*at971 if is_finite(at971) else v.pos
					units[s.src].hit971=[match_time,contact971,s.lead913]
				practice_basic_target960=-1
				akane_projectile812=false; akane_reflected812=false; item_secondary821=false; item_crit822=false
				projectile_source=false
				if s.get("rocket949",false) and units.has(s.src):
					effect(v.pos,2.25,D.HEROES[6].color,.22)
					for nearby in units.values():
						if nearby.id==v.id or nearby.team==s.team or nearby.dead or nearby.kind in ["tower","core"]: continue
						if nearby.pos.distance_squared_to(v.pos)<=2.25*2.25:
							damage(nearby.id,s.src,s.damage*.65,"physical")
				if s.has("mark_slot935"): SPELL935.hit(self,s,v)
				if s.slow>0: v.slow=maxf(v.slow,s.slow)
				if float(s.get("akane_counter_stun820",0.0))>0.0 and not v.dead and float(v.get("stasis83_until",0.0))<=match_time: apply_stun969(v,float(s.akane_counter_stun820))
				if not s.pierce or (s.get("support949",false) and v.kind=="hero"): s.life=0.0; break
		if s.life<=0:
			recycle917(s.get("node"))
			shots.remove_at(i)
	# Remove expired minions after iteration.
	for id in units.keys():
		if units[id].dead and units[id].kind in ["melee","caster","siege"]:
			units.erase(id)

# Earliest entry along the reflected projectile segment.
func shot_entry884(u:Dictionary,a:Vector3,b:Vector3,width:float)->float:
	var ab=b-a
	var length=ab.length()
	if length<.00001: return 0.0
	var dir=ab/length
	var delta:Vector3=u.pos-a
	var t=delta.dot(dir)
	var radius=(.65 if u.kind=="hero" else (1.25 if u.kind in ["tower","core"] else .43))+width
	var d2=delta.length_squared()-t*t
	if d2>radius*radius: return INF
	var reach=sqrt(maxf(0.0,radius*radius-d2))
	if t+reach<0.0 or t-reach>length: return INF
	return maxf(0.0,t-reach)

func segment_dist(p: Vector3,a: Vector3,b: Vector3) -> float:
	var ab=b-a
	if ab.length_squared()<0.00001: return p.distance_to(a)
	return p.distance_to(a+ab*clampf((p-a).dot(ab)/ab.length_squared(),0,1))

func in_base(u: Dictionary) -> bool:
	return u.pos.x < -43.0 if u.team==0 else u.pos.x>43.0

func respawn(u: Dictionary):
	if u.has("shrine980"):
		u.erase("shrine980"); u.erase("shrine_stat981"); recalc(u)
	u.dead=false; u.retreat=false; u.history.clear(); u.mark_timer=0.0; u.exhaust=0.0; u.reflect_spell=0.0; u.hp=u.maxhp; u.mp=u.maxmp; u.pos=Vector3(-44 if u.team==0 else 44,0,rng.randf_range(-4,4)); u.dest=u.pos; u.target=0; u.guard=1.5; u.ignite=0.0; u.stun=0.0; u.slow=0.0; u.shield=0.0

func protected_core(t: int) -> bool:
	for u in units.values():
		if u.team==t and u.kind=="tower" and not u.dead: return true
	return false

func nearest(u: Dictionary, radius: float, heroes_only: bool = false, prefer_minion: bool = false) -> int:
	var best=0; var dist=radius
	for v in units.values():
		if v.dead or v.team==u.team or (heroes_only and v.kind!="hero"): continue
		if v.kind=="core" and protected_core(v.team): continue
		var d=u.pos.distance_to(v.pos)
		if prefer_minion and v.kind=="hero": d+=3.0
		if d<dist: dist=d; best=v.id
	return best

func hero_ai(u: Dictionary):
	if u.gold>=450 and in_base(u):
		for i in range(6):
			if u.items[i]==-1:
				buy(u,i,0 if u.hero in [0,1,2,4,6,7,8,10] else 1); break
			elif u.items[i]<4 and u.gold>850:
				buy(u,i,u.items[i]+2); break
	var enemy = nearest(u,11.0,true)
	if u.retreat and u.hp/u.maxhp>0.86: u.retreat=false
	if u.retreat:
		u.target=0; u.dest=Vector3(-46 if u.team==0 else 46,0,u.pos.z*0.35)
		if enemy!=0 and u.cd[4]<=0: cast(u,4,u.dest)
		return
	if enemy!=0:
		var e=units[enemy]; var dist=u.pos.distance_to(e.pos)
		var enemy_tower=false
		for v in units.values():
			if v.team!=u.team and v.kind=="tower" and not v.dead and e.pos.distance_to(v.pos)<8.8 and u.pos.distance_to(v.pos)<10.0:
				var minion_near=false
				for a in units.values():
					if a.team==u.team and not a.dead and a.kind in ["melee","caster","siege"] and a.pos.distance_to(v.pos)<8.0: minion_near=true; break
				if not minion_near: enemy_tower=true; break
		if not enemy_tower or e.hp<e.maxhp*0.15:
			u.target=enemy
			if dist<9.0 and u.cd[0]<=0: cast(u,0,e.pos)
			if dist<5.0 and u.cd[1]<=0 and rng.randf()<0.65: cast(u,1,e.pos)
			if dist>u["range"] and dist<7.5 and u.cd[2]<=0 and difficulty>0: cast(u,2,e.pos)
			if dist<5.5 and u.cd[3]<=0 and e.hp<e.maxhp*0.65: cast(u,3,e.pos)
			if dist<4.0 and e.hp<e.maxhp*0.35 and u.cd[5]<=0: cast(u,5,e.pos)
			if u["range"]>4 and dist<2.5 and u.atk>0.20 and difficulty>0:
				u.target=0; u.dest=clamp_pos(u.pos+(u.pos-e.pos).normalized()*3.0)
			return
	var near=nearest(u,9.0,false,true)
	u.target=near
	if near==0: u.dest=Vector3(48 if u.team==0 else -48,0,clampf(u.pos.z,-3,3))

func minion_ai(u: Dictionary):
	u.target=nearest(u,7.8,false,true)
	if u.target==0: u.dest=Vector3(48 if u.team==0 else -48,0,clampf(u.pos.z,-2,2))

func tower_ai(u: Dictionary):
	var best=0; var bd=1000.0
	for v in units.values():
		if v.team==u.team or v.dead or v.kind in ["core","tower"]: continue
		var d=u.pos.distance_to(v.pos)
		if d>u["range"]: continue
		var priority=d+(20.0 if v.kind=="hero" else 0.0)
		if v.kind=="hero" and v.last_hit_time>match_time-2.0 and units.has(v.last_hit) and units[v.last_hit].team==u.team and units[v.last_hit].kind=="hero": priority=d-30.0
		if priority<bd: bd=priority; best=v.id
	u.target=best

func clamp_pos(p: Vector3) -> Vector3:
	return Vector3(clampf(p.x,-52,52),0,clampf(p.z,-7.9,7.9))

func move_unit(u: Dictionary, goal: Vector3, dt: float):
	if u.speed<=0: return
	var d=goal-u.pos; d.y=0
	if d.length()<0.12: u.moving=false; return
	var speed=u.speed*move_slow923(u)*(1.30 if u.buff>0 else 1.0)
	var step=d.normalized()*minf(d.length(),speed*dt)
	var p=clamp_pos(u.pos+step)
	for o in obstacles:
		if absf(p.x-o.pos.x)<o.size.x and absf(p.z-o.pos.z)<o.size.y:
			var a=clamp_pos(Vector3(u.pos.x,0,p.z)); var b=clamp_pos(Vector3(p.x,0,u.pos.z))
			if absf(a.x-o.pos.x)>=o.size.x or absf(a.z-o.pos.z)>=o.size.y: p=a
			elif absf(b.x-o.pos.x)>=o.size.x or absf(b.z-o.pos.z)>=o.size.y: p=b
			else: p=clamp_pos(u.pos+Vector3(0,0,-signf(o.pos.z))*speed*dt)
	if not u.ghost:
		for other in units.values():
			if other.id==u.id or other.dead or other.kind in ["tower","core"]: continue
			var sep=p-other.pos; var dist=sep.length(); var limit=0.63 if u.kind=="hero" and other.kind=="hero" else 0.40
			if dist<limit and dist>0.01: p=clamp_pos(p+sep.normalized()*minf(0.12,limit-dist))
	u.moving=u.pos.distance_to(p)>0.001; u.pos=p; u.yaw=atan2(d.x,d.z)

func act_unit(u: Dictionary,dt: float):
	u.moving=false
	if u.attack_move and u.target==0: u.target=nearest(u,maxf(6.5,u["range"]+0.25))
	if u.target!=0 and (not units.has(u.target) or units[u.target].dead): u.target=0
	if u.target!=0:
		var v=units[u.target]
		var radius=1.2 if v.kind in ["tower","core"] else 0.22
		var dist=u.pos.distance_to(v.pos)
		if dist<=u["range"]+radius+(0.7 if u.hero==10 and not u.moving else 0.0):
			u.yaw=atan2(v.pos.x-u.pos.x,v.pos.z-u.pos.z)
			if u.atk<=0 and not (v.kind=="core" and protected_core(v.team)):
				basic_attack(u,v)
			return
		if u.speed>0: move_unit(u,v.pos,dt)
		return
	if u.speed>0: move_unit(u,u.dest,dt)

# Calibrated pseudo-random critical strikes. A miss raises the next chance,
# a hit resets it; the long-run rate remains the displayed stat.
var crit_prd_cache84:Dictionary={}

func crit_coefficient84(chance:float)->float:
	var key=roundi(chance*10000.0)
	if crit_prd_cache84.has(key): return float(crit_prd_cache84[key])
	var p=clampf(float(key)/10000.0,0.0001,0.9999)
	var lo=0.0
	var hi=p
	for step in range(24):
		var c=(lo+hi)*0.5
		var survival=1.0
		var expected=1.0
		var attempt=1
		while survival>0.00000001 and attempt<200000:
			survival*=1.0-minf(1.0,c*attempt)
			expected+=survival
			attempt+=1
		if 1.0/expected<p: lo=c
		else: hi=c
	var result=(lo+hi)*0.5
	crit_prd_cache84[key]=result
	return result

func roll_crit84(u:Dictionary)->bool:
	var chance=clampf(float(u.get("crit",0.0)),0.0,1.0)
	var key=roundi(chance*10000.0)
	if int(u.get("crit_key84",-1))!=key:
		u.crit_key84=key
		u.crit_misses84=0
	if key<=0: return false
	if key>=10000: return true
	var misses=int(u.get("crit_misses84",0))
	var hit=rng.randf()<minf(1.0,crit_coefficient84(chance)*(misses+1))
	u.crit_misses84=0 if hit else misses+1
	return hit

func attack_crit_multiplier919(u:Dictionary)->float:
	return 2.30 if "crit_amp" in u.get("v71_effects",[]) else 2.0

func attack_roll920(u:Dictionary,raw:float)->float:
	u.last_crit84=roll_crit84(u)
	if not u.last_crit84: return raw
	if "crit_amp" in u.get("v71_effects",[]): item_flash917(u,"crit_amp")
	return raw*attack_crit_multiplier919(u)

func grants_hit_recovery940(target:Dictionary)->bool:
	return target.kind not in ["tower","core"]

func basic_attack(u: Dictionary,v: Dictionary):
	var bonus_as=.20 if float(u.get("tide_until822",0.0))>match_time else 0.0
	if "phantom821" in u.get("v71_effects",[]) and float(u.get("phantom_until821",0.0))>match_time: bonus_as+=.06*int(u.get("phantom_stack821",0))
	if "ultdrive821" in u.get("v71_effects",[]) and float(u.get("ultdrive_until821",0.0))>match_time: bonus_as+=.25
	u.atk=1.0/((u["as"]+bonus_as)*kane_rate912(u)); u.attack_anim=0.32
	var raw=u.ad
	u.last_crit84=false
	if u.kind=="hero":
		u.stack+=1

		if u.hero==4 and u.stack%3==0: raw+=22.0
		if v.kind not in ["tower","core"]: raw=attack_roll920(u,raw)
		if u.hero==8 and u.stack%3==0: damage(v.id,u.id,45+u.ap*0.3,"magic")
		if u.hero==7 and u.hp<u.maxhp*0.45 and grants_hit_recovery940(v): heal(u,raw*0.13)
		if u.chain and u.stack%3==0:
			for a in units.values():
				if a.id!=v.id and not a.dead and a.team!=u.team and a.pos.distance_to(v.pos)<2.8: damage(a.id,u.id,45+u.ad*0.25,"magic"); break
		if u.hero in [5,11] and u.stack%3==0 and v.kind=="hero":
			raw+=12.+2.*u.level+.30*u.ap
		if u.hero==11 and u.stack%3==0:
			var ally=ally_near(u,u.pos,4.0); ally.shield=maxf(ally.shield,35+u.ap*0.2); ally.shield_time=2.5
		if u.hero==5 and u.stack%3==0 and grants_hit_recovery940(v):
			for a in units.values():
				if a.team==u.team and a.kind=="hero" and not a.dead and a.pos.distance_to(u.pos)<4.0: heal(a,25.0+u.ap*0.15)
	if u["range"]>3.0:
		var shot_count=shots.size()
		projectile(u,v.pos,raw,"physical",v.id,false,16.0,0.13,0.0)
		if shots.size()>shot_count: shots[-1].crit822=bool(u.last_crit84)
	else:
		item_crit822=bool(u.last_crit84)
		if v.get("practice_dummy87",false): practice_basic_target960=v.id
		primary_basic986=true
		damage(v.id,u.id,raw,"physical")
		primary_basic986=false
		practice_basic_target960=-1
		item_crit822=false
	if u.id==local_id: sound("hit")

func projectile(u: Dictionary, point: Vector3, raw: float, dtype: String, target: int=0, pierce: bool=false, speed: float=16.0, width: float=0.25, slow: float=0.0):
	var dir=(point-u.pos).normalized()
	if dir.length()<0.1: dir=Vector3(sin(u.yaw),0,cos(u.yaw))
	shots.append({"art917":ART917.kind(u,target,dtype,speed),"pos":u.pos+dir*0.45,"dir":dir,"team":u.team,"src":u.id,"target":target,"damage":raw,"dtype":dtype,"pierce":pierce,"speed":speed,"width":width,"life":1.4 if target!=0 else (0.86 if speed>=30 else 0.68),"hit":[],"slow":slow,"node":null})

func akane_parry812(_v:Dictionary,_src:int,_raw:float,_dtype:String,_incoming:Vector3)->bool:
	return false

func damage(id: int,src: int,raw: float,dtype: String):
	if not units.has(id): return
	var v=units[id]
	if v.dead or (snow_immune985(v) and periodic_target985!=id) or (v.kind=="core" and protected_core(v.team)) or float(v.get("stasis83_until",0.0))>match_time: return
	if units.has(src) and units[src].exhaust>0: raw*=0.65
	if v.guard>0: raw*=0.22 if v.hero==0 else 0.45
	var defense=v.armor if dtype=="physical" else (v.mr if dtype=="magic" else 0.0)
	if v.get("erode961",0.)>match_time: defense*=.85
	if v.kind=="hero":
		if dtype=="physical" and float(v.get("carve_until821",0.0))>match_time: defense*=1.0-.05*int(v.get("carve_stack821",0))
		if dtype=="magic" and float(v.get("mshred_until821",0.0))>match_time: defense*=1.0-.05*int(v.get("mshred_stack821",0))
		if dtype in ["physical","magic"] and "balance821" in v.get("v71_effects",[]) and float(v.get("balance_until821",0.0))>match_time: defense+=4.0*ceili(float(v.get("balance_stack821",0))/2.0)
	# Apply percentage penetration before flat penetration, excluding structures.
	if units.has(src) and v.kind not in ["tower","core"]:
		var attacker=units[src]
		var dual_pen=.05*floori(float(attacker.get("balance_stack821",0))/2.0) if "balance821" in attacker.get("v71_effects",[]) and float(attacker.get("balance_until821",0.0))>match_time else 0.0
		if dtype=="physical": defense=maxf(0.0,defense*(.75 if bool(attacker.get("akane_q_pen831",false)) else 1.0)*(1.0-clampf(float(attacker.get("armor_pct83",0.0))+dual_pen,0.0,.65))-float(attacker.get("armor_pen",0.0)))
		elif dtype=="magic": defense=maxf(0.0,defense*(1.0-clampf(float(attacker.get("magic_pct83",0.0))+dual_pen,0.0,.65))-float(attacker.get("magic_pen",0.0)))
	if v.hero==6 and v.hp<v.maxhp*0.35: raw*=0.83
	if dtype in ["physical","magic"]:
		raw*=minf(.82 if v.get("capacitor986",0.)>match_time else 1.,.88 if v.get("jadeguard986",0.)>match_time else 1.)
	var amount=raw*100.0/(100.0+maxf(0.0,defense))
	if amount>0.:recall_interrupt986(v)
	# Marksmen: taper large champion crits after mitigation, before shields and lifesteal.
	if amount>290.0 and v.kind=="hero" and dtype=="physical" and projectile_source and item_crit822 and not item_secondary821:
		var shooter:Dictionary=units.get(src,{})
		if shooter.get("kind")=="hero" and shooter.hero in [1,10]:
			amount=290.0+(amount-290.0)*0.25
	# Akane R requires actual enemy champion damage, not proximity credit.
	if amount>0.0 and v.kind=="hero" and not v.get("practice_dummy87",false) and units.has(src):
		var contributor:Dictionary=units[src]
		if contributor.kind=="hero" and contributor.team!=v.team:
			if not v.has("hits975"): v.hits975={}
			v.hits975[src]=match_time
			v.latest975=src
		if contributor.kind=="hero" and contributor.hero==0 and contributor.team!=v.team:
			var recent:Dictionary=v.get("akane_damage_times834",{})
			recent[src]=match_time
			v.akane_damage_times834=recent
	var practice_before87=float(v.hp)+float(v.shield) if v.get("practice_dummy87",false) else 0.0
	if v.shield>0:
		var absorbed=minf(v.shield,amount); v.shield-=absorbed; amount-=absorbed
	v.hp=maxf(0.0,v.hp-amount)
	if units.has(src):
		var a=units[src]; a.last_hit=id; a.last_hit_time=match_time
		if a.kind=="hero" and dtype=="physical" and a.lifesteal>0 and grants_hit_recovery940(v) and not kane_q_hit988:
			var recovery=amount*a.lifesteal
			if "overheal821" in a.get("v71_effects",[]) and (attack_source or projectile_source):
				var surplus=maxf(0.0,recovery-(a.maxhp-a.hp))
				if surplus>0.0 and a.ignite<=0.0 and float(a.get("wound71",0.0))<=match_time:
					item_flash917(a,"overheal821")
					a.shield=maxf(a.shield,minf(a.maxhp*.08,a.shield+surplus)); a.shield_time=maxf(a.shield_time,5.0)
			if recovery>0 and a.hp<a.maxhp: item_flash917(a,"lifesteal")
			heal(a,recovery)
		if a.kind=="hero" and dtype=="magic" and a.drain>0 and grants_hit_recovery940(v):
			if amount>0 and a.hp<a.maxhp: item_flash917(a,"drain")
			heal(a,amount*a.drain)
		if (v.reflect and dtype=="physical" or v.reflect_spell>0) and a.kind=="hero" and a.id!=v.id and not a.dead and not snow_immune985(a):
			if amount>0.:recall_interrupt986(a)
			a.hp=maxf(1,a.hp-amount*(0.22 if v.reflect_spell>0 else 0.12))
		if v.reflect and dtype=="physical" and a.kind=="hero" and amount>0: item_flash917(a,"thorns")
	if amount>8 and (v.kind=="hero" or v.kind in ["tower","core"]): effect(v.pos,0.5,Color("fff0b0"),0.16)
	if v.get("practice_dummy87",false):
		var actual=maxf(0.0,practice_before87-float(v.hp)-float(v.shield))
		if actual>0.0 and src==local_id:
			practice_dirty960=true
			if id==practice_basic_target960 and dtype=="physical" and (attack_source or projectile_source) and not item_secondary821:
				v.practice_basic960=actual
			if float(v.get("practice_total87",0.0))<=0.0: v.practice_first87=match_time
			v.practice_total87=float(v.get("practice_total87",0.0))+actual
			v.practice_hit87=actual
			v.practice_last87=match_time
		if v.hp<=0.0: v.hp=1.0
	elif v.hp<=0: kill(v,src)

func heal(u: Dictionary,amount: float):
	if not u.dead: u.hp=minf(u.maxhp,u.hp+amount*(0.6 if u.ignite>0 else 1.0))

func kill(v: Dictionary,src: int):
	if v.dead: return
	if v.kind=="hero":
		SPELL935.reset(v)
		v.erase("recall_end986")
		v.erase("recall_type988")
		v.premium_shop988=false
		v.recall_heal986=false
		v.erase("snow_flight935")
		v.erase("air_end980")
		v.snow_serial935=v.get("snow_serial935",0)+1
	v.dead=true; v.target=0; v.moving=false
	effect(v.pos,1.25,team_color(v.team),0.45)
	if v.kind=="hero":
		v.deaths+=1; v.respawn=5.0+v.level*1.25+minf(12.0,match_time/100.0)
		if src!=0: team_kills[1-v.team]+=1
	elif v.kind=="core":
		ended=true; winner=1-v.team
		if hosting:
			finish_match.rpc(winner)
			push_snapshot()
	var reward=250.0 if v.kind=="hero" else (150.0 if v.kind=="tower" else (60.0 if v.kind=="siege" else 26.0))
	var xp=160.0+v.level*15.0 if v.kind=="hero" else (100.0 if v.kind=="tower" else 40.0)
	var xp_count=0
	for a in units.values():
		if a.kind=="hero" and a.team!=v.team and not a.dead and (a.pos.distance_to(v.pos)<16.0 or a.id==src): xp_count+=1
	for a in units.values():
		if a.kind!="hero" or a.team==v.team or (a.dead and v.kind!="hero"): continue
		if a.id==src:
			if v.kind!="tower" or v.get("inhibitor",false): a.gold+=reward
			if v.kind=="hero": a.kills+=1
		elif v.kind=="hero" and a.id in v.get("assist975",[]):
			a.gold+=75.0; a.assists+=1
		elif v.get("inhibitor",false): a.gold+=65.0
		if a.dead: continue
		if a.hero==9 and a.pos.distance_to(v.pos)<8.0: heal(a,18+0.08*a.ap); a.mp=minf(a.maxmp,a.mp+12)
		if a.pos.distance_to(v.pos)<16.0 or a.id==src:
			a.xp+=xp/maxi(1,xp_count)
			while a.level<18 and a.xp>=180.0+a.level*100.0:
				a.xp-=180.0+a.level*100.0; a.level+=1; recalc(a)

func area(u: Dictionary,p: Vector3,r: float,raw: float,dtype: String, stun: float=0.0,slow: float=0.0,cone: bool=false):
	var direction=Vector3(sin(u.yaw),0,cos(u.yaw))
	for v in units.values():
		if v.team==u.team or v.dead or snow_immune985(v) or v.pos.distance_to(p)>r: continue
		if cone and (v.pos-u.pos).normalized().dot(direction)<0.25: continue
		damage(v.id,u.id,raw,dtype)
		apply_stun969(v,stun); v.slow=maxf(v.slow,slow)
	effect(p,r,D.HEROES[u.hero].color,0.35)

func ally_near(u: Dictionary,p: Vector3,r: float) -> Dictionary:
	var best=u; var d=r
	for v in units.values():
		if v.team!=u.team or v.dead or v.kind!="hero" or v.id==u.id: continue
		var dist=v.pos.distance_to(p)
		if dist<d and v.pos.distance_to(u.pos)<7.0: best=v; d=dist
	return best

func dash(u: Dictionary,p: Vector3,r: float):
	var a=u.pos
	var d=p-a
	u.pos=clamp_pos(a+d.normalized()*minf(r,d.length())); u.dest=u.pos; u.target=0
	effect(a,0.65,D.HEROES[u.hero].color,0.24); effect(u.pos,0.7,D.HEROES[u.hero].color,0.27)

func cast(u: Dictionary,i: int,p: Vector3):
	if i<0 or i>5 or u.dead or u.cd[i]>0: return
	if u.stun>0 and not (i>=4 and u.spells[i-4]==4): return
	if i>=4:
		cast_spell(u,i,p); return
	var h=D.HEROES[u.hero]
	if u.mp<h.cost[i] or (i==3 and u.level<6): return
	u.mp-=h.cost[i]; u.cd[i]=h.cd[i]*100.0/(100.0+u.haste); u.attack_anim=0.38
	var dir=(p-u.pos).normalized()
	if dir.length()>0.01: u.yaw=atan2(dir.x,dir.z)
	var rank=skill_rank(u,i)
	var ad=u.ad*(1+0.055*(rank-1)); var ap=u.ap*(1+0.065*(rank-1)); var lv=u.level
	match u.hero:
		0:
			match i:
				0: area(u,u.pos,3.1,44.0+ad*0.95,"physical",0.0,0.0,true)
				1: u.guard=1.1; effect(u.pos,0.95,h.color,0.6)
				2: dash(u,p,4.2); area(u,u.pos,2.0,35.0+ad*0.70,"physical")
				3: area(u,u.pos,5.1,120.0+ad*1.8+lv*6.0,"physical",0.5)
		2: kairon_release923(u,i,p,rank)
		3:
			match i:
				0: projectile(u,p,85.0+ap*0.70+lv*4.0,"magic",0,false,16.0,0.4)
				1: area(u,u.pos+dir*minf(7.0,u.pos.distance_to(p)),3.0,76.0+ap*0.6+lv*3.0,"magic",0.0,2.2)
				2: dash(u,p,4.6)
				3: area(u,u.pos+dir*minf(7.5,u.pos.distance_to(p)),4.5,200.0+ap*.98+lv*7.0,"magic",0.5)
		4:
			match i:
				0: projectile(u,p,45.0+ad*1.15,"physical",0,true,18.0,0.25)
				1: u.guard=1.7; u.buff=3.5; effect(u.pos,0.8,h.color,0.6)
				2: dash(u,p,5.0); area(u,u.pos,1.8,50.0+ad*0.8,"physical")
				3:
					var e=nearest_to_point(u,p,6.0)
					if e!=0:
						dash(u,units[e].pos,6.0); damage(e,u.id,140.0+ad*1.7+(units[e].maxhp-units[e].hp)*0.13,"physical")
		5:
			match i:
				0:
					projectile(u,p,68.+ap*.78+lv*4.,"magic",0,true,17.,.35,1.2)
					shots[-1].support949=true
				1:
					var a=ally_near(u,p,4.0)
					heal(a,95.0+ap*0.55+lv*5.0)
					effect(a.pos,0.85,h.color,0.45)
				2:
					var a=ally_near(u,p,4.0)
					a.shield=100.0+ap*0.6+lv*4.0; a.shield_time=3.5; a.buff=2.8
					effect(a.pos,0.85,h.color,0.45)
				3:
					for a in units.values():
						if a.team==u.team and a.kind=="hero" and a.pos.distance_to(u.pos)<6.0 and not a.dead:
							heal(a,160.0+ap*0.8+lv*8.0); a.shield=110.0+ap*0.35; a.shield_time=4.0; a.stun=0.0; a.slow=0.0
					area(u,u.pos,4.5,60.+rank*40.+ap*.35,"magic")
					effect(u.pos,6.0,h.color,0.65)
		6:
			var bonus_hp=maxf(0.,u.maxhp-h.hp-(lv-1)*79.)
			var bonus_armor=maxf(0.,u.armor-h.armor-(lv-1)*3.)
			match i:
				0:
					projectile(u,p,65+ad*.7+bonus_armor*.55,"physical",0,false,18,0.45,1.3)
					shots[-1].rocket949=true
				1: u.shield=200+u.maxhp*0.13; u.shield_time=4.0
				2: dash(u,p,4.8); area(u,u.pos,2.6,80+ad*.55+bonus_hp*.04,"physical",0.9)
				3:
					area(u,u.pos,5.0,140+50.*(rank-1)+ap*.6+bonus_hp*.055,"magic",1.2)
					for v in units.values():
						if not v.dead and not snow_immune985(v) and v.team!=u.team and v.kind=="hero" and v.pos.distance_to(u.pos)<5: v.pos=v.pos.move_toward(u.pos,2.4)
		7:
			match i:
				0: area(u,u.pos,3.5,65+ad*1.2+maxf(0.,u.maxhp-h.hp-(lv-1)*79.)*.04,"physical",0.0,0.0,true)
				1: projectile(u,p,55+ad*0.9,"physical",0,true,14,0.55,2.0)
				2: dash(u,p,3.7); u.shield=110+ad*0.65; u.shield_time=3
				3: u.buff=9.0; heal(u,u.maxhp*0.22); area(u,u.pos,3.7,100+ad*1.3+maxf(0.,u.maxhp-h.hp-(lv-1)*79.)*.055,"physical")
		8:
			match i:
				0: projectile(u,p,48+ad*1.0,"physical",0,true,22,0.22)
				1: u.guard=1.5; u.buff=3.0
				2: dash(u,p,5.5); area(u,u.pos,2.2,45+ad*0.8,"physical")
				3:
					var target=nearest_to_point(u,p,8.0)
					if target!=0: damage(target,u.id,155+ad*1.6+ap*0.7+u.stack%3*35,"magic"); effect(units[target].pos,2.0,h.color,0.6)
		9:
			match i:
				0: projectile(u,p,75+ap*0.74,"magic",0,true,15,0.35)
				1: area(u,u.pos+dir*minf(7.0,u.pos.distance_to(p)),2.4,80+ap*0.55,"magic",0.85)
				2: area(u,u.pos+dir*minf(6.0,u.pos.distance_to(p)),2.8,55+ap*0.6,"magic",0,2.6)
				3: area(u,u.pos,5.2,180+ap*1.05,"magic"); heal(u,125+ap*0.7)
		10:
			match i:
				0: projectile(u,p,82+ad*1.12,"physical",0,true,26,0.18)
				1: area(u,u.pos+dir*minf(7.0,u.pos.distance_to(p)),1.9,65+ad*0.4,"physical",0.6,1.5)
				2: dash(u,u.pos-dir*4.5,4.5)
				3: projectile(u,p,230+ad*1.85,"physical",0,true,37,0.32)
		11:
			match i:
				0:
					projectile(u,p,60.+ap*.8+lv*3.,"magic",0,true,18,.35,1.1)
					shots[-1].support949=true
				1:
					var ally=ally_near(u,p,4.0); heal(ally,75+ap*0.45); ally.shield=75+ap*0.4; ally.shield_time=3.0
				2:
					area(u,u.pos,3.5,65+lv*2.+ap*.70,"magic",0.3,1.4)
					for v in units.values():
						if not v.dead and not snow_immune985(v) and v.team!=u.team and v.kind=="hero" and v.pos.distance_to(u.pos)<3.5: v.pos=clamp_pos(v.pos+(v.pos-u.pos).normalized()*1.7)
				3:
					for a in units.values():
						if not a.dead and a.kind=="hero" and a.team==u.team and a.pos.distance_to(u.pos)<6: a.shield=180+ap*0.7; a.shield_time=5.0; a.buff=5.0
					area(u,u.pos,4.5,60.+rank*40.+ap*.35,"magic")
					effect(u.pos,6.0,h.color,0.6)
	if u.id==local_id: sound("cast")

func skill_rank(u:Dictionary,i:int)->int:
	if i==3: return 0 if u.level<6 else (1 if u.level<11 else (2 if u.level<16 else 3))
	return clampi(1+floori((u.level-3+2-i)/4.0),1,5)

func nearest_to_point(u: Dictionary,p: Vector3,r: float) -> int:
	var best=0; var dist=2.2
	for v in units.values():
		if v.dead or snow_immune985(v) or v.team==u.team or v.kind!="hero" or v.pos.distance_to(u.pos)>r: continue
		var d=v.pos.distance_to(p)
		if d<dist: dist=d; best=v.id
	return best

func cast_spell(u: Dictionary,i: int,p: Vector3):
	SPELL935.cast(self,u,i,p)

@rpc("authority","call_remote","reliable")
func spell_event935(sp:int,a:Vector3,b:Vector3,who:int):
	if playing: FX935.spawn(self,sp,a,b,who)

func buy(u: Dictionary,slot: int,index: int):
	if slot<0 or slot>5 or index<-1 or index>=D.ITEMS[slot].size(): return
	if not u.dead and not in_base(u): return
	var old=u.items[slot]
	if old==index: return
	if index==-1:
		if old>=0: u.gold+=floorf(D.ITEMS[slot][old][1]*0.7); u.items[slot]=-1; recalc(u)
		return
	var price=float(D.ITEMS[slot][index][1])
	if old>=0:
		var oldcost=float(D.ITEMS[slot][old][1])
		price-=oldcost if index>old and index%2==old%2 else floorf(oldcost*0.7)
	if u.gold<price: return
	u.gold-=price; u.items[slot]=index; recalc(u)
	if u.id==local_id: sound("buy")

func item_active(u: Dictionary,i: int):
	if i<0 or i>5 or u.items[i]<0 or u.dead or u.item_cd[i]>0: return
	var type=D.ITEMS[i][u.items[i]][4]
	match type:
		"barrier": u.shield=190.0+u.maxhp*0.08; u.shield_time=3.0
		"sprint": u.buff=4.0
		"heal": heal(u,160.0+u.ap*0.3)
		"blink": dash(u,ground_point() if u.id==local_id and not online else u.pos+Vector3(sin(u.yaw),0,cos(u.yaw))*3.0,3.0)
		"stasis": u.guard=2.0; u.stun=2.0; u.dest=u.pos; u.target=0
		_: return
	u.item_cd[i]=35.0; effect(u.pos,1.1,Color("f0d19a"),0.5)

func effect(p: Vector3,r: float,c: Color,life: float):
	if online and hosting:
		remote_effect.rpc(p,r,c,life)
	spawn_effect(p,r,c,life)

@rpc("authority","call_remote","unreliable")
func remote_effect(p: Vector3,r: float,c: Color,life: float):
	spawn_effect(p,r,c,life)

func spawn_effect(p: Vector3,r: float,c: Color,life: float):
	var n=Node3D.new(); world.add_child(n); n.position=p
	V.ring(n,Vector3(0,0.13,0),r,c,0.075)
	V.ring(n,Vector3(0,0.22,0),r*0.78,c.lightened(0.3),0.028)
	effects.append({"node":n,"life":life,"total":life})

func ground_point() -> Vector3:
	var m=get_viewport().get_mouse_position()
	var ray_origin=camera.project_ray_origin(m); var dir=camera.project_ray_normal(m)
	if absf(dir.y)<0.001: return cursor_world
	return clamp_pos(ray_origin+dir*(-ray_origin.y/dir.y))

func _unhandled_input(event):
	if not playing: return
	if pause_panel.visible and not (event is InputEventKey and event.physical_keycode==KEY_ESCAPE): return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP:
			camera_size=clampf(camera_size-2.0,14.0,37.0)
		elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
			camera_size=clampf(camera_size+2.0,14.0,37.0)
		elif event.button_index==MOUSE_BUTTON_RIGHT and not ended:
			var p=ground_point(); send_action("move",p); cursor_marker.position=p; cursor_marker.visible=true; cursor_timer=0.55
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_Q: cast_local(0)
			KEY_W: cast_local(1)
			KEY_E: cast_local(2)
			KEY_R: cast_local(3)
			KEY_D: cast_local(4)
			KEY_F: cast_local(5)
			KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6: send_action("item",event.physical_keycode-KEY_1)
			KEY_A: send_action("attackmove",ground_point())
			KEY_S: send_action("stop",0)
			KEY_Y: camera_lock=not camera_lock
			KEY_SPACE: camera_lock=true
			KEY_P: toggle_shop()
			KEY_TAB: score.visible=not score.visible; update_score()
			KEY_ESCAPE:
				if shop.visible: shop.hide()
				elif score.visible: score.hide()
				elif pause_panel.visible: pause_panel.hide()
				else: pause_panel.show()

func cast_local(i: int):
	if playing and not ended: send_action("cast",[i,ground_point()])

func send_action(kind: String, value):
	if not playing or ended: return
	if online and not hosting: net_action.rpc_id(1,kind,value)
	elif units.has(local_id): apply_action(units[local_id],kind,value)

@rpc("any_peer","call_remote","reliable")
func net_action(kind: String,value):
	if not hosting or not playing or ended: return
	var id=find_owner(multiplayer.get_remote_sender_id())
	if units.has(id): apply_action(units[id],kind,value)

func apply_action(u: Dictionary,kind: String,value):
	if kind=="buy" and value is Array and value.size()==2:
		buy(u,int(value[0]),int(value[1])); return
	if u.dead: return
	match kind:
		"move", "attackmove":
			if not value is Vector3 or not value.is_finite(): return
			var p=clamp_pos(value)
			u.attack_move=kind=="attackmove"; u.dest=p; u.target=0
			if kind=="move":
				var best=0; var bd=1.05
				for v in units.values():
					if v.dead or v.team==u.team or (v.kind=="core" and protected_core(v.team)): continue
					var d=v.pos.distance_to(p)
					if v.kind in ["tower","core"]: d-=0.8
					if d<bd: bd=d; best=v.id
				u.target=best
		"stop": u.target=0; u.dest=u.pos; u.attack_move=false
		"cast":
			if value is Array and value.size()==2 and value[1] is Vector3 and value[1].is_finite(): cast(u,int(value[0]),clamp_pos(value[1]))
		"item": item_active(u,int(value))

# Independent motion packets are useful even while reliable state is in flight.
var state_wait976:Dictionary={}
var state_sent976:Dictionary={}
var state_seq976=0
var motion_stamp976:Dictionary={}
var last_net976=0.0
var last_server976=-1.0

func push_snapshot():
	if not hosting: return
	var peers=multiplayer.get_peers()
	if peers.is_empty(): return
	var batch=[]
	for u in units.values():
		batch.append([u.id,u.pos,u.yaw,u.moving,u.attack_anim,u.hp,u.dead,u.target,u.get("blink935",0)])
		if batch.size()>=10:
			motion976.rpc(match_time,batch); batch=[]
	if not batch.is_empty(): motion976.rpc(match_time,batch)
	var ready=[]
	for peer in peers:
		if not state_wait976.has(peer) and (ended or match_time-float(state_sent976.get(peer,-10.))>=.16): ready.append(peer)
	if ready.is_empty(): return
	var arr=[]
	for u in units.values():
		var row=u.duplicate(false)
		for field in ["history","hits975","latest975","assist975","akane_damage_times834","nav_path827","cut932"]:
			row.erase(field)
		for field in row.keys():
			if field is String and (field.begins_with("item76_") or field.begins_with("item_last958_")) and row[field] is float and row[field]<match_time-1.0: row.erase(field)
		arr.append(row)
	var bullets=[]
	for shot in shots:
		if not shot.has("net932"):
			bullet_serial932+=1
			shot.net932=bullet_serial932
		bullets.append([shot.pos,shot.dir,shot.team,shot.width,bool(shot.get("akane_reflected812",false)),bool(shot.get("perfect885",false)),shot.get("lead913",0),ART917.style(shot),shot.net932,shot.speed])
	var packed=var_to_bytes([arr,bullets,match_time,team_kills,ended,winner,relics]).compress(FileAccess.COMPRESSION_DEFLATE)
	state_seq976+=1
	for peer in ready:
		state_wait976[peer]=state_seq976
		state_sent976[peer]=match_time
		state976.rpc_id(peer,state_seq976,packed)

@rpc("authority","call_remote","unreliable",1)
func motion976(t:float,batch:Array):
	if hosting or not playing: return
	last_net976=Time.get_ticks_msec()*.001
	for row in batch:
		var id=int(row[0])
		if t<=float(motion_stamp976.get(id,-1.)): continue
		motion_stamp976[id]=t
		if not units.has(id): continue
		var u=units[id]
		if t<float(u.get("stamp932",-1.)): continue
		var shift:Vector3=row[1]-u.pos
		var dt=t-float(u.get("stamp932",t))
		u.velocity932=shift/dt if dt>.001 and dt<.5 and shift.length()<dt*30. and not row[6] and row[8]==u.get("blink935",0) else Vector3.ZERO
		u.pos=row[1]; u.yaw=row[2]; u.moving=row[3]; u.attack_anim=row[4]; u.hp=row[5]; u.dead=row[6]; u.target=row[7]; u.blink935=row[8]; u.stamp932=t
	if t>=last_server976:
		last_server976=t
		remote_clock932=t

@rpc("authority","call_remote","reliable",2)
func state976(serial:int,packed:PackedByteArray):
	if hosting: return
	ack976.rpc_id(1,serial)
	if not playing: return
	if serial<=received_serial: return
	var decoded=bytes_to_var(packed.decompress_dynamic(8*1024*1024,FileAccess.COMPRESSION_DEFLATE))
	if not decoded is Array or decoded.size()!=7: return
	received_serial=serial
	last_net976=Time.get_ticks_msec()*.001
	receive_snapshot(decoded[0],decoded[1],decoded[2],decoded[3],decoded[4],decoded[5],decoded[6])
	for id in motion_stamp976.keys():
		if not units.has(id): motion_stamp976.erase(id)

@rpc("any_peer","call_remote","reliable",2)
func ack976(serial:int):
	if not hosting: return
	var peer=multiplayer.get_remote_sender_id()
	if state_wait976.get(peer,-1)==serial: state_wait976.erase(peer)

func receive_snapshot(arr: Array,bullets: Array,t: float,kills: Array,finish: bool,win: int,rel: Array):
	if hosting or not playing: return
	for u in arr:
		if units.has(u.id) and float(units[u.id].get("stamp932",-1.))>t:
			var fresh=units[u.id]
			for k in ["pos","yaw","moving","attack_anim","hp","dead","target","blink935","velocity932","stamp932"]:
				if fresh.has(k): u[k]=fresh[k]
			continue
		if units.has(u.id) and u.moving and not u.dead and units[u.id].get("blink935",0)==u.get("blink935",0):
			var last=units[u.id]
			var d=t-last.get("stamp932",t)
			var shift=u.pos-last.pos
			if d>.001 and d<.2 and shift.length()<minf(3.,d*33.):
				u.velocity932=shift/d
		u.stamp932=t
	units.clear()
	for u in arr: units[u.id]=u
	var old_shots={}
	for shot in shots: old_shots[shot.get("net932",old_shots.size()+10000000)]=shot
	shots.clear()
	for b in bullets:
		var id=b[8] if b.size()>8 else -shots.size()-1
		var shot=old_shots.get(id,{"node":null,"net932":id})
		old_shots.erase(id)
		if shot.get("art917",b[7])!=b[7] or shot.get("team",b[2])!=b[2]:
			recycle917(shot.node)
			shot.node=null
		shot.pos=b[0]
		shot.dir=b[1]
		shot.team=b[2]
		shot.width=b[3]
		shot.akane_reflected812=b[4]
		shot.perfect885=b[5]
		shot.lead913=b[6]
		shot.art917=b[7]
		shot.speed=b[9] if b.size()>9 else 0.
		shot.stamp932=t
		shots.append(shot)
	for shot in old_shots.values(): recycle917(shot.node)
	if t>=last_server976:
		last_server976=t
		remote_clock932=t
	if absf(match_time-remote_clock932)>.24 or match_time==0. or finish: match_time=remote_clock932
	team_kills=kills; relics=rel
	for i in mini(relic_nodes.size(),relics.size()): relic_nodes[i].visible=relics[i]==0. or i==4
	if finish: ended=true; winner=win

@rpc("authority","call_remote","reliable")
func finish_match(t: int):
	ended=true; winner=t

func make_model(u: Dictionary) -> Dictionary:
	var n=Node3D.new(); world.add_child(n); n.position=u.pos
	var c=team_color(u.team)
	var m={}
	if u.kind=="hero": m=V.hero(n,D.HEROES[u.hero],c)
	elif u.kind in ["tower","core"]: m=V.structure(n,u.kind,c)
	else: m=V.minion(n,u.kind,c)
	m.node=n
	var h=2.55 if u.kind=="hero" else (3.8 if u.kind=="core" else (3.25 if u.kind=="tower" else 1.3))
	var width=1.55 if u.kind=="hero" else (2.3 if u.kind in ["tower","core"] else 0.85)
	var pivot=Node3D.new(); n.add_child(pivot); pivot.position=Vector3(0,h,0)
	m.bar_pivot=pivot
	var bg=V.box(pivot,Vector3.ZERO,Vector3(width,0.12,0.035),Color("172332"))
	var fg=V.box(pivot,Vector3(0,0,0.031),Vector3(width,0.085,0.035),c,0.25)
	m.bar=fg; m.bar_width=width
	if u.kind=="hero":
		var name=Label3D.new(); pivot.add_child(name); name.position=Vector3(0,0.22,0); name.font=korean_font; name.font_size=36; name.pixel_size=0.009; name.outline_size=9; name.modulate=Color.WHITE; name.text=D.HEROES[u.hero].name
		m.name_label=name
	return m

const STEAM972=preload("res://scripts/steam972.gd")
var steam972=[]
func mist_left972(observer:Dictionary)->float:
	if steam972.is_empty() or observer.kind!="hero" or observer.dead or ended: return 0.
	var left=0.
	for zone in steam972:
		if observer.team!=zone.team and observer.pos.distance_squared_to(zone.p)<=STEAM972.RADIUS*STEAM972.RADIUS and (not snow_immune985(observer) or zone.p in observer.snow_flight935.get("mist",[])):
			left=maxf(left,zone.until-match_time)
	return left

func sees972(observer:Dictionary,v:Dictionary)->bool:
	if not steam972.is_empty() and observer.team!=v.team and v.kind not in ["tower","core"] and observer.pos.distance_squared_to(v.pos)>STEAM972.SIGHT*STEAM972.SIGHT and mist_left972(observer)>0.: return false
	return visible_to(v,observer.team)

func local_sees972(v:Dictionary)->bool:
	return sees972(units[local_id],v) if units.has(local_id) else visible_to(v,local_team)

func visible_to(v:Dictionary,t:int)->bool:
	return true

func item_flash917(u,tag):
	if not playing or ended or not is_instance_valid(world): return
	var k=ART917.code(tag)
	if k<0: return
	var key=(u.id<<10)+k
	if match_time<stamp917.get(key,-1.): return
	if stamp917.size()>512:
		for old in stamp917.keys():
			if stamp917[old]<=match_time: stamp917.erase(old)
	stamp917[key]=match_time+(1.2 if tag in ["regen","heal_amp"] else .27)
	if online and hosting and events917.size()<48: events917.append([u.id,k])
	show_item917(u,k)

func show_item917(u,k):
	if procs917.size()>=60 or not is_instance_valid(camera): return
	if camera_focus.distance_squared_to(u.pos)>1024. or not local_sees972(u): return
	var n=take917()
	n.mesh=ART917.badge(k)
	n.position=u.pos+Vector3.UP
	var f=k>>4
	var life=.46 if f in [0,1,2,5,9,10] else .32
	if k==83: life=2.
	if f==13:
		life=[.58,.36,.42,.33,.65][k%16]
		if k%16 in [1,2,3]: call("play_fx81","gear958_"+str(k%16),u.pos,2)
	procs917.append({"node":n,"age":0.,"life":life,"id":u.id,"f":f,"yaw":u.yaw,"k":k})

@rpc("authority","call_remote","unreliable")
func item_batch917(batch:Array):
	if hosting or not playing or ended: return
	for row in batch:
		if units.has(row[0]): show_item917(units[row[0]],row[1])

func draw_items917(dt):
	if not events917.is_empty():
		if hosting and online: item_batch917.rpc(events917)
		events917.clear()
	for i in range(procs917.size()-1,-1,-1):
		var e=procs917[i]
		e.age+=dt
		var t=e.age/e.life
		var u=units.get(e.id)
		var n=e.node
		if t>=1. or u==null or (models.has(e.id) and not u.dead and not models[e.id].node.visible):
			recycle917(n)
			procs917.remove_at(i)
			continue
		var f=e.f
		var r=(.58+.42*smoothstep(0.,.23,t))*(1.-.95*smoothstep(.72,1.,t))
		var y=.92
		var angle=t*1.9+e.k*.69
		if f==13:
			var j=e.k%16
			if j==0 or j==3:
				angle=camera.rotation.y
				y=1.42+t*.36
				if j==0: r*=1.+.21*sin(t*PI*4.)*(1.-t)
				else: y+=.32-.64*t
			else:
				y=.13 if j==1 else .26+t*(.83 if j==4 else .35)
				r*=.56+.94*(1.-pow(1.-t,3.))
				if j==1: angle=e.yaw
		elif f in [3,11,12]:
			angle=camera.rotation.y
			y=1.26+t*.31
		elif f in [1,2,6,10]:
			y=.44+1.09*t
			if f==2: r*=1.43-t
		elif f in [4,5,7,8,9]:
			y=.37+.25*sin(t*PI)
			if f==8: r*=1.+t
			if f==9: angle=e.yaw
		n.position=u.pos+Vector3.UP*y
		n.rotation.y=angle
		n.scale=Vector3.ONE*r

func _process(dt):
	if not playing:
		if is_instance_valid(preview_root): preview_root.rotation.y+=dt*0.32
		if preview_model.has("alice961"):
			preload("res://scripts/alice_pose961.gd").pose(preview_model,{"id":0,"moving":false,"attack_anim":0.},Time.get_ticks_msec()*.001,dt)
		elif preview_model.has("rig921") and preview_model.has("node") and is_instance_valid(preview_model.node):
			preload("res://scripts/kairon_art923.gd").draw(preview_model,{"dead":false,"moving":false,"id":2,"yaw":0.,"attack_anim":0.,"shield":0.},Time.get_ticks_msec()*.001,dt)
		if preview_model.has("rig836") and is_instance_valid(preview_model.rig836):
			AKANE_RIG836.pose836(preview_model,{},Time.get_ticks_msec()*.001,dt)
			AKANE_MESH837.update837(preview_model)
		camera_focus=Vector3(0,0,0); update_camera(dt); return
	cursor_world=ground_point()
	cursor_timer-=dt
	if cursor_timer<=0: cursor_marker.hide()
	update_camera(dt)
	for id in models.keys():
		if not units.has(id): models[id].node.queue_free(); models.erase(id)
	for u in units.values():
		if not models.has(u.id): models[u.id]=make_model(u)
		var m=models[u.id]; var n=m.node
		n.visible=not u.dead and (ended or not units.has(local_id) or local_sees972(u))
		if u.dead: continue
		var goal=u.pos
		if u.has("velocity932"): goal+=u.velocity932*clampf(match_time-u.stamp932,0.,.075)
		if m.get("blink935",0)!=u.get("blink935",0) or u.has("snow_flight935"):
			n.position=u.pos
			m.blink935=u.get("blink935",0)
			if u.has("snow_flight935"): n.position.y+=.78*sin(PI*u.snow_flight935.progress)
		else: n.position=n.position.lerp(goal,1.-exp(-dt*19.))
		if n.position.distance_to(u.pos)>8.0: n.position=u.pos
		if u.kind not in ["tower","core"]: m.body.rotation.y=lerp_angle(m.body.rotation.y,u.yaw,minf(1.0,dt*18.0))
		m.bar_pivot.global_rotation=camera.global_rotation
		var fraction=clampf(u.hp/u.maxhp,0.001,1.0)
		m.bar.scale.x=fraction; m.bar.position.x=-(1.0-fraction)*m.bar_width/2.0
		if u.kind=="hero":
			var gait=sin(match_time*13.0+u.id)*0.58 if u.moving else 0.0
			m.legs[0].rotation.x=lerpf(m.legs[0].rotation.x,gait,minf(1.0,dt*15.0))
			m.legs[1].rotation.x=lerpf(m.legs[1].rotation.x,-gait,minf(1.0,dt*15.0))
			m.arms[0].rotation.x=lerpf(m.arms[0].rotation.x,-gait,minf(1.0,dt*15.0))
			var strike=-1.6 if u.attack_anim>0.0 else gait
			m.arms[1].rotation.x=lerpf(m.arms[1].rotation.x,strike,minf(1.0,dt*20.0))
			m.body.position.y=absf(gait)*0.065 + sin(match_time*3.0+u.id)*0.015
			m.body.rotation.z=lerpf(m.body.rotation.z,-gait*0.07,minf(1,dt*10))
			m.cape.rotation.x=lerpf(m.cape.rotation.x,-0.28 if u.moving else sin(match_time*2.0)*0.035,minf(1,dt*8))
			m.ring.visible=u.id==local_id or u.guard>0 or u.shield>0
		elif u.kind in ["melee","caster","siege"]:
			m.body.position.y=absf(sin(match_time*10.0+u.id))*0.07 if u.moving else 0.0
	draw_items917(dt)
	FX935.step(self,dt)
	for s in shots:
		if not is_instance_valid(s.get("node")):
			var n=take917()
			var style=ART917.style(s)
			n.mesh=ART917.bullet(style,s.team)
			if style in [1,2,3]:
				if not n.has_meta("comet971"): n.set_meta("comet971",preload("res://scripts/duel971.gd").surface(n,true,3))
				var tail=n.get_meta("comet971")
				tail.show()
				tail.material_override.set_shader_parameter("variant",float(style))
				tail.scale=Vector3(.41 if style==3 else .29,1.,1.43 if style==3 else .92)
				tail.position.z=-tail.scale.z
			var w=clampf(s.width/.25,.54,2.2)
			n.scale=Vector3(w,w,1.)
			s.node=n
		var point=s.pos+Vector3(0,0.95,0)
		if s.has("stamp932"): point+=s.dir*s.speed*clampf(match_time-s.stamp932,0.,.22)
		s.node.position=point; s.node.rotation.y=atan2(s.dir.x,s.dir.z)
	for i in range(effects.size()-1,-1,-1):
		var e=effects[i]; e.life-=dt
		if e.life<=0: e.node.queue_free(); effects.remove_at(i)
		else:
			var factor=1.0+(1.0-e.life/e.total)*0.18
			if not e.get("fixed978",false): e.node.scale=Vector3(factor,1,factor)
	message_time=maxf(0,message_time-dt)
	hud_tick-=dt
	if hud_tick<=0:
		hud_tick=0.10; update_hud()
	if shop.visible:
		last_shop_refresh-=dt
		if last_shop_refresh<=0: last_shop_refresh=1.4; refresh_shop()

func update_camera(dt: float):
	if playing and units.has(local_id) and camera_lock: camera_focus=camera_focus.lerp(units[local_id].pos,minf(1.0,dt*9.0))
	elif playing and not camera_lock:
		var m=get_viewport().get_mouse_position(); var s=get_viewport().get_visible_rect().size; var shift=Vector3.ZERO
		if m.x<10: shift.x=-1
		if m.x>s.x-10: shift.x=1
		if m.y<10: shift.z=-1
		if m.y>s.y-10: shift.z=1
		camera_focus=clamp_pos(camera_focus+shift*dt*16.0)
	camera.position=camera_focus+Vector3(0,19,23)
	camera.look_at(camera_focus,Vector3.UP)
	camera.size=lerpf(camera.size,camera_size,minf(1.0,dt*8.0))

var passive917:Button
var tooltip_dirty917=true
func update_hud():
	tooltip_dirty917=true
	if not units.has(local_id): return
	var u=units[local_id]; var h=D.HEROES[u.hero]; local_team=u.team
	var t=int(match_time)
	var text="청팀 %d  :  %d 홍팀     %02d:%02d" % [team_kills[0],team_kills[1],int(t/60),t%60]
	if ended: text="승리" if winner==u.team else "패배"
	elif u.dead: text="부활까지 %.1f초" % maxf(0,u.respawn)
	elif message_time>0: text=match_message
	else:
		var cores=[0,0]
		for v in units.values():
			if v.kind=="core": cores[v.team]=int(v.hp/v.maxhp*100)
		text+="   |   코어 %d%% / %d%%" % cores
	top_info.text=text
	info.text="%s   레벨 %d   |   체력 %d/%d   자원 %d/%d   |   %d 골드" % [h.name,u.level,int(u.hp),int(u.maxhp),int(u.mp),int(u.maxmp),int(u.gold)]
	stat_label.text="공격력 %d  주문력 %d\n방어력 %d  마법 저항력 %d\n공속 %.2f  이동 %.1f\n치명타 %d%%  가속 %d" % [int(u.ad),int(u.ap),int(u.armor),int(u.mr),u["as"],u.speed,int(u.crit*100),int(u.haste)]
	if not is_instance_valid(passive917): passive917=hud.find_child("Passive",true,false)
	passive917.tooltip_text=D.PASSIVES[u.hero]
	hp_bar.max_value=u.maxhp; hp_bar.value=u.hp; mp_bar.max_value=u.maxmp; mp_bar.value=u.mp
	for i in range(6):
		var name=h.skills[i] if i<4 else D.SPELLS[u.spells[i-4]]
		var b=skill_buttons[i]
		b.tooltip_text=("스킬 레벨 %d\n" % skill_rank(u,i)+h.desc[i]+"\n재사용 %.1f초 · 자원 %d" % [h.cd[i],h.cost[i]]) if i<4 else (name+" · 재사용 %.0f초" % D.SPELL_CD[u.spells[i-4]])
	if score.visible: update_score()

func toggle_shop():
	if not playing: return
	shop.visible=not shop.visible
	if shop.visible: refresh_shop()

func refresh_shop():
	for ch in shop_rows.get_children(): shop_rows.remove_child(ch); ch.queue_free()
	if not units.has(local_id): return
	var u=units[local_id]
	label(shop_rows,"보유 골드 %d   |   %s   |   세트: %s" % [int(u.gold),"구매 가능" if u.dead or in_base(u) else "본진에서 구매 가능", (u.set_name+" "+str(u.set_count)+"부위") if u.set_count>=2 else "없음"],17)
	label(shop_rows,"상위 장비 2부위부터 세트 효과 · 공격 / 마력 / 수호 / 기동 (주 능력치 기준)",13)
	for i in range(6):
		var group=VBoxContainer.new(); shop_rows.add_child(group)
		var header=HBoxContainer.new(); group.add_child(header)
		var l=label(header,"%d  %s" % [i+1,D.SLOTS[i]],17); l.modulate=Color("eac88a"); l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var r=GridContainer.new(); r.columns=3; group.add_child(r)
		for j in range(D.ITEMS[i].size()):
			var item=D.ITEMS[i][j]; var old=u.items[i]; var price=float(item[1])
			if old>=0: price-=D.ITEMS[i][old][1] if j>old and j%2==old%2 else floorf(D.ITEMS[i][old][1]*0.7)
			var b=button(r,"%s\n%s" % [item[0],"착용 중" if old==j else "%d G" % int(price)],func(): send_action("buy",[i,j]))
			b.custom_minimum_size=Vector2(275,55); b.size_flags_horizontal=Control.SIZE_EXPAND_FILL; b.add_theme_font_size_override("font_size",14)
			b.add_theme_color_override("font_color",Color("c7d9ef") if j<2 else (Color("c3a9f1") if j<4 else Color("efca80")))
			b.tooltip_text="%s +%s\n%s" % [D.STAT_NAMES.get(item[2],item[2]),str(item[3]),D.EFFECT_NAMES.get(item[4],"없음")]
			b.disabled=old==j or u.gold<price or (not u.dead and not in_base(u))
		var sell=button(header,"판매",func(): send_action("buy",[i,-1]))
		sell.disabled=u.items[i]<0 or (not u.dead and not in_base(u))

func update_score():
	var rows=score.find_child("Rows",true,false)
	if rows==null: return
	var s=""
	for t in [0,1]:
		s+=("청팀" if t==0 else "홍팀")+"\n"
		for u in units.values():
			if u.kind!="hero" or u.team!=t: continue
			s+="%s   레벨 %02d   %d / %d / %d   %d G%s\n" % [D.HEROES[u.hero].name,u.level,u.kills,u.deaths,u.assists,int(u.gold),"  (AI)" if u.owner==0 else ""]
		s+="\n"
	rows.text=s

func return_menu():
	playing=false; pause_panel.hide(); clear_match(); close_network(); hud.hide(); menu.show(); cursor_marker.visible=false
	status.text="혼자 플레이하거나 친구와 IP로 접속할 수 있습니다."
