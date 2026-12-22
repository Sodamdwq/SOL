extends "res://scripts/reforge_v72.gd"

const EXTRA73 = [
 [172,"월식의 곡도",1300,{"ad":21,"crit":0.15},"",[100,107],0],
 [173,"황금 나비의 세검",2940,{"ad":43,"crit":0.22,"haste":12},"",[172,122],0],
 [174,"적련 대검",3200,{"ad":65,"crit":0.22},"crit_amp",[172,110,107],0],
 [175,"샛바람 부채",2820,{"ad":27,"as":0.30,"crit":0.22},"",[128,129,100],3],
 [176,"백금 깃 석궁",2920,{"ad":37,"as":0.22,"crit":0.22},"",[128,110],3],
 [177,"망각의 칼날",2900,{"ad":51,"armor_pen":15,"haste":12},"",[178,122],0],
 [178,"밤의 유리칼",1150,{"ad":22,"armor_pen":7},"",[100,100],0],
 [179,"유령 수확낫",3100,{"ad":48,"armor_pen":12,"lifesteal":0.08},"",[178,120],0],
 [180,"혈성 관통창",3050,{"ad":52,"armor_pen":18},"wound",[178,131,110],0],
 [181,"그림자 장막",2750,{"ad":32,"armor_pen":11,"maxhp":190,"haste":10},"",[178,125],0],
 [182,"불꽃 쌍륜",2850,{"ad":20,"as":0.32,"crit":0.22},"chain",[128,129],3],
 [183,"뇌광의 팔찌",2760,{"as":0.38,"crit":0.22,"mr":14},"",[128,129,104],3],
 [184,"마나 태엽",3020,{"ad":48,"crit":0.22,"haste":8},"",[172,110,108],0],
 [185,"안개의 발자취",1200,{"speed":0.52,"armor_pen":5},"",[109,100],4],
 [186,"서리빛 찌르개",1250,{"ad":24,"as":0.12,"armor_pen":4},"",[100,105],0],
 [187,"별무덤의 지팡이",3070,{"ap":78,"magic_pen":18,"haste":9},"",[111,130,108],1],
 [188,"핏물 성배",2860,{"ad":39,"maxhp":180,"lifesteal":0.12},"",[120,110,102],0],
 [189,"녹수정의 방패",2590,{"maxhp":310,"armor":38,"mr":16},"",[126,125,104],2],
 [190,"황혼의 향로",2220,{"ap":29,"maxhp":150,"haste":15,"maxmp":120},"heal",[123,125],5],
 [191,"항성의 천구",2600,{"ap":50,"maxmp":370,"haste":16},"",[124,123],1]
]
const PAINT_IDS73 = {100:30,101:15,102:9,103:34,104:35,105:30,106:41,107:2,108:37,109:38,110:24,111:31,120:25,121:12,122:24,123:15,124:17,125:40,126:6,127:35,128:3,129:4,130:20,131:5,140:2,141:12,142:25,143:36,144:17,145:27,146:21,147:10,148:9,149:35,150:18,151:12,152:13,153:0,154:0,155:1,156:39,157:14,160:1,161:38,162:23,163:4,164:3,165:8,166:6,167:10,168:16,169:18,170:25,171:29}
const ITEMS76=[
 [192,"태양날개의 서약",3150,{"ad":39,"crit":.35,"haste":7},"sun76",[172,110],0],
 [193,"혹한의 족쇄",2850,{"as":.24,"crit":.35},"frost76",[128,129],3],
 [194,"홍련의 장전총",3050,{"ad":42,"crit":.35},"finish76",[172,110,108],0],
 [195,"밤그림자 독침",2790,{"ad":42,"armor_pen":17},"ambush76",[178,121],0],
 [196,"화산왕의 철퇴",3100,{"ad":39,"maxhp":360,"haste":10},"rage76",[110,125,100],0],
 [197,"숲의 맹약도끼",2890,{"ad":32,"maxhp":440},"rootheal76",[120,125,102],0],
 [198,"혈철의 건틀릿",3200,{"ad":45,"maxhp":330},"bloodguard76",[110,125,100],0],
 [199,"빙하 전쟁창",2820,{"ad":30,"maxhp":300,"armor":15},"chill76",[110,102,103],0],
 [200,"사자의 방벽",2790,{"maxhp":330,"armor":40},"allyguard76",[126,125],2],
 [201,"청금의 기사갑",2950,{"maxhp":240,"armor":25,"mr":36},"bulwark76",[126,127],2],
 [202,"심연의 공전구",3080,{"ap":64,"magic_pen":22},"void76",[111,130],1],
 [203,"여명의 인도등",2350,{"maxhp":210,"ap":22,"haste":16},"aid76",[125,123],5],
 [204,"비취의 쌍월",2770,{"as":.31,"crit":.35},"quick76",[128,129],3],
 [205,"영혼 수확자의 낫",3020,{"ad":46,"armor_pen":13},"reap76",[178,120],0],
 [206,"장미 가시의 결투검",2960,{"ad":37,"crit":.35,"speed":.10},"duel76",[172,110],0],
 [207,"청해의 마도경",2640,{"ap":43,"maxmp":390,"haste":18},"mana76",[124,123],5]
]
const EFFECTS76={
 "teamheal76":"새벽의 합창: 사용 시 자신과 4.5 거리 내 아군 챔피언을 105 + 주문력 15% 회복. 45초 재사용 대기시간.",
 "blessing76":"꽃비: QWER 발동 시 가까운 체력 낮은 아군에게 45 + 주문력 12% 보호막. 12초 재사용 대기시간.",
 "spellblade76":"나비의 궤적: 스킬 발동 후 3초 내 챔피언 대상 기본 공격에 28 + 공격력 10% 추가 물리 피해. 7초 재사용 대기시간.",
 "shieldbreak76":"망각: 보호막이 있는 챔피언에게 물리 피해 20% 증가. 10초 재사용 대기시간.",
 "titan76":"용암 핵: 스킬 물리 피해에 최대 체력 1.8% 추가 피해. 6초 재사용 대기시간.",
 "piercer76":"일식: 3.5 거리 이상 떨어진 적 챔피언에게 물리 피해 적중 시 36 추가 피해. 8초 재사용 대기시간.",
 "tankhunter76":"관통탄: 방어력 75 이상 적에게 기본 공격 시 34 추가 물리 피해. 5초 재사용 대기시간.",
 "ward76":"적월 방호: 체력 90% 이상에서 적 챔피언에게 기본 공격 적중 시 60 보호막. 12초 재사용 대기시간.",
 "antimagic76":"균열: 마법 저항력 60 이상 적에게 마법 피해 적중 시 42 추가 마법 피해. 8초 재사용 대기시간.",
 "manawell76":"마나 저수지: 적 챔피언 피해 시 잃은 마나 5% + 12 회복. 10초 재사용 대기시간.",
 "resolve76":"백야의 결의: 기절 상태에서 적 챔피언에게 받는 피해 10% 감소.",
 "sun76":"태양의 불꽃: 챔피언 대상 세 번째 기본 공격에 32 + 추가 공격력 15%의 물리 피해.",
 "frost76":"동상: 기본 공격 적중 시 적 챔피언을 1.2초 둔화. 대상별 6초 재사용 대기시간.",
 "finish76":"마지막 탄환: 체력 30% 미만 적에게 기본 공격 시 45 + 공격력 15% 추가 물리 피해. 12초 재사용 대기시간.",
 "ambush76":"매복: 적 챔피언 첫 피해에 35 + 공격력 20% 추가 물리 피해. 12초 재사용 대기시간.",
 "rage76":"용암 분노: 4초 이내 챔피언 대상 기본 공격을 연속 적중할수록 피해 3% 증가 (최대 12%).",
 "rootheal76":"생명의 뿌리: 챔피언에게 기본 공격 3회 적중 시 잃은 체력 6% + 20 회복. 5초 재사용 대기시간.",
 "bloodguard76":"핏빛 방어: 적 챔피언 피해로 체력이 35% 아래에 도달할 위험이 있을 때 최대 체력 9% + 60 보호막. 45초 재사용 대기시간.",
 "chill76":"동결의 날: 적 챔피언에게 물리 피해를 주면 1.4초 둔화. 7초 재사용 대기시간.",
 "allyguard76":"연대: 주변 4 거리 안에 살아 있는 아군 챔피언이 있으면 챔피언에게 받는 피해 7% 감소.",
 "bulwark76":"청금 방호: 적 챔피언의 100 이상 단일 원시 피해를 16% 감소. 14초 재사용 대기시간.",
 "void76":"공허 파문: 마법 피해 적중 시 38 + 주문력 12% 추가 마법 피해. 9초 재사용 대기시간.",
 "aid76":"인도의 빛: 적 챔피언 피해 시 주변 체력이 가장 낮은 아군에게 45 + 주문력 18% 회복. 12초 재사용 대기시간.",
 "quick76":"쌍월의 연격: 세 번째 기본 공격에 26 추가 마법 피해.",
 "reap76":"영혼 수확: 적 챔피언 처치 시 잃은 체력 12% 회복. 15초 재사용 대기시간.",
 "duel76":"결투: 같은 적 챔피언에게 4초 안에 연속 기본 공격을 하면 두 번째 이후 피해 8% 증가.",
 "mana76":"청해의 순환: QWER 실제 발동 시 사용 마나의 18% 회복.",
 "crit_amp":"치명타 피해 200% → 230%.",
 "wound":"챔피언 공격 시 3초간 받는 회복량 감소.",
 "chain":"세 번째 기본 공격에 주변 적에게 연쇄 마법 피해.",
 "magic_hit":"기본 공격 적중 시 추가 마법 피해 35.",
 "onhit_hp":"기본 공격 적중 시 대상 현재 체력 4.5% 추가 피해.",
 "heal_amp":"받는 회복량 25% 증가.",
 "ap_amp":"총 주문력 18% 증가.",
 "regen":"전투 이탈 6초 후 매초 최대 체력 2.5% 회복.",
 "heal":"사용 시 체력 160 + 주문력 30% 회복. 35초 재사용 대기시간.",
 "barrier":"사용 시 190 + 최대 체력 8% 보호막. 35초 재사용 대기시간.",
 "stasis":"사용 시 2초 동안 피해 감소 및 행동 제한. 35초 재사용 대기시간."
}
var art76:Texture2D
var art78:Texture2D
const ART_IDS78=[100,101,102,103,104,105,106,107,108,109,110,111,120,121,122,123,124,125,126,127,128,129,130,131,140,141,142,143,144,145,146,147,148,149,150,151,152,153,154,155,156,157,160,161,162,163,164,165,166,167,168,169,170,171,172,173,174,175,176,177,178,179,180,181,182,183,184,185,186,187,188,189,190,191,192,193,194,195,196,197,198,199,200,201,202,203,204,205,206,207]
const OLD_ART78={100:30,101:15,102:40,103:34,104:35,105:56,106:41,107:17,108:37,109:38,110:23,111:31,120:5,121:48,122:24,124:14,125:9,126:6,127:33,128:3,129:4,130:20,131:49,140:2,141:50,142:44,143:53,144:26,145:27,146:21,147:10,148:28,149:8,150:60,151:42,153:1,154:0,155:39,157:57,162:12,163:45,164:11,165:13,166:7,167:25,168:16,169:18,170:58,171:61,172:47,173:43,175:46,178:32,181:51,182:52,183:36,184:54,185:55,187:29,189:59,190:19,191:22}
var art_items73:Texture2D
var art_skills73:Texture2D
var art_spells73:Texture2D
var cache73={}
var last_shop_click73=-1
var last_shop_msec73=-10000
var stat_filter73=0
var tree_scroll73:Control
var details_tabs73:TabContainer
var shop_gold73:Label
var shop_grid_scroll73:ScrollContainer
var draft_phase74=0
var draft_left74=0.0
var draft_last74=""
var draft_preview74=""
var draft_timer_label74:Label
var cast_bar75:ProgressBar
var cast_text75:Label
var respawn_panel75:PanelContainer
var respawn_faces75=[]
var respawn_labels75=[]
var fog_node75:MeshInstance3D
var fog_mat75:ShaderMaterial
var fog_tex75:ImageTexture
var fog_old75:ImageTexture
var fog_image75:Image
var map_fog_tex75:ImageTexture
var fog_tick75=0.0
var fog_blend75=1.0
const FOG_W75=192
const FOG_H75=48

func _ready():
 art_items73=load("res://assets/sol73_items.webp")
 art_skills73=load("res://assets/sol73_skills.webp")
 art_spells73=load("res://assets/sol73_spells.webp")
 for a in EXTRA73: v71_catalog[a[0]]=a.slice(1)
 load_art76()
 load_art78()
 super._ready()
 rebalance75()
 rebalance76()
 normalize_crit77()

func item_ids73()->Array:
 var out=[]
 for id in V71_EXTRA: out.append(id)
 for id in range(160,208):
  if v71_catalog.has(id): out.append(id)
 out.sort_custom(func(a,b): return item_spec(a)[1]<item_spec(b)[1] if item_spec(a)[1]!=item_spec(b)[1] else a<b)
 return out

func tile73(tex:Texture2D,idx:int,cols:int,key:String)->Texture2D:
 if tex==null: return null
 if not cache73.has(key):
  # Symmetric inset prevents adjacent tiles or the original sheet borders from bleeding.
  var rows=maxi(1,roundi(float(tex.get_height())/96.0))
  var cell=Vector2(float(tex.get_width())/cols,float(tex.get_height())/rows)
  if idx<0 or idx>=cols*rows: return null
  var t=AtlasTexture.new()
  t.atlas=tex
  t.region=Rect2(Vector2(idx%cols,floori(float(idx)/cols))*cell+Vector2(2,2),cell-Vector2(4,4))
  t.filter_clip=true
  cache73[key]=t
 return cache73[key]

func load_art78():
 # Read the new high-resolution atlas directly, without requiring an editor import.
 var im=Image.new()
 for path in ["res://assets/sol78_items.webp","user://sol78_items.webp"]:
  if FileAccess.file_exists(path) and im.load(path)==OK and im.get_size()==Vector2i(1280,1152):
   art78=ImageTexture.create_from_image(im)
   return
 var path="res://assets/sol78_items.b64.txt"
 if FileAccess.file_exists(path):
  var encoded=FileAccess.get_file_as_string(path).replace("\n","").replace("\r","").strip_edges()
  if im.load_webp_from_buffer(Marshalls.base64_to_raw(encoded))==OK and im.get_size()==Vector2i(1280,1152):
   art78=ImageTexture.create_from_image(im)

func crop_item78(tex:Texture2D,idx:int,cols:int,rows:int,key:String)->Texture2D:
 if tex==null or idx<0 or idx>=cols*rows: return null
 if not cache73.has(key):
  var cell=Vector2(float(tex.get_width())/cols,float(tex.get_height())/rows)
  var t=AtlasTexture.new()
  t.atlas=tex
  t.region=Rect2(Vector2(idx%cols,floori(float(idx)/cols))*cell,cell)
  t.filter_clip=true
  cache73[key]=t
 return cache73[key]

func item_art(id:int)->Texture2D:
 if id<0: return super.item_art(id)
 var idx=ART_IDS78.find(id)
 if idx>=0 and art78!=null: return crop_item78(art78,idx,10,9,"full78:%d"%id)
 if id>=192 and id<208 and art76!=null: return crop_item78(art76,id-192,4,4,"item76:%d"%id)
 if OLD_ART78.has(id) and art_items73!=null: return crop_item78(art_items73,OLD_ART78[id],10,7,"old78:%d"%id)
 # Do not reuse another item's picture or reference an empty atlas tile.
 return super.item_art(id)

func ability_tile(hero:int,slot:int)->Texture2D:
 if art_skills73==null or hero<0 or hero>=12 or slot<0 or slot>=5: return super.ability_tile(hero,slot)
 return tile73(art_skills73,hero*5+slot,5,"a%d:%d"%[hero,slot])

var icons935=[]
func spell_icon(i:int)->Texture2D:
 if icons935.is_empty():
  var im=Image.new()
  if im.load_webp_from_buffer(Marshalls.base64_to_raw(FileAccess.get_file_as_string("res://assets/spells935.b64")))==OK:
   for j in 9:
    var tile=im.get_region(Rect2i(j%3*256+3,floori(j/3.)*256+3,250,250))
    tile.generate_mipmaps()
    icons935.append(ImageTexture.create_from_image(tile))
 if i>=0 and i<icons935.size(): return icons935[i]
 if i==8 and art_items73!=null: return tile73(art_items73,16,10,"clarity74")
 if art_spells73==null or i<0 or i>=9: return super.spell_icon(i)
 return tile73(art_spells73,i,5,"s%d"%i)

func recommended73(hero:int)->Array:
 if hero in [1,10]: return [193,140,194,154,151,141]
 if hero in [4,8]: return [195,177,205,185,180,181]
 if hero in [3,9]: return [144,202,145,146,207,153]
 if hero in [2,6]: return [200,201,147,148,155,149]
 if hero in [5,11]: return [203,169,170,207,160,149]
 return [196,197,198,199,155,142]

func bot_shop(u:Dictionary):
 if not shop_allowed(u): return
 for id in recommended73(int(u.hero)):
  if id in inv(u): continue
  if purchase(u,id): continue
  var needed=item_spec(id)[4].duplicate()
  var held=inv(u).duplicate()
  for c in needed:
   var k=held.find(c)
   if k>=0: held[k]=-1; continue
   if purchase(u,c): return
   for sub in item_spec(c)[4]:
    var j=held.find(sub)
    if j>=0: held[j]=-1; continue
    if purchase(u,sub): return
  return

var detail947:PanelContainer
var catalog947={}
var branch_point947=Vector2.INF
var press_point947=Vector2.INF

func reset_click947():
 last_shop_click73=-1
 last_shop_msec73=-10000
 branch_point947=Vector2.INF

func _input(event):
 # A branch can move out from under the cursor immediately after the first click.
 if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
  press_point947=event.position
  if not event.double_click or not branch_point947.is_finite():
   super._input(event)
   return
  if shop.is_visible_in_tree() and last_shop_click73==v71_selected and Time.get_ticks_msec()-last_shop_msec73<=380 and event.position.distance_to(branch_point947)<=6.:
   get_viewport().set_input_as_handled()
   shop_click73(last_shop_click73,true)
   return
 super._input(event)

func shop_click73(id:int,branch:bool=false):
 var now=Time.get_ticks_msec()
 if last_shop_click73==id and now-last_shop_msec73<=380:
  reset_click947()
  v71_shop_sig=""
  send_action("purchase_path75",id)
  refresh_shop()
  return
 select_item71(id)
 last_shop_click73=id
 last_shop_msec73=now
 branch_point947=press_point947 if branch else Vector2.INF

func select_item71(id:int):
 if not units.has(local_id) or item_spec(id).is_empty(): return
 reset_click947()
 var previous=v71_selected
 v71_selected=id
 if not is_instance_valid(detail947) or not detail947.is_inside_tree():
  v71_shop_sig=""
  refresh_shop()
  return
 if previous==id and is_instance_valid(details_tabs73):
  details_tabs73.current_tab=0
  return
 var u=units[local_id]
 for changed in [previous,id]:
  for card in catalog947.get(changed,[]):
   if is_instance_valid(card): style_catalog947(card,u,changed)
 for child in detail947.get_children():
  detail947.remove_child(child)
  child.queue_free()
 render_detail947(detail947,u,0)

func item_card73(parent:Node,u:Dictionary,id:int,w:int=72,sz:int=39)->Button:
 var a=item_spec(id); var q=quote_item(u,id)
 var b=button(parent,"",func():shop_click73(id))
 b.icon=null
 b.custom_minimum_size=Vector2(w,sz+49)
 b.clip_contents=false
 # Separate layout from Button's icon/text baseline: exactly centered square art.
 var content=VBoxContainer.new()
 b.add_child(content)
 content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 content.offset_left=4; content.offset_right=-4; content.offset_top=5; content.offset_bottom=-5
 content.alignment=BoxContainer.ALIGNMENT_CENTER
 content.add_theme_constant_override("separation",1)
 content.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var picture=TextureRect.new()
 content.add_child(picture)
 picture.texture=item_art(id)
 picture.custom_minimum_size=Vector2(sz,sz)
 picture.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 picture.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 picture.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
 picture.size_flags_vertical=Control.SIZE_SHRINK_CENTER
 picture.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var name_label=Label.new()
 content.add_child(name_label)
 name_label.text=str(a[0])
 name_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 name_label.clip_text=true
 name_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
 name_label.add_theme_font_size_override("font_size",11)
 name_label.custom_minimum_size.y=16
 name_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var price_label=Label.new()
 content.add_child(price_label)
 price_label.text="%d G"%q.price
 price_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 price_label.add_theme_font_size_override("font_size",11)
 price_label.custom_minimum_size.y=16
 price_label.add_theme_color_override("font_color",Color("f5d68b") if q.ok and u.gold>=q.price and shop_allowed(u) else Color("b0b9c7"))
 price_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
 watch932(b,id)
 b.add_theme_color_override("font_color",Color("f5d68b") if q.ok and u.gold>=q.price and shop_allowed(u) else Color("b0b9c7"))
 if not catalog947.has(id): catalog947[id]=[]
 catalog947[id].append(b)
 style_catalog947(b,u,id)
 return b

func style_catalog947(b:Button,u:Dictionary,id:int):
 for mode in ["normal","hover","pressed","focus"]:
  var edge=Color("be9c5e") if id==v71_selected else (Color("5c9b7a") if id in inv(u) else [Color("46505a"),Color("718c9a"),Color("987340"),Color("8e7860"),Color("558b70")][item_tier89(id)])
  var fill=Color("233a50") if mode=="hover" else Color("17283a")
  if id==v71_selected: fill=Color("354153")
  var style=hud_style(fill,edge,4)
  if id!=v71_selected and mode=="normal": style.set_border_width_all(0)
  b.add_theme_stylebox_override(mode,style)

func ancestors73(id:int)->Array:
 var parents=[]
 for p in item_ids73():
  if id in item_spec(p)[4]: parents.append(p)
 return parents

func compact_control86(c:Control,height:float=26.0,font_size:int=12):
 c.custom_minimum_size.y=height
 c.add_theme_font_size_override("font_size",font_size)
 for mode in ["normal","hover","pressed","disabled","focus","read_only"]:
  if not c.has_theme_stylebox(mode): continue
  var style=c.get_theme_stylebox(mode).duplicate()
  style.content_margin_top=2
  style.content_margin_bottom=2
  style.content_margin_left=5
  style.content_margin_right=5
  c.add_theme_stylebox_override(mode,style)

class RecipeFork947 extends Control:
 var source:Button
 var targets:Array[Button]=[]
 func _init():
  custom_minimum_size.y=22
  mouse_filter=Control.MOUSE_FILTER_IGNORE
  size_flags_horizontal=Control.SIZE_EXPAND_FILL
 func connect_cards(top:Button,children:Array[Button]):
  source=top
  targets=children
  source.item_rect_changed.connect(queue_redraw)
  for b in targets:
   b.item_rect_changed.connect(queue_redraw)
   b.get_parent().get_parent().item_rect_changed.connect(queue_redraw)
 func segments()->Array:
  var lines=[]
  if not is_instance_valid(source) or targets.is_empty():return lines
  var inverse=get_global_transform().affine_inverse()
  var parent_pin=inverse*(source.get_global_transform()*Vector2(source.size.x*.5,source.size.y))
  var mid=roundf(size.y*.5)
  var left=parent_pin.x
  var right=left
  lines.append([parent_pin,Vector2(parent_pin.x,mid)])
  for card in targets:
   var pin=inverse*(card.get_global_transform()*Vector2(card.size.x*.5,0))
   left=minf(left,pin.x)
   right=maxf(right,pin.x)
   lines.append([Vector2(pin.x,mid),pin])
  if right-left>.01: lines.append([Vector2(left,mid),Vector2(right,mid)])
  return lines
 func _draw():
  var paths=segments()
  for link in paths: draw_line(link[0],link[1],Color("dfb86e"),2.,true)
  if targets.size()>1:
   for i in range(1,targets.size()+1):
    if targets[i-1].get_meta("owned947",false):
     draw_line(paths[i][0],paths[i][1],Color("72d9ac"),2.,true)
   draw_circle(paths[0][1],2.8,Color("ffdc93"))

func recipe_card86(parent:Node,u:Dictionary,id:int,small:bool=false,allocated:bool=false)->Button:
 var a=item_spec(id); var q=quote_item(u,id)
 var b=button(parent,"",func():shop_click73(id,true))
 b.icon=item_art(id)
 b.expand_icon=true
 b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
 b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
 b.add_theme_constant_override("icon_max_width",28 if small else 44)
 b.text="" if small else "%d G"%q.price
 compact_control86(b,29 if small else 54,11)
 b.custom_minimum_size.x=34 if small else 56
 watch932(b,id)
 b.set_meta("owned947",allocated)
 var owned=allocated or (small and id in inv(u))
 for mode in ["normal","hover","pressed","focus"]:
  var edge=Color("be9c5e") if id==v71_selected else (Color("5c9b7a") if owned else Color("465c70"))
  var fill=Color("293d4c") if mode=="hover" else Color("17283a")
  var style=hud_style(fill,edge,3)
  style.set_content_margin_all(2)
  b.add_theme_stylebox_override(mode,style)
 b.add_theme_color_override("font_color",Color("f5d68b") if q.ok and u.gold>=q.price else Color("c1cbd7"))
 return b

func recipe_branch73(parent:Node,u:Dictionary,id:int,depth:int,spent:Array=[])->Button:
 # Match the depth-first slot consumption used by quote_item.
 var bag=inv(u)
 var owned=false
 if depth>0:
  for i in range(bag.size()):
   if bag[i]==id and not i in spent:
    spent.append(i)
    owned=true
    break
 var credit=0
 if not owned:
  var reserved=spent.duplicate()
  for child in item_spec(id)[4]: credit+=credit_child(child,bag,reserved)
 var col=VBoxContainer.new(); parent.add_child(col); col.alignment=BoxContainer.ALIGNMENT_BEGIN; col.add_theme_constant_override("separation",0)
 var center=CenterContainer.new(); col.add_child(center)
 var card=recipe_card86(center,u,id,false,owned)
 if owned:
  card.text="보유"
  card.add_theme_color_override("font_color",Color("83e9be"))
  return card
 var due=int(item_spec(id)[1])-credit
 card.text="%d G"%due
 card.add_theme_color_override("font_color",Color("f5d68b") if u.gold>=due and quote_item(u,id).ok else Color("c1cbd7"))
 var parts=item_spec(id)[4]
 if parts.is_empty() or depth>=4: return card
 var fork=RecipeFork947.new()
 col.add_child(fork)
 var row=HBoxContainer.new()
 col.add_child(row)
 row.alignment=BoxContainer.ALIGNMENT_CENTER
 row.add_theme_constant_override("separation",6)
 var children:Array[Button]=[]
 for c in parts: children.append(recipe_branch73(row,u,c,depth+1,spent))
 fork.connect_cards(card,children)
 return card

func shop_undo_valid86(u:Dictionary)->bool:
 var stack:Array=u.get("shop_undo86",[])
 if stack.is_empty() or not shop_allowed(u): return false
 var last:Dictionary=stack[-1]
 return inv(u)==last.after and int(u.kills)==int(last.kills) and int(u.assists)==int(last.assists) and int(u.deaths)==int(last.deaths) and float(u.get("last_combat71",-100.0))==float(last.combat) and float(u.gold)-float(last.delta)>=0.0

func shop_undo_record86(u:Dictionary,before:Array,cds:Array,gold:float):
 if inv(u)==before and is_equal_approx(float(u.gold),gold): return
 var stack:Array=u.get("shop_undo86",[])
 var expires:Array=[]
 for cd in cds: expires.append(match_time+float(cd))
 stack.append({"mana977":u.get("undo_mana977",[0,-1.,-1.]).duplicate(),"before":before,"after":inv(u).duplicate(),"delta":float(u.gold)-gold,"expires":expires,"kills":u.kills,"assists":u.assists,"deaths":u.deaths,"combat":u.get("last_combat71",-100.0)})
 if stack.size()>12: stack.pop_front()
 u.shop_undo86=stack

func shop_undo86(u:Dictionary):
 if not shop_undo_valid86(u): return
 var stack:Array=u.shop_undo86
 var last:Dictionary=stack.pop_back()
 u.inventory=last.before.duplicate()
 if last.has("mana977"):
  u.mana_stack977=last.mana977[0]
  u.mana_next977=last.mana977[1]
  u.mana_hit_until977=last.mana977[2]
 u.gold-=float(last.delta)
 for i in range(6): u.item_cd[i]=maxf(0.0,float(last.expires[i])-match_time)
 recalc(u)
 if u.id==local_id:
  v71_shop_sig=""
  sound("buy")


func has_wound911(spec:Array)->bool:
 return spec[3] in ["wound_ap821","wound_ad821","wound_crit821","bramble83","thorn821"]

func filter_match73(a:Array)->bool:
 var stats=a[2]
 match stat_filter73:
  1: return stats.has("crit")
  2: return stats.has("armor_pen") or a[3] in ["giant83","glacier821","wound_crit821","balance821"]
  3: return stats.has("magic_pen") or a[3] in ["voidpen83","mshred821","balance821"]
  4: return stats.has("as")
  5: return stats.has("maxhp")
  6: return stats.has("maxmp")
  7: return stats.has("armor") or stats.has("mr")
  8: return stats.has("ad") and stats.has("maxhp")
  9: return a[3]!=""
  10: return a[5]==4
  11: return a[3] in ["potion_hp89","potion_mp89","potion_refill89"]
  12: return has_wound911(a)
 return true

# Categories are based on actual crafting progression, not ID alone.
func item_tier89(id:int)->int:
 var a=item_spec(id)
 if a.is_empty(): return 0
 if id>=220 and id<=243: return 4
 if a[5]==4 and id!=109: return 3
 if a[4].is_empty(): return 0
 if int(a[1])<1900: return 1
 return 2

func context_recommend89(u:Dictionary)->Array:
 var rows=[]
 for id in recommended73(u.hero):
  if id in inv(u): continue
  rows.append([id,"역할에 맞는 핵심 장비"])
  if rows.size()>=3: break
 return rows

func quick_shop935(body,u,catalog):
 var rail=VBoxContainer.new()
 rail.name="QuickShop935"
 body.add_child(rail)
 rail.add_theme_constant_override("separation",4)
 for tier in [3,4]:
  var color=Color("eac887") if tier==3 else Color("85dfbd")
  var panel=PanelContainer.new()
  rail.add_child(panel)
  panel.add_theme_stylebox_override("panel",hud_style(Color("0d1c2a"),color.darkened(.47),5))
  var column=VBoxContainer.new()
  panel.add_child(column)
  var heading=hud_label(column,"신발" if tier==3 else "물약",14,color)
  heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  var grid=GridContainer.new()
  column.add_child(grid)
  grid.columns=2
  grid.add_theme_constant_override("h_separation",3)
  grid.add_theme_constant_override("v_separation",3)
  for id in catalog:
   if (3 if id==109 else item_tier89(id))!=tier: continue
   var card=item_card73(grid,u,id,55,25)
   card.name="Quick%d"%id
   card.custom_minimum_size.y=44
   var content=card.get_child(0)
   content.get_child(1).hide()
   content.get_child(2).text="%d"%quote_item(u,id).price
   content.get_child(2).add_theme_font_size_override("font_size",10)
   content.offset_top=2
   content.offset_bottom=-2

const START938=preload("res://scripts/starter938.gd")

func order938(ids:Array):
 send_action("starter938",ids)
 v71_shop_sig=""
 refresh_shop()

var shop_stacks958=[]
func refresh_shop():
 if not is_instance_valid(shop_filters) or not units.has(local_id): return
 var u=units[local_id]
 # Do not rebuild controls on every passive gold tick: selection and double click remain stable.
 if is_instance_valid(shop_gold73): shop_gold73.text="◆ %d G"%int(u.gold)
 var suggest=shop_recommended and v71_search.is_empty()
 var kits=START938.offers(self,u) if suggest else []
 var recommendations=context_recommend89(u) if suggest and kits.is_empty() else []
 var signature=str([kits,int(u.gold) if not kits.is_empty() else 0,recommendations,inv(u),shop_recommended,shop_filter,shop_allowed(u),v71_sell_slot,v71_search,stat_filter73,int(u.gold/25),shop_undo_valid86(u),u.get("shop_undo86",[]).size()])
 for pair in shop_stacks958:
  if is_instance_valid(pair[0]): pair[0].text=stacks958(u,pair[1])
 if signature==v71_shop_sig and shop_rows.get_child_count()>0: return
 if is_instance_valid(v71_search_box) and v71_search_box.has_focus() and v71_shop_sig!="": return
 var old_grid=shop_grid_scroll73.scroll_vertical if is_instance_valid(shop_grid_scroll73) else 0
 var old_tab=details_tabs73.current_tab if is_instance_valid(details_tabs73) else 0
 v71_shop_sig=signature; shop_filters.show(); shop_tab.text="전체 아이템" if shop_recommended else "추천 아이템"
 for i in range(shop_filters.get_child_count()):
  var b=shop_filters.get_child(i); b.text=["전체","공격","마법","방어","공속","이동","보조"][i]; b.modulate=Color("f1cf83") if not shop_recommended and i==shop_filter+1 else Color.WHITE
 shop_stacks958.clear()
 catalog947.clear()
 for ch in shop_rows.get_children(): shop_rows.remove_child(ch); ch.queue_free()
 var toolbar=HBoxContainer.new(); shop_rows.add_child(toolbar); toolbar.add_theme_constant_override("separation",4); shop_gold73=label(toolbar,"◆ %d G"%int(u.gold),16)
 v71_search_box=LineEdit.new(); toolbar.add_child(v71_search_box); v71_search_box.placeholder_text="아이템 검색"; v71_search_box.text=v71_search; v71_search_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL; v71_search_box.text_submitted.connect(func(x):search71(x))
 compact_control86(v71_search_box,26,12)
 compact_control86(button(toolbar,"검색",func():search71(v71_search_box.text)),26,12)
 compact_control86(button(toolbar,"초기화",func():search71("")),26,12)
 var sf=OptionButton.new(); toolbar.add_child(sf); compact_control86(sf,26,12)
 for name in ["모든 능력치","치명타 확률","물리 관통","마법 관통","공격 속도","체력","마나","방어 / 마저","브루저","고유 효과","신발","소모품","치유 감소"]: sf.add_item(name)
 sf.selected=stat_filter73; sf.item_selected.connect(func(i): stat_filter73=i; shop_recommended=false; shop_filter=-1; v71_shop_sig=""; refresh_shop())
 var row=HBoxContainer.new(); shop_rows.add_child(row); row.add_theme_constant_override("separation",4)
 for i in range(6):
  var id=int(inv(u)[i]); var charges=item_charges89(id); var b=button(row,str(i+1)+("·%d"%charges if charges>=0 else ""),func():select_sell71(i)); decorate_button(b,item_art(id),24); compact_control86(b,30,11); b.custom_minimum_size=Vector2(48,30); b.disabled=false; watch932(b,id); b.modulate=Color("ffdb7b") if v71_sell_slot==i else Color.WHITE; attach_item_drag882(b,i)
  if id>=0:
   var ef=item_spec(id)[3]
   var txt=stacks958(u,ef)
   if txt!="":
    var badge=stack_label958(b,txt)
    shop_stacks958.append([badge,ef])
 var sell=button(row,"판매",func():send_action("sell71",v71_sell_slot)); sell.disabled=v71_sell_slot<0 or not shop_allowed(u) or (v71_sell_slot>=0 and inv(u)[v71_sell_slot]<0)
 compact_control86(sell,28,12)
 var undo=button(row,"되돌리기",func():send_action("shop_undo86",0))
 compact_control86(undo,28,12)
 undo.disabled=not shop_undo_valid86(u)
 undo.tooltip_text="최근 구매·판매·자동 조합을 취소합니다. 전투, 킬, 어시스트, 사망 또는 상점 이탈 이후에는 취소할 수 없습니다."
 label(row,"구매 가능" if shop_allowed(u) else "구매 불가",12)
 var body=HBoxContainer.new(); shop_rows.add_child(body); body.size_flags_vertical=Control.SIZE_EXPAND_FILL; body.add_theme_constant_override("separation",6)
 var catalog935=item_ids73()
 quick_shop935(body,u,catalog935)
 var left=PanelContainer.new(); body.add_child(left); left.size_flags_horizontal=Control.SIZE_EXPAND_FILL; left.add_theme_stylebox_override("panel",hud_style(Color("101f2d"),Color("485970"),4))
 var list_column=VBoxContainer.new(); left.add_child(list_column); list_column.add_theme_constant_override("separation",3)
 if not kits.is_empty():
  START938.draw(self,list_column,u,kits)
 elif not recommendations.is_empty():
  var rec_title=label(list_column,"다음 장비  ·  더블클릭하면 살 수 있는 재료부터 구매",13)
  rec_title.add_theme_color_override("font_color",Color("ecd298"))
  var rec_row=HBoxContainer.new(); list_column.add_child(rec_row); rec_row.add_theme_constant_override("separation",4)
  for entry in recommendations:
   var rec_col=VBoxContainer.new(); rec_row.add_child(rec_col); rec_col.size_flags_horizontal=Control.SIZE_EXPAND_FILL
   rec_col.add_theme_constant_override("separation",1)
   var card=item_card73(rec_col,u,int(entry[0]),147,66)
   card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
   var reason=label(rec_col,str(entry[1]),11)
   reason.custom_minimum_size.x=145
   reason.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
   reason.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
   reason.add_theme_color_override("font_color",Color("a7c8be"))
 shop_grid_scroll73=ScrollContainer.new(); list_column.add_child(shop_grid_scroll73)
 shop_grid_scroll73.custom_minimum_size=Vector2(490,0); shop_grid_scroll73.size_flags_vertical=Control.SIZE_EXPAND_FILL
 shop_grid_scroll73.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 var sections=VBoxContainer.new(); shop_grid_scroll73.add_child(sections)
 sections.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 sections.add_theme_constant_override("separation",4)
 var ids=[]
 if shop_recommended and v71_search.is_empty():
  ids=[100,101,102,105,106,109,220,221,222]+recommended73(u.hero)
  for entry in recommendations:
   if not entry[0] in ids: ids.append(entry[0])
  for id in ids.duplicate():
   for child in item_spec(id)[4]:
    if not child in ids: ids.append(child)
 else: ids=catalog935
 var groups=[[],[],[],[],[]]
 for id in ids:
  var spec=item_spec(id)
  if spec.is_empty(): continue
  if v71_search.is_empty() and stat_filter73==0 and (shop_recommended or shop_filter<0) and (id==109 or item_tier89(id)>=3): continue
  var keywords911=str(spec[0]).to_lower()
  if has_wound911(spec): keywords911+=" 치감 치유 감소 회복 감소"
  if not v71_search.is_empty() and not v71_search.to_lower() in keywords911: continue
  if not shop_recommended and shop_filter>=0 and spec[5]!=shop_filter: continue
  if not filter_match73(spec): continue
  groups[item_tier89(id)].append(id)
 for tier in [4,0,1,2,3]:
  if groups[tier].is_empty(): continue
  var heading=label(sections,["기본 아이템","중간 아이템","전설 아이템","신발","소모품"][tier],12)
  heading.add_theme_color_override("font_color",[Color("aab8c5"),Color("b9d4dc"),Color("e7c17d"),Color("c7b59d"),Color("90d4ae")][tier])
  var grid=GridContainer.new(); sections.add_child(grid); grid.columns=5
  grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  grid.add_theme_constant_override("h_separation",3); grid.add_theme_constant_override("v_separation",3)
  for id in groups[tier]: item_card73(grid,u,id,100,56)
 shop_grid_scroll73.set_deferred("scroll_vertical",old_grid)
 var detail=PanelContainer.new(); body.add_child(detail); detail.custom_minimum_size.x=430; detail.add_theme_stylebox_override("panel",hud_style(Color("101f2d"),Color("9e8050"),6))
 detail947=detail
 render_detail947(detail,u,old_tab)

func render_detail947(detail:PanelContainer,u:Dictionary,old_tab:int):
 var right=VBoxContainer.new(); detail.add_child(right); right.add_theme_constant_override("separation",3)
 var a=item_spec(v71_selected); var q=quote_item(u,v71_selected)
 var title=HBoxContainer.new(); right.add_child(title); score_icon(title,item_art(v71_selected),item_details(v71_selected),34); label(title,str(a[0])+"  ·  %d G"%q.price,15)
 var parents=ancestors73(v71_selected)
 var summary=label(right,short_stats75(v71_selected),12)
 summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 summary.custom_minimum_size.x=360
 if not parents.is_empty():
  label(right,"상위 조합 (%d)"%parents.size(),11)
  var pr=HFlowContainer.new(); right.add_child(pr)
  pr.add_theme_constant_override("h_separation",3)
  pr.add_theme_constant_override("v_separation",3)
  for p in parents: recipe_card86(pr,u,p,true)
 var tabs=TabContainer.new(); details_tabs73=tabs; right.add_child(tabs)
 tabs.size_flags_vertical=Control.SIZE_EXPAND_FILL
 tabs.add_theme_font_size_override("font_size",12)
 tabs.custom_minimum_size.y=205
 tree_scroll73=CenterContainer.new(); tree_scroll73.name="조합 트리"; tabs.add_child(tree_scroll73)
 recipe_branch73(tree_scroll73,u,v71_selected,0)
 var padding=MarginContainer.new(); padding.name="능력치 및 효과"; tabs.add_child(padding)
 for side in ["left","right","top","bottom"]: padding.add_theme_constant_override("margin_"+side,8)
 var tip_lines=item_details(v71_selected).split("\n")
 var display_lines:Array[String]=[tip_lines[0]]
 for i in range(1,tip_lines.size()):
  if tip_lines[i]=="조합 재료": break
  display_lines.append(tip_lines[i])
 var info=item_tip_content85("\n".join(display_lines),390.0,false)
 info.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 padding.add_child(info)
 tabs.current_tab=clampi(old_tab,0,1)
 var fee=int(a[1])
 for part in a[4]: fee-=int(item_spec(part)[1])
 var summary911="총 %d G  ·  보유 재료 할인 %d G"%[a[1],int(a[1])-int(q.price)]
 if not a[4].is_empty(): summary911+="  ·  조합비 %d G"%fee
 label(right,summary911,12)
 var full=q.ok and u.gold>=q.price
 var purchase_button=button(right,("완성품 구매  ·  %d G"%q.price) if full else "구매 가능한 하위템 구입",func():send_action("purchase_path75",v71_selected))
 compact_control86(purchase_button,30,13)
 purchase_button.disabled=not shop_allowed(u) or not can_purchase_path75(u,v71_selected)

# Godot native drag/drop, with server-authoritative slot swapping.
func swap_array882(a:Array,i:int,j:int):
 var old=a[i]
 a[i]=a[j]
 a[j]=old

func drag_item882(_pos:Vector2,slot:int,source:Control):
 if not playing or ended or not units.has(local_id): return null
 var bag=inv(units[local_id])
 if slot<0 or slot>=bag.size() or int(bag[slot])<0: return null
 var preview=TextureRect.new()
 preview.texture=item_art(int(bag[slot]))
 preview.custom_minimum_size=Vector2(42,42)
 preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 preview.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 preview.mouse_filter=Control.MOUSE_FILTER_IGNORE
 source.set_drag_preview(preview)
 return {"sol_inventory882":true,"slot":slot,"item":int(bag[slot])}

func can_drop_item882(_pos:Vector2,data,slot:int)->bool:
 if not playing or ended or not units.has(local_id) or not data is Dictionary: return false
 if not bool(data.get("sol_inventory882",false)): return false
 var src=int(data.get("slot",-1))
 return src>=0 and src<6 and slot>=0 and slot<6 and src!=slot and int(inv(units[local_id])[src])==int(data.get("item",-2))

func drop_item882(pos:Vector2,data,slot:int):
 if can_drop_item882(pos,data,slot): send_action("swap_item882",[int(data.slot),slot,int(data.item)])

func attach_item_drag882(b:Button,slot:int):
 b.set_drag_forwarding(drag_item882.bind(slot,b),can_drop_item882.bind(slot),drop_item882.bind(slot))

func build_ui():
 super.build_ui()
 shop.visibility_changed.connect(reset_click947)
 for i in range(item_buttons.size()): attach_item_drag882(item_buttons[i],i)
 # Reclaim vertical space from headers and remove the outer shop scroll.
 shop.offset_left=-574; shop.offset_right=574
 shop.offset_top=-310; shop.offset_bottom=310
 var sc=shop.get_child(0)
 sc.add_theme_constant_override("separation",3)
 var header=sc.get_child(0)
 for c in header.get_children():
  if c is Button: compact_control86(c,26,12)
  elif c is Label:
   c.text="아이템 상점"
   c.add_theme_font_size_override("font_size",17)
 var sub=sc.get_child(1)
 if sub is Label: sub.hide()
 shop_filters.add_theme_constant_override("separation",4)
 for c in shop_filters.get_children(): compact_control86(c,26,12)
 var old_scroll=shop_rows.get_parent()
 shop_rows.reparent(sc,false)
 shop_rows.size_flags_vertical=Control.SIZE_EXPAND_FILL
 shop_rows.add_theme_constant_override("separation",4)
 old_scroll.queue_free()
 var small_icons:Array[Texture2D]=[]
 for i in range(D.SPELLS.size()):
  var tex=spell_icon(i)
  if tex==null:
   small_icons.append(null)
   continue
  var im=tex.get_image()
  if im==null or im.is_empty():
   small_icons.append(null)
   continue
  im.resize(24,24,Image.INTERPOLATE_LANCZOS)
  small_icons.append(ImageTexture.create_from_image(im))
 for b in [spell_d,spell_f]:
  for style in ["normal","hover","pressed","disabled","focus"]:
   var frame=StyleBoxFlat.new()
   frame.bg_color=Color("182739") if style!="hover" else Color("253c54")
   frame.border_color=Color("60748a")
   frame.set_content_margin_all(4)
   frame.set_border_width_all(1)
   frame.set_corner_radius_all(3)
   b.add_theme_stylebox_override(style,frame)
  b.fit_to_longest_item=false
  b.expand_icon=false
  b.custom_minimum_size=Vector2(118,32)
  b.add_theme_font_size_override("font_size",14)
  b.add_theme_constant_override("icon_max_width",24)
  b.get_popup().add_theme_font_size_override("font_size",14)
  b.get_popup().add_theme_constant_override("icon_max_width",24)
  for i in range(b.item_count): b.set_item_icon(i,small_icons[i])
 for preview in [pick_d_icon,pick_f_icon]:
  if is_instance_valid(preview): preview.hide()
 host_start.hide()
 draft_timer_label74=Label.new()
 draft_lock.get_parent().add_child(draft_timer_label74)
 draft_lock.get_parent().move_child(draft_timer_label74,0)
 draft_timer_label74.add_theme_font_size_override("font_size",19)
 draft_timer_label74.modulate=Color("f1cf83")
 draft_timer_label74.custom_minimum_size.x=160
 minimap.mouse_filter=Control.MOUSE_FILTER_STOP
 build_match_ui75()

func enter_room937():
 draft_phase74=0
 draft_left74=0.
 super.enter_room937()

func open_pick():
 super.open_pick()
 host_start.hide()
 draft_phase74=1
 if hosting: send_draft_state()
 draft_left74=30.0
 draft_last74=""
 draft_preview74=""
 pick_locked=false
 update_pick_info()
 update_draft_clock74()

func confirm_pick():
 if draft_phase74!=1 or pick_locked: return
 if not mode_online:
  pick_locked=true
  draft_phase74=2
  draft_left74=10.0
  update_pick_info()
  update_draft_clock74()
  return
 super.confirm_pick()

func update_draft_clock74():
 if not is_instance_valid(draft_timer_label74): return
 var seconds=ceili(maxf(draft_left74,0.0))
 draft_timer_label74.text=("게임 시작  " if draft_phase74==2 else "선택 시간  ")+"%02d초"%seconds
 if draft_phase74==2:
  draft_lock.disabled=true
  draft_lock.text="선택 완료"
  pick_status.text="모든 선택 확정 · 자동 시작 대기"
 host_start.hide()

@rpc("authority","call_remote","reliable")
func draft_clock74(phase:int,seconds:int):
 if hosting or playing or not pick.visible: return
 if draft_phase74!=phase:
  draft_phase74=phase
  refresh_team_slots()
 draft_left74=float(seconds)
 update_draft_clock74()

@rpc("any_peer","call_remote","reliable")
func draft_hover74(c:Dictionary):
 if not hosting or playing or draft_phase74!=1: return
 var id=multiplayer.get_remote_sender_id()
 if not peers.has(id) or ready_picks.has(id): return
 var d=clampi(int(c.get("d",0)),0,8)
 var f=clampi(int(c.get("f",1)),0,8)
 peers[id]={"hero":clampi(int(c.get("hero",0)),0,11),"d":d,"f":f if f!=d else (d+1)%9,"team":peers[id].team,"seat936":peers[id].seat936,"akane_skin884":clampi(int(c.get("akane_skin884",0)),0,1)}

func _peer_connected(id:int):
 if hosting and not room_active937():
  multiplayer.multiplayer_peer.disconnect_peer(id)
  return
 super._peer_connected(id)

@rpc("any_peer","call_remote","reliable")
func register_player(c:Dictionary):
 if not hosting: return
 var id=multiplayer.get_remote_sender_id()
 if id<=1 or peers.has(id): return
 var team=assign936(2 if host_only936 else clampi(int(c.get("team",2)),0,2))
 if not room_active937() or team<0:
  multiplayer.multiplayer_peer.disconnect_peer(id)
  return
 super.register_player(c)
 var seats=[]
 for p in peers.values(): seats.append(p.get("seat936",0))
 for n in range(2,11):
  if n not in seats:
   peers[id].seat936=n
   break
 peers[id].team=team
 draft_last74=""
 send_draft_state()

func _peer_disconnected(id:int):
 super._peer_disconnected(id)
 if hosting and not playing:
  ready_picks.erase(id)
  send_draft_state()

func finish_draft74():
 if not ready_picks.has(1): peers[1]=config()
 var by_team=[[],[]]
 for id in ready_picks:
  if peers.has(id): by_team[peers[id].team].append(int(peers[id].hero))
 for id in peers:
  if ready_picks.has(id): continue
  var p:Dictionary=peers[id]
  var taken=by_team[p.team]
  var h=int(p.hero)
  if h in taken:
   for j in range(D.HEROES.size()):
    if not j in taken:
     h=j
     break
  p.hero=h
  p.d=clampi(int(p.d),0,8)
  p.f=clampi(int(p.f),0,8)
  if p.d==p.f: p.f=(p.d+1)%9
  taken.append(h)
  ready_picks[id]=true
 draft_phase74=2
 send_draft_state()
 refresh_team_slots()
 draft_left74=10.0
 draft_last74=""

var tip932:PanelContainer
var hover932:Control

func watch932(b,id):
 if id<0:return
 b.tooltip_text=""
 b.set_meta("hover932",id)

func inspect932():
 var node=get_viewport().gui_get_hovered_control() if shop.is_visible_in_tree() else null
 while node!=null and not node.has_meta("hover932"):node=node.get_parent_control()
 if not is_instance_valid(hover932) and node==null and not is_instance_valid(tip932):return
 if not is_instance_valid(hover932) or node!=hover932:
  if is_instance_valid(tip932):
   tip932.hide()
   tip932.queue_free()
   tip932=null
  hover932=node
  if node!=null:
   tip932=PanelContainer.new()
   tip932.mouse_filter=Control.MOUSE_FILTER_IGNORE
   var style=hud_style(Color("0a1829"),Color("cead6a"),4)
   style.set_content_margin_all(11)
   tip932.add_theme_stylebox_override("panel",style)
   hud.add_child(tip932)
   var content=item_tip_content85(item_details(node.get_meta("hover932")),294)
   tip932.add_child(content)
   for child in content.get_children():child.mouse_filter=Control.MOUSE_FILTER_IGNORE
 if is_instance_valid(tip932):
  var point=hud.get_local_mouse_position()
  var size=tip932.size
  tip932.position=Vector2(point.x+18. if point.x+size.x+20.<hud.size.x else maxf(0.,point.x-size.x-18.),clampf(point.y-28.,0.,maxf(0.,hud.size.y-size.y-3.)))

func _process(dt):
 super._process(dt)
 if is_instance_valid(shop) and (shop.visible or is_instance_valid(tip932)):inspect932()
 if playing:
  update_match_ui75(dt)
  return
 if playing or not is_instance_valid(pick) or not pick.visible or draft_phase74==0: return
 host_start.hide()
 if mode_online and not hosting:
  if online and not pick_locked and draft_phase74==1:
   var c=config()
   var sig=str(c)
   if sig!=draft_preview74:
    draft_preview74=sig
    draft_hover74.rpc_id(1,c)
  update_draft_clock74()
  return
 draft_left74=maxf(0.0,draft_left74-dt)
 if draft_phase74==1:
  if mode_online and hosting:
   var all_ready=not peers.is_empty()
   for id in peers:
    if not ready_picks.has(id): all_ready=false
   if all_ready or draft_left74<=0: finish_draft74()
  elif draft_left74<=0: confirm_pick()
 elif draft_phase74==2 and draft_left74<=0:
  draft_phase74=0
  if mode_online and hosting: start_host_match()
  elif not mode_online: start_offline()
  return
 update_draft_clock74()
 if hosting and online:
  var sig="%d:%d:%d"%[draft_phase74,ceili(draft_left74),peers.size()]
  if sig!=draft_last74:
   draft_last74=sig
   draft_clock74.rpc(draft_phase74,ceili(draft_left74))

func return_menu():
 draft_phase74=0
 draft_left74=0.0
 super.return_menu()
 if is_instance_valid(fog_node75): fog_node75.hide()
 if is_instance_valid(respawn_panel75): respawn_panel75.hide()
 if is_instance_valid(cast_bar75): cast_bar75.hide()

func build_world():
 super.build_world()
 # Increase only the two base plazas, leaving the bridge as a single lane.
 for n in world.get_children():
  if n is MeshInstance3D and n.mesh is BoxMesh:
   var p=n.position; var size=n.mesh.size
   if absf(p.x)>54 and absf(p.z)>14.9 and absf(p.z)<16.1 and size.y>0.7: n.position.z=signf(p.z)*20.0
   elif absf(p.x)>82 and size.z>30:
    n.mesh=n.mesh.duplicate(); n.mesh.size.z=40.5
 for t in [0,1]:
  var s=-1.0 if t==0 else 1.0
  for edge in [-1,1]:
   V.box(world,Vector3(s*68.5,-0.75,edge*17.7),Vector3(28.8,1.4,5.3),Color("526983"))
   V.box(world,Vector3(s*68.5,0.5,edge*20.0),Vector3(29,1,0.7),Color("788da4"))
  portals[t].position=Vector3(s*69,0,-s*10.0)
 build_fog75()

func clamp_pos(p:Vector3)->Vector3:
 var x=clampf(p.x,-81.9,81.9)
 var width=preload("res://scripts/terrain978.gd").walk_width988(x,signf(p.z))
 return Vector3(x,0,clampf(p.z,-width,width))

func begin_match(c:Dictionary):
 super.begin_match(c)
 for u in units.values():
  if u.kind!="tower" or u.get("inhibitor",false): continue
  if u.get("fountain",false): u["range"]=7.5
  elif absf(u.pos.x)>55: u.pos.z=signf(u.pos.z)*8.0; u.dest=u.pos; u["range"]=9.0
  else: u["range"]=10.3

# Reserve owned ingredients once, including repeated components, before planning purchases.
func missing_parts75(ids:Array,bag:Array,used:Array,out:Array,depth:int=0):
 if depth>8: return
 var missing=[]
 for raw in ids:
  var id=int(raw)
  var found=-1
  for j in range(bag.size()):
   if bag[j]==id and not j in used:
    found=j
    break
  if found>=0: used.append(found)
  else: missing.append(id)
 for id in missing:
  var spec=item_spec(id)
  if spec.is_empty(): continue
  if not id in out: out.append(id)
  missing_parts75(spec[4],bag,used,out,depth+1)

func candidates75(u:Dictionary,id:int)->Array:
 var spec=item_spec(id)
 var out=[]
 if spec.is_empty(): return out
 if item_tier89(id) in [2,3] and id in inv(u): return out
 missing_parts75(spec[4],inv(u),[],out)
 out.sort_custom(func(a,b): return item_spec(a)[1]>item_spec(b)[1])
 return out

func can_purchase_path75(u:Dictionary,id:int)->bool:
 if item_spec(id).is_empty() or not shop_allowed(u): return false
 var q=quote_item(u,id)
 if q.ok and u.gold>=q.price: return true
 for child in candidates75(u,id):
  var part=quote_item(u,child)
  if part.ok and u.gold>=part.price: return true
 return false

func purchase_path75(u:Dictionary,id:int):
 if item_spec(id).is_empty() or not shop_allowed(u): return
 if purchase(u,id): return
 for attempt in range(12):
  var bought=false
  for child in candidates75(u,id):
   if purchase(u,child):
    bought=true
    break
  if not bought: break
  if purchase(u,id): break

func apply_action(u:Dictionary,kind:String,value):
 if kind=="swap_item882":
  if u.kind!="hero" or not value is Array or value.size()!=3: return
  if not value[0] is int or not value[1] is int or not value[2] is int: return
  var i=int(value[0]); var j=int(value[1])
  if i<0 or i>=6 or j<0 or j>=6 or i==j: return
  var bag=inv(u)
  if bag.size()!=6 or int(bag[i])<0 or int(bag[i])!=int(value[2]): return
  swap_array882(bag,i,j)
  swap_array882(u.item_cd,i,j)
  # Preserve purchase undo history under the same slot permutation.
  for record in u.get("shop_undo86",[]):
   for k in ["before","after","expires"]:
    if record.has(k) and record[k].size()==6: swap_array882(record[k],i,j)
  if u.id==local_id:
   if v71_sell_slot==i: v71_sell_slot=j
   elif v71_sell_slot==j: v71_sell_slot=i
   v71_shop_sig=""
  return
 if kind=="shop_undo86":
  shop_undo86(u)
  return
 if kind in ["purchase_path75","purchase71","sell71","buy","starter938"]:
  if not shop_allowed(u): return
  if not shop_undo_valid86(u): u.shop_undo86=[]
  u.undo_mana977=[u.get("mana_stack977",0),u.get("mana_next977",-1.),u.get("mana_hit_until977",-1.)]
  var before=inv(u).duplicate()
  var cds=u.item_cd.duplicate()
  var gold=float(u.gold)
  if kind=="starter938": START938.buy(self,u,value)
  elif kind=="purchase_path75":
   if value is int and value in item_ids73(): purchase_path75(u,value)
  elif kind=="purchase71":
   if value is int and value in item_ids73(): purchase(u,value)
  else:
   super.apply_action(u,kind,value)
  shop_undo_record86(u,before,cds,gold)
  return
 if kind=="item" or kind=="cast":
  var old_cds:Array=u.item_cd.duplicate()
  var old_skills:Array=u.cd.duplicate()
  super.apply_action(u,kind,value)
  if u.item_cd!=old_cds or u.cd!=old_skills: u.shop_undo86=[]
  return
 if kind=="map_move75":
  if value is Vector3 and value.is_finite() and not u.dead:
   pending_casts.erase(u.id)
   if u.has("cast75") and u.cast75.get("channel",false): cancel_skill75(u)
   u.portal70=false
   cancel_attack(u)
   u.target=0
   u.attack_move=false
   u.dest=clamp_pos(value)
  return
 super.apply_action(u,kind,value)

func short_stats75(id:int)->String:
 var a=item_spec(id)
 if a.is_empty(): return ""
 var values=[]
 for k in a[2]:
  var v=float(a[2][k])
  var n="%.0f%%"%(v*100.0) if k in ["as","crit","lifesteal"] else ("%.2f"%v if k=="speed" else "%.0f"%v)
  values.append(("치명타 확률" if k=="crit" else V71_STATS.get(k,k))+" +"+n)
 return "  ·  ".join(values)

func rebalance75():
 var changes={
  140:[{"ad":54,"crit":.24},"crit_amp",[110,172],3150],
  174:[{"ad":67,"crit":.17,"lifesteal":.04},"",[172,110,120],3270],
  163:[{"ad":33,"as":.22,"crit":.22},"",[128,129],2710],
  175:[{"ad":22,"as":.34,"crit":.18},"",[128,129,105],2820],
  176:[{"ad":43,"as":.15,"crit":.24},"",[128,110],2920],
  182:[{"ad":18,"as":.28,"crit":.17},"chain",[128,129],2850],
  183:[{"as":.36,"crit":.10,"mr":28},"",[128,129,104],2760],
  164:[{"as":.31,"crit":.14,"speed":.18},"",[128,129],2850],
  177:[{"ad":49,"armor_pen":19,"haste":5},"",[178,122],2900],
  162:[{"ad":43,"armor_pen":11,"haste":19},"",[121,122],2780],
  180:[{"ad":48,"armor_pen":15},"wound",[178,131,110],3050],
  185:[{"speed":.53,"armor_pen":6},"",[109,100],1200],
  153:[{"speed":.55,"magic_pen":8},"",[109,101],1080],
  154:[{"speed":.53,"as":.21},"",[109,105],1130],
  155:[{"speed":.49,"armor":23},"",[109,103],1140],
  156:[{"speed":.50,"mr":26},"",[109,104],1180],
  160:[{"speed":.61,"haste":10},"",[109,108],1090],
  161:[{"speed":.65,"maxmp":130},"",[109,106],1040],
  150:[{"maxhp":190,"ap":16,"haste":18},"heal",[125,123],2240],
  170:[{"ap":32,"maxmp":280,"mr":22},"heal",[124,104],2280],
  190:[{"ap":37,"maxhp":150,"haste":9},"heal",[123,125],2220]
 }
 for id in changes:
  var a=item_spec(id).duplicate(true)
  var ch=changes[id]
  a[2]=ch[0]; a[3]=ch[1]; a[4]=ch[2]; a[1]=ch[3]
  v71_catalog[id]=a
 # Distinct specialties for the remaining formerly template-driven items.
 for id in range(96):
  if id>=64 and id<80: continue
  var a=item_spec(id).duplicate(true)
  var tier=floori(float(id%16)/4.0)
  var variant=id%4
  match int(a[5]):
   0:
    if variant==0: a[2]={"ad":15+12*tier}
    elif variant==1: a[2]={"ad":12+9*tier,"armor_pen":3+3*tier}
    elif variant==2: a[2]={"ad":12+8*tier,"haste":5+5*tier}
    else: a[2]={"ad":10+9*tier,"lifesteal":.025+.025*tier}
   1:
    if variant==0: a[2]={"ap":22+18*tier}
    elif variant==1: a[2]={"ap":19+12*tier,"maxmp":80+100*tier}
    elif variant==2: a[2]={"ap":18+13*tier,"magic_pen":3+3*tier}
    else: a[2]={"ap":18+12*tier,"haste":5+5*tier}
   2:
    if variant==0: a[2]={"armor":15+13*tier}
    elif variant==1: a[2]={"armor":9+9*tier,"maxhp":60+80*tier}
    elif variant==2: a[2]={"mr":15+13*tier,"maxhp":30+55*tier}
    else: a[2]={"maxhp":115+150*tier}
   3:
    if variant==0: a[2]={"as":.12+.07*tier,"crit":.07+.035*tier}
    elif variant==1: a[2]={"as":.16+.085*tier}
    elif variant==2: a[2]={"as":.12+.06*tier,"ad":5+6*tier}
    else: a[2]={"as":.10+.055*tier,"speed":.07+.045*tier}
   5:
    if variant==0: a[2]={"maxmp":100+95*tier,"ap":10+10*tier}
    elif variant==1: a[2]={"maxhp":85+80*tier,"haste":5+5*tier}
    elif variant==2: a[2]={"ap":12+11*tier,"mr":8+7*tier}
    else: a[2]={"maxmp":90+65*tier,"haste":5+5*tier}
  var family=int(a[5])
  var low=[[100,100,108,100],[101,106,101,108],[103,103,104,102],[105,105,105,105],[],[106,102,101,106]][family][variant]
  var mid=[[110,121,122,120],[111,124,130,123],[126,126,127,125],[128,129,129,129],[],[124,125,127,124]][family][variant]
  var extra=[[100,108,100,102],[101,101,101,101],[103,102,104,102],[107,105,100,108],[],[101,108,104,108]][family][variant]
  a[4]=[low] if tier==0 else ([low,extra] if tier==1 else ([mid,low] if tier==2 else [mid,low,extra]))
  v71_catalog[id]=a
 # Prevent buying components for more than their finished recipe's total price.
 for pass_i in range(4):
  for id in item_ids73():
   var a=item_spec(id).duplicate(true)
   var sum=0
   for child in a[4]: sum+=int(item_spec(child)[1])
   if not a[4].is_empty() and int(a[1])<sum+50:
    a[1]=sum+50
    v71_catalog[id]=a

func vision_radius75(u:Dictionary)->float:
 if u.kind=="hero": return STEAM972.SIGHT if mist_left972(u)>0. else 10.5
 if u.kind=="tower": return 10.5 if not u.get("fountain",false) else 8.0
 if u.kind=="core": return 10.0
 return 6.5

func vision_point75(p:Vector3,t:int)->bool:
 for id in units:
  var a=units[id]
  if a.team!=t or a.dead: continue
  var d=a.pos.distance_squared_to(p)
  if d>110.25: continue
  var r=vision_radius75(a)
  if d<=r*r: return true
 return false

# A radius outside a bush cannot reveal the interior. A friendly unit inside
# the same bush (or a tower actively covering the point) can.
func brush_seen978(index:int,t:int,limited:bool=false)->bool:
 if index<0: return true
 for a in units.values():
  if a.dead or a.team!=t or (limited and a.id!=local_id): continue
  if a.kind in ["hero","melee","caster","siege"] and brush_index(a.pos)==index: return true
 return false

func sight978(p:Vector3,t:int,limited:bool=false,brush_gate:bool=true)->bool:
 var b=brush_index(p) if brush_gate else -1
 var shared=brush_seen978(b,t,limited)
 for a in units.values():
  if a.dead or a.team!=t or (limited and a.id!=local_id): continue
  var dx=a.pos.x-p.x
  var dz=a.pos.z-p.z
  var d=dx*dx+dz*dz
  if d>110.25: continue
  var r=vision_radius75(a)
  if d>r*r: continue
  if shared or (a.kind=="tower" and d<=float(a["range"])*float(a["range"])): return true
 return false

func visible_to(v:Dictionary,t:int)->bool:
 if v.team==t or v.kind in ["tower","core"]: return true
 var reveals=v.get("hit_reveal981",[0.,0.])
 if t in [0,1] and reveals[t]>match_time: return true
 var revealed=v.get("reveal_until",0.)>match_time
 return sight978(v.pos,t,false,not revealed)

func fx_point978(p:Vector3,source_id:int=0)->bool:
 if not playing or ended or get("practice_mode87")==true: return true
 if not units.has(local_id): return false
 var observer=units[local_id]
 # Attached effects may follow a genuinely revealed target but never a hidden one.
 if source_id>0 and units.has(source_id):
  var source=units[source_id]
  if not source.dead and source.pos.distance_to(Vector3(p.x,0.,p.z))<.85:
   return local_sees972(source)
 return sight978(p,observer.team,mist_left972(observer)>0.)

func build_fog75():
 fog_node75=MeshInstance3D.new()
 world.add_child(fog_node75)
 var plane=PlaneMesh.new()
 plane.size=Vector2(164,40)
 fog_node75.mesh=plane
 fog_node75.position=Vector3(0,.24,0)
 fog_node75.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 fog_mat75=ShaderMaterial.new()
 var sh=Shader.new()
 sh.code="""shader_type spatial;
 render_mode unshaded,cull_disabled,depth_draw_never,blend_mix;
 uniform sampler2D fog_now:filter_linear,repeat_disable;
 uniform sampler2D fog_old:filter_linear,repeat_disable;
 uniform float fade=1.0;
 void fragment(){
  float x=abs((UV.x-.5)*164.0);
  float signed_z=(UV.y-.5)*40.0;
  float z=abs(signed_z);
  float base=signed_z>=0.0?9.2:8.0;
  float pocket=signed_z>=0.0?10.2*sqrt(max(0.0,1.0-pow(x/10.8,2.0))):-3.7*.5*(1.0+cos(3.14159265*clamp(x/12.8,0.0,1.0)));
  float w=base+.3+pocket+(19.5-base)*clamp((x-54.0)/5.0,0.0,1.0);
  float a=mix(texture(fog_old,UV).r,texture(fog_now,UV).r,fade);
  ALBEDO=vec3(.025,.045,.075);
  ALPHA=a*.84*(1.0-smoothstep(w-.15,w+.2,z));
 }"""
 fog_mat75.shader=sh
 fog_mat75.render_priority=3
 fog_node75.material_override=fog_mat75
 fog_node75.hide()

var mask917=PackedFloat32Array()
var fog_job917=-1
var bake917
func finish_fog917():
 if fog_job917<0: return
 WorkerThreadPool.wait_for_task_completion(fog_job917)
 fog_job917=-1

func _exit_tree():
 AKANE_MESH837.release932()
 finish_fog917()

var mist_view972=false
func update_fog75(dt:float):
 if not is_instance_valid(fog_node75): return
 if ended:
  fog_node75.hide()
  return
 fog_node75.show()
 var limited=units.has(local_id) and mist_left972(units[local_id])>0.
 if limited!=mist_view972:
  mist_view972=limited
  fog_tick75=0.
 fog_tick75-=dt
 fog_blend75=minf(1.0,fog_blend75+dt*6.5)
 if fog_job917<0 and (fog_tick75<=0 or fog_image75==null):
  fog_tick75=.16
  if mask917.is_empty():
   for y in FOG_H75:
    var signed_z=((y+.5)/FOG_H75-.5)*40.
    var wz=absf(signed_z)
    for x in FOG_W75:
     var wx=absf(((x+.5)/FOG_W75-.5)*164.)
     var width=preload("res://scripts/terrain978.gd").width(wx,signf(signed_z))+.30
     mask917.append(.82*(1.-smoothstep(width-.2,width+.2,wz)))
  var circles=PackedVector3Array()
  for u in units.values():
   if limited and u.id!=local_id: continue
   if u.team==local_team and not u.dead: circles.append(Vector3(u.pos.x,vision_radius75(u),u.pos.z))
   elif not limited and not u.dead and u.kind=="hero" and u.get("hit_reveal981",[0.,0.])[local_team]>match_time: circles.append(Vector3(u.pos.x,1.8,u.pos.z))
  var towers=PackedVector3Array()
  if not limited:
   for u in units.values():
    if u.team==local_team and not u.dead and u.kind=="tower": towers.append(Vector3(u.pos.x,minf(vision_radius75(u),float(u["range"])),u.pos.z))
  var hidden:Array=[]
  for n in brush_regions.size():
   if not brush_seen978(n,local_team,limited): hidden.append({"bounds":brush_regions[n],"poly":brush_contours982[n]})
  bake917=preload("res://scripts/fog917.gd").new()
  fog_job917=WorkerThreadPool.add_task(bake917.bake.bind(circles,mask917,FOG_W75,FOG_H75,hidden,towers))
 if fog_job917>=0 and (fog_image75==null or WorkerThreadPool.is_task_completed(fog_job917)):
  finish_fog917()
  var im=bake917.fog
  var mapim=bake917.minimap
  fog_image75=im
  if map_fog_tex75==null: map_fog_tex75=ImageTexture.create_from_image(mapim)
  else: map_fog_tex75.update(mapim)
  if fog_tex75==null:
   fog_tex75=ImageTexture.create_from_image(im)
   fog_old75=ImageTexture.create_from_image(im)
   fog_blend75=1.0
  else:
   var spare=fog_old75
   fog_old75=fog_tex75
   fog_tex75=spare
   fog_tex75.update(im)
   fog_blend75=0.0
  fog_mat75.set_shader_parameter("fog_now",fog_tex75)
  fog_mat75.set_shader_parameter("fog_old",fog_old75)
 fog_mat75.set_shader_parameter("fade",fog_blend75)

func build_match_ui75():
 respawn_panel75=PanelContainer.new()
 hud.add_child(respawn_panel75)
 respawn_panel75.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
 respawn_panel75.offset_left=-152
 respawn_panel75.offset_right=-6
 respawn_panel75.offset_top=-219
 respawn_panel75.offset_bottom=-155
 respawn_panel75.add_theme_stylebox_override("panel",hud_style(Color("102030"),Color("8c7652"),3))
 respawn_panel75.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var col=VBoxContainer.new()
 respawn_panel75.add_child(col)
 col.add_theme_constant_override("separation",2)
 for t in range(2):
  var row=HBoxContainer.new()
  col.add_child(row)
  row.add_theme_constant_override("separation",2)
  for i in range(5):
   var box=PanelContainer.new()
   row.add_child(box)
   box.custom_minimum_size=Vector2(24,24)
   box.mouse_filter=Control.MOUSE_FILTER_IGNORE
   box.add_theme_stylebox_override("panel",hud_style(Color("142639"),Color("559dda") if t==0 else Color("ce6666"),1))
   var tr=TextureRect.new()
   box.add_child(tr)
   tr.custom_minimum_size=Vector2(22,22)
   tr.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
   tr.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
   tr.mouse_filter=Control.MOUSE_FILTER_IGNORE
   var timer=Label.new()
   tr.add_child(timer)
   timer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
   timer.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
   timer.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
   timer.add_theme_font_size_override("font_size",14)
   timer.add_theme_color_override("font_outline_color",Color.BLACK)
   timer.add_theme_constant_override("outline_size",5)
   timer.mouse_filter=Control.MOUSE_FILTER_IGNORE
   respawn_faces75.append(tr)
   respawn_labels75.append(timer)
 respawn_panel75.hide()
 cast_bar75=ProgressBar.new()
 hud.add_child(cast_bar75)
 cast_bar75.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
 cast_bar75.offset_left=-116
 cast_bar75.offset_right=116
 cast_bar75.offset_top=-154
 cast_bar75.offset_bottom=-132
 cast_bar75.show_percentage=false
 cast_bar75.mouse_filter=Control.MOUSE_FILTER_IGNORE
 cast_bar75.add_theme_stylebox_override("background",hud_style(Color("132334"),Color("6b8098"),2))
 cast_bar75.add_theme_stylebox_override("fill",meter_style(Color("a88ce7")))
 cast_text75=bar_text(cast_bar75)
 cast_bar75.hide()
 # Ensure shop and score stay above the additional HUD elements.
 hud.move_child(score,hud.get_child_count()-1)
 hud.move_child(shop,hud.get_child_count()-1)

func update_match_ui75(dt:float):
 if not units.has(local_id): return
 update_fog75(dt)
 var me=units[local_id]
 respawn_panel75.visible=not shop.visible and not score.visible and not ended
 var ids=[[],[]]
 for id in units:
  var u=units[id]
  if u.kind=="hero": ids[0 if u.team==me.team else 1].append(id)
  if u.hero!=3 and models.has(id) and u.has("cast75") and not u.dead:
   var m=models[id]
   var a=u.cast75
   var progress=clampf((match_time-a.start)/maxf(.01,a.end-a.start),0,1)
   m.arms[1].rotation.x=-.5-1.2*progress
   m.arms[0].rotation.x=-.3-.6*progress
   m.body.rotation.z=.10*sin(progress*PI)
 for t in range(2):
  ids[t].sort()
  for i in range(5):
   var index=t*5+i
   var face=respawn_faces75[index]
   var timer=respawn_labels75[index]
   if i>=ids[t].size():
    face.texture=null; timer.text=""; continue
   var u=units[ids[t][i]]
   face.texture=atlas(u.hero)
   face.modulate=Color(.46,.46,.46,1) if u.dead else Color.WHITE
   timer.text=str(ceili(maxf(0,u.respawn))) if u.dead else ""
   face.tooltip_text=D.HEROES[u.hero].name
 var a:Dictionary=me.get("cast75",{})
 if me.hero==1 and me.has("action912") and not (me.action912==3 and me.get("firing914",false)):
  a={"start":me.start912,"end":me.start912+skill_cast_time75(1,me.action912),"i":me.action912}
 if me.hero==1 and me.get("action912",-1)==3 and not a.is_empty(): a.end=a.start+me.get("wind916",.8)
 cast_bar75.visible=not a.is_empty() and not me.dead and not shop.visible and not ended
 if cast_bar75.visible:
  cast_bar75.max_value=maxf(.01,a.end-a.start)
  cast_bar75.value=clampf(match_time-a.start,0,cast_bar75.max_value)
  cast_text75.text="%s  %.1f초"%[D.HEROES[me.hero].skills[a.i],maxf(0,a.end-match_time)]
 if not tooltip_dirty917: return
 tooltip_dirty917=false
 for i in range(4):
  var seconds=skill_cast_time75(me.hero,i)
  var suffix="\n시전 시간: "+("%.2f초"%seconds if seconds>0 else "즉시")
  if me.hero==1 and i==3: suffix="\n시전 시간: 0.80~1.20초 (표적당 +0.10초)"
  var tip=skill_buttons[i].tooltip_text.split("\n시전 시간:")[0]
  skill_buttons[i].tooltip_text=tip+suffix

func map_command75(p:Vector3,right:bool):
 if not playing or ended or shop.visible or pause_panel.visible or bind_panel.visible or score.visible: return
 mouse_hold=false
 if right:
  send_action("map_move75",p)
 else:
  camera_lock=false
  camera_focus=clamp_pos(p)

func clear_match():
 shop_recommended=true
 shop_filter=-1
 stat_filter73=0
 v71_search=""
 v71_shop_sig=""
 v71_sell_slot=-1
 last_shop_click73=-1
 finish_fog917()
 bake917=null
 fog_tick75=0.0
 fog_image75=null
 fog_tex75=null
 fog_old75=null
 map_fog_tex75=null
 if is_instance_valid(fog_node75): fog_node75.hide()
 if is_instance_valid(respawn_panel75): respawn_panel75.hide()
 if is_instance_valid(cast_bar75): cast_bar75.hide()
 super.clear_match()

func load_art76():
 var path="res://assets/sol76_items.b64"
 if not FileAccess.file_exists(path): return
 var im=Image.new()
 if im.load_webp_from_buffer(Marshalls.base64_to_raw(FileAccess.get_file_as_string(path).strip_edges()))!=OK: return
 im.resize(384,384,Image.INTERPOLATE_LANCZOS)
 art76=ImageTexture.create_from_image(im)

func rebalance76():
 for row in ITEMS76: v71_catalog[row[0]]=row.slice(1)
 var changes={
  140:[{"ad":48,"crit":.35},"crit_amp",3150,[172,110]],
  173:[{"ad":33,"crit":.35,"haste":10},"spellblade76",2940,[172,122]],
  174:[{"ad":59,"crit":.35},"",3300,[172,110,110]],
  163:[{"ad":21,"as":.34,"crit":.35},"",2840,[128,129,100]],
  175:[{"as":.27,"crit":.35,"speed":.18},"",2820,[128,129]],
  176:[{"ad":30,"crit":.35,"armor_pen":9},"tankhunter76",3000,[172,121]],
  182:[{"as":.22,"crit":.35},"chain",2900,[128,129]],
  183:[{"as":.30,"mr":38},"magic_hit",2800,[129,127]],
  184:[{"ad":38,"crit":.35,"haste":15},"",3020,[172,122]],
  164:[{"as":.44,"speed":.15},"",2750,[129,129]],
  151:[{"ad":32,"crit":.35,"armor_pen":14},"wound",3100,[172,121,131]],
  141:[{"ad":32,"as":.21,"lifesteal":.07},"onhit_hp",3100,[120,129]],
  142:[{"ad":49,"lifesteal":.12},"ward76",3080,[120,110]],
  188:[{"ad":29,"maxhp":330,"lifesteal":.10},"",2860,[120,125]],
  167:[{"ad":24,"maxhp":460,"haste":10},"titan76",2860,[125,110]],
  162:[{"ad":37,"armor_pen":10,"haste":16},"piercer76",2780,[121,122]],
  177:[{"ad":43,"armor_pen":18},"shieldbreak76",2900,[178,121]],
  180:[{"ad":40,"armor_pen":13,"haste":10},"wound",3050,[178,131,108]],
  179:[{"ad":39,"armor_pen":10,"lifesteal":.10},"",3100,[178,120]],
  181:[{"ad":28,"armor_pen":8,"maxhp":245,"haste":10},"",2750,[178,125]],
  145:[{"ap":91},"ap_amp",3390,[111,111]],
  187:[{"ap":69,"magic_pen":15,"haste":17},"",3070,[111,130,108]],
  157:[{"ap":48,"magic_pen":26},"antimagic76",2910,[111,130]],
  165:[{"ap":62,"magic_pen":10,"maxmp":160},"",2840,[130,124]],
  144:[{"ap":62,"maxmp":360,"haste":12},"luden",2880,[124,123]],
  191:[{"ap":77,"maxmp":210},"",2700,[111,124]],
  168:[{"maxmp":550,"haste":21},"manawell76",2500,[124,106]],
  150:[{"maxhp":230,"haste":16},"teamheal76",2240,[125,108]],
  170:[{"ap":25,"maxmp":250,"mr":18},"blessing76",2280,[124,104]],
  190:[{"ap":43,"maxhp":130,"haste":6},"heal",2220,[123,102]],
  189:[{"maxhp":380,"armor":31},"",2590,[126,125]],
  166:[{"maxhp":220,"armor":32,"mr":32},"resolve76",2850,[126,127]],
  172:[{"ad":19,"crit":.17},"",1300,[100,107]],
  128:[{"as":.19,"crit":.17},"",1320,[105,107]]
 }
 for id in changes:
  var a=item_spec(id).duplicate(true)
  var c=changes[id]
  a[2]=c[0]; a[3]=c[1]; a[1]=c[2]; a[4]=c[3]
  v71_catalog[id]=a
 for pass_i in range(4):
  for id in item_ids73():
   var a=item_spec(id).duplicate(true)
   var sum=0
   for child in a[4]: sum+=int(item_spec(child)[1])
   if not a[4].is_empty() and int(a[1])<sum+50:
    a[1]=sum+50
    v71_catalog[id]=a

func item_details(id:int)->String:
 var a=item_spec(id)
 if a.is_empty(): return "빈 슬롯"
 var lines=[str(a[0])+"  ·  %d G"%a[1],short_stats75(id)]
 if a[3]!="":
  lines.append("고유 효과: "+EFFECTS76.get(a[3],D.EFFECT_NAMES.get(a[3],str(a[3]))))
 return "\n".join(lines)

func ready76(u:Dictionary,key:String,cd:float)->bool:
 var k="item76_"+key
 if float(u.get(k,-100.0))>match_time: return false
 u[k]=match_time+cd
 # Preserve per-opponent expiry for the HUD when movement clears the attack target.
 if key.begins_with("frost"): u.item_last958_frost=u[k]
 elif "_" in key: u["item_last958_"+key.get_slice("_",0)]=u[k]
 return true

func damage(id:int,src:int,raw:float,dtype:String):
 if not units.has(id) or not units.has(src):
  super.damage(id,src,raw,dtype)
  return
 var v=units[id]
 var a=units[src]
 if snow_immune985(v):
  if periodic_target985==id: super.damage(id,src,raw,dtype)
  return
 if v.dead or v.team==a.team or a.kind!="hero" or v.kind!="hero" or raw<=0:
  super.damage(id,src,raw,dtype)
  return
 var effects_a:Array=a.get("v71_effects",[])
 var effects_v:Array=v.get("v71_effects",[])
 var hit=(attack_source or projectile_source) and dtype=="physical"
 var bonus_physical=0.0
 var bonus_magic=0.0
 var before=float(v.hp)
 if "resolve76" in effects_v and v.stun>0: raw*=.90; item_flash917(v,"resolve76")
 if "shieldbreak76" in effects_a and dtype=="physical" and v.shield>0 and ready76(a,"shieldbreak",10): raw*=1.2; item_flash917(v,"shieldbreak76")
 if "piercer76" in effects_a and dtype=="physical" and a.pos.distance_to(v.pos)>=3.5 and ready76(a,"piercer",8): bonus_physical+=36; item_flash917(v,"piercer76")
 if "titan76" in effects_a and dtype=="physical" and not hit and ready76(a,"titan",6): bonus_physical+=a.maxhp*.018; item_flash917(v,"titan76")
 if "antimagic76" in effects_a and dtype=="magic" and v.mr>=60 and ready76(a,"antimagic",8): bonus_magic+=42; item_flash917(v,"antimagic76")
 if "allyguard76" in effects_v:
  for ally in units.values():
   if ally.id!=v.id and ally.team==v.team and ally.kind=="hero" and not ally.dead and ally.pos.distance_to(v.pos)<4.0:
    raw*=.93
    item_flash917(v,"allyguard76")
    break
 if "bulwark76" in effects_v and raw>=100 and ready76(v,"bulwark",14):
  item_flash917(v,"bulwark76")
  raw*=.84
  effect(v.pos,.8,Color("8fd6ff"),.25)
 if "bloodguard76" in effects_v and v.hp>v.maxhp*.35 and v.hp-raw<=v.maxhp*.35 and ready76(v,"bloodguard",45):
  item_flash917(v,"bloodguard76")
  v.shield=maxf(v.shield,60+v.maxhp*.09)
  v.shield_time=maxf(v.shield_time,3.0)
  effect(v.pos,1.1,Color("e06067"),.4)
 if not item_secondary821 and "ambush76" in effects_a and ready76(a,"ambush",12):
  item_flash917(v,"ambush76")
  bonus_physical+=35+a.ad*.20
 if hit:
  var streak=int(a.get("hit76",0))+1
  if not item_secondary821: a.hit76=streak
  if not item_secondary821 and "spellblade76" in effects_a and a.get("spellblade76_until",0.0)>match_time and ready76(a,"spellblade",7):
   item_flash917(v,"spellblade76")
   bonus_physical+=28+a.ad*.10
   a.spellblade76_until=0.0
  if "tankhunter76" in effects_a and v.armor>=75 and ready76(a,"tankhunter",5): bonus_physical+=34; item_flash917(v,"tankhunter76")
  if not item_secondary821 and "ward76" in effects_a and a.hp>=a.maxhp*.90 and ready76(a,"ward",12):
   item_flash917(a,"ward76")
   a.shield=maxf(a.shield,60.0)
   a.shield_time=maxf(a.shield_time,2.0)
  if not item_secondary821 and "sun76" in effects_a and streak%3==0: bonus_physical+=32+maxf(0,a.ad-D.HEROES[a.hero].ad-(a.level-1)*3.8)*.15; item_flash917(v,"sun76")
  if not item_secondary821 and "quick76" in effects_a and streak%3==0: bonus_magic+=26; item_flash917(v,"quick76")
  if "frost76" in effects_a and ready76(a,"frost"+str(id),6): v.slow=maxf(v.slow,1.2); item_flash917(v,"frost76")
  if "finish76" in effects_a and v.hp<v.maxhp*.30 and ready76(a,"finish",12): bonus_physical+=45+a.ad*.15; item_flash917(v,"finish76")
  if not item_secondary821 and "rage76" in effects_a:
   item_flash917(a,"rage76")
   var stacks=mini(4,int(a.get("rage76_count",0))+1) if match_time-float(a.get("rage76_last",-100.0))<4 else 1
   a.rage76_count=stacks
   a.rage76_last=match_time
   raw*=1.0+stacks*.03
  if not item_secondary821 and "duel76" in effects_a:
   if a.get("duel76_target",0)==id and match_time-float(a.get("duel76_time",-100.0))<4: raw*=1.08; item_flash917(v,"duel76")
   a.duel76_target=id
   a.duel76_time=match_time
 if "chill76" in effects_a and dtype=="physical" and ready76(a,"chill",7): v.slow=maxf(v.slow,1.4); item_flash917(v,"chill76")
 if "void76" in effects_a and dtype=="magic" and ready76(a,"void",9): bonus_magic+=38+a.ap*.12; item_flash917(v,"void76")
 if dtype=="physical": raw+=bonus_physical; bonus_physical=0
 elif dtype=="magic": raw+=bonus_magic; bonus_magic=0
 super.damage(id,src,raw,dtype)
 if not v.dead and bonus_physical>0: super.damage(id,src,bonus_physical,"physical")
 if not v.dead and bonus_magic>0: super.damage(id,src,bonus_magic,"magic")
 if v.hp>=before or a.dead: return
 if "manawell76" in effects_a and ready76(a,"manawell",10): a.mp=minf(a.maxmp,a.mp+12+(a.maxmp-a.mp)*.05); item_flash917(a,"manawell76")
 if hit and not item_secondary821 and "rootheal76" in effects_a and int(a.get("hit76",0))%3==0 and ready76(a,"rootheal",5):
  item_flash917(a,"rootheal76")
  heal(a,20+(a.maxhp-a.hp)*.06)
 if "aid76" in effects_a and ready76(a,"aid",12):
  var ally_id=0
  var ratio=1.0
  for ally in units.values():
   if ally.id!=a.id and ally.kind=="hero" and ally.team==a.team and not ally.dead and ally.pos.distance_to(a.pos)<=5.0 and ally.hp/ally.maxhp<ratio:
    ratio=ally.hp/ally.maxhp
    ally_id=ally.id
  if ally_id!=0: heal(units[ally_id],45+a.ap*.18)
  if ally_id!=0: item_flash917(units[ally_id],"aid76")

func kill(v:Dictionary,src:int):
 var was_alive=not v.dead
 super.kill(v,src)
 if was_alive and v.dead and v.kind=="hero" and units.has(src):
  var a=units[src]
  if a.kind=="hero" and not a.dead and a.team!=v.team and "reap76" in a.get("v71_effects",[]) and ready76(a,"reap",15):
   heal(a,(a.maxhp-a.hp)*.12)
   item_flash917(a,"reap76")

func cast(u:Dictionary,i:int,p:Vector3):
 if i<0 or i>5: return
 var before=float(u.cd[i])
 var mana=float(u.mp)
 super.cast(u,i,p)
 if i<4 and u.cd[i]>before: on_skill961(u,mana)

func on_skill961(u,mana):
  if has_method("mana_spend977"): call("mana_spend977",u,mana)
  var ef:Array=u.get("v71_effects",[])
  if "mana76" in ef: u.mp=minf(u.maxmp,u.mp+maxf(0,mana-u.mp)*.18)
  if "mana76" in ef and mana>u.mp: item_flash917(u,"mana76")
  if "spellblade76" in ef: u.spellblade76_until=match_time+3.0
  if "blessing76" in ef:
   var target=0
   var ratio=1.0
   for ally in units.values():
    if ally.id!=u.id and ally.kind=="hero" and ally.team==u.team and not ally.dead and ally.pos.distance_to(u.pos)<=5.0 and ally.hp/ally.maxhp<ratio:
     ratio=ally.hp/ally.maxhp
     target=ally.id
   if target!=0 and ready76(u,"blessing",12):
    var ally=units[target]
    ally.shield=maxf(ally.shield,45+u.ap*.12)
    ally.shield_time=maxf(ally.shield_time,2.5)
    item_flash917(ally,"blessing76")
    effect(ally.pos,.8,Color("a2efb4"),.35)

func item_active(u:Dictionary,i:int):
 if i<0 or i>=6 or u.dead or u.item_cd[i]>0 or inv(u)[i]<0: return
 if item_spec(inv(u)[i])[3]=="teamheal76":
  for ally in units.values():
   if ally.kind=="hero" and ally.team==u.team and not ally.dead and ally.pos.distance_to(u.pos)<=4.5:
    heal(ally,105+u.ap*.15)
    item_flash917(ally,"teamheal76")
  u.item_cd[i]=45.0
  effect(u.pos,4.5,Color("f6dc82"),.45)
  return
 super.item_active(u,i)

# Four distinct completed critical items grant exactly 100%; components stay weaker.
func normalize_crit77():
 for id in item_ids73():
  var a=item_spec(id).duplicate(true)
  if not a[2].has("crit"): continue
  if id>=140 and id!=172:
   a[2]["crit"]=0.25
   if a[3]=="crit": a[3]=""
   v71_catalog[id]=a
  elif id in [107,128,172]:
   a[2]["crit"]=0.15 if id==107 else 0.20
   v71_catalog[id]=a
