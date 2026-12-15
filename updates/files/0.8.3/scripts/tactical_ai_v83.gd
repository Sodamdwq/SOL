extends "res://scripts/audio_siege_v81.gd"

# Utility AI: evaluate only observable enemies; preserve orders between think ticks.
const MELEE83=[0,2,4,6,7,8]
const TANK83=[2,6]
const SUPPORT83=[5,11]
const ASSASSIN83=[4,8]
const MOBILITY83=[0,1,2,3,4,6,7,8,10]
const ESCAPE_W83=[0,2,4,6,8]
const LINE_SPEED83=[20.0,20.0,20.0,16.0,18.0,15.0,18.0,14.0,22.0,15.0,26.0,18.0]
var brains83={}

func brain83(u:Dictionary)->Dictionary:
 if not brains83.has(u.id): brains83[u.id]={"mode":"advance","until":0.0,"focus":0,"shop":0.0,"dodge":0.0}
 return brains83[u.id]

func clear_match():
 brains83.clear()
 super.clear_match()

func respawn(u:Dictionary):
 brains83.erase(u.id)
 super.respawn(u)

func order83(u:Dictionary,b:Dictionary,mode:String,p:Vector3,id:int=0,hold:float=.5):
 if b.mode!=mode:
  b.mode=mode
  b.until=match_time+hold
 b.focus=id
 u.target=id
 u.dest=clamp_pos(p)
 u.attack_move=false

func ready83(u:Dictionary,i:int)->bool:
 if u.cd[i]>.001 or u.has("cast75"): return false
 if i<4: return skill_rank(u,i)>0 and u.mp>=D.HEROES[u.hero].cost[i]
 return true

func try83(u:Dictionary,i:int,p:Vector3)->bool:
 if not ready83(u,i): return false
 var before=float(u.cd[i])
 cast(u,i,p)
 return u.has("cast75") or u.cd[i]>before

func hp_ratio83(u:Dictionary)->float:
 return clampf(u.hp/maxf(1.0,u.maxhp),0,1)

func strength83(v:Dictionary,d:float)->float:
 var health=clampf((v.hp+v.shield)/maxf(1.0,v.maxhp),.08,1.3)
 var raw=(v.ad*maxf(.5,v["as"])+v.ap*.42+v.level*6.0)/130.0
 var available=0
 for i in range(4):
  if v.cd[i]<=0 and skill_rank(v,i)>0 and v.mp>=D.HEROES[v.hero].cost[i]: available+=1
 var reach=clampf(1.0-maxf(0.0,d-v["range"]-2.0)/16.0,.30,1.0)
 return (0.45+raw)*sqrt(health)*(0.72+available*.095)*reach

func context83(u:Dictionary)->Dictionary:
 var c={"enemies":[],"allies":[],"farm":[],"ally_power":strength83(u,0),"enemy_power":0.0,"near":INF,"threat":{},"front":-INF,"cover":0,"hurt":{},"hurt_count":0,"enemy_count":0,"enemy_near":0,"ally_near":0}
 var side=1.0 if u.team==0 else -1.0
 for v in units.values():
  if v.dead or v.id==u.id: continue
  if v.kind in MINIONS72 and v.team==u.team:
   c.front=maxf(c.front,v.pos.x*side)
  var d=u.pos.distance_to(v.pos)
  if d>19.0: continue
  if v.team==u.team:
   if v.kind in MINIONS72 and d<8.0: c.cover+=1
   if v.kind=="hero":
    c.allies.append(v)
    if d<11.0:
     c.ally_power+=strength83(v,d)
     c.ally_near+=1
    if d<=6.0 and hp_ratio83(v)<.68: c.hurt_count+=1
    if d<=7.0 and (c.hurt.is_empty() or hp_ratio83(v)<hp_ratio83(c.hurt)): c.hurt=v
   continue
  if v.kind=="hero":
   if not visible_to(v,u.team): continue
   c.enemies.append(v)
   if d<c.near: c.near=d; c.threat=v
   if d<=11.0:
    c.enemy_power+=strength83(v,d)
    c.enemy_near+=1
   if d<=5.5: c.enemy_count+=1
  elif v.kind in MINIONS72 and d<=11.0 and (d<=10.5 or visible_to(v,u.team)): c.farm.append(v)
 if hp_ratio83(u)<.68: c.hurt_count+=1
 return c

# A turret is only safe while a friendly wave is genuinely inside its range.
func danger83(u:Dictionary,p:Vector3)->Dictionary:
 for v in structures78:
  if v.team==u.team or v.dead or v.kind!="tower" or v.get("inhibitor",false): continue
  var r=float(v["range"])
  if p.distance_to(v.pos)>r+.50: continue
  if v.get("fountain",false) or v.target==u.id: return v
  var cover=false
  for a in neighbors78(v.pos,r):
   if a.team==u.team and not a.dead and a.kind in MINIONS72 and a.pos.distance_to(v.pos)<r-.3:
    cover=true
    break
  if not cover: return v
 return {}

func safe_point83(u:Dictionary,p:Vector3)->bool:
 return danger83(u,p).is_empty()

func retreat_point83(u:Dictionary,c:Dictionary,danger:Dictionary)->Vector3:
 var side=1.0 if u.team==0 else -1.0
 var direction=Vector3(-side,0,0)
 if not danger.is_empty():
  var away:Vector3=u.pos-danger.pos
  away.y=0
  if away.length_squared()>.01: direction=(away.normalized()+Vector3(-side*.60,0,0)).normalized()
 elif not c.threat.is_empty() and c.near<7.0:
  var away:Vector3=u.pos-c.threat.pos
  away.y=0
  if away.length_squared()>.01: direction=(away.normalized()*.7+direction).normalized()
 var best=clamp_pos(u.pos+Vector3(-side*4.5,0,0))
 var score=-INF
 for angle in [0,35,-35,70,-70]:
  var p=clamp_pos(u.pos+direction.rotated(Vector3.UP,deg_to_rad(angle))*4.5)
  var value=(u.pos.x-p.x)*side*.65
  for e in c.enemies:
   if u.pos.distance_to(e.pos)<10.0: value+=(p.distance_to(e.pos)-u.pos.distance_to(e.pos))*.65
  if not danger.is_empty(): value+=(p.distance_to(danger.pos)-u.pos.distance_to(danger.pos))*2.0
  if not safe_point83(u,p): value-=6.0
  if value>score: score=value; best=p
 return best

# Don't abandon a safe attack in progress, but react to genuinely imminent danger.
func defensive83(u:Dictionary,c:Dictionary,escape:Vector3,panic:bool)->bool:
 var h=int(u.hero)
 var ratio=hp_ratio83(u)
 var threat=c.near<6.0 or panic
 for i in range(2):
  var slot=i+4
  var sp=int(u.spells[i])
  if not ready83(u,slot): continue
  if sp==4 and (u.stun>.18 or (u.slow>1.0 and panic) or (u.ignite>1.0 and ratio<.30)):
   if try83(u,slot,u.pos): return true
  if sp==1 and (ratio<.38 or (not c.hurt.is_empty() and hp_ratio83(c.hurt)<.27 and c.hurt.pos.distance_to(u.pos)<5)):
   if try83(u,slot,u.pos): return true
  if sp==3 and ratio<.32 and threat and u.shield<40:
   if try83(u,slot,u.pos): return true
  if sp==0 and panic and ratio<.32 and threat and u.pos.distance_to(escape)>2.0 and safe_point83(u,escape):
   if try83(u,slot,escape): return true
  if sp==5 and panic and threat and u.buff<=0:
   if try83(u,slot,u.pos): return true
  if sp==6 and threat and ratio<.50 and not c.threat.is_empty() and c.near<5.4 and c.threat.exhaust<=0:
   if try83(u,slot,c.threat.pos): return true
  if sp==8 and u.mp< u.maxmp*.24 and (threat or u.mp<u.maxmp*.12):
   if try83(u,slot,u.pos): return true
 if u.stun>0: return false
 if h in ESCAPE_W83 and threat and (ratio<.65 or panic) and u.shield<40 and u.guard<=0:
  if try83(u,1,u.pos): return true
 if panic and h in MOBILITY83 and c.near<6.5:
  var aim=escape
  if h==10: aim=u.pos+(u.pos-escape)
  var end=u.pos.move_toward(escape,float(RANGES[h][2]))
  if safe_point83(u,end) and try83(u,2,aim): return true
 for i in range(6):
  var id=inv(u)[i]
  if id<0 or u.item_cd[i]>0: continue
  var spec=item_spec(id)
  if spec.is_empty(): continue
  var effect_name=spec[3]
  var use=(effect_name=="barrier" and threat and ratio<.36 and u.shield<40) or (effect_name=="heal" and ratio<.43) or (effect_name=="teamheal76" and c.hurt_count>=2) or (effect_name=="sprint" and panic and threat) or (effect_name=="stasis" and threat and ratio<.16 and c.ally_near>0)
  if use:
   item_active(u,i)
   return true
 return false

func dodge83(u:Dictionary,c:Dictionary,b:Dictionary)->bool:
 if difficulty<1 or match_time<b.dodge or u.stun>0: return false
 var urgent={}
 var earliest=.52
 for s in shots:
  if s.team==u.team or s.get("target",0)!=0 or u.id in s.get("hit",[]): continue
  var delta:Vector3=u.pos-s.pos
  if delta.length_squared()>110.25: continue
  var dir:Vector3=s.dir
  var ahead=delta.dot(dir)
  if ahead<=0: continue
  var eta=ahead/maxf(1.0,float(s.speed))
  if eta>earliest: continue
  var lateral=(delta-dir*ahead).length()
  if lateral>float(s.width)+radius(u)+.20: continue
  if float(s.get("damage",0))<u.maxhp*.045: continue
  earliest=eta
  urgent=s
 if urgent.is_empty(): return false
 var right=Vector3(-urgent.dir.z,0,urgent.dir.x).normalized()
 var a=clamp_pos(u.pos+right*2.2)
 var z=clamp_pos(u.pos-right*2.2)
 var best=a
 if a.distance_to(u.pos)<1.0 or not safe_point83(u,a) or (safe_point83(u,z) and not c.threat.is_empty() and z.distance_to(c.threat.pos)>a.distance_to(c.threat.pos)): best=z
 if not safe_point83(u,best) or best.distance_to(u.pos)<.8: return false
 cancel_attack(u)
 b.dodge=match_time+.85
 order83(u,b,"dodge",best,0,.38)
 return true

func select_enemy83(u:Dictionary,c:Dictionary,b:Dictionary)->Dictionary:
 var best={}
 var score=-INF
 for v in c.enemies:
  var d=u.pos.distance_to(v.pos)
  if d>maxf(9.5,float(RANGES[u.hero][0])+1.0) and d>float(RANGES[u.hero][3]): continue
  var ratio=hp_ratio83(v)
  var value=5.0*(1.0-ratio)-d*.36
  if d<=attack_distance(u,v)+.3: value+=3.4
  if v.id==b.focus: value+=1.1
  if v.stun>0: value+=1.2
  if v.target==u.id: value+=.8
  if u.hero in ASSASSIN83 and v["range"]>4.0: value+=1.4
  if v.shield>v.maxhp*.1: value-=1.2
  for a in c.allies:
   if a.target==v.id: value+=.5
  if value>score: score=value; best=v
 return best

func predicted83(u:Dictionary,v:Dictionary,i:int)->Vector3:
 if not v.moving or difficulty==0 or AIM_KIND[u.hero][i] in ["target","self","cone"]: return v.pos
 var time=skill_cast_time75(u.hero,i)
 if AIM_KIND[u.hero][i]=="line": time+=u.pos.distance_to(v.pos)/LINE_SPEED83[u.hero]
 var lead=minf(.64,time)*float(v.speed)*(.72 if difficulty==1 else .9)
 var point:Vector3=v.pos+Vector3(sin(v.yaw),0,cos(v.yaw))*lead
 if AIM_KIND[u.hero][i]=="area": point=u.pos.move_toward(point,float(RANGES[u.hero][i])-.05)
 return clamp_pos(point)

func count_near83(list:Array,p:Vector3,r:float)->int:
 var total=0
 for v in list:
  if v.pos.distance_to(p)<=r: total+=1
 return total

func support83(u:Dictionary,c:Dictionary)->bool:
 if u.hero not in SUPPORT83: return false
 var hurt:Dictionary=c.hurt
 var h=int(u.hero)
 if c.hurt_count>=2 and c.near<9.0:
  if try83(u,3,u.pos): return true
 if not hurt.is_empty():
  if hp_ratio83(hurt)<.72 and try83(u,1,hurt.pos): return true
  if h==5 and hp_ratio83(hurt)<.64 and hurt.shield<35 and (c.near<8 or hurt.target!=0):
   if try83(u,2,hurt.pos): return true
 if h==11 and c.near<3.3 and try83(u,2,u.pos): return true
 if hp_ratio83(u)<.45 and c.hurt_count>0 and c.near<7.0:
  if try83(u,3,u.pos): return true
 return false

func offense83(u:Dictionary,c:Dictionary,v:Dictionary,advantage:float)->bool:
 var h=int(u.hero)
 var d=u.pos.distance_to(v.pos)
 var ratio=hp_ratio83(v)
 var safe=safe_point83(u,v.pos)
 var close=d<=attack_distance(u,v)+.25
 var favorable=advantage>.86 and hp_ratio83(u)>.38
 if d<=5.4:
  for i in range(2):
   var sp=int(u.spells[i])
   if sp==2 and ratio<.27 and v.hp<85+u.level*12 and v.ignite<=0:
    if try83(u,i+4,v.pos): return true
   if sp==6 and v.exhaust<=0 and (v.target==u.id or (not c.hurt.is_empty() and hp_ratio83(c.hurt)<.42)):
    if try83(u,i+4,v.pos): return true
 if h in SUPPORT83 and support83(u,c): return true
 var r=float(RANGES[h][3])
 var ult_point=predicted83(u,v,3)
 var targets=count_near83(c.enemies,ult_point,3.3)
 if AIM_KIND[h][3]=="self": targets=count_near83(c.enemies,u.pos,r)
 var ultimate_ok=false
 if h in [4,8]: ultimate_ok=d<=r and ratio<.49 and (h!=4 or (safe and favorable))
 elif h==10: ultimate_ok=d<=r and (ratio<.45 or targets>=2)
 elif h in [2,6]: ultimate_ok=d<=r and (targets>=2 or (v.stun<=.1 and ratio<.42 and favorable))
 elif h in [5,11]: ultimate_ok=false
 elif h==7: ultimate_ok=d<=r and (targets>=2 or hp_ratio83(u)<.56)
 elif h==9: ultimate_ok=d<=r and (targets>=2 or hp_ratio83(u)<.55)
 else: ultimate_ok=d<=r and (targets>=2 or (ratio<.50 and favorable))
 if ultimate_ok and try83(u,3,ult_point): return true
 if h in [3,9,10] and d<=float(RANGES[h][1])-.10 and (targets>=2 or v.stun>0 or d<5.0):
  if try83(u,1,predicted83(u,v,1)): return true
 if h==1 and close and u.buff<=0 and (u.atk>.1 or favorable):
  if try83(u,1,u.pos): return true
 if h==7 and d<=float(RANGES[h][1]) and d>2.5:
  if try83(u,1,predicted83(u,v,1)): return true
 if h==9 and d<=float(RANGES[h][2]) and v.slow<.5:
  if try83(u,2,predicted83(u,v,2)): return true
 if d<=float(RANGES[h][0])-.08 and (favorable or d>attack_distance(u,v) or u.atk>.15 or v.stun>0):
  if try83(u,0,predicted83(u,v,0)): return true
 # Preserve ranged escape mobility; only melee roles engage with a safe landing.
 if h in [0,2,4,6,7,8] and favorable and safe and d>attack_distance(u,v) and d<=float(RANGES[h][2])+1.3:
  var end=u.pos.move_toward(v.pos,float(RANGES[h][2]))
  if safe_point83(u,end) and try83(u,2,v.pos): return true
 return false

func farm83(u:Dictionary,c:Dictionary,b:Dictionary)->bool:
 var best={}
 var value=-INF
 for v in c.farm:
  var d=u.pos.distance_to(v.pos)
  var reach=attack_distance(u,v)
  var raw=u.ad*100.0/(100.0+maxf(0.0,v.armor))
  var last_hit=v.hp<=raw*.96
  var p=v.pos+(u.pos-v.pos).normalized()*maxf(.5,reach-.2)
  if not safe_point83(u,p): continue
  var score=(9.0 if last_hit else 0.0)-d*.55
  if d<=reach: score+=2.5
  if v.id==b.focus: score+=.35
  if score>value: value=score; best=v
 if best.is_empty(): return false
 order83(u,b,"farm",best.pos,best.id)
 return true

func relic83(u:Dictionary,c:Dictionary,b:Dictionary)->bool:
 if hp_ratio83(u)>.73 and u.mp>u.maxmp*.42: return false
 if c.near<7.0: return false
 var best=-1
 var value=12.0
 for i in range(relics.size()):
  if relics[i]>0: continue
  var p:Vector3=relic_nodes[i].position
  var d=u.pos.distance_to(p)
  if d<value and safe_point83(u,p):
   best=i
   value=d
 if best<0: return false
 order83(u,b,"relic",relic_nodes[best].position)
 return true

func siege83(u:Dictionary,c:Dictionary,b:Dictionary)->bool:
 var best={}
 var score=-INF
 for v in structures78:
  if v.team==u.team or v.dead or protected_structure(v) or (v.kind=="core" and protected_core(v.team)): continue
  if v.kind not in ["tower","core"]: continue
  var d=u.pos.distance_to(v.pos)
  if d>24.0: continue
  var p=v.pos+(u.pos-v.pos).normalized()*maxf(.5,attack_distance(u,v)-.18)
  if not safe_point83(u,p): continue
  var value=-d+3.0*(1-hp_ratio83(v))
  if v.kind=="core": value+=15.0
  if v.id==b.focus: value+=1.2
  if value>score: score=value; best=v
 if best.is_empty(): return false
 order83(u,b,"siege",best.pos,best.id)
 return true

func hero_ai(u:Dictionary):
 if u.dead or u.has("cast75"): return
 var b=brain83(u)
 if match_time>=b.shop:
  b.shop=match_time+.7
  if shop_allowed(u): bot_shop(u)
 if match_time<15.0:
  order83(u,b,"prepare",u.pos)
  return
 if u.get("portal_until",0.0)>match_time or u.get("portal70",false): return
 if in_base(u) and hp_ratio83(u)>.65 and portal_destination(u.team).distance_to(u.pos)>15.0:
  apply_action(u,"move",portals[u.team].position)
  return
 var c=context83(u)
 var danger=danger83(u,u.pos)
 var ratio=hp_ratio83(u)
 var advantage=float(c.ally_power)/maxf(.20,float(c.enemy_power))
 var threshold=.25 if u.hero in TANK83 else .32
 var losing=c.near<7.5 and c.enemy_near>0 and advantage<(.78 if difficulty>=2 else .65)
 var overwhelmed=c.near<6.5 and c.enemy_near>c.ally_near+1 and advantage<.58
 var panic=not danger.is_empty() or (c.near<8.0 and ratio<threshold) or (losing and ratio<.68) or overwhelmed
 var escape=retreat_point83(u,c,danger) if panic or c.near<6 else u.pos
 if panic:
  cancel_attack(u)
  if pending_casts.has(u.id): pending_casts.erase(u.id)
  order83(u,b,"retreat",escape,0,1.15)
  if defensive83(u,c,escape,true): return
  return
 if u.stun>0:
  defensive83(u,c,escape,false)
  return
 if b.mode=="dodge" and match_time<b.until: return
 if dodge83(u,c,b): return
 if pending.has(u.id) or pending_casts.has(u.id): return
 if defensive83(u,c,escape,false): return
 if b.mode=="retreat" and match_time<b.until and c.near<9.0:
  order83(u,b,"retreat",retreat_point83(u,c,{}))
  return
 if support83(u,c): return
 if relic83(u,c,b): return
 var enemy=select_enemy83(u,c,b)
 if not enemy.is_empty():
  var d=u.pos.distance_to(enemy.pos)
  var reach=attack_distance(u,enemy)
  var safe=safe_point83(u,enemy.pos)
  var enough=advantage>=.80 or hp_ratio83(enemy)<.23
  if offense83(u,c,enemy,advantage): return
  if d<=reach and (safe or safe_point83(u,u.pos)):
   if u["range"]>4.0 and d<reach*.52 and u.atk>.18 and enemy["range"]<3.0:
    var p=clamp_pos(u.pos+(u.pos-enemy.pos).normalized()*2.0)
    if safe_point83(u,p):
     order83(u,b,"kite",p,0,.30)
     return
   order83(u,b,"fight",u.pos,enemy.id)
   return
  if enough and ratio>threshold+.10 and safe and d<10.0 and (u.hero not in SUPPORT83 or c.ally_near>0):
   order83(u,b,"fight",enemy.pos,enemy.id)
   return
 # Protect a threatened nearby allied structure before leaving to siege.
 if c.near>6.0 and defend83(u,c,b): return
 if c.near>6.0 and siege83(u,c,b): return
 if farm83(u,c,b): return
 var side=1.0 if u.team==0 else -1.0
 var desired_x=66.0*side
 if c.front>-INF:
  var spacing=1.0 if u.hero in TANK83 else (3.0 if u["range"]>4.0 else 1.8)
  desired_x=(c.front-spacing)*side
 var lane_z=clampf(float((u.id%5)-2)*1.4,-3.5,3.5)
 var p=clamp_pos(Vector3(desired_x,0,lane_z))
 var obj=objective81(u,true)
 if not obj.is_empty() and c.near>9.0 and c.cover>0 and u.pos.distance_to(obj.pos)<17.0:
  p=clamp_pos(obj.pos-Vector3(side*maxf(2.0,attack_distance(u,obj)-.25),0,0))
 if not safe_point83(u,p):
  var t=danger83(u,p)
  p=clamp_pos(t.pos-Vector3(side*(t["range"]+1.2),0,0))
 order83(u,b,"advance",p)

func defend83(u:Dictionary,c:Dictionary,b:Dictionary)->bool:
 var best={}
 var value=INF
 for tower in structures78:
  if tower.team!=u.team or tower.dead or tower.kind not in ["tower","core"] or tower.get("fountain",false): continue
  if u.pos.distance_to(tower.pos)>18: continue
  var pressured=false
  var intruder={}
  for enemy in c.enemies:
   if enemy.pos.distance_to(tower.pos)<7.5:
    pressured=true
    if intruder.is_empty() or hp_ratio83(enemy)<hp_ratio83(intruder): intruder=enemy
  for v in c.farm:
   if v.pos.distance_to(tower.pos)<6.5: pressured=true
  if not pressured: continue
  var d=u.pos.distance_to(tower.pos)
  if d<value:
   value=d
   best={"tower":tower,"intruder":intruder}
 if best.is_empty(): return false
 var tower=best.tower
 var e:Dictionary=best.intruder
 if not e.is_empty() and u.pos.distance_to(e.pos)<=attack_distance(u,e) and safe_point83(u,u.pos):
  order83(u,b,"defend",u.pos,e.id)
  return true
 var side=1.0 if u.team==0 else -1.0
 var p=clamp_pos(tower.pos+Vector3(-side*(3.0 if u["range"]>4 else 1.8),0,clampf(u.pos.z,-3.0,3.0)*.35))
 if not safe_point83(u,p): return false
 if u.pos.distance_to(p)<1.0: return false
 order83(u,b,"defend",p)
 return true
