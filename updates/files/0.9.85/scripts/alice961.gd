extends "res://scripts/kairon923.gd"
const EFX=preload("res://scripts/alice_fx961.gd")
const POWER961=[70.,55.,50.,0.,90.,75.,70.]
const GROW961=[35.,30.,30.,0.,40.,35.,35.]
const RATIO961=[.60,.50,.40,0.,.75,.60,.55]
const WIND962=[.18,.24,.22,.15,.28,.3,.26]
const REACH961=[9.,10.,8.5,0.,8.5,11.,9.]
const WIDTH961=[.5,.75,1.65,0.,2.4,1.75,1.8]
const SPELL961=["파이어볼","워터 스플래시","슬립 아이스","원소 폭발","플레임 필라","타이달 웨이브","프로스트 브레이크"]
const TEXT961=[
 "화염구가 처음 맞은 적에게 피해를 주고 2초간 화상을 입힙니다.",
 "물방울이 첫 적에게 닿거나 사거리 끝에 도달하면 폭발해 반경 3.0 안의 적에게 피해를 줍니다.",
 "폭 3.3의 얼음길이 0.5초에 걸쳐 뻗어나가며 4초간 유지됩니다. 첫 접촉 시 피해를 주고, 얼음길 위에서 적은 30% 느려지고 앨리스는 25% 빨라집니다.",
 "6초 안에 강화 Q·W·E 중 하나를 마나 소모 없이 한 번 사용합니다. 일반 스킬이 재사용 대기 중이어도 쓸 수 있으며 기존 대기시간은 그대로 흐릅니다.",
 "지정한 지점에 0.6초 뒤 불기둥이 솟아 반경 2.4 안의 모든 적에게 피해를 줍니다.",
 "폭 3.5의 파도가 경로상의 모든 적을 관통해 피해를 주고 진행 방향으로 1.0만큼 밀어냅니다.",
 "폭 3.6의 경로를 따라 얼음 결정이 차례로 솟아 적에게 피해를 주고 0.8초간 속박합니다."
]
var fields961=[]
var visuals961=[]
var marks961={}
var serial961=0
var tiles961=[]
func _ready():
 EFX.load_art()
 var bank=JSON.parse_string(FileAccess.get_file_as_string("res://assets/alice_icons961.json"))
 for key in bank:
  var im=Image.new()
  if im.load_webp_from_buffer(Marshalls.base64_to_raw(key))==OK:
   im.generate_mipmaps()
   tiles961.append(ImageTexture.create_from_image(im))
 super._ready()

func skill_rank(u:Dictionary,i:int)->int:
 if u.hero==3 and i==3: return 1+int(u.level>=6)+int(u.level>=11)+int(u.level>=16)
 return super.skill_rank(u,i)

func skill_points(u:Dictionary)->int:
 if u.hero==3: return maxi(0,u.level+1-skill_rank(u,3)-u.ranks[0]-u.ranks[1]-u.ranks[2])
 return super.skill_points(u)

func can_rank(u:Dictionary,i:int)->bool:
 if u.hero==3 and i==3: return false
 return super.can_rank(u,i)

func skill_cast_time75(h:int,i:int)->float:
 if h==3 and i in [0,1,2,3]: return WIND962[i]
 return super.skill_cast_time75(h,i)

func passive_meter(u:Dictionary)->Array:
 if u.hero==3: return [maxf(0.,u.get("burst961",0.)-match_time),6.,"원소 폭발 · 강화 스킬 선택"] if u.get("burst961",0.)>match_time else [0.,0.,"원소 반응"]
 return super.passive_meter(u)

func cost961(u,i):
 return 0 if i==3 or u.get("burst961",0.)>match_time else [45,60,65][i]+5*maxi(0,skill_rank(u,i)-1)

func cd961(u,i):
 return ([8.,12.,14.,40.][i]-[.5,1.,1.,5.][i]*maxi(0,skill_rank(u,i)-1))*100./(100.+u.haste)

func available961(u,i):
 if u.has("cast75") or u.dead or u.stun>0 or u.has("snow_flight935") or u.get("stasis83_until",0.)>match_time: return false
 if u.get("release75",false): return true
 if u.get("burst961",0.)>match_time: return i<3
 return skill_rank(u,i)>0 and u.cd[i]<=0. and u.mp>=cost961(u,i)

func cast(u:Dictionary,i:int,p:Vector3):
 if u.hero!=3 or i<0 or i>3:
  super.cast(u,i,p)
  return
 if not p.is_finite(): return
 if u.has("cast75") and u.cast75.i==3 and i<3 and not u.dead and u.stun<=0:
  u.follow962=[i,p]
  return
 if not available961(u,i): return
 if not u.get("release75",false):
  var slot=i+4 if i<3 and u.get("burst961",0.)>match_time else i
  if not start_skill75(u,i,u.pos if i==3 else p,0): return
  u.cast75.end=match_time+WIND962[slot]
  u.gesture961=slot
  u.gesture_start961=match_time
  u.gesture_len961=WIND962[slot]/.39
  u.portal70=false
  return
 var k=u.gesture961
 var ult=k>=4
 if not ult and (u.cd[i]>0 or u.mp<cost961(u,i)): return
 var level=maxi(1,skill_rank(u,i))
 var dir:Vector3=p-u.pos
 dir.y=0
 if dir.length_squared()<.0001: dir=Vector3(sin(u.yaw),0,cos(u.yaw))
 dir=dir.normalized()
 if i!=3: u.yaw=atan2(dir.x,dir.z)
 var mana=u.mp
 if not ult: u.mp-=cost961(u,i)
 if ult: u.burst961=0.
 else: u.cd[i]=cd961(u,i)
 u.shop_undo86=[]
 u.portal70=false
 pending_casts.erase(u.id)
 if i==3:
  u.burst961=match_time+6.
 else: cancel_attack(u)
 on_skill961(u,mana)
 on_cast961(u,i)
 serial961+=1
 var origin=u.pos.move_toward(p,8.5) if k==4 else u.pos
 var f={"k":k,"id":u.id,"p":origin,"dir":dir,"age":0.,"seen":{},"ap":u.ap,"rank":level,"serial":serial961,"raw":POWER961[k]+GROW961[k]*(level-1)+RATIO961[k]*u.ap}
 event961(k,origin,dir,serial961,u.id)
 emit_fx81("alice"+str(k),u.pos,2)
 if k!=3: fields961.append(f)
 elif u.has("follow962"):
  var follow=u.follow962
  u.erase("follow962")
  u.erase("release75")
  cast(u,follow[0],follow[1])

func cancel_skill75(u:Dictionary):
 if u.hero==3 and u.has("cast75"):
  u.erase("gesture_start961")
  u.erase("follow962")
 super.cancel_skill75(u)

func bot_ready83(u:Dictionary,i:int)->bool:
 if u.hero==3 and i>=0 and i<4: return available961(u,i)
 return super.bot_ready83(u,i)
func bot_cast83(u:Dictionary,i:int,p:Vector3)->bool:
 if u.hero==3 and i>=0 and i<4:
  if not available961(u,i): return false
  cast(u,i,clamp_pos(p))
  return true
 return super.bot_cast83(u,i,p)
func bot_fight83(u:Dictionary,e:Dictionary,enemies:Array,advantage:float)->bool:
 if u.hero!=3: return super.bot_fight83(u,e,enemies,advantage)
 if match_time-u.get("gesture_start961",-5.)<.28: return false
 var d=u.pos.distance_to(e.pos)
 var mark=e.get("elem961",-1) if e.get("until961",0.)>match_time else -1
 if u.get("burst961",0.)>match_time:
  return d<=11 and bot_cast83(u,2 if mark==1 and d<8.5 else (0 if d<=8.5 else 1),e.pos)
 if mark>=0 and d<=8.5 and bot_cast83(u,3,u.pos): return true
 for i in ([2,0,1] if mark==1 else [1,0,2]):
  if d<=REACH961[i] and bot_cast83(u,i,e.pos): return true
 return false

func enemy961(a,b):
 return not b.dead and not snow_immune985(b) and b.team!=a.team and b.kind not in ["tower","core"] and b.get("stasis83_until",0.)<=match_time

func reaction961(a,v,element,ap,spell=null):
 if snow_immune985(v): return -1
 var old=v.get("elem961",-1) if v.get("until961",0.)>match_time else -1
 # Lethal hits may still trigger ground reactions at the impact point.
 if v.dead and (v.get("owner961",-1)!=a.id or not ((old==0 and element==0) or (old>=0 and old+element==1))): return -1
 if old<0 or v.get("owner961",-1)!=a.id:
  v.elem961=element
  v.owner961=a.id
  v.until961=match_time+6.
  return -1
 v.until961=0.
 v.elem961=-1
 var pair=mini(old,element)*3+maxi(old,element)
 var progress=clampf((a.level-1)/17.,0.,1.)
 match pair:
  0:
   for other in units.values():
    if enemy961(a,other) and other.pos.distance_squared_to(v.pos)<=EFX.BURN*EFX.BURN: damage(other.id,a.id,40.+120.*progress+.35*ap,"magic")
  4:
   v.erode961=match_time+4.
   v.damp961=match_time+1.
   if not a.dead and (spell==null or not spell.get("refunded962",false)):
    if spell!=null: spell.refunded962=true
    if a.mp<a.maxmp:
     a.mp=minf(a.maxmp,a.mp+a.maxmp*.05)
     event961(19,a.pos,Vector3.ZERO,0,a.id)
  8: v.frost961=match_time+3.
  1:
   var center=v.pos
   if not v.dead: damage(v.id,a.id,60.+140.*progress+.55*ap,"magic")
   event961(11,center,Vector3(a.team,match_time,0.),0,a.id)
   return pair
  2:
   var melt=v.hp*(.06+.00015*ap)
   damage(v.id,a.id,melt if v.kind=="hero" else minf(150.,melt),"magic")
  5:
   if v.get("freeze_cd961",0.)>match_time: return -1
   v.freeze_cd961=match_time+8.
   apply_stun969(v,1.2,true)
 event961(10+pair,v.pos,Vector3.ZERO,0,v.id)
 return pair

func impact961(f,u,v):
 if v.dead or snow_immune985(v) or f.seen.has(v.id): return
 f.seen[v.id]=true
 var before=v.hp+v.shield
 damage(v.id,u.id,f.raw,"magic")
 if not v.dead and v.hp+v.shield>=before: return
 var pair=reaction961(u,v,f.k%4,f.ap,f)
 if v.dead: return
 match f.k:
  0:
   v.burning969=match_time+2.
   fields961.append({"k":7,"id":u.id,"target":v.id,"age":0.,"ticks":0,"raw":(10.+5.*(f.rank-1)+.1*f.ap)*.25})
  5:
   var end=clamp_pos(v.pos+f.dir)
   if not blocked(v,end,v.pos): v.pos=end
  6:
   if pair!=5: v.root961=match_time+.8

func entry964(along,side,r,first,last):
 if side>r or along<0.: return INF
 var span=sqrt(maxf(0.,r*r-side*side))
 if along+span<first or along-span>last:return INF
 return along-span

func aim_update():
 super.aim_update()
 var selected=last_preview if aim<0 and cast_preview_time>0 else aim
 if selected not in [0,1,2] or not aim_ring.visible or not units.has(local_id):return
 var u=units[local_id]
 if u.hero!=3:return
 var k=selected+4 if u.get("burst961",0.)>match_time else selected
 if k==4:return
 var d=ground_point()-u.pos
 d.y=0.
 d=d.normalized() if d.length_squared()>.0001 else Vector3(sin(u.yaw),0.,cos(u.yaw))
 var reach=REACH961[k]
 var first=null
 var nearest=INF
 if k in [0,1]:
  for v in units.values():
   if not enemy961(u,v) or not sees972(u,v):continue
   var delta=v.pos-u.pos
   var entry=entry964(delta.dot(d),absf(delta.cross(d).y),WIDTH961[k]+radius(v),0.,REACH961[k])
   if entry<nearest:
    nearest=entry
    first=v
  reach=clampf(nearest,0.,reach)
 preview_shape.rotation.y=atan2(d.x,d.z)
 preview_shape.scale.z=maxf(.001,reach/REACH961[k])
 if k==1:
  target_ring.position=u.pos+d*reach
  target_ring.scale=Vector3(EFX.SPLASH,1.,EFX.SPLASH)
  target_ring.show()
 elif k==0 and first!=null and first.get("elem961",-1)==0 and first.get("owner961",-1)==u.id and first.get("until961",0.)>match_time:
  target_ring.position=first.pos
  target_ring.scale=Vector3(EFX.BURN,1.,EFX.BURN)
  target_ring.show()

func tick961(f,dt):
 if not units.has(f.id): return true
 var a=units[f.id]
 var k=f.k
 var prev=f.age
 f.age+=dt
 if k==7:
  if not units.has(f.target) or units[f.target].dead: return true
  while f.ticks<4 and f.age+.00001>=(f.ticks+1)*.5:
   f.ticks+=1
   periodic_damage985(f.target,f.id,f.raw,"magic")
  return f.ticks==4
 if k==4 and f.age<.6: return false
 var speed=[16.,9.5,17.,0.,0.,11.,19.][k]
 var reach=REACH961[k]
 var end=minf(reach,speed*f.age)
 var start=speed*prev
 var target=null
 var best=INF
 for v in units.values():
  if k==2 and v.id==a.id:
   var local=v.pos-f.p
   if local.dot(f.dir)>=0 and local.dot(f.dir)<=end and absf(local.cross(f.dir).y)<=WIDTH961[k]: a.icewalk961=match_time+.08
  if not enemy961(a,v): continue
  if k==4:
   if v.pos.distance_squared_to(f.p)<=EFX.PILLAR*EFX.PILLAR: impact961(f,a,v)
   continue
  var delta=v.pos-f.p
  var along=delta.dot(f.dir)
  var side=absf(delta.cross(f.dir).y)
  if k==2:
   if along>=0. and along<=end and side<=WIDTH961[k]:
    v.iceslow961=match_time+.08
    impact961(f,a,v)
  elif k in [5,6]:
   if along>=start and along<=end and side<=WIDTH961[k]: impact961(f,a,v)
  else:
   var hit=entry964(along,side,WIDTH961[k]+radius(v),start,end)
   if hit<best:
    best=hit
    target=v
 if k==4: return true
 if k==2: return f.age>=4.
 if k in [5,6]: return end>=reach
 if target==null and end<reach: return false
 var point=f.p+f.dir*clampf(best,0.,reach)
 if target!=null and akane_parry812(target,a.id,f.raw,"magic",-f.dir):
  event961(13,point,Vector3.ZERO,f.serial,a.id)
  return true
 event961(8+k,point,Vector3.ZERO,f.serial,a.id)
 if k==0:
  if target!=null:
   emit_fx81("alice8",point,2)
   impact961(f,a,target)
 else:
  for v in units.values():
   if enemy961(a,v) and v.pos.distance_squared_to(point)<=EFX.SPLASH*EFX.SPLASH: impact961(f,a,v)
 return true

func simulate(dt:float):
 var count=fields961.size()
 super.simulate(dt)
 for i in range(mini(count,fields961.size())-1,-1,-1):
  if tick961(fields961[i],dt): fields961.remove_at(i)

func clear_steam972():
 for zone in steam972:
  if is_instance_valid(zone.node): zone.node.queue_free()
 steam972.clear()

func draw_steam972():
 for j in range(steam972.size()-1,-1,-1):
  var z=steam972[j]
  if ended or match_time>=z.until:
   z.node.queue_free()
   steam972.remove_at(j)
   continue
  var age=clampf(1.-(z.until-match_time)/STEAM972.LIFE,0.,1.)
  for sheet in z.node.get_children(): sheet.material_override.set_shader_parameter("age",age)

func clear_match():
 clear_steam972()
 monitor961=-1.
 fields961.clear()
 for fx in visuals961:
  if is_instance_valid(fx.node): fx.node.queue_free()
 visuals961.clear()
 for n in marks961.values():
  if is_instance_valid(n): n.queue_free()
 marks961.clear()
 super.clear_match()

func event961(k,p,d,serial,id):
 receive961(k,p,d,serial,id)
 if online and hosting: receive961.rpc(k,p,d,serial,id)

@rpc("authority","call_remote","reliable")
func receive961(k:int,p:Vector3,d:Vector3,serial:int,id:int):
 if not playing or ended: return
 if k==11:
  # Reliable reaction event carries the original caster team and host clock.
  var expiry=d.y+STEAM972.LIFE
  if expiry<=match_time: return
  steam972.append({"p":p,"until":expiry,"team":int(d.x),"node":STEAM972.create(world,p)})
  d=Vector3.ZERO
 if k in [8,9,13]:
  for fx in visuals961:
   if fx.serial==serial: fx.age=99.
 if k==13:return
 # Share the visual event timestamp. play_fx81 coalesces simultaneous procs.
 var sound_id={9:9,10:10,11:11,12:12,14:13,15:14,18:15}.get(k,-1)
 if sound_id>=0: play_fx81("alice"+str(sound_id),p,2)
 monitor961=match_time+11.
 var fx=EFX.make(world,k,p,d)
 fx.serial=serial
 fx.id=id
 visuals961.append(fx)

func _process(dt):
 super._process(dt)
 if not steam972.is_empty(): draw_steam972()
 if not playing or ended: return
 for i in range(visuals961.size()-1,-1,-1):
  var f=visuals961[i]
  if EFX.draw(f,dt,units):
   f.node.queue_free()
   visuals961.remove_at(i)
 EFX.charge(self)
 if not marks961.is_empty() or match_time<monitor961: EFX.marks(self,marks961)

var monitor961=-1.
func clean961(v):
 for key in ["burning969","frozen969","span969","follow962","elem961","until961","owner961","root961","iceslow961","icewalk961","burst961","erode961","damp961","frost961","freeze_cd961","gesture_start961"]:
  v.erase(key)
func respawn(u:Dictionary):
 clean961(u)
 super.respawn(u)
func reset_practice_dummies87():
 super.reset_practice_dummies87()
 clear_steam972()
 fields961.clear()
 for v in units.values():
  if v.get("practice_dummy87",false): clean961(v)
 for f in visuals961:
  if f.k!=3: f.age=99.
