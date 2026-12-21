extends RefCounted
# Wind-up and release: torso twist, pitch, staff lift, free arm, staff pitch, roll, vertical impulse.
const POSES=[
 [[-.46,-.18,.7,.36,-.44,.5,-.05],[.54,.34,1.38,.86,1.27,.3,.015]],
 [[.62,.06,.35,1.04,.2,.95,-.09],[-.68,.12,1.24,1.38,.57,-.8,.055]],
 [[-.22,-.31,1.6,.66,-.35,.32,.04],[.32,.51,.65,1.12,1.92,.14,-.16]],
 [[.23,.22,.25,.29,.2,.1,-.14],[0.,-.27,2.29,2.13,-.28,.48,.26]],
 [[-.61,.35,.25,.55,1.22,.98,-.14],[.38,-.31,2.37,1.88,.14,.18,.22]],
 [[.88,-.2,1.7,.63,-.83,1.,.03],[-.8,.43,1.45,1.52,1.25,-.42,.1]],
 [[-.47,-.42,2.14,1.7,-.32,.3,.15],[.64,.63,.3,.42,2.7,.19,-.19]],
 [[-.22,-.09,.57,.42,-.21,.47,-.04],[.27,.2,.92,.62,.84,.22,.02]]]
static func pose(m,u,t,dt):
 var r=m.rig921
 var run=lerpf(m.get("run961",0.),float(u.moving),minf(1.,dt*10))
 m.run961=run
 var phase=m.get("walk961",0.)+dt*(8.5+run*2.)
 m.walk961=phase
 var swing=sin(phase)*run
 var breath=sin(t*2.65+u.id)
 var k=u.get("gesture961",7)
 var p=clampf((t-u.get("gesture_start961",-10.))/u.get("gesture_len961",.5),0.,1.)
 if p>=1. and u.attack_anim>0.:
  k=7
  p=clampf(1.-u.attack_anim/.32,0.,1.)
 var mix=smoothstep(.18,.415,p)
 var wt=smoothstep(0.,.1,p)*(1.-smoothstep(.46,1.,p))
 var a=[]
 for i in 7: a.append(lerpf(POSES[k][0][i],POSES[k][1][i],mix)*wt)
 var fly=1. if u.get("burst961",0.)>t else 0.
 var lift=lerpf(m.get("lift961",0.),fly,1.-exp(-dt*7.))
 m.lift961=lift
 m.body.position.y=.013*breath+.05*absf(swing)+a[6]+lift*.15
 m.body.rotation.x=0.
 m.body.rotation.z=0.
 r.Hip.rotation=Vector3(.07*run,-swing*.22+a[0]*.32,swing*.07)
 r.Chest.rotation=Vector3(.07*run+a[1]+.018*breath,.12+swing*.42+a[0],-.09*a[0])
 r.Head.rotation=Vector3(.09-.65*a[1],-.12-.19*swing-a[0]*.91,.08*a[0])
 r.Hair.rotation=Vector3(-.06-.23*run-.045*sin(phase-.5)*run-.1*lift,-.19*a[0],.07*sin(t*2.)+.14*swing)
 r.Mantle.rotation=Vector3(-.02-.2*run-.15*lift-.04*breath,-.14*swing-.12*a[0],.04*swing)
 for s in [-1,1]:
  var l="R" if s<0 else "L"
  var stride=s*swing
  var knee=maxf(0.,-s*cos(phase))*run
  r["Leg"+l].rotation=Vector3(-.09-.38*stride-.24*knee-.22*wt-.25*lift*s,.07*s,.085*s)
  r["Knee"+l].rotation.x=.18+.86*knee+.44*wt+.32*lift
  r["Foot"+l].rotation.x=-.07+.34*stride-.22*knee-.21*wt
  var reach=a[2] if s<0 else a[3]
  var spread=(.43 if s<0 else .31)+.12*lift+.09*run+.18*wt
  r["Arm"+l].rotation=Vector3(-.04+.26*stride-reach*.76,.15*s,s*spread)
  r["Fore"+l].rotation=Vector3(-.32-.22*reach-.12*breath-.27*wt,0.,-s*.11)
  r["Hand"+l].rotation.z=.08*s+.28*s*wt
 if r.Chest.is_inside_tree():
  var base=r.Hip.get_parent().global_transform.basis.orthonormalized()
  r.ToolR.basis=r.HandR.global_transform.basis.orthonormalized().inverse()*base*Basis.from_euler(Vector3(.12+a[4],a[0]*.33,.18+a[5]))
 r.Drone.rotation.y=t*2.6
 r.Drone.scale=Vector3.ONE*(1.+.08*breath+.25*lift)
