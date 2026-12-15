extends "res://scripts/audio_siege_v81.gd"

# SOL balance pass. Original names and existing art IDs stay stable.
# [id, price, stats, effect, recipe, category]
const BALANCE83=[
 [100,350,{"ad":10},"",[],0],
 [101,400,{"ap":20},"",[],1],
 [102,400,{"maxhp":150},"",[],2],
 [103,300,{"armor":15},"",[],2],
 [104,400,{"mr":20},"",[],2],
 [105,250,{"as":.10},"",[],3],
 [106,350,{"maxmp":250},"",[],5],
 [107,600,{"crit":.15},"",[],3],
 [108,250,{"haste":5},"",[],5],
 [109,300,{"speed":.30},"",[],4],
 [110,875,{"ad":25},"",[100],0],
 [111,850,{"ap":42},"",[101],1],
 [120,900,{"ad":15,"lifesteal":.07},"",[100],0],
 [121,1000,{"ad":20,"armor_pen":8},"",[100,100],0],
 [122,1100,{"ad":20,"haste":10},"",[100,100,108],0],
 [123,900,{"ap":25,"haste":10},"",[101,108],1],
 [124,1200,{"ap":35,"maxmp":280,"haste":10},"",[101,106,108],1],
 [125,800,{"maxhp":200,"haste":10},"",[102,108],2],
 [126,800,{"armor":35},"",[103,103],2],
 [127,900,{"mr":42},"",[104,104],2],
 [128,1200,{"as":.18,"crit":.20,"speed":.08},"",[105,107],3],
 [129,750,{"as":.24},"",[105,105],3],
 [130,800,{"ap":25},"wound",[101],1],
 [131,800,{"ad":15},"wound",[100],0],
 [140,3400,{"ad":58,"crit":.25},"crit_amp",[110,172],0],
 [141,3200,{"ad":36,"as":.25,"lifesteal":.10},"onhit_hp",[120,129,110],3],
 [142,3250,{"ad":62,"lifesteal":.15},"ward76",[120,110,110],0],
 [143,2800,{"as":.34,"mr":40},"magic_hit",[129,127],3],
 [144,2900,{"ap":66,"maxmp":380,"haste":15},"luden",[124,111],1],
 [145,3500,{"ap":95},"ap_amp",[111,111],1],
 [146,3200,{"ap":72,"armor":42},"stasis",[111,126],1],
 [147,2600,{"maxhp":180,"armor":62},"reflect",[126,102],2],
 [148,3250,{"maxhp":800},"regen",[102,102,125],2],
 [149,2800,{"maxhp":360,"mr":48,"haste":10},"heal_amp",[127,125],2],
 [150,2300,{"maxhp":220,"haste":18},"teamheal76",[125,108],5],
 [151,3050,{"ad":36,"crit":.25,"armor_pen":10},"wound",[172,121,131],0],
 [152,2650,{"ap":56,"maxhp":280,"haste":12},"wound",[130,125],1],
 [153,1100,{"speed":.55,"magic_pen":12},"",[109,101],4],
 [154,1100,{"speed":.54,"as":.25},"",[109,105],4],
 [155,1200,{"speed":.49,"armor":25},"plate83",[109,103],4],
 [156,1250,{"speed":.50,"mr":25},"tenacity83",[109,104],4],
 [157,3000,{"ap":63,"magic_pen":5},"voidpen83",[111,130],1],
 [160,1100,{"speed":.56,"haste":12},"",[109,108],4],
 [161,1050,{"speed":.72},"",[109],4],
 [162,2800,{"ad":42,"armor_pen":13,"haste":15},"piercer76",[121,122],0],
 [163,2900,{"ad":32,"as":.30,"crit":.25},"salvo83",[128,129,100],3],
 [164,2750,{"as":.42,"speed":.16},"rapid83",[129,129],3],
 [165,2850,{"ap":75,"magic_pen":12},"hexfinish83",[130,123],1],
 [166,3000,{"maxhp":330,"armor":37,"mr":37},"fortress83",[126,127,102],2],
 [167,3200,{"ad":35,"maxhp":490},"cleave83",[125,110,102],0],
 [168,2600,{"ap":33,"maxmp":520,"haste":20},"manawell76",[124,106],5],
 [169,2300,{"maxhp":200,"armor":24,"mr":24,"haste":10},"groupward83",[125,103,104],5],
 [170,2300,{"ap":32,"maxmp":260,"mr":18},"blessing76",[124,104],5],
 [171,2400,{"ap":38,"speed":.24,"haste":17},"teamrush83",[123,108],5],
 [172,1300,{"ad":20,"crit":.20},"",[100,107],0],
 [173,3000,{"ad":40,"crit":.25,"haste":12},"spellblade76",[172,122],0],
 [174,3300,{"ad":66,"crit":.25},"opening83",[172,110,110],0],
 [175,2800,{"as":.28,"crit":.25,"speed":.18},"fleet83",[128,129],3],
 [176,3100,{"ad":35,"crit":.25,"armor_pen":5},"giant83",[172,121],0],
 [177,2900,{"ad":48,"armor_pen":17},"shieldbreak76",[178,121],0],
 [178,1150,{"ad":22,"armor_pen":9},"",[100,100],0],
 [179,3050,{"ad":44,"armor_pen":12,"lifesteal":.10},"siphon83",[178,120],0],
 [180,2950,{"ad":45,"armor_pen":15,"haste":10},"wound",[178,131,108],0],
 [181,2800,{"ad":32,"armor_pen":9,"maxhp":280,"haste":10},"veil83",[178,125],0],
 [182,2850,{"as":.25,"crit":.25},"chain",[128,129],3],
 [183,2850,{"ad":22,"as":.27,"mr":32},"shockguard83",[129,127],3],
 [184,3100,{"ad":45,"crit":.25,"haste":15},"manaedge83",[172,122],0],
 [185,1200,{"speed":.56,"armor_pen":6},"",[109,100],4],
 [186,1250,{"ad":22,"as":.12,"armor_pen":4},"",[100,105],0],
 [187,3000,{"ap":65,"maxhp":220,"haste":12},"ember83",[111,125],1],
 [188,3000,{"ad":37,"maxhp":360,"lifesteal":.10},"sustain83",[120,125],0],
 [189,2700,{"maxhp":380,"armor":38},"bramble83",[126,125],2],
 [190,2250,{"ap":40,"maxhp":180,"haste":12},"cleanse83",[123,102],5],
 [191,2800,{"ap":72,"maxmp":320},"reservoir83",[111,124],1],
 [192,3150,{"ad":43,"crit":.25,"haste":8},"sun76",[172,110],0],
 [193,2850,{"as":.26,"crit":.25},"frost76",[128,129],3],
 [194,3050,{"ad":48,"crit":.25},"finish76",[172,110,108],0],
 [195,2800,{"ad":45,"armor_pen":16},"ambush76",[178,121],0],
 [196,3100,{"ad":42,"maxhp":370,"haste":10},"rage76",[110,125,100],0],
 [197,3000,{"ad":37,"maxhp":420},"rootheal76",[120,125,102],0],
 [198,3200,{"ad":45,"maxhp":380},"bloodguard76",[110,125,100],0],
 [199,2950,{"ad":35,"maxhp":330,"armor":20},"chill76",[110,102,103],0],
 [200,2750,{"maxhp":360,"armor":45},"allyguard76",[126,125],2],
 [201,2950,{"maxhp":280,"armor":30,"mr":45},"bulwark76",[126,127],2],
 [202,3100,{"ap":70,"magic_pen":18},"void76",[111,130],1],
 [203,2350,{"maxhp":230,"ap":28,"haste":18},"aid76",[125,123],5],
 [204,2800,{"as":.35,"crit":.25},"quick76",[128,129],3],
 [205,3050,{"ad":48,"armor_pen":14},"reap76",[178,120],0],
 [206,2950,{"ad":40,"crit":.25,"speed":.10},"duel76",[172,110],0],
 [207,2650,{"ap":47,"maxmp":400,"haste":18},"mana76",[124,123],5]
]
const EXTRA_DESC83={
 "charged89":"폭풍 충전: 이동 거리로 충전하여 최대 100 충전 시 다음 기본 공격에 70 + 공격력 20% 추가 마법 피해.",
 "moonhunt89":"달빛 추격: 체력 40% 미만 적 챔피언에게 기본 공격 물리 피해 12% 증가.",
 "longshot89":"왕실 사격: 원거리 챔피언의 기본 공격 사거리 0.55 증가.",
 "tankbolt89":"거인 파쇄: 기본 공격 적중 시 대상 최대 체력 2.2% 추가 물리 피해. 비챔피언은 최대 55.",
 "shieldshot89":"균열 사격: 보호막이 있는 적에게 기본 공격 물리 피해 25% 증가.",
 "arcbolt89":"마력 탄환: 기본 공격 적중 시 24 + 주문력 12% 추가 마법 피해.",
 "venom89":"독니 연사: 같은 적 챔피언에게 세 번째 기본 공격 적중 시 45 + 공격력 20% 추가 마법 피해.",
 "plate83":"철벽 걸음: 챔피언의 기본 공격 피해 8% 감소.",
 "tenacity83":"얼음길: 새로 걸리는 기절과 둔화 지속시간 20% 감소.",
 "voidpen83":"심해의 균열: 적 마법 저항력 30% 관통.",
 "salvo83":"별조각: 챔피언 대상 기본 공격에 추가 물리 피해 30 + 공격력 15%. 8초.",
 "rapid83":"유성 연격: 기본 공격 적중 시 마법 피해 18 추가.",
 "hexfinish83":"침묵의 심판: 체력 40% 미만 챔피언에게 마법 피해 15% 증가.",
 "fortress83":"장기전: 4초 이상 챔피언과 교전하면 받는 피해 10% 감소.",
 "cleave83":"용암 파편: 기본 공격 적중 시 대상 주변의 다른 적에게 공격력 30% + 최대 체력 1% 물리 피해.",
 "groupward83":"수호의 빛: 사용 시 5 거리 내 모든 아군에게 100 + 사용자의 최대 체력 4% 보호막, 3초 지속. 45초.",
 "teamrush83":"별길: 사용 시 5 거리 내 아군 이동 속도 3초간 증가. 40초.",
 "opening83":"적련의 선공: 챔피언 첫 기본 공격에 공격력 35% 추가 물리 피해. 대상별 10초.",
 "fleet83":"바람살: 챔피언 기본 공격 후 1.2초간 이동 속도 증가. 5초.",
 "giant83":"거인 사냥: 방어력 30% 관통, 적 추가 체력에 따라 챔피언 물리 피해 최대 12% 증가.",
 "siphon83":"망령: 체력 50% 미만일 때 챔피언 기본 공격 적중 시 25 추가 회복. 4초.",
 "veil83":"그림자 장막: 챔피언에게 받는 첫 마법 피해 25% 감소. 12초.",
 "manaedge83":"탄성 충전: 챔피언 기본 공격 적중 시 마나 16 회복. 4초.",
 "ember83":"별의 잔불: 마법 스킬로 적 챔피언 적중 시 2초 동안 총 최대 체력 2% + 주문력 12% 추가 마법 피해. 대상별 5초.",
 "sustain83":"핏물: 체력 50% 미만에서 입힌 물리 피해의 5% 추가 회복.",
 "bramble83":"녹수정 가시: 기본 공격을 받으면 공격자에게 3초간 치유 감소를 부여.",
 "cleanse83":"정화의 종: 사용 시 5 거리 내 아군 중 가장 위험한 한 명의 기절·둔화·점화를 제거하고 100 + 주문력 20% 회복. 45초.",
 "shockguard83":"뇌광 방호: 챔피언에게 마법 피해를 받을 때 75 + 레벨 × 3 보호막, 2초 지속. 15초.",
 "stasis":"정적: 2초간 모든 피해에 면역, 행동 불가. 90초.",
 "reservoir83":"항성 충전: 최대 마나의 35% 이하에서 스킬 사용 시 마나 50 회복. 18초."
}
var bot83_shop_clock=0.0
var burn83={}
var burn_clock83=0.0

func _ready():
 super._ready()
 for row in BALANCE83:
  var a=item_spec(row[0]).duplicate(true)
  a[1]=row[1]; a[2]=row[2].duplicate(true); a[3]=row[3]; a[4]=row[4].duplicate(); a[5]=row[5]
  v71_catalog[row[0]]=a
 # Ensure the full price always exceeds the component total.
 for pass_i in range(3):
  for id in item_ids73():
   var a=item_spec(id).duplicate(true)
   var total=0
   for part in a[4]: total+=int(item_spec(part)[1])
   if not a[4].is_empty(): a[1]=maxi(a[1],total+50)
   v71_catalog[id]=a
 v71_shop_sig=""

# Shared description format for shop, recipe cards, inventory and HUD.
func item_details(id:int)->String:
 var a=item_spec(id)
 if a.is_empty(): return "빈 슬롯"
 var lines:Array[String]=["%s  ·  %d G"%[a[0],a[1]],"능력치"]
 for k in ["ad","ap","maxhp","maxmp","armor","mr","as","crit","lifesteal","haste","armor_pen","magic_pen","speed"]:
  if not a[2].has(k): continue
  var value=float(a[2][k])
  var number="%.0f%%"%(value*100.0) if k in ["as","crit","lifesteal"] else ("%.2f"%value if k=="speed" else "%.0f"%value)
  lines.append("%s +%s"%[("치명타 확률" if k=="crit" else V71_STATS.get(k,k)),number])
 var ef:String=str(a[3])
 if not ef.is_empty():
  var active=ef in ["stasis","groupward83","teamrush83","cleanse83","teamheal76","heal","barrier","sprint"]
  lines.append("")
  lines.append("고유 사용 효과" if active else "고유 지속 효과")
  var desc:String=str(EXTRA_DESC83.get(ef,EFFECTS76.get(ef,D.EFFECT_NAMES.get(ef,ef))))
  if ef=="crit_amp": desc="치명타 피해 증폭: 치명타 피해가 200%에서 230%로 증가합니다."
  var colon=desc.find(": ")
  if colon>=0:
   lines.append(desc.substr(0,colon))
   desc=desc.substr(colon+2)
  for sentence in desc.split(". ",false):
   var clean=sentence.strip_edges()
   if clean.is_empty(): continue
   if clean.ends_with("."): clean=clean.left(-1)
   var cooldown=RegEx.new()
   cooldown.compile("^(대상별 )?([0-9]+(?:\\.[0-9]+)?초)(?: 재사용 대기시간)?$")
   var hit=cooldown.search(clean)
   if hit!=null:
    lines.append("재사용 대기시간: "+hit.get_string(2)+(" (대상별)" if not hit.get_string(1).is_empty() else ""))
   else:
    lines.append(clean+".")
 return "\n".join(lines)

func recalc(u:Dictionary,full:bool=false):
 # These are not reset by the original base-stat rebuild.
 u.armor_pen=0.0
 u.magic_pen=0.0
 super.recalc(u,full)
 u.armor_pct83=.30 if "giant83" in u.get("v71_effects",[]) else 0.0
 u.magic_pct83=.30 if "voidpen83" in u.get("v71_effects",[]) else 0.0
 if u["range"]>3.0 and "longshot89" in u.get("v71_effects",[]): u["range"]+=.55

func damage(id:int,src:int,raw:float,dtype:String):
 var a:Dictionary=units.get(src,{})
 var v:Dictionary=units.get(id,{})
 if not v.is_empty() and float(v.get("stasis83_until",0.0))>match_time: return
 if a.is_empty() or v.is_empty() or a.dead or v.dead or a.team==v.team or raw<=0.0:
  super.damage(id,src,raw,dtype)
  return
 var ef:Array=a.get("v71_effects",[])
 var df:Array=v.get("v71_effects",[])
 var hit=(attack_source or projectile_source) and dtype=="physical"
 var hero_hit=a.kind=="hero" and v.kind=="hero"
 var extra=0.0
 var before=float(v.hp)+float(v.shield)
 if hero_hit:
  for unit in [a,v]:
   if match_time-float(unit.get("combat_end83",-100.0))>2.5: unit.combat_start83=match_time
   unit.combat_end83=match_time
  if "fortress83" in df and match_time-float(v.get("combat_start83",match_time))>=4.0: raw*=.90
  if hit and "plate83" in df: raw*=.92
  if dtype=="magic" and "veil83" in df and ready76(v,"veil83",12): raw*=.75
  if dtype=="magic" and "shockguard83" in df and ready76(v,"shockguard83",15):
   v.shield=maxf(v.shield,75+v.level*3.0); v.shield_time=maxf(v.shield_time,2.0)
  if dtype=="magic" and "hexfinish83" in ef and v.hp<v.maxhp*.4: raw*=1.15
  if dtype=="physical" and "giant83" in ef:
   var base_hp=D.HEROES[v.hero].hp+(v.level-1)*79.0
   raw*=1.0+clampf((v.maxhp-base_hp)/1250.0,0,1)*.12
  if hit:
   if "salvo83" in ef and ready76(a,"salvo83",8): raw+=30+a.ad*.15
   if "opening83" in ef and ready76(a,"opening83_"+str(id),10): raw+=a.ad*.35
   if "fleet83" in ef and ready76(a,"fleet83",5): a.buff=maxf(a.buff,1.2)
   if "manaedge83" in ef and ready76(a,"manaedge83",4): a.mp=minf(a.maxmp,a.mp+16)
   if "bramble83" in df: a.wound71=match_time+3.0
 if hit and a.kind=="hero" and v.kind not in ["tower","core"]:
  if "rapid83" in ef: extra+=18.0
  if "charged89" in ef and float(a.get("charge89",0.0))>=99.9:
   a.charge89=0.0
   extra+=70+a.ad*.20
  if "moonhunt89" in ef and hero_hit and v.hp<v.maxhp*.4: raw*=1.12
  if "tankbolt89" in ef: raw+=v.maxhp*.022 if hero_hit else minf(55.0,v.maxhp*.022)
  if "shieldshot89" in ef and v.shield>0: raw*=1.25
  if "arcbolt89" in ef: extra+=24+a.ap*.12
  if "venom89" in ef and hero_hit:
   var counter="venom89_"+str(id)
   a[counter]=int(a.get(counter,0))+1
   if int(a[counter])>=3:
    a[counter]=0
    extra+=45+a.ad*.20
 if hero_hit and dtype=="magic" and not attack_source and not projectile_source and "ember83" in ef and ready76(a,"ember83_"+str(id),5):
  burn83[id]={"src":src,"left":4,"damage":(v.maxhp*.02+a.ap*.12)/4.0}
 super.damage(id,src,raw,dtype)
 var dealt=maxf(0.0,before-float(v.hp)-float(v.shield))
 if dealt<=0.0: return
 if hero_hit and hit and not a.dead and "siphon83" in ef and a.hp<a.maxhp*.5 and ready76(a,"siphon83",4): heal(a,25)
 if hero_hit and dtype=="physical" and not a.dead and "sustain83" in ef and a.hp<a.maxhp*.5: heal(a,dealt*.05)
 if extra>0 and not v.dead: super.damage(id,src,extra,"magic")
 if hit and a.kind=="hero" and "cleave83" in ef and v.kind not in ["tower","core"]:
  for other in neighbors78(v.pos,2.0):
   if other.id!=id and not other.dead and other.team!=a.team and other.pos.distance_to(v.pos)<=1.85:
    super.damage(other.id,src,a.ad*.30+a.maxhp*.01,"physical")

func cast(u:Dictionary,i:int,p:Vector3):
 if i<0 or i>=6 or float(u.get("stasis83_until",0.0))>match_time: return
 var before=float(u.cd[i])
 super.cast(u,i,p)
 if i<4 and u.cd[i]>before and "reservoir83" in u.get("v71_effects",[]) and u.mp<u.maxmp*.35 and ready76(u,"reservoir83",18):
  u.mp=minf(u.maxmp,u.mp+50)

func item_active(u:Dictionary,i:int):
 if i<0 or i>=6 or u.dead or u.item_cd[i]>0 or inv(u)[i]<0: return
 var ef=item_spec(inv(u)[i])[3]
 if float(u.get("stasis83_until",0.0))>match_time: return
 if ef=="stasis":
  cancel_attack(u); cancel_skill75(u); pending_casts.erase(u.id)
  u.stasis83_until=match_time+2.0; u.stun=maxf(u.stun,2.0); u.target=0; u.dest=u.pos; u.attack_move=false
  u.item_cd[i]=90.0; effect(u.pos,1.2,Color("f5d985"),2.0)
  return
 if ef not in ["groupward83","teamrush83","cleanse83"]:
  super.item_active(u,i)
  return
 var target:Dictionary=u
 var worst=-INF
 for v in neighbors78(u.pos,5.0):
  if v.kind!="hero" or v.dead or v.team!=u.team or v.pos.distance_to(u.pos)>5.0: continue
  if ef=="groupward83":
   v.shield=maxf(v.shield,100+u.maxhp*.04); v.shield_time=maxf(v.shield_time,3.0)
  elif ef=="teamrush83": v.buff=maxf(v.buff,3.0)
  else:
   var urgency=1.0-v.hp/v.maxhp+float(v.stun>0)*2.0+float(v.ignite>0)*.5
   if urgency>worst: worst=urgency; target=v
 if ef=="groupward83":
  u.shield=maxf(u.shield,100+u.maxhp*.04); u.shield_time=maxf(u.shield_time,3.0)
 elif ef=="teamrush83": u.buff=maxf(u.buff,3.0)
 else:
  target.stun=0.0; target.slow=0.0; target.ignite=0.0
  heal(target,100+u.ap*.2)
 u.item_cd[i]=40.0 if ef=="teamrush83" else 45.0
 effect(u.pos,5.0,Color("b5e8bc"),.35)

func simulate(dt:float):
 # Capture previous CC before the simulation, so tenacity reduces applications once, not every frame.
 var cc={}
 for v in units.values():
  if v.kind=="hero" and not v.dead and "tenacity83" in v.get("v71_effects",[]): cc[v.id]=[v.stun,v.slow]
 super.simulate(dt)
 for hero in units.values():
  if hero.kind=="hero" and not hero.get("shop_undo86",[]).is_empty() and not shop_undo_valid86(hero):
   hero.shop_undo86=[]
 for id in cc:
  if not units.has(id): continue
  var v=units[id]
  if float(v.get("stasis83_until",0.0))>match_time: continue
  if v.stun>cc[id][0]+.005: v.stun*=.8
  if v.slow>cc[id][1]+.005: v.slow*=.8
 burn_clock83-=dt
 if burn_clock83<=0.0:
  burn_clock83=.5
  for id in burn83.keys():
   var b=burn83[id]
   if not units.has(id) or units[id].dead or not units.has(b.src):
    burn83.erase(id)
    continue
   if float(units[id].get("stasis83_until",0.0))<=match_time: super.damage(id,b.src,b.damage,"magic")
   b.left-=1
   if b.left<=0: burn83.erase(id)
 bot83_shop_clock-=dt
 if bot83_shop_clock<=0.0:
  bot83_shop_clock=1.0
  for u in units.values():
   if u.kind=="hero" and u.owner==0 and u.dead: bot_shop(u)

func clear_match():
 burn83.clear()
 burn_clock83=0.0
 bot83_shop_clock=0.0
 super.clear_match()

func recommended73(hero:int)->Array:
 if hero in [1,10]: return [163,154,140,176,193,142]
 if hero in [4,8]: return [195,185,177,205,162,181]
 if hero in [3,9]: return [144,153,187,145,157,146]
 if hero in [2,6]: return [200,155,166,149,148,147]
 if hero in [5,11]: return [203,160,169,170,207,150]
 return [196,155,197,198,167,199]

func bot_shop(u:Dictionary):
 if not shop_allowed(u): return
 var plan=recommended73(int(u.hero))
 var magic=0
 var tank=0
 for v in units.values():
  if v.kind!="hero" or v.team==u.team: continue
  if v.hero in [3,5,9,11]: magic+=1
  if v.hero in [2,6,7]: tank+=1
 if u.hero in [2,6,0,7] and magic>=3 and not 155 in inv(u): plan[1]=156
 if u.hero in [1,10] and tank==0 and not 176 in inv(u): plan[3]=194
 if u.hero in [3,9] and magic>=3 and not 146 in inv(u): plan[5]=202
 # Do not change a completed slot or buy multiple types of boots.
 for id in plan:
  if id in inv(u): continue
  if item_spec(id)[5]==4:
   var has_boot=false
   for held in inv(u):
    if held>=0 and held!=109 and item_spec(held)[5]==4: has_boot=true
   if has_boot: continue
  purchase_path75(u,id)
  return

func bot_power83(v:Dictionary)->float:
 return (.40+.60*clampf((v.hp+v.shield)/maxf(v.maxhp,1.0),0,1.2))*(.65+v.level*.035+v.ad*.003+v.ap*.0017)

func bot_move83(u:Dictionary,p:Vector3,state:String):
 u.target=0
 u.attack_move=false
 u.dest=clamp_pos(p)
 u.bot83_state=state

func bot_attack83(u:Dictionary,v:Dictionary,state:String):
 u.target=v.id
 u.attack_move=false
 u.dest=v.pos
 u.bot83_state=state

func bot_ready83(u:Dictionary,i:int)->bool:
 return not u.dead and u.cd[i]<=0 and not u.has("cast75") and (i>=4 or (skill_rank(u,i)>0 and u.mp>=D.HEROES[u.hero].cost[i]))

func bot_cast83(u:Dictionary,i:int,p:Vector3)->bool:
 if not bot_ready83(u,i) or float(u.get("stasis83_until",0.0))>match_time: return false
 var before=float(u.cd[i])
 cast(u,i,clamp_pos(p))
 return u.has("cast75") or u.cd[i]>before

func bot_use_spell83(u:Dictionary,sp:int,p:Vector3)->bool:
 for i in range(2):
  if u.spells[i]==sp and bot_cast83(u,i+4,p): return true
 return false

func bot_item83(u:Dictionary,allies:Array,enemy:Dictionary):
 var hp=u.hp/u.maxhp
 for i in range(6):
  var id=int(inv(u)[i])
  if id<0 or u.item_cd[i]>0: continue
  var ef=item_spec(id)[3]
  var urgent=0
  var wounded=0
  for v in allies:
   if v.pos.distance_to(u.pos)>4.5: continue
   if v.hp/v.maxhp<.6: wounded+=1
   if v.hp/v.maxhp<.35 or v.stun>.3: urgent+=1
  if (ef=="stasis" and hp<.16 and not enemy.is_empty()) or (ef in ["heal","barrier"] and hp<.40) or (ef=="teamheal76" and (wounded>=2 or hp<.38)) or (ef=="groupward83" and (urgent>=1 or hp<.42) and not enemy.is_empty()) or (ef=="cleanse83" and urgent>=1) or (ef=="teamrush83" and not enemy.is_empty() and hp<.40):
   item_active(u,i)
   return

func bot_support83(u:Dictionary,allies:Array,enemies:Array)->bool:
 if u.hero not in [5,11]: return false
 var target:Dictionary=u
 var urgency=0.0
 var injured=0
 for v in allies:
  var dist=u.pos.distance_to(v.pos)
  if dist>7.0: continue
  var priority=1.0-v.hp/v.maxhp+float(v.stun>0)*.20
  if dist<6.0 and v.hp/v.maxhp<.65: injured+=1
  if priority>urgency: urgency=priority; target=v
 if injured>=2 or (urgency>.78 and target.pos.distance_to(u.pos)<6.0):
  if bot_cast83(u,3,u.pos): return true
 if urgency>.30 and bot_cast83(u,1,target.pos): return true
 if u.hero==5 and not enemies.is_empty() and target.hp/target.maxhp<.78 and target.shield<20:
  if bot_cast83(u,2,target.pos): return true
 return false

func bot_escape83(u:Dictionary,enemy:Dictionary,allies:Array,danger:Dictionary):
 var side=1.0 if u.team==0 else -1.0
 var p=u.pos+Vector3(-side*5.0,0,clampf(u.pos.z*.15,-1,1))
 if not enemy.is_empty() and u.pos.distance_to(enemy.pos)<7.0:
  var away=(u.pos-enemy.pos).normalized()
  p=u.pos+(away+Vector3(-side*.9,0,0)).normalized()*5.0
 if not danger.is_empty():
  p=danger.pos+(u.pos-danger.pos+Vector3(-side*.1,0,0)).normalized()*(danger["range"]+2.2)
 # Prefer the ally-side route, but never stop next to a threat to regroup.
 var best=clamp_pos(p)
 var best_score=-INF
 for offset in [Vector3.ZERO,Vector3(0,0,2.8),Vector3(0,0,-2.8),Vector3(-side*3.0,0,0)]:
  var q=clamp_pos(p+offset)
  if not unsafe_tower(u,q).is_empty(): continue
  var score=(u.pos.x-q.x)*side*.35
  if not enemy.is_empty(): score+=q.distance_to(enemy.pos)
  if score>best_score: best_score=score; best=q
 if u.hp/u.maxhp<.30 or (not danger.is_empty() and danger.target==u.id):
  if bot_use_spell83(u,3,u.pos): return
  if bot_use_spell83(u,1,u.pos): return
 if not enemy.is_empty() and u.pos.distance_to(enemy.pos)<4.0:
  if bot_use_spell83(u,6,enemy.pos): return
 if u.hero in [0,1,2,3,4,6,7,8,10] and (not enemy.is_empty() or not danger.is_empty()):
  var aim_at=u.pos-(best-u.pos) if u.hero==10 else best
  if bot_cast83(u,2,aim_at): return
 if u.hp/u.maxhp<.18 and (not enemy.is_empty() or not danger.is_empty()):
  if bot_use_spell83(u,0,best): return
 bot_move83(u,best,"후퇴")

func bot_fight83(u:Dictionary,e:Dictionary,enemies:Array,advantage:float)->bool:
 var dist=u.pos.distance_to(e.pos)
 var hp=u.hp/u.maxhp
 var target_hp=e.hp/e.maxhp
 var hero=int(u.hero)
 var attack_range=attack_distance(u,e)
 var approach=e.pos+(u.pos-e.pos).normalized()*maxf(.4,attack_range-.15)
 var safe=unsafe_tower(u,approach).is_empty()
 var close_count=0
 for v in enemies:
  if v.pos.distance_to(u.pos)<5.0: close_count+=1
 var lead=clampf(dist/(22.0 if hero in [1,10] else 16.0)+skill_cast_time75(hero,0),.1,.75)
 var aim_at=e.pos
 if e.moving and difficulty>=1:
  aim_at=clamp_pos(e.pos+Vector3(sin(e.yaw),0,cos(e.yaw))*e.speed*lead*.7)
 if hp<.55 and hero in [0,2,4,6,8] and dist<5.0 and bot_cast83(u,1,u.pos): return true
 if hero==7 and hp<.6 and dist<3.7 and bot_cast83(u,3,e.pos): return true
 if safe and target_hp<.19 and dist<4.5 and bot_use_spell83(u,2,e.pos): return true
 # Ultimates: commit to a worthwhile single target or a multi-target fight.
 if hero not in [5,11] and (target_hp<.48 or close_count>=2 or (hero in [3,10] and target_hp<.65 and e.stun>.15)) and hp>.28:
  var r=float(RANGES[hero][3])
  if dist<=r+.05 and (safe or hero in [1,3,10]) and bot_cast83(u,3,e.pos): return true
 if hero in [3,9,10] and dist<=float(RANGES[hero][1]) and (e.stun>.15 or close_count>=2 or dist<4.5):
  if bot_cast83(u,1,e.pos): return true
 if dist<=float(RANGES[hero][0]) and (safe or hero in [1,3,5,9,10,11]):
  if bot_cast83(u,0,aim_at if AIM_KIND[hero][0]=="line" else e.pos): return true
 if hero==1 and safe and dist<=attack_range and u.atk>.22 and bot_cast83(u,1,u.pos): return true
 if hero==7 and dist<float(RANGES[hero][1]) and bot_cast83(u,1,aim_at): return true
 if hero==9 and dist<=float(RANGES[hero][2]) and bot_cast83(u,2,e.pos): return true
 if hero==11 and dist<=3.5 and bot_cast83(u,2,u.pos): return true
 if hero in [0,2,4,6,7,8] and safe and hp>.43 and advantage>-.1 and dist>attack_range+.45 and dist<float(RANGES[hero][2])+1.0:
  if bot_cast83(u,2,e.pos): return true
 if u["range"]>3.5 and dist<2.8 and u.atk>.20:
  var kite=clamp_pos(u.pos+(u.pos-e.pos).normalized()*2.6)
  if unsafe_tower(u,kite).is_empty():
   bot_move83(u,kite,"카이팅")
   return true
 if dist<=attack_range+.12 and safe:
  bot_attack83(u,e,"교전")
  return true
 if safe and hp>.38 and (advantage>-.15 or target_hp<.20) and dist<attack_range+3.0:
  bot_attack83(u,e,"추격")
  return true
 return false

func hero_ai(u:Dictionary):
 if u.dead or u.has("cast75") or u.get("portal70",false) or u.get("portal_until",0.0)>match_time: return
 if match_time<15.0:
  bot_shop(u); bot_move83(u,u.pos,"준비")
  return
 if u.stun>0:
  if float(u.get("stasis83_until",0.0))<=match_time: bot_use_spell83(u,4,u.pos)
  return
 if pending.has(u.id) or pending_casts.has(u.id): return
 if in_base(u):
  bot_shop(u)
  if u.hp/u.maxhp>.70 and portal_destination(u.team).distance_to(u.pos)>15.0 and portal_access(u):
   apply_action(u,"move",portals[u.team].position)
   return
 if not indexed78: rebuild_cells78()
 var allies=[]
 var enemies=[]
 var nearby=neighbors78(u.pos,17.0)
 var own_power=bot_power83(u)
 var enemy_power=0.0
 var side=1.0 if u.team==0 else -1.0
 var e:Dictionary={}
 var best=-INF
 var nearest_enemy:Dictionary={}
 var near_dist=INF
 var frontline:Dictionary={}
 var front=-INF
 for v in nearby:
  if v.dead or v.id==u.id: continue
  var d=u.pos.distance_to(v.pos)
  if v.team==u.team:
   if v.kind=="hero" and d<12.0:
    allies.append(v)
    own_power+=bot_power83(v)*clampf(1.15-d/16.0,.2,1)
   elif v.kind in MINIONS72 and d<13.0 and v.pos.x*side>front:
    front=v.pos.x*side; frontline=v
   continue
  if v.kind!="hero" or d>15.0 or not visible_to(v,u.team): continue
  enemies.append(v)
  if d<near_dist: near_dist=d; nearest_enemy=v
  if d<11.0: enemy_power+=bot_power83(v)*clampf(1.2-d/16.0,.25,1)
  var score=(1.0-v.hp/v.maxhp)*4.0-d*.24+float(v.id==u.target)*.65
  if u.hero in [4,8] and v["range"]>3.5: score+=1.4
  if v.stun>.15: score+=.6
  if not unsafe_tower(u,v.pos).is_empty(): score-=2.4
  if score>best: best=score; e=v
 allies.append(u)
 var hp=u.hp/u.maxhp
 var advantage=own_power-enemy_power
 var danger=unsafe_tower(u,u.pos)
 var retreat_threshold=.26 if difficulty>=2 else .20
 if u.hero in [2,6,7]: retreat_threshold-=.05
 if u.hero in [1,3,5,9,10,11]: retreat_threshold+=.04
 bot_item83(u,allies,nearest_enemy)
 if u.stun>0: return
 if not danger.is_empty() or (near_dist<7.0 and (hp<retreat_threshold or (advantage<-.75 and hp<.72))):
  u.bot_retreat83=match_time+1.15
  bot_escape83(u,nearest_enemy,allies,danger)
  return
 if float(u.get("bot_retreat83",0.0))>match_time and near_dist<6.5 and hp<.55:
  bot_escape83(u,nearest_enemy,allies,danger)
  return
 if u.mp<u.maxmp*.23 and near_dist>4.0:
  if bot_use_spell83(u,8,u.pos): return
 if bot_support83(u,allies,enemies): return
 if not e.is_empty() and (advantage>-.55 or near_dist<4.5 or e.hp/e.maxhp<.20):
  if bot_fight83(u,e,enemies,advantage): return
 # Health relics: heal safely instead of needlessly walking into the enemy.
 if hp<.68 and near_dist>5.5:
  var best_relic=INF
  var goal=u.pos
  for i in range(relics.size()):
   if relics[i]>0: continue
   var p:Vector3=relic_nodes[i].position
   var d=u.pos.distance_to(p)
   if d<best_relic and d<12.0 and unsafe_tower(u,p).is_empty():
    best_relic=d; goal=p
  if best_relic<INF:
   bot_move83(u,goal,"회복 유물")
   return
 # Last hit, protect allied structures and clear a wave. Never use fog-hidden targets.
 var farm:Dictionary={}
 var farm_score=-INF
 for v in nearby:
  if v.dead or v.team==u.team or v.kind not in MINIONS72 or not visible_to(v,u.team): continue
  var d=u.pos.distance_to(v.pos)
  if d>11.5: continue
  var approach=v.pos+(u.pos-v.pos).normalized()*maxf(.4,attack_distance(u,v)-.1)
  if not unsafe_tower(u,approach).is_empty(): continue
  var damage_est=u.ad*100.0/(100.0+maxf(0.0,v.armor-u.get("armor_pen",0.0)))
  var value=-d*.30+float(v.hp<=damage_est)*4.5+float(v.kind=="siege")*.5
  if v.id==u.target: value+=.35
  if value>farm_score: farm_score=value; farm=v
 var obj=objective81(u,true)
 if not obj.is_empty() and u.pos.distance_to(obj.pos)<15.0 and near_dist>6.0:
  if obj.kind=="core" or farm.is_empty() or (u.pos.x*side>48.0 and obj.hp/obj.maxhp<.30):
   bot_attack83(u,obj,"공성")
   return
 if not farm.is_empty():
  bot_attack83(u,farm,"미니언 정리")
  return
 if not obj.is_empty() and u.pos.distance_to(obj.pos)<18.0 and near_dist>6.0:
  bot_attack83(u,obj,"공성")
  return
 # Regroup around the nearest friendly front, with role-dependent spacing.
 var anchor=u.pos+Vector3(side*4.0,0,0)
 if not frontline.is_empty():
  var back=2.5 if u["range"]>3.5 else .6
  anchor=frontline.pos-Vector3(side*back,0,0)
 elif not allies.is_empty() and near_dist<12.0:
  var front_ally:Dictionary=u
  for v in allies:
   if v.pos.x*side>front_ally.pos.x*side and v.hp/v.maxhp>.45: front_ally=v
  anchor=front_ally.pos-Vector3(side*(2.0 if u["range"]>3.5 else .2),0,0)
 if not obj.is_empty() and u.pos.distance_to(obj.pos)<22.0:
  if frontline.is_empty() and obj.kind!="core": anchor=obj.pos-Vector3(side*(obj["range"]+1.8),0,0)
  elif frontline.is_empty(): anchor=obj.pos-Vector3(side*3.0,0,0)
 anchor.z=clampf(anchor.z+float((u.id%5)-2)*.75,-6.0,6.0)
 var t=unsafe_tower(u,anchor)
 if not t.is_empty(): anchor=t.pos-Vector3(side*(t["range"]+1.8),0,0)
 if near_dist<8.0 and advantage<-.25: anchor=u.pos-Vector3(side*2.5,0,0)
 bot_move83(u,anchor,"대형 유지")
