extends RefCounted

# Each path is ordered from the full opening to its lower-budget alternatives.
static func boots(g,u):
 match u.hero:
  1,10: return [154,"공격 속도 강화"]
  3,9: return [153,"마법 관통 강화"]
  5,11: return [160,"스킬 가속 강화"]
  0,4,8: return [185,"물리 관통 강화"]
 var magic=0
 var enemies=0
 for v in g.units.values():
  if v.kind!="hero" or v.team==u.team or v.get("practice_dummy87",false): continue
  enemies+=1
  if v.hero in [3,5,9,11] or v.ap>=100: magic+=1
 if magic>0 and magic*2>=enemies: return [156,"마법 피해 대비"]
 return [155,"물리 피해 대비"]

static func paths(hero,boot):
 var fast=["장화 선구매",[boot,221],[boot,220],[109,108,220],[109,220]]
 match hero:
  1,10:
   return [["공격력 · 흡혈",[120,100,221],[120,100,220],[120,220],[100,112,220],[100,220]],["기동 · 연사",[119,109],[129,109,221],[109,105,220],[109,220]],["공속 장화",[boot,105,220],[boot,221],[boot,220],[105,105,220],[105,220]]]
  3,9:
   return [["마나 성장",[268,101,109,220],[268,101,220],[268,109,220],[268,220]],["기동 · 가속",[123,109,221],[123,109,220],[101,109,220],[109,220]],["마법 관통",[boot,108,220],[boot,221],[boot,220],[101,113,220],[113,220]]]
  5,11:
   return [["마나 성장 · 지원",[268,125,220],[268,102,220],[268,109,220],[268,220]],["기동 · 체력",[117,109,220],[125,109,220],[102,109,220],[109,220]],["가속 장화",[boot,108,220],[boot,221],[boot,220],[101,108,220],[108,220]]]
  2,6:
   var resist=104 if boot==156 else 103
   return [["전열 유지",[125,102,221],[125,102,220],[125,220],[102,220]],["기동 · 방어",[109,102,resist,221],[109,102,resist],[109,resist,220],[109,220]],fast]
  7:
   return [["공격력 · 체력",[120,102,220],[100,102,221],[100,220]],["기동 · 가속",[122,109],[125,109,221],[109,102,220],[109,220]],fast]
  _:
   return [["방어구 관통",[121,100,220],[121,221],[121,220],[100,114,220],[100,220]],["기동 · 공격력",[122,109],[121,109,220],[109,100,220],[109,220]],fast]

static func offers(g,u):
 if u.dead or u.deaths>0 or u.get("left_shop",false) or g.inv(u).count(-1)!=6 or not g.shop_allowed(u): return []
 var result=[]
 var seen=[]
 for path in paths(u.hero,boots(g,u)[0]):
  for j in range(1,path.size()):
   var ids=path[j]
   if ids in seen: continue
   var total=0
   var valid=true
   var trial={"inventory":[-1,-1,-1,-1,-1,-1],"hero":u.hero}
   for i in ids.size():
    var q=g.quote_item(trial,ids[i])
    total+=q.price
    if not q.ok or not q.used.is_empty() or total>u.gold:
     valid=false
     break
    trial.inventory[i]=ids[i]
   if valid:
    var title=path[0]
    if j>1:
     title="장화 · 보급" if 109 in ids else ("기본 장비" if g.item_spec(ids[0])[5]!=4 else "장화 선구매")
    result.append({"title":title,"ids":ids,"price":total})
    seen.append(ids)
    break
 return result

static func buy(g,u,ids):
 # Only accept an exact, currently affordable offer. No client-supplied prices.
 if not ids is Array or ids.size()<2 or ids.size()>4: return
 for id in ids:
  if not id is int: return
 for offer in offers(g,u):
  if offer.ids!=ids: continue
  var bag=g.inv(u).duplicate()
  for i in ids.size():
   bag[i]=ids[i]
   u.item_cd[i]=0.
  u.inventory=bag
  u.gold-=offer.price
  g.recalc(u)
  if u.id==g.local_id: g.sound("buy")
  return

static func draw(g,parent,u,offers_list):
 var heading=g.hud_label(parent,"시작 세트   ·   "+g.D.HEROES[u.hero].name+" 추천",14,Color("eccd8b"))
 heading.name="StarterTitle938"
 var row=HBoxContainer.new()
 parent.add_child(row)
 row.name="StarterSets938"
 row.add_theme_constant_override("separation",5)
 for offer in offers_list:
  var panel=PanelContainer.new()
  row.add_child(panel)
  panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  panel.add_theme_stylebox_override("panel",g.hud_style(Color("13293b"),Color("507285"),5))
  var col=VBoxContainer.new()
  panel.add_child(col)
  col.add_theme_constant_override("separation",4)
  var title=g.hud_label(col,offer.title,13,Color("fbebca"))
  title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  var icons=HBoxContainer.new()
  col.add_child(icons)
  icons.alignment=BoxContainer.ALIGNMENT_CENTER
  icons.add_theme_constant_override("separation",3)
  for id in offer.ids:
   var icon=g.button(icons,"",g.select_item71.bind(id))
   var sz=33 if offer.ids.size()==4 else 41
   icon.custom_minimum_size=Vector2(sz,sz)
   icon.expand_icon=true
   icon.icon=g.item_art(id)
   icon.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
   for state in ["normal","hover","pressed"]:
    icon.add_theme_stylebox_override(state,g.hud_style(Color("091624"),Color("efc777") if id==g.v71_selected or state!="normal" else Color("476071"),1))
   g.watch932(icon,id)
  var buy_button=g.button(col,"세트 구매  %d G"%offer.price,g.order938.bind(offer.ids))
  buy_button.name="BuySet938"
  g.compact_control86(buy_button,29,13)
  buy_button.add_theme_color_override("font_color",Color("ffdf94"))
  var rest=g.hud_label(col,"구매 후 %d G"%(int(u.gold)-offer.price),11,Color("afc7d5"))
  rest.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
