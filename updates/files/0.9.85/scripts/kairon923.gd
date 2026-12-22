extends "res://scripts/kane_combat912.gd"

const KNIGHT923=preload("res://scripts/kairon_art923.gd")
var icons923=[]
var waves923=[]

func k_icon923(slot):
 if icons923.is_empty():
  var entries=JSON.parse_string(FileAccess.get_file_as_string("res://assets/kairon929.json"))
  for raw in entries:
   var im=Image.new()
   if im.load_webp_from_buffer(Marshalls.base64_to_raw(raw))==OK:
    icons923.append(ImageTexture.create_from_image(im))
 return icons923[slot]

func recalc(u:Dictionary,full:bool=false):
 super.recalc(u,full)
 if u.hero==2 and u.get("fortify",0.)>0:
  u.armor+=u.get("armor923",0.)
  u.mr+=u.get("armor923",0.)

func plate923(u,amount):
 u.armor+=amount-u.get("armor923",0.)
 u.mr+=amount-u.get("armor923",0.)
 u.armor923=amount

func kill(v:Dictionary,src:int):
 super.kill(v,src)
 if v.hero==2 and v.dead:
  v.erase("combo923")
  v.erase("pose923")
  v.erase("bash_until924")
  v.fortify=0.
  plate923(v,0.)
  v.erase("wall923")
  v.erase("burst929")

func cast(u:Dictionary,i:int,p:Vector3):
 if u.has("snow_flight935"): return
 if u.hero==2:
  if u.has("cast75") and i>=4 and i<6 and u.spells[i-4]!=4: return
  if not p.is_finite() or (u.has("combo923") and (i<4 or i>5 or u.spells[i-4]!=4)): return
  if i==3: p=u.pos.move_toward(p,7.499)
  if i==2 and p.distance_squared_to(u.pos)<.01: return
  if i==1: p=u.pos
 super.cast(u,i,p)

func target923(v):
 return not v.dead and not snow_immune985(v) and v.kind not in ["tower","core"] and v.get("stasis83_until",0.)<=match_time

func strike923(u,v,raw):
 var before=v.hp+v.shield
 damage(v.id,u.id,raw,"physical")
 return not v.dead and v.hp+v.shield<before

# The same level growth as the base stats in main.gd. Temporary armor from E counts.
func bonus924(u,stat,growth):
 return maxf(0.,u[stat]-D.HEROES[2]["hp" if stat=="maxhp" else stat]-(u.level-1)*growth)

func engage924(u,v,raw):
 var landed=strike923(u,v,raw)
 if landed and v.kind=="hero" and u.get("bash_cd924",0.)<=match_time:
  u.bash_until924=match_time+4.
 return landed

func protect924(u,r):
 var amount=70.+25.*r+.09*u.maxhp
 u.shield=maxf(u.shield,amount)
 u.shield_time=maxf(u.shield_time,2.)
 u.wall923=match_time+2.
 u.burst929=48.+17.*r+.035*bonus924(u,"maxhp",79.)
 var friend=null
 for ally in units.values():
  if ally.kind!="hero" or ally.id==u.id or ally.team!=u.team or not target923(ally): continue
  if ally.pos.distance_squared_to(u.pos)>12.25: continue
  if friend==null or ally.hp/ally.maxhp<friend.hp/friend.maxhp: friend=ally
 if friend!=null and friend.shield<amount*.60:
  friend.shield=amount*.60
  friend.shield_time=maxf(friend.shield_time,2.)
  effect(friend.pos,1.,Color("67bbff"),.42)

func basic_attack(u:Dictionary,v:Dictionary):
 if u.kind!="hero" or u.hero!=2:
  super.basic_attack(u,v)
  return
 var before=v.hp+v.shield
 super.basic_attack(u,v)
 if before<=v.hp+v.shield and not v.dead: return
 u.hit923=match_time
 u.slam923=v.kind=="hero" and u.get("bash_until924",0.)>match_time and not u.dead
 if u.slam923:
  u.erase("bash_until924")
  u.bash_cd924=match_time+7.
  if not v.dead: strike923(u,v,25.+.06*bonus924(u,"maxhp",79.)+.45*bonus924(u,"ad",3.8))
  if not u.dead: heal(u,20.+.06*(u.maxhp-u.hp))
  u.impact923=v.pos
  emit_fx81("knight_bash",v.pos,2)
 else:
  emit_fx81("knight_return" if u.get("reverse929",false) else "knight_cleave",v.pos,2)

func act_unit(u:Dictionary,dt:float):
 if u.kind=="hero" and u.hero==2:
  if u.has("combo923"):
   u.moving=false
   return
  var started=not pending.has(u.id)
  super.act_unit(u,dt)
  if started and pending.has(u.id):
   u.reverse929=not u.get("reverse929",true)
   u.swing923=match_time
   u.wind923=pending[u.id].time
   u.bashing923=u.get("bash_until924",0.)>match_time+u.wind923 and units[u.target].kind=="hero"
  return
 super.act_unit(u,dt)

func knockup980(v:Dictionary,duration:float):
 if v.dead or duration<=0. or snow_immune985(v): return
 if v.has("akane_dash831"): wall_dash_recover985(v,v.akane_dash831.get("safe",v.pos))
 if v.get("action912",-1)==2: wall_dash_recover985(v,v.get("roll_safe985",v.pos))
 v.air_start980=match_time
 v.air_end980=match_time+duration
 apply_stun969(v,duration)
 v.moving=false
 v.dest=v.pos
 v.target=0
 v.attack_move=false
 cancel_attack(v)
 pending_casts.erase(v.id)
 v.erase("cast75")
 v.erase("snow_flight935")
 v.erase("akane_dash831")

func kairon_release923(u,i,p,rank):
 var dir=akane_face812(u,p)
 var r=rank-1
 u.cd[i]=(D.HEROES[2].cd[i]-[.5,1.,1.,15.][i]*r)*100./(100.+u.haste)
 var action={"i":i,"at":match_time,"dir":dir,"pos":u.pos,"r":r,"hits":[]}
 u.pose923={"i":i,"at":match_time,"dir":dir,"pos":u.pos}
 emit_fx81(["knight_swing","knight_lock","knight_rush","knight_call"][i],u.pos,2)
 match i:
  0:
   u.combo923=action
   for v in units.values():
    if v.team==u.team or not target923(v): continue
    var delta=v.pos-u.pos
    if delta.length_squared()<=D.K_SWEEP925*D.K_SWEEP925 and delta.dot(dir)>=-.00001:
     var life=v.hp+v.shield
     if engage924(u,v,48.+16.*r+.65*bonus924(u,"armor",3.)): action.hits.append(v.id)
     if life>v.hp+v.shield and not action.has("contact"):
      action.contact=true
      emit_fx81("knight_cleave",v.pos,2)
  1:
   protect924(u,r)
  2:
   var end=sweep_solid980(u,u.pos,u.pos+dir*minf(5.2,p.distance_to(u.pos)))
   action.end=end
   u.combo923=action
   u.dest=end
   u.fortify=4.
   plate923(u,16+4*r)
  3:
   action.pos=p
   action.source=u.id
   action.pulse=0
   u.standard923={"at":match_time,"pos":p}
   waves923.append(action)
   emit_fx81("knight_boom",p,2)
   for v in units.values():
    if v.team!=u.team and target923(v) and v.pos.distance_squared_to(p)<=D.K_BANNER930*D.K_BANNER930:
     if strike923(u,v,165.+80.*r+.04*bonus924(u,"maxhp",79.)): v.slow=maxf(v.slow,1.5)

func kairon_tick923(u)->bool:
 if u.fortify<=0 and u.get("armor923",0.)>0: plate923(u,0.)
 if u.has("burst929") and (u.shield<=0 or match_time>=u.wall923):
  var raw=u.burst929
  u.erase("wall923")
  u.erase("burst929")
  u.nova929=match_time
  u.wave_origin970=u.pos
  emit_fx81("knight_burst",u.pos,2)
  for v in units.values():
   if v.team!=u.team and target923(v) and v.pos.distance_squared_to(u.pos)<=D.K_NOVA933*D.K_NOVA933:
    if strike923(u,v,raw): v.slow=maxf(v.slow,1.25)
  if u.dead: return true
 if not u.has("combo923"): return false
 var a=u.combo923
 if u.stun>0 or u.get("stasis83_until",0.)>match_time:
  u.erase("combo923")
  u.erase("pose923")
  u.dest=u.pos
  return false
 u.moving=false
 var t=match_time-a.at
 u.yaw=atan2(a.dir.x,a.dir.z)
 if a.i==0:
  if t<.26: return true
  u.erase("combo923")
  emit_fx81("knight_point",u.pos,2)
  var pierced=false
  for v in units.values():
   if v.team==u.team or not target923(v): continue
   var d=v.pos-u.pos
   var along=d.dot(a.dir)
   if along>=0. and along<=D.K_JAB925 and absf(d.x*a.dir.z-d.z*a.dir.x)<=.65:
    var life=v.hp+v.shield
    var finisher=minf(160.,.07*maxf(0.,v.maxhp-v.hp)) if v.kind=="hero" else 0.
    if engage924(u,v,72.+22.*a.r+.85*bonus924(u,"ad",3.8)+.035*bonus924(u,"maxhp",79.)+finisher) and v.id in a.hits:
     apply_stun969(v,.8)
    if not pierced and life>v.hp+v.shield:
     pierced=true
     emit_fx81("knight_pierce",v.pos,2)
  return true
 var old=u.pos
 var desired=a.pos.lerp(a.end,smoothstep(0.,.32,t))
 var next=sweep_solid980(u,old,desired)
 var wall_hit=next.distance_to(desired)>.025
 var reach=old.distance_to(next)
 var blocker=null
 # Earliest intersection along the swept shield, independent of unit iteration order.
 for v in units.values():
  if v.team==u.team or v.kind!="hero" or not target923(v): continue
  var delta=v.pos-old
  var along=delta.dot(a.dir)
  var side=delta.length_squared()-along*along
  if along<0. or side>.9025: continue
  var contact=maxf(0.,along-sqrt(.9025-side))
  if contact<=reach:
   reach=contact
   blocker=v
 u.phase932=match_time+.40
 move_index80(u,old+a.dir*reach)
 for v in units.values():
  if v.team==u.team or not target923(v) or v.id in a.hits: continue
  if v.kind=="hero":
   if v!=blocker: continue
  elif Geometry3D.get_closest_point_to_segment(v.pos,old,u.pos).distance_to(v.pos)>.95: continue
  a.hits.append(v.id)
  if engage924(u,v,58.+17.*a.r+.04*bonus924(u,"maxhp",79.)) and v.kind=="hero":
   knockup980(v,.85)
   emit_fx81("knight_crash",v.pos,2)
 if blocker!=null or wall_hit or t>=.32:
  u.dest=u.pos
  u.erase("combo923")
  if blocker!=null:
   u.crash929=match_time
   u.impact923=blocker.pos
 return true

func simulate(dt:float):
 super.simulate(dt)
 for j in range(waves923.size()-1,-1,-1):
  var a=waves923[j]
  var age=match_time-a.at
  if age>=4. or not units.has(a.source):
   waves923.remove_at(j)
   continue
  var pulse=age>=a.pulse and a.pulse<4
  if pulse: a.pulse+=1
  for v in units.values():
   if v.kind!="hero" or v.team!=units[a.source].team or not target923(v): continue
   if v.pos.distance_squared_to(a.pos)>D.K_BANNER930*D.K_BANNER930: continue
   v.buff=maxf(v.buff,.12)
   if pulse and v.hp<v.maxhp: heal(v,v.maxhp*(.015+.005*a.r))

func clear_match():
 waves923.clear()
 super.clear_match()

func animate_kairon923(dt):
 for id in models:
  if not units.has(id): continue
  var u=units[id]
  if u.hero!=2 or u.kind!="hero" or u.get("practice_dummy87",false): continue
  var m=models[id]
  if not m.has("rig921"): continue
  KNIGHT923.draw(m,u,match_time,dt)
