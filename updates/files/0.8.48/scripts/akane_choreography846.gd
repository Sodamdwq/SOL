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
 var guard=[0.,.28,-.38,.19,44.,-24.,-7.,4.,.085,0.]
 var finish=[1.,.28,-.38,.19,44.,-24.,-7.,4.,.085,0.]
 match action:
  0: return [guard,[.12,.27,-.22,.07,71.,31.,-10.,-13.,.075,-.015],[.26,.25,-.075,.18,76.,52.,-16.,-23.,.10,.03],[.40,.19,-.11,.34,46.,28.,-1.,-4.,.065,.09],[.57,-.12,-.32,.42,-38.,-16.,17.,24.,.04,.18],[.73,-.19,-.41,.26,-65.,-36.,20.,18.,.055,.17],[.88,-.02,-.42,.19,-18.,-31.,5.,9.,.08,.08],finish]
  1: return [guard,[.14,-.15,-.41,.17,-66.,-40.,13.,16.,.10,.01],[.29,-.18,-.34,.24,-57.,-29.,18.,23.,.12,.045],[.43,-.05,-.24,.39,-25.,-10.,5.,6.,.075,.10],[.60,.26,-.09,.39,53.,40.,-15.,-24.,.035,.16],[.75,.30,-.13,.25,70.,48.,-18.,-17.,.05,.13],[.88,.29,-.28,.16,54.,9.,-10.,-2.,.07,.055],finish]
  2: return [guard,[.14,.31,-.27,.06,88.,-4.,-17.,-20.,.095,.0],[.30,.28,-.22,.20,69.,8.,-19.,-25.,.12,.045],[.44,.13,-.20,.40,30.,12.,-2.,2.,.07,.12],[.61,-.19,-.25,.43,-52.,4.,20.,27.,.045,.19],[.76,-.23,-.31,.22,-77.,-12.,24.,18.,.065,.15],[.90,-.04,-.39,.18,-20.,-20.,4.,6.,.08,.055],finish]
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
  state.phase=game_p if action==5 or action==9 else lerpf(.03,.82,game_p)
  state.recovery=0.0
 elif old_kind>=0 and not dead:
  state.recovery=.24
  state.exit_phase=float(state.phase)
 elif float(state.get("recovery",0.0))>0.0:
  state.recovery=maxf(0.0,float(state.recovery)-dt)
  state.phase=lerpf(float(state.get("exit_phase",.78)),1.0,1.0-float(state.recovery)/.24)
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
 var world_pos=body.global_position
 var old_pos:Vector3=state.get("last_root847",world_pos)
 var measured=(world_pos-old_pos)/dt
 state.last_root847=world_pos
 var speed=Vector2(measured.x,measured.z).length()
 if speed>24.0: speed=0.0
 var pace=clampf(speed/5.8,0.0,1.25)
 # Use actual translation when available, but keep the menu preview stable.
 var gait=float(state.get("gait",0.0))+dt*TAU*lerpf(1.45,2.65,clampf(pace,0.0,1.0))*walk
 state.gait=gait
 var keys=keys846(int(state.action))
 var a=sample846(keys,p) if active else keys846(-1)[0].duplicate()
 var recovery=kind<0 and active
 if not active:
  a[1]=lerpf(.28,.37,walk)
  a[2]=lerpf(-.38,-.37,walk)+.018*sin(clock*2.7)*(1.0-walk)
  a[3]=lerpf(.19,-.02,walk)
  a[4]=lerpf(44.,151.,walk)
  a[5]=lerpf(-24.,-16.,walk)
  a[8]=lerpf(.085+.007*sin(clock*2.7),.13+.034*cos(2*gait),walk)
  a[6]=lerpf(-7.,9.0*sin(gait),walk)
  a[7]=lerpf(4.,-12.0*sin(gait),walk)
 var prev:Array=state.get("key",a)
 # Blend the authored path through the previous attack pose, not the bind pose.
 var smooth=1.0-exp(-dt*(35.0 if active else 12.0))
 for i in range(1,10): a[i]=lerpf(float(prev[i]),float(a[i]),smooth)
 state.key=a.duplicate()
 var fall=move_toward(float(state.fall),1.0 if dead else 0.0,dt*1.7)
 state.fall=fall
 var spin=TAU*smoothstep(.12,.82,p) if active and int(state.action)==8 else 0.0
 var turn=lerp_angle(float(state.turn),spin,1.0-exp(-dt*36.0))
 state.turn=turn
 var rotate=Basis(Vector3.UP,turn)*Basis(Vector3.RIGHT,-fall*1.43)
 var weight=sin(PI*clampf(p,0.0,1.0)) if active else 0.0
 var thrust=float(a[9])*.50 if active else 0.0
 var drop=float(a[8])+weight*.045
 var rest:Dictionary=state.rest
 var pivot:Vector3=rest[1]
 var shift=Vector3(side*.045*sin(gait)*walk+side*float(a[6])*.003*weight,.0-drop-fall*.97,.11*walk+thrust-fall*.18)
 # Rotate around the anatomical pelvis, rather than around the imported
 # mesh origin. Avoid the body orbiting its own feet during R.
 holder.transform=Transform3D(rotate*base.basis,pivot+rotate*(base.origin-pivot)+shift)
 # Solve from bind pose, then blend *local* joints for continuous transitions.
 var previous={}
 for i in mp.values(): previous[i]=sk.get_bone_pose_rotation(int(i))
 for i in mp.values(): sk.set_bone_pose_rotation(int(i),sk.get_bone_rest(int(i)).basis.orthonormalized().get_rotation_quaternion())
 sk.force_update_all_bone_transforms()
 var waist=float(a[6])*side*1.25
 var chest=float(a[7])*side*1.18
 var lean=17.0*walk+weight*(14.0 if int(state.action) in [6,7] else 10.0)
 var tilt=side*float(a[6])*.38*weight
 rotation846(body,sk,int(mp[1]),Vector3(lean*.42,waist,3.0*sin(gait)*walk+tilt))
 rotation846(body,sk,int(mp[2]),Vector3(lean*.25,chest*.32,-2.0*sin(gait)*walk-tilt*.35))
 if mp.has(29): rotation846(body,sk,int(mp[29]),Vector3(lean*.20,chest*.34,-tilt*.25))
 rotation846(body,sk,int(mp[3]),Vector3(lean*.13,chest*.34,-tilt*.40))
 if mp.has(4): rotation846(body,sk,int(mp[4]),Vector3(-lean*.45,-chest*.45,tilt*.30))
 rotation846(body,sk,int(mp[5]),Vector3(-lean*.35,-waist*.65-chest*.45,0))
 for id in [25,26]:
  if mp.has(id): rotation846(body,sk,int(mp[id]),Vector3(0,0,(-1.0 if id==25 else 1.0)*4.0))
 sk.force_update_all_bone_transforms()
 # Long, light running steps with phase-continuous support and swing.
 # Real speed sets stride. Ground contacts are locked for their stance,
 # never reset merely because the character moved a few centimeters.
 for j in range(2):
  var ids=[12,13,14,27] if j==0 else [15,16,17,28]
  var foot:Vector3=rest[ids[2]]
  var s= -side if j==0 else side
  var cyc=fposmod(gait/TAU+.5*j,1.0)
  var contact=.46
  var stride=lerpf(.39,.54,clampf(pace,0.0,1.0))*walk
  var stance=cyc<contact
  var swing_p=clampf((cyc-contact)/(1.0-contact),0.0,1.0)
  var forward=lerpf(stride,-stride,cyc/contact) if stance else lerpf(-stride,stride,smoothstep(0.0,1.0,swing_p))
  var lift=0.0 if stance else sin(PI*swing_p)*.29*walk
  foot.x=lerpf(foot.x,s*.125,.65)
  foot.z+=s*.17*(1.0-walk)+forward
  foot.y+=lift
  var pitch=lerpf(-.16,.37,cyc/contact)*walk if stance else lerpf(.37,-.20,swing_p)*walk
  # Place the lead foot before the cut; the supporting foot stays grounded.
  var fight=active and int(state.action)!=9
  var combat_blend=1.0-smoothstep(.08,.78,walk) if recovery else 1.0
  var planted=false
  if fight:
   var advance=float(a[9])*1.55
   var lead=0 if int(state.action) in [0,2,3,6,8] else 1
   var step_w=smoothstep(.06,.32,p)*(1.0-smoothstep(.76,1.0,p))*combat_blend
   var combat_z=rest[ids[2]].z+(.15+advance if j==lead else -.15-advance*.15)
   foot.z=lerpf(foot.z,combat_z,step_w)
   foot.x+=s*.045*step_w
   if j==lead:
    foot.y+=sin(PI*clampf((p-.06)/.26,0.0,1.0))*.12*combat_blend
    foot.y+=sin(PI*clampf((p-.76)/.24,0.0,1.0))*.09*combat_blend
   elif p>.36: pitch+=.13*sin(PI*clampf((p-.36)/.40,0.0,1.0))*combat_blend
   planted=int(state.action) in [0,1,2,3,4] and walk<.18 and (p<.76 if j!=lead else p>=.32 and p<.76)
  var anchors:Dictionary=state.foot_anchors
  var last_stance:Dictionary=state.get("last_stance847",{})
  var can_lock=((walk>.22 and stance and (not fight or (recovery and combat_blend<.35))) or planted) and speed<10.0 and not dead
  if can_lock:
   if not bool(last_stance.get(j,false)) or not anchors.has(j):
    anchors[j]=body.to_global(foot)
   var anchored=body.to_local(anchors[j])
   if anchored.distance_to(foot)<(.34 if planted else .48): foot=anchored
   else: anchors[j]=body.to_global(foot)
  else: anchors.erase(j)
  last_stance[j]=can_lock
  state.last_stance847=last_stance
  if dead:
   rotation846(body,sk,int(mp[ids[0]]),Vector3(-22.0*fall,0,s*9.0*fall))
   rotation846(body,sk,int(mp[ids[1]]),Vector3(45.0*fall,0,0))
  else:
   var foot_targets:Dictionary=state.get("foot_targets847",{})
   var previous_foot:Vector3=foot_targets.get(j,foot)
   if not can_lock: foot=previous_foot.lerp(foot,1.0-exp(-dt*(44.0 if fight else 30.0)))
   foot_targets[j]=foot
   state.foot_targets847=foot_targets
   foot846(body,sk,mp,ids,foot,pitch,s*.13)
 # Sword arm: solve the actual wrist first, then attach rigidly to the palm.
 var right:Dictionary=state.hand_right
 var left:Dictionary=state.hand_left
 var scale_weapon=clampf(float(right.length)/.085,.57,.73)
 m.weapon_scale841=scale_weapon
 var shoulder=(P.body_point839(body,sk,int(mp[6]))+P.body_point839(body,sk,int(mp[9])))*.5
 var direction=(rotate*direction846(a,side)).normalized()
 var palm=shoulder+rotate*grip846(a,side)
 if active: palm+=rotate*Vector3(0,-.025*weight,.09*weight)
 var tangent=rotate*Vector3(-side,-.2,0)
 if active:
  var aa=sample846(keys,maxf(0.0,p-.008))
  var bb=sample846(keys,minf(1.0,p+.008))
  tangent=rotate*(tip846(bb,side,1.25*scale_weapon)-tip846(aa,side,1.25*scale_weapon))
 var lateral=tangent-direction*tangent.dot(direction)
 # In guard, use a comfortable forearm-aligned wrist. During the
 # actual cut, orient the edge along the cutting region's velocity.
 var rshoulder=P.body_point839(body,sk,int(mp[9]))
 var natural=P.normalized839(palm-rshoulder,Vector3.DOWN)
 natural=P.normalized839(natural-direction*natural.dot(direction),Vector3.DOWN)
 var natural_edge=direction.cross(natural).normalized()
 var edge=natural_edge
 var is_cut=active and int(state.action) in [0,1,2,3,4,6,7,8]
 # Pre-align to the upcoming strike during windup instead of correcting
 # the edge only after the sword has already begun to travel.
 if is_cut and p<.76:
  var predict=clampf(maxf(.34,p+.07),.34,.69)
  var pa=sample846(keys,predict-.012)
  var pb=sample846(keys,predict+.012)
  var future=rotate*(tip846(pb,side,1.25*scale_weapon)-tip846(pa,side,1.25*scale_weapon))
  var future_lateral=future-direction*future.dot(direction)
  if future_lateral.length_squared()>.000001:
   edge=P.normalized839(-future_lateral,natural_edge)
 var prior:Basis=state.get("blade",P.sword_basis839(direction,tangent))
 var prior_x=prior.x-direction*prior.x.dot(direction)
 if prior_x.length_squared()>.00001:
  prior_x=prior_x.normalized()
  var roll=prior_x.signed_angle_to(edge,direction)
  var max_roll=18.0 if is_cut and p<.74 else 11.0
  edge=prior_x.rotated(direction,clampf(roll,-dt*max_roll,dt*max_roll))
 var blade=Basis(edge,direction.cross(edge).normalized(),direction).orthonormalized()
 state.blade=blade
 var rs=P.body_point839(body,sk,int(mp[9]))
 var ls=P.body_point839(body,sk,int(mp[6]))
 var long=-blade.y
 var wrist=palm-long*float(right.length)
 P.limb839(body,sk,int(mp[9]),int(mp[10]),int(mp[11]),wrist,rs+rotate*Vector3(side*.30,-.38,-.08+.12*weight),1.0)
 var palm_axes=Basis(blade.z,-blade.y,blade.x).orthonormalized()
 var desired_hand=P.world_basis839(body,sk).inverse()*palm_axes*right.frame.inverse()
 P.set_global_basis839(sk,int(mp[11]),desired_hand)
 var free=ls+rotate*Vector3(-side*.15,-.40,.07)
 free+=rotate*Vector3(-side*.04*sin(gait)*walk,.12*walk+.08*sin(gait)*walk,.24*sin(gait)*walk)
 if active:
  # Off-hand counterbalances the cutting arm rather than mirroring its sweep.
  var counter=sin(PI*clampf(p,0.0,1.0))
  free+=rotate*Vector3(-side*(.08+.06*counter)*weight,.09*counter,-.17*weight+float(a[7])*.003)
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
 # Free hand follows its forearm instead of reverting to bind-pose T-hand.
 var lw=P.body_point839(body,sk,int(mp[8]))
 var le=P.body_point839(body,sk,int(mp[7]))
 var ll=P.normalized839(lw-le,Vector3.DOWN)
 var lx=P.normalized839(rotate*Vector3(-side,0,0)-ll*ll.dot(rotate*Vector3(-side,0,0)),Vector3.RIGHT)
 var lframe=Basis(lx,ll,lx.cross(ll).normalized()).orthonormalized()
 P.set_global_basis839(sk,int(mp[8]),P.world_basis839(body,sk).inverse()*lframe*left.frame.inverse())
 if support>.05: P.aim_hand839(body,sk,int(mp[8]),int(mp[7]),left,blade,support,-1.0)
 # Filter every controlled local joint, including the death transition.
 for id in mp:
  var i:int=mp[id]
  var q=sk.get_bone_pose_rotation(i).normalized()
  var old:Quaternion=previous[i]
  var angle=2.0*acos(clampf(absf(old.dot(q)),0,1))
  var max_rate=750.0
  if id in [1,2,3,29]: max_rate=450.0
  elif id in [4,5]: max_rate=300.0
  elif id in [8,11]: max_rate=1050.0
  elif id in [12,13,14,15,16,17,27,28]: max_rate=850.0
  var limit=deg_to_rad(max_rate)
  var w=minf(1.0-exp(-dt*48.0),limit*dt/maxf(.00001,angle))
  sk.set_bone_pose_rotation(i,old.slerp(q,w).normalized())
 sk.force_update_all_bone_transforms()
 hand=sk.get_bone_global_pose(int(mp[11]))
 frame=P.world_basis839(body,sk)*hand.basis.orthonormalized()*right.frame
 # Same palm axes used by aim_hand839: width is blade axis, normal is edge.
 var z=frame.x.normalized()
 var x=frame.z.normalized()
 var actual_blade=Basis(x,z.cross(x).normalized(),z).orthonormalized()
 real_palm=P.body_point839(body,sk,int(mp[11]))+frame.y.normalized()*float(right.length)
 # Correct the cutting edge from the *rendered* wrist and blade velocity,
 # not from the original requested pose before IK and smoothing.
 var tip_world=body.to_global(real_palm+z*(1.25*scale_weapon))
 var last_tip:Vector3=state.get("tip847",tip_world)
 var vel=(body.to_local(tip_world)-body.to_local(last_tip))/dt
 var slide=vel-z*vel.dot(z)
 var cutting=is_cut and p>.15 and p<.79
 if cutting and slide.length()>.35 and slide.length()<45.0:
  var edge_goal=-slide.normalized()
  var roll=x.signed_angle_to(edge_goal,z)
  var correction=clampf(roll,-dt*13.0,dt*13.0)
  var conv=P.world_basis839(body,sk)
  P.set_global_basis839(sk,int(mp[11]),Basis(Quaternion(conv.inverse()*z,correction))*hand.basis.orthonormalized())
  # Enforce the final local wrist budget after the second IK correction.
  var wrist_id:int=mp[11]
  var wrist_old:Quaternion=previous[wrist_id]
  var wrist_new:Quaternion=sk.get_bone_pose_rotation(wrist_id).normalized()
  var wrist_angle=2.0*acos(clampf(absf(wrist_old.dot(wrist_new)),0.0,1.0))
  sk.set_bone_pose_rotation(wrist_id,wrist_old.slerp(wrist_new,minf(1.0,deg_to_rad(1100.0)*dt/maxf(.00001,wrist_angle))).normalized())
  sk.force_update_all_bone_transforms()
  hand=sk.get_bone_global_pose(int(mp[11]))
  frame=conv*hand.basis.orthonormalized()*right.frame
  z=frame.x.normalized()
  x=frame.z.normalized()
  actual_blade=Basis(x,z.cross(x).normalized(),z).orthonormalized()
  real_palm=P.body_point839(body,sk,int(mp[11]))+frame.y.normalized()*float(right.length)
 state.tip847=body.to_global(real_palm+z*(1.25*scale_weapon))
 state.blade=actual_blade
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
