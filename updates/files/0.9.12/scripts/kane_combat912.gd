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
 u.shot912=match_time
 u.ammo=u.get("ammo",6)-1
 if u.get("fan_end",0.0)>match_time:
  u.fan_count+=1
  u.fanned912=match_time
 if u.ammo==0: reload912(u)

func reload912(u):
 u.fan_end=0.0
 u.ammo=0
 u.reload_end=match_time+1.5

func act_unit(u:Dictionary,dt:float):
 if u.kind=="hero" and u.hero==1:
  if u.has("action912"):
   u.moving=false
   return
  if u.get("ammo",6)==0: u.atk=maxf(u.atk,.01)
 super.act_unit(u,dt)

func targets912(u,dir):
 var picks=[]
 for v in units.values():
  if v.kind!="hero" or v.dead or v.team==u.team or not visible_to(v,u.team): continue
  var d=v.pos-u.pos
  if d.length()<=14 and d.normalized().dot(dir)>=.7071067: picks.append(v)
 picks.sort_custom(func(a,b): return a.hp<b.hp if a.hp!=b.hp else a.id<b.id)
 return picks

func cast(u:Dictionary,i:int,p:Vector3):
 if u.hero==1 and u.has("action912") and i in [4,5] and u.spells[i-4]!=4: return
 super.cast(u,i,p)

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
  var side=Vector3(dir.z,0,-dir.x)
  u.side912=1 if (p-u.pos).dot(side)>=0 else -1
  u.from912=u.pos
  u.to912=u.pos
  for j in range(1,21):
   var q=clamp_pos(u.pos+side*(u.side912*.17*j))
   if not hard_clear78(u,q): break
   u.to912=q
  if u.to912.distance_to(u.pos)<.3 or (u.owner==0 and not unsafe_tower(u,u.to912).is_empty()): return
 if i==3:
  var picks=targets912(u,dir)
  if picks.is_empty(): return
  u.locks912=picks.slice(0,5).map(func(v):return v.id)
  u.execute912=picks.size()<=5
 if i!=1:
  cancel_attack(u)
  pending_casts.erase(u.id)
  u.action912=i
  u.start912=match_time
  u.dir912=dir
  u.rank912=rank
  u.moving=false
  u.fan_end=0.0
 u.mp-=h.cost[i]
 u.cd[i]=(h.cd[i]-[.5,1.,1.,15.][i]*(rank-1))*100.0/(100.0+u.haste)
 match i:
  0:
   u.ammo=6
   u.next912=match_time
   kane_tick912(u)
  1:
   u.fan_end=match_time+4.
   u.fan_count=0
   if not pending.has(u.id): u.atk=0.
  2:
   u.dest=u.to912
  3:
   skill_fx(1,3,u.pos,p,h.color)
   if online and hosting: skill_fx.rpc(1,3,u.pos,p,h.color)

func kane_tick912(u:Dictionary)->bool:
 if u.get("reload_end",0.)>0 and match_time>=u.reload_end and not u.has("action912"):
  u.ammo=6
  u.reload_end=0.
  u.atk=0.
 if not u.has("action912"): return false
 var elapsed=match_time-u.start912
 u.moving=false
 u.yaw=atan2(u.dir912.x,u.dir912.z)
 if u.stun>0 or u.get("stasis83_until",0.)>match_time:
  if u.action912==2: u.dest=u.pos
  u.erase("action912")
  u.erase("locks912")
  return false
 match u.action912:
  0:
   while u.ammo>0 and u.next912<=match_time+.00001:
    projectile(u,u.pos+u.dir912*11.,4.+4.*u.rank912+.24*u.ad,"physical",0,false,31.,.16)
    shots[-1].burst912=true
    shots[-1].life=10.55/31.
    shots[-1].structure_ok=false
    u.shot912=match_time
    if u.ammo!=6: emit_fx81("shot",u.pos,2)
    u.next912+=.06
    u.ammo-=1
   if u.ammo>0: return true
   reload912(u)
  2:
   var t=clampf(elapsed/.42,0.,1.)
   u.pos=u.from912.lerp(u.to912,smoothstep(0.,1.,t))
   if t<1.: return true
   u.ammo=6
   u.reload_end=0.
   u.atk=0.
  3:
   if elapsed<.75: return true
   var all=targets912(u,u.dir912)
   var eligible=u.execute912 and all.size()<=5
   var hit=all.filter(func(v): return v.id in u.locks912)
   u.traces912=hit.map(func(v):return v.pos)
   for v in hit:
    var execute=eligible and v==hit[0] and v.hp<=v.maxhp*(.10+.05*u.rank912)
    var raw=100.+80.*(u.rank912-1)+.85*u.ad
    if not akane_parry812(v,u.id,raw,"physical",(u.pos-v.pos).normalized()):
     if execute: u.execute_target912=v.id
     damage(v.id,u.id,raw,"physical")
     u.erase("execute_target912")
    effect(v.pos,.83,Color("ff5034") if execute else Color("ffbe55"),.26)
   emit_fx81("shot",u.pos,3)
   u.salvo912=match_time
   u.shot912=match_time
   u.erase("locks912")
   reload912(u)
 u.erase("action912")
 return true

func animate_kane912(_dt:float):
 for u in units.values():
  if u.kind!="hero" or u.hero!=1 or u.dead or not models.has(u.id): continue
  var m=models[u.id]
  if u.get("action912",-1) in [0,2,3] or u.attack_anim>0: m.body.rotation.y=u.yaw
  if not m.has("player912"): continue
  m.body.position.y=0.0
  m.body.rotation.x=0.0
  m.body.rotation.z=0.0
  var player=m.player912
  var action=u.get("action912",-1)
  var shot=match_time-u.get("shot912",-9.)
  var clip="Run" if u.moving else "Idle"
  var seek_time=-1.
  if action>=0:
   clip=["Burst","","RollR" if u.get("side912",1)>0 else "RollL","Judgment"][action]
   seek_time=match_time-u.start912
  elif match_time-u.get("salvo912",-9.)<.23:
   clip="Judgment"
   seek_time=.75+match_time-u.salvo912
  elif u.get("reload_end",0.)>match_time and shot>.10:
   clip="Reload"
   seek_time=1.5+match_time-u.reload_end
  elif u.get("fan_end",0.)>match_time or match_time-u.get("fanned912",-9.)<.10:
   clip="Fan"
   seek_time=fmod(shot,.25) if shot<.25 else .23
  elif shot<.27:
   clip="Shoot"
   seek_time=shot
  elif u.attack_anim>0 or (u.target!=0 and not u.moving): clip="Aim"
  if player.current_animation!=clip: player.play(clip,.055)
  if seek_time>=0: player.seek(seek_time,true)
  if shot<.09 and m.get("flash912",-1.)!=u.shot912:
   m.flash912=u.shot912
   var flash=V.ball(m.muzzle912,Vector3(0,-.05,0),Vector3(.115,.29,.115),Color("ffbe55"),2.)
   effects.append({"node":flash,"life":.055,"total":.055})
  if match_time-u.get("salvo912",-9.)<.18 and m.get("trace912",-1.)!=u.salvo912 and m.node.visible:
   m.trace912=u.salvo912
   for end in u.traces912:
    var ray=V.segment(world,m.muzzle912.global_position,end+Vector3.UP,.044,.018,Color("ffb04b"),1.8,6)
    effects.append({"node":ray,"life":.13,"total":.13})
  if action==3 and m.node.visible and m.get("mark912",-1.)!=u.start912:
   m.mark912=u.start912
   for id in u.locks912:
    if not models.has(id) or not units.has(id) or not visible_to(units[id],local_team): continue
    var mark=V.ring(models[id].node,Vector3.UP*.12,.76,Color("ff6636"),.06)
    effects.append({"node":mark,"life":.75-seek_time,"total":.75})
