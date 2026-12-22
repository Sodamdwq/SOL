extends "res://scripts/presentation_v814.gd"
# Original equipment. Each entry has its own art, build path and effect.
const NEW986=[
 [280,"삭월의 원륜낫",3050,{"ad":45,"armor_pen":13,"haste":10},"ringcut986",[178,122,100],0,"삭월: 사용 시 자신 주변 반경 2.9의 적에게 45 + 추가 공격력 65%의 물리 피해. 체력 40% 미만 대상에게 25% 증폭. 미니언 피해 65%, 구조물 제외. 12초."],
 [281,"심층 균열못",3000,{"ad":42,"armor_pen":7,"haste":15},"rivet986",[121,122,114],0,"심층 관통: 방어력 23% 관통, 다른 장비의 고정 물리 관통력 1당 0.4% 추가 관통(최대 33%). 다른 % 방어 관통 장비와 중복 구매 불가."],
 [282,"검은 유성의 인장",2850,{"ad":43,"armor_pen":14,"haste":10},"meteor986",[178,122],0,"유성 회귀: 적 챔피언 처치 또는 어시스트 시 궁극기 남은 재사용 대기시간 18% 감소. 10초."],
 [283,"청명의 태엽검",2700,{"as":.32,"crit":.25,"speed":.12},"clockblade986",[128,129,133],3,"태엽 가속: 적 챔피언 또는 미니언에게 주 기본 공격 적중 시 Q·W·E의 남은 대기시간 10% 감소(스킬마다 최대 0.65초). 0.30초에 한 번. 궁극기 및 재사용 가능 대기창 제외."],
 [284,"적광의 나침반",2950,{"ad":35,"crit":.25,"haste":12},"redcompass986",[172,122,108],3,"적광: 적 챔피언에게 기본 공격 치명타 적중 시 4초간 다음 챔피언 대상 스킬 피해에 30 + 추가 공격력 25%의 마법 피해. 소모 후 5초."],
 [285,"은백의 사슬깃",2750,{"maxhp":290,"armor":48},"chaincollar986",[126,125,103],2,"냉철: 적 챔피언 기본 공격에 실제 피해를 받으면 공격자의 공격 속도가 1.5초간 15% 감소. 중첩되지 않음."],
 [286,"적철의 축전기",2900,{"maxhp":360,"armor":28,"mr":30},"capacitor986",[116,132,103],2,"과부하 방벽: 사용 시 3초간 받는 물리 및 마법 피해 18% 감소. 지속 중 이동 속도 20% 감소. 35초."],
 [287,"대지의 강완",3050,{"ad":40,"maxhp":330,"haste":15},"earthfist986",[116,122,100],0,"대지의 맥박: 5초 안에 적 챔피언에게 스킬 피해를 3번 주면 45 + 잃은 체력 6% 회복. 적중 간격 최소 0.4초, 발동 후 8초."],
 [288,"바람매듭 나팔",2450,{"ap":45,"maxhp":220,"haste":15},"hornmark986",[117,123,108],5,"화음의 인장: 적 챔피언에게 스킬 피해를 주면 3초간 인장. 다른 아군 챔피언의 피해로 소모되어 35 + 주문력 20%의 마법 피해. 대상별 8초."],
 [289,"옥빛 물시계",2400,{"maxhp":260,"armor":18,"mr":18,"haste":12},"jadeclock986",[125,132,108],5,"수호의 시간: 사용 시 6 거리 내 체력 비율이 가장 낮은 다른 아군 챔피언에게 4초 동안 받는 물리·마법 피해 12% 감소. 40초."],
 [290,"유리성 프리즘",3000,{"ap":75,"haste":12,"magic_pen":5},"prism986",[111,123,113],1,"삼중 굴절: 동일 적 챔피언에게 4초 안에 마법 피해를 3회 주면 45 + 주문력 25% 추가 마법 피해. 적중 간격 최소 0.65초. 대상별 7초."],
 [291,"달무리 연등",2650,{"ap":60,"maxhp":200,"haste":15},"moonlamp986",[117,123,101],1,"달빛 탐사: 사용 시 반경 6.5 이내의 모든 적 챔피언을 4초간 아군에게 드러냅니다. 피해 없음, 시야 제한 상태에는 기존 규칙 적용. 35초."]
]
const ACTIVE986=["ringcut986","capacitor986","jadeclock986","moonlamp986"]
const PEN986=[151,162,176,281]
const RECALL_TIME986=6.0
const RECALL_CD986=60.0
const RECALL_PRICE988=150
const RECALL_MAX988=3
const PREMIUM_PRICE988=500
const PREMIUM_MAX988=2
var premium_scroll_art988:Texture2D
var premium_shop_button988:Button
var premium_button988:Button
var premium_count988:Label
var premium_shade988:ColorRect
var premium_number988:Label
var premium_key988:Label
var recall_scroll_art988:Texture2D
var recall_shop_button988:Button
var recall_count988:Label
var recall_button986:Button
var recall_shade986:ColorRect
var recall_number986:Label
var recall_key986:Label
var recall_bar986:ProgressBar
var recall_note986:Label
var recall_art986:Texture2D

func _ready():
 super._ready()
 for row in NEW986: v71_catalog[row[0]]=row.slice(1,7)
 for i in 3:
  var path="res://assets/equipment986_"+str(i)+".json"
  var pack=JSON.parse_string(FileAccess.get_file_as_string(path))
  if pack is Dictionary: painted_pack814.merge(pack,true)
  else: push_error("Missing SOL equipment art: "+path)
 painted_cache814.clear()
 recall_art986=painted_art814("recall986")
 recall_scroll_art988=painted_art814("recall_scroll988")
 if recall_scroll_art988==null:recall_scroll_art988=recall_art986
 premium_scroll_art988=painted_art814("recall_premium988")
 if premium_scroll_art988==null:premium_scroll_art988=recall_scroll_art988
 build_recall986()
 v71_shop_sig=""

func item_ids73()->Array:
 var ids=super.item_ids73()
 for row in NEW986:
  if v71_catalog.has(row[0]) and not row[0] in ids: ids.append(row[0])
 ids.sort_custom(func(a,b):return item_spec(a)[1]<item_spec(b)[1] if item_spec(a)[1]!=item_spec(b)[1] else a<b)
 return ids

func item_details(id:int)->String:
 for row in NEW986:
  if row[0]!=id: continue
  var a=item_spec(id)
  var lines:Array[String]=["%s  ·  %d G"%[a[0],a[1]],"능력치"]
  for k in ["ad","ap","maxhp","maxmp","armor","mr","as","crit","lifesteal","haste","armor_pen","magic_pen","speed"]:
   if not a[2].has(k): continue
   var v=float(a[2][k])
   lines.append("%s +%s"%[V71_STATS.get(k,k),"%.0f%%"%(v*100.) if k in ["as","crit","lifesteal"] else ("%.2f"%v if k=="speed" else "%.0f"%v)])
  lines.append("")
  lines.append("고유 사용 효과" if a[3] in ACTIVE986 else "고유 지속 효과")
  lines.append(row[7])
  return "\n".join(lines)
 return super.item_details(id)

func quote_item(u:Dictionary,id:int)->Dictionary:
 var q=super.quote_item(u,id)
 if id in PEN986:
  for held in inv(u):
   if held!=id and held in PEN986 and (id==281 or held==281): q.ok=false
 return q

func recalc(u:Dictionary,full:bool=false):
 super.recalc(u,full)
 if "rivet986" in u.get("v71_effects",[]):
  u.armor_pct83=maxf(u.get("armor_pct83",0.),minf(.33,.23+.004*maxf(0.,u.get("armor_pen",0.)-7.)))

func reduce_basics986(u):
 for i in 3:
  if u.hero==0:
   if i==0 and u.get("akane_q_until820",0.)>match_time: continue
   if i==2 and u.get("akane_e_reset_until812",0.)>match_time: continue
  var old=maxf(0.,u.cd[i])
  var reduction=minf(.65,old*.10)
  u.cd[i]=maxf(0.,old-reduction)
  if u.hero==0:
   if i==0 and u.has("akane_q_cd_end820"): u.akane_q_cd_end820=maxf(match_time,u.akane_q_cd_end820-reduction)
   if i==2 and u.has("akane_e_cd_until812"): u.akane_e_cd_until812=maxf(match_time,u.akane_e_cd_until812-reduction)

func new_item_hit986(id:int,src:int,raw:float,dtype:String):
 var v=units.get(id,{})
 if v.is_empty() or v.dead or snow_immune985(v):return
 var before=v.hp+v.shield
 item_damage821(id,src,raw,dtype)
 if not v.dead and v.hp+v.shield<before:hit_reveal981(v,units.get(src,{}))

func damage(id:int,src:int,raw:float,dtype:String):
 var v=units.get(id,{})
 var a=units.get(src,{})
 if v.is_empty() or a.is_empty() or v.dead or snow_immune985(v):
  super.damage(id,src,raw,dtype)
  return
 var before=v.hp+v.shield
 var basic=primary_basic986 and dtype=="physical" and not item_secondary821
 var crit=basic and item_crit822
 super.damage(id,src,raw,dtype)
 if before<=v.hp+v.shield or a.dead or a.kind!="hero" or a.team==v.team: return
 var ef=a.get("v71_effects",[])
 var df=v.get("v71_effects",[])
 if basic and v.kind in ["hero","melee","caster","siege"] and "clockblade986" in ef and ready76(a,"clockblade986",.30):
  reduce_basics986(a)
 if v.kind!="hero":return
 if basic and "chaincollar986" in df and not snow_immune985(a):
  a.coldchain986=match_time+1.5
 var mark=v.get("hornmark986",{})
 if mark.get("until",0.)>match_time and mark.get("team",-1)==a.team and mark.get("src",0)!=src:
  v.erase("hornmark986")
  if not v.dead and units.has(mark.src):
   new_item_hit986(id,int(mark.src),float(mark.raw),"magic")
   effect(v.pos,.9,Color("b4efd5"),.27)
 if v.dead:return
 if crit and "redcompass986" in ef and a.get("item76_redcompass986",0.)<=match_time:
  a.compass_ready986=match_time+4.
 if not basic and dtype in ["physical","magic"]:
  if "redcompass986" in ef and a.get("compass_ready986",0.)>match_time and ready76(a,"redcompass986",5.):
   a.erase("compass_ready986")
   new_item_hit986(id,src,30.+maxf(0.,a.ad-D.HEROES[a.hero].ad-(a.level-1)*3.8)*.25,"magic")
   effect(v.pos,.65,Color("fd526c"),.25)
  if v.dead:return
  if "earthfist986" in ef and a.get("item76_earthfist986",0.)<=match_time and a.get("earth_next986",0.)<=match_time:
   a.earth_next986=match_time+.4
   var n=int(a.get("earth_count986",0))+1 if a.get("earth_until986",0.)>match_time else 1
   a.earth_count986=n; a.earth_until986=match_time+5.
   if n>=3 and ready76(a,"earthfist986",8.):
    a.earth_count986=0
    heal(a,45.+(a.maxhp-a.hp)*.06)
    effect(a.pos,.8,Color("a7e891"),.35)
  if "hornmark986" in ef and v.get("hornmark986",{}).get("until",0.)<=match_time and ready76(a,"hornmark986_"+str(id),8.):
   v.hornmark986={"until":match_time+3.,"src":src,"team":a.team,"raw":35.+a.ap*.20}
   effect(v.pos,.65,Color("acefcb"),.24)
  if dtype=="magic" and "prism986" in ef:
   var key="prism986_"+str(src)
   var state=v.get(key,{})
   if a.get("item76_prism986_"+str(id),0.)<=match_time and float(state.get("next",0.))<=match_time:
    var n=int(state.get("count",0))+1 if state.get("until",0.)>match_time else 1
    v[key]={"count":n,"next":match_time+.65,"until":match_time+4.}
    if n>=3 and ready76(a,"prism986_"+str(id),7.):
     v.erase(key)
     new_item_hit986(id,src,45.+a.ap*.25,"magic")
     effect(v.pos,1.1,Color("b58dff"),.35)

func kill(v:Dictionary,src:int):
 var was=not v.dead
 super.kill(v,src)
 if not was or not v.dead or v.kind!="hero": return
 for a in units.values():
  if a.kind!="hero" or a.team==v.team or a.dead or not "meteor986" in a.get("v71_effects",[]): continue
  if a.id!=src and a.id not in v.get("assist975",[]): continue
  if ready76(a,"meteor986",10.):
   a.cd[3]*=.82

func item_active(u:Dictionary,i:int):
 if i<0 or i>=6 or u.dead or snow_immune985(u) or u.item_cd[i]>0 or inv(u)[i]<0 or u.get("stasis83_until",0.)>match_time: return
 var ef=item_spec(inv(u)[i])[3]
 if not ef in ACTIVE986:
  super.item_active(u,i)
  return
 if u.stun>0 or u.has("recall_end986"): return
 match ef:
  "ringcut986":
   var hit=false
   for v in units.values():
    if v.dead or v.team==u.team or snow_immune985(v) or v.kind not in ["hero","melee","caster","siege"] or v.pos.distance_to(u.pos)>2.9:continue
    var raw=45.+maxf(0.,u.ad-D.HEROES[u.hero].ad-(u.level-1)*3.8)*.65
    if v.hp<=v.maxhp*.4:raw*=1.25
    if v.kind!="hero":raw*=.65
    new_item_hit986(v.id,u.id,raw,"physical")
    hit=true
   u.item_cd[i]=12.
   effect(u.pos,2.9,Color("b686ff"),.32)
  "capacitor986":
   u.capacitor986=match_time+3.
   u.item_cd[i]=35.
   effect(u.pos,1.1,Color("ff825c"),.45)
  "jadeclock986":
   var target={}
   for v in units.values():
    if v.id==u.id or v.dead or v.kind!="hero" or v.team!=u.team or v.pos.distance_to(u.pos)>6.:continue
    if target.is_empty() or v.hp/v.maxhp<target.hp/target.maxhp:target=v
   if target.is_empty():return
   target.jadeguard986=match_time+4.
   u.item_cd[i]=40.
   effect(target.pos,1.2,Color("68efdb"),.45)
  "moonlamp986":
   u.item_cd[i]=35.
   for v in units.values():
    if not v.dead and not snow_immune985(v) and v.kind=="hero" and v.team!=u.team and v.pos.distance_to(u.pos)<=6.5:hit_reveal981(v,u,4.)
   effect(u.pos,6.5,Color("ffe8a3"),.5)
 u.shop_undo86=[]

func bot_item83(u:Dictionary,allies:Array,enemy:Dictionary):
 for i in 6:
  if inv(u)[i]<0 or u.item_cd[i]>0: continue
  var ef=item_spec(inv(u)[i])[3]
  var use=false
  if ef=="ringcut986":
   use=not enemy.is_empty() and enemy.pos.distance_to(u.pos)<2.7
  elif ef=="capacitor986":
   use=not enemy.is_empty() and u.hp/u.maxhp<.58 and enemy.pos.distance_to(u.pos)<5.
  elif ef=="jadeclock986":
   for a in allies:
    if a.id!=u.id and not a.dead and a.pos.distance_to(u.pos)<6. and a.hp/a.maxhp<.45 and not enemy.is_empty():use=true;break
  elif ef=="moonlamp986":
   var memory=u.get("seen978",{})
   if match_time-memory.get("time",-100.)<2. and u.pos.distance_to(memory.get("p",u.pos))<6.5:
    var last=units.get(memory.get("id",0),{})
    use=not last.is_empty() and not last.dead and not sees972(u,last)
  if use:
   item_active(u,i)
   return
 super.bot_item83(u,allies,enemy)

func recommended73(hero:int)->Array:
 var ids=super.recommended73(hero).duplicate()
 var extras=[280,281,282] if hero in [0,4,8] else ([283,284] if hero in [1,10] else ([285,286,287] if hero in [2,6,7] else ([288,289,291] if hero in [5,11] else [290,291])))
 for id in extras:
  if not id in ids: ids.append(id)
 return ids

func role_build951(u:Dictionary)->Array:
 var p=super.role_build951(u)
 var role=u.get("role951","")
 if role=="암살자" or u.hero in [4,8]:
  p[0]=280
  p[4]=281 if (u.id%2)==0 else 162
  p[5]=282
 elif u.hero in [1,10]:p[3]=283
 elif role=="탱커" or u.hero in [2,6]:
  if role=="전사": p[2]=287
  else: p[2]=285;p[5]=286
 elif role=="서포터" or u.hero in [5,11]:p[3]=288;p[5]=289
 elif u.hero in [3,9]:p[3]=290
 elif u.hero in [0,7]:p[2]=287
 return p

# Recall: server-authoritative action, not a teleport on the UI client.
func shop_allowed(u:Dictionary)->bool:
 if practice_mode87:return super.shop_allowed(u)
 return u.dead or (in_base(u) and (u.get("premium_shop988",false) or (not u.get("left_shop",false) and not u.get("recall_spent986",false) and int(u.get("deaths",0))==0)))

func scroll_key988(premium:bool)->String:
 return "premium_scroll988" if premium else "recall_scroll988"

func scroll_count988(u:Dictionary,premium:bool=false)->int:
 return int(u.get(scroll_key988(premium),0))

func can_buy_recall988(u:Dictionary,premium:bool=false)->bool:
 return u.kind=="hero" and not ended and not practice_mode87 and shop_allowed(u) and u.gold>=(PREMIUM_PRICE988 if premium else RECALL_PRICE988) and scroll_count988(u,premium)<(PREMIUM_MAX988 if premium else RECALL_MAX988)

func buy_recall988(u:Dictionary,premium:bool=false)->bool:
 if not can_buy_recall988(u,premium):return false
 var key=scroll_key988(premium)
 var before=scroll_count988(u,premium)
 var gold=float(u.gold)
 if not shop_undo_valid86(u):u.shop_undo86=[]
 u.gold-=PREMIUM_PRICE988 if premium else RECALL_PRICE988
 u[key]=before+1
 if u.owner!=0:
  u.undo_mana977=[u.get("mana_stack977",0),u.get("mana_next977",-1.),u.get("mana_hit_until977",-1.)]
  shop_undo_record86(u,inv(u).duplicate(),u.item_cd.duplicate(),gold)
  u.shop_undo86[-1].recall_before988=before
  u.shop_undo86[-1].recall_after988=before+1
  u.shop_undo86[-1].recall_key988=key
 if u.id==local_id:
  v71_shop_sig=""
  sound("buy")
 return true

func shop_undo_valid86(u:Dictionary)->bool:
 if not super.shop_undo_valid86(u):return false
 var last=u.shop_undo86[-1]
 return not last.has("recall_after988") or int(u.get(last.get("recall_key988","recall_scroll988"),0))==int(last.recall_after988)

func shop_undo86(u:Dictionary):
 if not shop_undo_valid86(u):return
 var last=u.shop_undo86[-1]
 super.shop_undo86(u)
 if last.has("recall_before988"):u[last.get("recall_key988","recall_scroll988")]=int(last.recall_before988)

func bot_shop(u:Dictionary):
 # A premium scroll is a planned investment, never a substitute for all equipment.
 if u.owner==0:
  if scroll_count988(u)==0 and can_buy_recall988(u):buy_recall988(u)
  if u.dead and match_time>150. and u.gold>=1400. and scroll_count988(u,true)==0 and can_buy_recall988(u,true):buy_recall988(u,true)
 super.bot_shop(u)

func quick_shop935(body,u,catalog):
 super.quick_shop935(body,u,catalog)
 var rail=body.get_node_or_null("QuickShop935")
 if rail==null:return
 var panel=PanelContainer.new();rail.add_child(panel)
 panel.add_theme_stylebox_override("panel",hud_style(Color("0d1c2a"),Color("536e9f"),5))
 var column=VBoxContainer.new();panel.add_child(column);column.add_theme_constant_override("separation",2)
 var title=hud_label(column,"귀환서",13,Color("a5d7ff"));title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 recall_shop_button988=button(column,"",func():send_action("recall_purchase988",0))
 premium_shop_button988=button(column,"",func():send_action("recall_purchase988",1))
 for b in [recall_shop_button988,premium_shop_button988]:
  b.icon=recall_scroll_art988 if b==recall_shop_button988 else premium_scroll_art988
  b.expand_icon=true
  b.add_theme_constant_override("icon_max_width",29)
  b.add_theme_font_size_override("font_size",10)
  b.custom_minimum_size=Vector2(108,37)
 recall_shop_button988.tooltip_text="일반 귀환서 · 150 G\n귀환 완료 시 1장 소모. 체력/마나 회복만 가능. 최대 3장."
 premium_shop_button988.tooltip_text="상급 귀환서 · 500 G\n귀환 완료 시 1장 소모. 체력/마나 회복 및 장비 구매 가능. 기지 이탈 시 권한 종료. 최대 2장."
 update_recall_shop988(u)

func update_recall_shop988(u:Dictionary):
 if is_instance_valid(recall_shop_button988):
  recall_shop_button988.text="일반 %d G\n%d/%d장"%[RECALL_PRICE988,scroll_count988(u),RECALL_MAX988]
  recall_shop_button988.disabled=not can_buy_recall988(u)
 if is_instance_valid(premium_shop_button988):
  premium_shop_button988.text="상급 %d G\n%d/%d장"%[PREMIUM_PRICE988,scroll_count988(u,true),PREMIUM_MAX988]
  premium_shop_button988.disabled=not can_buy_recall988(u,true)

func refresh_shop():
 super.refresh_shop()
 if units.has(local_id):update_recall_shop988(units[local_id])

func begin_match(c:Dictionary):
 super.begin_match(c)
 for u in units.values():
  if u.kind=="hero":
   u.recall_scroll988=scroll_count988(u)
   u.premium_scroll988=scroll_count988(u,true)
   u.recall_next986=0.
   u.recall_heal986=false
   u.recall_spent986=false
   u.premium_shop988=false

func respawn(u:Dictionary):
 super.respawn(u)
 u.left_shop=true
 u.erase("recall_end986")
 u.erase("recall_type988")
 u.recall_heal986=false
 u.premium_shop988=false
 u.recall_seek988=0.

func can_recall986(u:Dictionary,premium:bool=false)->bool:
 return not practice_mode87 and scroll_count988(u,premium)>0 and not u.dead and not in_base(u) and match_time>=u.get("recall_next986",0.) and match_time>=5. and u.stun<=0. and u.get("root961",0.)<=match_time and not u.has("snow_flight935") and not u.has("akane_dash831") and not u.has("action912") and not u.has("combo923") and not u.has("cast75") and u.get("portal_until",0.)<=match_time and u.get("stasis83_until",0.)<=match_time

func start_recall986(u:Dictionary,premium:bool=false):
 if u.has("recall_end986"):recall_interrupt986(u);return
 if not can_recall986(u,premium):return
 u.recall_end986=match_time+RECALL_TIME986
 u.recall_type988=premium
 u.recall_origin986=u.pos
 u.dest=u.pos;u.target=0;u.attack_move=false;u.moving=false
 u.portal70=false;u.portal_until=0.;u.portal_requested=false
 cancel_attack(u);pending_casts.erase(u.id)
 u.shop_undo86=[]

func recall_threat988(u:Dictionary)->Array:
 var threats=[]
 for v in neighbors78(u.pos,15.):
  if v.dead or v.team==u.team or not sees972(u,v):continue
  if v.kind=="hero" or (v.kind in MINIONS72 and v.pos.distance_to(u.pos)<6.):threats.append(v)
 return threats

func recall_safe988(u:Dictionary)->bool:
 return recall_threat988(u).is_empty() and enemy_tower_zone984(u,u.pos).is_empty() and bot_threat829(u,.8).is_empty()

func recall_tick986(u:Dictionary,dt:float)->bool:
 if practice_mode87:return false
 if u.get("premium_shop988",false) and not in_base(u):
  u.premium_shop988=false
  u.shop_undo86=[]
 if u.get("recall_heal986",false):
  if not in_base(u):u.recall_heal986=false
  else:
   heal(u,u.maxhp*.12*dt)
   u.mp=minf(u.maxmp,u.mp+u.maxmp*.20*dt)
   if u.hp>=u.maxhp-.1 and u.mp>=u.maxmp-.1:u.recall_heal986=false
 if not u.has("recall_end986"):return false
 if u.owner==0 and not recall_safe988(u):
  recall_interrupt986(u)
  u.recall_seek988=match_time+9.
  u.bot83_state="귀환 취소 · 안전지대 탐색"
  return false
 if u.stun>0. or u.get("root961",0.)>match_time or u.pos.distance_to(u.get("recall_origin986",u.pos))>.15:
  recall_interrupt986(u);return false
 u.target=0;u.dest=u.pos;u.moving=false
 if match_time>=u.recall_end986:
  var premium=bool(u.get("recall_type988",false))
  u.erase("recall_end986");u.erase("recall_type988")
  if scroll_count988(u,premium)<=0:return false
  u[scroll_key988(premium)]=scroll_count988(u,premium)-1
  u.recall_next986=match_time+RECALL_CD986
  u.recall_spent986=true;u.left_shop=true
  u.premium_shop988=premium
  var p=base932(u.team)+Vector3(0,0,(float(u.id%5)-2.)*.70)
  move_index80(u,p);u.dest=p;u.blink935=u.get("blink935",0)+1
  u.recall_heal986=true
  u.recall_seek988=0.
  u.portal70=false;u.portal_until=0.
  u.erase("recovering983");u.erase("recovery_goal983")
  effect(p,1.6,Color("e8bcff") if premium else Color("81d3ff"),.8)
 return true

func hero_ai(u:Dictionary):
 if u.has("recall_end986"):return
 if u.get("recall_heal986",false) and in_base(u) and (u.hp/u.maxhp<.94 or u.mp/maxf(1.,u.maxmp)<.9):
  if u.get("premium_shop988",false):bot_shop(u)
  return
 # Buy-and-return decisions use the gold advantage and safety of the actual cast site.
 var needy=u.hp/u.maxhp<.30 or (u.hero!=0 and u.mp/maxf(1.,u.maxmp)<.13 and u.hp/u.maxhp<.75)
 var premium=scroll_count988(u,true)>0 and (u.gold>=700. or scroll_count988(u)==0)
 var wants=needy or (premium and u.gold>=1600.)
 if wants and can_recall986(u,premium) and recall_safe988(u):
  start_recall986(u,premium)
  u.bot83_state="상급 귀환" if premium else "귀환"
  return
 # After cancelling a channel, relocate rather than immediately recasting at
 # the same exposed position. If already engaged, let the emergency decision
 # fight or escape; do not force a blind retreat.
 if wants and u.get("recall_seek988",0.)>match_time and scroll_count988(u)+scroll_count988(u,true)>0:
  var threats=recall_threat988(u)
  var urgent=false
  for v in threats:
   if v.kind=="hero" and v.pos.distance_to(u.pos)<attack_distance(v,u)+2.:urgent=true;break
  if not urgent and not threats.is_empty():
   var side=1. if u.team==0 else -1.
   var shelter=recovery_shelter983(u,threats,side)
   var goal=shelter.get("p",recovery_escape983(u,threats,side))
   if u.pos.distance_to(goal)>1.:
    recovery_move983(u,goal,"귀환 안전지대 이동")
    return
 super.hero_ai(u)

func apply_action(u:Dictionary,kind:String,value):
 if kind=="recall_purchase988":
  if value is int and value in [0,1]:buy_recall988(u,value==1)
  return
 if kind=="recall986":
  if value is int and value in [0,1]:start_recall986(u,value==1)
  return
 if kind in ["move","attackmove","stop","cast","item","map_move75","portal"]:
  recall_interrupt986(u)
 super.apply_action(u,kind,value)

func build_recall986():
 var row=skill_buttons[5].get_parent().get_parent()
 var col=VBoxContainer.new();row.add_child(col);col.add_theme_constant_override("separation",0)
 var inset=Control.new();inset.custom_minimum_size.y=5;col.add_child(inset)
 var icons=HBoxContainer.new();col.add_child(icons);icons.add_theme_constant_override("separation",2)
 recall_button986=button(icons,"",func():if playing and not ended:send_action("recall986",0))
 recall_count988=hud_label(icons,"×0",11,Color("e5d4aa"));recall_count988.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 recall_count988.custom_minimum_size.x=15
 var shell=icon_shell(recall_button986,36)
 recall_shade986=shell[0];recall_number986=shell[1];recall_key986=shell[2]
 recall_number986.add_theme_font_size_override("font_size",14)
 recall_button986.icon=recall_scroll_art988
 premium_button988=button(icons,"",func():if playing and not ended:send_action("recall986",1))
 premium_count988=hud_label(icons,"×0",11,Color("e5d4aa"));premium_count988.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 premium_count988.custom_minimum_size.x=15
 var premium_shell=icon_shell(premium_button988,36)
 premium_shade988=premium_shell[0];premium_number988=premium_shell[1];premium_key988=premium_shell[2]
 premium_number988.add_theme_font_size_override("font_size",14)
 premium_button988.icon=premium_scroll_art988
 recall_note986=hud_label(col,"귀환   ·   상급",9,Color("baddff"));recall_note986.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 recall_bar986=ProgressBar.new();recall_bar986.custom_minimum_size=Vector2(36,3);recall_bar986.show_percentage=false;recall_bar986.max_value=RECALL_TIME986;col.add_child(recall_bar986)
 recall_bar986.add_theme_stylebox_override("fill",hud_style(Color("62d7ff"),Color("a2eaff"),0))
 recall_bar986.add_theme_stylebox_override("background",hud_style(Color("172334"),Color("415b71"),0))
 recall_bar986.hide()

func update_hud():
 super.update_hud()
 if not is_instance_valid(recall_button986) or not units.has(local_id):return
 var u=units[local_id]
 var channel=maxf(0.,float(u.get("recall_end986",0.))-match_time)
 var cd=maxf(0.,float(u.get("recall_next986",0.))-match_time)
 var active_premium=bool(u.get("recall_type988",false))
 for premium in [false,true]:
  var count=scroll_count988(u,premium)
  var b=premium_button988 if premium else recall_button986
  var badge=premium_count988 if premium else recall_count988
  var shade=premium_shade988 if premium else recall_shade986
  var number=premium_number988 if premium else recall_number986
  badge.text="×%d"%count;badge.modulate=Color("e5d4aa") if count>0 else Color("8292a4")
  b.disabled=not u.has("recall_end986") and not can_recall986(u,premium)
  shade.visible=cd>0. or channel>0.
  number.text="%.1f"%channel if channel>0. and premium==active_premium else (str(ceili(cd)) if cd>0. else "")
  b.tooltip_text=("상급 귀환서 · Shift+" if premium else "귀환서 · ")+key_name(18)+"\n보유 %d장 · %d G"%[count,PREMIUM_PRICE988 if premium else RECALL_PRICE988]+"\n6초 시전 완료 시 1장 소모 · 60초 공유\n"+("기지 회복 및 장비 구매 가능. 기지 이탈 시 종료." if premium else "기지 회복만 가능. 장비 구매 불가.")
 recall_key986.text=key_name(18)
 premium_key988.text="⇧"+key_name(18)
 recall_bar986.visible=channel>0.;recall_bar986.value=RECALL_TIME986-channel
 recall_note986.text="장비 구매 가능" if u.get("premium_shop988",false) and in_base(u) else ("회복 중" if u.get("recall_heal986",false) and in_base(u) else "귀환   ·   상급")
 if channel>0.:top_info.text=("상급 귀환 중 · " if active_premium else "귀환 중 · ")+"%.1f초"%channel

func _process(dt):
 super._process(dt)
 if not playing:return
 for id in models:
  if not units.has(id):continue
  var v=units[id]
  if v.kind!="hero":continue
  var m=models[id]
  var on=v.has("recall_end986") and not v.dead
  if on and not m.has("recall_ring986"):
   m.recall_ring986=V.ring(m.node,Vector3(0,.055,0),.98,Color("edc3ff") if v.get("recall_type988",false) else Color("57cffd"),.065)
  if m.has("recall_ring986"):
   if on:m.recall_ring986.rotation.y=match_time*2.2
   else:
    m.recall_ring986.queue_free();m.erase("recall_ring986")
