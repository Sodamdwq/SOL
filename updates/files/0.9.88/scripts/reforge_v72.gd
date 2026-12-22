extends "res://scripts/aram_v71.gd"

var art72={}
var setup_slots72=[]
var ground_shader72:Shader
const MINIONS72=["melee","caster","siege"]
const CORE72=[
 [100,"회색 강철검",360,{"ad":11},"",[],0],[101,"새벽의 룬판",420,{"ap":19},"",[],1],[102,"산호 심장",390,{"maxhp":135},"",[],2],[103,"철사슬 견갑",330,{"armor":13},"",[],2],[104,"유리비늘 부적",380,{"mr":16},"",[],2],[105,"제비 깃 단도",290,{"as":.12},"",[],3],[106,"청류 결정",370,{"maxmp":180},"",[],5],[107,"별금 파편",540,{"crit":.13},"",[],3],[108,"태엽 룬",280,{"haste":6},"",[],5],[109,"길잡이 장화",320,{"speed":.29},"",[],4],[110,"황동 도끼",790,{"ad":23},"",[100],0],[111,"별무리 지팡이",810,{"ap":38},"",[101],1],
 [120,"핏빛 갈고리",980,{"ad":18,"lifesteal":.06},"",[100,102],0],[121,"검은 송곳",1080,{"ad":23,"armor_pen":7},"",[110],0],[122,"진동 철퇴",1180,{"ad":19,"haste":14},"",[100,108],0],[123,"황혼의 서판",990,{"ap":27,"haste":12},"",[101,108],1],[124,"푸른 해류 보주",1250,{"ap":31,"maxmp":330,"haste":7},"",[101,106,108],1],[125,"심장박동 부적",920,{"maxhp":205,"haste":9},"",[102,108],2],[126,"왕실 흉갑",870,{"armor":34,"maxhp":60},"",[103,102],2],[127,"서리 비늘 망토",900,{"mr":32,"maxmp":90},"",[104,106],2],[128,"낙뢰의 쌍날",1320,{"as":.23,"crit":.15},"",[105,107],3],[129,"바람살 활",830,{"as":.23,"ad":5},"",[105,100],3],[130,"독안개 렌즈",930,{"ap":24,"magic_pen":5},"wound",[101],1],[131,"흑화의 낫",870,{"ad":19},"wound",[100],0],
 [140,"여명의 단죄검",3150,{"ad":58,"crit":.22},"crit_amp",[110,128],0],[141,"혈맥을 꿰는 창",3040,{"ad":34,"as":.22,"lifesteal":.08},"onhit_hp",[120,129],3],[142,"적월의 반지",3080,{"ad":53,"lifesteal":.13,"maxhp":140},"",[120,110,102],0],[143,"폭풍 유도장갑",2670,{"as":.29,"mr":34},"magic_hit",[129,127],3],[144,"은하의 심층핵",2880,{"ap":68,"maxmp":420,"haste":12},"luden",[124,123],1],[145,"성운의 왕관",3390,{"ap":105,"magic_pen":5},"ap_amp",[111,123],1],[146,"정적의 회중시계",2980,{"ap":66,"armor":35,"haste":8},"stasis",[123,126],1],[147,"가시산호 갑옷",2590,{"maxhp":250,"armor":48},"reflect",[126,125],2],[148,"거목의 맥박",3100,{"maxhp":710,"mr":15},"regen",[125,102,104],2],[149,"연무의 수호복",2670,{"maxhp":310,"mr":40,"haste":8},"heal_amp",[127,125],2],[150,"새벽 종소리",2240,{"maxhp":170,"ap":24,"maxmp":160,"haste":14},"heal",[123,106,102],5],[151,"철갑을 찢는 월도",2860,{"ad":40,"armor_pen":17,"crit":.16},"wound",[121,107,131],0],[152,"독성 성운구",2700,{"ap":61,"maxhp":210,"haste":12},"wound",[130,125,101],1],[153,"룬각 장화",1080,{"speed":.56,"magic_pen":8},"",[109,101],4],[154,"질풍 깃신",1130,{"speed":.57,"as":.20},"",[109,105],4],[155,"성벽 군화",1140,{"speed":.49,"armor":21,"maxhp":45},"",[109,103],4],[156,"빙하 순례화",1180,{"speed":.52,"mr":23,"haste":4},"",[109,104],4],[157,"심해의 균열봉",2910,{"ap":74,"magic_pen":22},"",[111,130],1],
 [160,"황동 기동화",1090,{"speed":.62,"haste":8},"",[109,108],4],[161,"산들바람 구두",1040,{"speed":.66,"maxmp":85},"",[109,106],4],[162,"일식의 투창",2780,{"ad":47,"armor_pen":15,"haste":10},"",[121,122],0],[163,"별조각 활",2710,{"ad":24,"as":.33,"crit":.22},"",[128,129],3],[164,"유성 추적기",2850,{"as":.36,"crit":.18},"chain",[128,129],3],[165,"침묵의 모래시계",2840,{"ap":63,"magic_pen":18,"haste":10},"",[130,123],1],[166,"백야의 성채",2850,{"maxhp":370,"armor":42,"mr":22},"",[126,127,102],2],[167,"용암의 심장",2860,{"maxhp":540,"ad":22,"haste":8},"",[125,110],2],[168,"푸른 시간의 병",2460,{"maxmp":510,"ap":43,"haste":19},"",[124,123],5],[169,"수호자의 등불",2140,{"maxhp":220,"ap":24,"haste":14},"barrier",[125,123],5],[170,"꽃비의 성배",2280,{"ap":33,"maxmp":250,"mr":18},"heal",[124,104],5],[171,"흐르는 별의 나침반",2410,{"ap":39,"speed":.24,"haste":17},"sprint",[123,108],5]]
const FAMILIES72=[
 ["달빛","검은철","잿빛","적동","백야","서광","황금","밤까마귀","흑요석","유성","청염","빙월","은하","홍련","폭풍","태양"],
 ["정령","청금","성운","별무리","천문","안개","푸른달","꿈결","심연","자색별","여명","빙정","유리별","밤하늘","황혼","극광"],
 ["산호","강철","현무암","수정","은빛","백금","얼음","사철","무쇠","북극","거목","흑운","검은산","용암","청동","영구빙"],
 ["매","제비","번개","질풍","여우","사냥꾼","갈매기","별비","흰늑대","바람칼","용오름","전광","혜성","날개","천둥","혜풍"],
 ["여행자","등대지기","설원","모래길","새벽길","황야","숲길","순례자","돌길","파도","별길","빙벽","빛길","회오리","산책자","밤길"],
 ["이슬","별꽃","푸른샘","은방울","나비","노을","초승달","바다","하늘","백련","봄비","새벽별","등불","자운","맑은별","새잎"]]
const OBJECT72=[["세검","장창","도끼","월도"],["마도서","보주","룬봉","왕관"],["방패","갑옷","투구","심장"],["활","단검","건틀릿","쌍날"],["장화","신발","구두","군화"],["성배","등불","목걸이","부적"]]

func _ready():
 for a in CORE72: v71_catalog[a[0]]=a.slice(1)
 for id in range(96):
  var f=id/16; var j=id%16; var tier=j/4; var variant=j%4
  var name=FAMILIES72[f][j]+" "+OBJECT72[f][variant]; var stats={}; var price=0; var parts=[]; var ef=""
  match f:
   0: stats={"ad":16+9*tier+variant*2}; if variant==1: stats.armor_pen=3+3*tier
   1: stats={"ap":25+14*tier+variant*3}; if variant==2: stats.magic_pen=3+3*tier
   2: stats={"maxhp":100+100*tier} if variant==3 else {"armor":12+9*tier,"maxhp":45+48*tier} if variant!=2 else {"mr":14+10*tier,"maxhp":50+45*tier}
   3: stats={"as":.13+.065*tier}; if variant%2==0: stats.crit=.07+.04*tier
   4: stats={"speed":.32+.065*tier}; if variant==1: stats.armor=6+4*tier
   5: stats={"maxmp":90+65*tier,"ap":12+8*tier,"haste":4+3*tier}; if variant==1: stats.maxhp=70+50*tier
  var base=[100,101,102,105,109,106][f]; var mid=[122,123,125,129,109,124][f]
  if f==2 and variant!=3: base=104 if variant==2 else 103; mid=127 if variant==2 else 126
  if f==4: price=600+tier*230+variant*35; parts=[109] if tier==0 else [109, [108,103,104,105][variant]]
  else:
   price=750+tier*640+variant*85; parts=[base] if tier==0 else ([base,108] if tier==1 else [mid,base] if tier==2 else [mid,base,102 if f==2 else 108])
  v71_catalog[id]=[name,price,stats,ef,parts,f]
 super._ready()

func item_spec(id:int)->Array:
 if v71_catalog.has(id): return v71_catalog[id]
 return super.item_spec(id)

func recalc(u:Dictionary,full:bool=false):
 super.recalc(u,full)
 if "ap_amp" in u.get("v71_effects",[]): u.ap=u.ap/1.30*1.18
 u["as"]=minf(u["as"],2.25); u.haste=minf(u.haste,90); u.armor_pen=minf(u.armor_pen,36); u.magic_pen=minf(u.magic_pen,36); u.lifesteal=minf(u.lifesteal,.25)

func icon72(key:String,shape:int,c:Color,accent:Color,variant:int)->Texture2D:
 if art72.has(key): return art72[key]
 var x=c.to_html(false); var y=accent.to_html(false)
 var path=["M15 79L65 21 83 12 74 33 24 83Z M12 65L35 88 28 94 6 72Z","M25 12L77 12 83 82 28 91 15 80 15 23Z M30 22V79 M43 38L66 30 72 52 50 69Z","M48 8L85 25 79 63Q72 84 48 93Q24 84 17 63L11 25Z M48 23L68 37 48 72 28 37Z","M13 13Q85 18 84 84L65 68Q68 33 13 29Z M15 20L79 82 M16 72L84 15 90 20 22 78Z","M25 10H64L59 48 79 60 90 73 88 88 10 88 12 72 26 53Z M18 78H82 M30 23H61","M48 8L69 28 78 54 68 76 48 92 28 76 18 54 27 28Z M48 24L62 48 48 73 34 48Z","M48 8L63 38 94 48 63 60 48 92 34 60 4 48 34 38Z","M12 67Q20 12 86 14L68 30Q37 35 29 80Z M24 84Q75 80 88 32L72 44Q59 65 24 69Z","M17 79L27 45 44 55 50 8 62 35 82 22 72 57 89 69 54 91Z","M48 11A37 37 0 1 1 47.9 11Z M48 24V48L68 63 M48 12V4 M12 48H4 M84 48H92","M33 10H63V33H87V64H63V87H33V64H9V33H33Z","M15 14L51 14 85 48 51 82 15 82 49 48Z M35 14L71 14 96 48 71 82 35 82","M13 80L68 23 82 15 74 31 21 88Z M34 16Q77 5 88 33L64 48 53 28Z","M12 86L69 29 82 8 88 26 78 41 19 94Z","M18 9L38 18 48 8 58 18 78 9 87 35 72 57 71 83 25 83 24 57 9 35Z M34 35H62L66 64H30Z","M13 28L27 66 39 39 48 12 57 39 69 66 83 28 79 81 17 81Z M21 84H75V93H21Z","M27 10Q85 20 75 49Q70 66 46 67L54 88 29 91 38 66Q15 61 15 40Z M31 28Q55 16 64 42Q58 55 36 49Z","M17 21Q48 3 79 21L79 54Q75 83 48 91Q21 83 17 54Z M31 33Q47 22 65 33V57L48 72 31 57Z","M19 15Q85 16 80 48L59 38 41 30 24 79 12 91 9 78 33 25Z","M31 13H65L67 31 80 42 74 69 58 79 63 90H33L38 79 22 69 16 42 29 31Z M33 39H63V65H33Z","M31 8H65V22L70 27 76 73 69 91H27L20 73 26 27 31 22Z M32 43Q48 31 64 43V72H32Z","M9 39L28 19 38 31 48 10 58 31 68 19 87 39 71 58 48 88 25 58Z","M23 12Q48 4 73 12L81 33 65 54 59 83 48 93 37 83 31 54 15 33Z"] [shape%24]
 var svg="<svg xmlns='http://www.w3.org/2000/svg' width='96' height='96' viewBox='0 0 96 96'><defs><radialGradient id='b'><stop stop-color='#%s'/><stop offset='1' stop-color='#091221'/></radialGradient><linearGradient id='m' x2='1' y2='1'><stop stop-color='#ffffff'/><stop offset='.36' stop-color='#%s'/><stop offset='.72' stop-color='#%s'/><stop offset='1' stop-color='#19233b'/></linearGradient></defs><rect x='1' y='1' width='94' height='94' rx='5' fill='url(#b)' stroke='#%s' stroke-width='2'/>"%[c.darkened(.6).to_html(false),y,x,x]
 for k in range(6):
  var a=(k*60+variant*17)*PI/180.0; var p=Vector2(48,48)+Vector2(cos(a),sin(a))*38; svg+="<path d='M48 48L%.1f %.1f' stroke='#%s' opacity='.26' stroke-width='2'/>"%[p.x,p.y,y]
 svg+="<path d='%s' fill='url(#m)' stroke='#101927' stroke-width='5' stroke-linejoin='round' fill-rule='evenodd'/><path d='%s' fill='url(#m)' stroke='#%s' stroke-width='1.4' stroke-linejoin='round' fill-rule='evenodd'/>"%[path,path,y]
 for k in range(3):
  var px=9+(variant*13+k*31)%78; var py=10+(variant*23+k*17)%74; svg+="<path d='M%d %d l3 5 -3 5 -3 -5Z' fill='#%s' opacity='.8'/>"%[px,py,y]
 svg+="</svg>"; var im=Image.new(); im.load_svg_from_string(svg); var tex=ImageTexture.create_from_image(im); art72[key]=tex; return tex

func item_art(id:int)->Texture2D:
 if id<0: return super.item_art(id)
 var a=item_spec(id); if a.is_empty(): return super.item_art(-1)
 var f=int(a[5]); var base=[Color("dc9462"),Color("a98afa"),Color("8ac5ce"),Color("f4ca70"),Color("92d5b9"),Color("78b5f2")][f]
 var c=Color.from_hsv(fposmod(base.h+float(id%11)*.019,1),.53+.04*(id%4),.85)
 var shape=f
 if f==0 and id%3==1: shape=7
 if f==1 and id%3==1: shape=5
 if f==2 and a[2].has("maxhp") and not a[2].has("armor"): shape=5
 if f==3 and id%3==1: shape=0
 if f==5: shape=[5,6,9,10][id%4]
 var nm=str(a[0])
 for pair in [["도끼",12],["창",13],["갑옷",14],["흉갑",14],["왕관",15],["투구",17],["낫",18],["성배",16],["등불",19],["병",20],["심장",21],["망토",22],["활",3],["장화",4],["신발",4],["구두",4],["군화",4],["부적",5],["지팡이",13],["시계",9],["렌즈",9],["송곳",13],["파편",5],["철퇴",12],["보주",5]]:
  if nm.contains(pair[0]): shape=pair[1]; break
 return icon72("i"+str(id),shape,c,c.lightened(.55),id)

func ability_tile(hero:int,slot:int)->Texture2D:
 var c=D.HEROES[hero].color
 var motifs=[[6,7,2,11,7],[9,0,11,7,8],[2,0,2,11,8],[5,8,5,11,6],[6,0,7,11,8],[6,0,10,2,6],[9,8,2,11,5],[5,7,0,2,8],[9,0,7,11,6],[5,8,10,2,6],[9,0,5,11,7],[9,8,10,6,2]]
 return icon72("a%d:%d"%[hero,slot],motifs[hero][slot],c,c.lightened(.65),hero*5+slot)

func spell_icon(i:int)->Texture2D:
 var c=Color(["f9d465","75df91","ff6438","e2bf7a","a4e8ff","75b9ed","b78be8","edf5ff","65dfc8","c1ddf4"][i])
 return icon72("s"+str(i),[11,10,8,2,6,7,11,9,9,2][i],c,c.lightened(.6),i+70)

func begin_match(c:Dictionary):
 super.begin_match(c)
 for u in units.values():
  if u.kind!="tower" or u.get("inhibitor",false): continue
  if u.get("fountain",false): u["range"]=6.3
  elif absf(u.pos.x)>55: u["range"]=6.0; u.pos.z=signf(u.pos.z)*5.0; u.dest=u.pos
  else: u["range"]=7.0

# Build one neighborhood index per simulation step; no formation lock.
const CELL78=3.0
var cells78={}
var structures78=[]
var indexed78=false
var separation_clock80=0.0
func cell78(p:Vector3)->Vector2i:
 return Vector2i(floori(p.x/CELL78),floori(p.z/CELL78))

func rebuild_cells78():
 cells78.clear()
 structures78.clear()
 for v in units.values():
  if v.kind in ["tower","core"]:
   structures78.append(v)
  elif not v.dead:
   var c=cell78(v.pos)
   if not cells78.has(c): cells78[c]=[]
   cells78[c].append(v)
 indexed78=true

func neighbors78(p:Vector3,r:float)->Array:
 var result=[]
 var a=cell78(p-Vector3(r,0,r))
 var b=cell78(p+Vector3(r,0,r))
 for x in range(a.x,b.x+1):
  for z in range(a.y,b.y+1):
   var key=Vector2i(x,z)
   if cells78.has(key): result.append_array(cells78[key])
 return result

func simulate(dt:float):
 rebuild_cells78()
 super.simulate(dt)
 for u in units.values():
  if not u.dead and u.kind=="hero" and not u.has("snow_flight935") and not u.has("akane_dash831") and not u.has("combo923") and u.get("action912",-1)!=2:
   escape_static981(u,dt)
 separation_clock80-=dt
 if separation_clock80<=0.0:
  separation_clock80=.12
  separate_minions80()

func spawn_wave():
 super.spawn_wave()
 rebuild_cells78()

func clear_match():
 cells78.clear()
 structures78.clear()
 indexed78=false
 separation_clock80=0.0
 super.clear_match()

func minion_ai(u:Dictionary):
 if pending.has(u.id): return
 if not indexed78: rebuild_cells78()
 if units.has(u.target):
  var current=units[u.target]
  if not current.dead and current.kind!="shrine" and current.team!=u.team and not protected_structure(current) and (current.kind!="core" or not protected_core(current.team)) and (current.kind!="hero" or sees972(u,current)):
   var d=u.pos.distance_to(current.pos)
   if d<=attack_distance(u,current) or (d<9.5 and match_time<u.get("target_lock981",0.) and u.get("nav_stuck827",0.)<.8): return
 var best=0
 var best_score=INF
 var candidates=neighbors78(u.pos,9.0)
 var attackers={}
 for ally in candidates:
  if ally.id!=u.id and not ally.dead and ally.team==u.team and ally.kind in MINIONS72 and ally.target!=0:
   attackers[ally.target]=int(attackers.get(ally.target,0))+1
 candidates.append_array(structures78)
 for v in candidates:
  if v.dead or v.team==u.team or v.kind=="shrine": continue
  var d=u.pos.distance_to(v.pos)
  if d>8.2: continue
  if v.kind in ["tower","core"] and (protected_structure(v) or (v.kind=="core" and protected_core(v.team))): continue
  if v.kind=="hero" and (not sees972(u,v) or (absf(v.pos.z)>4.8 and d>attack_distance(u,v))): continue
  var score=d+(2.7 if v.kind=="hero" else (1.3 if v.kind in ["tower","core"] else 0.0))
  var reach=float(u.get("range",1.0))+radius(v)
  if d<=reach: score-=6.0
  elif float(u.get("range",1.0))<2.0: score+=minf(float(attackers.get(v.id,0)),4.0)*1.05
  if v.id==u.target: score+=2.0 if float(u.get("nav_stuck827",0.0))>.8 and d>reach else -1.0
  if score<best_score:
   best_score=score
   best=v.id
 if u.target!=best: u.target_lock981=match_time+1.1
 u.target=best
 u.dest=Vector3(69.0 if u.team==0 else -69.0,0,0)

func hard_clear78(u:Dictionary,p:Vector3)->bool:
 var r=radius(u)
 for o in obstacles:
  var extent=o.size+Vector2(r,r)
  if absf(p.x-o.pos.x)<extent.x and absf(p.z-o.pos.z)<extent.y:
   var old=minf(extent.x-absf(u.pos.x-o.pos.x),extent.y-absf(u.pos.z-o.pos.z))
   var now=minf(extent.x-absf(p.x-o.pos.x),extent.y-absf(p.z-o.pos.z))
   if old<=0 or now>=old: return false
 for v in structures78:
  var rr=r+(1.45 if v.dead and v.kind=="tower" else radius(v))+.06
  var d=p.distance_squared_to(v.pos)
  if d<rr*rr and d<=u.pos.distance_squared_to(v.pos)+.000001: return false
 return true

# Soft allied bodies, hard enemy champions and solid map geometry.
# Collision never moves another unit during ordinary locomotion.
func body_gap827(u:Dictionary,v:Dictionary)->float:
 if u.ghost: return 0.0
 if (u.kind=="hero" and v.kind in MINIONS72) or (v.kind=="hero" and u.kind in MINIONS72): return 0.
 if u.kind in MINIONS72 and v.kind in MINIONS72: return .18
 if v.kind=="shrine" or u.kind=="shrine": return 0.
 if u.team==v.team:
  if u.kind in MINIONS72 and v.kind in MINIONS72: return (radius(u)+radius(v))*.65
  if u.kind=="hero" and v.kind=="hero" and u.get("nav_stuck827",0.)>.5: return .42
  return (radius(u)+radius(v))*.80
 if u.kind=="hero" and v.kind=="hero": return radius(u)+radius(v)
 return (radius(u)+radius(v))*.78

func body_clear80(u:Dictionary,p:Vector3,nearby:Array)->bool:
 for v in nearby:
  if v.id==u.id or v.dead: continue
  var d=p.distance_squared_to(v.pos)
  if d>2.05: continue # Heartsteel can increase champion collision size
  var gap=body_gap827(u,v)
  if gap<=0.0: continue
  if d<gap*gap and d<=u.pos.distance_squared_to(v.pos)+.0000001: return false
 return true

func move_index80(u:Dictionary,p:Vector3):
 var old_cell=cell78(u.pos)
 var new_cell=cell78(p)
 u.pos=p
 if old_cell!=new_cell:
  if cells78.has(old_cell): cells78[old_cell].erase(u)
  if not cells78.has(new_cell): cells78[new_cell]=[]
  cells78[new_cell].append(u)

func solid_radius827(v:Dictionary)->float:
 return 1.45 if v.dead and v.kind=="tower" else radius(v)

# Test actual segments against inflated footprints before considering a detour.
func nav_shapes979(u)->Array:
 var shapes=[]
 for v in structures78:
  shapes.append({"id":v.id,"p":v.pos,"r":solid_radius827(v)+radius(u)+.13})
 for i in range(obstacles.size()):
  var o=obstacles[i]
  shapes.append({"id":-1-i,"p":o.pos,"e":o.size+Vector2(radius(u)+.10,radius(u)+.10)})
 return shapes

func nav_hit979(a:Vector3,b:Vector3,s:Dictionary)->bool:
 var d=b-a
 if d.length_squared()<.000001: return false
 var q:Vector3=a-s.p
 if s.has("r"):
  var r=float(s.r)
  if q.length_squared()<r*r and q.dot(d)>=0.: return false
  var t=clampf(-q.dot(d)/d.length_squared(),0.,1.)
  return (q+d*t).length_squared()<r*r
 var e:Vector2=s.e
 var lo=0.
 var hi=1.
 for ax in [0,2]:
  var extent=e.x if ax==0 else e.y
  if absf(d[ax])<.000001:
   if absf(q[ax])>=extent: return false
  else:
   var t0=(-extent-q[ax])/d[ax]
   var t1=(extent-q[ax])/d[ax]
   lo=maxf(lo,minf(t0,t1))
   hi=minf(hi,maxf(t0,t1))
   if hi<=lo: return false
 if absf(q.x)<e.x and absf(q.z)<e.y:
  var end=b-s.p
  if minf(e.x-absf(end.x),e.y-absf(end.z))<minf(e.x-absf(q.x),e.y-absf(q.z)): return false
 return hi>lo

# Project a motion segment onto the actual playable rim without an
# instantaneous vertical correction at a rapidly changing lane width.
func rim_segment988(start:Vector3,end:Vector3)->Vector3:
 var distance=start.distance_to(end)
 if distance<.00001:return start
 var samples=clampi(ceili(distance*8.),1,240)
 for k in range(1,samples+1):
  var t=float(k)/samples
  var q=start.lerp(end,t)
  if clamp_pos(q).distance_to(q)<=.0001:continue
  var lo=float(k-1)/samples
  var hi=t
  for j in range(13):
   var mid=(lo+hi)*.5
   var p=start.lerp(end,mid)
   if clamp_pos(p).distance_to(p)>.0001:hi=mid
   else:lo=mid
  return start.lerp(end,lo)
 return end

func rim_step988(old:Vector3,goal:Vector3,budget:float)->Vector3:
 if budget<=0.:return old
 var legal_old=clamp_pos(old)
 # A previously displaced unit also returns gradually, not with a snap.
 if legal_old.distance_to(old)>.001:return old.move_toward(legal_old,budget)
 var wanted=old.move_toward(goal,budget)
 var first=rim_segment988(old,wanted)
 if first.distance_to(wanted)<.0002:return first
 var projected=clamp_pos(wanted)
 var slide=rim_segment988(old,old.move_toward(projected,budget))
 return slide if slide.distance_squared_to(wanted)<first.distance_squared_to(wanted) else first

func sweep_solid980(u:Dictionary,start:Vector3,end:Vector3)->Vector3:
 if not indexed78: rebuild_cells78()
 var goal=rim_segment988(start,end)
 if start.distance_squared_to(goal)<.000001: return start
 var fraction=1.
 for shape in nav_shapes979(u):
  if not nav_hit979(start,start.lerp(goal,fraction),shape): continue
  var lo=0.
  var hi=fraction
  for k in range(13):
   var mid=(lo+hi)*.5
   if nav_hit979(start,start.lerp(goal,mid),shape): hi=mid
   else: lo=mid
  fraction=lo
 return start.lerp(goal,maxf(0.,fraction-.003)) if fraction<1. else goal

func wall_dash_landing985(u:Dictionary,end:Vector3)->Vector3:
 if not indexed78: rebuild_cells78()
 var start:Vector3=u.pos
 var goal=rim_segment988(start,end)
 var best=start
 var shapes=nav_shapes979(u).filter(func(s):return s.id>=0)
 var steps=maxi(1,ceili(start.distance_to(goal)*14.))
 for i in range(1,steps+1):
  var p=start.lerp(goal,float(i)/steps)
  if clamp_pos(p).distance_to(p)>.015: break
  var blocked_by_structure=false
  for shape in shapes:
   if nav_hit979(start,p,shape):
    blocked_by_structure=true
    break
  if blocked_by_structure: break
  if open_ground981(u,p): best=p
 return best

func wall_dash_recover985(u:Dictionary,safe:Vector3):
 if open_ground981(u,u.pos): return
 if open_ground981(u,safe): move_index80(u,safe)
 else: escape_static981(u,1.)

func dash(u:Dictionary,p:Vector3,r:float):
 var start=u.pos
 var end=sweep_solid980(u,start,start.move_toward(p,r))
 u.phase932=match_time+.42
 move_index80(u,end)
 u.dest=end
 u.target=0
 effect(start,.65,D.HEROES[u.hero].color,.24)
 effect(end,.7,D.HEROES[u.hero].color,.27)

func nav_clip979(u,goal:Vector3,shapes:Array)->Vector3:
 for s in shapes:
  var v=goal-s.p
  if s.has("r"):
   if v.length()<float(s.r):
    var direction=(u.pos-s.p).normalized()
    if direction.length_squared()<.01: direction=Vector3.RIGHT
    goal=clamp_pos(s.p+direction*(float(s.r)+.12))
  elif absf(v.x)<s.e.x and absf(v.z)<s.e.y:
   var q:Vector3=u.pos-s.p
   if absf(q.x)/s.e.x>absf(q.z)/s.e.y:
    goal.x=s.p.x+signf(q.x)*(s.e.x+.12)
   else: goal.z=s.p.z+(1. if q.z>=0. else -1.)*(s.e.y+.12)
   goal=clamp_pos(goal)
 return goal

func nav_detour827(u:Dictionary,goal:Vector3)->Vector3:
 var old:Vector3=u.pos
 if old.distance_to(goal)<.15: return goal
 var shapes=nav_shapes979(u)
 goal=nav_clip979(u,goal,shapes)
 var hit={}
 var nearest=INF
 # Check only obstacles on the actual path, not beside or behind it.
 var ahead=old.move_toward(goal,12.)
 for s in shapes:
  if nav_hit979(old,ahead,s):
   var dist=old.distance_to(s.p)
   if dist<nearest: nearest=dist; hit=s
 if hit.is_empty():
  u.nav_obstacle827=0
  u.erase("nav_way979")
  return goal
 var cached:Vector3=u.get("nav_way979",old)
 if u.get("nav_obstacle827",0)==hit.id and (u.kind in MINIONS72 or u.get("nav_goal979",old).distance_to(goal)<1.4) and cached.distance_to(old)>.24:
  var clear=true
  for s in shapes:
   if nav_hit979(old,cached,s): clear=false; break
  if clear: return cached
 var candidates=[]
 if hit.has("r"):
  for k in range(16):
   var theta=TAU*k/16.
   candidates.append(hit.p+Vector3(cos(theta),0,sin(theta))*(float(hit.r)/cos(PI/16.)+.17))
 else:
  for x in [-1.,1.]:
   for z in [-1.,1.]:
    candidates.append(hit.p+Vector3(x*(hit.e.x+.17),0,z*(hit.e.y+.17)))
 var best=old
 var score=INF
 for raw in candidates:
  var q=clamp_pos(raw)
  if q.distance_to(raw)>.06 or q.distance_to(old)<.22 or not hard_clear78(u,q): continue
  var clear=true
  for s in shapes:
   if nav_hit979(old,q,s): clear=false; break
  if not clear: continue
  var cost=old.distance_to(q)+q.distance_to(goal)
  if nav_hit979(q,goal,hit): cost+=3.
  if u.kind in MINIONS72:
   var lane=float(u.get("lane_side981",1. if u.id%2==0 else -1.))
   if (q.z-hit.p.z)*lane<-.15: cost+=3.1
   # Favor an open route outside the collision footprint.
   cost-=minf(1.,absf(q.z-hit.p.z))*.15
  if cost<score: score=cost; best=q
 u.nav_obstacle827=hit.id
 u.nav_way979=best
 u.nav_goal979=goal
 return best

func open_ground981(u:Dictionary,p:Vector3)->bool:
 if clamp_pos(p).distance_to(p)>.025: return false
 var r=radius(u)
 for o in obstacles:
  if absf(p.x-o.pos.x)<o.size.x+r+.035 and absf(p.z-o.pos.z)<o.size.y+r+.035: return false
 for v in structures78:
  if p.distance_to(v.pos)<solid_radius827(v)+r+.035: return false
 return true

func escape_static981(u:Dictionary,dt:float)->bool:
 var old:Vector3=u.pos
 var best=Vector3.ZERO
 var depth=0.
 for v in structures78:
  var delta=old-v.pos
  var rr=radius(u)+solid_radius827(v)+.08
  var d=delta.length()
  if rr-d>.035 and rr-d>depth:
   depth=rr-d
   best=delta.normalized() if d>.001 else Vector3(0,0,1. if u.id%2==0 else -1.)
 for o in obstacles:
  var p=old-o.pos
  var h=o.size+Vector2(radius(u)+.08,radius(u)+.08)
  var dx=h.x-absf(p.x)
  var dz=h.y-absf(p.z)
  if dx<=.035 or dz<=.035: continue
  if minf(dx,dz)>depth:
   depth=minf(dx,dz)
   best=Vector3(signf(p.x) if absf(p.x)>.01 else 1.,0,0) if dx<dz else Vector3(0,0,signf(p.z) if absf(p.z)>.01 else (1. if u.id%2==0 else -1.))
 if depth<=.035: return false
 for angle in [0.,30.,-30.,60.,-60.,90.,-90.]:
  var travel=minf(depth+.05,maxf(.07,dt*4.5))
  var q=rim_step988(old,old+best.rotated(Vector3.UP,deg_to_rad(angle))*travel,travel)
  if q.distance_to(old)>.001 and hard_clear78(u,q):
   move_index80(u,q)
   u.nav_stuck827=0.
   u.erase("nav_way979")
   return true
 return false

func move_unit(u:Dictionary,goal:Vector3,dt:float):
 if u.speed<=0 or dt<=0: return
 if not indexed78: rebuild_cells78()
 if escape_static981(u,dt): return
 var old:Vector3=u.pos
 var is_minion=u.kind in MINIONS72
 var side=1.0 if u.team==0 else -1.0
 var engaged=u.target!=0 and units.has(u.target) and not units[u.target].dead
 var desired=goal
 if match_time<5.0 and u.kind=="hero" and in_base(u):
  desired=base932(u.team).move_toward(desired,PAD932-.12)
 if is_minion and not engaged:
  # Follow the lane, not a new random lateral direction each frame.
  var lane=float(u.get("lane_side981",1. if u.id%2==0 else -1.))
  u.lane_side981=lane
  var lane_z=float(u.id%5-2)*.48
  # Early split around inhibitor/tower/ruins, then rejoin the lane once clear.
  for v in structures78:
   var ahead=(v.pos.x-old.x)*side
   if ahead< -2.0 or ahead>6.2 or absf(v.pos.z)>2.8: continue
   if absf(old.z-v.pos.z)>4.4: continue
   lane_z=v.pos.z+lane*(solid_radius827(v)+radius(u)+.55)
   break
  desired=Vector3(minf(old.x*side+6.0,69.0)*side,0,lane_z)
 if engaged:
  var target=units[u.target]
  var reach=attack_distance(u,target)
  var separation=old-target.pos
  if separation.length()<=reach: return
  desired=target.pos+separation.normalized()*maxf(.1,reach-.08)
 desired=clamp_pos(desired)
 var remaining=desired-old
 remaining.y=0
 if remaining.length()<(.025 if engaged else .12):
  u.nav_stuck827=0.0; u.nav_obstacle827=0
  return
 var route=nav_detour827(u,desired)
 var delta=route-old
 delta.y=0
 if delta.length()<(.02 if engaged else .08):
  if not engaged and nav_clip979(u,desired,nav_shapes979(u)).distance_to(old)<.18:
   u.dest=old
   u.nav_stuck827=0.
   return
  # A blocked waypoint is not a permanent stop. Try local steering, then
  # the next index update recomputes the actual free route.
  u.erase("nav_way979")
  delta=remaining
  if delta.length()<.025: return
 var direction=delta.normalized()
 var speed=u.speed*move_slow923(u)*(1.30 if u.buff>0 else 1.0)
 var step=minf(delta.length(),speed*dt)
 var nearby=neighbors78(old,2.2+step)
 var prefer=float(u.get("lane_side981",1.0 if u.id%2==0 else -1.0)) if is_minion else float(u.get("avoid_side",1.0 if u.id%2==0 else -1.0))
 var previous:Vector3=u.get("nav_heading827",direction)
 var best=old
 var best_score=-INF
 var best_angle=0.0
 var stuck=float(u.get("nav_stuck827",0.0))
 if u.kind=="hero" and stuck>.35:
  for v in nearby:
   if not v.dead and v.kind in MINIONS72 and v.pos.distance_to(old)<1.15:
    u.crowd_phase980=match_time+.45
    break
 # Never select a backwards step merely because an ally is in front.
 # Sideways motion is allowed only as a short local bypass.
 var threats=[]
 if u.kind=="hero" and u.owner==0 and (u.hp/u.maxhp<.45 or u.get("caution979",false)):
  for foe in neighbors78(old,12.):
   if foe.kind=="hero" and foe.team!=u.team and not foe.dead and sees972(u,foe): threats.append(foe)
 var angles=[0.0,25.0*prefer,-25.0*prefer,50.0*prefer,-50.0*prefer,75.0*prefer,-75.0*prefer,90.0*prefer,-90.0*prefer]
 # A minion never spins backward to find a path. Stable soft lane steering
 # and static escape handle local congestion without reciprocal zigzags.
 for angle in angles:
  var heading=direction.rotated(Vector3.UP,deg_to_rad(angle))
  var p=rim_step988(old,old+heading*step,step)
  var progress=delta.length()-p.distance_to(route)
  if progress<-.012: continue
  # Once a sidestep has lasted too long, wait for the blocker or reacquire.
  if not is_minion and stuck>1.25 and absf(angle)>=75.0 and int(u.get("nav_obstacle827",0))==0: continue
  var score=progress/maxf(step,.001)*3.0+heading.dot(previous)*(.85 if is_minion else .48)-absf(angle)/180.0*.14
  # A lower-scoring direction cannot replace a valid choice.
  if is_minion:
   # Prefer an open lane over packing into the same point behind a tower.
   for v in nearby:
    if v.id==u.id or v.dead: continue
    var clearance=p.distance_to(v.pos)
    if clearance<.88:
     var before=old.distance_to(v.pos)
     if v.kind=="hero": score-=maxf(0.,before-clearance)*1.0
     elif v.kind in MINIONS72: score-=maxf(0.,before-clearance)*2.0
   if angle*prefer<0.: score-=.15
  if score<=best_score: continue
  if p.distance_squared_to(old)<.0000001 or not body_clear80(u,p,nearby) or not hard_clear78(u,p): continue
  if u.kind=="hero" and u.owner==0:
   var danger=unsafe_tower(u,p)
   if not danger.is_empty() and p.distance_to(danger.pos)<old.distance_to(danger.pos)-.0001: continue
   var unsafe=false
   for foe in threats:
    if foe.id==u.get("counter_target988",0) and u.target==foe.id and u.get("counter_until988",0.)>match_time and old.distance_to(foe.pos)<attack_distance(u,foe)+3.55: continue
    if p.distance_to(foe.pos)<attack_distance(foe,u)+.9 and p.distance_to(foe.pos)<old.distance_to(foe.pos)-.0001: unsafe=true; break
   if unsafe: continue
  if score>best_score:
   best_score=score; best=p; best_angle=angle
 if best==old:
  u.nav_stuck827=minf(3.0,stuck+dt)
  return
 var actual=best-old
 var progress=remaining.length()-best.distance_to(desired)
 u.nav_stuck827=maxf(0.0,stuck-dt*2.0) if progress>step*.25 or int(u.get("nav_obstacle827",0))!=0 else minf(3.0,stuck+dt)
 if absf(best_angle)>.01 and not is_minion: u.avoid_side=signf(best_angle)
 u.nav_heading827=actual.normalized()
 move_index80(u,best)
 u.moving=true
 u.attack_anim=0
 u.yaw=lerp_angle(u.yaw,atan2(actual.x,actual.z),minf(1.,dt*(11. if is_minion else 16.)))

# Only correct genuine overlaps. Keep stationary attackers and units in a
# queue from repeatedly pushing one another out of their intended lane.
func yield_minion980(u:Dictionary,away:Vector3,distance:float)->bool:
 if away.length_squared()<.0001: away=Vector3(0,0,1. if u.id%2==0 else -1.)
 var old=u.pos
 var neighbors=neighbors78(old,2.)
 var best=old
 var best_score=-INF
 for angle in [0.,35.,-35.,70.,-70.,105.,-105.,145.,-145.,180.]:
  var direction=away.normalized().rotated(Vector3.UP,deg_to_rad(angle))
  var p=rim_step988(old,old+direction*distance,distance)
  if p.distance_squared_to(old)<.00001 or not hard_clear78(u,p): continue
  var old_overlap=0.
  var new_overlap=0.
  for v in neighbors:
   if v.dead or v.id==u.id: continue
   var gap=.64 if v.kind=="hero" else (radius(u)+radius(v))*.72
   old_overlap+=maxf(0.,gap-old.distance_to(v.pos))
   new_overlap+=maxf(0.,gap-p.distance_to(v.pos))
  # Permit a local correction even in a dense pack, as long as net overlap goes down.
  if new_overlap>=old_overlap-.003: continue
  var score=(old_overlap-new_overlap)*6.+direction.dot(away.normalized())*.15
  if score>best_score: best_score=score; best=p
 if best==old: return false
 move_index80(u,best)
 return true

func separate_minions80():
 rebuild_cells78()
 for u in units.values():
  if u.dead or u.kind not in MINIONS72: continue
  if escape_static981(u,.12): continue
  var push=Vector3.ZERO
  var overlap=0.
  for v in neighbors78(u.pos,1.0):
   if v.dead or v.id==u.id or (v.kind!="hero" and v.kind not in MINIONS72): continue
   if v.kind in MINIONS72 and v.id>u.id: continue
   var diff:Vector3=u.pos-v.pos
   var d=diff.length()
   var gap=.44 if v.kind=="hero" else .37
   if d>=gap: continue
   var direction=diff/d if d>.015 else Vector3(0,0,float(u.get("lane_side981",1. if u.id%2==0 else -1.)))
   push+=direction*(gap-d)
   overlap+=gap-d
  if overlap>.08 and push.length_squared()>.0001:
   # Tiny, monotonic corrections only; never kick a moving or attacking unit sideways.
   var step=minf(.08,overlap*.25)
   var q=rim_step988(u.pos,u.pos+push.normalized()*step,step)
   if hard_clear78(u,q): move_index80(u,q)


func hero_ai(u:Dictionary):
 if match_time<5 or u.get("portal70",false) or u.get("portal_until",0.0)>match_time or pending.has(u.id) or pending_casts.has(u.id): super.hero_ai(u); return
 var side=1.0 if u.team==0 else -1.0; var friends=0; var foes=0; var threat={}; var dist=INF; var front=-INF
 for v in units.values():
  if v.dead: continue
  if v.team==u.team and v.kind in MINIONS72: front=maxf(front,v.pos.x*side)
  if v.kind!="hero" or v.pos.distance_to(u.pos)>10 or not sees972(u,v): continue
  if v.team==u.team: friends+=1
  else:
   foes+=1; var d=v.pos.distance_to(u.pos)
   if d<dist: dist=d; threat=v
 if not threat.is_empty() and (u.hp/u.maxhp<.26 or (difficulty>0 and foes>friends+1 and dist<6.5)):
  u.target=0; u.attack_move=false; u.dest=clamp_pos(u.pos+Vector3(-side*4.0,0,clampf(u.pos.z*.1,-.5,.5))); return
 if u["range"]>4 and not threat.is_empty() and dist<3.1 and u.atk>.18:
  u.target=0; u.dest=clamp_pos(u.pos+(u.pos-threat.pos).normalized()*2.2); return
 super.hero_ai(u)
 if u.target==0 and front>-INF and u["range"]>4 and u.dest.x*side>front-1.6 and not in_base(u): u.dest.x=(front-1.6)*side

func update_unit_bars(m:Dictionary,u:Dictionary):
 super.update_unit_bars(m,u)
 if u.kind in MINIONS72:
  var c=Color("61b9ef") if u.team==local_team else Color("f16c76")
  if m.bar.material_override.albedo_color!=c: m.bar.material_override=V.mat(c,.2)

func make_model(u:Dictionary)->Dictionary:
 var m=super.make_model(u)
 if u.kind!="hero": return m
 var h=int(u.hero); var c=D.HEROES[h].color; var body=m.body
 # Sculpted layered ornaments, distinct hair silhouettes and role-based proportions.
 body.scale=Vector3(1.16,1.05,1.12) if h in [2,6,7] else Vector3(.94,1.10,.94) if h in [0,3,5,10,11] else Vector3.ONE
 if h in [0,3,5,10,11,9]:
  for k in range(5):
   var x=(k-2)*.105; var a=Vector3(x,2.1,-.17); var b=Vector3(x*1.3,1.36+absf(x)*.7,-.25-absf(x)*.25)
   V.segment(body,a,b,.073,.009,D.HEROES[h].hair,0,9)
 for s in [-1,1]:
  if h in [2,6,7]: V.profile(body,Vector3(s*.38,1.42,0),[[-.12,.16,.14],[.08,.24,.20],[.21,.12,.12],[.30,.02,.02]],c.lightened(.35),8)
  elif h in [3,5,9,11]: V.segment(body,Vector3(s*.15,1.53,-.10),Vector3(s*.42,1.12,-.23),.07,.02,c.lightened(.4),.25,7)
  elif h in [1,4,8,10]: V.segment(body,Vector3(s*.12,1.05,.19),Vector3(s*.20,1.50,.19),.023,.018,c.lightened(.45),.1,6)
 V.profile(body,Vector3(0,1.35,.21),[[-.11,.01,.02],[0,.065,.04],[.12,.01,.02]],c.lightened(.65),6,.35)
 return m

func cast(u:Dictionary,i:int,p:Vector3):
 if i<0 or i>=6: return
 var before=u.cd[i]; super.cast(u,i,p)
 if u.cd[i]>before and i<4: u.anim72=i; u.anim72_end=match_time+(.72 if i==3 else .42)

func _process(dt):
 super._process(dt)
 if not playing: return
 for id in models:
  if not units.has(id): continue
  var u=units[id]; var m=models[id]
  if u.kind in MINIONS72 and not u.dead: update_unit_bars(m,u)
  if u.kind!="hero" or u.dead: continue
  if u.hero==2 and m.has("rig921"): continue
  if m.has("alice961"):
   preload("res://scripts/alice_pose961.gd").pose(m,u,match_time,dt)
   continue
  var h=int(u.hero); var t=match_time; var moving=u.moving; var active=u.get("anim72_end",0.0)>t; var attack=u.attack_anim>0
  var phase=sin(t*[14.,11.,8.,10.,15.,9.,7.,9.,15.,9.,10.,12.][h]+id)
  var stride=[.72,.52,.40,.43,.76,.44,.33,.49,.78,.43,.50,.54][h]
  if moving and not active and not attack:
   m.legs[0].rotation.x=phase*stride; m.legs[1].rotation.x=-phase*stride; m.body.rotation.x=.10 if h in [0,4,8] else .035
  else: m.body.rotation.x=lerpf(m.body.rotation.x,0,minf(1,dt*10))
  if active or attack:
   var k=int(u.get("anim72",0)) if active else 0; var remain=maxf(0,u.get("anim72_end",0.)-t) if active else u.attack_anim; var swing=sin(clampf(remain/(.72 if k==3 else .42),0,1)*PI)
   if h in [0,4,7,8]: m.arms[1].rotation.z=.15+1.1*swing; m.body.rotation.z=-.15*swing; m.arms[1].rotation.x=-1.3-.7*swing
   elif h in [1,10]: m.arms[1].rotation.x=-1.38-.22*swing; m.arms[0].rotation.x=-.85-.35*swing
   elif h in [3,5,9,11]: m.arms[1].rotation.x=-1.8*swing-.45; m.arms[0].rotation.z=-.25-.8*swing; m.body.position.y+=.12*swing
   else: m.arms[0].rotation.x=-1.3*swing; m.arms[1].rotation.x=-1.8*swing; m.body.rotation.x=.18*swing
  else:
   m.arms[1].rotation.z=lerpf(m.arms[1].rotation.z,.14,minf(1,dt*12)); m.arms[0].rotation.z=lerpf(m.arms[0].rotation.z,-.12,minf(1,dt*12))
  if m.has("rig921"): preload("res://scripts/roster921.gd").pose(m,u,t,dt)
 for id in tower_rings:
  if units.has(id) and units[id].team==local_team: tower_rings[id].hide()

func spawn_effect(p:Vector3,r:float,c:Color,life:float):
 var n=Node3D.new(); world.add_child(n); n.position=p
 var mesh=PlaneMesh.new(); mesh.size=Vector2(r*2,r*2)
 var mat=ShaderMaterial.new()
 if ground_shader72==null:
  ground_shader72=Shader.new(); ground_shader72.code="shader_type spatial; render_mode unshaded,blend_mix,depth_draw_never,cull_disabled; uniform vec4 tint : source_color; void fragment(){vec2 p=UV*2.0-1.0; float d=length(p); float a=atan(p.y,p.x); float ring=1.0-smoothstep(.015,.045,abs(d-.92)); float rune=(1.0-smoothstep(.03,.075,abs(d-.72)))*step(.0,cos(a*12.0)); float fill=(1.0-smoothstep(.84,1.0,d))*.22; ALBEDO=tint.rgb; EMISSION=tint.rgb*.7; ALPHA=clamp(ring*.85+rune*.65+fill,0.0,.92);}"
 mat.shader=ground_shader72; mat.set_shader_parameter("tint",c)
 var disc=MeshInstance3D.new(); n.add_child(disc); disc.mesh=mesh; disc.material_override=mat; disc.position.y=.16
 for k in range(8):
  var a=TAU*k/8; var at=Vector3(cos(a)*r*.87,.21,sin(a)*r*.87); V.cylinder(n,at,0,.06+minf(.13,r*.025),.20,c.lightened(.3),.6,4)
 effects.append({"node":n,"life":life,"total":life})

func build_ui():
 super.build_ui()
 var sv=setup.get_child(0); var body=blue_select.get_parent().get_parent().get_parent().get_parent()
 if body is HBoxContainer:
  for child in body.get_children():
   if child!=blue_select.get_parent().get_parent().get_parent(): child.hide()
  for t in [0,1]:
   var col=section(body,Color("142337")); col.get_parent().custom_minimum_size.x=190; line(col,"청팀" if t==0 else "홍팀",24,team_color(t)); var slots=[]
   for j in range(5):
    var panel=PanelContainer.new(); col.add_child(panel); panel.custom_minimum_size.y=52; panel.add_theme_stylebox_override("panel",panel_color(Color("1b2b40"),team_color(t).darkened(.4))); var r=HBoxContainer.new(); panel.add_child(r); var txt=line(r,"",15); grow(txt); button(r,"±",func(): toggle_slot72(t,j)); slots.append(txt)
   setup_slots72.append(slots)
   if t==0: body.move_child(col.get_parent(),0)
  blue_select.value_changed.connect(func(_v):refresh_setup72()); red_select.value_changed.connect(func(_v):refresh_setup72()); team_select.item_selected.connect(func(_v):refresh_setup72()); refresh_setup72()
 # Only the square art and key overlays remain in spell HUD.
 for i in [4,5]: skill_buttons[i].text=""; skill_buttons[i].icon=spell_icon(i-4)
 for b in [spell_d,spell_f]:
  for i in range(b.item_count): b.set_item_icon(i,null)

func toggle_slot72(t:int,j:int):
 var spin=blue_select if t==0 else red_select; spin.value=clampi(j if j<int(spin.value) else j+1,1,5)

func refresh_setup72():
 if setup_slots72.size()!=2: return
 for t in [0,1]:
  var count=int(blue_select.value if t==0 else red_select.value)
  for j in range(5): setup_slots72[t][j].text="%d  %s"%[j+1,"나 / 참가자" if j==0 and team_select.selected==t else ("AI / 참가 가능" if j<count else "빈 슬롯")]

@rpc("authority","call_remote","unreliable")
func skill_fx(hero:int,i:int,start:Vector3,end:Vector3,c:Color):
 super.skill_fx(hero,i,start,end,c)
 var n=Node3D.new(); world.add_child(n); n.position=start
 var d=end-start; var length=d.length(); var col=c.lightened(.32); var kind=AIM_KIND[hero][i]
 if kind=="line" and length>.15:
  var side=Vector3(-d.z,0,d.x).normalized()
  for k in range(3):
   var a=side*(k-1)*.18; V.segment(n,a+Vector3.UP*.8,d+a+Vector3.UP*.8,.025,.045,col,1.1,6)
  for k in range(5):
   var q=d*float(k+1)/6.0+Vector3.UP*.8; var crystal=V.profile(n,q,[[-.18,.01,.01],[0,.11,.11],[.18,.01,.01]],col,5,.8); crystal.rotation.z=.55
 elif kind=="area" or kind=="self":
  var r=float(AREA_RADII.get(str(hero)+":"+str(i),2.1 if i!=3 else 3.7)); var at=end if kind=="area" else start
  spawn_effect(at,r,col,.72 if i!=3 else 1.05)
  for k in range(6):
   var a=TAU*k/6; var q=at-start+Vector3(cos(a)*r*.68,.15,sin(a)*r*.68)
   V.segment(n,q,q+Vector3(cos(a)*.18,.55+float(i)*.12,sin(a)*.18),.05,.012,col,.75,5)
 elif kind=="cone":
  var facing=atan2(d.x,d.z); var r=maxf(1.3,minf(4.4,length));
  for k in range(11):
   var a=facing-.9+k*.16; var b=a+.14; var startp=Vector3(sin(a)*r,.36,cos(a)*r); var endp=Vector3(sin(b)*r,.36,cos(b)*r); V.segment(n,startp,endp,.07,.045,col,1.0,5)
 effects.append({"node":n,"life":.48,"total":.48})
