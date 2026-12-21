extends RefCounted
const V=preload("res://scripts/visual.gd")
const C=[Color("ff5822"),Color("2372ff"),Color("a6ffff"),Color("bc74ff")]
const Y=Vector3.UP
static var art=[]
static func load_art():
 if art.size()==16:return
 art.clear()
 for j in 2:
  for encoded in JSON.parse_string(FileAccess.get_file_as_string("res://assets/alice_vfx962_%d.json"%j)):
   var im=Image.new()
   im.load_webp_from_buffer(Marshalls.base64_to_raw(encoded))
   im.generate_mipmaps()
   art.append(ImageTexture.create_from_image(im))

static func sprite(parent,k,size,pos,flat=false):
 var s=Sprite3D.new()
 s.texture=art[k]
 s.pixel_size=size/s.texture.get_width()
 s.position=pos
 s.shaded=false
 s.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 s.double_sided=true
 if flat: s.axis=Vector3.AXIS_Y
 else: s.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 parent.add_child(s)
 return s

static func make(world,k,p,d):
 var n=V.pivot(world,p+Y*.13)
 n.rotation.y=atan2(d.x,d.z)
 var life=[.563,1.054,4.,6.,1.16,1.,1.08][k] if k<7 else (.94 if k==15 else .54)
 var parts=[]
 match k:
  0,1:
   var orb=sprite(n,k+4,1.85 if k==0 else 1.7,Vector3.ZERO)
   if k==0:
    orb.billboard=BaseMaterial3D.BILLBOARD_DISABLED
    orb.axis=Vector3.AXIS_Y
    orb.rotation.y=-PI*.5
    orb.position.z=-.43
   for i in 5:
    var q=sprite(n,3 if not i%2 else k,.56-i*.06,Vector3(0,0,-.23-i*.23))
    q.modulate=C[k]
    parts.append(q)
  2:
   for j in 5:
    var s=sprite(n,6,3.65,Vector3(0,.006*j,0),true)
    s.flip_h=j%2==1
    parts.append(s)
   parts.append(sprite(n,14,2.8,Y*.18))
  3:
   sprite(n,11,3.3,Y*.04,true)
   for j in 3: parts.append(sprite(n,j,.62,Y))
  4:
   var glyph=sprite(n,7,5.,Vector3.ZERO,true)
   glyph.modulate=Color(1.,.42,.18)
   for j in 3:parts.append(sprite(n,8,5.-1.6*abs(j-1),Vector3((j-1)*1.05,0,0)))
   parts.append(sprite(n,12,4.5,Y*.35))
  5:
   for j in 3:
    var wave=sprite(n,9,2.75 if j==1 else 1.98,Vector3((j-1)*.88,1.,-.24*abs(j-1)))
    wave.flip_h=j==2
    parts.append(wave)
   sprite(n,13,3.45,Vector3(0,.05,-.65),true)
  6:
   for j in 9:
    var q=sprite(n,10,3.58,Vector3(sin(j*4.)*.15,0,.5+j))
    q.flip_h=j%2==1
    parts.append(q)
  19:
   for j in 3:parts.append(sprite(n,1,.4,Y*.2))
  _:
   var tile={8:12,9:13,10:12,11:15,12:14,14:11,15:10,18:14}[k]
   var w=5. if k in [9,10] else (1.75 if k==8 else 2.6)
   var hit=sprite(n,tile,w,Y*.76)
   if k==14:hit.modulate=Color(.3,.85,1)
   if k in [11,12,15,18,14,10]:
    sprite(n,{10:0,11:13,12:12,14:13,15:2,18:10}[k],w*.71,Y*.53)
   for i in 6:
    var q=sprite(n,3,.37,Vector3.ZERO)
    q.modulate=C[{8:0,9:1,10:0,11:1,12:0,14:1,15:2,18:2}[k]]
    parts.append(q)
 return {"node":n,"p":p,"d":d,"k":k,"age":0.,"life":life,"pieces":parts}

static func draw(f,dt,units):
 f.age+=dt
 if f.age>=f.life:return true
 var t=f.age/f.life
 var n=f.node
 match f.k:
  0,1:
   n.position=f.p+Y+f.d*f.age*(16. if f.k==0 else 9.5)
   for i in 5:
    f.pieces[i].position.x=.15*sin(i*4.+t*19.)
    f.pieces[i].position.y=.15*cos(i*4.+t*19.)
    f.pieces[i].modulate.a=(1.-i*.16)*(.8+.2*sin(t*32.+i))
  2:
   var front=minf(8.5,f.age*17.)
   for j in 5:
    var s=f.pieces[j]
    var start=j*1.7
    var span=clampf(front-start,0.,1.7 if j==4 else 1.97)
    s.visible=span>0.
    s.position.z=start+span*.5
    s.scale.z=maxf(.001,span/3.65)
    s.modulate.a=.86*(1.-smoothstep(.88,1.,t))
   f.pieces[5].position.z=front
   f.pieces[5].modulate.a=.78*(1.-smoothstep(.48,.65,f.age))
  3:
   var u=units.get(f.id,{})
   if u.is_empty() or u.dead or (f.age>.23 and u.get("burst961",0.)<=0.): return true
   n.position=u.pos+Y*.15
   n.rotation.y+=dt*3.6
   for i in 3:
    var a=i*TAU/3.
    f.pieces[i].position=Vector3(cos(a),1.+.33*sin(a+f.age*5.),sin(a))
  4:
   n.get_child(0).rotation.y+=dt*2.9
   for j in 4:
    var q=f.pieces[j]
    var h=f.age-.6-.035*abs(j-1)
    q.visible=h>0.
    if not q.visible: continue
    q.scale.y=maxf(.001,smoothstep(0.,.13,h)*(1.-smoothstep(.32,.56,h)))
    q.position.y=q.scale.y*(2.28 if j==1 else .9)
    q.modulate.a=1.-smoothstep(.3,.53,h)
  5:
   n.position=f.p+Y*.1+f.d*11.*f.age
   for i in 3:
    f.pieces[i].scale.y=.98+.17*sin(i*1.3+t*14.)
    f.pieces[i].position.y=f.pieces[i].scale.y*(1.24 if i==1 else .88)
  6:
   for q in f.pieces:
    var h=f.age-q.position.z/19.
    q.visible=h>0
    q.scale.y=.001+smoothstep(0.,.09,h)*(1.-smoothstep(.25,.59,h))
    q.position.y=q.scale.y*1.48
    q.modulate.a=1.-smoothstep(.2,.56,h)
  19:
   var caster=units.get(f.id,{})
   if caster.is_empty() or caster.dead:return true
   n.position=caster.pos
   for j in 3:
    var angle=TAU*j/3.+t*3.6
    f.pieces[j].position=Vector3(cos(angle)*(1.-t),.15+t*1.45,sin(angle)*(1.-t))
    f.pieces[j].modulate.a=1.-smoothstep(.7,1.,t)
  _:
   n.scale=Vector3.ONE*(.34+.66*smoothstep(0.,.34,t))
   for q in n.get_children():q.modulate.a=1.-smoothstep(.47,1.,t)
   for i in 6:
    var a=i*TAU/6.+t
    f.pieces[i].position=Vector3(cos(a)*t*1.45,.4+t*(1+i%3),sin(a)*t*1.45)
   if f.k==11:n.position.y=t*1.5
 return false

static func charge(g):
 for id in g.units:
  if g.units[id].hero!=3 or not g.models.has(id):continue
  var m=g.models[id]
  if not m.has("alice961"): continue
  var u=g.units[id]
  var a=u.get("cast75",{})
  if a.is_empty() or u.dead:
   if m.has("charge962"):
    m.charge962.hide()
    m.rig921.Drone.get_node("Gather962").hide()
   continue
  if not m.has("charge962"):
   m.charge962=V.pivot(m.node,Y*.14)
   sprite(m.charge962,7,2.66,Vector3.ZERO,true)
   sprite(m.rig921.Drone,3,1.12,Vector3.ZERO).name="Gather962"
  var t=clampf((g.match_time-a.start)/(a.end-a.start),0.,1.)
  m.charge962.show()
  m.charge962.rotation.y=t*2.1
  m.charge962.scale=Vector3.ONE*(.4+.6*t)
  m.charge962.get_child(0).modulate=Color(C[a.i],.4+t*.6)
  var jewel=m.rig921.Drone.get_node("Gather962")
  jewel.modulate=C[a.i]
  jewel.scale=Vector3.ONE*(.25+t)
  jewel.show()

static func marks(g,cache):
 for id in cache.keys():
  var v=g.units.get(id,{})
  if v.is_empty() or v.dead or v.get("until961",0.)<=g.match_time or v.get("elem961",-1)!=cache[id].get_meta("element"):
   cache[id].queue_free()
   cache.erase(id)
 for id in g.units:
  var u=g.units[id]
  if u.dead or u.get("until961",0.)<=g.match_time:continue
  var k=u.elem961
  if not cache.has(id):
   var n=V.pivot(g.world,u.pos)
   n.set_meta("element",k)
   var size=.83 if u.kind=="hero" else .56
   for j in 2:
    var icon=sprite(n,k,size*(1.19 if j==0 else 1.),Vector3.ZERO)
    icon.no_depth_test=true
    icon.render_priority=102+j
    if not j:icon.modulate=Color(.025,.034,.08,.98)
   cache[id]=n
  var mark=cache[id]
  mark.visible=g.models.has(id) and g.models[id].node.visible
  if not mark.visible:continue
  mark.position=g.models[id].node.position+Y*(1.32 if u.kind=="hero" else .77)+g.camera.global_basis.x*(.71 if u.kind=="hero" else .42)
  var remain=u.until961-g.match_time
  mark.scale=Vector3.ONE*clampf(g.camera.size/18.,1.,1.65)*(1.+(.13*sin(remain*15.) if remain<1. else .04*sin(remain*6.)))
