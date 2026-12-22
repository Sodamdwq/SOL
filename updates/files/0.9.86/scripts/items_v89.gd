extends "res://scripts/practice_v87.gd"

# New ranged equipment and stackable consumables share the six normal item slots.
const NEW89=[
 [210,"폭풍의 수레바퀴",3050,{"ad":35,"as":.22,"crit":.25},"charged89",[128,110],3],
 [211,"달빛 사냥활",3200,{"ad":44,"crit":.25,"lifesteal":.10},"moonhunt89",[172,120],3],
 [212,"왕실 속사포",2850,{"as":.30,"crit":.25,"speed":.12},"longshot89",[128,129],3],
 [213,"거인 파쇄석궁",3250,{"ad":38,"as":.25},"tankbolt89",[129,110,100],3],
 [214,"파성의 화살촉",3000,{"ad":43,"as":.20,"armor_pen":12},"shieldshot89",[129,121],3],
 [215,"비전의 염주",2900,{"as":.38,"ap":25},"arcbolt89",[129,101],3],
 [216,"맹독의 유리병",3050,{"ad":30,"as":.30,"crit":.25},"poison822",[128,110],3]
]
const POTION89=[
 [220,"체력 물약",50,{},"potion_hp89",[],5],
 [221,"충전형 물약",150,{},"potion_refill89",[],5],
 [222,"마나 물약",50,{},"potion_mp89",[],5]
]
const PAINTED_IDS90=[210,211,212,213,214,215,216,220,221,222]
var painted90:Texture2D
var art_cache89:Dictionary={}
var painted_pack814:Dictionary={}
var painted_cache814:Dictionary={}

# ID, name, full cost, stats, passive, direct parts, category.
const PARTS911=[
 [112,"붉은 송곳니",300,{"lifesteal":.04},"",[],0],
 [113,"균열의 자수정",350,{"magic_pen":4},"",[],1],
 [114,"철갑 쐐기",350,{"armor_pen":4},"",[],0],
 [115,"녹가시 흉갑",800,{"armor":15,"maxhp":100},"bramble83",[103,102],2],
 [116,"거암의 허리띠",1000,{"maxhp":350},"",[102,102],2],
 [117,"비취 나뭇가지",1000,{"ap":24,"maxhp":150},"",[101,102],1],
 [118,"시계태엽 쇠뇌",1050,{"crit":.15,"haste":10},"",[107,108],3],
 [119,"청깃 사냥궁",1100,{"ad":12,"as":.20},"",[100,105,105],3],
 [132,"황혼의 어깨망토",850,{"armor":18,"mr":20},"",[103,104],2],
 [133,"산들깃 부적",300,{"speed":.08},"",[],3]
]
const RECIPES911={
 161:[109,133],110:[100,100],111:[101,101],120:[100,112],121:[100,114],178:[100,100,114],186:[100,105,114],
 140:[172,110,100],143:[129,127,105],144:[124,111,108],145:[111,111,101],146:[111,126,101],
 147:[115,126,102],148:[116,116,102],149:[127,125,104],150:[125,108,108],
 151:[131,121,107],152:[130,117,108],153:[109,113],157:[111,111,113],
 164:[119,129,133],165:[111,123,113],166:[126,116,102],167:[116,110,100],
 168:[124,106,108],169:[132,125],171:[123,101,133],173:[118,122],174:[172,110],176:[172,114,114],175:[128,105,133],
 179:[122,110,100],181:[178,125,100],182:[128,129,105],183:[110,127,100],
 184:[118,110,100],185:[109,114],187:[117,123,101],189:[116,126,103],
 191:[111,124,106],192:[172,100,108],193:[129,107,105],194:[172,121,100],
 195:[178,110,114],197:[116,122,100],198:[122,125,108],199:[119,116,100],
 200:[126,125,103],201:[132,127,102],202:[117,123,108],204:[119,101,105],
 205:[178,110,100],206:[186,129,100],210:[128,110],212:[128,129,133],
 213:[119,110,100],214:[186,121],215:[129,129,101],216:[119,172]
}

func install_recipes911():
 for row in PARTS911: v71_catalog[row[0]]=row.slice(1)
 for id in RECIPES911:
  var item=item_spec(id).duplicate(true)
  item[4]=RECIPES911[id].duplicate()
  v71_catalog[id]=item

func _ready():
 var pack=JSON.parse_string(FileAccess.get_file_as_string("res://assets/item_icons_painted814.json"))
 if pack is Dictionary: painted_pack814=pack
 # Replace all purchasable item illustrations as a single coherent set.
 # Preserve the status and skill art stored in the previous bundle.
 var replacement819:Dictionary={}
 for part in range(10):
  var path819="res://assets/item_icons_painted819_%d.json"%part
  if not FileAccess.file_exists(path819):
   push_error("SOL item art pack missing: "+path819)
   continue
  var batch819=JSON.parse_string(FileAccess.get_file_as_string(path819))
  if batch819 is Dictionary: replacement819.merge(batch819,true)
 var expected819=ART_IDS78.duplicate()
 for row819 in NEW89+POTION89: expected819.append(row819[0])
 var complete819=replacement819.size()==expected819.size()
 for id819 in expected819:
  if not replacement819.has("item_"+str(id819)): complete819=false
 if complete819:
  painted_pack814.merge(replacement819,true)
 else:
  push_error("SOL item art pack incomplete; keeping prior textures.")
 # Optional new item illustrations, loaded only if the complete patch exists.
 var replacement821:Dictionary={}
 for part in range(5):
  var art821_path="res://assets/item_icons_rework821_%d.json"%part
  if not FileAccess.file_exists(art821_path): continue
  var art821=JSON.parse_string(FileAccess.get_file_as_string(art821_path))
  if art821 is Dictionary: replacement821.merge(art821,true)
 var expected821=[147,152,151,180,194,182,164,204,167,188,177,181,195,196,162,174,179,206,199,198,197,166,189,187,202]
 var complete821=replacement821.size()==expected821.size()
 for id821 in expected821:
  if not replacement821.has("item_"+str(id821)): complete821=false
 if complete821: painted_pack814.merge(replacement821,true)
 else: push_error("SOL 821 item image set incomplete.")
 # Tier-appropriate art overrides only the requested sixteen IDs.
 var replacement824:Dictionary={}
 for part824 in range(4):
  var path824="res://assets/item_icons_fix825_%d.json"%part824
  if not FileAccess.file_exists(path824): continue
  var batch824=JSON.parse_string(FileAccess.get_file_as_string(path824))
  if batch824 is Dictionary: replacement824.merge(batch824,true)
 var expected824=[105,131,128,150,192,141,211,140,109,153,154,155,156,160,161,185]
 var complete824=replacement824.size()==expected824.size()
 for id824 in expected824:
  if not replacement824.has("item_"+str(id824)): complete824=false
 if complete824: painted_pack814.merge(replacement824,true)
 else: push_error("SOL 825 item art corrections incomplete.")
 var icons911=JSON.parse_string(FileAccess.get_file_as_string("res://assets/shop911.json"))
 if icons911 is Dictionary: painted_pack814.merge(icons911,true)
 var extra951=JSON.parse_string(FileAccess.get_file_as_string("res://assets/gear951.json"))
 if extra951 is Dictionary: painted_pack814.merge(extra951,true)
 var ap975=JSON.parse_string(FileAccess.get_file_as_string("res://assets/ap975.json"))
 if ap975 is Dictionary: painted_pack814.merge(ap975,true)
 for n in 3:
  var gear976=JSON.parse_string(FileAccess.get_file_as_string("res://assets/gear976_"+str(n)+".json"))
  if gear976 is Dictionary: painted_pack814.merge(gear976,true)
 for n in 2:
  var mana_icons977=JSON.parse_string(FileAccess.get_file_as_string("res://assets/mana977_"+str(n)+".json"))
  if mana_icons977 is Dictionary: painted_pack814.merge(mana_icons977,true)
 var kane_icons=JSON.parse_string(FileAccess.get_file_as_string("res://assets/kane912.json"))
 if kane_icons is Dictionary: painted_pack814.merge(kane_icons,true)
 painted_cache814.clear()
 super._ready()
 init_items946()
 for row in NEW89+POTION89: v71_catalog[row[0]]=row.slice(1)
 for id in range(230,234):
  v71_catalog[id]=["체력 물약",50*item_charges89(id),{},"potion_hp89",[],5]
 for id in range(240,244):
  v71_catalog[id]=["마나 물약",50*item_charges89(id),{},"potion_mp89",[],5]
 for id in [224,225]:
  v71_catalog[id]=["충전형 물약",150,{},"potion_refill89",[],5]
 install_recipes911()
 var renames976={101:"봉인의 양피지",162:"태양의 월도",191:"별술사의 주머니",125:"호박빛 심장충",181:"백자의 까마귀탈",148:"푸른 덩굴관",212:"왕실의 망원경",165:"녹빛 모래시계",169:"빙설의 안내등",202:"심연의 용란",200:"태양 원형방패",163:"붉은 화살통",188:"비취의 피리",197:"파쇄의 닻",207:"청해의 깃펜",150:"새벽의 하프",184:"청금의 풍뎅이",251:"흑요석 사슬추",103:"철사슬 견갑",143:"호박석 자력장갑",129:"녹림의 활",121:"남보라 파편창",157:"심해의 소라봉",187:"홍염의 천체의",177:"백사의 단검",178:"밤유리 낫",213:"거인의 중쇠뇌",260:"순풍 깃망토",190:"자운의 향로",261:"공허의 포획구"}
 for id in renames976:
  if v71_catalog.has(id): v71_catalog[id][0]=renames976[id]
 var atlas_image=Image.new()
 var raw=Marshalls.base64_to_raw(FileAccess.get_file_as_string("res://assets/item_icons_painted812.b64").strip_edges())
 if atlas_image.load_webp_from_buffer(raw)==OK and atlas_image.get_size()==Vector2i(320,128):
  painted90=ImageTexture.create_from_image(atlas_image)
 art_cache89.clear()
 v71_shop_sig=""

func item_ids73()->Array:
 var ids=super.item_ids73()
 for row in NEW89+POTION89+PARTS911+GEAR951:
  if row[0] in [272,273,274]: continue
  if v71_catalog.has(row[0]) and not row[0] in ids: ids.append(row[0])
 ids.sort_custom(func(a,b): return item_spec(a)[1]<item_spec(b)[1] if item_spec(a)[1]!=item_spec(b)[1] else a<b)
 return ids

func potion_base89(id:int)->int:
 if id==220 or id>=230 and id<=233: return 220
 if id==222 or id>=240 and id<=243: return 222
 if id in [221,224,225]: return 221
 return -1

func potion_id89(base:int,count:int)->int:
 if count<=0: return 225 if base==221 else -1
 if base==221: return 221 if count>=2 else 224
 if count==1: return base
 return (228 if base==220 else 238)+clampi(count,2,5)

func potion_slot89(u:Dictionary,base:int)->int:
 var bag=inv(u)
 for i in range(bag.size()):
  if potion_base89(bag[i])==base: return i
 return -1

func painted_art814(key:String)->Texture2D:
 if painted_cache814.has(key): return painted_cache814[key]
 if not painted_pack814.has(key): return null
 var im=Image.new()
 if im.load_webp_from_buffer(Marshalls.base64_to_raw(str(painted_pack814[key])))!=OK: return null
 var tex=ImageTexture.create_from_image(im)
 painted_cache814[key]=tex
 return tex

func item_art(id:int)->Texture2D:
 var base=potion_base89(id)
 var art_id=base if base>=0 else id
 var key=str(art_id)
 var fresh=painted_art814("item_"+key)
 if fresh!=null: return fresh
 if art_cache89.has(key): return art_cache89[key]
 var index=PAINTED_IDS90.find(art_id)
 # Prefer the original 128-pixel painted artwork for existing equipment.
 if art_id<210: return super.item_art(id)
 if index>=0 and painted90!=null:
  var tile=AtlasTexture.new()
  tile.atlas=painted90
  tile.region=Rect2((index%5)*64,floori(float(index)/5.0)*64,64,64)
  tile.filter_clip=true
  tile.margin=Rect2(0,0,0,0)
  art_cache89[key]=tile
  return tile
 return super.item_art(id)

func item_details(id:int)->String:
 var base=potion_base89(id)
 if base<0: return super.item_details(id)
 var a=item_spec(id)
 var count=item_charges89(id)
 var detail=""
 if base==220: detail="10초에 걸쳐 체력을 총 120 회복합니다.\n소모 후 사라집니다. 한 슬롯에 최대 5개."
 elif base==222: detail="10초에 걸쳐 마나를 총 100 회복합니다.\n소모 후 사라집니다. 한 슬롯에 최대 5개."
 else: detail="1회 사용 시 10초간 체력 100 회복.\n최대 2회 충전. 기지 복귀 또는 부활 시 충전됩니다."
 return "%s  ·  %d G\n능력치\n소모품  /  보유 %d회\n\n고유 사용 효과\n%s"%[a[0],a[1],count,detail]

func short_stats75(id:int)->String:
 var base=potion_base89(id)
 if base==220: return "10초간 체력 120 회복"
 if base==222: return "10초간 마나 100 회복"
 if base==221: return "10초간 체력 100 회복 · 최대 2회 충전"
 return super.short_stats75(id)

func quote_item(u:Dictionary,id:int)->Dictionary:
 if id in MANA_FAMILY977:
  var q=super.quote_item(u,id)
  var held=mana_item977(u)
  if u.get("hero",-1)==0 or id>=272 or (held>=0 and (held!=268 or id==268)): q.ok=false
  if held==268 and id in [269,270,271] and not inv(u).find(268) in q.used: q.ok=false
  return q
 if not id in [220,221,222]: return super.quote_item(u,id)
 var slot=potion_slot89(u,id)
 var ok=inv(u).has(-1)
 if slot>=0: ok=id!=221 and item_charges89(inv(u)[slot])<5
 return {"ok":ok,"price":int(item_spec(id)[1]),"used":[]}

func purchase(u:Dictionary,id:int)->bool:
 if id in MANA_FAMILY977:
  if not quote_item(u,id).ok: return false
  if not super.purchase(u,id): return false
  mana_awaken977(u)
  return true
 if not id in [220,221,222]: return super.purchase(u,id)
 if not shop_allowed(u): return false
 var q=quote_item(u,id)
 if not q.ok or u.gold<q.price: return false
 var bag=inv(u)
 var slot=potion_slot89(u,id)
 if slot<0:
  slot=bag.find(-1)
  if slot<0: return false
  bag[slot]=id
  u.item_cd[slot]=0.0
 else:
  bag[slot]=potion_id89(id,item_charges89(bag[slot])+1)
 u.inventory=bag; u.gold-=q.price
 if u.id==local_id: sound("buy")
 return true

func sell_item(u:Dictionary,i:int):
 var before=mana_item977(u)
 super.sell_item(u,i)
 if before>=0 and mana_item977(u)<0:
  u.mana_stack977=0
  u.mana_next977=-1.
  u.mana_hit_until977=-1.

func purchase_path75(u:Dictionary,id:int):
 if id in MANA_FAMILY977 and not quote_item(u,id).ok: return
 super.purchase_path75(u,id)

func can_purchase_path75(u:Dictionary,id:int)->bool:
 if id in MANA_FAMILY977 and not quote_item(u,id).ok: return false
 return super.can_purchase_path75(u,id)

func item_active(u:Dictionary,i:int):
 if i<0 or i>=6 or u.dead or u.item_cd[i]>0 or u.get("stasis83_until",0.0)>match_time: return
 var id=int(inv(u)[i])
 var base=potion_base89(id)
 if base<0:
  super.item_active(u,i)
  return
 var charges=item_charges89(id)
 if charges<=0: return
 if base==222:
  if u.mp>=u.maxmp-1 or float(u.get("pot_mana89",0.0))>0.0: return
  u.pot_mana89=10.0
 else:
  if u.hp>=u.maxhp-1 or float(u.get("pot_heal89",0.0))>0.0: return
  u.pot_heal89=10.0
  u.pot_rate89=10.0 if base==221 else 12.0
 u.inventory[i]=potion_id89(base,charges-1)
 item_flash917(u,"pot"+str(base))
 u.item_cd[i]=1.0 if u.inventory[i]>=0 else 0.0
 u.shop_undo86=[]
 effect(u.pos,.8,Color("88bce9") if base==222 else Color("82d6a0"),.5)
 emit_fx81("heal",u.pos,2)
 if u.id==local_id: v71_shop_sig=""

func refill89(u:Dictionary):
 var i=potion_slot89(u,221)
 if i>=0 and inv(u)[i]!=221:
  u.inventory[i]=221
  u.item_cd[i]=0.0
  u.shop_undo86=[]

func respawn(u:Dictionary):
 super.respawn(u)
 refill89(u)
 u.pot_heal89=0.0; u.pot_mana89=0.0

func simulate(dt:float):
 super.simulate(dt)
 for u in units.values():
  if u.kind!="hero" or u.get("practice_dummy87",false): continue
  if u.dead:
   u.pot_heal89=0.0; u.pot_mana89=0.0
   continue
  var inside=in_base(u)
  if inside and not u.get("pot_was_base89",false): refill89(u)
  u.pot_was_base89=inside
  if practice_mode87 and practice_cooldowns87 and u.id==local_id: refill89(u)
  var heal_time=minf(dt,float(u.get("pot_heal89",0.0)))
  if heal_time>0:
   heal(u,heal_time*float(u.get("pot_rate89",12.0)))
   u.pot_heal89=maxf(0.0,float(u.pot_heal89)-heal_time)
  var mana_time=minf(dt,float(u.get("pot_mana89",0.0)))
  if mana_time>0:
   u.mp=minf(u.maxmp,u.mp+mana_time*10.0)
   u.pot_mana89=maxf(0.0,float(u.pot_mana89)-mana_time)
  var prev:Vector3=u.get("charge_pos89",u.pos)
  if "charged89" in u.get("v71_effects",[]):
   u.charge89=minf(100.0,float(u.get("charge89",0.0))+minf(2.0,prev.distance_to(u.pos))*5.0)
  else: u.charge89=0.0
  u.charge_pos89=u.pos

var item_counts946:Array=[]
const ACTIVE946=["barrier","sprint","heal","blink","stasis","groupward83","teamrush83","cleanse83","teamheal76","ringcut986","capacitor986","jadeclock986","moonlamp986"]

func badge946(parent:Button,top:bool)->Label:
 var badge=hud_label(parent,"",11)
 badge.name="SlotKey946" if top else "Quantity946"
 badge.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT if top else Control.PRESET_BOTTOM_RIGHT)
 badge.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 badge.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 badge.add_theme_constant_override("outline_size",2)
 badge.add_theme_color_override("font_outline_color",Color("060b14"))
 var bg=StyleBoxFlat.new()
 bg.bg_color=Color("071522ed") if top else Color("07392df5")
 bg.set_corner_radius_all(3)
 badge.add_theme_stylebox_override("normal",bg)
 badge.clip_text=true
 badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
 badge.offset_left=1 if top else -17
 badge.offset_right=15 if top else -1
 badge.offset_top=1 if top else -21
 badge.offset_bottom=18 if top else -1
 return badge

func init_items946():
 for i in 6:
  var b=item_buttons[i]
  var key=compact_items_keys[i]
  key.hide()
  key.queue_free()
  compact_items_keys[i]=badge946(b,true)
  var count=badge946(b,false)
  corner959(count)
  count.hide()
  item_counts946.append(count)
  var cd=compact_items_cd[i]
  cd.add_theme_font_size_override("font_size",13)
  cd.add_theme_color_override("font_outline_color",Color("05080c"))
  cd.add_theme_constant_override("outline_size",3)
  cd.offset_top=-1
  cd.offset_bottom=-1
  b.move_child(cd,-1)

const TARGET959={"pulse951":30.,"hammer951":7.,"sunder821":8.,"opening83":10.,"ember83":5.,"frost76":6.,"furnace821":6.}
var totals959={}
var owner959=-1

func remaining946(u:Dictionary,i:int,ef:String,base:int)->float:
 var cd=float(u.item_cd[i])
 if base>=0:
  return maxf(cd,float(u.get("pot_mana89" if base==222 else "pot_heal89",0.)))
 if ef.is_empty() or ef in ACTIVE946: return cd
 var key="item76_"+ef.trim_suffix("76")
 if ef=="luden": key="luden_ready71"
 if ef=="maw821": key="item76_lifeline821"
 if ef in TARGET959:
  var target=int(u.get("target",0))
  if not units.has(target) or units[target].kind!="hero" or units[target].dead:
   return maxf(cd,float(u.get("item_last958_"+ef.trim_suffix("76"),0.))-match_time)
  key+=("" if ef=="frost76" else "_")+str(target)
 return maxf(cd,float(u.get(key,0.))-match_time)

func update_hud():
 super.update_hud()
 if not units.has(local_id) or item_counts946.size()!=6: return
 var u=units[local_id]
 var bag=inv(u)
 if owner959!=u.id:
  owner959=u.id
  totals959.clear()
 for i in 6:
  var id=int(bag[i])
  var count=item_charges89(id)
  var base=potion_base89(id)
  var ef=str(item_spec(id)[3]) if id>=0 else ""
  var active=base>=0 or ef in ACTIVE946
  var remaining=remaining946(u,i,ef,base) if id>=0 and not ef in TARGET959 and not ef in ["focus821","clockblade986"] else 0.
  var key=compact_items_keys[i]
  var qty=item_counts946[i]
  var cd=compact_items_cd[i]
  var shade=compact_items_shade[i]
  var hotkey=key_name(i+6)
  if key.text!=hotkey:
   key.text=hotkey
   key.offset_right=15 if hotkey.length()==1 else 36
   key.add_theme_font_size_override("font_size",11 if hotkey.length()==1 else 9)
  key.modulate=Color("ffda81") if active else Color("c3ccd8b0")
  var stack=stacks958(u,ef)
  var lower=count>=0 or stack!=""
  qty.visible=lower
  if id in MANA_FAMILY977:
   if id==268 and int(u.get("mana_stack977",0))>=300: item_buttons[i].icon=painted_art814("item_275")
   qty.offset_left=-23
   qty.add_theme_font_size_override("font_size",9)
  else:
   qty.offset_left=-17
   qty.add_theme_font_size_override("font_size",11)
  if lower:
   qty.text=str(count) if count>=0 else stack
   qty.modulate=Color("ffe297") if count<0 else (Color("ff9187") if count==0 else Color("baffdc"))
  var disabled=count==0 or (active and u.dead)
  var timer_id=base if base>=0 else id
  var fraction=0.
  if remaining>0.:
   var timer=totals959.get(timer_id,Vector2.ZERO)
   if remaining>timer.y+.06 or timer.x<=0.: timer.x=remaining
   timer.y=remaining
   totals959[timer_id]=timer
   fraction=clampf(remaining/timer.x,0.,1.)
  else:
   totals959.erase(timer_id)
  shade.visible=disabled or remaining>0.
  if shade.visible and shade.material:
   shade.material.set_shader_parameter("fraction",fraction)
   shade.material.set_shader_parameter("disabled_mask",1. if disabled else 0.)
  cd.text=str(ceili(remaining)) if remaining>0. else ""

func recommended73(hero:int)->Array:
 if hero in [1,10]: return [140,154,182,164,194,174,141,151,176,204]
 if hero in [3,9]: return [144,153,187,145,157,146,152,202,191]
 if hero==2: return [166,155,197,189,149,200,147,201,148]
 if hero==6: return [166,155,189,167,149,200,147,201,148]
 if hero==5: return [203,160,144,190,169,150,187,170,207,171]
 if hero==11: return [203,160,187,207,169,190,144,150,171,170]
 if hero in [4,8]: return [195,185,179,177,162,181,183,194]
 return [196,155,197,198,167,199,180,183,188]

func context_recommend89(u:Dictionary)->Array:
 var tanks=0; var magic=0; var assassins=0; var sustain=0; var shields=0
 for v in units.values():
  if v.kind!="hero" or v.team==u.team or v.get("practice_dummy87",false): continue
  if v.hero in [2,6,7] or v.armor>=110 or v.maxhp>=3200: tanks+=1
  if v.hero in [3,5,9,11] or v.ap>=100: magic+=1
  if v.hero in [4,8]: assassins+=1
  if v.hero in [5,7,11] or v.lifesteal>=.10: sustain+=1
  if v.hero in [2,6,11] or v.shield>0: shields+=1
 var bag=inv(u)
 var boot=START938.boots(self,u)
 var key=str([u.hero,u.get("role951",""),bag,tanks,magic,assassins,sustain,shields,boot[0],int(u.gold)])
 if key==suggest_key945: return suggest_rows945
 suggest_key945=key
 var plan=[]
 if u.hero!=0 and (mana_item977(u)==268 or u.hero in [3,9]):
  var mana_goal=270 if u.hero in [3,5,9,11] else (271 if u.get("role951","")=="탱커" or u.hero in [2,6] else 269)
  plan.append([mana_goal,"마나 성장형 장비"])
 if u.hero in [1,10]:
  if tanks>=2: plan.append([213,"상대 전열 체력이 높음"]); plan.append([176,"상대 방어력 관통"])
  if assassins>=1: plan.append([174,"암살자 대비 생명선"])
  if magic>=2: plan.append([183,"마법 폭딜 대비 생명선"])
  if sustain>=2: plan.append([151,"상대 치유 감소"])
  if shields>=2: plan.append([177,"보호막 대응"])
  plan.append_array([[140,"치명타 피해 강화"],[182,"한타 다중 사격"],[164,"세 번째 평타 폭발"],[204,"적중 효과와 연사"],[194,"저체력 처형"],[212,"안전한 사거리 확보"],[141,"체력 비례 피해"]])
 elif u.hero in [3,9]:
  if shields>=2: plan.append([262,"보호막 대응"])
  plan.append([259,"고체력 전열 대응"] if tanks>=2 else ([254,"진입 차단"] if assassins else [261,"장거리 견제"]))
  if tanks>=2: plan.append([157,"마법 저항력 관통"])
  if assassins>=1: plan.append([146,"폭딜 회피용 정적"])
  if sustain>=2: plan.append([152,"상대 치유 감소"])
  plan.append_array([[144,"스킬 피해·마나"],[145,"주문력 증폭"],[187,"전열 지속 피해"],[153,"마법 관통 보강"]])
 elif u.hero==0:
  if tanks>=2: plan.append([176,"높은 방어력 대응"])
  if shields>=2: plan.append([177,"보호막 대응"])
  if magic>=2: plan.append([183,"마법 폭딜 대응"])
  if sustain>=2: plan.append([180,"브루저 치유 감소"])
  plan.append_array([[196,"방어력 파쇄"],[198,"연속 스킬 강화"],[179,"교전 보호막"],[197,"첫 타격 회복"],[195,"처치 성장"]])
 elif u.hero in [2,6,7]:
  if tanks>=2: plan.append([267,"다수 적 교전"])
  if magic>=2: plan.append([149,"마법 피해 대비"])
  if assassins>=1: plan.append([200,"치명타 피해 대응"])
  if sustain>=2: plan.append([147,"반격 치유 감소"])
  if tanks>=2 and u.hero in [0,7]: plan.append([167,"전열 광역 타격"])
  if u.hero==2: plan.append([197,"찌르기 강화·첫 타격 회복"])
  if u.hero==6: plan.append([167,"체력 기반 광역 평타"])
  for id in super.recommended73(u.hero): plan.append([id,"전열 유지력 강화"])
 elif u.hero in [5,11]:
  plan.append([263 if assassins else 264,"아군 보호 강화"])
  if assassins>=1: plan.append([169,"아군 폭딜 보호"])
  if magic>=2: plan.append([190,"상태 이상 해제"])
  plan.append([187,"전열에 지속 피해"] if tanks>=2 or u.hero==11 else [144,"햇살 견제·마나 확보"])
  plan.append_array([[150,"아군 광역 회복"],[171,"교전 이동 속도"],[203,"아군 보조 강화"],[170,"마나·마법 저항"],[160,"스킬 가속"]])
 else:
  if shields>=2: plan.append([177,"상대 보호막 대응"])
  if tanks>=2: plan.append([176,"높은 방어력 대응"])
  if magic>=2: plan.append([181,"마법 피해 대비"])
  for id in super.recommended73(u.hero): plan.append([id,"물리 폭딜 핵심"])
 for id in [142,181,188,196,198,201,202,203,215]:
  if item_spec(id)[5] in ([0,3] if u.hero in [0,1,4,7,8,10] else ([1,5] if u.hero in [3,5,9,11] else [2])): plan.append([id,"역할에 맞는 완성 장비"])
 var assigned=u.get("role951","")
 if u.hero in [2,6]: plan.push_front([250,"장기 교전·최대 체력 성장"])
 if u.hero in [5,11]: plan.push_front([252,"견제와 아군 회복"])
 if u.hero in [0,4,8]: plan.push_front([253,"첫 스킬 폭딜"])
 if u.hero in [0,2,7]:
  var option=[251,"추가 체력 기반 연속 타격"]
  if assigned=="전사" or u.hero==7: plan.push_front(option)
  else: plan.insert(1,option)
 var priorities={}
 var reasons={}
 var has_boot=false
 var crit=0.
 var held_effects=[]
 for held in bag:
  if held<0: continue
  var owned=item_spec(held)
  if owned.is_empty(): continue
  if owned[5]==4 and held!=109: has_boot=true
  if item_tier89(held)==2:
   crit+=owned[2].get("crit",0.)
   if held in [147,151,152,180]: held_effects.append("wound")
   if held in [174,183]: held_effects.append("shield")
 for i in plan.size():
  var id=int(plan[i][0])
  if priorities.has(id): continue
  priorities[id]=maxi(5,45-3*i)
  reasons[id]=plan[i][1]
 var role=role_build951(u)
 for i in role.size():
  var id=int(role[i])
  priorities[id]=priorities.get(id,0)+maxi(4,24-2*i)
  if not reasons.has(id): reasons[id]="핵심 장비"
 # Prefer a continuation of an acquired item over a fresh unrelated core.
 var links={
  0:[196,198,197,179,162,177,188,183,180],1:[140,182,164,176,174,141,213,211],
  2:[166,197 if u.hero==2 else 167,189,149,200,201,147],3:[144,145,157,146,187,202],
  4:[195,179,162,181,194,177],5:[203,187 if tanks>=2 or u.hero==11 else 144,169,190,150,207],
  7:[197,196,198,167,183,180,188,199]
 }
 var group={10:1,6:2,9:3,8:4,11:5}.get(u.hero,u.hero)
 var route=links[group]
 if assigned=="암살자" and u.hero==0: route=[253,179,177,162,198,181]
 if assigned=="전사" and u.hero in [0,2,7]: route=[251,196,197,198,166,149]
 if assigned=="탱커": route=[166,250,189,149,200,147]
 if assigned=="서포터": route=[203,252,169,190,150,207]
 # Newly added equipment participates in role recommendations and recipe suggestions.
 if group==0: route.append_array([280,281,282])
 elif group==1: route.append_array([283,284])
 elif group==2: route.append_array([285,286])
 elif group==3: route.append_array([290,291])
 elif group==4: route.append_array([280,281,282])
 elif group==5: route.append_array([288,289])
 elif group==7: route.append(287)
 var synergy={
  280:[281,282,177],281:[280,282,177],283:[140,284,182],284:[283,140,174],285:[286,189,149],286:[285,250,149],287:[196,198,197],288:[289,203,252],289:[288,150,203],290:[291,145,187],291:[290,145,202],
  211:[140,182,176],141:[164,204,182],164:[204,141,213],204:[164,141,213],
  182:[140,164,176],140:[182,176,174],213:[164,141,204],212:[140,194],
  194:[140,176,182],216:[140,182,176],210:[140,182,176],163:[140,182,176],
  262:[145,157,146],263:[264,169,150],264:[263,170,207],265:[179,177,162],266:[267,250,149],267:[266,166,149],
  254:[187,255,145],255:[259,202,145],256:[261,145,157],257:[258,145,157],
  258:[257,145,146],259:[157,187,255],260:[254,145,157],261:[256,145,157],
  144:[145,157,146],187:[157,145,202],145:[157,146,187],
  250:[166,149,200],251:[196,197,198],252:[203,169,190],253:[179,177,162],
  203:[187 if tanks>=2 or u.hero==11 else 144,169,190],169:[150,203,171],166:[197 if u.hero==2 else 167,189,149],189:[149,166,200],
  196:[198,197,179],198:[197,196,183],197:[196,198,183],179:[195,162,181],
  195:[179,162,177],162:[195,179,181]
 }
 for i in route.size():
  var id=route[i]
  priorities[id]=priorities.get(id,0)+maxi(3,25-4*i)
  if not reasons.has(id): reasons[id]="역할별 핵심 장비"
 for held in bag:
  if not synergy.has(held): continue
  for i in synergy[held].size():
   var goal=synergy[held][i]
   if group!=1 and not goal in route and not goal in role: continue
   priorities[goal]=priorities.get(goal,0)+[85,55,32][i]
   reasons[goal]=str(item_spec(held)[0])+" 연계"
 var preferred={
  0:{121:[162,177],122:[196,198],131:[180]},1:{120:[141,211],119:[164,213],131:[151]},
  2:{125:[189,200],115:[147]},3:{124:[144,191],123:[187,165],130:[152]},
  4:{121:[162,177],122:[179,162]},5:{125:[203,150],117:[202,152],123:[203,190]},
  7:{120:[188,142],122:[197,196]}
 }
 if mana_item977(u)==268:
  var next=270 if u.hero in [3,5,9,11] else (271 if u.get("role951","")=="탱커" or u.hero in [2,6] else 269)
  priorities[next]=priorities.get(next,0)+220
  reasons[next]="축적 마나 유지 · 상위 조합"
 var ranked=[]
 for id in v71_catalog:
  if id<140 or id in bag or item_tier89(id)!=2: continue
  var spec=item_spec(id)
  if crit>=.999 and spec[2].get("crit",0.)>0: continue
  if "wound" in held_effects and id in [147,151,152,180]: continue
  if "shield" in held_effects and id in [174,183]: continue
  var q=quote_item(u,id)
  if not q.ok: continue
  var score=int(priorities.get(id,0))
  var strongest=-1
  var value=0
  for idx in q.used:
   var part=bag[idx]
   if item_spec(part)[1]>value:
    strongest=part
    value=item_spec(part)[1]
  if score==0 and (strongest<0 or item_tier89(strongest)!=1): continue
  var reason=reasons.get(id,"조합 장비")
  if strongest>=0:
   score+=250+int((spec[1]-q.price)/10.)
   if item_tier89(strongest)==1:
    score+=230
    var targets=preferred[group].get(strongest,[])
    if id in targets: score+=145-40*targets.find(id)
   reason=str(item_spec(strongest)[0])+" 조합"
  if q.price<=u.gold: score+=12
  ranked.append([id,reason,score])
 ranked.sort_custom(func(a,b):return a[2]>b[2] if a[2]!=b[2] else a[0]<b[0])
 var rows=[]
 if not has_boot:
  if not 109 in bag and quote_item(u,boot[0]).price>u.gold: boot=[109,"이동 속도 · 장화 시작"]
  if not quote_item(u,boot[0]).ok: boot=[]
 else: boot=[]
 for entry in ranked:
  if rows.size()>=3-(0 if boot.is_empty() else 1): break
  rows.append([entry[0],entry[1]])
 if not boot.is_empty(): rows.append(boot)
 for row in rows:
  var goal=int(row[0])
  var price=quote_item(u,goal).price
  if price<=u.gold:
   row[1]+="\n골드 충족"
   continue
  var next_id=-1
  var needed=price
  for child in candidates75(u,goal):
   var cost=quote_item(u,child)
   if not cost.ok: continue
   if cost.price<=u.gold:
    next_id=child
    needed=cost.price
    break
   if cost.price<needed:
    needed=cost.price
    next_id=child
  var title=str(item_spec(next_id)[0]) if next_id>=0 else "완성"
  row[1]+="\n"+("구매 가능 " if needed<=u.gold else "다음 ")+title+" %d G"%needed
 suggest_rows945=rows
 return rows

var suggest_key945=""
var suggest_rows945=[]
