extends Control
var game
func _draw():
	var r=Rect2(Vector2(3,8),size-Vector2(6,28))
	draw_style_box(make_bg(),r)
	var lane=Rect2(r.position+Vector2(7,14),r.size-Vector2(14,28))
	draw_rect(lane,Color("4b5968"))
	draw_rect(lane,Color("8292a1"),false,1)
	if game==null: return
	for v in game.units.values():
		if v.dead: continue
		if game.units.has(game.local_id) and game.has_method("visible_to") and not game.visible_to(v,game.units[game.local_id].team): continue
		var p=lane.position+Vector2((v.pos.x+80)/160*lane.size.x,(v.pos.z+10.2)/20.4*lane.size.y)
		var c=game.team_color(v.team)
		if v.kind=="hero":
			draw_circle(p,3.2,c)
			if v.id==game.local_id: draw_arc(p,5,0,TAU,16,Color.WHITE,1.3,true)
		elif v.kind in ["tower","core"]: draw_rect(Rect2(p-Vector2(3,3),Vector2(6,6)),c)
		else: draw_circle(p,1.1,c)
	if game.korean_font!=null:
		draw_string(game.korean_font,Vector2(4,size.y-4),"청팀                         홍팀",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("b6c8db"))
func make_bg():
	var s=StyleBoxFlat.new(); s.bg_color=Color("182536"); s.border_color=Color("7589a1"); s.set_border_width_all(1); s.set_corner_radius_all(4); return s
