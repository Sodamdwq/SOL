extends Control
var game
func position_on_map(pos:Vector3)->Vector2:
	var extent=minf(size.x,size.y); var axis=Vector2(0.70710678,-0.70710678); var perp=Vector2(0.70710678,0.70710678)
	return size/2+axis*(pos.x/80.0*extent*0.60)+perp*(pos.z/10.2*extent*0.075)
func _draw():
	var s=minf(size.x,size.y); var bg=Rect2(Vector2(1,1),size-Vector2(2,2)); draw_rect(bg,Color("0b1825")); draw_rect(bg,Color("8c7652"),false,1)
	if game==null: return
	var a=position_on_map(Vector3(-80,0,0)); var b=position_on_map(Vector3(80,0,0))
	draw_line(a,b,Color("344557"),s*0.18,true); draw_line(a,b,Color("657888"),s*0.125,true)
	for p in [a,b]: draw_circle(p,7,Color("334758"))
	for rect in game.brush_regions:
		var p=position_on_map(Vector3(rect.get_center().x,0,rect.get_center().y)); draw_circle(p,2.6,Color("3d775b"))
	for v in game.units.values():
		if v.dead: continue
		if game.units.has(game.local_id) and game.has_method("visible_to") and not game.visible_to(v,game.units[game.local_id].team): continue
		var p=position_on_map(v.pos); var c=game.team_color(v.team)
		if v.kind=="hero":
			draw_circle(p,3,c); draw_arc(p,3.5,0,TAU,12,Color("0b1220"),1,true)
			if v.id==game.local_id: draw_arc(p,5,0,TAU,16,Color.WHITE,1.2,true)
		elif v.kind in ["tower","core"]: draw_rect(Rect2(p-Vector2(2.5,2.5),Vector2(5,5)),c)
		else: draw_circle(p,1.0,c)
	if game.playing:
		var focus=position_on_map(game.camera_focus); draw_rect(Rect2(focus-Vector2(12,8),Vector2(24,16)),Color(1,1,1,0.55),false,1)
	if game.get("pings")!=null:
		for ping in game.pings:
			var p=position_on_map(ping.pos); draw_arc(p,5+sin(ping.life*7)*1.5,0,TAU,20,Color("ffd278"),1.8,true)
