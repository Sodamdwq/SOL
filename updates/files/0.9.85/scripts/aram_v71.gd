extends "res://scripts/arena_v70.gd"

const V71_STATS={"ad":"공격력","ap":"주문력","maxhp":"체력","maxmp":"마나","armor":"방어력","mr":"마법 저항력","as":"공격 속도","speed":"이동 속도","crit":"치명타 확률","haste":"스킬 가속","lifesteal":"흡혈","armor_pen":"물리 관통","magic_pen":"마법 관통"}
# [name, full price, stats, passive/active, component IDs, category]
const V71_EXTRA={
 100:["장검",350,{"ad":10},"",[],0],101:["증폭의 고서",400,{"ap":20},"",[],1],102:["루비 수정",400,{"maxhp":150},"",[],2],103:["천 갑옷",300,{"armor":15},"",[],2],104:["마법무효화 망토",400,{"mr":20},"",[],2],105:["단검",250,{"as":0.10},"",[],3],106:["사파이어 수정",350,{"maxmp":250},"",[],5],107:["치명타 망토",600,{"crit":0.15},"",[],3],108:["빛나는 티끌",250,{"haste":5},"",[],5],109:["장화",300,{"speed":0.35},"",[],4],110:["곡괭이",875,{"ad":25},"",[],0],111:["방출의 마법봉",850,{"ap":45},"",[],1],
 120:["흡혈의 낫",900,{"ad":15,"lifesteal":0.07},"",[100],0],121:["톱날 단검",1000,{"ad":20,"armor_pen":10},"",[100,100],0],122:["콜필드의 전투 망치",1050,{"ad":20,"haste":10},"",[100,100,108],0],123:["악마의 마법서",900,{"ap":25,"haste":10},"",[101,108],1],124:["사라진 양피지",1200,{"ap":40,"maxmp":300,"haste":10},"",[101,106,108],1],125:["점화석",800,{"maxhp":200,"haste":10},"",[102,108],2],126:["쇠사슬 조끼",800,{"armor":40},"",[103,103],2],127:["음전자 망토",850,{"mr":45},"",[104,104],2],128:["열정의 검",1200,{"as":0.20,"crit":0.15,"speed":0.20},"",[105,107],3],129:["곡궁",700,{"as":0.25},"",[105,105],3],130:["역병의 보주",800,{"ap":30},"wound",[101],1],131:["처형인의 대검",800,{"ad":15},"wound",[100],0],
 140:["무한의 검",3400,{"ad":70,"crit":0.25},"crit_amp",[110,110,107],0],141:["몰락한 왕의 검",3200,{"ad":40,"as":0.25,"lifesteal":0.10},"onhit_hp",[120,129,110],3],142:["피바라기",3400,{"ad":75,"lifesteal":0.18},"",[120,110,110],0],143:["마법사의 최후",2800,{"as":0.40,"mr":45},"magic_hit",[129,127],3],144:["루덴의 동반자",2850,{"ap":95,"maxmp":600,"haste":15},"luden",[124,111],1],145:["라바돈의 죽음모자",3600,{"ap":130},"ap_amp",[111,111],1],146:["존야의 모래시계",3250,{"ap":100,"armor":50},"stasis",[111,126],1],147:["가시 갑옷",2450,{"maxhp":200,"armor":65},"reflect",[126,102],2],148:["워모그의 갑옷",3300,{"maxhp":1000},"regen",[102,102,125],2],149:["정령의 형상",2700,{"maxhp":400,"mr":50,"haste":10},"heal_amp",[127,125],2],150:["구원",2300,{"maxhp":200,"maxmp":200,"haste":15},"heal",[125,106],5],151:["필멸자의 운명",3000,{"ad":35,"crit":0.25,"armor_pen":25},"wound",[131,107,110],0],152:["모렐로노미콘",2850,{"ap":75,"maxhp":300,"haste":15},"wound",[130,125],1],153:["마법사의 신발",1100,{"speed":0.65,"magic_pen":12},"",[109],4],154:["광전사의 군화",1100,{"speed":0.65,"as":0.25},"",[109,105],4],155:["판금 장화",1200,{"speed":0.65,"armor":25},"",[109,103],4],156:["헤르메스의 발걸음",1250,{"speed":0.65,"mr":25},"",[109,104],4],157:["공허의 지팡이",3000,{"ap":90,"magic_pen":30},"",[111,101],1]}
var v71_selected=140
var v71_shop_sig=""
var v71_floaters=[]
var v71_catalog={}
var v71_gate_pads=[]
var gates932=[]
var first932=true
const LOST932=[.10,.25,.45,.70,1.]
const PAD932=5.85

func base932(team):
 return Vector3(-76. if team==0 else 76.,0,0)

func dais932(team):
 var center=base932(team)
 var c=team_color(team).lerp(Color("afeaff"),.51)
 var pad=V.pivot(world,center+Vector3.UP*.014)
 V.cylinder(pad,Vector3.DOWN*.062, PAD932,PAD932,.12,Color("46607d"),0,48)
 for radius in [2.4,5.34,PAD932]:
  var rim=V.ring(pad,Vector3.UP*.007,radius,Color("d4bd8e") if radius!=5.34 else c,.045)
  rim.scale.y=.15
 for i in 12:
  var frame=V.pivot(pad,Vector3.ZERO)
  frame.rotation.y=TAU*i/12.
  var rune=V.box(frame,Vector3(0,.009,5.58),Vector3(.24,.006,.24),c,.32)
  rune.rotation.y=.7854
  V.box(frame,Vector3(0,.006,3.82),Vector3(.032,.005,2.68),Color("9eb4c6"))
 var wall=V.pivot(pad,Vector3.ZERO)
 gates932.append(wall)
 var veil=V.cylinder(wall,Vector3.UP*.91,PAD932,PAD932,1.82,Color(c,.16),.15,48)
 veil.material_override=veil.material_override.duplicate()
 veil.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
 for y in [.10,1.69,1.8]:V.ring(wall,Vector3.UP*y,PAD932,c,.028)
 wall.hide()
 for edge in [-1,1]:
  for x in [57,64,71,78]:
   var anchor=Vector3(signf(center.x)*x,0,edge*20.45)
   V.cylinder(world,anchor+Vector3.UP*.97,.62,.93,2.1,Color("324760"),0,8)
   V.cylinder(world,anchor+Vector3.UP*2.,.83,.71,.28,Color("c4a673"),0,8)
   for k in [-1,0,1]:
    var crystal=V.cylinder(world,anchor+Vector3(k*.4,2.72,0),.02,.31,2.24-abs(k)*.89,c,.45,5)
    crystal.rotation.z=-k*.34

func payout932(v):
 var pool=0
 if v.has("plates932"):
  while v.plates932<5 and v.hp<=v.maxhp*(1.-LOST932[v.plates932])+.001:
   pool+=120-(clampi(int(match_time/60.)-10,0,4)*10 if absf(v.pos.x)<30 else 0)
   v.plates932+=1
   v.fortified933=match_time+2.5
 if v.dead:
  if first932:
   first932=false
   pool+=300
  if v.get("twin81",false):pool+=50
 if pool==0 and not v.dead:return
 var nearby=[]
 for hero in units.values():
  if hero.kind!="hero" or hero.team==v.team:continue
  if v.dead:hero.gold+=50.
  if not hero.dead and hero.pos.distance_to(v.pos)<=12.: nearby.append(hero)
 for hero in nearby:
  var amount=float(pool)/nearby.size()
  hero.gold+=amount
  gold_popup_for(hero,v.pos,roundi(amount)+(50 if v.dead else 0))

var v71_score_sig=""
var v71_sell_slot=-1
var v71_search=""
var v71_search_box:LineEdit

func item_spec(id:int)->Array:
 if v71_catalog.has(id): return v71_catalog[id]
 if V71_EXTRA.has(id): return V71_EXTRA[id]
 if id<0 or id>=96: return []
 var s=floori(id/16.0); var j=id%16; var it=D.ITEMS[s][j]; var k={"hp":"maxhp","mp":"maxmp"}.get(it[2],it[2]); var stats={k:it[3]}; var typ=str(it[4]); var category=0 if k=="ad" else (1 if k=="ap" else (3 if k=="as" else (4 if k=="speed" else (5 if k=="maxmp" else 2))))
 var comp={"ad":100,"ap":101,"maxhp":102,"armor":103,"mr":104,"as":105,"speed":109,"maxmp":106}.get(k,108)
 var recipe_ids=[]
 if s==4: category=4; recipe_ids=[109] if j>=2 else []
 elif j>=2:
  recipe_ids=[comp,comp] if it[1]>=1000 else [comp]
  if it[1]>=2400: recipe_ids=[{"ad":122,"ap":123,"maxhp":125,"armor":126,"mr":127,"as":129,"maxmp":124}.get(k,comp),comp]
  if it[1]>=3000: recipe_ids.append(108)
 v71_catalog[id]=[it[0],it[1],stats,typ,recipe_ids,category]; return v71_catalog[id]

func inv(u:Dictionary)->Array:
 return u.get("inventory",[-1,-1,-1,-1,-1,-1])

func item_art(id:int)->Texture2D:
 if id<0: return gear_icon(0,-1)
 if id<96: return gear_icon(floori(id/16.0),id%16)
 var a=item_spec(id); var cat=int(a[5]); return gear_icon([0,0,2,3,4,5][cat],0 if id<120 else (3 if id<140 else 8+(id%6)))

func item_details(id:int)->String:
 var a=item_spec(id)
 if a.is_empty(): return "빈 슬롯"
 var lines=[str(a[0])+"  ·  %d G"%a[1]]
 for k in a[2]:
  var value=float(a[2][k]); lines.append(V71_STATS.get(k,k)+" +"+("%.0f%%"%(value*100) if k in ["crit","lifesteal","as"] else ("%.2f"%value if k=="speed" else "%.0f"%value)))
 if a[3]!="": lines.append(D.EFFECT_NAMES.get(a[3],{"wound":"공격 시 치유 감소","crit_amp":"치명타 추가 피해","onhit_hp":"기본 공격 시 현재 체력 비례 피해","magic_hit":"기본 공격 추가 마법 피해","luden":"스킬 적중 추가 피해","ap_amp":"총 주문력 30% 증가","heal_amp":"받는 회복 25% 증가"}.get(a[3],a[3])))
 if not a[4].is_empty():
  var names=[]; var total=0
  for child in a[4]: names.append(item_spec(child)[0]); total+=item_spec(child)[1]
  lines.append(" + ".join(names)+" + %d G"%maxi(0,int(a[1])-total))
 return "\n".join(lines)

func credit_child(id:int,bag:Array,used:Array)->int:
 for i in range(6):
  if bag[i]==id and not i in used: used.append(i); return int(item_spec(id)[1])
 var result=0
 for child in item_spec(id)[4]: result+=credit_child(child,bag,used)
 return result

func quote_item(u:Dictionary,id:int)->Dictionary:
 var a=item_spec(id); var bag=inv(u); var used=[]; var discount=0
 if a.is_empty(): return {"ok":false,"price":0,"used":[]}
 for child in a[4]: discount+=credit_child(child,bag,used)
 var ok=bag.has(-1) or not used.is_empty()
 if (id>=140 and int(a[1])>=1900) or (id<96 and id%16>=8):
  if id in bag: ok=false
 if a[5]==4:
  for i in range(6):
   if bag[i]>=0 and item_spec(bag[i])[5]==4 and not i in used: ok=false
 return {"ok":ok,"price":maxi(0,int(a[1])-discount),"used":used}

func shop_allowed(u:Dictionary)->bool:
 return u.dead or (not u.get("left_shop",false) and in_base(u))

func purchase(u:Dictionary,id:int)->bool:
 if not shop_allowed(u): return false
 var q=quote_item(u,id)
 if not q.ok or u.gold<q.price: return false
 var bag=inv(u)
 for i in q.used: bag[i]=-1; u.item_cd[i]=0.0
 var i=bag.find(-1)
 if i<0: return false
 bag[i]=id; u.inventory=bag; u.gold-=q.price; recalc(u)
 if u.id==local_id: sound("buy")
 return true

func sell_item(u:Dictionary,i:int):
 if not shop_allowed(u) or i<0 or i>=6 or inv(u)[i]<0: return
 u.gold+=floorf(item_spec(inv(u)[i])[1]*0.7); u.inventory[i]=-1; u.item_cd[i]=0; recalc(u)

func buy(u:Dictionary,slot:int,index:int):
 if index<0: sell_item(u,slot)
 elif slot>=0 and slot<6 and index<16: purchase(u,slot*16+index)

func buy_part(_u:Dictionary,_s:int,_j:int)->bool: return false

func recalc(u:Dictionary,full:bool=false):
 var oldhp=float(u.hp); var oldmp=float(u.mp); var oldmax=float(u.maxhp); var oldmana=float(u.maxmp)
 super.recalc(u,full); u.v71_effects=[]
 for id in inv(u):
  if id<0: continue
  var a=item_spec(id)
  for k in a[2]: u[k]=u.get(k,0.0)+a[2][k]
  match a[3]:
   "lifesteal": u.lifesteal+=0.16
   "haste": u.haste+=18
   "crit": u.crit+=0.25
   "hp": u.maxhp+=160
   "ap": u.ap+=25
   "speed": u.speed+=0.55
   "drain": u.drain+=0.14
   "mp": u.maxmp+=150
   "reflect": u.reflect=true
   "regen": u.regen=true
   "chain": u.chain=true
   "ghost": u.ghost=true
   _: pass
  if a[3]!="" and not a[3] in u.v71_effects: u.v71_effects.append(a[3])
 if "ap_amp" in u.v71_effects: u.ap*=1.30
 u.crit=minf(1.0,u.crit)
 u.hp=u.maxhp if full else (0.0 if u.dead else clampf(oldhp+u.maxhp-oldmax,1,u.maxhp))
 u.mp=u.maxmp if full else clampf(oldmp+u.maxmp-oldmana,0,u.maxmp)

func bot_shop(u:Dictionary):
 if not shop_allowed(u): return
 var path=[140,141,142,151,143,154] if u.hero in [1,10] else ([144,145,146,152,157,153] if u.hero in [3,9] else ([147,149,148,150,155,146] if u.hero in [2,6] else ([150,144,149,152,146,153] if u.hero in [5,11] else [141,142,151,147,149,155])))
 for id in path:
  if id in inv(u): continue
  if purchase(u,id): continue
  for c in item_spec(id)[4]:
   if not c in inv(u):
    if not purchase(u,c):
     for sub in item_spec(c)[4]:
      if not sub in inv(u): purchase(u,sub)
  break

func item_active(u:Dictionary,i:int):
 if i<0 or i>=6 or u.dead or u.item_cd[i]>0 or inv(u)[i]<0: return
 match item_spec(inv(u)[i])[3]:
  "barrier": u.shield=190+u.maxhp*0.08; u.shield_time=3.0
  "sprint": u.buff=4.0
  "heal": heal(u,160+u.ap*0.3)
  "blink": dash(u,u.pos+Vector3(sin(u.yaw),0,cos(u.yaw))*3,3)
  "stasis": u.guard=2.0; u.stun=2.0; u.dest=u.pos; u.target=0
  _: return
 u.item_cd[i]=35; effect(u.pos,1.1,Color("f0d19a"),0.5)
 item_flash917(u,item_spec(inv(u)[i])[3])

func apply_action(u:Dictionary,kind:String,value):
 if match_time<5.0 and kind=="move" and value is Vector3 and value.distance_to(portals[u.team].position)<1.8: return
 if kind=="purchase71":
  if value is int: purchase(u,value)
  return
 if kind=="sell71":
  if value is int: sell_item(u,value)
  return
 super.apply_action(u,kind,value)

func refresh_shop():
 if not is_instance_valid(shop_filters) or not units.has(local_id): return
 var u=units[local_id]; var signature=str([int(u.gold),inv(u),shop_recommended,shop_filter,v71_selected,shop_allowed(u),v71_sell_slot,v71_search])
 if signature==v71_shop_sig and shop_rows.get_child_count()>0: return
 if is_instance_valid(v71_search_box) and v71_search_box.has_focus() and v71_shop_sig!="": return
 v71_shop_sig=signature; shop_filters.show(); shop_tab.text="전체 아이템" if shop_recommended else "추천 아이템"
 for i in range(shop_filters.get_child_count()):
  var b=shop_filters.get_child(i); b.text=["전체","공격","마법","방어","공속","이동","보조"][i]; b.modulate=Color("f1cf83") if not shop_recommended and i==shop_filter+1 else Color.WHITE
 for ch in shop_rows.get_children(): shop_rows.remove_child(ch); ch.queue_free()
 var toolbar=HBoxContainer.new(); shop_rows.add_child(toolbar); label(toolbar,"◆ %d G"%int(u.gold),21)
 v71_search_box=LineEdit.new(); toolbar.add_child(v71_search_box); v71_search_box.placeholder_text="아이템 이름 검색"; v71_search_box.text=v71_search; v71_search_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL; v71_search_box.text_submitted.connect(func(x):search71(x))
 button(toolbar,"검색",func():search71(v71_search_box.text)); button(toolbar,"초기화",func():search71("")); label(toolbar,"구매 가능" if shop_allowed(u) else "상점 이용 불가",14)
 var row=HBoxContainer.new(); shop_rows.add_child(row)
 for i in range(6):
  var id=int(inv(u)[i]); var b=button(row,str(i+1),func():select_sell71(i)); decorate_button(b,item_art(id),30); b.custom_minimum_size=Vector2(68,40); b.disabled=id<0; b.tooltip_text=item_details(id); b.modulate=Color("ffdb7b") if v71_sell_slot==i else Color.WHITE
 var sell=button(row,"판매",func():send_action("sell71",v71_sell_slot)); sell.disabled=v71_sell_slot<0 or not shop_allowed(u) or (v71_sell_slot>=0 and inv(u)[v71_sell_slot]<0)
 var body=HBoxContainer.new(); shop_rows.add_child(body); body.add_theme_constant_override("separation",9)
 var left=PanelContainer.new(); body.add_child(left); left.size_flags_horizontal=Control.SIZE_EXPAND_FILL; left.add_theme_stylebox_override("panel",hud_style(Color("101f2d"),Color("485970"),4)); var sc=ScrollContainer.new(); left.add_child(sc); sc.custom_minimum_size=Vector2(530,354); sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 var grid=GridContainer.new(); sc.add_child(grid); grid.columns=5; grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL; grid.add_theme_constant_override("h_separation",4); grid.add_theme_constant_override("v_separation",4)
 var ids=[]
 if shop_recommended and v71_search.is_empty():
  var path=[140,141,142,151,143,154] if u.hero in [1,10] else ([144,145,146,152,157,153] if u.hero in [3,9] else ([147,149,148,150,155,146] if u.hero in [2,6] else ([150,144,149,152,146,153] if u.hero in [5,11] else [141,142,151,147,149,155])))
  ids=[100,101,102,105,106,109]+path
  for id in path:
   for child in item_spec(id)[4]:
    if not child in ids: ids.append(child)
 else:
  for id in V71_EXTRA: ids.append(id)
  for id in range(96): ids.append(id)
  for id in range(160,172): ids.append(id)
 for id in ids:
  var spec=item_spec(id)
  if not v71_search.is_empty() and not v71_search.to_lower() in str(spec[0]).to_lower(): continue
  if not shop_recommended and shop_filter>=0 and spec[5]!=shop_filter: continue
  var q=quote_item(u,id); var b=button(grid,"%s\n%d G"%[spec[0],q.price],func():select_item71(id)); decorate_button(b,item_art(id),36); b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP; b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER; b.custom_minimum_size=Vector2(102,67); b.add_theme_font_size_override("font_size",11); b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS; b.tooltip_text=item_details(id); b.modulate=Color("f1cf83") if id==v71_selected else Color.WHITE
 var detail=PanelContainer.new(); body.add_child(detail); detail.custom_minimum_size.x=345; detail.add_theme_stylebox_override("panel",hud_style(Color("101f2d"),Color("9e8050"),8)); var right=VBoxContainer.new(); detail.add_child(right)
 var a=item_spec(v71_selected); var q=quote_item(u,v71_selected)
 var title=HBoxContainer.new(); right.add_child(title); score_icon(title,item_art(v71_selected),item_details(v71_selected),43); label(title,str(a[0]),20)
 var info=label(right,item_details(v71_selected),13); info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 if not a[4].is_empty():
  label(right,"└  하위 아이템",15); var recipe_row=HBoxContainer.new(); right.add_child(recipe_row)
  for child in a[4]:
   var cq=quote_item(u,child); var b=button(recipe_row,"%d G"%cq.price,func():select_item71(child)); decorate_button(b,item_art(child),35); b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP; b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER; b.custom_minimum_size=Vector2(72,61); b.tooltip_text=item_details(child)
  label(right,"보유 하위템 %d개 자동 사용"%q.used.size(),13)
 var spacer=Control.new(); right.add_child(spacer); spacer.size_flags_vertical=Control.SIZE_EXPAND_FILL
 var purchase_button=button(right,"구매  ·  %d G"%q.price,func():send_action("purchase71",v71_selected)); purchase_button.custom_minimum_size.y=43; purchase_button.disabled=not q.ok or not shop_allowed(u) or u.gold<q.price

func search71(x:String):
 v71_search=x.strip_edges(); v71_shop_sig=""; ifocus71(); refresh_shop()
func ifocus71():
 if is_instance_valid(v71_search_box): v71_search_box.release_focus()
func select_item71(id:int):
 v71_selected=id; v71_shop_sig=""; refresh_shop()
func select_sell71(i:int):
 v71_sell_slot=i; v71_shop_sig=""; refresh_shop()

func update_hud():
 super.update_hud()
 if not units.has(local_id): return
 var u=units[local_id]; hud_xp.max_value=180.0+u.level*100.0; hud_xp.value=hud_xp.max_value if u.level>=18 else u.xp; hud_xp.tooltip_text="경험치 %d / %d"%[int(u.xp),int(hud_xp.max_value)]
 for i in range(6):
  var id=int(inv(u)[i])
  if item_buttons[i].get_meta("art917",-999)==id: continue
  item_buttons[i].set_meta("art917",id)
  item_buttons[i].icon=item_art(id); item_buttons[i].tooltip_text=item_details(id); item_buttons[i].text=""

func item_charges89(id:int)->int:
 if id in [220,222,224]: return 1
 if id==221: return 2
 if id==225: return 0
 if id>=230 and id<=233: return id-228
 if id>=240 and id<=243: return id-238
 return -1

func stacks958(u,ef)->String:
 match ef:
  "seed977","blade977","book977","ward977": return str(int(u.get("mana_stack977",0)))
  "tideblade977","starbook977","deepward977": return "300"
  "pulse951": return "+%d"%int(u.get("heart_growth979",0))
  "glory821": return "+%d"%int(u.get("glory_count821",0))
  "charged89": return str(int(u.get("charge89",0)))
  "third821": return str(int(u.get("third_hits821",0))%3)
  "rootheal76": return str(int(u.get("hit76",0))%3)
  "rage76": return str(u.get("rage76_count",0) if match_time-u.get("rage76_last",-10.)<4 else 0)
  "balance821","phantom821","focus821":
   var prefix=ef.trim_suffix("821")
   return str(u.get(prefix+"_stack821",0) if u.get(prefix+"_until821",0.)>match_time else 0)
  "poison822","carve821","mshred821","venom89":
   var target=u.get("target",0)
   if not units.has(target) or units[target].kind!="hero": target=u.get("last_stack958",0)
   var v=units.get(target,{})
   if v.is_empty() or v.dead: return "0"
   if ef=="venom89": return str(u.get("venom89_"+str(target),0))
   if ef=="poison822":
    var mark=u.get("poison958_"+str(target),[])
    return str(mark[0] if not mark.is_empty() and mark[1]>match_time else 0)
   var prefix=ef.trim_suffix("821")
   return str(v.get(prefix+"_stack821",0) if v.get(prefix+"_until821",0.)>match_time else 0)
 return ""

func corner959(l:Label):
 l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
 l.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 l.add_theme_font_size_override("font_size",9)
 l.add_theme_constant_override("outline_size",2)
 l.add_theme_color_override("font_outline_color",Color("040712"))
 l.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
 l.offset_left=-28
 l.offset_right=-1
 l.offset_top=-14
 l.offset_bottom=-1

func stack_label958(icon,txt):
 var l=Label.new()
 icon.add_child(l)
 l.name="Stacks958"
 l.mouse_filter=Control.MOUSE_FILTER_IGNORE
 corner959(l)
 l.add_theme_color_override("font_color",Color("ffe398"))
 l.text=txt
 return l

func update_score():
 if not is_instance_valid(score_content): return
 var rows=[]
 for u in units.values():
  if u.kind=="hero": rows.append([u.id,u.level,u.kills,u.deaths,u.assists,u.get("cs",0),inv(u),u.dead,u.spells])
 var signature=str(rows)+str(team_kills)
 if signature==v71_score_sig:
  for id in score_live:
   if units.has(id): score_live[id][1].text=str(int(units[id].gold)); score_live[id][0].text=D.HEROES[units[id].hero].name+(" · %d초"%ceili(units[id].respawn) if units[id].dead else "")
   if units.has(id):
    for pair in score_live[id][2]:
     pair[0].text=stacks958(units[id],pair[1])
  return
 v71_score_sig=signature; score_live.clear()
 for ch in score_content.get_children(): score_content.remove_child(ch); ch.queue_free()
 var title=label(score_content,"%d     :     %d"%team_kills,25); title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 for t in [0,1]:
  var head=HBoxContainer.new(); score_content.add_child(head); score_cell(head,"청팀" if t==0 else "홍팀",148,team_color(t)); score_cell(head,"LV",30); score_cell(head,"K/D/A",90); score_cell(head,"CS",38); score_cell(head,"스펠",66); score_cell(head,"아이템",232); score_cell(head,"골드",70)
  for u in units.values():
   if u.kind!="hero" or u.team!=t: continue
   var panel=PanelContainer.new(); score_content.add_child(panel); panel.add_theme_stylebox_override("panel",hud_style(Color("23384b") if u.id==local_id else Color("111e2d"),team_color(t).darkened(0.45),3))
   var r=HBoxContainer.new(); panel.add_child(r); r.add_theme_constant_override("separation",5); score_icon(r,atlas(u.hero),D.HEROES[u.hero].role,29); var name=score_cell(r,D.HEROES[u.hero].name,108,team_color(t).lightened(0.4)); score_cell(r,str(u.level),30); score_cell(r,"%d / %d / %d"%[u.kills,u.deaths,u.assists],90); score_cell(r,str(u.get("cs",0)),38)
   for i in u.spells: score_icon(r,spell_icon(i),D.SPELLS[i]+"\n"+SPELL_DESC[i],27)
   var badges=[]
   for id in inv(u):
    var icon=score_icon(r,item_art(id),item_details(id),32)
    if id<0: continue
    var ef=item_spec(id)[3]
    var txt=stacks958(u,ef)
    if txt!="": badges.append([stack_label958(icon,txt),ef])
    elif self.item_charges89(id)>=0: stack_label958(icon,str(self.item_charges89(id)))
   var gold=score_cell(r,str(int(u.gold)),70,Color("e6c47b")); score_live[u.id]=[name,gold,badges]
   if u.dead: r.modulate=Color("9aa5af")

func build_world():
 super.build_world()
 for n in arena.get_children():
  if not n is MeshInstance3D: continue
  var p=n.position*arena.scale
  if n.mesh is BoxMesh and n.mesh.size.x>100 and absf(p.z)>9 and p.y>0:
   n.mesh=n.mesh.duplicate(); n.mesh.size.x=82.0
  elif absf(p.x)>55 and absf(p.z)>10 and absf(p.z)<12.2 and p.y>0: n.hide()
 for n in world.get_children():
  if n is MeshInstance3D and absf(n.position.x)>55 and absf(n.position.z)>9.6 and absf(n.position.z)<13: n.hide()
 for t in [0,1]:
  dais932(t)
  var s=-1.0 if t==0 else 1.0; portals[t].position=Vector3(s*69,0,-s*8.0)
  V.box(world,Vector3(s*68.5,-0.73,0),Vector3(29,1.4,31.2),Color("526983"))
  for side in [-1,1]:
   V.box(world,Vector3(s*68.5,-1.5,side*15.4),Vector3(29,1,0.7),Color("788da4"))
   for x in [54.7]:
    V.box(world,Vector3(s*x,0.8,side*15.4),Vector3(0.9,1.5,0.9),Color("8da4bd")); V.ball(world,Vector3(s*x,1.7,side*15.4),Vector3(0.35,0.45,0.35),team_color(t),0.7)
  V.box(world,Vector3(s*82.7,0.5,0),Vector3(.8,1,31.1),Color("788da4"))
  var p=Node3D.new(); world.add_child(p); v71_gate_pads.append(p); V.cylinder(p,Vector3(0,.07,0),1.05,1.13,.14,Color("34485e"),0,12); V.ring(p,Vector3(0,.20,0),1.1,team_color(t),.065); V.ring(p,Vector3(0,.22,0),.7,team_color(t),.025)

func clamp_pos(p:Vector3)->Vector3:
 var width=lerpf(10.2,14.8,clampf((absf(p.x)-52.0)/5.0,0,1)); return Vector3(clampf(p.x,-81.9,81.9),0,clampf(p.z,-width,width))

func begin_match(c:Dictionary):
 first932=true
 super.begin_match(c); wave_time=25.0
 for u in units.values():
  if u.kind=="hero": u.gold=1400.0; u.inventory=[-1,-1,-1,-1,-1,-1]; u.left_shop=false
  elif u.kind=="core": u.pos.x=-69.0 if u.team==0 else 69.0; u.dest=u.pos
  elif u.kind=="tower" and not u.get("fountain",false) and not u.get("inhibitor",false) and absf(u.pos.x)>55:
   u.pos.x=-62.5 if u.team==0 else 62.5; u.pos.z=signf(u.pos.z)*5.6; u.dest=u.pos

func portal_destination(t:int)->Vector3:
 var outer=false; var inner=40.5; var s=-1.0 if t==0 else 1.0
 for v in units.values():
  if v.team!=t or v.kind!="tower" or v.get("inhibitor",false) or v.get("fountain",false): continue
  if absf(v.pos.x)<30 and not v.dead: outer=true
  elif absf(v.pos.x)<50: inner=absf(v.pos.x)
 return Vector3(s*(23.05 if outer else inner+2.8),0,0)

func hero_ai(u:Dictionary):
 if match_time<5.0: bot_shop(u); u.dest=u.pos; u.target=0; return
 super.hero_ai(u)

func move_unit(u:Dictionary,goal:Vector3,dt:float):
 if match_time<5.0 and u.kind=="hero" and in_base(u):
  goal.x=minf(goal.x,-70.4) if u.team==0 else maxf(goal.x,70.4)
 super.move_unit(u,goal,dt)

func spawn_wave():
 wave_num+=1
 for t in [0,1]:
  var super_wave=false
  var core_x=69.
  var twin_sum=0.
  var twins=0
  for v in units.values():
   if v.team!=t and v.get("inhibitor",false) and v.dead: super_wave=true
   if v.team==t and v.kind=="core": core_x=absf(v.pos.x)
   if v.team==t and v.kind=="tower" and v.get("twin81",false):
    twin_sum+=absf(v.pos.x); twins+=1
  var gate=twin_sum/float(twins) if twins>0 else core_x-4.
  for i in range(7 if super_wave or (wave_num>=3 and wave_num%2==1) else 6):
   var k="melee" if i<3 else ("caster" if i<6 else "siege"); var s=-1.0 if t==0 else 1.0
   var hp=340.0 if i<3 else (240.0 if i<6 else (1020.0 if super_wave else 520.0)); var u=base_unit(t,k,Vector3(s*minf(core_x-2.65,gate+floorf(float(i)/3.)*.65),0,float(i%3-1)*.9),hp+wave_num*5)
   u.ad=(15.0 if i<3 else (19.0 if i<6 else (60.0 if super_wave else 33.0)))+wave_num*.46; u["range"]=1.0 if i<3 or super_wave and i==6 else 5.3; u.speed=2.55; u["as"]=.75; u.armor=6; u.mr=6; u.super_minion=super_wave and i==6

func grant_xp(u:Dictionary,amount:float):
 if u.level>=18: return
 u.xp+=amount
 while u.level<18 and u.xp>=180.0+u.level*100.0:
  u.xp-=180.0+u.level*100.0; u.level+=1; recalc(u)

func kill(v:Dictionary,src:int):
 if v.dead: return
 if v.kind in ["melee","caster","siege"]:
  v.dead=true; v.hp=0; v.target=0; v.moving=false; pending.erase(v.id)
  var near=[]
  for a in units.values():
   if a.kind=="hero" and a.team!=v.team and not a.dead and (a.pos.distance_to(v.pos)<=16.0 or a.id==src): near.append(a)
  var xp=64.0 if v.kind=="melee" else (32.0 if v.kind=="caster" else 100.0)
  for a in near:
   grant_xp(a,xp/maxi(1,near.size()))
   var amount=0
   if a.id==src: amount=20 if v.kind=="melee" else (17 if v.kind=="caster" else 45); a.cs+=1
   elif a.pos.distance_to(v.pos)<=12.5: amount=6
   if amount>0: a.gold+=amount; gold_popup_for(a,v.pos,amount)
   if a.hero==9 and a.pos.distance_to(v.pos)<8: heal(a,18+0.08*a.ap); a.mp=minf(a.maxmp,a.mp+12)
  return
 super.kill(v,src)
 if v.get("inhibitor",false): v.rebuild_at=match_time+250.0
 if v.kind=="hero": v.respawn=10+v.level*1.65

func gold_popup_for(u:Dictionary,p:Vector3,amount:int):
 if u.id==local_id: receive_gold71(p,amount)
 elif hosting and u.owner>1: receive_gold71.rpc_id(u.owner,p,amount)

@rpc("authority","call_remote","unreliable")
func receive_gold71(p:Vector3,amount:int):
 var n=Label3D.new(); world.add_child(n); n.position=p+Vector3(0,1.4,0); n.text="+%d"%amount; n.font=korean_font; n.font_size=34; n.pixel_size=.012; n.modulate=Color("ffd568"); n.outline_size=7; n.billboard=BaseMaterial3D.BILLBOARD_ENABLED; n.no_depth_test=true; v71_floaters.append({"node":n,"life":1.0})

func respawn(u:Dictionary):
 u.left_shop=false; super.respawn(u)

func simulate(dt:float):
 for u in units.values():
  if u.kind=="hero":
   if not u.dead and not in_base(u): u.left_shop=true
   if not u.dead and match_time>=30.0: grant_xp(u,5.0*dt)
   if not u.dead and 148 in inv(u) and match_time-u.get("last_combat71",0.0)>=6.0:
    if u.hp<u.maxhp: item_flash917(u,"regen")
    heal(u,u.maxhp*.025*dt)
  elif u.get("inhibitor",false) and u.dead and u.get("rebuild_at",INF)<=match_time:
   u.dead=false; u.hp=u.maxhp; u.rebuild_at=INF
 super.simulate(dt)
 if match_time<5.:
  for u in units.values():
   if u.kind!="hero" or u.dead:continue
   var center=base932(u.team)
   if u.pos.distance_to(center)>PAD932-.08:
    u.pos=center.move_toward(u.pos,PAD932-.08)
    u.dest=u.pos

func damage(id:int,src:int,raw:float,dtype:String):
 if not units.has(id) or units[id].dead: return
 var v=units[id]; var a=units.get(src,{}); var old=float(v.hp)+float(v.shield)
 if snow_immune985(v):
  if periodic_target985==id: super.damage(id,src,raw,dtype)
  return
 # Only contested lane and Nexus turrets have this field. Check on impact,
 # so a minion entering or dying immediately changes the next hit.
 if v.has("fortified933"):
  if a.get("kind","")=="hero":
   var wave=false
   for ally in units.values():
    if ally.dead or ally.team!=a.team or ally.kind not in ["melee","caster","siege"]: continue
    if ally.pos.distance_squared_to(v.pos)<=v["range"]*v["range"]:
     wave=true
     break
   if not wave:raw*=.30
  if v.fortified933>match_time:raw*=.80
 var effects71=a.get("v71_effects",[]); var onhit=(attack_source or projectile_source) and dtype=="physical" and a.get("kind","")=="hero" and v.kind not in ["tower","core"]
 if onhit and "onhit_hp" in effects71: raw+=v.hp*.045; item_flash917(v,"onhit_hp")
 super.damage(id,src,raw,dtype)
 if old<=float(v.hp)+float(v.shield): return
 if v.kind=="tower" and not v.get("inhibitor",false) and not v.get("fountain",false): payout932(v)
 if v.kind=="hero": v.last_combat71=match_time
 if not a.is_empty() and a.kind=="hero":
  a.last_combat71=match_time
  if v.kind=="hero" and "wound" in effects71: v.wound71=match_time+3.0; item_flash917(v,"wound")
  if not v.dead and onhit and "magic_hit" in effects71: super.damage(id,src,35.0,"magic"); item_flash917(v,"magic_hit")
  if not v.dead and dtype=="magic" and not attack_source and not projectile_source and v.kind not in ["tower","core"] and "luden" in effects71 and a.get("luden_ready71",0.0)<=match_time:
   item_flash917(v,"luden")
   a.luden_ready71=match_time+12.0; super.damage(id,src,70.0+a.ap*.12,"magic")
   effect(v.pos,.8,Color("967dff"),.25)

func heal(u:Dictionary,value:float):
 if u.get("wound71",0.0)>match_time and u.ignite<=0: value*=.6
 if "heal_amp" in u.get("v71_effects",[]):
  if value>0 and u.hp<u.maxhp: item_flash917(u,"heal_amp")
  value*=1.25
 # Base game already applies ignite's 40% reduction; cancel its duplicate multiplier in arena_v70.
 if u.ignite>0: value/=.6
 super.heal(u,value)

func make_model(u:Dictionary)->Dictionary:
 var m=super.make_model(u)
 if u.has("plates932"):
  m.brace933=V.box(m.bar_pivot,Vector3(0,-.104,.06),Vector3(m.bar_width,.042,.018),Color("ffd171"),.32)
  m.brace933.hide()
  for loss in LOST932.slice(0,4):
   V.box(m.bar_pivot,Vector3((.5-loss)*m.bar_width,0,.066),Vector3(.036,.125,.013),Color("332d25"))
 if u.get("fountain",false): m.bar_pivot.hide()
 return m

func _process(dt):
 super._process(dt)
 for wall in gates932:
  wall.visible=playing and match_time<5.
  if wall.visible:wall.scale.y=maxf(.002,1.-smoothstep(4.7,5.,match_time))
 if playing and match_time<5.0 and units.has(local_id) and not units[local_id].dead:
  match_message="출발까지 %d초"%ceili(5-match_time); message_time=.2
 for i in range(v71_gate_pads.size()): v71_gate_pads[i].position=portal_destination(i) if playing else Vector3(0,-9,0)
 for id in tower_rings:
  if models.has(id) and models[id].has("brace933"):
   models[id].brace933.visible=units.has(id) and not units[id].dead and units[id].get("fortified933",0.)>match_time
 for id in ruins.keys():
  if units.has(id) and not units[id].dead: ruins[id].queue_free(); ruins.erase(id)
 for i in range(v71_floaters.size()-1,-1,-1):
  var f=v71_floaters[i]; f.life-=dt; f.node.position.y+=dt*.85; f.node.modulate.a=clampf(f.life*2.8,0,1)
  if f.life<=0: f.node.queue_free(); v71_floaters.remove_at(i)

func clear_match():
 for f in v71_floaters: f.node.queue_free()
 v71_floaters.clear(); v71_shop_sig=""; v71_score_sig=""; v71_sell_slot=-1; v71_search=""; super.clear_match()
