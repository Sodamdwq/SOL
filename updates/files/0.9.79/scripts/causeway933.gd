extends RefCounted

# One opaque vertex-coloured surface for the lane and both spawn aprons.
static func quad(st,a,b,c,d,color):
 st.set_color(color.srgb_to_linear())
 for p in [a,b,c,a,c,d]:st.add_vertex(p)

static func stone(st,x,z,w,h,y,color):
 quad(st,Vector3(x,y,z),Vector3(x+w,y,z),Vector3(x+w,y,z+h),Vector3(x,y,z+h),color)

static func draw_mesh(parent,st,label):
 st.generate_normals()
 st.index()
 var n=MeshInstance3D.new()
 n.name=label
 n.mesh=st.commit()
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.roughness=.91
 n.material_override=mat
 parent.add_child(n)
 return n

static func build(parent):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 # Mirror the paving at midlane. Narrow seams, lighter edges and a quiet centre.
 for side in [-1,1]:
  for row in range(-7,7):
   var z=row*3.
   var start=0. if row>=-3 and row<3 else 54.
   var limit=83.
   var lo=maxf(z,-20.)
   var hi=minf(z+3.,20.)
   var edge=absf(z+1.5)
   var offset=2.25 if int(edge/3.)%2==1 else 0.
   var x=start-offset
   while x<limit:
    var left=maxf(x,start)
    var right=minf(x+4.5,limit)
    var a=minf(left*side,right*side)
    var w=right-left
    var c=Color("869ba9").lerp(Color("708799"),smoothstep(3.,10.,edge))
    c=c.lightened(.016*posmod(int((x+offset)*2.+edge*4.),4))
    for segment in [[left,minf(right,54.)],[maxf(left,54.),right]]:
     var sw=segment[1]-segment[0]
     if sw<.10: continue
     var sx=minf(segment[0]*side,segment[1]*side)
     var low=maxf(lo,-6.9) if segment[0]<54. else lo
     var high=minf(hi,6.9) if segment[0]<54. else hi
     if high-low<.1: continue
     stone(st,sx,low,sw,high-low,.003,Color("5c7382"))
     stone(st,sx+.019,low+.019,sw-.038,high-low-.038,.005,c.lightened(.105))
     stone(st,sx+.046,low+.046,sw-.092,high-low-.092,.007,c)
    x+=4.5
  # Short, paired brass markers along the lane rails, outside the main fight.
  for j in range(-5,6):
   var p=Vector3(j*9.,.024,side*6.68)
   var a=Vector3.RIGHT*.62
   var b=Vector3.BACK*.18
   quad(st,p-a,p-b,p+a,p+b,Color("dac18d"))
   quad(st,p-a*.56+Vector3.UP*.002,p-b*.48+Vector3.UP*.002,p+a*.56+Vector3.UP*.002,p+b*.48+Vector3.UP*.002,Color("405970"))
 for j in 4:
  var d=Vector3.RIGHT.rotated(Vector3.UP,j*PI*.5)
  var p=Vector3.UP*.016
  var q=d.rotated(Vector3.UP,PI*.5)
  quad(st,p+d*.4,p+d*.59+q*.35,p+d*2.05,p+d*.59-q*.35,Color("acb9b7"))
 draw_mesh(parent,st,"Froststone933")

static func ruin(parent,id):
 var V=preload("res://scripts/visual.gd")
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 # Keep the broken parapet inside the existing 1.45 collision radius.
 V.cylinder(parent,Vector3.UP*.102,1.43,1.45,.19,Color("202938"),0,12)
 V.cylinder(parent,Vector3.UP*.203,1.30,1.37,.055,Color("bd8952"),0,12)
 V.cylinder(parent,Vector3.UP*.248,1.24,1.30,.055,Color("282b39"),0,12)
 var rng=RandomNumberGenerator.new()
 rng.seed=933+id
 for i in 12:
  var d=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/12.)
  var h=[.33,.45,.39,.71,1.13,.56,.38,.44,.79,.94,.55,.39][i]
  var a=d.rotated(Vector3.UP,-.234)
  var b=d.rotated(Vector3.UP,.234)
  var l=a*1.28+Vector3.UP*.23
  var r=b*1.28+Vector3.UP*.23
  var tl=a*1.21+Vector3.UP*h
  var tr=b*1.21+Vector3.UP*(h+rng.randf_range(-.06,.21))
  var il=tl-a*.54+Vector3.UP*.04
  var ir=tr-b*.54-Vector3.UP*.03
  var base_l=l-a*.56
  var base_r=r-b*.56
  quad(st,l,tl,tr,r,Color("394155"))
  quad(st,base_l,il,tl,l,Color("222739"))
  quad(st,r,tr,ir,base_r,Color("2b3241"))
  quad(st,base_r,ir,il,base_l,Color("1e2331"))
  quad(st,tl,il,ir,tr,Color("666579") if i%3 else Color("847362"))
  if i%3==0:
   V.segment(parent,d*.18+Vector3.UP*.29,d*.84+Vector3.UP*.31,.06,.019,Color("ff8038"),.67,5)
 draw_mesh(parent,st,"BrokenCrown933")
 V.cylinder(parent,Vector3.UP*.32,.43,.52,.14,Color("8f3922"),.1,8)
 for i in 3:
  var d=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/3.)
  var shard=V.cylinder(parent,d*.23+Vector3.UP*.52,.035,.19,.59-i*.1,Color("ff9b42"),.66,5)
  shard.quaternion=Quaternion(Vector3.UP,(Vector3.UP+d*.72).normalized())
