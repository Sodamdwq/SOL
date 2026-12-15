extends Control
var game
func position_on_map(pos:Vector3)->Vector2:
	var extent=minf(size.x,size.y); var axis=Vector2(0.70710678,-0.70710678); var perp=Vector2(0.70710678,0.70710678)
	return size/2+axis*(pos.x/82.0*extent*0.60)+perp*(pos.z/20.0*extent*0.15)
func _draw():
	var s=minf(size.x,size.y); var bg=Rect2(Vector2(1,1),size-Vector2(2,2)); draw_rect(bg,Color("0b1825")); draw_rect(bg,Color("8c7652"),false,1)
	if game==null: return
	var a=position_on_map(Vector3(-80,0,0)); var b=position_on_map(Vector3(80,0,0))
	draw_line(a,b,Color("344557"),s*0.18,true); draw_line(a,b,Color("657888"),s*0.125,true)
	for p in [a,b]: draw_circle(p,7,Color("334758"))
	for rect in game.brush_regions:
		var p=position_on_map(Vector3(rect.get_center().x,0,rect.get_center().y)); draw_circle(p,2.6,Color("3d775b"))
	if game.get("fog_tex75")!=null and game.playing and not game.ended:
		var axis=Vector2(0.70710678,-0.70710678)
		var angle=axis.angle()
		var fog_scale=Vector2(s*1.20,s*.30)
		# Draw interpolated fog over the map's lane, not the surrounding empty UI.
		var image=game.fog_image75
		if image!=null:
			for x in range(0,192,4):
				var wx=(float(x+2)/192.0-.5)*164.0
				var width=lerpf(10.3,19.8,clampf((absf(wx)-54.0)/5.0,0,1))
				for y in range(0,48,4):
					var wz=(float(y+2)/48.0-.5)*40.0
					if absf(wz)>width: continue
					var alpha=image.get_pixel(x+2,y+2).r*.82
					if alpha<.02: continue
					var p=position_on_map(Vector3(wx,0,wz))
					draw_set_transform(p,angle,Vector2.ONE)
					var cell=Vector2(fog_scale.x*4/192.0+.15,fog_scale.y*4/48.0+.15)
					draw_rect(Rect2(-cell*.5,cell),Color(.018,.035,.055,alpha))
					draw_set_transform(Vector2.ZERO)
	for v in game.units.values():
		if v.dead: continue
		if game.units.has(game.local_id) and game.has_method("visible_to") and not game.visible_to(v,game.units[game.local_id].team): continue
		var p=position_on_map(v.pos); var c=Color("65b6ef") if v.team==game.local_team else Color("ed646b")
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

func map_world75(p:Vector2)->Vector3:
	var extent=maxf(1,minf(size.x,size.y))
	var d=p-size*.5
	var axis=Vector2(.70710678,-.70710678)
	var perp=Vector2(.70710678,.70710678)
	return Vector3(d.dot(axis)/(.60*extent)*82.0,0,d.dot(perp)/(.15*extent)*20.0)

func _gui_input(event):
	if game==null or not game.playing or not game.has_method("map_command75"): return
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
		game.map_command75(map_world75(event.position),event.button_index==MOUSE_BUTTON_RIGHT)
		accept_event()
	elif event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT)!=0:
		game.map_command75(map_world75(event.position),false)
		accept_event()
