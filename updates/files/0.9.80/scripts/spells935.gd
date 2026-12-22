extends RefCounted
const D=preload("res://scripts/data.gd")

static func event(g,k,a,b,id,sound=true):
 g.spell_event935(k,a,b,id)
 if g.online and g.hosting: g.spell_event935.rpc(k,a,b,id)
 if sound: g.emit_fx81("summon935_"+str(k),b,2)

static func reset(u):
 if u.has("mark_slot935"):
  u.cd[u.mark_slot935]=D.SPELL_CD[7]
  u.erase("mark_slot935")
 u.marked=0
 u.mark_timer=0.

static func hit(g,s,v):
 if not g.units.has(s.src) or v.dead or v.get("stasis83_until",0.)>g.match_time: return
 var a=g.units[s.src]
 if a.dead or a.get("snow_serial935",0)!=s.snow_serial935: return
 a.mark_slot935=s.mark_slot935
 a.marked=v.id
 a.mark_timer=4.
 a.cd[s.mark_slot935]=.16
 v.reveal_until=maxf(v.get("reveal_until",0.),g.match_time+4.)
 event(g,9,v.pos,v.pos,v.id)

static func fly(g,u,dt):
 var f=u.snow_flight935
 var v=g.units.get(f.id)
 var valid=v!=null and not v.dead and u.stun<=0 and u.get("stasis83_until",0.)<=g.match_time and g.match_time<f.until
 if valid:
  var d=v.pos-u.pos
  var step=minf(32.*dt,maxf(0.,d.length()-1.08))
  var q=g.clamp_pos(u.pos+d.normalized()*step)
  if g.sweep_solid980(u,u.pos,q).distance_to(q)<.015:
   g.move_index80(u,q)
   u.dest=q
   u.yaw=atan2(d.x,d.z)
   u.phase932=maxf(u.get("phase932",0.),g.match_time+.38)
   f.progress=clampf(1.-q.distance_to(v.pos)/f.dist,0.,1.)
   if step>.001 and q.distance_to(v.pos)>1.1: return
   if q.distance_to(v.pos)<=1.1:
    u.target=v.id
    event(g,11,q,q,u.id)
 u.erase("snow_flight935")
 u.dest=u.pos

static func cast(g,u,i,p):
 if not p.is_finite(): return
 var sp=u.spells[i-4]
 var a=u.pos
 p.y=0.
 match sp:
  0:
   var end=g.clamp_pos(a.move_toward(p,4.5))
   if g.match_time<5. and not g.practice_mode87:
    var center=g.base932(u.team)
    end=center.move_toward(end,g.PAD932-.08)
   var land=a
   for j in 24:
    var q=end.lerp(a,j/24.)
    if g.hard_clear78(u,q):
     land=q
     break
   if land.distance_to(a)<.01: return
   g.move_index80(u,land)
   u.dest=land
   u.target=0
   u.phase932=maxf(u.get("phase932",0.),g.match_time+.4)
   u.blink935=u.get("blink935",0)+1
   if g.models.has(u.id): g.models[u.id].node.position=land
   if u.has("akane_dash831"):
    var slide=u.akane_dash831
    slide.end=g.clamp_pos(slide.end+land-a)
    u.dest=slide.end
   event(g,0,a,land,u.id)
  1:
   var other=g.ally_near(u,a,5.)
   g.heal(u,100.+u.level*12.)
   event(g,1,a,a,u.id)
   if other.id!=u.id:
    g.heal(other,100.+u.level*12.)
    event(g,1,a,other.pos,other.id,false)
  2,6:
   var id=g.nearest_to_point(u,p,5.5)
   if id==0: return
   var v=g.units[id]
   if sp==2:
    v.ignite=4.
    v.ignite_src=u.id
   else:
    v.exhaust=3.
    v.slow=maxf(v.slow,3.)
   event(g,sp,a,v.pos,id)
  3:
   u.shield=100.+u.level*14.
   u.shield_time=3.
   event(g,3,a,a,u.id)
  4:
   u.stun=g.air_left980(u)
   u.slow=0.
   u.ignite=0.
   event(g,4,a,a,u.id)
  5:
   u.buff=5.
   u.phase932=g.match_time+5.
   event(g,5,a,a,u.id)
  7:
   if u.mark_timer>0:
    if u.has("akane_dash831") or u.has("cast75") or (g.match_time<5. and not g.practice_mode87): return
    var victim=g.units.get(u.marked)
    if victim==null or victim.dead:
     reset(u)
     return
    u.snow_flight935={"id":victim.id,"dist":maxf(1.,a.distance_to(victim.pos)),"until":g.match_time+1.,"progress":0.}
    reset(u)
    g.cancel_attack(u)
    g.pending_casts.erase(u.id)
    u.target=0
    u.dest=a
    u.moving=false
    event(g,10,a,a,u.id)
    return
   var dir=(p-a).normalized()
   if dir.is_zero_approx(): dir=Vector3(sin(u.yaw),0,cos(u.yaw))
   g.projectile(u,a+dir*13.5,30.+4.*u.level,"true",0,false,20.,.24)
   var shot=g.shots[-1]
   u.snow_serial935=u.get("snow_serial935",0)+1
   shot.snow_serial935=u.snow_serial935
   shot.art917=57
   shot.mark_slot935=i
   shot.structure_ok=false
   shot.pos=a
   shot.life=13.5/shot.speed
   event(g,7,a,a,u.id)
  8:
   for ally in g.units.values():
    if ally.kind=="hero" and ally.team==u.team and not ally.dead and ally.pos.distance_to(a)<=6.:
     ally.mp=minf(ally.maxmp,ally.mp+ally.maxmp*(.50 if ally.id==u.id else .25))
     event(g,8,a,ally.pos,ally.id,ally.id==u.id)
 u.cd[i]=D.SPELL_CD[sp]
