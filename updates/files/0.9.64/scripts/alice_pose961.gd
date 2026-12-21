extends RefCounted
# Waist twist, bow, staff arm, guiding arm, staff pitch, roll, elevation.
# Q thrust, W sweep, E tracing the floor, R levitation, pillar, tide, fracture, basic.
const POSES=[
 [[-.54,-.13,.72,.55,-.27,.48,-.035],[.58,.29,1.61,1.02,1.35,-.51,.027]],
 [[.68,-.08,.65,1.28,.18,.79,-.045],[-.79,.15,1.39,1.63,1.13,.04,.065]],
 [[-.32,-.21,1.72,.95,-.22,.28,.06],[.39,.41,.84,1.41,1.91,-.34,-.076]],
 [[.36,.18,.54,.53,.31,.39,-.067],[-.16,-.23,2.18,2.08,-.11,.09,.16]],
 [[-.72,.25,.48,.85,.86,.28,-.085],[.42,-.27,2.32,1.86,.06,-.33,.19]],
 [[.91,-.19,1.63,.83,-.39,.64,.042],[-.91,.31,1.72,1.68,1.3,-.34,-.048]],
 [[-.62,-.24,2.04,1.79,-.24,.06,.13],[.66,.52,.58,.61,2.29,-.46,-.1]],
 [[-.27,-.08,.67,.62,-.12,.23,-.026],[.36,.15,1.13,.78,.93,-.15,.024]]]
const ARC=[.24,.61,.33,.47,.66,.72,.48,.17]
const DELAY=[-.048,-.022,.0,.039,.016,.046,-.046]
static func pose(m,u,t,dt):
 var r=m.rig921
 var run=lerpf(m.get("run961",0.),float(u.moving),1.-exp(-dt*11.))
 m.run961=run
 var phase=m.get("walk961",0.)+dt*(7.7+run*1.65)
 m.walk961=phase
 var swing=sin(phase)*run
 var breath=sin(t*1.94+u.id)
 var k=u.get("gesture961",7)
 var p=clampf((t-u.get("gesture_start961",-10.))/u.get("gesture_len961",.5),0.,1.)
 if p>=1. and u.attack_anim>0.:
  k=7
  p=clampf(1.-u.attack_anim/.32,0.,1.)
 var wt=smoothstep(0.,.16,p)*(1.-smoothstep(.49,1.,p))
 var arc=ARC[k]*sin(PI*smoothstep(.1,.56,p))
 var follow=sin(PI*smoothstep(.39,.94,p))*ARC[k]
 var a=m.get("flow964",[0.,0.,0.,0.,0.,0.,0.])
 for i in 7:
  var q=clampf(p-DELAY[i],0.,1.)
  var blend=smoothstep(.125,.392,q)
  var gain=smoothstep(0.,.125,q)*(1.-smoothstep(.45,.98,q))
  var target=lerpf(POSES[k][0][i],POSES[k][1][i],blend)*gain
  a[i]=lerpf(a[i],target,1.-exp(-dt*(39. if p<.47 else 22.)))
 m.flow964=a
 var lift=lerpf(m.get("lift961",0.),float(u.get("burst961",0.)>t),1.-exp(-dt*7.))
 m.lift961=lift
 var sway=sin(phase-.45)*run
 var turn=a[0]
 var bend=a[1]
 var trail=lerpf(m.get("trail964",0.),turn,1.-exp(-dt*7.5))
 m.trail964=trail
 var dip=maxf(0.,-a[6])
 var step=wt*(.6 if k==7 else 1.)
 m.body.rotation.x=0.
 m.body.rotation.z=0.
 r.Hip.position.x=.038*sway+.062*turn
 r.Hip.position.z=.044*step+.058*bend
 r.Hip.rotation=Vector3(.055*run+.19*bend,-swing*.21+turn*.39,.046*sway-.061*turn)
 r.Chest.rotation=Vector3(.094*run+.83*bend+.021*breath,.16+swing*.34+.88*turn,-.124*turn-.043*arc)
 r.Head.rotation=Vector3(.085-.7*bend+.016*breath,-.14-.18*sway-.99*turn,.066*turn+.03*breath)
 r.Hair.rotation=Vector3(-.09-.24*run-.05*sin(phase-.9)*run-.14*lift-.16*follow,-.4*trail+.13*turn,.056*sin(t*2.)+.13*sway-.18*trail)
 r.Mantle.rotation=Vector3(-.035-.22*run-.16*lift-.037*breath-.17*follow,-.14*sway-.24*trail,.06*sway+.083*trail)
 for s in [-1,1]:
  var l="R" if s<0 else "L"
  var stride=s*swing
  var knee=maxf(0.,-s*cos(phase))*run
  var flex=.15+.85*knee+2.85*dip+.19*step+.31*lift
  var thigh=-.5*flex-.43*stride+.17*knee-.19*step*s-.19*lift*s
  r["Leg"+l].rotation=Vector3(thigh,.11*s-.27*turn,(.062+.09*step)*s-.034*sway)
  r["Knee"+l].rotation.x=flex
  r["Foot"+l].rotation=Vector3(-thigh-flex+.37*knee-.22*lift,-.055*s,-.065*s)
  var reach=a[2] if s<0 else a[3]
  var spread=(.41 if s<0 else .275)+.17*lift+.076*run+.13*wt
  if s>0:spread+=.56*arc+.19*follow+.17*step
  else:spread+=.28*arc+.095*follow
  var elbow=.31+.075*breath+.22*run+.36*arc+.18*step
  if s>0:elbow+=.12+.22*follow+.22*lift
  r["Arm"+l].rotation=Vector3(-.04+.28*stride-reach*.79,.13*s-.56*turn,s*spread)
  r["Fore"+l].rotation=Vector3(-elbow-.12*reach,-.12*turn,-s*(.12+.18*arc))
  r["Hand"+l].rotation=Vector3(.11*breath+.26*follow-.25*arc,s*(.15+.34*arc+.14*lift),s*(.09+.26*wt+.28*follow))
 # Keep the weight on the lower planted foot. Only rising spells deliberately lift off.
 var base=r.Hip.get_parent().global_transform
 var inv=base.affine_inverse()
 var sole=INF
 for foot in [r.FootL,r.FootR]:
  var tr=inv*foot.global_transform
  sole=minf(sole,minf((tr*Vector3(0.,-.175,-.026)).y,(tr*Vector3(0.,-.175,.125)).y))
 m.body.position.y=clampf(-sole,-.16,.06)+maxf(a[6],0.)+lift*(.19+.025*breath)+.017*run*swing*swing
 var roll=.195+.031*breath+.073*sway+a[5]+.12*arc-.1*follow
 var pitch=.105+.035*breath+.13*run+a[4]-.12*follow
 var staff=Basis.from_euler(Vector3(pitch,.35*turn+.085*trail,roll))
 # The grip is the pivot. Tilt the shaft away if its tip would go through the floor.
 var h=(inv*r.ToolR.global_position).y+m.body.position.y
 var cosine=clampf((h-.024)/1.10,0.,1.)
 if staff.y.y>cosine:
  var axis=Vector3(staff.y.z,0.,-staff.y.x)
  if axis.length_squared()<.00001:axis=Vector3.BACK
  staff=staff.rotated(axis.normalized(),acos(cosine)-acos(clampf(staff.y.y,-1.,1.)))
 r.ToolR.basis=r.HandR.global_transform.basis.orthonormalized().inverse()*base.basis.orthonormalized()*staff
 r.Drone.rotation.y=t*2.25+turn*1.25+arc*2.
 r.Drone.scale=Vector3.ONE*(1.+.063*breath+.2*lift+.19*arc)
