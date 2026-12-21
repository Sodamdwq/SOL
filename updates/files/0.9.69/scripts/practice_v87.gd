extends "res://scripts/tactics_v83.gd"

# Isolated offline practice rules; no structures, waves, draft timer or victory.
var practice_mode87=false
var practice_field87:Node3D
var practice_menu87:PanelContainer
var practice_tools87:PanelContainer
var practice_stats87:Label
var practice_toggle960:CheckButton
var practice_reset960:Button
var practice_pick87:Label
var practice_cards87:Array[Button]=[]
var practice_hero87=0
var practice_cooldowns87=true
var practice_mana87=true
var practice_normal87:Array[Node3D]=[]
var practice_visibility87:Array[bool]=[]
const SPREAD918=[Vector3(2,0,0),Vector3(8,0,-5),Vector3(8,0,5),Vector3(-2,0,-7)]
const GROUP918=[Vector3(2,0,0),Vector3(1.18,0,-2.7),Vector3(1.18,0,2.7),Vector3(-2,0,-7)]
var practice_positions87=GROUP918
var pads918=[]
var practice_shooter882=true
var practice_shooter_toggle882:CheckButton
var practice_saved_camera87=18.0

func _ready():
 super._ready()
 # Capture map geometry only after all inherited map builders have completed.
 for child in world.get_children():
  if not child is Node3D: continue
  if child in [cursor_marker,aim_ring,target_ring,aim_line,preview_shape,target_mark,fog_node75]: continue
  practice_normal87.append(child)
 build_practice_field87()

func build_practice_field87():
 practice_field87=Node3D.new()
 practice_field87.name="PracticeCourtyard"
 world.add_child(practice_field87)
 var p=practice_field87
 V.box(p,Vector3(0,-.65,0),Vector3(50,1.2,38),Color("293b43"))
 V.box(p,Vector3(0,-.12,0),Vector3(48,.24,36),Color("526360"))
 var colors=[Color("62736b"),Color("566963"),Color("6c7a70"),Color("596b69")]
 for x in range(16):
  for z in range(12):
   V.box(p,Vector3(-22.5+x*3,.025,-16.5+z*3),Vector3(2.96,.05,2.96),colors[(x*7+z*3)%4])
 for edge in [-1,1]:
  V.box(p,Vector3(0,.46,edge*18.1),Vector3(49,.92,.8),Color("425760"))
  V.box(p,Vector3(edge*24.1,.46,0),Vector3(.8,.92,36),Color("425760"))
  V.box(p,Vector3(0,.95,edge*18.1),Vector3(49,.16,.92),Color("b1a27b"))
  V.box(p,Vector3(edge*24.1,.95,0),Vector3(.92,.16,36),Color("b1a27b"))
  for x in range(-21,22,7):
   V.box(p,Vector3(x,1.0,edge*18.1),Vector3(.9,2.0,.9),Color("344b54"))
   V.cylinder(p,Vector3(x,2.1,edge*18.1),.32,.48,.35,Color("a99e78"),0,8)
   V.ball(p,Vector3(x,2.42,edge*18.1),Vector3(.32,.48,.32),Color("f2ba6c"),1.0)
 V.ring(p,Vector3(0,.095,0),11,Color("b6a77e"),.045)
 V.ring(p,Vector3(0,.095,0),5,Color("8ba19b"),.025)
 V.ring(p,Vector3(-9,.095,0),2.2,Color("70b8c5"),.06)
 for loc in practice_positions87:
  var pad=Node3D.new()
  p.add_child(pad)
  pad.position=loc
  pads918.append(pad)
  V.ring(pad,Vector3(0,.10,0),1.25,Color("c49d63"),.045)
  V.ring(pad,Vector3(0,.10,0),.85,Color("97754b"),.035)
 for x in [-12,-6,0,6,12]:
  V.box(p,Vector3(x,.075,-12),Vector3(.08,.04,2.5),Color("b0ac8e"))
 for x in [-21,21]:
  for z in [-15,15]:
   V.cylinder(p,Vector3(x,.25,z),.8,1.1,.5,Color("536d68"),0,8)
   V.cylinder(p,Vector3(x,1.25,z),.35,.48,1.6,Color("657c75"),0,8)
   V.ball(p,Vector3(x,2.4,z),Vector3(.75,.95,.75),Color("84bcac"),.7)
 practice_field87.hide()

func build_ui():
 super.build_ui()
 var h=home.get_child(0)
 var hero_row=h.get_child(2)
 var modes=hero_row.get_child(0)
 var cards=modes.get_child(2)
 var p=PanelContainer.new(); cards.add_child(p); grow(p)
 p.add_theme_stylebox_override("panel",panel_color(Color("142b32"),Color("789a86")))
 var v=VBoxContainer.new(); p.add_child(v); v.add_theme_constant_override("separation",9)
 var img=portrait(v,4,120); img.size_flags_vertical=Control.SIZE_EXPAND_FILL
 img.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
 img.custom_minimum_size=Vector2(0,235)
 line(v,"훈련장",30,GOLD)
 var desc= line(v,"전용 연습 맵에서 챔피언, 콤보, 아이템을 자유롭게 테스트합니다.",15,MUTED)
 desc.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 button(v,"훈련 시작  ›",open_practice87).custom_minimum_size.y=50
 practice_menu87=full_panel(menu)
 var pv=VBoxContainer.new(); practice_menu87.add_child(pv); pv.add_theme_constant_override("separation",12)
 title_bar(pv,"훈련장 · 챔피언 선택","연습의 정원")
 line(pv,"연습할 챔피언을 선택하세요.",22,GOLD)
 var grid=GridContainer.new(); pv.add_child(grid); grid.columns=6; grow(grid)
 grid.add_theme_constant_override("h_separation",8); grid.add_theme_constant_override("v_separation",8)
 for i in range(D.HEROES.size()):
  var b=button(grid,D.HEROES[i].name,func():select_practice87(i))
  b.icon=atlas(i); b.expand_icon=true; b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
  b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
  b.add_theme_constant_override("icon_max_width",92)
  b.custom_minimum_size=Vector2(100,120); grow(b)
  b.tooltip_text=D.HEROES[i].role
  practice_cards87.append(b)
 practice_pick87=line(pv,"",20,GOLD)
 line(pv,"레벨 18 · 모든 스킬 최대 레벨 · 골드 100,000 · 쿨타임 및 마나 자동 충전",14,MUTED)
 var footer=HBoxContainer.new(); pv.add_child(footer)
 var ds=options(footer,"D 주문",D.SPELLS); ds.select(0)
 var fs=options(footer,"F 주문",D.SPELLS); fs.select(1)
 var go=button(footer,"훈련장 입장",func():start_practice87(ds.selected,fs.selected))
 go.custom_minimum_size=Vector2(190,40)
 practice_menu87.hide()
 practice_tools87=PanelContainer.new(); hud.add_child(practice_tools87)
 practice_tools87.set_anchors_preset(Control.PRESET_TOP_LEFT)
 practice_tools87.position=Vector2(12,65)
 practice_tools87.custom_minimum_size.x=255
 practice_tools87.add_theme_stylebox_override("panel",panel_color(Color(.04,.08,.11,.96),Color("8a936c")))
 var tools=VBoxContainer.new(); practice_tools87.add_child(tools)
 tools.add_theme_constant_override("separation",4)
 line(tools,"연습의 정원",19,GOLD)
 var cd=CheckButton.new(); tools.add_child(cd); cd.text="쿨타임 자동 초기화"; cd.button_pressed=true
 cd.toggled.connect(func(value):practice_cooldowns87=value)
 var mana=CheckButton.new(); tools.add_child(mana); mana.text="마나 무제한"; mana.button_pressed=true
 mana.toggled.connect(func(value):practice_mana87=value)
 var r=HBoxContainer.new(); tools.add_child(r)
 button(r,"골드 +10,000",practice_add_gold87)
 button(r,"체력 회복",practice_heal87)
 var r2=HBoxContainer.new(); tools.add_child(r2)
 button(r2,"레벨 1",func():practice_level87(1))
 button(r2,"레벨 18",func():practice_level87(18))
 button(r2,"더미 초기화",reset_practice_dummies87)
 practice_shooter_toggle882=CheckButton.new()
 tools.add_child(practice_shooter_toggle882)
 practice_shooter_toggle882.text="투사체 더미 공격"
 practice_shooter_toggle882.button_pressed=practice_shooter882
 practice_shooter_toggle882.toggled.connect(func(value):practice_shooter882=value)
 var group=CheckButton.new()
 tools.add_child(group)
 group.text="더미 모아 배치"
 group.button_pressed=true
 group.toggled.connect(group_dummies918)
 var row960=HBoxContainer.new()
 tools.add_child(row960)
 practice_toggle960=CheckButton.new()
 row960.add_child(practice_toggle960)
 practice_toggle960.text="피해량 표시"
 practice_toggle960.button_pressed=true
 practice_reset960=button(row960,"기록 초기화",reset_stats960)
 practice_stats87=label(tools,"",12)
 practice_toggle960.toggled.connect(toggle_stats960)
 button(tools,"챔피언 다시 선택",change_practice87)
 practice_tools87.hide()

func toggle_stats960(enabled:bool):
 practice_stats87.visible=enabled
 practice_reset960.visible=enabled
 practice_dirty960=true
 if enabled: refresh_stats960()

func reset_stats960():
 for v in units.values():
  if not v.get("practice_dummy87",false): continue
  v.practice_total87=0.
  v.practice_hit87=0.
  v.practice_basic960=0.
  v.practice_first87=0.
 practice_dirty960=true
 refresh_stats960()

func refresh_stats960():
 if not practice_dirty960 or not practice_mode87 or not practice_toggle960.button_pressed: return
 var lines:Array[String]=[]
 var sum_damage=0.
 for v in units.values():
  if not v.get("practice_dummy87",false): continue
  var total=float(v.practice_total87)
  sum_damage+=total
  var duration=maxf(1.,float(v.practice_last87)-float(v.practice_first87))
  var who="투사체" if v.get("practice_shooter882",false) else "더미 %d"%(int(v.practice_index87)+1)
  lines.append("%s   평타 %.0f   최근 %.0f   누적 %.0f   DPS %.0f"%[who,v.get("practice_basic960",0.),v.practice_hit87,total,total/duration])
 practice_stats87.text="전체 누적 피해  %.0f  ·  방어 적용 후\n"%sum_damage+"\n".join(lines)
 practice_dirty960=false

func group_dummies918(grouped:bool):
 practice_positions87=GROUP918 if grouped else SPREAD918
 for i in pads918.size(): pads918[i].position=practice_positions87[i]
 if not practice_mode87: return
 for v in units.values():
  if not v.get("practice_dummy87",false): continue
  v.practice_home87=practice_positions87[v.practice_index87]
  v.pos=v.practice_home87
  v.dest=v.pos
  if models.has(v.id): models[v.id].node.position=v.pos
 rebuild_cells78()

func practice_add_gold87():
 if not units.has(local_id): return
 units[local_id].gold+=10000.0
 v71_shop_sig=""

func practice_heal87():
 if not units.has(local_id): return
 var u=units[local_id]
 u.hp=u.maxhp; u.mp=u.maxmp

func open_practice87():
 close_network()
 mode_online=false
 home.hide(); setup.hide(); pick.hide()
 practice_menu87.show()
 select_practice87(practice_hero87)

func select_practice87(index:int):
 practice_hero87=clampi(index,0,D.HEROES.size()-1)
 for i in range(practice_cards87.size()):
  practice_cards87[i].modulate=Color("f5d99b") if i==practice_hero87 else Color.WHITE
 practice_pick87.text=D.HEROES[practice_hero87].name+" · "+D.HEROES[practice_hero87].role

func start_practice87(d:int,f:int):
 close_network()
 clear_match()
 practice_mode87=true
 practice_saved_camera87=camera_size
 practice_visibility87.clear()
 for n in practice_normal87:
  if is_instance_valid(n):
   practice_visibility87.append(n.visible)
   n.hide()
  else: practice_visibility87.append(false)
 practice_field87.show()
 practice_menu87.hide()
 # Use real champion dictionaries and combat logic, with only the dummy rules overridden.
 var u=spawn_hero(0,2,practice_hero87,1,d,f)
 local_id=u.id; local_team=0
 u.pos=Vector3(-9,0,0); u.dest=u.pos
 u.inventory=[-1,-1,-1,-1,-1,-1]; u.gold=100000.0; u.left_shop=false
 practice_level87(18)
 for i in range(practice_positions87.size()):
  var dummy_hero=int([1,4,8,3][i])
  if dummy_hero==practice_hero87: dummy_hero=10
  var dummy=spawn_hero(1,i,dummy_hero,900+i,0,1)
  dummy.practice_dummy87=true
  dummy.practice_index87=i
  dummy.practice_shooter882=i==3
  dummy.practice_next882=16.5
  dummy.practice_home87=practice_positions87[i]
  dummy.pos=dummy.practice_home87; dummy.dest=dummy.pos
  dummy.level=18; dummy.ranks=[0,0,0,0]
  dummy.inventory=[-1,-1,-1,-1,-1,-1]
  dummy.maxhp=3000.0; dummy.hp=3000.0
  dummy.armor=0.0 if i==0 else (80.0 if i==1 else 150.0)
  dummy.mr=0.0 if i==0 else (80.0 if i==1 else 150.0)
  dummy.speed=0.0; dummy.ad=0.0; dummy.ap=0.0
  dummy.reflect=false; dummy.drain=0.0; dummy.lifesteal=0.0
  dummy.practice_total87=0.0; dummy.practice_hit87=0.0
  dummy.practice_last87=-100.0; dummy.practice_first87=0.0
 rebuild_cells78()
 match_time=15.0
 wave_time=999999.0; relics.fill(999999.0)
 playing=true; ended=false; load_left=0.0
 loading.hide(); menu.hide(); hud.show()
 camera_lock=true; camera_focus=u.pos; camera_size=18.0
 practice_tools87.show()
 reset_stats960()
 match_message="훈련장 · 더미를 공격하세요."; message_time=3.0

func practice_level87(level:int):
 if not units.has(local_id): return
 var u=units[local_id]
 u.level=level; u.xp=0.0
 u.ranks=[5,5,5,3] if level==18 else [1,0,0,0]
 recalc(u,true)
 u.cd.fill(0.0); u.item_cd.fill(0.0)

func reset_practice_dummies87():
 reset_stats960()
 for v in units.values():
  if not v.get("practice_dummy87",false): continue
  v.hp=v.maxhp; v.shield=0.0; v.ignite=0.0; v.stun=0.0; v.slow=0.0
  v.practice_total87=0.0; v.practice_hit87=0.0
  v.practice_last87=-100.0; v.practice_first87=0.0
  v.practice_next882=match_time+1.4
  burn83.erase(v.id)

func change_practice87():
 return_menu()
 open_practice87()

func clear_match():
 if practice_mode87:
  practice_mode87=false
  if is_instance_valid(practice_field87): practice_field87.hide()
  for i in range(practice_normal87.size()):
   if is_instance_valid(practice_normal87[i]) and i<practice_visibility87.size():
    practice_normal87[i].visible=practice_visibility87[i]
  camera_size=practice_saved_camera87
 if is_instance_valid(practice_tools87): practice_tools87.hide()
 super.clear_match()

func return_menu():
 if is_instance_valid(practice_menu87): practice_menu87.hide()
 super.return_menu()

func clamp_pos(p:Vector3)->Vector3:
 if practice_mode87: return Vector3(clampf(p.x,-23.1,23.1),0,clampf(p.z,-17.1,17.1))
 return super.clamp_pos(p)

func in_base(u:Dictionary)->bool:
 if practice_mode87: return false
 return super.in_base(u)

func shop_allowed(u:Dictionary)->bool:
 if practice_mode87: return u.id==local_id
 return super.shop_allowed(u)

func portal_access(u:Dictionary)->bool:
 if practice_mode87: return false
 return super.portal_access(u)

func brush_index(p:Vector3)->int:
 if practice_mode87: return -1
 return super.brush_index(p)

func visible_to(v:Dictionary,t:int)->bool:
 if practice_mode87: return true
 return super.visible_to(v,t)

func update_fog75(dt:float):
 if practice_mode87:
  if is_instance_valid(fog_node75): fog_node75.hide()
  return
 super.update_fog75(dt)

func spawn_wave():
 if not practice_mode87: super.spawn_wave()

func act_unit(u:Dictionary,dt:float):
 if u.get("practice_dummy87",false):
  u.target=0; u.dest=u.practice_home87; u.moving=false
  if u.get("practice_shooter882",false) and practice_shooter882 and units.has(local_id):
   var player=units[local_id]
   var distance=u.pos.distance_to(player.pos)
   if not player.dead and distance>=.6 and distance<=17.0 and match_time>=float(u.get("practice_next882",0.0)):
    u.practice_next882=match_time+2.1
    var dir:Vector3=(player.pos-u.pos).normalized()
    u.yaw=atan2(dir.x,dir.z)
    var before=shots.size()
    # Dodgeable straight projectile using the real damage and parry path.
    projectile(u,player.pos,75.0,"magic",0,false,12.0,.30)
    if shots.size()>before:
     shots[-1].life=1.55
     shots[-1].structure_ok=false
    effect(u.pos,.8,Color("79c9ff"),.25)
  return
 super.act_unit(u,dt)

func kill(v:Dictionary,src:int):
 if v.get("practice_dummy87",false):
  v.hp=1.0
  return
 super.kill(v,src)

func grant_xp(u:Dictionary,amount:float):
 if practice_mode87: return
 super.grant_xp(u,amount)

func simulate(dt:float):
 if not practice_mode87:
  super.simulate(dt)
  return
 wave_time=999999.0; relics.fill(999999.0)
 if units.has(local_id):
  var u=units[local_id]
  if practice_mana87: u.mp=u.maxmp
 super.simulate(dt)
 if units.has(local_id):
  var u=units[local_id]
  if practice_cooldowns87:
   if not u.has("cast75"): u.cd.fill(0.0)
   u.item_cd.fill(0.0)
  if practice_mana87: u.mp=u.maxmp
  u.portal_requested=false; u.portal70=false
 for v in units.values():
  if not v.get("practice_dummy87",false): continue
  v.pos=v.practice_home87; v.dest=v.pos; v.moving=false; v.speed=0.0
  if v.hp<=1.0 or match_time-float(v.practice_last87)>3.0: v.hp=v.maxhp

func make_model(u:Dictionary)->Dictionary:
 var m=super.make_model(u)
 if not u.get("practice_dummy87",false): return m
 var body:Node3D=m.body
 for child in body.get_children():
  if child is Node3D: child.hide()
 var dummy=Node3D.new(); body.add_child(dummy)
 V.cylinder(dummy,Vector3(0,.12,0),.58,.75,.24,Color("3d4b4b"),0,12)
 V.cylinder(dummy,Vector3(0,.85,0),.14,.20,1.45,Color("6b4e35"),0,8)
 V.box(dummy,Vector3(0,1.42,0),Vector3(1.15,.8,.42),Color("a98a58"))
 V.box(dummy,Vector3(0,1.62,0),Vector3(1.62,.18,.18),Color("755338"))
 V.ball(dummy,Vector3(0,2.10,0),Vector3(.60,.64,.60),Color("c2a471"))
 V.cylinder(dummy,Vector3(0,2.43,0),.23,.34,.18,Color("58615b"),0,10)
 var shield=V.cylinder(dummy,Vector3(0,1.50,.29),.45,.45,.14,Color("9c5749"),0,16)
 shield.rotation.x=PI/2
 var center=V.cylinder(dummy,Vector3(0,1.50,.39),.19,.19,.07,Color("efcf87"),0,12)
 center.rotation.x=PI/2
 if u.get("practice_shooter882",false):
  V.ball(dummy,Vector3(0,2.58,0),Vector3(.35,.35,.35),Color("79c9ff"),1.3)
  V.ring(dummy,Vector3(0,.15,0),.88,Color("79c9ff"),.055)
 return m

func _process(dt):
 super._process(dt)
 if not practice_mode87 or not playing: return
 practice_tools87.visible=not shop.visible and not score.visible and not pause_panel.visible
 if is_instance_valid(respawn_panel75): respawn_panel75.hide()
 for n in relic_nodes: n.hide()
 if practice_tools87.visible: refresh_stats960()
 for v in units.values():
  if not v.get("practice_dummy87",false): continue
  if models.has(v.id):
   var model=models[v.id]
   model.body.rotation=Vector3.ZERO
   model.body.position.y=0.0
   if model.has("cc_track969") and model.cc_track969.visible: continue
   model.name_label.text=("투사체 더미 · "+("발사 중" if practice_shooter882 else "정지")) if v.get("practice_shooter882",false) else ("더미 %d  ·  방어 %d" % [int(v.practice_index87)+1, int(v.armor)])
