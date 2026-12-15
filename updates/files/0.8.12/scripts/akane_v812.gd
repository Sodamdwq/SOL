extends "res://scripts/items_v89.gd"

var akane_skill812=false
var akane_bleeds812:Dictionary={}
var akane_energy_ui812=false

func akane_stacks812(u:Dictionary,count:int):
 var capped=clampi(count,0,15)
 var old=float(u.get("akane_bonus812",0.0))
 var bonus=float(capped)*(2.0+float(u.level)*.15)
 u.akane_stacks812=capped
 u.akane_bonus812=bonus
 u.ad+=bonus-old

func recalc(u:Dictionary,full:bool=false):
 var energy=float(u.get("mp",200.0))
 super.recalc(u,full)
 if u.kind=="hero" and u.hero==0:
  u.maxmp=200.0
  u.mp=200.0 if full else clampf(energy,0.0,200.0)
  u.akane_bonus812=0.0
  akane_stacks812(u,int(u.get("akane_stacks812",0)))

func passive_meter(u:Dictionary)->Array:
 if u.hero==0:
  var n=int(u.get("akane_stacks812",0))
  return [float(n),15.0,"닌자의 눈  %d/15  ·  공격력 +%.1f"%[n,float(u.get("akane_bonus812",0.0))]]
 return super.passive_meter(u)

func skill_cast_time75(hero:int,slot:int)->float:
 if hero==0: return 0.0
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

func akane_ready812(u:Dictionary,i:int)->bool:
 return not u.dead and u.stun<=0.0 and u.cd[i]<=0.0 and skill_rank(u,i)>0 and u.mp>=D.HEROES[0].cost[i] and float(u.get("stasis83_until",0.0))<=match_time

func akane_target812(u:Dictionary,p:Vector3)->Dictionary:
 var target:Dictionary={}
 var distance=1.5
 for v in units.values():
  if v.kind!="hero" or not akane_enemy812(u,v): continue
  var d=v.pos.distance_to(p)
  if d<distance:
   target=v; distance=d
 return target

func cast(u:Dictionary,i:int,p:Vector3):
 if u.hero!=0 or i<0 or i>=4:
  super.cast(u,i,p)
  return
 if not p.is_finite() or not akane_ready812(u,i): return
 var target:Dictionary={}
 var destination=u.pos
 if i==2:
  target=akane_target812(u,p)
  if target.is_empty() or u.pos.distance_to(target.pos)>6.0: return
  var facing=Vector3(sin(target.yaw),0,cos(target.yaw))
  var found=false
  for angle in [0.0,.45,-.45,.9,-.9]:
   var q=clamp_pos(target.pos-facing.rotated(Vector3.UP,angle)*1.35)
   if q.distance_to(target.pos)>.8 and not blocked(u,q,u.pos):
    destination=q; found=true; break
  if not found: return
  if u.owner==0 and not unsafe_tower(u,destination).is_empty(): return
 var rank=skill_rank(u,i)
 var cd=[maxf(4.0,6.0-.5*(rank-1)),maxf(10.0,16.0-1.5*(rank-1)),maxf(8.0,12.0-(rank-1)),65.0-7.5*(rank-1)][i]
 var cost=float(D.HEROES[0].cost[i])
 var start:Vector3=u.pos
 var dir=akane_face812(u,p) if i!=3 else Vector3(sin(u.yaw),0,cos(u.yaw))
 cancel_attack(u); pending_casts.erase(u.id)
 u.mp-=cost
 u.cd[i]=float(cd)*100.0/(100.0+u.haste)
 u.attack_anim=.28
 if "spellblade76" in u.get("v71_effects",[]): u.spellblade76_until=match_time+3.0
 match i:
  0:
   var raw=45.0+25.0*(rank-1)+u.ad*.80
   akane_skill812=true
   for v in units.values():
    if not akane_enemy812(u,v): continue
    var delta:Vector3=v.pos-start
    if delta.length()<=4.2 and (delta.length()<.1 or delta.normalized().dot(dir)>=cos(PI*.34)):
     damage(v.id,u.id,raw,"physical")
   akane_skill812=false
   akane_fx_send812(0,start,start+dir*4.2)
   emit_fx81("slash",start,2)
  1:
   u.akane_parry_until812=match_time+.8
   u.akane_parry_dir812=dir
   u.akane_parry_rank812=rank
   akane_fx_send812(1,start,start+dir*1.7)
   emit_fx81("shield",start,2)
  2:
   u.akane_e_reset_until812=0.0
   u.akane_e_mark812=target.id
   u.akane_e_mark_until812=match_time+5.0
   u.akane_e_cd_until812=match_time+float(u.cd[2])
   u.pos=destination; u.dest=destination; u.target=0; u.attack_move=false; u.moving=false
   akane_face812(u,target.pos)
   akane_skill812=true
   damage(target.id,u.id,40.0+25.0*(rank-1)+u.ad*.65,"physical")
   akane_skill812=false
   akane_fx_send812(2,start,destination)
   emit_fx81("dash",destination,2)
  3:
   var stacks=int(u.get("akane_stacks812",0))
   var raw=100.0+80.0*(rank-1)+u.ad*.9+stacks*(4.0+2.0*(rank-1))
   var bleed=30.0+20.0*(rank-1)+u.ad*.45
   akane_skill812=true
   for v in units.values():
    if not akane_enemy812(u,v) or v.pos.distance_to(start)>4.8: continue
    damage(v.id,u.id,raw,"physical")
    if not v.dead:
     v.slow=maxf(v.slow,5.0)
     var key=str(u.id)+":"+str(v.id)
     akane_bleeds812[key]={"src":u.id,"target":v.id,"tick":match_time+1.0,"left":5,"raw":bleed/5.0}
   akane_skill812=false
   akane_fx_send812(3,start,start)
   emit_fx81("ult_physical",start,2)

func akane_parry812(v:Dictionary,src:int,raw:float,dtype:String,incoming:Vector3)->bool:
 if v.kind!="hero" or v.hero!=0 or v.dead or v.get("practice_dummy87",false): return false
 if float(v.get("akane_parry_until812",0.0))<=match_time or dtype not in ["physical","magic"] or raw<=0.0: return false
 var a:Dictionary=units.get(src,{})
 if a.is_empty() or a.team==v.team or a.kind in ["tower","core"]: return false
 var dir:Vector3=v.get("akane_parry_dir812",Vector3(sin(v.yaw),0,cos(v.yaw)))
 incoming.y=0.0
 if incoming.length_squared()<.001 or incoming.normalized().dot(dir)<.30: return false
 v.akane_parry_until812=0.0
 var cap=180.0+40.0*float(v.get("akane_parry_rank812",1))+.60*v.ad
 var before=shots.size()
 projectile(v,v.pos+dir*8.0,minf(raw*1.5,cap),dtype,0,false,20.0,.30)
 if shots.size()>before:
  shots[-1].life=.42
  shots[-1].structure_ok=false
  shots[-1].akane_reflected812=true
 akane_fx_send812(4,v.pos,v.pos+dir*4.0)
 emit_fx81("heavy",v.pos,2)
 return true

func damage(id:int,src:int,raw:float,dtype:String):
 var v:Dictionary=units.get(id,{})
 var a:Dictionary=units.get(src,{})
 if not akane_projectile812 and not v.is_empty() and not a.is_empty():
  if akane_parry812(v,src,raw,dtype,a.pos-v.pos): return
 var before=0.0 if v.is_empty() else float(v.hp)+float(v.shield)
 super.damage(id,src,raw,dtype)
 if a.is_empty() or v.is_empty() or a.kind!="hero" or a.hero!=0 or a.dead or a.team==v.team or v.kind in ["tower","core"]: return
 if not (akane_skill812 or attack_source or projectile_source or akane_reflected812): return
 if before-float(v.hp)-float(v.shield)<=.001: return
 var n=int(a.get("akane_stacks812",0))
 if v.kind=="hero" or n<5:
  akane_stacks812(a,n+1)
  a.akane_decay812=match_time+5.0

func kill(v:Dictionary,src:int):
 var was_alive=not v.dead
 super.kill(v,src)
 if not was_alive or not v.dead: return
 if v.kind=="hero":
  if v.hero==0:
   akane_stacks812(v,0)
   v.akane_parry_until812=0.0; v.akane_e_mark812=0; v.akane_e_reset_until812=0.0
  for a in units.values():
   if a.kind!="hero" or a.hero!=0 or a.dead or a.team==v.team: continue
   if int(a.get("akane_e_mark812",0))==v.id and float(a.get("akane_e_mark_until812",0.0))>=match_time:
    a.akane_e_mark812=0
    a.akane_e_reset_until812=match_time+5.0
    a.cd[2]=0.0
    a.mp=minf(a.maxmp,a.mp+20.0)

func respawn(u:Dictionary):
 super.respawn(u)
 if u.hero==0:
  akane_stacks812(u,0)
  u.akane_parry_until812=0.0; u.akane_e_mark812=0; u.akane_e_reset_until812=0.0

func simulate(dt:float):
 super.simulate(dt)
 for u in units.values():
  if u.kind!="hero" or u.hero!=0 or u.dead: continue
  var n=int(u.get("akane_stacks812",0))
  if n>0 and match_time>=float(u.get("akane_decay812",0.0)):
   akane_stacks812(u,n-1); u.akane_decay812=match_time+.75
  var reset=float(u.get("akane_e_reset_until812",0.0))
  if reset>0.0 and match_time>=reset:
   u.cd[2]=maxf(0.0,float(u.get("akane_e_cd_until812",0.0))-match_time)
   u.akane_e_reset_until812=0.0
 for key in akane_bleeds812.keys():
  var b:Dictionary=akane_bleeds812[key]
  if not units.has(b.src) or not units.has(b.target) or units[b.target].dead:
   akane_bleeds812.erase(key)
   continue
  if match_time<b.tick: continue
  super.damage(b.target,b.src,b.raw,"physical")
  b.left-=1; b.tick+=1.0
  if b.left<=0: akane_bleeds812.erase(key)

func clear_match():
 akane_bleeds812.clear()
 akane_skill812=false
 super.clear_match()

func bot_fight83(u:Dictionary,e:Dictionary,enemies:Array,advantage:float)->bool:
 if u.hero==0:
  var dist=u.pos.distance_to(e.pos)
  var hp=u.hp/u.maxhp
  var count=0
  for v in enemies:
   if v.pos.distance_to(u.pos)<=4.8: count+=1
  if dist<6.0 and hp<.68 and (e.attack_anim>.05 or e.has("cast75")) and bot_cast83(u,1,e.pos): return true
  if dist<=4.8 and (count>=2 or int(u.get("akane_stacks812",0))>=8 or e.hp/e.maxhp<.30) and bot_cast83(u,3,u.pos): return true
  if dist<=4.2 and bot_cast83(u,0,e.pos): return true
  if dist<=6.0 and dist>2.1 and hp>.43 and advantage>-.1 and bot_cast83(u,2,e.pos): return true
 return super.bot_fight83(u,e,enemies,advantage)

func akane_fx_send812(i:int,start:Vector3,end:Vector3):
 akane_fx812(i,start,end)
 if hosting: akane_fx812.rpc(i,start,end)

@rpc("authority","call_remote","unreliable")
func akane_fx812(i:int,start:Vector3,end:Vector3):
 var n=Node3D.new()
 world.add_child(n); n.position=start
 var dir=end-start
 var facing=atan2(dir.x,dir.z)
 var col=Color("ed769a")
 var life=.36
 if i==0 or i==1 or i==3:
  var r=4.2 if i==0 else (1.7 if i==1 else 4.8)
  var half=PI if i==3 else PI*.34
  var steps=48 if i==3 else 22
  for j in range(steps):
   var a=facing-half+2.0*half*float(j)/steps
   var b=facing-half+2.0*half*float(j+1)/steps
   var x=Vector3(sin(a)*r,.60,cos(a)*r)
   var y=Vector3(sin(b)*r,.60,cos(b)*r)
   V.segment(n,x,y,.10,.10,col,1.1,6)
   V.segment(n,x*.94+Vector3.UP*.09,y*.94+Vector3.UP*.09,.035,.035,Color("fff1e8"),1.4,5)
  if i==3: life=.55
  elif i==1: life=.8
 elif i==2:
  V.segment(n,Vector3.UP*.55,dir+Vector3.UP*.55,.05,.025,Color("b88aef"),1.1,6)
 else:
  V.segment(n,Vector3.UP*.7,dir+Vector3.UP*.7,.09,.035,Color("fff0d5"),1.4,7)
 effects.append({"node":n,"life":life,"total":life})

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
  if float(u.get("akane_e_reset_until812",0.0))>match_time:
   compact_cooldowns[2].text="재사용"
