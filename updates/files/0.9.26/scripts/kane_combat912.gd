extends "res://scripts/akane_v812.gd"

func atlas(i:int)->Texture2D:
 if i==1 and painted_pack814.has("k_portrait"): return painted_art814("k_portrait")
 return super.atlas(i)

func passive_meter(u:Dictionary)->Array:
 if u.hero!=1: return super.passive_meter(u)
 var t=u.get("reload_end",0.0)-match_time
 if t>0: return [1.5-t,1.5,"재장전 %.1f초"%t]
 return [u.get("ammo",6),6.0,"리볼버 %d/6"%u.get("ammo",6)]

func respawn(u:Dictionary):
 super.respawn(u)
 if u.hero==1:
  u.ammo=6
  u.reload_end=0.0
  u.fan_end=0.0
  u.erase("fan_clock913")
  u.erase("action912")
  u.erase("locks912")
  pending.erase(u.id)

func basic_attack(u:Dictionary,v:Dictionary):
 if u.kind!="hero" or u.hero!=1:
  super.basic_attack(u,v)
  return
 if u.has("action912") or u.get("ammo",6)<=0 or v.dead or not visible_to(v,u.team): return
 var before=shots.size()
 super.basic_attack(u,v)
 if shots.size()==before: return
 shots[before].lead913=2 if u.get("fan_end",0.)>match_time else 1
 consume_round920(u)

func consume_round920(u):
 u.shot912=match_time
 u.ammo=u.get("ammo",6)-1
 if u.get("fan_end",0.0)>match_time:
  u.interval913=1./(4.5+.5*skill_rank(u,1))
  u.fanned912=match_time
 if u.ammo==0: reload912(u)

func reload912(u):
 u.fan_end=0.0
 u.ammo=0
 u.reload_end=match_time+1.5
 u.load916=match_time+(.58 if u.get("action912",-1)==3 else .29)

func act_unit(u:Dictionary,dt:float):
 if u.kind=="hero" and u.hero==1:
  if u.has("action912"):
   u.moving=false
   return
  if u.get("ammo",6)==0: u.atk=maxf(u.atk,.01)
  elif u.get("fan_end",0.)>match_time:
   var before=pending.has(u.id)
   var due=u.get("fan_clock913",match_time)
   if not before and match_time+.00001>=due: u.atk=0.
   super.act_unit(u,dt)
   if not before and pending.has(u.id):
    u.fan_clock913=(due if absf(match_time-due)<dt+.00001 else match_time)+u.interval913
    u.atk=maxf(0.,u.fan_clock913-match_time)
   return
 super.act_unit(u,dt)

func targets912(u,dir):
 var picks=[]
 for v in units.values():
  if v.kind!="hero" or v.dead or v.team==u.team or not visible_to(v,u.team): continue
  var d=v.pos-u.pos
  if d.length()<=RANGES[1][3] and d.normalized().dot(dir)>=.7071067: picks.append(v)
 picks.sort_custom(func(a,b): return a.hp<b.hp if a.hp!=b.hp else a.id<b.id)
 return picks

func cast(u:Dictionary,i:int,p:Vector3):
 if u.hero==1 and u.has("action912") and i in [4,5] and u.spells[i-4]!=4: return
 super.cast(u,i,p)

func kane_landing913(u:Dictionary,dir:Vector3)->Vector3:
 var end=u.pos
 for j in range(1,33):
  var point=clamp_pos(u.pos+dir*(5.6*j/32.))
  if not hard_clear78(u,point): break
  end=point
 return end

func revolver_cast912(u:Dictionary,i:int,p:Vector3):
 var h=D.HEROES[1]
 var rank=skill_rank(u,i)
 if u.get("portal_until",0.0)>match_time: return
 if not p.is_finite() or rank<=0 or u.dead or u.stun>0 or u.get("stasis83_until",0.0)>match_time or u.has("action912") or u.has("cast75") or u.cd[i]>0 or u.mp<h.cost[i]: return
 if i!=2 and u.get("ammo",6)<=0: return
 var dir=Vector3(sin(u.yaw),0,cos(u.yaw))
 if i in [0,3]:
  dir=akane_face812(u,p)
  u.yaw=atan2(dir.x,dir.z)
 if i==2:
  var offset=p-u.pos
  offset.y=0.
  if offset.length_squared()>.001: dir=offset.normalized()
  u.from912=u.pos
  u.to912=kane_landing913(u,dir)
  if u.to912.distance_to(u.pos)<.3 or (u.owner==0 and not unsafe_tower(u,u.to912).is_empty()): return
 if i==3:
  var picks=targets912(u,dir)
  if picks.is_empty(): return
  u.locks912=picks.slice(0,5).map(func(v):return v.id)
  u.execute912=picks.size()<=5
  u.firing914=false
  u.wind916=.8+.1*(u.locks912.size()-1)
  u.next914=match_time+u.wind916
  u.mark916=0
  u.draw916=false
  u.erase("salvo912")
  u.volley914=[]
 if i!=1:
  cancel_attack(u)
  pending_casts.erase(u.id)
  if i!=0: u.action912=i
  u.start912=match_time
  u.dir912=dir
  u.rank912=rank
  u.moving=false
  u.fan_end=0.0
 u.mp-=h.cost[i]
 u.cd[i]=double_cd920(u) if i==0 else (h.cd[i]-[0.,1.,1.,15.][i]*(rank-1))*100.0/(100.0+u.haste)
 match i:
  0:
   # One aimed round. Partial reset with recoil, keep the target and normal next wind-up.
   var raw=attack_roll920(u,u.ad)
   projectile(u,u.pos+dir*RANGES[1][0],raw,"physical",0,false,31.,.16)
   var bullet=shots[-1]
   bullet.double920=true
   bullet.crit822=u.last_crit84
   bullet.lead913=3
   bullet.life=(RANGES[1][0]-.45)/bullet.speed
   bullet.structure_ok=false
   u.atk=clampf(.35/maxf(.1,u["as"]),.18,.40)
   u.attack_anim=.20
   u.double_time920=match_time
   u.erase("fanned912")
   consume_round920(u)
  1:
   u.fan_end=match_time+4.
   u.erase("fan_clock913")
   cancel_attack(u)
   u.atk=0.
   u.interval913=1./(4.5+.5*rank)
  2:
   u.dest=u.to912
   u.yaw=atan2(dir.x,dir.z)

func kane_tick912(u:Dictionary)->bool:
 if u.get("ammo",6) in [1,2,3,4,5] and match_time>=u.get("shot912",INF)+4.0 and not u.has("action912") and not pending.has(u.id) and u.get("fan_end",0.)<=match_time and u.get("reload_end",0.)<=0. and not u.has("cast75"):
  reload912(u)
 if u.get("reload_end",0.)>0 and match_time>=u.reload_end and not u.has("action912"):
  u.ammo=6
  u.reload_end=0.
  u.atk=0.
 if u.get("reload_end",0.)>match_time and u.get("load916",INF)<=match_time and not u.has("action912"):
  u.erase("load916")
  emit_fx81("k916_load",u.pos,2)
 if not u.has("action912"): return false
 var elapsed=match_time-u.start912
 u.moving=false
 u.yaw=atan2(u.dir912.x,u.dir912.z)
 if u.stun>0 or u.get("stasis83_until",0.)>match_time:
  if u.action912==2: u.dest=u.pos
  if u.action912==3 and u.get("firing914",false): reload912(u)
  u.erase("action912")
  u.erase("locks912")
  return false
 match u.action912:
  2:
   var t=clampf(elapsed/.46,0.,1.)
   u.pos=u.from912.lerp(u.to912,smoothstep(0.,1.,t))
   if t<1.: return true
   emit_fx81("k916_snap",u.pos,2)
   u.land913=match_time
   u.cd[1]=0.
   u.ammo=6
   u.reload_end=0.
   u.atk=0.
  3:
   if not u.firing914 and elapsed<u.wind916:
    if not u.draw916 and elapsed>=u.wind916-.27:
     u.draw916=true
     emit_fx81("k916_draw",u.pos,2)
    elif u.mark916<u.locks912.size() and elapsed>=.13+.13*u.mark916:
     u.mark916+=1
     emit_fx81("k916_mark",u.pos,2)
   if match_time+.00001<u.next914: return true
   # Resolve one target per tick at most, even after a long frame.
   var candidates=targets912(u,u.dir912)
   var hit=candidates.filter(func(v): return v.id in u.locks912)
   if not hit.is_empty():
    if u.firing914:
     hit.sort_custom(func(a,b):return u.locks912.find(a.id)<u.locks912.find(b.id))
    var v=hit[0]
    var execute=not u.firing914 and u.execute912 and candidates.size()<=5 and v.hp<=v.maxhp*(.10+.05*u.rank912)
    u.firing914=true
    u.locks912=hit.slice(1).map(func(other): return other.id)
    u.locks912.append(v.id)
    u.ammo=5-u.volley914.size()
    u.next914=maxf(u.next914+.10,match_time+.075)
    var raw=190.+140.*(u.rank912-1)+1.25*u.ad
    for previous in u.volley914:
     if previous[3]==v.id:
      raw*=.20
      break
    var impact:Vector3=v.pos
    if not akane_parry812(v,u.id,raw,"physical",(u.pos-v.pos).normalized()):
     if execute: u.execute_target912=v.id
     damage(v.id,u.id,raw,"physical")
     u.erase("execute_target912")
    u.volley914.append([match_time,impact,execute and v.dead,v.id])
    effect(impact,.83,Color("ff5034") if execute else Color("ffbe55"),.26)
    emit_fx81("k916_last" if u.volley914.size()==6 else "k916_r",u.pos,3)
    u.salvo912=match_time
    u.shot912=match_time
    if u.volley914.size()<6: return true
   u.erase("locks912")
   reload912(u)
 u.erase("action912")
 return true

const K_MODEL913=preload("res://scripts/kane_model912.gd")
const K_FX913=preload("res://scripts/kane_fx913.gd")

func animate_kane912(dt:float):
 for u in units.values():
  if u.kind!="hero" or u.hero!=1 or not models.has(u.id): continue
  var m=models[u.id]
  if not m.has("player912"): continue
  if u.dead:
   if m.has("fx913"): m.fx913.mesh.clear_surfaces()
   if m.get("seen913",false):
    m.seen913=false
    m.fall913=0.
    m.hidden913=[]
    for child in m.node.get_children():
     if child is Node3D and child!=m.body and child.visible:
      m.hidden913.append(child)
      child.hide()
   if m.has("fall913"):
    m.fall913+=dt
    m.node.visible=m.fall913<1.15
    if m.node.visible: K_MODEL913.pose913(m,"Fall",m.fall913,false,0.,dt)
   continue
  if m.has("fall913"):
   for child in m.hidden913:
    if is_instance_valid(child): child.show()
   m.erase("fall913")
   m.clip913=""
  m.seen913=m.node.visible
  if not m.node.visible: continue
  var action=u.get("action912",-1)
  var shot=match_time-u.get("shot912",-9.)
  var elapsed=match_time-u.get("start912",0.)
  var salvo=match_time-u.get("salvo912",-9.)
  var fan=match_time-u.get("fanned912",-9.)
  if action>=0 or u.attack_anim>0: m.body.rotation.y=u.yaw
  if action==2: m.node.position=u.pos
  m.body.position.y=0.
  m.body.rotation.x=0.
  m.body.rotation.z=0.
  var clip="Run" if u.moving else "Idle"
  var time=fmod(match_time+.13*u.id,2.4)
  if action in [-1,3] and salvo<.10:
   clip="Volley"
   time=salvo
  elif action==-1 and salvo<.36:
   clip="Recover"
   time=salvo-.10
  elif action>=0:
   clip="RollForward" if action==2 else "Judgment"
   time=elapsed
   if action==3:
    # Compress the hold, keep the last 270ms at authored speed.
    var draw_at=u.wind916-.27
    if elapsed<.30: time=elapsed*.4/.30
    elif elapsed<draw_at: time=lerpf(.4,1.08,(elapsed-.30)/(draw_at-.30))
    else: time=1.08+elapsed-draw_at
  elif shot<.105 and u.get("double_time920",-10.)==u.get("shot912",-9.):
   clip="Shoot"
   time=shot*1.85
   m.body.rotation.y=atan2(u.dir912.x,u.dir912.z)
  elif u.get("reload_end",0.)>match_time and shot>.105:
   clip="Reload"
   time=1.5+match_time-u.reload_end
   if absf(time-salvo)<.001: time=(time-.36)*1.5/1.14
  elif u.get("fan_end",0.)>match_time or fan<.105:
   clip="Fan"
   time=.25*clampf(fan/u.get("interval913",.2),0.,.999)
  elif shot<.27:
   clip="Shoot"
   time=minf(.28,shot*1.85) if u.get("double_time920",-10.)==u.shot912 else shot
  elif u.attack_anim>0 or (u.target!=0 and not u.moving):
   clip="Aim"
   time=.15
  var speed=u.speed*(.62 if u.slow>0 else 1.)*(1.30 if u.buff>0 else 1.)
  K_MODEL913.pose913(m,clip,time,u.moving,speed,dt)
  if clip in ["Judgment","Volley","Recover"]:
   var turn=0.
   if salvo<.36:
    var delta=u.volley914[-1][1]-u.pos
    turn=wrapf(atan2(delta.x,delta.z)-m.body.rotation.y,-PI,PI)*(1.-smoothstep(.10,.32,salvo))
   if action==3 and elapsed>u.wind916-.27:
    var picks=targets912(u,u.dir912).filter(func(v):return v.id in u.locks912)
    if u.firing914:
     picks.sort_custom(func(a,b):return u.locks912.find(a.id)<u.locks912.find(b.id))
    if not picks.is_empty():
     var offset=picks[0].pos-u.pos
     var goal=wrapf(atan2(offset.x,offset.z)-m.body.rotation.y,-PI,PI)
     var weight=smoothstep(.03,.10,salvo) if u.firing914 else smoothstep(u.wind916-.25,u.wind916,elapsed)
     turn=lerpf(turn,goal,weight)
   m.chest914.quaternion=Quaternion(Vector3.UP,turn)*m.chest914.quaternion
  K_FX913.draw913(self,m,u,action,elapsed,shot,salvo)
