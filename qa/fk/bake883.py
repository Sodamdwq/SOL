# Offline Akane FK clip authoring. Source: calibrated SOL 0.8.67 QA.
# Writes static pose tracks; this file is never executed by the game.
import json,sys,zipfile
import numpy as np
import pandas as pd
from scipy.spatial.transform import Rotation as R, Slerp
from scipy.optimize import least_squares
from scipy.ndimage import gaussian_filter1d

def unit(v):
 return v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-9)
def frame(y,n):
 y=unit(y); z=unit(n-y*np.sum(n*y,axis=-1,keepdims=True)); x=unit(np.cross(y,z));return np.stack([x,y,z],axis=-1)
def quat(mat):
 return R.from_matrix(mat.reshape(-1,3,3)).as_quat().reshape(mat.shape[:-2]+(4,))
def angle2(a,b):
 return (2*np.arccos(np.clip(np.abs(np.sum(a*b,axis=-1)),0,1)))**2
def project(v,z):
 return unit(v-z*np.sum(v*z,axis=-1,keepdims=True))
def transport(x,a,b):
 cross=np.cross(a,b); dot=np.clip(np.dot(a,b),-1,1); n=np.linalg.norm(cross)
 if n<1e-7:return project(x,b) if dot>0 else project(-x,b)
 return R.from_rotvec(cross/n*np.arctan2(n,dot)).apply(x)

def smooth(a,b,x):
 t=np.clip((x-a)/(b-a),0.,1.)
 return t*t*(3.-2.*t)

def arm_clearance(S,E,W,center,lateral,front,width):
 # Chest approximated by an anatomical ellipse in the horizontal plane.
 # Skip the shoulder attachment itself, test upper arm and forearm.
 probes=np.stack([S+(E-S)*.48,S+(E-S)*.78,E,E+(W-E)*.25,E+(W-E)*.55,W],axis=-2)
 delta=probes-center[...,None,:]
 x=np.sum(delta*lateral[...,None,:],axis=-1)/np.maximum(width[...,None]*.43,1e-6)
 z=np.sum(delta*front[...,None,:],axis=-1)/np.maximum(width[...,None]*.31,1e-6)
 y=delta[...,1]
 penetration=np.maximum(0.,1.18-np.sqrt(x*x+z*z))
 penetration*=((y<.13)&(y>-.48))
 return np.sum(penetration**2,axis=-1)

def bake(path):
 z=zipfile.ZipFile(path); b=pd.read_csv(z.open('bones.csv'));m=pd.read_csv(z.open('metrics.csv'))
 n=int(b.bone_index.max())+1; assert n==56 and len(b)==len(m)*n
 p=b[['x','y','z']].to_numpy().reshape(-1,n,3);q=unit(b[['qx','qy','qz','qw']].to_numpy().reshape(-1,n,4));parents=b.parent_index.iloc[:n].to_numpy();rot=R.from_quat(q.reshape(-1,4)).as_matrix().reshape(-1,n,3,3)
 child=[1,44,48]; ref=p[0,child]-p[0,0];v=p[:,child]-p[:,0,None]
 U,_,Vt=np.linalg.svd(np.einsum('fki,kj->fij',v,ref));U[:,:,-1]*=np.linalg.det(U@Vt)[:,None];A=U@Vt
 C=np.zeros_like(rot);C[:,0]=np.eye(3)
 for i in range(1,n): C[:,i]=C[:,parents[i]]@rot[:,i]
 idx=np.arange(0,len(p),7);ids=[1,2,3,4,5,6,7,8,9,16,25,26,27,28,35,44,45,46,47,48,49,50,51];pr=parents[ids];d=p[:,ids]-p[:,pr];d0=np.einsum('fji,fkj->fki',A,d)
 def residual(rv):
  r=R.from_rotvec(rv).as_matrix();a=np.einsum('fkji,lj,fkl->fki',C[idx][:,pr],r,d0[idx]);return ((a-a.mean(axis=0))*100).ravel()
 sol=least_squares(residual,[0,0,0],max_nfev=80);assert np.sqrt(np.mean(sol.fun**2))<.001
 G=A[:,None]@R.from_rotvec(sol.x).as_matrix()@C
 off=np.zeros((n,3));off[1:]=np.mean(np.einsum('fkji,fkj->fki',G[:,parents[1:]],p[:,1:]-p[:,parents[1:]]),axis=0)
 H=G[:,0]@np.swapaxes(rot[:,0],-2,-1);Hbase=H[0]
 hand={}
 for wrist,mid,ind,pinky in [(9,16,13,22),(28,35,32,41)]:
  l=unit(off[mid]);w=project(off[ind]-off[pinky],l);hand[wrist]=(np.stack([w,l,np.cross(w,l)],axis=-1),min(.105,max(.025,np.linalg.norm(off[mid])*.67)))
 def palm(i,w):
  return p[i,w]+G[i,w]@hand[w][0][:,1]*hand[w][1]
 arm_info=[]
 for clav,upper,lower,wrist in [(6,7,8,9),(25,26,27,28)]:
  normal=unit(np.cross(p[0,lower]-p[0,upper],p[0,wrist]-p[0,lower]))
  ul=frame(off[lower],G[0,upper].T@normal);ll=frame(off[wrist],G[0,lower].T@normal)
  arm_info.append((clav,upper,lower,wrist,ul,ll))
 bones=[0,1,2,3,4,5,6,7,8,9,25,26,27,28,44,45,46,47,48,49,50,51];names=b.bone.iloc[bones].tolist()
 labels=['akane_cut_down','akane_cut_up','akane_cut_cross','akane_q','akane_q_reverse','akane_guard','akane_dash','akane_dash_reverse','akane_whirl','akane_focus']
 preferred=['03_basic_combo']*3+['05_q_reverse']*2+['06_w_guard','07_e_chain','07_e_chain','08_r_awaken','08_r_awaken']
 ranges={}
 for k,(label,case) in enumerate(zip(labels,preferred)):
  ix=np.flatnonzero((m['clip']==label)&(m.case==case));chunks=np.split(ix,np.where(np.diff(ix)!=1)[0]+1);ranges[str(k)]=max(chunks,key=len)
 for name,case,a,e in [('walk','11_walk_stop',44,90),('run','02_run_stop',56,81)]:
  ranges[name]=np.flatnonzero((m.case==case)&(m.frame>=a)&(m.frame<=e))
 ranges['idle']=np.array([0]);ranges['death']=np.flatnonzero((m.case=='10_death')&(m['clip']=='akane_fall'))
 result={'version':3,'bones':names,'clips':{}}
 ranges={'idle':ranges['idle'],**{k:v for k,v in ranges.items() if k!='idle'}}
 gap=.19*np.clip(hand[28][1]/.085,.57,.73)
 for name,ix in ranges.items():
  N=len(ix);assert N>0;Q=q[ix].copy();pos=p[ix].copy();glob=G[ix].copy()
  core=N;combat=name.isdigit();Htrack=H[ix].copy();free=np.zeros(N)
  chest=glob[:,3].copy();base=pos[:,3].copy()
  rr=np.array([palm(i,28) for i in ix]);ll=np.array([palm(i,9) for i in ix])
  mid=np.einsum('fji,fj->fi',chest,(rr+ll)*.5-base);axis=unit(np.einsum('fji,fj->fi',chest,rr-ll))
  mid=gaussian_filter1d(mid,1.65,axis=0,mode='nearest');axis=unit(gaussian_filter1d(axis,1.65,axis=0,mode='nearest'))
  if name=='death':
   for bone in bones:
    v=Q[:,bone].copy()
    for j in range(1,N):
     if np.dot(v[j-1],v[j])<0:v[j]*=-1
    Q[:,bone]=unit(gaussian_filter1d(v,1.6,axis=0,mode='nearest'))
  else:
   # Author a stronger kinetic chain before solving the arm keyframes.
   # Augment relative spine motion in local joint space, then rebuild
   # all descendants from the unchanged skeleton offsets.
   if combat:
    t=np.linspace(0,1,N)
    strength=np.sin(np.pi*t)**.8
    strike_id=int(name)
    gain=1.26 if strike_id in [0,1,2,3,4,6,7,8] else 1.08
    for bone in [1,2,3]:
     neutral=R.from_quat(q[0,bone]);delta=neutral.inv()*R.from_quat(Q[:,bone])
     factor=1+(gain-1)*strength*(1.15 if bone==3 else .85)
     Q[:,bone]=(neutral*R.from_rotvec(delta.as_rotvec()*factor[:,None])).as_quat()
    # E: a compact coiled torso and a clear follow-through. R: keep
    # the continuous baked full turn, with extra chest rotation.
    if strike_id in [6,7,8]:
     sign=-1. if strike_id==7 else 1.
     extra=sign*np.deg2rad(8 if strike_id!=8 else 12)*np.sin(np.pi*2*t)*strength
     parent=glob[:,parents[3]]
     axis_local=np.einsum('fji,j->fi',parent,np.array([0.,1.,0.]))
     Q[:,3]=(R.from_rotvec(axis_local*extra[:,None])*R.from_quat(Q[:,3])).as_quat()
    for k in range(1,n):
     glob[:,k]=glob[:,parents[k]]@R.from_quat(Q[:,k]).as_matrix()
     pos[:,k]=pos[:,parents[k]]+np.einsum('fij,j->fi',glob[:,parents[k]],off[k])
    chest=glob[:,3];base=pos[:,3]
   Z=unit(np.einsum('fij,fj->fi',chest,axis));centers=base+np.einsum('fij,fj->fi',chest,mid)
   X=np.zeros_like(Z);X[0]=project(glob[0,28]@hand[28][0][:,2],Z[0])
   if name in ['idle','walk','run']: X[0]=project(np.array([0.,1.,0.]),Z[0])
   strike=name in ['0','1','2','3','4','6','7','8'] and N>4
   if strike:
    tips=centers+Z*.98;vel=np.gradient(tips,axis=0);a=max(1,int(N*.34));e=min(N-1,int(N*.68));best=a+np.argmax(np.linalg.norm(vel[a:e],axis=1));target=project(-vel[best],Z[best])
    for j in range(best,0,-1):target=transport(target,Z[j],Z[j-1])
    roll=np.arctan2(np.dot(np.cross(X[0],target),Z[0]),np.dot(X[0],target))
   else:roll=0.0
   for j in range(N):
    if j>0:X[j]=transport(X[j-1],Z[j-1],Z[j])
    if strike and j>0:
     def ease(k):
      t=np.clip(k/max(1,N*.46),0,1);return t*t*(3-2*t)
     X[j]=R.from_rotvec(Z[j]*roll*(ease(j)-ease(j-1))).apply(X[j])
   X=unit(X);Y=unit(np.cross(Z,X))
   # Wider arm-led stroke, with the hilt carried outward by the arm.
   shoulder=(pos[:,7]+pos[:,26])*.5
   if strike and name in ['0','1','2','3','4']:
    t=np.linspace(0,1,N);reach=unit(centers-shoulder)
    gain=.075 if name in ['0','1'] else (.105 if name=='2' else .125)
    centers+=reach*(gain*np.sin(np.pi*t)**.8)[:,None]
   elif name in ['idle','walk','run']:
    centers+=unit(centers-shoulder)*.035
   # Raise the hilt toward the lower chest, retaining the blade's cut plane.
   if name in ['idle','walk','run']: centers[:,1]+=.055
   elif strike:
    t=np.linspace(0,1,N);centers[:,1]+=.075+.065*np.sin(np.pi*t)**.8
    if name in ['6','7','8']: centers+=unit(centers-shoulder)*(.065*np.sin(np.pi*t))[:,None]
   # The two palms share a diagonal grip, not opposing lateral wrists.
   c25=np.cos(np.deg2rad(25.));s25=np.sin(np.deg2rad(25.))
   rad_r=-c25*X-s25*Y;rad_l=-c25*X+s25*Y
   c35=np.cos(np.deg2rad(35.));s35=np.sin(np.deg2rad(35.))
   longr=c35*rad_r+s35*Z;longl=c35*rad_l+s35*Z
   widthr=c35*Z-s35*rad_r;widthl=c35*Z-s35*rad_l
   hands={28:np.stack([widthr,longr,np.cross(widthr,longr)],axis=-1)@hand[28][0].T,9:np.stack([widthl,longl,np.cross(widthl,longl)],axis=-1)@hand[9][0].T}
   shifts={28:Z*gap*.5-longr*hand[28][1],9:-Z*gap*.5-longl*hand[9][1]}
   cr=centers.copy()
   # Use the original swing direction in the actor's fixed reference
   # frame, NOT the rotating chest frame, which reverses lateral signs
   # during large hip/torso rotations. Positive release = left.
   lateral=unit(pos[:,7]-pos[:,26])
   front=unit(np.cross(lateral,np.array([0.,1.,0.])))
   if np.dot(front[0],centers[0]-shoulder[0])<0:front=-front
   free_side=9
   if strike:
    t=np.linspace(0,1,N)
    hand_targets={wr:centers+shifts[wr] for wr in [9,28]}
    # Classify the original sword stroke using the fixed idle shoulder
    # axis, not the direction of the chest after it has twisted.
    # The original authored +azimuth is anatomical right, - is left.
    ref_left=unit(p[0,7]-p[0,26])
    original_tip=rr+unit(rr-ll)*.98
    original_side=(original_tip-p[ix,0])@ref_left
    end_side=float(np.mean(original_side[max(0,int(N*.82)):]))
    authored_finish={'0':1,'1':-1,'2':1,'3':1,'4':-1,'6':1,'7':-1}
    if name in authored_finish:
     # Preserve explicit attack choreography; for basic attacks also
     # verify the sampled actual blade endpoint (entry can reverse it).
     expected=authored_finish[name]
     finish_side=expected
     if name in ['0','1','2'] and abs(end_side)>.20:
      finish_side=1 if end_side>0 else -1
    else:
     # A spinning R uses its final facing, not the initial actor axis.
     last_left=unit(p[ix[-1],7]-p[ix[-1],26])
     end_side=float((original_tip[-1]-p[ix[-1],0])@last_left)
     finish_side=1 if end_side>0 else -1
    # Leftward finish: left stays, RIGHT releases. Rightward finish:
    # right stays, LEFT releases. This is independent of chest twist.
    free_side=28 if finish_side>0 else 9
    print('fixed stroke side',name,'original end',round(end_side,3),'finish','LEFT' if finish_side>0 else 'RIGHT','hold','LEFT' if free_side==28 else 'RIGHT')
    far_upper=7 if free_side==9 else 26
    far_lower=8 if free_side==9 else 27
    far_span=np.linalg.norm(off[far_lower])+np.linalg.norm(off[free_side])
    reach=np.linalg.norm(hand_targets[free_side]-pos[:,far_upper],axis=1)/far_span
    across=np.sum((hand_targets[free_side]-shoulder)*lateral,axis=1)*(1. if free_side==28 else -1.)
    risk=np.maximum(smooth(.06,.23,across),smooth(.84,1.01,reach))
    free=smooth(.19,.44,t)*np.maximum.accumulate(risk)
    free=np.clip(gaussian_filter1d(free,.60,mode='nearest'),0,1)
    # A broad finishing cut explicitly releases the far hand, even
    # when the original narrow hilt trajectory underestimates reach.
    floor=.93 if name in ['0','1','2','3','4','6','7'] else .85
    free=np.maximum(free,smooth(.25,.53,t)*floor)
    print('direction',name,'fixed finish',finish_side,'release','RIGHT' if free_side==28 else 'LEFT')
   release_tracks={9:free if free_side==9 else np.zeros(N),28:free if free_side==28 else np.zeros(N)}
   support_wrists={9:pos[:,7]+lateral*.13+front*.23+np.array([0.,-.19,0.]),28:pos[:,26]-lateral*.13+front*.23+np.array([0.,-.19,0.])}
   if strike:
    for wr in [9,28]:support_wrists[wr]+=front*(.045*np.sin(np.pi*t))[:,None]
    # The carrying arm must extend through contact and follow-through.
    # Preserve the anatomical grip and steer the entire arm, not wrist.
    carrier=28 if free_side==9 else 9
    up=26 if carrier==28 else 7;lo=27 if carrier==28 else 8
    span=np.linalg.norm(off[lo])+np.linalg.norm(off[carrier])
    side_sign=-1. if carrier==28 else 1.
    extension=smooth(.16,.43,t)*(1.-.13*smooth(.88,1.,t))
    direction=unit(centers+shifts[carrier]-pos[:,up])
    # Keep reach direction outside the chest and in front of shoulder.
    # A modest outward component prevents the arm sweeping inside ribs.
    frontdot=np.sum(direction*front,axis=1)
    direction=unit(direction+front*np.maximum(0.,.24-frontdot)[:,None]+lateral*(side_sign*.16*extension)[:,None])
    extended=pos[:,up]+direction*(span*(.93+.045*extension))[:,None]-shifts[carrier]
    centers=centers*(1-extension[:,None])+extended*extension[:,None]
    cr=centers.copy()
   if strike:
    # Offline pose authoring: alter arm trajectory to reduce wrist bend,
    # instead of changing the wrist to force an unreachable sword path.
    for j in range(N):
     desired=centers[j].copy()
     def cost(cen):
      res=list((cen-desired)*3.8)
      for cl,up,lo,wr,_,_ in arm_info:
       a=np.linalg.norm(off[lo]);b=np.linalg.norm(off[wr]);v=cen+shifts[wr][j]-pos[j,up];dist=np.linalg.norm(v);d=np.clip(dist,abs(a-b)+.005,(a+b)*.965);D=v/max(dist,1e-8)
       along=(a*a+d*d-b*b)/(2*d);h=np.sqrt(max(0.,a*a-along*along));long=(longr if wr==28 else longl)[j];dot=np.clip(D@long,-1.,1.);best=(d-along)/b*dot+h/b*np.sqrt(max(0.,1-dot*dot));ang=np.arccos(np.clip(best,-1.,1.))
       hold=1.-release_tracks[wr][j]
       reach_priority=extension[j] if wr==carrier else 0.
       preferred=(a+b)*(.95+.025*reach_priority)
       res.extend([hold*max(0.,ang-.54)*(.95 if wr==carrier else 1.8),hold*max(0.,dist-(a+b)*.982)*18.0,hold*max(0.,.30-dist)*3.0,reach_priority*max(0.,preferred-dist)*24.0])
       # Strongly penalize a gripping wrist behind the front of the torso.
       front_dist=np.dot(cen+shifts[wr][j]-shoulder[j],front[j])
       side_dist=abs(np.dot(cen+shifts[wr][j]-shoulder[j],lateral[j]))
       res.append(hold*max(0.,.13-front_dist)*max(0.,1.-side_dist/.24)*12.)
      return res
     fit=least_squares(cost,desired,max_nfev=25,diff_step=1e-4)
     cr[j]=fit.x
    cr=gaussian_filter1d(cr,.55,axis=0,mode='nearest')
    # Reapply the extension envelope after wrist optimization; the solver
    # must not pull the carrying wrist back to a 90-degree elbow.
    S0=pos[:,26 if carrier==28 else 7]
    armvec=cr+shifts[carrier]-S0
    dist=np.linalg.norm(armvec,axis=1)
    min_reach=span*(.71+.25*extension)
    cr+=unit(armvec)*np.maximum(0.,min_reach-dist)[:,None]*extension[:,None]
   for _ in range(22):
    for cl,up,lo,wr,_,_ in arm_info:
     center=pos[:,up]-shifts[wr];v=cr-center;length=np.linalg.norm(off[lo])+np.linalg.norm(off[wr]);projected=center+v*np.minimum(1,length*.982/np.maximum(1e-9,np.linalg.norm(v,axis=1)))[:,None]
     cr=cr+(projected-cr)*(1.-release_tracks[wr])[:,None]
    if strike:
     # Carrying arm has priority over the already releasing hand.
     center=pos[:,26 if carrier==28 else 7]-shifts[carrier]
     v=cr-center;d=np.linalg.norm(v,axis=1)
     required=span*(.70+.26*extension)
     cr=center+unit(v)*np.clip(d,required,span*.982)[:,None]
   for clav,upper,lower,wrist,ul,llocal in arm_info:
    S=pos[:,upper];W=cr+shifts[wrist]
    offhand=release_tracks[wrist]
    W=W*(1-offhand[:,None])+support_wrists[wrist]*offhand[:,None]
    a=np.linalg.norm(off[lower]);c=np.linalg.norm(off[wrist]);D=unit(W-S);d=np.clip(np.linalg.norm(W-S,axis=1),abs(a-c)+.002,(a+c)*.985);W=S+D*d[:,None];along=(a*a+d*d-c*c)/(2*d);height=np.sqrt(np.maximum(0,a*a-along*along))
    refbend=project(pos[:,lower]-S,D);basebend=np.zeros_like(D);basebend[0]=refbend[0]
    for j in range(1,N):basebend[j]=transport(basebend[j-1],D[j-1],D[j])
    theta=np.arange(48)*2*np.pi/48;B=basebend[:,None]*np.cos(theta)[None,:,None]+np.cross(D,basebend)[:,None]*np.sin(theta)[None,:,None]
    E=S[:,None]+D[:,None]*along[:,None,None]+B*height[:,None,None];normal=unit(np.cross(E-S[:,None],W[:,None]-E));U=frame(E-S[:,None],normal)@ul.T;L=frame(W[:,None]-E,normal)@llocal.T
    y=unit(W[:,None]-E);oldz=glob[:,lower,:,2][:,None];newz=L[:,:,:,2];az=np.arctan2(np.sum(np.cross(newz,oldz)*y,axis=-1),np.sum(newz*oldz,axis=-1));az=np.clip(az,-.95,.95);Tw=R.from_rotvec((y*az[:,:,None]).reshape(-1,3)).as_matrix().reshape(N,48,3,3);L=Tw@L
    hand_target=np.broadcast_to(hands[wrist][:,None],L.shape).copy()
    if np.max(offhand)>0:
     # Free palm follows its forearm with a natural relaxed wrist,
     # rather than retaining the cutting edge's rotation.
     neutral_long=y
     normal_hint=np.broadcast_to(np.array([0.,1.,0.]),y.shape)
     neutral_width=unit(np.cross(neutral_long,normal_hint))
     neutral_hand=np.stack([neutral_width,neutral_long,np.cross(neutral_width,neutral_long)],axis=-1)@hand[wrist][0].T
     h0=quat(hand_target);h1=quat(neutral_hand)
     h1=np.where(np.sum(h0*h1,axis=-1,keepdims=True)<0,-h1,h1)
     hand_target=R.from_quat(unit(h0*(1-offhand[:,None,None])+h1*offhand[:,None,None]).reshape(-1,4)).as_matrix().reshape(L.shape)
    qs=np.stack([quat(np.swapaxes(glob[:,clav,None],-2,-1)@U),quat(np.swapaxes(U,-2,-1)@L),quat(np.swapaxes(L,-2,-1)@hand_target)],axis=2)
    outward=1 if wrist==9 else -1;pref=project(unit(lateral*outward*.84+front*.35+np.array([0.,-.70,0.])),D)
    localcost=.06*np.sum((B-refbend[:,None])**2,axis=-1)+1.10*np.sum((B-pref[:,None])**2,axis=-1)
    width=np.linalg.norm(pos[:,7]-pos[:,26],axis=1)
    localcost+=55*arm_clearance(S[:,None],E,np.broadcast_to(W[:,None],E.shape),shoulder[:,None],lateral[:,None],front[:,None],width[:,None])
    localcost+=25*np.maximum(0.,-.025-outward*np.sum((E-S[:,None])*lateral[:,None],axis=-1))**2
    palm_long=longr if wrist==28 else longl
    wrist_bend=np.arccos(np.clip(np.sum(y*palm_long[:,None],axis=-1),-1.,1.))
    hold=1-offhand[:,None]
    localcost+=hold*(3.2*wrist_bend**2+9.0*np.maximum(0,wrist_bend-np.deg2rad(45))**2)
    if np.max(offhand)>0:
     outward_sign=1. if wrist==9 else -1.
     elbow_cross=np.maximum(0.,-.035-outward_sign*np.sum((E-S[:,None])*lateral[:,None],axis=-1))
     localcost+=offhand[:,None]*elbow_cross**2*65
    costs=localcost[0].copy();back=[]
    for j in range(1,N):
     dots=np.abs(np.einsum('bki,aki->bak',qs[j],qs[j-1]));ang=(2*np.arccos(np.clip(dots,0,1)))**2;transition=(ang*np.array([7.0,8.0,7.0])[None,None]).sum(-1)
     matrix=transition+costs[None];best=np.argmin(matrix,axis=1);costs=localcost[j]+matrix[np.arange(48),best];back.append(best)
    choice=[int(np.argmin(costs))]
    for bck in reversed(back):choice.append(int(bck[choice[-1]]))
    choice=choice[::-1];Q[:,[upper,lower,wrist]]=qs[np.arange(N),choice]
    print('wrist',name,wrist,'median/max',round(np.degrees(np.median(wrist_bend[np.arange(N),choice])),1),round(np.degrees(wrist_bend[np.arange(N),choice].max()),1))
    if strike and wrist==carrier:
     elbow=np.degrees(np.arccos(np.clip((a*a+c*c-d*d)/(2*a*c),-1,1)))
     cutmask=(t>=.46)&(t<=.84)
     print('extended elbow',name,wrist,'contact median/min',round(float(np.median(elbow[cutmask])),1),round(float(np.min(elbow[cutmask])),1),'clearance proxy',round(float(np.max(arm_clearance(S,E[np.arange(N),choice],W,shoulder,lateral,front,width))),4))
  if name!='death':
   for bone in [0,1,2,3,4,5,6,25,44,45,46,47,48,49,50,51]:
    v=Q[:,bone].copy()
    for j in range(1,N):
     if np.dot(v[j-1],v[j])<0:v[j]*=-1
    Q[:,bone]=unit(gaussian_filter1d(v,.35,axis=0,mode='nearest'))
  relative=Htrack@Hbase.T@R.from_euler('y',-2.6,degrees=True).as_matrix();hq=quat(relative)
  if name.isdigit() and N>4:
   joint_angles=np.sqrt(angle2(Q[1:,[7,8,9,26,27,28]],Q[:-1,[7,8,9,26,27,28]]))
   weights=.40+np.max(joint_angles,axis=1)*2.8;cumulative=np.r_[0,np.cumsum(weights)];cumulative/=cumulative[-1]
   target=np.linspace(0,1,N);target=target*.78+(.5-.5*np.cos(np.pi*target))*.22;tnew=np.interp(target,cumulative,np.arange(N))
   for bone in bones:Q[:,bone]=Slerp(np.arange(N),R.from_quat(Q[:,bone]))(tnew).as_quat()
   hq=Slerp(np.arange(N),R.from_quat(hq))(tnew).as_quat();heights=np.interp(tnew,np.arange(N),pos[:,0,1]);free=np.interp(tnew,np.arange(N),free)
  else:heights=pos[:,0,1]
  frames=[]
  signed_free=free*(-1. if name!='death' and free_side==28 else 1.)
  for j,i in enumerate(ix):
   vals=np.concatenate([Q[j,bones].ravel(),hq[j],[heights[j],signed_free[j]]]);frames.append(np.round(vals,5).tolist())
  if name in ['walk','run']:frames[-1]=frames[0][:]
  result['clips'][name]=frames
  if combat:print('support release',name,'peak',round(float(free.max()),3),'finish',round(float(free[-1]),3))
  if combat:
   # Precompute complete recovery keys with rigid two-palm geometry.
   # Work in body-local coordinates, keeping pelvis and feet transitions
   # separately authored; there is no runtime IK or target solve.
   start=np.array(frames[-1]);end=np.array(result['clips']['idle'][0])
   def expand(row):
    v=q[0].copy();v[bones]=row[:88].reshape(22,4);return unit(v)
   qa,qb=expand(start),expand(end)
   H0=R.from_quat(start[88:92]).as_matrix()@R.from_euler('y',2.6,degrees=True).as_matrix()@Hbase
   H1=R.from_quat(end[88:92]).as_matrix()@R.from_euler('y',2.6,degrees=True).as_matrix()@Hbase
   def fk(qq,hh,height):
    gg=np.zeros((n,3,3));pp=np.zeros((n,3));gg[0]=hh@R.from_quat(qq[0]).as_matrix();pp[0]=[0,height,0]
    for k in range(1,n):
     gg[k]=gg[parents[k]]@R.from_quat(qq[k]).as_matrix()
     pp[k]=pp[parents[k]]+gg[parents[k]]@off[k]
    return pp,gg
   def grip_geometry(pp,gg,release):
    carrier=9 if release<-.001 else 28
    ff=gg[carrier]@hand[carrier][0]
    palm=pp[carrier]+ff[:,1]*hand[carrier][1]
    zz=c35*ff[:,0]+s35*ff[:,1];rad=c35*ff[:,1]-s35*ff[:,0]
    xx=-c25*rad+(s25 if carrier==28 else -s25)*ff[:,2];yy=np.cross(zz,xx)
    cen=palm+zz*gap*.5*(1. if carrier==9 else -1.)
    return cen,np.stack([xx,yy,zz],axis=-1)
   pa,ga=fk(qa,H0,start[92]);pb,gb=fk(qb,H1,end[92]);ca,ba=grip_geometry(pa,ga,start[93]);cb,bb=grip_geometry(pb,gb,0.)
   count=49 if name in ['6','7','8'] else 43
   rec=[start.tolist()];prior=qa.copy()
   for j in range(1,count-1):
    u=j/(count-1);v=u*u*(3-2*u)
    qq=np.array([Slerp([0,1],R.from_quat(np.stack([qa[k],qb[k]])))([v]).as_quat()[0] for k in range(n)])
    hh=Slerp([0,1],R.from_matrix(np.stack([H0,H1])))([v]).as_matrix()[0]
    height=(1-v)*start[92]+v*end[92]
    pp,gg=fk(qq,hh,height)
    signed_release=float(start[93])*(1-smooth(.30,.94,u))
    release=abs(signed_release);free_side=28 if start[93]<0 else 9
    lateral=unit(pp[7]-pp[26]);front=unit(np.cross(lateral,np.array([0.,1.,0.])))
    if np.dot(front,cb-(pb[7]+pb[26])*.5)<0:front=-front
    rest_support={9:pp[7]+lateral*.13+front*.23+np.array([0.,-.19,0.]),28:pp[26]-lateral*.13+front*.23+np.array([0.,-.19,0.])}
    # Hold edge direction during follow-through, then return along a
    # single spatial arc. The arm geometry is baked into local keys.
    turn_t=smooth(.12,.96,u)
    blade=Slerp([0,1],R.from_matrix(np.stack([ba,bb])))([turn_t]).as_matrix()[0]
    xx,yy,zz=blade.T
    cen=(1-v)*ca+v*cb
    cen[1]+=.055*np.sin(np.pi*u)
    rr=-c25*xx-s25*yy;lr=-c25*xx+s25*yy
    longs={28:c35*rr+s35*zz,9:c35*lr+s35*zz}
    widths={28:c35*zz-s35*rr,9:c35*zz-s35*lr}
    handg={k:np.stack([widths[k],longs[k],np.cross(widths[k],longs[k])],axis=-1)@hand[k][0].T for k in [9,28]}
    shift={28:zz*gap*.5-longs[28]*hand[28][1],9:-zz*gap*.5-longs[9]*hand[9][1]}
    for _ in range(32):
     for cl,up,lo,wr,_,_ in arm_info:
      center=pp[up]-shift[wr];vec=cen-center;lim=(np.linalg.norm(off[lo])+np.linalg.norm(off[wr]))*.965
      projected=center+vec*min(1.,lim/max(1e-8,np.linalg.norm(vec)))
      cen=cen+(projected-cen)*(1-release if wr==free_side else 1.)
    for cl,up,lo,wr,ul,llocal in arm_info:
     shoulder=pp[up];wrist=cen+shift[wr]
     if wr==free_side:wrist=wrist*(1-release)+rest_support[wr]*release
     a=np.linalg.norm(off[lo]);c=np.linalg.norm(off[wr]);D=unit(wrist-shoulder);d=np.clip(np.linalg.norm(wrist-shoulder),abs(a-c)+.002,(a+c)*.97);wrist=shoulder+D*d
     along=(a*a+d*d-c*c)/(2*d);h=np.sqrt(max(0,a*a-along*along))
     bend=project(pp[lo]-shoulder,D)
     theta=np.arange(72)*2*np.pi/72;B=bend*np.cos(theta)[:,None]+np.cross(D,bend)*np.sin(theta)[:,None]
     E=shoulder+D*along+B*h;normal=unit(np.cross(E-shoulder,wrist-E));U=frame(E-shoulder,normal)@ul.T;L=frame(wrist-E,normal)@llocal.T
     y=unit(wrist-E);target_z=gg[lo,:,2];lz=L[:,:,2];angle=np.arctan2(np.sum(np.cross(lz,target_z)*y,axis=-1),np.sum(lz*target_z,axis=-1));L=R.from_rotvec(y*np.clip(angle,-.95,.95)[:,None]).as_matrix()@L
     target=np.broadcast_to(handg[wr],L.shape)
     if wr==free_side and release>0:
      # Preserve the preceding palm's lateral axis instead of rebuilding
      # it from world-up (which can reverse when the forearm goes vertical).
      previous_palm=L@R.from_quat(prior[wr]).as_matrix()@hand[wr][0]
      neutral_width=project(previous_palm[:,:,0],y)
      neutral=np.stack([neutral_width,y,np.cross(neutral_width,y)],axis=-1)@hand[wr][0].T
      h0=quat(target);h1=quat(neutral);h1=np.where(np.sum(h0*h1,axis=-1,keepdims=True)<0,-h1,h1)
      target=R.from_quat(unit(h0*(1-release)+h1*release)).as_matrix()
     cand=np.stack([quat(gg[cl].T@U),quat(np.swapaxes(U,-2,-1)@L),quat(np.swapaxes(L,-2,-1)@target)],axis=1)
     wristangle=np.arccos(np.clip(y@longs[wr],-1,1))
     score=11*angle2(cand,prior[[up,lo,wr]]).sum(1)+2.4*angle2(cand,qq[[up,lo,wr]]).sum(1)+(1-release if wr==free_side else 1.)*(5*wristangle**2+12*np.maximum(0,wristangle-.70)**2)
     torso_center=(pp[7]+pp[26])*.5
     width=np.linalg.norm(pp[7]-pp[26])
     score+=55*arm_clearance(np.broadcast_to(shoulder,E.shape),E,np.broadcast_to(wrist,E.shape),np.broadcast_to(torso_center,E.shape),np.broadcast_to(lateral,E.shape),np.broadcast_to(front,E.shape),np.full(len(E),width))
     qq[[up,lo,wr]]=cand[np.argmin(score)]
    prior=qq.copy()
    holder=hh@Hbase.T@R.from_euler('y',-2.6,degrees=True).as_matrix()
    rec.append(np.round(np.r_[qq[bones].ravel(),quat(holder),height,signed_release],5).tolist())
   rec.append(end.tolist())
   # Smooth free-arm keys in local rotation space, preserving the exact
   # endpoints and the gripping arm. Use a tapered window so fingers and
   # palm converge to the contact pose before fully closing.
   if abs(start[93])>.01:
    rows=np.array(rec);released=[7,8,9] if start[93]>0 else [26,27,28]
    window=np.sin(np.pi*np.linspace(0,1,len(rows)))**1.5
    for bone in released:
     bi=bones.index(bone)*4;v=rows[:,bi:bi+4].copy()
     for k in range(1,len(v)):
      if np.dot(v[k-1],v[k])<0:v[k]*=-1
     filtered=unit(gaussian_filter1d(v,1.35,axis=0,mode='nearest'))
     rows[:,bi:bi+4]=unit(v*(1-window[:,None])+filtered*window[:,None])
    rows[0]=start;rows[-1]=end;rec=np.round(rows,5).tolist()
   result['clips']['return'+name]=rec
  if N>1:
   before=np.degrees(np.sqrt(angle2(q[ix][1:,[7,8,9,26,27,28]],q[ix][:-1,[7,8,9,26,27,28]])))*60
   after=np.degrees(np.sqrt(angle2(Q[1:,[7,8,9,26,27,28]],Q[:-1,[7,8,9,26,27,28]])))*60
   print(name,N,'arm peak',round(before.max()),'->',round(after.max()))
  assert np.isfinite(np.array(frames)).all()
 return result

if __name__=='__main__':
 data=bake(sys.argv[1])
 open(sys.argv[2],'w').write(json.dumps(data,separators=(',',':'))+'\n')
