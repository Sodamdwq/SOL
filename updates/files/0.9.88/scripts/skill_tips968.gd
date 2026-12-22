extends CanvasLayer
const D=preload("res://scripts/data.gd")
const SHORT=[
 ["끝베기와 패링, 돌진 적중으로 각 기술을 강화합니다.","전방을 베고 적중하면 다시 벱니다. 끝부분은 추가 피해를 줍니다.","전방 공격을 막고 첫 투사체를 반사합니다.","벽을 넘을 수 있는 돌진으로 출혈을 입히고 첫 챔피언을 기절시킵니다.","각성해 기본 스킬의 강화 조건을 완화합니다."],
 ["6발을 다 쓰거나 4초간 사격을 쉬면 재장전합니다.","탄약 1발로 첫 적에게 물리 스킬 피해를 줍니다. 치명타와 평타 적중 효과는 적용되지 않습니다.","남은 탄약을 빠르게 연사합니다.","구른 뒤 재장전하고 패닝을 초기화합니다.","전방의 적 챔피언에게 6발을 나눠 쏩니다."],
 ["Q나 E를 맞히면 적 챔피언을 향한 다음 기본 공격이 강화되고 체력을 회복합니다.","검을 휘두른 뒤 찌릅니다. 두 번 맞히면 기절시킵니다.","자신과 아군을 보호하고 보호막이 끝나면 충격파를 내어 1.25초간 둔화합니다.","돌진하며 방어 능력을 높이고 첫 챔피언을 0.85초간 공중에 띄웁니다.","군기를 내려쳐 적을 둔화하고 아군을 가속·회복합니다."],
 ["6초 안에 원소를 두 번 맞히면 조합에 따라 반응합니다.","화염구로 첫 적에게 화상과 불 표식을 남깁니다.","물방울이 터져 주변 적에게 피해와 물 표식을 남깁니다.","얼음길이 적을 늦추고 앨리스를 가속합니다. 첫 접촉 시 얼음 표식을 남깁니다.","6초 안에 강화 Q·W·E 중 하나를 무료로 사용합니다.","불기둥이 솟아 범위 피해와 불 표식을 남깁니다.","관통하는 파도가 적을 밀어내고 물 표식을 남깁니다.","얼음 결정이 차례로 솟아 적을 속박하고 얼음 표식을 남깁니다."]
]
const PAIRS=[
 ["불 + 불    연소","반경 3.25에 40~160 + 주문력 35% 피해. 처치 시에도 폭발합니다."],
 ["물 + 물    침식","1초간 25% 둔화, 4초간 방어력·마법 저항력 15% 감소. 시전당 한 번 앨리스의 최대 마나 5% 회복."],
 ["얼음 + 얼음    동상","3초간 이동 속도 40%, 공격 속도 30% 감소."],
 ["불 + 물    증발","60~200 + 주문력 55% 피해. 반경 1.8에 1.5초간 수증기 발생. 안에 있는 적 챔피언의 시야를 2.5로 제한합니다."],
 ["불 + 얼음    융해","대상 현재 체력의 6% 피해. 주문력 100당 1.5%p 추가. 미니언은 최대 150."],
 ["물 + 얼음    빙결","1.2초 기절. 대상별 8초 대기. 강화 E의 속박을 대체합니다."]
]
static func brief(h,i):
 if h<SHORT.size(): return SHORT[h][i+1]
 if i<0: return D.PASSIVES[h].split(". ")[0]
 return D.HEROES[h].desc[i].split(". ")[0]

var g
var box=PanelContainer.new()
var rows=VBoxContainer.new()
var details=["","","",""]
var last=[]
func setup(game):
 g=game
 layer=120
 add_child(box)
 box.add_child(rows)
 for c in [box,rows]: c.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var style=StyleBoxFlat.new()
 style.bg_color=Color("091421fc")
 style.border_color=Color("ad905b")
 style.set_border_width_all(1)
 style.set_corner_radius_all(6)
 style.set_content_margin_all(13)
 box.add_theme_stylebox_override("panel",style)
 rows.add_theme_constant_override("separation",6)
 box.hide()

func capture():
 for i in 4:
  var b=g.skill_buttons[i]
  if b.tooltip_text!="": details[i]=b.tooltip_text
  b.tooltip_text=""
 g.passive917.tooltip_text=""
 g.hud_passive.tooltip_text=""

func line968(s,color="e0e9f5",size=15):
 var label=Label.new()
 label.mouse_filter=Control.MOUSE_FILTER_IGNORE
 label.add_theme_font_override("font",g.korean_font)
 label.add_theme_font_size_override("font_size",size)
 label.add_theme_color_override("font_color",Color(color))
 label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 label.custom_minimum_size.x=rows.custom_minimum_size.x
 label.size.x=label.custom_minimum_size.x
 label.text=s
 rows.add_child(label)

func render(h,i,u,full,slot):
 for ch in rows.get_children():
  rows.remove_child(ch)
  ch.queue_free()
 rows.custom_minimum_size.x=500 if full else 340
 var d=D.HEROES[h]
 var title="기본 지속 효과" if i<0 else d.skills[i]
 if h==3: title="원소 반응" if i<0 else g.SPELL961[slot]
 var key="P" if i<0 else ["Q","W","E","R"][i]
 if slot>=4: key="강화 "+key
 line968(key+"    "+title,"ffda8e",18)
 if not full:
  line968(brief(h,slot))
  if h==3 and slot in [0,1,2]:
   line968("강화 "+g.SPELL961[slot+4]+"  ·  "+["지정 범위 폭발","관통 및 밀어내기","광역 속박"][slot],"ffda8e",14)
  line968("Shift 길게 누르기    ·    자세히 보기","95b8d7",13)
 elif h==3:
  alice(i,u,slot)
 elif i<0:
  line968(D.PASSIVES[h])
 elif not u.is_empty() and details[i]!="":
  line968(details[i])
 else:
  line968(d.desc[i])
  line968(g.COEFF[h][i],"a0d9fa")
  line968("재사용 %.1f초 · 자원 %d · 사거리 %.1f"%[d.cd[i],d.cost[i],g.RANGES[h][i]])
 box.reset_size()
 box.show()

func alice_form973(i,u,k,rank):
 var lv=maxi(1,rank)
 line968(g.TEXT961[k])
 var hit="마법 피해 %d + 주문력 %d%% · 사거리 %.1f"%[g.POWER961[k]+g.GROW961[k]*(lv-1),roundi(g.RATIO961[k]*100.),g.REACH961[k]]
 if k==0: hit+="\n2초간 화상 피해 총 %d + 주문력 10%%"%(5+lv*5)
 line968(hit,"a0d9fa")
 var stats="시전 %.2f초 · "%g.WIND962[k]
 if k>=4:
  stats+="마나 0 · 일반 스킬 대기시간 유지"
 else:
  var cd=D.HEROES[3].cd[i] if u.is_empty() else g.cd961(u,i)
  var mp=D.HEROES[3].cost[i]+5*(lv-1)
  stats+="마나 %d · 재사용 %.1f초"%[mp,cd]
 line968(stats,"aac6db",14)

func alice(i,u,k):
 if i==3:
  var rank=1 if u.is_empty() else g.skill_rank(u,3)
  var cd=D.HEROES[3].cd[3] if u.is_empty() else g.cd961(u,3)
  line968(g.TEXT961[3])
  line968("%d레벨 · 시전 %.2f초 · 마나 0 · 재사용 %.1f초"%[rank,g.WIND962[3],cd],"a0d9fa",14)
  for j in 3:
   line968("강화 "+["Q","W","E"][j]+"    "+g.SPELL961[j+4],"ffda8e",15)
   line968(g.TEXT961[j+4],"e0e9f5",14)
  line968("R은 1·6·11·16레벨에 자동 성장합니다. 강화 피해는 해당 일반 스킬 레벨에 비례하며 미습득 시 1레벨로 적용됩니다.","98b5cc",13)
  return
 if i>=0:
  var rank=1 if u.is_empty() else g.skill_rank(u,i)
  var key=["Q","W","E"][i]
  line968(("미습득 (1레벨 기준)" if rank==0 else "%d레벨"%rank)+" · "+["불","물","얼음"][i]+" 표식","aac6db",14)
  alice_form973(i,u,k,rank)
  var other=i if k>=4 else i+4
  line968(("일반 " if k>=4 else "R 강화 ")+key+"    "+g.SPELL961[other],"ffda8e",16)
  alice_form973(i,u,other,rank)
  return
 line968("6초 안에 원소를 두 번 맞히면 순서와 관계없이 표식이 소모되고 반응이 발생합니다.")
 for pair in PAIRS:
  line968(pair[0]+"   "+pair[1],"d3e5f5",14)
 line968("반응 피해는 마법 관통력 적용 · 치명타 불가. 연소와 증발은 챔피언 레벨에 따라 증가합니다. 구조물에는 표식이 남지 않으며 화상 피해나 같은 장판에 다시 닿는 것으로는 표식이 추가되지 않습니다.","98b5cc",13)

func tick():
 var b=get_viewport().gui_get_hovered_control()
 var i=-2
 while b!=null:
  if g.playing and g.hud.visible:
   if b==g.passive917 or b==g.hud_passive: i=-1
   elif b in g.skill_buttons: i=g.skill_buttons.find(b)
  elif not g.playing:
   if b==g.draft_role: i=-1
   elif b in g.draft_skill_boxes: i=g.draft_skill_boxes.find(b)
   elif b in g.draft_skill_lines: i=g.draft_skill_lines.find(b)
  if i!=-2: break
  b=b.get_parent_control()
 if i< -1 or i>3 or not b.is_visible_in_tree() or (g.playing and not g.units.has(g.local_id)):
  if box.visible:
   box.hide()
   last=[]
  return
 var u=g.units[g.local_id] if g.playing else {}
 var h=u.hero if g.playing else g.hero_select.selected
 var slot=i
 if g.playing and h==3 and i>=0 and i<3 and u.get("burst961",0.)>g.match_time: slot+=4
 var full=Input.is_key_pressed(KEY_SHIFT) or Input.is_physical_key_pressed(KEY_SHIFT)
 var state=[b,h,slot,full,details[i] if g.playing and i>=0 else ""]
 if last!=state:
  last=state
  render(h,i,u,full,slot)
 var view=get_viewport().get_visible_rect().size
 var r=b.get_global_rect()
 box.scale=Vector2.ONE*minf(1.,minf((view.x-16.)/box.size.x,(view.y-16.)/box.size.y))
 var extent=box.size*box.scale
 var p=Vector2(r.get_center().x-extent.x*.5,r.position.y-extent.y-10.)
 if not g.playing or p.y<8:
  p.x=r.position.x-extent.x-12 if r.get_center().x>view.x*.5 else r.end.x+12
  p.y=r.get_center().y-extent.y*.5
 box.position=p.clamp(Vector2(8,8),view-extent-Vector2(8,8)).round()
