extends RefCounted
# Worker owns these bytes. No scene, texture or live unit access here.
var fog:Image
var minimap:Image
func bake(circles:PackedVector3Array,mask:PackedFloat32Array,w:int,h:int):
 var bytes=PackedByteArray()
 bytes.resize(w*h*4)
 bytes.fill(255)
 for p in circles:
  var r=p.y
  var cx=(p.x/164.+.5)*w
  var cy=(p.z/40.+.5)*h
  var rx=(r+1.6)*w/164.
  var ry=(r+1.6)*h/40.
  var low=maxi(0,floori(cx-rx))
  var high=mini(w,ceili(cx+rx)+1)
  for y in range(maxi(0,floori(cy-ry)),mini(h,ceili(cy+ry)+1)):
   var dz=(y+.5-cy)*40./h
   for x in range(low,high):
    var i=(y*w+x)*4
    if bytes[i]==0: continue
    var dx=(x+.5-cx)*164./w
    var a=int(255.*smoothstep(r-1.6,r+1.6,sqrt(dx*dx+dz*dz)))
    if a<bytes[i]:
     bytes[i]=a
     bytes[i+1]=a
     bytes[i+2]=a
 var map=PackedByteArray()
 map.resize(bytes.size())
 for j in w*h:
  var i=j*4
  map[i]=4
  map[i+1]=8
  map[i+2]=14
  map[i+3]=int(bytes[i]*mask[j])
 fog=Image.create_from_data(w,h,false,Image.FORMAT_RGBA8,bytes)
 minimap=Image.create_from_data(w,h,false,Image.FORMAT_RGBA8,map)
