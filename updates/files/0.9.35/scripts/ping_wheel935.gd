extends Control
const ORDER=[1,2,5,3,0,4]
var anchor:Vector2
var selected=-1
var names
var colors
var face
func open_at(p:Vector2):
 position=p.clamp(Vector2(129,129),get_viewport_rect().size-Vector2(129,129))
 anchor=position
 selected=-1
 show()
 queue_redraw()

func choose(p:Vector2):
 var d=p-anchor
 var k=-1 if d.length()<25 else ORDER[posmod(roundi((d.angle()+PI/2)*3/PI),6)]
 if k!=selected:
  selected=k
  queue_redraw()

func _draw():
 draw_circle(Vector2.ZERO,125,Color("071423ed"))
 draw_arc(Vector2.ZERO,124,0,TAU,96,Color("cfa96b"),2,true)
 for j in 6:
  var k=ORDER[j]
  var a=j*PI/3-PI/2
  var ink=colors[k]
  var active=k==selected
  var wedge=PackedVector2Array()
  for r in [120,32]:
   for t in 19:
    wedge.append(Vector2.from_angle(a+(t-9)*.055*(1 if r==120 else -1))*r)
  draw_colored_polygon(wedge,Color(ink,.38 if active else .085))
  draw_arc(Vector2.ZERO,119,a-.49,a+.49,18,ink,5 if active else 2,true)
  var mid=Vector2.from_angle(a)*81
  draw_string(face,mid+Vector2(-43,-2),["+", "!", "◎", "×", "?", "→"][k],HORIZONTAL_ALIGNMENT_CENTER,86,25,ink)
  draw_string(face,mid+Vector2(-43,18),names[k],HORIZONTAL_ALIGNMENT_CENTER,86,14,Color.WHITE if active else ink)
 draw_circle(Vector2.ZERO,29,Color("101e2e"))
 draw_string(face,Vector2(-30,5),"취소" if selected<0 else "전송",HORIZONTAL_ALIGNMENT_CENTER,60,14,Color("ead399"))
