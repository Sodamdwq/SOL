#!/usr/bin/env python3
"""Hard gate for actual imported-skeleton arm geometry, not keyframe targets."""
import csv,json,math,sys
from pathlib import Path
root=Path(sys.argv[1])
asset=json.loads(Path(sys.argv[2]).read_text())
labels=["akane_cut_down","akane_cut_up","akane_cut_cross","akane_q","akane_q_reverse","akane_guard","akane_dash","akane_dash_reverse","akane_whirl","akane_focus"]
strikes={labels[i]:asset["clips"][str(i)][-1][93]<0 for i in (0,1,2,3,4,6,7,8)}
def sub(a,b):return tuple(x-y for x,y in zip(a,b))
def dot(a,b):return sum(x*y for x,y in zip(a,b))
def norm(v):return math.sqrt(dot(v,v))
def angle(a,b):return math.degrees(math.acos(max(-1,min(1,dot(a,b)/max(1e-12,norm(a)*norm(b))))))
frames={}
with (root/"bones.csv").open(encoding="utf-8-sig") as f:
 for r in csv.DictReader(f):
  frames.setdefault((r["case"],r["frame"]),{})[r["bone"]]=tuple(float(r[k]) for k in ("x","y","z"))
stats={k:[] for k in strikes};issues=[]
with (root/"metrics.csv").open(encoding="utf-8-sig") as f:
 for r in csv.DictReader(f):
  name=r["clip"];p=float(r["phase"])
  if name not in strikes or not .34<=p<=.90:continue
  b=frames[(r["case"],r["frame"])]
  side="Left" if strikes[name] else "Right";other="Right" if side=="Left" else "Left"
  s,e,w=(b[side+k] for k in ("Arm","ForeArm","Hand"))
  elbow=angle(sub(s,e),sub(w,e))
  lateral=sub(s,b[other+"Arm"])
  inward=dot(sub(e,s),lateral)/max(1e-12,norm(lateral)*norm(sub(e,s)))
  stats[name].append(elbow)
  if elbow<165 or inward<-.02:issues.append(dict(clip=name,case=r["case"],frame=r["frame"],phase=p,elbow=round(elbow,2),outward=round(inward,3)))
summary={k:{"samples":len(v),"min_elbow":round(min(v),2) if v else None} for k,v in stats.items()}
missing=[k for k,v in stats.items() if not v]
report={"angles":summary,"missing":missing,"violations":issues[:100],"violation_count":len(issues)}
(root/"arm875.json").write_text(json.dumps(report,indent=2))
print(json.dumps(report,indent=2))
sys.exit(1 if missing or issues else 0)
