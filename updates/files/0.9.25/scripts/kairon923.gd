extends "res://scripts/kane_combat912.gd"

const KNIGHT923=preload("res://scripts/kairon_art923.gd")
var icons923=[]
var waves923=[]

func k_icon923(slot):
 if icons923.is_empty():
  var entries=JSON.parse_string(FileAccess.get_file_as_string("res://assets/kairon923.json"))
  for raw in entries:
   var im=Image.new()
   if im.load_webp_from_buffer(Marshalls.base64_to_raw(raw))==OK:
    icons923.append(ImageTexture.create_from_image(im))
 return icons923[slot]

func recalc(u:Dictionary,full:bool=false):
 super.recalc(u,full)
 if u.hero==2 and u.get("fortify",0.)>0: u.armor+=u.get("armor923",0.)

func plate923(u,amount):
 u.armor+=amount-u.get("armor923",0.)
 u.armor923=amount

func kill(v:Dictionary,src:int):
 super.kill(v,src)
 if v.hero==2 and v.dead:
  v.erase("combo923")
  v.erase("pose923")
  v.erase("bash_until924")
  v.fortify=0.
  plate923(v,0.)
  v.wall923=0.

func cast(u:Dictionary,i:int,p:Vector3):
 if u.hero==2:
  if u.has("cast75") and i>=4 and i<6 and u.spells[i-4]!=4: return
  if not p.is_finite() or (u.has("combo923") and (i<4 or i>5 or u.spells[i-4]!=4)): return
  if i==2 and p.distance_squared_to(u.pos)<.01: return
  if i==1: p=u.pos
 super.cast(u,i,p)

func target923(v):
 return not v.dead and v.kind not in ["tower","core"] and v.get("stasis83_until",0.)<=match_time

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
 var amount=80.+30.*r+.08*u.maxhp+.04*bonus924(u,"maxhp",79.)
 u.shield=maxf(u.shield,amount)
 u.shield_time=maxf(u.shield_time,3.)
 u.wall923=match_time+3.
 var friend=null
 for ally in units.values():
  if ally.kind!="hero" or ally.id==u.id or ally.team!=u.team or not target923(ally): continue
  if ally.pos.distance_squared_to(u.pos)>12.25: continue
  if friend==null or ally.hp/ally.maxhp<friend.hp/friend.maxhp: friend=ally
 if friend!=null and friend.shield<amount*.30:
  friend.shield=amount*.30
  friend.shield_time=maxf(friend.shield_time,3.)
  effect(friend.pos,1.,Color("67bbff"),.42)

func basic_attack(u:Dictionary,v:Dictionary):
 if u.kind!="hero" or u.hero!=2 or not target923(v):
  super.basic_attack(u,v)
  return
 var before=v.hp+v.shield
 super.basic_attack(u,v)
 if before<=v.hp+v.shield and not v.dead: return
 u.hit923=match_time
 u.slam923=v.kind=="hero" and u.get("bash_until924",0.)>match_time and not u.dead
 if u.slam923:
  u.erase("bash_until924")
  u.bash_cd924=match_time+8.
  if not v.dead: v.slow=maxf(v.slow,1.)
  heal(u,20.+.03*u.maxhp)
  u.impact923=v.pos
  emit_fx81("knight_bash",v.pos,2)

func act_unit(u:Dictionary,dt:float):
 if u.kind=="hero" and u.hero==2:
  if u.has("combo923"):
   u.moving=false
   return
  var started=not pending.has(u.id)
  super.act_unit(u,dt)
  if started and pending.has(u.id):
   u.swing923=match_time
   u.wind923=pending[u.id].time
   u.bashing923=u.get("bash_until924",0.)>match_time+u.wind923 and units[u.target].kind=="hero"
  return
 super.act_unit(u,dt)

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
     if engage924(u,v,40.+14.*r+.40*bonus924(u,"armor",3.)): action.hits.append(v.id)
     if life>v.hp+v.shield and not action.has("contact"):
      action.contact=true
      emit_fx81("knight_bash",v.pos,2)
  1:
   protect924(u,r)
  2:
   var end=u.pos
   for k in range(1,34):
    var q=clamp_pos(u.pos+dir*minf(5.2,p.distance_to(u.pos))*k/33.)
    if not hard_clear78(u,q): break
    end=q
   action.end=end
   u.combo923=action
   u.dest=end
   u.fortify=4.
   plate923(u,20+5*r)
  3:
   u.standard923=u.pose923.duplicate()
   action.source=u.id
   action.front=0.
   action.raw=175.+90.*r+.30*bonus924(u,"ad",3.8)+.03*bonus924(u,"maxhp",79.)
   action.hits.append(u.id)
   u.buff=maxf(u.buff,3.)
   waves923.append(action)

func kairon_tick923(u)->bool:
 if u.fortify<=0 and u.get("armor923",0.)>0: plate923(u,0.)
 if u.shield<=0 and u.has("wall923"): u.erase("wall923")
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
    if engage924(u,v,60.+20.*a.r+.35*bonus924(u,"ad",3.8)) and v.id in a.hits:
     v.stun=maxf(v.stun,.8)
    if not pierced and life>v.hp+v.shield:
     pierced=true
     emit_fx81("knight_pierce",v.pos,2)
  return true
 var old=u.pos
 move_index80(u,a.pos.lerp(a.end,smoothstep(0.,.32,t)))
 for v in units.values():
  if v.team==u.team or not target923(v) or v.id in a.hits: continue
  if Geometry3D.get_closest_point_to_segment(v.pos,old,u.pos).distance_to(v.pos)<=.95:
   a.hits.append(v.id)
   var life=v.hp+v.shield
   engage924(u,v,55.+15.*a.r+.03*bonus924(u,"maxhp",79.))
   if life>v.hp+v.shield and not a.has("contact"):
    a.contact=true
    emit_fx81("knight_bash",v.pos,2)
 if t>=.32: u.erase("combo923")
 return true

func simulate(dt:float):
 super.simulate(dt)
 for j in range(waves923.size()-1,-1,-1):
  var a=waves923[j]
  if not units.has(a.source):
   waves923.remove_at(j)
   continue
  var u=units[a.source]
  var front=minf(11.,(match_time-a.at)*15.)
  for v in units.values():
   if not target923(v) or v.id in a.hits: continue
   var d=v.pos-a.pos
   var along=d.dot(a.dir)
   if along<maxf(0.,a.front-.65) or along>front or absf(d.x*a.dir.z-d.z*a.dir.x)>3.4: continue
   a.hits.append(v.id)
   if v.team==u.team:
    if v.kind=="hero": v.buff=maxf(v.buff,3.)
   else:
    var life=v.hp+v.shield
    if strike923(u,v,a.raw): v.slow=maxf(v.slow,1.5)
    if life>v.hp+v.shield and not a.has("contact"):
     a.contact=true
     emit_fx81("knight_boom",v.pos,2)
  a.front=front
  if front>=11.: waves923.remove_at(j)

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
