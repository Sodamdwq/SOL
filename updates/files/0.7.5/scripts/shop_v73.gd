extends "res://scripts/reforge_v72.gd"

const EXTRA73 = [
 [172,"월식의 곡도",1300,{"ad":21,"crit":0.15},"",[100,107],0],
 [173,"황금 나비의 세검",2940,{"ad":43,"crit":0.22,"haste":12},"",[172,122],0],
 [174,"적련 대검",3200,{"ad":65,"crit":0.22},"crit_amp",[172,110,107],0],
 [175,"새벽별 장궁",2820,{"ad":27,"as":0.30,"crit":0.22},"",[128,129,100],3],
 [176,"백금 깃 석궁",2920,{"ad":37,"as":0.22,"crit":0.22},"",[128,110],3],
 [177,"망각의 칼날",2900,{"ad":51,"armor_pen":15,"haste":12},"",[178,122],0],
 [178,"밤의 유리칼",1150,{"ad":22,"armor_pen":7},"",[100,100],0],
 [179,"유령 수확낫",3100,{"ad":48,"armor_pen":12,"lifesteal":0.08},"",[178,120],0],
 [180,"혈성 관통창",3050,{"ad":52,"armor_pen":18},"wound",[178,131,110],0],
 [181,"그림자 장막",2750,{"ad":32,"armor_pen":11,"maxhp":190,"haste":10},"",[178,125],0],
 [182,"불꽃 쌍륜",2850,{"ad":20,"as":0.32,"crit":0.22},"chain",[128,129],3],
 [183,"뇌광 건틀릿",2760,{"as":0.38,"crit":0.22,"mr":14},"",[128,129,104],3],
 [184,"금빛 탄성총",3020,{"ad":48,"crit":0.22,"haste":8},"",[172,110,108],0],
 [185,"안개의 발자취",1200,{"speed":0.52,"armor_pen":5},"",[109,100],4],
 [186,"서리빛 찌르개",1250,{"ad":24,"as":0.12,"armor_pen":4},"",[100,105],0],
 [187,"별무덤의 지팡이",3070,{"ap":78,"magic_pen":18,"haste":9},"",[111,130,108],1],
 [188,"핏물 성배",2860,{"ad":39,"maxhp":180,"lifesteal":0.12},"",[120,110,102],0],
 [189,"녹수정의 방패",2590,{"maxhp":310,"armor":38,"mr":16},"",[126,125,104],2],
 [190,"황혼의 치유종",2220,{"ap":29,"maxhp":150,"haste":15,"maxmp":120},"heal",[123,125],5],
 [191,"항성의 천구",2600,{"ap":50,"maxmp":370,"haste":16},"",[124,123],1]
]
const PAINT_IDS73 = {100:30,101:15,102:9,103:34,104:35,105:30,106:41,107:2,108:37,109:38,110:24,111:31,120:25,121:12,122:24,123:15,124:17,125:40,126:6,127:35,128:3,129:4,130:20,131:5,140:2,141:12,142:25,143:36,144:17,145:27,146:21,147:10,148:9,149:35,150:18,151:12,152:13,153:0,154:0,155:1,156:39,157:14,160:1,161:38,162:23,163:4,164:3,165:8,166:6,167:10,168:16,169:18,170:25,171:29}
var art_items73:Texture2D
var art_skills73:Texture2D
var art_spells73:Texture2D
var cache73={}
var last_shop_click73=-1
var last_shop_msec73=-10000
var stat_filter73=0
var tree_scroll73:ScrollContainer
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
 super._ready()
 rebalance75()

func item_ids73()->Array:
 var out=[]
 for id in V71_EXTRA: out.append(id)
 for id in range(96):
  if id<64 or id>=80: out.append(id)
 for id in range(160,192): out.append(id)
 out.sort_custom(func(a,b): return item_spec(a)[1]<item_spec(b)[1] if item_spec(a)[1]!=item_spec(b)[1] else a<b)
 return out

func tile73(tex:Texture2D,idx:int,cols:int,key:String)->Texture2D:
 if tex==null: return null
 if not cache73.has(key):
  var t=AtlasTexture.new(); t.atlas=tex; t.region=Rect2((idx%cols)*96,floori(float(idx)/cols)*96,96,96); t.filter_clip=true; cache73[key]=t
 return cache73[key]

func item_art(id:int)->Texture2D:
 if id<0 or art_items73==null: return super.item_art(id)
 var a=item_spec(id)
 if a.is_empty(): return super.item_art(-1)
 var idx=PAINT_IDS73.get(id,-1)
 if int(a[5])==4:
  var boots={109:38,153:0,154:55,155:39,156:39,160:1,161:38,185:55}
  return tile73(art_items73,boots.get(id,38),10,"boot75:%d"%id)
 if id>=172 and id<192: idx=42+id-172
 elif idx<0:
  var options=[[30,2,5,12,23,24,42,43,44,47,48,50],[31,14,15,16,17,20,26,27,29,57,61],[6,7,8,9,10,32,33,34,35,40,59],[3,4,36,37,45,46,52,53,54],[0,1,38,39,55],[18,19,20,21,25,28,37,40,41,58,60]][int(a[5])]
  idx=options[id%options.size()]
 return tile73(art_items73,int(idx),10,"i%d"%id)

func ability_tile(hero:int,slot:int)->Texture2D:
 if art_skills73==null or hero<0 or hero>=12 or slot<0 or slot>=5: return super.ability_tile(hero,slot)
 return tile73(art_skills73,hero*5+slot,5,"a%d:%d"%[hero,slot])

func spell_icon(i:int)->Texture2D:
 if i==8 and art_items73!=null: return tile73(art_items73,16,10,"clarity74")
 if art_spells73==null or i<0 or i>=9: return super.spell_icon(i)
 return tile73(art_spells73,i,5,"s%d"%i)

func recommended73(hero:int)->Array:
 if hero in [1,10]: return [175,176,174,184,182,154]
 if hero in [4,8]: return [177,180,181,179,185,162]
 if hero in [3,9]: return [144,187,145,146,191,153]
 if hero in [2,6]: return [189,147,148,166,155,149]
 if hero in [5,11]: return [190,150,169,170,191,156]
 return [142,180,188,167,189,155]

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

func shop_click73(id:int):
 var now=Time.get_ticks_msec()
 if last_shop_click73==id and now-last_shop_msec73<=380:
  last_shop_click73=-1; last_shop_msec73=-10000
  v71_shop_sig=""
  send_action("purchase_path75",id); refresh_shop()
  return
 last_shop_click73=id; last_shop_msec73=now
 # Wait briefly before rebuilding a recipe branch, so the second click lands on the same icon.
 await get_tree().create_timer(.39).timeout
 if last_shop_click73==id and last_shop_msec73==now:
  last_shop_click73=-1; last_shop_msec73=-10000
  if v71_selected!=id: select_item71(id)

func select_item71(id:int):
 v71_selected=id; v71_shop_sig=""; refresh_shop()

func item_card73(parent:Node,u:Dictionary,id:int,w:int=72,sz:int=39)->Button:
 var a=item_spec(id); var q=quote_item(u,id)
 var b=button(parent,"%s\n%d G"%[a[0],q.price],func():shop_click73(id))
 decorate_button(b,item_art(id),sz); b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP; b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
 b.custom_minimum_size=Vector2(w,sz+36); b.add_theme_font_size_override("font_size",12); b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
 b.tooltip_text=item_details(id)+"\n한 번 클릭: 조합 보기 · 더블클릭: 완성품 또는 필요한 하위템 구매"
 b.add_theme_color_override("font_color",Color("f5d68b") if q.ok and u.gold>=q.price and shop_allowed(u) else Color("b0b9c7"))
 for mode in ["normal","hover","pressed","focus"]:
  var edge=Color("be9c5e") if id==v71_selected else (Color("5c9b7a") if id in inv(u) else Color("465c70"))
  var fill=Color("233a50") if mode=="hover" else Color("17283a")
  if id==v71_selected: fill=Color("354153")
  b.add_theme_stylebox_override(mode,hud_style(fill,edge,4))
 return b

func ancestors73(id:int)->Array:
 var parents=[]
 for p in item_ids73():
  if id in item_spec(p)[4]: parents.append(p)
 return parents

func recipe_branch73(parent:Node,u:Dictionary,id:int,depth:int):
 var col=VBoxContainer.new(); parent.add_child(col); col.alignment=BoxContainer.ALIGNMENT_CENTER; col.add_theme_constant_override("separation",0)
 var center=CenterContainer.new(); col.add_child(center); item_card73(center,u,id,68,33)
 var parts=item_spec(id)[4]
 if parts.is_empty() or depth>=2: return
 var stem=label(col,"│",14); stem.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 var row=HBoxContainer.new(); col.add_child(row); row.alignment=BoxContainer.ALIGNMENT_CENTER; row.add_theme_constant_override("separation",2)
 for c in parts: recipe_branch73(row,u,c,depth+1)

func filter_match73(a:Array)->bool:
 var stats=a[2]
 match stat_filter73:
  1: return stats.has("crit")
  2: return stats.has("armor_pen")
  3: return stats.has("magic_pen")
  4: return stats.has("as")
  5: return stats.has("maxhp")
  6: return stats.has("maxmp")
  7: return stats.has("armor") or stats.has("mr")
 return true

func refresh_shop():
 if not is_instance_valid(shop_filters) or not units.has(local_id): return
 var u=units[local_id]
 # Do not rebuild controls on every passive gold tick: selection and double click remain stable.
 if is_instance_valid(shop_gold73): shop_gold73.text="◆ %d G"%int(u.gold)
 if last_shop_click73>=0 and Time.get_ticks_msec()-last_shop_msec73<=390 and v71_shop_sig!="": return
 var signature=str([inv(u),shop_recommended,shop_filter,v71_selected,shop_allowed(u),v71_sell_slot,v71_search,stat_filter73,int(u.gold/25)])
 if signature==v71_shop_sig and shop_rows.get_child_count()>0: return
 if is_instance_valid(v71_search_box) and v71_search_box.has_focus() and v71_shop_sig!="": return
 var old_grid=shop_grid_scroll73.scroll_vertical if is_instance_valid(shop_grid_scroll73) else 0
 var old_tab=details_tabs73.current_tab if is_instance_valid(details_tabs73) else 0
 v71_shop_sig=signature; shop_filters.show(); shop_tab.text="전체 아이템" if shop_recommended else "추천 아이템"
 for i in range(shop_filters.get_child_count()):
  var b=shop_filters.get_child(i); b.text=["전체","공격","마법","방어","공속","이동","보조"][i]; b.modulate=Color("f1cf83") if not shop_recommended and i==shop_filter+1 else Color.WHITE
 for ch in shop_rows.get_children(): shop_rows.remove_child(ch); ch.queue_free()
 var toolbar=HBoxContainer.new(); shop_rows.add_child(toolbar); shop_gold73=label(toolbar,"◆ %d G"%int(u.gold),20)
 v71_search_box=LineEdit.new(); toolbar.add_child(v71_search_box); v71_search_box.placeholder_text="아이템 검색"; v71_search_box.text=v71_search; v71_search_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL; v71_search_box.text_submitted.connect(func(x):search71(x))
 button(toolbar,"검색",func():search71(v71_search_box.text)); button(toolbar,"초기화",func():search71(""))
 var sf=OptionButton.new(); toolbar.add_child(sf)
 for name in ["모든 능력치","치명타","물리 관통","마법 관통","공격 속도","체력","마나","방어 / 마저"]: sf.add_item(name)
 sf.selected=stat_filter73; sf.item_selected.connect(func(i): stat_filter73=i; shop_recommended=false; shop_filter=-1; v71_shop_sig=""; refresh_shop())
 var row=HBoxContainer.new(); shop_rows.add_child(row)
 for i in range(6):
  var id=int(inv(u)[i]); var b=button(row,str(i+1),func():select_sell71(i)); decorate_button(b,item_art(id),31); b.custom_minimum_size=Vector2(55,39); b.disabled=id<0; b.tooltip_text=item_details(id); b.modulate=Color("ffdb7b") if v71_sell_slot==i else Color.WHITE
 var sell=button(row,"판매",func():send_action("sell71",v71_sell_slot)); sell.disabled=v71_sell_slot<0 or not shop_allowed(u) or (v71_sell_slot>=0 and inv(u)[v71_sell_slot]<0)
 label(row,"구매 가능" if shop_allowed(u) else "구매 불가",13)
 var body=HBoxContainer.new(); shop_rows.add_child(body); body.add_theme_constant_override("separation",8)
 var left=PanelContainer.new(); body.add_child(left); left.size_flags_horizontal=Control.SIZE_EXPAND_FILL; left.add_theme_stylebox_override("panel",hud_style(Color("101f2d"),Color("485970"),4))
 shop_grid_scroll73=ScrollContainer.new(); left.add_child(shop_grid_scroll73); shop_grid_scroll73.custom_minimum_size=Vector2(430,360); shop_grid_scroll73.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 var grid=GridContainer.new(); shop_grid_scroll73.add_child(grid); grid.columns=4; grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL; grid.add_theme_constant_override("h_separation",3); grid.add_theme_constant_override("v_separation",3)
 var ids=[]
 if shop_recommended and v71_search.is_empty():
  ids=[100,101,102,105,106,109]+recommended73(u.hero)
  for id in recommended73(u.hero):
   for child in item_spec(id)[4]:
    if not child in ids: ids.append(child)
 else: ids=item_ids73()
 for id in ids:
  var a=item_spec(id)
  if not v71_search.is_empty() and not v71_search.to_lower() in str(a[0]).to_lower(): continue
  if not shop_recommended and shop_filter>=0 and a[5]!=shop_filter: continue
  if not filter_match73(a): continue
  item_card73(grid,u,id,103,43)
 shop_grid_scroll73.set_deferred("scroll_vertical",old_grid)
 var detail=PanelContainer.new(); body.add_child(detail); detail.custom_minimum_size.x=405; detail.add_theme_stylebox_override("panel",hud_style(Color("101f2d"),Color("9e8050"),6))
 var right=VBoxContainer.new(); detail.add_child(right); right.add_theme_constant_override("separation",3)
 var a=item_spec(v71_selected); var q=quote_item(u,v71_selected)
 var title=HBoxContainer.new(); right.add_child(title); score_icon(title,item_art(v71_selected),item_details(v71_selected),44); label(title,str(a[0])+"  ·  %d G"%q.price,17)
 var parents=ancestors73(v71_selected)
 var summary=label(right,short_stats75(v71_selected),13)
 summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 summary.custom_minimum_size.x=360
 label(right,"이 아이템으로 만들 수 있는 장비 (%d)"%parents.size(),13)
 if parents.is_empty(): label(right,"최종 아이템",12)
 else:
  var parentscroll=ScrollContainer.new(); right.add_child(parentscroll); parentscroll.custom_minimum_size=Vector2(0,75); parentscroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
  var pr=HBoxContainer.new(); parentscroll.add_child(pr)
  for p in parents: item_card73(pr,u,p,72,30)
 var tabs=TabContainer.new(); details_tabs73=tabs; right.add_child(tabs); tabs.custom_minimum_size.y=185; tabs.size_flags_vertical=Control.SIZE_EXPAND_FILL
 tree_scroll73=ScrollContainer.new(); tree_scroll73.name="조합 트리"; tabs.add_child(tree_scroll73)
 var center=CenterContainer.new(); tree_scroll73.add_child(center); center.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 recipe_branch73(center,u,v71_selected,0)
 var statscroll=ScrollContainer.new(); statscroll.name="능력치 및 효과"; tabs.add_child(statscroll)
 var info=label(statscroll,item_details(v71_selected),13); info.custom_minimum_size.x=365; info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 tabs.current_tab=clampi(old_tab,0,1)
 var current=label(right,"보유 재료 %d개 적용  ·  최종 가격 %d G"%[q.used.size(),q.price],12)
 var full=q.ok and u.gold>=q.price
 var purchase_button=button(right,("완성품 구매  ·  %d G"%q.price) if full else "구매 가능한 하위템 구입",func():send_action("purchase_path75",v71_selected))
 purchase_button.custom_minimum_size.y=35
 purchase_button.disabled=not shop_allowed(u) or not can_purchase_path75(u,v71_selected)

func build_ui():
 super.build_ui()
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

func open_pick():
 super.open_pick()
 host_start.hide()
 draft_phase74=1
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
 draft_phase74=phase
 draft_left74=float(seconds)
 update_draft_clock74()

@rpc("any_peer","call_remote","reliable")
func draft_hover74(c:Dictionary):
 if not hosting or playing or draft_phase74!=1: return
 var id=multiplayer.get_remote_sender_id()
 if not peers.has(id) or ready_picks.has(id): return
 var d=clampi(int(c.get("d",0)),0,8)
 var f=clampi(int(c.get("f",1)),0,8)
 peers[id]={"hero":clampi(int(c.get("hero",0)),0,11),"d":d,"f":f if f!=d else (d+1)%9,"team":clampi(int(c.get("team",2)),0,2)}

func _peer_connected(id:int):
 if hosting and draft_phase74==2:
  multiplayer.multiplayer_peer.disconnect_peer(id)
  return
 super._peer_connected(id)

@rpc("any_peer","call_remote","reliable")
func register_player(c:Dictionary):
 if hosting and draft_phase74==2:
  multiplayer.multiplayer_peer.disconnect_peer(multiplayer.get_remote_sender_id())
  return
 super.register_player(c)

func finish_draft74():
 if not ready_picks.has(1): peers[1]=config()
 var taken=[]
 for id in ready_picks:
  if peers.has(id): taken.append(int(peers[id].hero))
 for id in peers:
  if ready_picks.has(id): continue
  var p:Dictionary=peers[id]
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
 send_draft_state()
 draft_phase74=2
 draft_left74=10.0
 draft_last74=""

func _process(dt):
 super._process(dt)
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
   for x in range(10):
    for z in range(2):
     V.box(world,Vector3(s*(55.25+x*2.8),0.065,edge*(16.8+z*2.1)),Vector3(2.75,0.13,2.05),Color("8498ae").lerp(Color("b5c5d4"),float((x*7+z*3)%7)/18))
   V.box(world,Vector3(s*68.5,0.5,edge*20.0),Vector3(29,1,0.7),Color("788da4"))
  portals[t].position=Vector3(s*69,0,-s*10.0)
 build_fog75()

func clamp_pos(p:Vector3)->Vector3:
 var width=lerpf(10.2,19.5,clampf((absf(p.x)-54.0)/5.0,0,1))
 return Vector3(clampf(p.x,-81.9,81.9),0,clampf(p.z,-width,width))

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
 if (id>=140 or (id<96 and id%16>=8)) and id in inv(u): return out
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
 if kind=="purchase_path75":
  if value is int and value in item_ids73(): purchase_path75(u,value)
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
  values.append(V71_STATS.get(k,k)+" +"+n)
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
 if u.kind=="hero": return 10.5
 if u.kind=="tower": return 10.5 if not u.get("fountain",false) else 8.0
 if u.kind=="core": return 10.0
 return 6.5

func vision_point75(p:Vector3,t:int)->bool:
 for a in units.values():
  if a.team==t and not a.dead and a.pos.distance_squared_to(p)<=pow(vision_radius75(a),2): return true
 return false

func visible_to(v:Dictionary,t:int)->bool:
 if v.team==t or v.kind in ["tower","core"]: return true
 if not vision_point75(v.pos,t): return false
 if v.kind=="hero": return super.visible_to(v,t)
 return true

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
  float z=abs((UV.y-.5)*40.0);
  float w=mix(10.3,19.8,clamp((x-54.0)/5.0,0.0,1.0));
  float a=mix(texture(fog_old,UV).r,texture(fog_now,UV).r,fade);
  ALBEDO=vec3(.025,.045,.075);
  ALPHA=a*.84*(1.0-smoothstep(w-.15,w+.2,z));
 }"""
 fog_mat75.shader=sh
 fog_mat75.render_priority=3
 fog_node75.material_override=fog_mat75
 fog_node75.hide()

func update_fog75(dt:float):
 if not is_instance_valid(fog_node75): return
 if ended:
  fog_node75.hide()
  return
 fog_node75.show()
 fog_tick75-=dt
 fog_blend75=minf(1.0,fog_blend75+dt*6.5)
 if fog_tick75<=0 or fog_image75==null:
  fog_tick75=.16
  var im=Image.create(FOG_W75,FOG_H75,false,Image.FORMAT_RGBA8)
  im.fill(Color.WHITE)
  for u in units.values():
   if u.team!=local_team or u.dead: continue
   var r=vision_radius75(u)
   var cx=(u.pos.x/164.0+.5)*FOG_W75
   var cy=(u.pos.z/40.0+.5)*FOG_H75
   var rx=(r+1.6)*FOG_W75/164.0
   var ry=(r+1.6)*FOG_H75/40.0
   for y in range(maxi(0,floori(cy-ry)),mini(FOG_H75,ceili(cy+ry)+1)):
    for x in range(maxi(0,floori(cx-rx)),mini(FOG_W75,ceili(cx+rx)+1)):
     var dx=(x+.5-cx)*164.0/FOG_W75
     var dz=(y+.5-cy)*40.0/FOG_H75
     var a=smoothstep(r-1.6,r+1.6,sqrt(dx*dx+dz*dz))
     if a<im.get_pixel(x,y).r: im.set_pixel(x,y,Color(a,a,a,1))
  fog_image75=im
  var mapim=Image.create(FOG_W75,FOG_H75,false,Image.FORMAT_RGBA8)
  for x in range(FOG_W75):
   var wx=(float(x+.5)/FOG_W75-.5)*164.0
   var width=lerpf(10.3,19.8,clampf((absf(wx)-54.0)/5.0,0,1))
   for y in range(FOG_H75):
    var wz=(float(y+.5)/FOG_H75-.5)*40.0
    var a=im.get_pixel(x,y).r*.82*(1.0-smoothstep(width-.2,width+.2,absf(wz)))
    mapim.set_pixel(x,y,Color(.018,.035,.055,a))
  if map_fog_tex75==null: map_fog_tex75=ImageTexture.create_from_image(mapim)
  else: map_fog_tex75.update(mapim)
  if fog_tex75==null:
   fog_tex75=ImageTexture.create_from_image(im)
   fog_old75=ImageTexture.create_from_image(im)
   fog_blend75=1.0
  else:
   fog_old75.update(fog_tex75.get_image())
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
  if models.has(id) and u.kind not in ["tower","core"]:
   models[id].node.visible=not u.dead and (ended or visible_to(u,me.team))
  if models.has(id) and u.has("cast75") and not u.dead:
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
 cast_bar75.visible=not a.is_empty() and not me.dead and not shop.visible and not ended
 if cast_bar75.visible:
  cast_bar75.max_value=maxf(.01,a.end-a.start)
  cast_bar75.value=clampf(match_time-a.start,0,cast_bar75.max_value)
  cast_text75.text="%s  %.1f초"%[D.HEROES[me.hero].skills[a.i],maxf(0,a.end-match_time)]
 for i in range(4):
  var seconds=skill_cast_time75(me.hero,i)
  var suffix="\n시전 시간: "+("%.2f초"%seconds if seconds>0 else "즉시")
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
 fog_tick75=0.0
 fog_image75=null
 fog_tex75=null
 fog_old75=null
 map_fog_tex75=null
 if is_instance_valid(fog_node75): fog_node75.hide()
 if is_instance_valid(respawn_panel75): respawn_panel75.hide()
 if is_instance_valid(cast_bar75): cast_bar75.hide()
 super.clear_match()
