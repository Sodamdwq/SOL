extends RefCounted
# Akane-specific authored choreography; no downloaded animation data.
# Positions are body-space, +Z forward, anatomical right is -X.
const P=preload("res://scripts/akane_precision839.gd")

static func cleanup846():
 for path in ["user://sol_ual1_cc0.glb","user://sol_ual2_cc0.zip"]:
  if FileAccess.file_exists(path):
   var err=DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
   if err!=OK: push_warning("SOL: old motion cache could not be removed: "+path)

static func initialize(m:Dictionary)->Dictionary:
 var sk:Skeleton3D=m.mesh_skeleton837
 var body:Node3D=m.body
 var names={1:"Hips",2:"Spine",29:"Spine1",3:"Spine2",4:"Neck",5:"Head",25:"LeftShoulder",6:"LeftArm",7:"LeftForeArm",8:"LeftHand",26:"RightShoulder",9:"RightArm",10:"RightForeArm",11:"RightHand",12:"LeftUpLeg",13:"LeftLeg",14:"LeftFoot",27:"LeftToeBase",15:"RightUpLeg",16:"RightLeg",17:"RightFoot",28:"RightToeBase"}
 var mp={}
 for id in names:
  var b=sk.find_bone(names[id])
  if b>=0: mp[id]=b
 for id in [1,2,3,5,6,7,8,9,10,11,12,13,14,15,16,17]:
  if not mp.has(id): return {}
 sk.reset_bone_poses()
 sk.force_update_all_bone_transforms()
 var pts={}
 for id in mp: pts[id]=P.rest_point839(body,sk,int(mp[id]))
 var right=P.hand_info839(body,sk,int(mp[11]),int(mp[10]))
 var left=P.hand_info839(body,sk,int(mp[8]),int(mp[7]))
 var side=signf(pts[9].x-pts[6].x)
 if is_zero_approx(side): side=-1.0
 var state={"map":mp,"rest":pts,"hand_right":right,"hand_left":left,"side":side,"clock":0.0,"kind":-99,"phase":0.0,"action":0,"angles":{},"foot_anchors":{},"move":0.0,"turn":0.0,"fall":0.0}
 return state

# Each key: t, grip X relative to right side, grip Y from shoulders,
# grip forward, blade azimuth (toward anatomical right), elevation,
# pelvis yaw, chest yaw, body drop, lead-foot travel.
# Wind-up -> accelerating cut -> follow-through -> relaxed guard.
static func keys846(action:int)->Array:
 var guard=[0.,.21,-.32,.25,36.,-22.,0.,0.,.015,0.]
 var finish=[1.,.21,-.32,.25,36.,-22.,0.,0.,.015,0.]
 match action:
  0: return [guard,[.16,.25,-.13,.13,82.,52.,-12.,-11.,.055,-.02],[.31,.21,-.08,.27,65.,38.,-4.,-5.,.045,.02],[.60,-.10,-.36,.40,-45.,-20.,15.,20.,.035,.15],[.78,-.14,-.43,.22,-67.,-38.,17.,13.,.045,.13],finish]
  1: return [guard,[.17,-.12,-.43,.18,-75.,-38.,13.,12.,.052,.01],[.31,-.09,-.33,.30,-48.,-25.,7.,4.,.045,.05],[.61,.28,-.10,.40,58.,36.,-13.,-20.,.02,.14],[.78,.27,-.10,.20,76.,48.,-15.,-12.,.026,.11],finish]
  2: return [guard,[.18,.26,-.26,.08,95.,4.,-15.,-13.,.055,.0],[.34,.23,-.23,.25,65.,3.,-7.,-6.,.045,.04],[.61,-.17,-.25,.42,-57.,2.,18.,20.,.03,.15],[.79,-.17,-.30,.17,-81.,-10.,20.,12.,.04,.11],finish]
  3: return [guard,[.14,.25,-.08,.14,88.,64.,-16.,-15.,.06,0.],[.29,.17,-.04,.29,57.,44.,-5.,-7.,.045,.06],[.62,-.15,-.38,.45,-49.,-27.,22.,22.,.025,.22],[.79,-.17,-.44,.23,-70.,-40.,17.,15.,.045,.17],finish]
  4: return [guard,[.14,-.15,-.43,.16,-85.,-42.,16.,12.,.06,0.],[.29,-.12,-.33,.29,-57.,-26.,8.,7.,.05,.06],[.62,.30,-.09,.44,65.,39.,-21.,-21.,.025,.22],[.79,.29,-.10,.24,80.,52.,-17.,-14.,.04,.17],finish]
  5: return [guard,[.18,.05,-.13,.35,11.,66.,-6.,-5.,.07,.08],[.42,.04,-.14,.37,7.,62.,-4.,-3.,.065,.08],[.76,.06,-.14,.34,13.,60.,-3.,-2.,.055,.06],finish]
  6: return [guard,[.18,.30,-.40,.04,110.,-12.,-20.,-12.,.10,.06],[.42,.29,-.35,.07,95.,-10.,-15.,-9.,.09,.10],[.68,-.08,-.25,.46,-58.,6.,18.,17.,.04,.20],[.82,-.12,-.32,.25,-75.,-12.,15.,9.,.05,.13],finish]
  7: return [guard,[.18,-.14,-.40,.09,-110.,-12.,20.,12.,.10,.06],[.42,-.12,-.34,.08,-95.,-10.,15.,9.,.09,.10],[.68,.28,-.23,.45,58.,9.,-18.,-17.,.04,.20],[.82,.28,-.30,.24,75.,-12.,-15.,-9.,.05,.13],finish]
  8: return [guard,[.13,.22,-.05,.15,68.,55.,-16.,-14.,.07,.0],[.32,.25,-.16,.40,44.,17.,8.,12.,.04,.10],[.60,-.17,-.24,.44,-58.,4.,18.,16.,.03,.13],[.79,-.13,-.37,.24,-72.,-23.,12.,9.,.06,.10],finish]
  9: return [guard,[.40,.23,-.06,.16,68.,55.,-16.,-14.,.07,0.],[1.,.22,-.05,.15,68.,55.,-16.,-14.,.07,0.]]
 return [guard,finish]

static func sample846(keys:Array,t:float)->Array:
 t=clampf(t,0,1)
 for j in range(1,keys.size()):
  var a:Array=keys[j-1]
  var b:Array=keys[j]
  if t>float(b[0]): continue
  var prev:Array=keys[maxi(0,j-2)]
  var next:Array=keys[mini(keys.size()-1,j+1)]
  var span=maxf(.001,float(b[0])-float(a[0]))
  var u=clampf((t-float(a[0]))/span,0,1)
  var u2=u*u
  var u3=u2*u
  var out=[t]
  for k in range(1,10):
   var da=0.0 if j==1 else (float(b[k])-float(prev[k]))*span/maxf(.001,float(b[0])-float(prev[0]))
   var db=0.0 if j==keys.size()-1 else (float(next[k])-float(a[k]))*span/maxf(.001,float(next[0])-float(a[0]))
   out.append((2*u3-3*u2+1)*float(a[k])+(u3-2*u2+u)*da+(-2*u3+3*u2)*float(b[k])+(u3-u2)*db)
  return out
 return keys[-1].duplicate()

static func direction846(a:Array,side:float)->Vector3:
 var az=deg_to_rad(float(a[4]))
 var e=deg_to_rad(float(a[5]))
 return Vector3(side*sin(az)*cos(e),sin(e),cos(az)*cos(e))

static func grip846(a:Array,side:float)->Vector3:
 return Vector3(side*float(a[1]),float(a[2]),float(a[3]))

static func tip846(a:Array,side:float,length:float)->Vector3:
 return grip846(a,side)+direction846(a,side)*length

static func rotation846(body:Node3D,sk:Skeleton3D,idx:int,degrees:Vector3):
 var q=sk.get_bone_rest(idx).basis.orthonormalized().get_rotation_quaternion()
 var rest=sk.get_bone_global_rest(idx).basis.orthonormalized()
 var conv=P.world_basis839(body,sk)
 var a=rest.inverse()*conv.inverse()*Basis.from_euler(degrees*PI/180.0)*conv*rest
 sk.set_bone_pose_rotation(idx,q*a.get_rotation_quaternion())

static func foot846(body:Node3D,sk:Skeleton3D,mp:Dictionary,ids:Array,target:Vector3,pitch:float,yaw:float):
 var a:int=mp[ids[0]]
 var b:int=mp[ids[1]]
 var c:int=mp[ids[2]]
 var hip=P.body_point839(body,sk,a)
 P.limb839(body,sk,a,b,c,target,hip+Vector3(0,-.4,.70),1.0)
 var conv=P.world_basis839(body,sk)
 var rest=sk.get_bone_global_rest(c).basis.orthonormalized()
 var rot=conv.inverse()*Basis.from_euler(Vector3(pitch,yaw,0))*conv
 P.set_global_basis839(sk,c,rot*rest)
 if mp.has(ids[3]):
  rotation846(body,sk,int(mp[ids[3]]),Vector3(-rad_to_deg(pitch)*.60,0,0))

static func action846(kind:int,variant:int,reverse:bool)->int:
 match kind:
  0: return 4 if reverse else 3
  1: return 5
  2: return 7 if reverse else 6
  3: return 8
  4: return 9
  5: return posmod(variant,3)
 return -1

static func drive(m:Dictionary,weapon:Node3D,dt:float)->bool:
 var sk:Skeleton3D=m.mesh_skeleton837
 var body:Node3D=m.body
 var holder:Node3D=m.mesh837
 var base:Transform3D=m.mesh_base837
 var state:Dictionary=m.get("authored846",{})
 if state.is_empty(): state=initialize(m)
 if state.is_empty(): return false
 var mp:Dictionary=state.map
 var info:Dictionary=m.get("motion839",{})
 var kind=int(info.get("kind",-1))
 var game_p=clampf(float(info.get("p",0.0)),0,1)
 var action=action846(kind,int(info.get("variant",0)),bool(info.get("reverse",false)))
 var moving=clampf(float(info.get("move",0.0)),0,1)
 var dead=bool(info.get("dead",false))
 dt=clampf(dt,.001,.05)
 var old_kind=int(state.kind)
 if kind>=0 and not dead:
  state.action=action
  # The actual attack portion occupies 78%; retain visual-only recovery.
  state.phase=game_p if action==5 or action==9 else game_p*.78
  state.recovery=0.0
 elif old_kind>=0 and not dead:
  state.recovery=.20
  state.exit_phase=float(state.phase)
 elif float(state.get("recovery",0.0))>0.0:
  state.recovery=maxf(0.0,float(state.recovery)-dt)
  state.phase=lerpf(float(state.get("exit_phase",.78)),1.0,1.0-float(state.recovery)/.20)
 else:
  state.phase=1.0
  state.action=-1
 state.kind=kind
 state.game_p=game_p
 var p=float(state.phase)
 var active=int(state.action)>=0 and not dead
 var side:float=state.side
 var clock=float(state.clock)+dt
 state.clock=clock
 state.move=lerpf(float(state.move),moving,1.0-exp(-dt*14.0))
 var walk=float(state.move)
 var gait=float(state.get("gait",0.0))+dt*TAU*2.5
 state.gait=gait
 var keys=keys846(int(state.action))
 var a=sample846(keys,p) if active else keys846(-1)[0].duplicate()
 var recovery=kind<0 and active
 if not active:
  a[1]=lerpf(.21,.29,walk)
  a[2]=lerpf(-.32,-.35,walk)
  a[3]=lerpf(.25,.06,walk)
  a[4]=lerpf(36.,125.,walk)
  a[5]=lerpf(-22.,-14.,walk)
  a[8]=.018+.022*walk*(.5+.5*cos(2*gait))
  a[6]=4.0*sin(gait)*walk
  a[7]=-5.0*sin(gait)*walk
 var prev:Array=state.get("key",a)
 var smooth=1.0-exp(-dt*(40.0 if active else 18.0))
 for i in range(1,10): a[i]=lerpf(float(prev[i]),float(a[i]),smooth)
 state.key=a.duplicate()
 var fall=move_toward(float(state.fall),1.0 if dead else 0.0,dt*1.7)
 state.fall=fall
 var spin=TAU*smoothstep(.15,.78,p) if active and int(state.action)==8 else 0.0
 var turn=lerp_angle(float(state.turn),spin,1.0-exp(-dt*30.0))
 state.turn=turn
 var rotate=Basis(Vector3.UP,turn)*Basis(Vector3.RIGHT,-fall*1.38)
 var drop=float(a[8])
 var shift=Vector3(side*.035*sin(gait)*walk,-drop-fall*.80,.025*sin(gait)*walk-fall*.15)
 holder.transform=Transform3D(rotate*base.basis,rotate*base.origin+shift)
 # Solve from bind pose, then blend *local* joints for continuous transitions.
 var previous={}
 for i in mp.values(): previous[i]=sk.get_bone_pose_rotation(int(i))
 for i in mp.values(): sk.set_bone_pose_rotation(int(i),sk.get_bone_rest(int(i)).basis.orthonormalized().get_rotation_quaternion())
 sk.force_update_all_bone_transforms()
 var waist=float(a[6])*side
 var chest=float(a[7])*side
 rotation846(body,sk,int(mp[1]),Vector3(5.0*walk,waist,2.0*sin(gait)*walk))
 rotation846(body,sk,int(mp[2]),Vector3(4.0*walk,chest*.32,-1.5*sin(gait)*walk))
 if mp.has(29): rotation846(body,sk,int(mp[29]),Vector3(2.0*walk,chest*.34,0))
 rotation846(body,sk,int(mp[3]),Vector3(3.0*walk,chest*.34,0))
 if mp.has(4): rotation846(body,sk,int(mp[4]),Vector3(-5.0*walk,-chest*.40,0))
 rotation846(body,sk,int(mp[5]),Vector3(-3.0*walk,-waist*.45-chest*.35,0))
 for id in [25,26]:
  if mp.has(id): rotation846(body,sk,int(mp[id]),Vector3(0,0,(-1.0 if id==25 else 1.0)*4.0))
 sk.force_update_all_bone_transforms()
 var rest:Dictionary=state.rest
 if not dead:
  for j in range(2):
   var ids=[12,13,14,27] if j==0 else [15,16,17,28]
   var foot:Vector3=rest[ids[2]]
   var s= -side if j==0 else side
   var cyc=fposmod(gait/TAU+.5*j,1.0)
   var stride=.34*walk
   var stance=cyc<.60
   var forward=lerpf(stride,-stride,cyc/.60) if stance else lerpf(-stride,stride,smoothstep(0.0,1.0,(cyc-.60)/.40))
   var lift=0.0 if stance else sin(PI*(cyc-.60)/.40)*.17*walk
   # Compact staggered guard; each foot remains grounded through attacks.
   foot.x=lerpf(foot.x,s*.13,.65)
   foot.z+=s*.08+forward
   foot.y+=lift
   if active and not recovery:
    foot.z+=float(a[9])*(.70 if j==0 else -.25)
   var pitch=lerpf(-.10,.24,cyc/.60)*walk if stance else lerpf(.24,-.10,(cyc-.60)/.40)*walk
   # Maintain the foot in world space during the support phase.
   var anchors:Dictionary=state.foot_anchors
   if walk>.18 and stance and not active:
    if not anchors.has(j) or body.to_global(foot).distance_to(anchors[j])>.35:
     anchors[j]=body.to_global(foot)
    foot=body.to_local(anchors[j])
   else: anchors.erase(j)
   foot846(body,sk,mp,ids,foot,pitch,s*.10)
 # Sword arm: solve the actual wrist first, then attach rigidly to the palm.
 var right:Dictionary=state.hand_right
 var left:Dictionary=state.hand_left
 var scale_weapon=clampf(float(right.length)/.085,.57,.73)
 m.weapon_scale841=scale_weapon
 var shoulder=(P.body_point839(body,sk,int(mp[6]))+P.body_point839(body,sk,int(mp[9])))*.5
 var direction=(rotate*direction846(a,side)).normalized()
 var palm=shoulder+rotate*grip846(a,side)
 var tangent=rotate*Vector3(-side,-.2,0)
 if active:
  var aa=sample846(keys,maxf(0.0,p-.008))
  var bb=sample846(keys,minf(1.0,p+.008))
  tangent=rotate*(tip846(bb,side,1.16*scale_weapon)-tip846(aa,side,1.16*scale_weapon))
 var lateral=tangent-direction*tangent.dot(direction)
 # In guard, use a comfortable forearm-aligned wrist. During the
 # actual cut, orient the edge along the cutting region's velocity.
 var rshoulder=P.body_point839(body,sk,int(mp[9]))
 var natural=P.normalized839(palm-rshoulder,Vector3.DOWN)
 natural=P.normalized839(natural-direction*natural.dot(direction),Vector3.DOWN)
 var natural_edge=direction.cross(natural).normalized()
 var edge=natural_edge
 if active and p>.20 and p<.74 and int(state.action) in [0,1,2,3,4,6,7,8] and lateral.length_squared()>.00001:
  edge=P.normalized839(-lateral,natural_edge)
 var prior:Basis=state.get("blade",P.sword_basis839(direction,tangent))
 var prior_x=prior.x-direction*prior.x.dot(direction)
 if prior_x.length_squared()>.00001:
  prior_x=prior_x.normalized()
  var roll=prior_x.signed_angle_to(edge,direction)
  edge=prior_x.rotated(direction,clampf(roll,-dt*15.0,dt*15.0))
 var blade=Basis(edge,direction.cross(edge).normalized(),direction).orthonormalized()
 state.blade=blade
 var rs=P.body_point839(body,sk,int(mp[9]))
 var ls=P.body_point839(body,sk,int(mp[6]))
 var long=-blade.y
 var wrist=palm-long*float(right.length)
 P.limb839(body,sk,int(mp[9]),int(mp[10]),int(mp[11]),wrist,rs+rotate*Vector3(side*.30,-.38,-.08),1.0)
 var palm_axes=Basis(blade.z,-blade.y,blade.x).orthonormalized()
 var desired_hand=P.world_basis839(body,sk).inverse()*palm_axes*right.frame.inverse()
 P.set_global_basis839(sk,int(mp[11]),desired_hand)
 var free=ls+rotate*Vector3(-side*.12,-.43,.10)
 free+=rotate*Vector3(-side*.04*sin(gait)*walk,.05*sin(gait)*walk,.14*sin(gait)*walk)
 var support=0.0
 if kind==1 or kind==4 or kind==3: support=.75
 elif active: support=.18*sin(PI*p)
 var actual=P.body_point839(body,sk,int(mp[11]))
 var hand=sk.get_bone_global_pose(int(mp[11]))
 var frame=P.world_basis839(body,sk)*hand.basis.orthonormalized()*right.frame
 var real_palm=actual+frame.y.normalized()*float(right.length)
 var support_palm=real_palm-direction*(.16*scale_weapon)
 var left_wrist=free.lerp(support_palm-Vector3.DOWN*float(left.length),support)
 P.limb839(body,sk,int(mp[6]),int(mp[7]),int(mp[8]),left_wrist,ls+rotate*Vector3(-side*.29,-.40,-.06),1.0)
 if support>.05: P.aim_hand839(body,sk,int(mp[8]),int(mp[7]),left,blade,support,-1.0)
 # Filter every controlled local joint, including the death transition.
 for id in mp:
  var i:int=mp[id]
  var q=sk.get_bone_pose_rotation(i).normalized()
  var old:Quaternion=previous[i]
  var angle=2.0*acos(clampf(absf(old.dot(q)),0,1))
  var limit=deg_to_rad(520.0 if id in [1,2,3,4,5,29] else 1250.0)
  var w=minf(1.0-exp(-dt*42.0),limit*dt/maxf(.00001,angle))
  sk.set_bone_pose_rotation(i,old.slerp(q,w).normalized())
 sk.force_update_all_bone_transforms()
 hand=sk.get_bone_global_pose(int(mp[11]))
 frame=P.world_basis839(body,sk)*hand.basis.orthonormalized()*right.frame
 # Same palm axes used by aim_hand839: width is blade axis, normal is edge.
 var z=frame.x.normalized()
 var x=frame.z.normalized()
 var actual_blade=Basis(x,z.cross(x).normalized(),z).orthonormalized()
 real_palm=P.body_point839(body,sk,int(mp[11]))+frame.y.normalized()*float(right.length)
 weapon.transform=Transform3D(actual_blade.scaled(Vector3.ONE*scale_weapon),real_palm+actual_blade.z*(.09*scale_weapon))
 var grip=lerpf(float(state.get("grip",.80)),.91 if active else .79,1.0-exp(-dt*10.0))
 var off=lerpf(float(state.get("off",.26)),.70 if support>.5 else .26,1.0-exp(-dt*10.0))
 state.grip=grip
 state.off=off
 P.grip839(sk,right,grip)
 P.grip839(sk,left,off)
 sk.force_update_all_bone_transforms()
 var labels=["akane_cut_down","akane_cut_up","akane_cut_cross","akane_q","akane_q_reverse","akane_guard","akane_dash","akane_dash_reverse","akane_whirl","akane_focus"]
 state.name="akane_fall" if dead else (labels[int(state.action)] if active else ("akane_run" if walk>.08 else "akane_guard_idle"))
 if recovery: state.name="recovery:"+str(state.name)
 m.authored846=state
 # Used by diagnostics only; no external animation bank.
 return true
