extends "res://scripts/items_v89.gd"

const AKANE_Q_RANGE816=5.0
const AKANE_Q_TIP832=.80
var akane_aim_mat832:StandardMaterial3D
const AKANE_Q_HALF816=PI*38.0/180.0
var akane_aim816:MeshInstance3D
var akane_skill812=false
var akane_bleeds812:Dictionary={}
var akane_energy_ui812=false

const AKANE_E_RANGE820=5.5
const AKANE_DASH_SPEED831=22.0
const AKANE_E_RECAST_DELAY833=.40
const AKANE_Q_LOCK835=.25
const AKANE_R_MAX834=15.0
const AKANE_R_KILL834=3.0
const AKANE_R_ASSIST834=2.0
const AKANE_R_ASSIST_WINDOW834=10.0
var akane_aim_power831=false
var akane_bleed_serial831=0
const AKANE_E_WIDTH820=.85
const AKANE_R_RANGE820=4.8
var akane_reverse820=false
var akane_mirror820=Vector3.RIGHT

func akane_awake820(u:Dictionary)->bool:
 return float(u.get("akane_awake_until820",0.0))>match_time

func akane_q_power831(u:Dictionary)->bool:
 return float(u.get("akane_q_until820",0.0))>match_time and (bool(u.get("akane_q_power820",false)) or akane_awake820(u))

func akane_sync_as820(u:Dictionary):
 var prior=maxf(1.0,float(u.get("akane_as_factor820",1.0)))
 var factor=1.0
 if akane_awake820(u): factor=1.15+.10*maxi(1,int(u.get("akane_r_rank820",1)))
 u["as"]=u["as"]/prior*factor
 u.akane_as_factor820=factor

func recalc(u:Dictionary,full:bool=false):
 var energy=float(u.get("mp",200.0))
 super.recalc(u,full)
 if u.kind=="hero" and u.hero==0:
  u.maxmp=200.0
  u.mp=200.0 if full else clampf(energy,0.0,200.0)
  u.akane_as_factor820=1.0
  akane_sync_as820(u)

func passive_meter(u:Dictionary)->Array:
 if u.hero==0:
  if akane_awake820(u): return [maxf(0.0,float(u.akane_awake_until820)-match_time),AKANE_R_MAX834,"혈월 각성 · 강화 조건 완화"]
  if float(u.get("akane_e_free820",0.0))>match_time: return [maxf(0.0,float(u.akane_e_free820)-match_time),3.0,"잔영보 · 재돌진 준비"]
  if float(u.get("akane_q_until820",0.0))>match_time: return [maxf(0.0,float(u.akane_q_until820)-match_time),3.0,"혈월참 · 강화 역베기" if akane_q_power831(u) else "월영참 · 역베기"]
  return [0.0,1.0,"검술의 극의 · 스킬별 강화"]
 return super.passive_meter(u)

func skill_cast_time75(hero:int,slot:int)->float:
 if hero==0: return .30 if slot==3 else 0.0
 return super.skill_cast_time75(hero,slot)

func akane_enemy812(u:Dictionary,v:Dictionary)->bool:
 return not v.dead and v.team!=u.team and v.kind not in ["tower","core"] and visible_to(v,u.team)

func akane_face812(u:Dictionary,p:Vector3)->Vector3:
 var dir=p-u.pos
 dir.y=0.0
 if dir.length_squared()<.001: dir=Vector3(sin(u.yaw),0,cos(u.yaw))
 dir=dir.normalized()
 u.yaw=atan2(dir.x,dir.z)
 return dir

func akane_cost820(u:Dictionary,i:int)->float:
 if i==2 and float(u.get("akane_e_free820",0.0))>match_time: return 0.0
 return float(D.HEROES[0].cost[i])

func akane_pose_locked833(u:Dictionary)->bool:
 return u.kind=="hero" and u.hero==0 and not u.dead and int(u.get("akane_pose814",-1)) in [0,1] and float(u.get("akane_pose_until814",0.0))>match_time

func akane_ready812(u:Dictionary,i:int)->bool:
 return (not akane_pose_locked833(u) or (i==2 and u.akane_pose814==0)) and not u.dead and (i in [0,1] or not u.has("akane_dash831")) and u.stun<=0.0 and u.cd[i]<=0.0 and skill_rank(u,i)>0 and u.mp>=akane_cost820(u,i) and float(u.get("stasis83_until",0.0))<=match_time and (not u.has("cast75") or u.get("release75",false))

func akane_dash_end820(u:Dictionary,_p:Vector3,dir:Vector3)->Vector3:
 var start:Vector3=u.pos
 var end=clamp_pos(start+dir*AKANE_E_RANGE820)
 var last=start
 for j in range(1,29):
  var q=clamp_pos(start.lerp(end,float(j)/28.0))
  if not hard_clear78(u,q): break
  last=q
 return last

func akane_cd820(u:Dictionary,i:int,rank:int)->float:
 var cd=[5.0-.25*(rank-1),18.0-(rank-1),12.0-(rank-1),80.0-15.0*(rank-1)][i]
 return float(cd)*100.0/(100.0+u.haste)

func akane_recast820(u:Dictionary,i:int,window:float):
 if i==0: u.akane_q_until820=match_time+window
 else: u.akane_e_reset_until812=match_time+window
 u.cd[i]=AKANE_Q_LOCK835 if i==0 else AKANE_E_RECAST_DELAY833

func akane_hit820(u:Dictionary,v:Dictionary,raw:float,dir:Vector3)->bool:
 var before=float(v.hp)+float(v.shield)
 damage(v.id,u.id,raw,"physical")
 var hit=before>float(v.hp)+float(v.shield)+.01
 if hit and v.kind=="hero": akane_fx_send812(5,v.pos,v.pos+dir)
 return hit

func cast(u:Dictionary,i:int,p:Vector3):
 if u.hero!=0 or i<0 or i>=4:
  super.cast(u,i,p)
  return
 if not p.is_finite() or not akane_ready812(u,i): return
 var start:Vector3=u.pos
 var dir=akane_face812(u,p) if i!=3 else Vector3(sin(u.yaw),0,cos(u.yaw))
 if i==3 and not u.get("release75",false):
  if start_skill75(u,i,start,0):
   akane_fx_send812(8,start,start+dir)
   emit_fx81("akane_charge820",start,2)
  return
 var destination=start
 if i==2:
  destination=akane_dash_end820(u,p,dir)
  if destination.distance_to(start)<.35: return
  if u.owner==0 and not unsafe_tower(u,destination).is_empty(): return
 var rank=skill_rank(u,i)
 var q_second=i==0 and float(u.get("akane_q_until820",0.0))>match_time
 var e_free=i==2 and float(u.get("akane_e_free820",0.0))>match_time
 var q_saved=q_second and akane_q_power831(u)
 cancel_attack(u); pending_casts.erase(u.id)
 u.mp-=akane_cost820(u,i)
 u.cd[i]=akane_cd820(u,i,rank)
 u.attack_anim=AKANE_Q_LOCK835 if i==0 else .28
 if i!=2 or not akane_pose_locked833(u):
  u.akane_pose814=i
  u.akane_pose_reverse820=q_second
  u.akane_pose_from814=match_time
  u.akane_pose_until814=match_time+[AKANE_Q_LOCK835,.65,.34,.70][i]
 if i in [0,1] and not u.has("akane_dash831"):
  u.dest=u.pos; u.target=0; u.attack_move=false; u.moving=false
  u.portal70=false
 if "spellblade76" in u.get("v71_effects",[]): u.spellblade76_until=match_time+3.0
 match i:
  0:
   u.cut932=[match_time,dir,rank,q_second,q_saved]
  1:
   u.akane_parry_until812=match_time+.65
   u.akane_parry_start820=match_time
   u.guard_reward937=false
   u.guard_return937=false
   u.akane_parry_dir812=dir
   u.akane_parry_rank812=rank
   akane_fx_send812(1,start,start+dir*1.7,u.id)
   emit_fx81("akane_w817",start,2)
  2:
   u.akane_e_reset_until812=0.0
   u.akane_e_free820=0.0
   if e_free:
    u.cd[2]=maxf(.75,float(u.get("akane_e_cd_until812",0.0))-match_time)
   else:
    u.akane_e_cd_until812=match_time+u.cd[2]
   u.cd[1]=0.0
   u.akane_dash831={"start":match_time,"end":destination,"dir":dir,"raw":(35.0+20.0*(rank-1)+u.ad*.50+maxf(0.,u.ad-D.HEROES[0].ad-(u.level-1)*3.8)*.14)*(1.40 if e_free else 1.0),"second":e_free,"hit":[],"first":false,"champion":false,"awake":akane_awake820(u)}
   u.dest=destination; u.target=0; u.attack_move=false; u.moving=true
   akane_fx_send812(10 if e_free else 2,start,destination)
   emit_fx81("akane_dash2931" if e_free else "akane_e817",start,2)
  3:
   item_ult821(u)
   u.akane_awake_start820=match_time
   u.akane_awake_until820=match_time+6.0
   u.akane_r_rank820=rank
   var connected=false
   akane_sync_as820(u)
   akane_skill812=true
   for v in units.values():
    if not akane_enemy812(u,v) or v.pos.distance_to(start)>AKANE_R_RANGE820: continue
    if v.kind=="hero":
     v.akane_mark_src820=u.id
     v.akane_mark_until820=match_time+6.0
    if akane_hit820(u,v,85.0+70.0*(rank-1)+u.ad*.72,dir): connected=true
   akane_skill812=false
   akane_fx_send812(3,start,start+dir*2.0)
   emit_fx81("akane_r817",start,2)
   if connected: emit_fx81("akane_rhit931",start,2)

func cut932(u,at,dir,rank,q_second,powered):
 var start:Vector3=u.pos

 var raw=(35.0+18.0*(rank-1)+u.ad*.55) if not q_second else (45.0+22.0*(rank-1)+u.ad*.68)
 if q_second: raw+=minf(70.,maxf(0.,u.maxhp-D.HEROES[0].hp-(u.level-1)*79.)*.04)
 if powered: raw*=1.30
 var half=AKANE_Q_HALF816*(1.30 if powered else 1.0)
 if q_second:
  u.cd[0]=maxf(.75,float(u.get("akane_q_cd_end820",0.0))-match_time)
  u.akane_q_until820=0.0; u.akane_q_power820=false
 else:
  u.akane_q_cd_end820=match_time+u.cd[0]
 var hit_any=false
 var hero_hits=0
 var edge_hit=false
 akane_skill812=true
 u.akane_q_pen831=powered
 for v in units.values():
  if not akane_enemy812(u,v): continue
  var delta:Vector3=v.pos-start
  var d=delta.length()
  if d>AKANE_Q_RANGE816 or (d>.1 and delta.normalized().dot(dir)<cos(half)): continue
  if akane_hit820(u,v,raw*(1.20 if d>=AKANE_Q_RANGE816*AKANE_Q_TIP832 else 1.0),dir):
   hit_any=true
   if v.kind=="hero":
    hero_hits+=1
    if d>=AKANE_Q_RANGE816*AKANE_Q_TIP832: edge_hit=true
 u.akane_q_pen831=false
 akane_skill812=false
 if not q_second and (hit_any or akane_awake820(u)):
  u.akane_q_power820=edge_hit or akane_awake820(u)
  akane_recast820(u,0,3.0)
  u.cd[0]=maxf(.01,AKANE_Q_LOCK835-(match_time-at))
  if u.akane_q_power820: akane_fx_send812(11,u.pos,u.pos+dir)
 elif not q_second: u.akane_q_power820=false
 if q_second and hit_any:
  var bonus_ad=maxf(0.0,u.ad-D.HEROES[0].ad-(u.level-1)*3.8)
  var recovery=25.0+10.0*(rank-1)+bonus_ad*.25
  heal(u,recovery*(1.0+.25*mini(2,hero_hits-1)) if hero_hits>0 else recovery*.20)
  akane_fx_send812(14,u.pos,u.pos+dir)
 akane_fx_send812(7 if powered else (6 if q_second else 0),start,start+dir*AKANE_Q_RANGE816)
 var slash="akane_reverse931" if powered else ("akane_q2_820" if q_second else "akane_q817")
 emit_fx81(slash,start,2)
 if hit_any: emit_fx81("akane_edge931" if edge_hit and not q_second else "akane_cut931",start,2)

func basic_attack(u:Dictionary,v:Dictionary):
 if u.kind!="hero" or u.hero!=0:
  super.basic_attack(u,v)
  return
 var before=v.hp+v.shield
 var target=v.pos
 super.basic_attack(u,v)
 if before<=v.hp+v.shield and not v.dead: return
 var variant=(int(u.get("akane_visual_attack_id867",1))-1)%3
 var reach=clampf(u.pos.distance_to(target),1.25,2.65)
 var axis=(target-u.pos).normalized()
 if axis.is_zero_approx(): axis=Vector3(sin(u.yaw),0,cos(u.yaw))
 akane_fx_send812(16+variant,u.pos,u.pos+axis*reach)
 emit_fx81("katana929_"+str(variant),target,2)

func akane_parry812(v:Dictionary,src:int,raw:float,dtype:String,incoming:Vector3)->bool:
 return guard_hit937(v,src,raw,dtype,incoming,true)

func guard_hit937(v:Dictionary,src:int,raw:float,dtype:String,incoming:Vector3,missile:bool)->bool:
 if v.kind!="hero" or v.hero!=0 or v.dead or v.get("practice_dummy87",false): return false
 if float(v.get("akane_parry_until812",0.0))<=match_time or (not missile and dtype not in ["physical","magic"]) or raw<=0.0: return false
 var a:Dictionary=units.get(src,{})
 if a.is_empty() or a.team==v.team or a.kind in ["tower","core"]: return false
 var dir:Vector3=v.get("akane_parry_dir812",Vector3(sin(v.yaw),0,cos(v.yaw)))
 incoming.y=0.0
 if incoming.dot(dir)<-.00001: return false
 v.akane_block_src820=src
 v.akane_block_frame820=match_time
 v.block_id937=v.get("block_id937",0)+1
 var perfect=match_time-float(v.get("akane_parry_start820",match_time))<=.20
 var enhanced=perfect or akane_awake820(v)
 var reward=not v.get("guard_reward937",false)
 if reward:
  v.guard_reward937=true
  v.mp=minf(v.maxmp,v.mp+40.0)
 var rank=int(v.get("akane_parry_rank812",1))
 if missile and not v.get("guard_return937",false):
  v.guard_return937=true
  var counter=(45.0+22.0*(rank-1)+v.ad*.62)*1.5*(1.5 if perfect else 1.0)
  var before=shots.size()
  projectile(v,v.pos+dir*9.0,counter,"physical",0,false,20.0,.38)
  if shots.size()>before:
   shots[-1].life=.43
   shots[-1].structure_ok=false
   shots[-1].akane_reflected812=true
   shots[-1].perfect885=perfect
   shots[-1].akane_counter_stun820=0.0
 if enhanced and reward:
  var bonus_ad=maxf(0.0,v.ad-D.HEROES[0].ad-(v.level-1)*3.8)
  v.shield=maxf(v.shield,80.0+15.0*(rank-1)+bonus_ad*.40)
  v.shield_time=maxf(v.shield_time,3.0)
  akane_fx_send812(13,v.pos,v.pos+dir)
 # Launch flash is stationary; the live projectile owns its entire trail.
 effect(v.pos,.68,Color("ffb3c6") if perfect else Color("ff557e"),.16)
 emit_fx81("akane_perfect820" if perfect else "akane_parry817",v.pos,2)
 return true

func damage(id:int,src:int,raw:float,dtype:String):
 var v:Dictionary=units.get(id,{})
 var a:Dictionary=units.get(src,{})
 if not akane_projectile812 and not v.is_empty() and not a.is_empty():
  if guard_hit937(v,src,raw,dtype,a.pos-v.pos,false): return
 if not a.is_empty() and not v.is_empty() and a.kind=="hero" and a.hero==0 and v.kind=="hero" and attack_source and not akane_skill812 and dtype=="physical" and akane_awake820(a) and int(v.get("akane_mark_src820",0))==src and float(v.get("akane_mark_until820",0.0))>match_time:
  raw+=15.0+10.0*int(a.get("akane_r_rank820",1))+.15*a.ad
 if akane_reflected812 and not v.is_empty() and a.get("hero",-1)==0:
  var life=v.hp+v.shield
  super.damage(id,src,raw,dtype)
  if v.hp+v.shield<life: emit_fx81("akane_counter931",v.pos,2)
  return
 super.damage(id,src,raw,dtype)

func akane_finish_dash831(u:Dictionary):
 if not u.has("akane_dash831"): return
 var dash_info:Dictionary=u.akane_dash831
 u.erase("akane_dash831")
 u.moving=false
 u.dest=u.pos; u.target=0; u.attack_move=false
 if not u.dead and not bool(dash_info.second) and (bool(dash_info.champion) or bool(dash_info.awake) or akane_awake820(u)):
  u.akane_e_free820=match_time+3.0
  akane_recast820(u,2,3.0)
  u.cd[2]=AKANE_E_RECAST_DELAY833
  akane_fx_send812(11,u.pos,u.pos+dash_info.dir)

func akane_dash_tick831(u:Dictionary,dt:float):
 var info:Dictionary=u.akane_dash831
 var old:Vector3=u.pos
 var next:Vector3=old.move_toward(info.end,AKANE_DASH_SPEED831*dt)
 if not hard_clear78(u,next):
  akane_finish_dash831(u)
  return
 u.phase932=match_time+.40
 move_index80(u,next)
 if not akane_pose_locked833(u): u.yaw=atan2(info.dir.x,info.dir.z)
 u.moving=true
 var hits=[]
 for v in units.values():
  if not akane_enemy812(u,v) or v.id in info.hit: continue
  if segment_dist(v.pos,old,next)>AKANE_E_WIDTH820: continue
  hits.append(v)
 var direction:Vector3=info.dir
 hits.sort_custom(func(a,b): return (a.pos-old).dot(direction)<(b.pos-old).dot(direction))
 akane_skill812=true
 for v in hits:
  if u.dead: break
  info.hit.append(v.id)
  var first_champ=v.kind=="hero" and not bool(info.first)
  if v.kind=="hero": info.first=true
  if not akane_hit820(u,v,float(info.raw)*.60,direction): continue
  if not info.has("contact931"):
   info.contact931=true
   emit_fx81("akane_dashhit931",v.pos,2)
  if v.kind=="hero":
   info.champion=true
   v.akane_e_src820=u.id
   v.akane_e_until820=match_time+4.0
   if v.dead:
    u.cd[2]=AKANE_E_RECAST_DELAY833; u.akane_e_cd_until812=0.0
   elif first_champ and not bool(info.second):
    v.stun=maxf(v.stun,.85)
    akane_fx_send812(15,v.pos,v.pos+direction)
  if not v.dead:
   akane_bleed_serial831+=1
   akane_bleeds812[akane_bleed_serial831]={"src":u.id,"id":v.id,"left":3,"next":match_time+.5,"raw":float(info.raw)*.40/3.0}
   v.akane_bleed_until831=maxf(float(v.get("akane_bleed_until831",0.0)),match_time+1.5)
 akane_skill812=false
 if u.has("akane_dash831") and (u.dead or next.distance_to(info.end)<.015): akane_finish_dash831(u)

func act_unit(u:Dictionary,dt:float):
 if u.has("akane_dash831"):
  akane_dash_tick831(u,dt)
  return
 if akane_pose_locked833(u):
  u.moving=false
  return
 super.act_unit(u,dt)

func hero_ai(u:Dictionary):
 if akane_pose_locked833(u) or u.has("akane_dash831"): return
 super.hero_ai(u)

func akane_reset820(u:Dictionary):
 u.erase("cut932")
 u.erase("akane_dash831")
 u.akane_q_pen831=false
 u.akane_bleed_until831=0.0
 for key in ["akane_q_until820","akane_e_reset_until812","akane_e_free820","akane_parry_until812","akane_awake_until820","akane_mark_until820","akane_e_until820","akane_pose_until814"]: u[key]=0.0
 u.akane_q_power820=false
 akane_sync_as820(u)

func kill(v:Dictionary,src:int):
 var was_alive=not v.dead
 var participation:Dictionary=v.get("akane_damage_times834",{}).duplicate()
 super.kill(v,src)
 if not was_alive or not v.dead or v.kind!="hero": return
 v.erase("akane_damage_times834")
 if v.hero==0: akane_reset820(v)
 for a in units.values():
  if a.kind!="hero" or a.hero!=0 or a.dead or a.team==v.team: continue
  if int(v.get("akane_e_src820",0))==a.id and float(v.get("akane_e_until820",0.0))>=match_time:
   a.cd[2]=AKANE_E_RECAST_DELAY833
   a.akane_e_reset_until812=0.0
   a.akane_e_cd_until812=0.0
   v.akane_e_until820=0.0
  if akane_awake820(a):
   var extension=0.0
   if a.id==src: extension=AKANE_R_KILL834
   elif match_time-float(participation.get(a.id,-1000.0))<=AKANE_R_ASSIST_WINDOW834: extension=AKANE_R_ASSIST834
   if extension>0.0:
    var previous=a.akane_awake_until820
    a.akane_awake_until820=minf(float(a.akane_awake_start820)+AKANE_R_MAX834,float(a.akane_awake_until820)+extension)
    if a.akane_awake_until820>previous: emit_fx81("akane_extend931",a.pos,2)

func respawn(u:Dictionary):
 super.respawn(u)
 u.erase("akane_damage_times834")
 if u.hero==0: akane_reset820(u)

func simulate(dt:float):
 super.simulate(dt)
 for u in units.values():
  if u.has("cut932") and match_time>=u.cut932[0]+.105:
   var args=u.cut932
   u.erase("cut932")
   if not u.dead: cut932(u,args[0],args[1],args[2],args[3],args[4])
 for key in akane_bleeds812.keys():
  var bleed:Dictionary=akane_bleeds812[key]
  if not units.has(bleed.id) or units[bleed.id].dead or not units.has(bleed.src):
   akane_bleeds812.erase(key); continue
  if match_time<float(bleed.next): continue
  var target:Dictionary=units[bleed.id]
  item_damage821(int(bleed.id),int(bleed.src),float(bleed.raw),"physical")
  akane_fx_send812(12,target.pos,target.pos+Vector3.FORWARD)
  bleed.left-=1; bleed.next=float(bleed.next)+.5
  if bleed.left<=0: akane_bleeds812.erase(key)
 for u in units.values():
  if u.kind!="hero" or u.hero!=0 or u.dead: continue
  akane_sync_as820(u)
  if u.has("akane_dash831") and u.stun>0.0: akane_finish_dash831(u)
  var q=float(u.get("akane_q_until820",0.0))
  if q>0.0 and match_time>=q:
   u.cd[0]=maxf(0.0,float(u.get("akane_q_cd_end820",0.0))-match_time)
   u.akane_q_until820=0.0; u.akane_q_power820=false
  var reset=float(u.get("akane_e_reset_until812",0.0))
  if reset>0.0 and match_time>=reset:
   u.cd[2]=maxf(0.0,float(u.get("akane_e_cd_until812",0.0))-match_time)
   u.akane_e_reset_until812=0.0; u.akane_e_free820=0.0

func clear_match():
 if is_instance_valid(akane_aim816): akane_aim816.queue_free()
 akane_aim816=null
 for fx in akane_trails814:
  if is_instance_valid(fx.node): fx.node.queue_free()
 akane_trails814.clear()
 akane_bleeds812.clear()
 akane_bleed_serial831=0
 akane_skill812=false
 super.clear_match()

func bot_ready83(u:Dictionary,i:int)->bool:
 if u.hero==0 and i>=0 and i<4: return akane_ready812(u,i)
 return super.bot_ready83(u,i)

func bot_cast83(u:Dictionary,i:int,p:Vector3)->bool:
 if u.hero!=0 or i<0 or i>=4: return super.bot_cast83(u,i,p)
 if not akane_ready812(u,i): return false
 var cd=float(u.cd[i])
 var before=float(u.mp)
 cast(u,i,p)
 return u.has("cast75") or u.has("akane_dash831") or u.cd[i]>cd or u.mp<before

func bot_fight83(u:Dictionary,e:Dictionary,enemies:Array,advantage:float)->bool:
 if u.hero!=0: return super.bot_fight83(u,e,enemies,advantage)
 var dist=u.pos.distance_to(e.pos)
 var hp=u.hp/u.maxhp
 var count=0
 var empowered=akane_q_power831(u) or akane_awake820(u)
 var threat=bot_threat829(u,.30)
 for v in enemies:
  if not v.dead and v.pos.distance_to(u.pos)<=AKANE_R_RANGE820: count+=1
 # Face a real incoming attack rather than the currently selected enemy.
 if not threat.is_empty() and float(threat.eta)<=.23 and bot_cast83(u,1,threat.point): return true
 if hp<.29 and advantage<0.0:
  var escape=clamp_pos(u.pos+(u.pos-e.pos).normalized()*AKANE_E_RANGE820)
  if unsafe_tower(u,escape).is_empty() and escape.distance_to(e.pos)>dist+1.0 and bot_cast83(u,2,escape): return true
 if dist<=AKANE_R_RANGE820 and (count>=2 or e.hp/e.maxhp<.37 or (empowered and advantage>.4)) and hp>.30 and bot_cast83(u,3,u.pos): return true
 var q_second=float(u.get("akane_q_until820",0.0))>match_time
 var free_dash=float(u.get("akane_e_free820",0.0))>match_time
 if q_second and dist<=AKANE_Q_RANGE816 and bot_cast83(u,0,e.pos): return true
 if not q_second and dist>=4.0 and (dist>AKANE_E_RANGE820 or not bot_ready83(u,2) or advantage<-.3) and dist<=AKANE_Q_RANGE816 and bot_cast83(u,0,e.pos): return true
 if free_dash and hp<.55 and advantage<.1:
  var retreat=clamp_pos(u.pos+(u.pos-e.pos).normalized()*AKANE_E_RANGE820)
  if unsafe_tower(u,retreat).is_empty() and bot_cast83(u,2,retreat): return true
 if dist<=AKANE_E_RANGE820+.4 and dist>2.1 and hp>.43 and (u.mp>=80 or free_dash or e.hp/e.maxhp<.22) and bot_dash_safe829(u,e.pos,AKANE_E_RANGE820,enemies,advantage):
  if bot_cast83(u,2,e.pos+(e.pos-u.pos).normalized()*.8): return true
 if dist<=AKANE_Q_RANGE816 and bot_cast83(u,0,e.pos): return true
 if dist<=attack_distance(u,e):
  bot_attack83(u,e,"교전")
  return true
 if hp>.4 and advantage>-.15 and dist<attack_distance(u,e)+3.0 and unsafe_tower(u,e.pos).is_empty():
  bot_attack83(u,e,"추격")
  return true
 return false

func akane_fx_send812(i:int,start:Vector3,end:Vector3,follow:int=-1):
 akane_fx812(i,start,end,follow)
 if hosting: akane_fx812.rpc(i,start,end,follow)

var akane_trails814:Array=[]
var akane_trail_material814:StandardMaterial3D

func trail_material814()->StandardMaterial3D:
 if akane_trail_material814==null:
  akane_trail_material814=StandardMaterial3D.new()
  akane_trail_material814.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  akane_trail_material814.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  akane_trail_material814.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
  akane_trail_material814.cull_mode=BaseMaterial3D.CULL_DISABLED
  akane_trail_material814.vertex_color_use_as_albedo=true
  akane_trail_material814.disable_receive_shadows=true
 return akane_trail_material814

@rpc("authority","call_remote","unreliable")
func akane_fx812(i:int,start:Vector3,end:Vector3,follow:int=-1):
 if i<0 or i>18: return
 if akane_trails814.size()>=24:
  var old:Dictionary=akane_trails814.pop_front()
  if is_instance_valid(old.node): old.node.queue_free()
 var n=MeshInstance3D.new()
 var mesh=ImmediateMesh.new()
 n.mesh=mesh
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 world.add_child(n)
 n.position=start
 var duration=float([.30,.65,.44,.76,.42,.29,.32,.37,.30,.50,.48,.35,.32,.65,.55,.45,.175,.175,.20][i])
 akane_trails814.append({"follow":follow,"node":n,"mesh":mesh,"kind":i,"delta":end-start,"age":0.0,"total":duration})
 draw_trail814(akane_trails814[-1])

func trail_vert814(mesh:ImmediateMesh,p:Vector3,c:Color):
 mesh.surface_set_color(c)
 if akane_reverse820: p-=akane_mirror820*2.0*p.dot(akane_mirror820)
 mesh.surface_add_vertex(p)

func trail_quad814(mesh:ImmediateMesh,a:Vector3,b:Vector3,c:Vector3,d:Vector3,ca:Color,cb:Color,cc:Color,cd:Color):
 trail_vert814(mesh,a,ca); trail_vert814(mesh,b,cb); trail_vert814(mesh,c,cc)
 trail_vert814(mesh,a,ca); trail_vert814(mesh,c,cc); trail_vert814(mesh,d,cd)

func arc_point814(angle:float,radius:float,y:float)->Vector3:
 return Vector3(sin(angle)*radius,y,cos(angle)*radius)

func draw_arc814(mesh:ImmediateMesh,facing:float,lo:float,hi:float,radius:float,alpha:float,height:float):
 var span=maxf(.001,hi-lo)
 var steps=clampi(ceili(span*18.0),3,96)
 for j in range(steps):
  var t0=float(j)/steps
  var t1=float(j+1)/steps
  var a=facing+lerpf(lo,hi,t0)
  var b=facing+lerpf(lo,hi,t1)
  var fade0=pow(t0,.65)*alpha
  var fade1=pow(t1,.65)*alpha
  var w0=radius*.38*pow(sin(PI*clampf(t0,.02,.98)),.55)
  var w1=radius*.38*pow(sin(PI*clampf(t1,.02,.98)),.55)
  var y0=height+.20*sin(t0*PI)
  var y1=height+.20*sin(t1*PI)
  var red0=Color(.95,.035,.16,.60*fade0)
  var red1=Color(1.0,.06,.25,.74*fade1)
  var hot0=Color(1.0,.88,.86,.98*fade0)
  var hot1=Color(1.0,.98,.94,fade1)
  var clear=Color(.42,.005,.05,0)
  trail_quad814(mesh,arc_point814(a,radius-w0*1.20,y0-.20),arc_point814(b,radius-w1*1.20,y1-.20),arc_point814(b,radius-w1*.35,y1),arc_point814(a,radius-w0*.35,y0),clear,clear,Color(1,.01,.16,.28*fade1),Color(1,.01,.16,.28*fade0))
  trail_quad814(mesh,arc_point814(a,radius-w0,y0-.14),arc_point814(b,radius-w1,y1-.14),arc_point814(b,radius-.09,y1),arc_point814(a,radius-.09,y0),clear,clear,red1,red0)
  trail_quad814(mesh,arc_point814(a,radius-.10,y0),arc_point814(b,radius-.10,y1),arc_point814(b,radius+.025,y1),arc_point814(a,radius+.025,y0),red0,red1,hot1,hot0)
  trail_quad814(mesh,arc_point814(a,radius+.025,y0),arc_point814(b,radius+.025,y1),arc_point814(b,radius+.35,y1+.04),arc_point814(a,radius+.35,y0+.04),hot0,hot1,clear,clear)
 # Short glints move with the cutting edge rather than filling the attack circle.
 for j in range(7):
  var f=float(j)/7.0
  var angle=facing+hi-span*.12*f
  var tangent=Vector3(cos(angle),0,-sin(angle))
  var p=arc_point814(angle,radius+.08+.20*f,height+.12+.10*f)
  var col=Color(1.0,.48+.3*f,.64,alpha*(1.0-f))
  trail_vert814(mesh,p-tangent*.23,col)
  trail_vert814(mesh,p+tangent*.08+Vector3.UP*.065,col)
  trail_vert814(mesh,p+tangent*.48,Color(1.0,.1,.25,0))

func akane_spark816(mesh:ImmediateMesh,p:Vector3,dir:Vector3,length:float,width:float,alpha:float):
 var d=dir.normalized()
 if d.length_squared()<.001: d=Vector3.RIGHT
 var side=d.cross(Vector3.UP).normalized()
 if side.length_squared()<.001: side=Vector3.RIGHT
 var hot=Color(1,.96,.86,alpha)
 var pink=Color(1,.18,.40,alpha)
 var clear=Color(1,.03,.15,0)
 var head=p+d*length*.35
 var tail=p-d*length
 for axis in [side,Vector3.UP]:
  trail_quad814(mesh,tail,p+axis*width,head,p-axis*width,clear,pink,hot,pink)

func akane_particles816(mesh:ImmediateMesh,facing:float,half:float,radius:float,age:float,travel:float,count:int):
 for j in range(count):
  var f=float(j)/maxf(1.0,float(count-1))
  var t=age-travel*f*.85
  if t<0.0 or t>.40: continue
  var fade=1.0-t/.40
  var angle=facing-half+half*2.0*f
  var r=radius*(.65+.30*fposmod(float(j)*.618,1.0))
  var pos=arc_point814(angle+sin(float(j)*17.0)*t*.25,r+t*.3,.50+t*(1.0+fposmod(float(j)*.37,1.0)))
  var tangent=Vector3(cos(angle),.18,-sin(angle))
  var size=.10+.16*fposmod(float(j)*.71,1.0)
  akane_spark816(mesh,pos,tangent,size*2.3,size*.50,fade*.86)

func akane_flash816(mesh:ImmediateMesh,p:Vector3,facing:float,age:float,scale:float):
 var fade=1.0-smoothstep(.025,.25,age)
 var d=Vector3(sin(facing),0,cos(facing))
 for j in range(8):
  var angle=TAU*float(j)/8.0
  var direction=d.rotated(Vector3.UP,angle)
  var pos=p+direction*age*2.3+Vector3.UP*(.1+age)
  akane_spark816(mesh,pos,direction,(.37+.4*float(j%2))*scale,.075*scale,fade)
 akane_spark816(mesh,p,Vector3.UP,.65*scale,.10*scale,fade)

# Full hit area: a short ground-level translucent footprint and a rotating radial sheet.
# All radial samples are kept inside the actual skill angle/radius.
func akane_area817(mesh:ImmediateMesh,facing:float,half:float,radius:float,age:float,life:float,travel:float,power:float):
 var fade=1.0-smoothstep(travel,life,age)
 var sweep=lerpf(-half,half,smoothstep(0.0,travel,age+.025))
 var steps=36 if half<PI else 80
 var center=Vector3(0,.09,0)
 var base_alpha=.19*fade
 var inner=Color(.74,.018,.10,base_alpha*.68)
 var rim=Color(1,.08,.25,base_alpha*1.5)
 for j in range(steps):
  var a=lerpf(-half,half,float(j)/steps)
  var b=lerpf(-half,half,float(j+1)/steps)
  var a0=facing+a
  var a1=facing+b
  # Continuous soft floor color throughout the true hit area, not only at its rim.
  trail_vert814(mesh,center,inner)
  trail_vert814(mesh,arc_point814(a0,radius,.09),rim)
  trail_vert814(mesh,arc_point814(a1,radius,.09),rim)
  # Sweeping light from hilt to tip, bright at the moving front with a long translucent wake.
  var e0=exp(-pow((a-sweep)/maxf(.12,half*.28),2.0))
  var e1=exp(-pow((b-sweep)/maxf(.12,half*.28),2.0))
  var c0=Color(1,.06,.24,fade*(.10+.50*e0)*power)
  var c1=Color(1,.10,.31,fade*(.10+.50*e1)*power)
  var hot0=Color(1,.65,.72,fade*.47*e0)
  var hot1=Color(1,.78,.80,fade*.47*e1)
  trail_quad814(mesh,arc_point814(a0,radius*.08,.20),arc_point814(a1,radius*.08,.20),arc_point814(a1,radius*.53,.48),arc_point814(a0,radius*.53,.48),Color(1,.05,.15,.12*fade),Color(1,.05,.15,.12*fade),c1,c0)
  trail_quad814(mesh,arc_point814(a0,radius*.53,.48),arc_point814(a1,radius*.53,.48),arc_point814(a1,radius,.61),arc_point814(a0,radius,.61),c0,c1,hot1,hot0)
  var wave=radius*clampf(.20+age/travel*.80,.20,1.0)
  var w=.085+radius*.024
  var pulse=Color(1,.36,.45,.40*fade)
  var clear=Color(1,.03,.15,0)
  trail_quad814(mesh,arc_point814(a0,maxf(.0,wave-w),.13),arc_point814(a1,maxf(.0,wave-w),.13),arc_point814(a1,wave,.15),arc_point814(a0,wave,.15),clear,clear,pulse,pulse)
 # Draw the exact outer 20% bonus zone, independently of the decorative slash.
 if half<PI:
  akane_tip_band832(mesh,facing,half,radius,.145,Color(1.0,.66,.13,.22*fade),Color(1.0,.88,.42,.88*fade))
 # Visible angular limits for Q; fade without lingering on the battlefield.
 if half<PI:
  for angle in [-half,half]:
   var a=facing+angle
   var tip=arc_point814(a,radius,.12)
   var side=Vector3(cos(a),0,-sin(a))*.045
   var edge=Color(1,.32,.45,.45*fade)
   trail_quad814(mesh,center-side,tip-side,tip+side,center+side,edge,edge,edge,edge)

func akane_tip_band832(mesh:ImmediateMesh,facing:float,half:float,radius:float,height:float,fill:Color,edge:Color):
 var inner=radius*AKANE_Q_TIP832
 var w=.048
 for j in range(40):
  var a=facing+lerpf(-half,half,float(j)/40.0)
  var b=facing+lerpf(-half,half,float(j+1)/40.0)
  trail_quad814(mesh,arc_point814(a,inner,height),arc_point814(b,inner,height),arc_point814(b,radius,height),arc_point814(a,radius,height),fill,fill,fill,fill)
  for r in [inner,radius-w]:
   trail_quad814(mesh,arc_point814(a,r,height+.009),arc_point814(b,r,height+.009),arc_point814(b,r+w,height+.009),arc_point814(a,r+w,height+.009),edge,edge,edge,edge)
 for a in [facing-half,facing+half]:
  var p0=arc_point814(a,inner,height+.009)
  var p1=arc_point814(a,radius,height+.009)
  var side=Vector3(cos(a),0,-sin(a))*.028
  trail_quad814(mesh,p0-side,p1-side,p1+side,p0+side,edge,edge,edge,edge)

func akane_guard817(mesh:ImmediateMesh,facing:float,age:float,life:float):
 var alpha=(1.0-smoothstep(life*.65,life,age))*(.55+.15*sin(age*23.0))
 var r=1.68
 for j in range(30):
  var a=facing+lerpf(-PI*.50,PI*.50,float(j)/30.0)
  var b=facing+lerpf(-PI*.50,PI*.50,float(j+1)/30.0)
  var low=Color(.67,.06,.36,.06*alpha)
  var mid=Color(1,.29,.57,.50*alpha)
  var hot=Color(1,.86,.92,.65*alpha)
  trail_quad814(mesh,arc_point814(a,r,.12),arc_point814(b,r,.12),arc_point814(b,r,.94),arc_point814(a,r,.94),low,low,mid,mid)
  trail_quad814(mesh,arc_point814(a,r,.94),arc_point814(b,r,.94),arc_point814(b,r,1.65),arc_point814(a,r,1.65),mid,mid,low,low)
  trail_quad814(mesh,arc_point814(a,r-.04,.93),arc_point814(b,r-.04,.93),arc_point814(b,r+.04,1.01),arc_point814(a,r+.04,1.01),hot,hot,mid,mid)

func draw_trail814(fx:Dictionary):
 var mesh:ImmediateMesh=fx.mesh
 var age=float(fx.age)
 var life=float(fx.total)
 var original=int(fx.kind)
 var kind=0 if original in [6,7] else (4 if original==9 else (2 if original==10 else original))
 var delta:Vector3=fx.delta
 var facing=atan2(delta.x,delta.z)
 var phase=clampf(age/life,0.0,1.0)
 akane_reverse820=original in [6,7,17]
 akane_mirror820=Vector3(cos(facing),0,-sin(facing))
 mesh.clear_surfaces()
 mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,trail_material814())
 if kind>=16:
  var reach=delta.length()
  var tip=lerpf(.10,1.04,smoothstep(0.,.53,phase))
  var tail=lerpf(-1.06,1.01,smoothstep(.14,1.,phase))
  var fade=1.-smoothstep(.32,1.,phase)
  for layer in 2:
   var points=18
   var outer=Vector3.ZERO
   var inner=Vector3.ZERO
   var last=Color.TRANSPARENT
   for k in points+1:
    var q=float(k)/points
    var angle=lerpf(tail,tip,q)
    var h=1.12+angle*(.51 if kind==18 else -.16)+layer*.08
    var dist=reach+.12-.22*layer
    var a=arc_point814(facing+angle,dist,h)
    var b=arc_point814(facing+angle,dist-(.20 if layer==0 else .047)*sin(PI*q),h-.04)
    var col=Color(1.,.09,.25,fade*q) if layer==0 else Color(1.,.84,.79,fade*q)
    if k>0: trail_quad814(mesh,outer,a,b,inner,last,col,col,last)
    outer=a
    inner=b
    last=col
  akane_flash816(mesh,arc_point814(facing,reach,1.12),facing,age,.44)
 elif kind in [0,1,3]:
  var radius=AKANE_Q_RANGE816 if kind==0 else (1.7 if kind==1 else 4.8)
  var half=AKANE_Q_HALF816*(1.30 if original==7 else 1.0) if kind==0 else (PI*.50 if kind==1 else PI)
  var travel=.11 if kind==0 else (.13 if kind==1 else .34)
  var sweep=smoothstep(0.0,travel,age+.008)
  var hi=lerpf(-half,half,sweep)
  var lo=maxf(-half,hi-half*1.5)
  var fade=1.0-smoothstep(travel,life,age)
  if kind==1:
   lo=-half
   fade=maxf(.18,fade)*(.75+.25*sin(age*20.0))
  elif age>travel:
   lo=lerpf(lo,hi,smoothstep(travel,life,age))
  if kind==0 or kind==3:
   akane_area817(mesh,facing,half,radius,age,life,travel,1.0 if kind==0 else clampf(delta.length()*.55,.65,1.1))
  elif kind==1:
   akane_guard817(mesh,facing,age,life)
  draw_arc814(mesh,facing,lo,hi,radius,fade,.60 if kind!=1 else .85)
  if kind!=1:
   var delayed=maxf(0.0,age-.055)
   var hi2=lerpf(-half,half,smoothstep(0.0,travel,delayed+.008))
   var lo2=maxf(-half,hi2-half*1.10)
   if delayed>travel: lo2=lerpf(lo2,hi2,smoothstep(travel,life,delayed))
   draw_arc814(mesh,facing,lo2,hi2,radius*.80,fade*.44,.36)
  var power=clampf(delta.length(),1.0,2.0) if kind==3 else 1.0
  if original==7:
   draw_arc814(mesh,facing,lo,hi,radius*.64,fade*.85,1.04)
   akane_particles816(mesh,facing,half,radius,age,travel,26)
  if kind==3:
   draw_arc814(mesh,facing,lo,hi,radius*.64,fade*.30*power,.92+phase*.35)
  akane_particles816(mesh,facing,half,radius,age,travel,18 if kind==0 else (10 if kind==1 else 28+int(10.0*power)))
  if kind!=1:
   akane_flash816(mesh,arc_point814(facing+hi,radius,.65),facing+hi,age,.53)
 elif kind==8:
  # Windup: full radius fills before the actual sweeping strike.
  akane_area817(mesh,facing,PI,AKANE_R_RANGE820,age,life,.29,.72)
 elif kind==11:
  akane_flash816(mesh,Vector3.UP*1.2,facing,age,.85)
  draw_arc814(mesh,facing,-PI,PI,1.05+phase*.5,1.0-phase,.8)
 elif kind==5:
  akane_flash816(mesh,Vector3.UP*.95,facing,age,1.05)
 elif kind==12:
  var fade=1.0-phase
  for j in range(5):
   var angle=facing+TAU*float(j)/5.0
   var d=Vector3(sin(angle),0,cos(angle))
   var p=d*(.28+age*1.1)+Vector3.UP*(1.1-age*.7)
   akane_spark816(mesh,p,d+Vector3.DOWN*.4,.25,.075,fade)
 elif kind==13 or kind==14:
  var col=Color(.35,.84,1.0,.60*(1.0-phase)) if kind==13 else Color(.30,1.0,.55,.72*(1.0-phase))
  var clear=Color(col.r,col.g,col.b,0)
  for j in range(40):
   var a=TAU*float(j)/40.0
   var b=TAU*float(j+1)/40.0
   var r=1.0+phase*.45
   trail_quad814(mesh,arc_point814(a,r-.13,.17),arc_point814(b,r-.13,.17),arc_point814(b,r,.17),arc_point814(a,r,.17),clear,clear,col,col)
   if kind==13:
    trail_quad814(mesh,arc_point814(a,r,.17),arc_point814(b,r,.17),arc_point814(b,r,1.35),arc_point814(a,r,1.35),col,col,clear,clear)
  if kind==14:
   for j in range(5):
    var p=arc_point814(TAU*float(j)/5.0,.6,.35+phase*1.35)
    trail_quad814(mesh,p-Vector3.RIGHT*.045,p+Vector3.RIGHT*.045,p+Vector3.RIGHT*.045+Vector3.UP*.32,p-Vector3.RIGHT*.045+Vector3.UP*.32,col,col,clear,clear)
 elif kind==15:
  akane_flash816(mesh,Vector3.UP*1.25,facing,age,1.35)
  for j in range(24):
   var a=TAU*float(j)/24.0
   var b=TAU*float(j+1)/24.0
   var c=Color(1.0,.81,.25,.9*(1.0-phase))
   trail_quad814(mesh,arc_point814(a,.54,1.8),arc_point814(b,.54,1.8),arc_point814(b,.65,1.8),arc_point814(a,.65,1.8),c,c,c,c)
 elif kind==2 or kind==4:
  var dir=delta.normalized()
  if dir.length_squared()<.01: dir=Vector3.FORWARD
  var side=Vector3(-dir.z,0,dir.x)
  var length=maxf(.25,delta.length())
  var fade=1.0-phase
  var head=length*smoothstep(0.0,.70,phase)
  var tail=maxf(0.0,head-length*.8)
  if kind==4: akane_flash816(mesh,Vector3.UP*.95,facing,age,2.2 if original==9 else 1.5)
  if kind==2:
   head=length*smoothstep(0.0,minf(1.0,length/AKANE_DASH_SPEED831/life),phase)
   tail=maxf(0.0,head-length*.65)
  if kind==2:
   var floor_color=Color(1,.035,.23,fade*.24)
   var floor_clear=Color(1,.035,.23,0)
   var edge_width=AKANE_E_WIDTH820
   trail_quad814(mesh,Vector3.UP*.08-side*edge_width,delta+Vector3.UP*.08-side*edge_width,delta+Vector3.UP*.08+side*edge_width,Vector3.UP*.08+side*edge_width,floor_clear,floor_color,floor_color,floor_clear)
  for j in range(7 if original==10 else 5):
   var offset=float(j-2)*.14
   var a=dir*tail+Vector3.UP*(.40+.13*j)+side*offset
   var b=dir*head+Vector3.UP*(.68+.10*j)+side*offset
   var width=.27 if j==2 else .10
   var hot=Color(1.0,.65,.78,fade)
   var dark=Color(.70,.02,.22,0)
   trail_quad814(mesh,a-side*width,b-side*width,b+side*width,a+side*width,dark,hot,hot,dark)
  for j in range(12):
   var t=float(j)/11.0
   var at=dir*lerpf(tail,head,t)+side*sin(float(j)*7.1)*.35+Vector3.UP*(.45+t*.7)
   akane_spark816(mesh,at,dir,.30,.09,fade*.72)
  if kind==2:
   akane_flash816(mesh,dir*head+Vector3.UP*.8,facing,age,.9)
   # Separate short slash at the destination, not a circular teleport flash.
   for j in range(2):
    var at=delta+Vector3.UP*(.6+.18*j)
    var v=side.rotated(Vector3.UP,.5*j)*1.15
    trail_quad814(mesh,at-v-dir*.08,at+v-dir*.06,at+v+dir*.08,at-v+dir*.06,Color(1,.04,.22,0),Color(1,.5,.68,fade),Color(1,.88,.92,fade),Color(1,.04,.22,0))
 mesh.surface_end()
 akane_reverse820=false

func update_akane_trails814(dt:float):
 for j in range(akane_trails814.size()-1,-1,-1):
  var fx:Dictionary=akane_trails814[j]
  fx.age+=dt
  if fx.age>=fx.total or not is_instance_valid(fx.node):
   if is_instance_valid(fx.node): fx.node.queue_free()
   akane_trails814.remove_at(j)
  else:
   if fx.follow!=-1 and units.has(fx.follow): fx.node.position=units[fx.follow].pos
   draw_trail814(fx)

func animate_akane_pose814(dt:float):
 for u in units.values():
  if u.kind!="hero" or u.hero!=0 or u.dead or not models.has(u.id) or u.get("practice_dummy87",false): continue
  var m:Dictionary=models[u.id]
  if not m.has("arms") or m.arms.size()<2: continue
  var arm:Node3D=m.arms[1]
  if not m.has("arm_z814"): m.arm_z814=arm.rotation.z
  var until=float(u.get("akane_pose_until814",0.0))
  if until<=match_time:
   arm.rotation.z=lerpf(arm.rotation.z,float(m.arm_z814),minf(1.0,dt*16.0))
   continue
  var started=float(u.get("akane_pose_from814",match_time))
  var t=clampf((match_time-started)/maxf(.01,until-started),0.0,1.0)
  var kind=int(u.get("akane_pose814",0))
  if kind==3:
   m.body.rotation.y=u.yaw+TAU*smoothstep(0.0,1.0,t)
   arm.rotation.z=float(m.arm_z814)+1.0*sin(PI*t)
   arm.rotation.x=-1.4
  elif kind==1:
   arm.rotation.x=-1.25
   arm.rotation.z=float(m.arm_z814)+.75*sin(PI*t)
  else:
   var swing=smoothstep(0.0,1.0,t)
   if bool(u.get("akane_pose_reverse820",false)): swing=1.0-swing
   arm.rotation.z=float(m.arm_z814)+lerpf(-1.05,1.10,swing)*sin(PI*t)
   arm.rotation.x=-.95-.55*sin(PI*t)
   m.body.rotation.y=u.yaw+.48*sin(TAU*t)

func _process(dt):
 super._process(dt)
 update_akane_trails814(dt)
 if playing: animate_akane_pose814(dt)

func update_hud():
 super.update_hud()
 if not units.has(local_id): return
 var u=units[local_id]
 var energy=u.hero==0
 if energy!=akane_energy_ui812:
  akane_energy_ui812=energy
  mp_bar.add_theme_stylebox_override("fill",meter_style(Color("e3bd53") if energy else Color("4a9ee9")))
 if energy:
  hud_mp_text.text="기력 %d / 200"%int(u.mp)
  for i in range(4):
   if skill_rank(u,i)<=0: continue
   var rank=skill_rank(u,i)
   skill_buttons[i].tooltip_text=D.HEROES[0].skills[i]+"\n"+D.HEROES[0].desc[i]+"\n"+COEFF[0][i]+"\n재사용 %.1f초 · 기력 %d"%[akane_cd820(u,i,rank),int(akane_cost820(u,i))]

# Dedicated Q targeting wedge, using the identical radius and half-angle as hit detection.
func aim_update():
 super.aim_update()
 if is_instance_valid(akane_aim816): akane_aim816.hide()
 if aim!=0 or not units.has(local_id) or not aim_ring.visible: return
 var u=units[local_id]
 if u.hero!=0 or u.dead: return
 var d:Vector3=ground_point()-u.pos
 if d.length_squared()<.001: d=Vector3(sin(u.yaw),0,cos(u.yaw))
 var powered=akane_q_power831(u)
 if is_instance_valid(akane_aim816) and akane_aim_power831!=powered:
  akane_aim816.queue_free(); akane_aim816=null
 if not is_instance_valid(akane_aim816):
  akane_aim_power831=powered
  var half=AKANE_Q_HALF816*(1.30 if powered else 1.0)
  akane_aim816=MeshInstance3D.new()
  akane_aim816.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var mesh=ImmediateMesh.new()
  if akane_aim_mat832==null:
   akane_aim_mat832=StandardMaterial3D.new()
   akane_aim_mat832.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
   akane_aim_mat832.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
   akane_aim_mat832.cull_mode=BaseMaterial3D.CULL_DISABLED
   akane_aim_mat832.vertex_color_use_as_albedo=true
   akane_aim_mat832.disable_receive_shadows=true
   akane_aim_mat832.render_priority=2
  mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,akane_aim_mat832)
  var center=Vector3(0,.065,0)
  var tint=Color(.10,.40,.68,.26)
  var edge=Color(.40,.82,1.0,.90)
  var inner_radius=AKANE_Q_RANGE816*AKANE_Q_TIP832
  for j in range(32):
   var a=lerpf(-half,half,float(j)/32.0)
   var b=lerpf(-half,half,float(j+1)/32.0)
   trail_vert814(mesh,center,tint)
   trail_vert814(mesh,arc_point814(a,inner_radius,.065),tint)
   trail_vert814(mesh,arc_point814(b,inner_radius,.065),tint)
  for a in [-half,half]:
   var tip=arc_point814(a,AKANE_Q_RANGE816,.072)
   var side=Vector3(cos(a),0,-sin(a))*.035
   trail_quad814(mesh,center-side,tip-side,tip+side,center+side,edge,edge,edge,edge)
  akane_tip_band832(mesh,0.0,half,AKANE_Q_RANGE816,.084,Color(.94,.48,.055,.52),Color(1.0,.91,.50,.98))
  mesh.surface_end()
  akane_aim816.mesh=mesh
  world.add_child(akane_aim816)
 akane_aim816.position=u.pos
 akane_aim816.rotation.y=atan2(d.x,d.z)
 akane_aim816.show()
 aim_ring.hide()
 aim_line.hide()
 target_ring.hide()
