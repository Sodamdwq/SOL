extends Control
var game
func position_on_map(pos:Vector3)->Vector2:
	if game!=null and game.get("practice_mode87")==true: return size*.5+Vector2(pos.x/48.0,pos.z/36.0)*minf(size.x,size.y)*.88
	var extent=minf(size.x,size.y); var axis=Vector2(0.70710678,-0.70710678); var perp=Vector2(0.70710678,0.70710678)
	return size/2+axis*(pos.x/82.0*extent*0.60)+perp*(pos.z/20.0*extent*0.15)
func _draw():
	var s=minf(size.x,size.y); var bg=Rect2(Vector2(1,1),size-Vector2(2,2)); draw_rect(bg,Color("0b1825")); draw_rect(bg,Color("8c7652"),false,1)
	if game==null: return
	if game.get("practice_mode87")==true:
		var field=Rect2(position_on_map(Vector3(-24,0,-18)),Vector2(s*.88,s*.88))
		draw_rect(field,Color("344d50")); draw_rect(field,Color("9a9474"),false,1)
		for v in game.units.values():
			if v.dead: continue
			var point=position_on_map(v.pos)
			draw_circle(point,4 if v.id==game.local_id else 3,Color("65b6ef") if v.id==game.local_id else Color("edac67"))
		return
	var terrain=preload("res://scripts/terrain978.gd")
	var profile=[-82.,-59.,-54.,-13.]
	for k in range(-25,26): profile.append(k*.5)
	profile.append_array([13.,54.,59.,82.])
	var polygon=PackedVector2Array()
	for x in profile:
		polygon.append(position_on_map(Vector3(x,0,terrain.width(x))))
	profile.reverse()
	for x in profile:
		polygon.append(position_on_map(Vector3(x,0,-terrain.width(x,-1.))))
	draw_colored_polygon(polygon,Color("657888"))
	var border=polygon.duplicate(); border.append(polygon[0]); draw_polyline(border,Color("344557"),1.5,true)
	for rect in game.brush_regions:
		var box=PackedVector2Array()
		for corner in [rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)]:
			box.append(position_on_map(Vector3(corner.x,0,corner.y)))
		draw_colored_polygon(box,Color("3d775b"))
	if game.get("map_fog_tex75")!=null and game.playing and not game.ended:
		draw_set_transform(size*.5,-PI/4.0,Vector2.ONE)
		var fog_size=Vector2(s*1.20,s*.30)
		draw_texture_rect(game.map_fog_tex75,Rect2(-fog_size*.5,fog_size),false)
		draw_set_transform(Vector2.ZERO)
	# The central buttress and health shrines are part of the tactical map.
	var wall=PackedVector2Array()
	var rect=terrain.wall_rect()
	for point in [rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)]:
		wall.append(position_on_map(Vector3(point.x,0,point.y)))
	draw_colored_polygon(wall,Color("b0bcc7"))
	for i in mini(game.relics.size(),game.relic_nodes.size()):
		var p=position_on_map(game.relic_nodes[i].position)
		var timer=float(game.relics[i])
		var ink=Color("ffce54") if i==4 else Color("a3f5b9")
		if timer==0.:
			draw_circle(p,2.9 if i==4 else 2.2,ink)
		else:
			draw_arc(p,3.0,0,TAU,16,ink.darkened(.10),1.0,true)
			var font=ThemeDB.fallback_font
			var txt=str(ceili(absf(timer)))
			var offset=Vector2(-6,-5) if i in [0,2] else Vector2(4,9)
			if i==4: offset=Vector2(4,2)
			draw_string_outline(font,p+offset,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,9,3,Color("13202a"))
			draw_string(font,p+offset,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,9,ink)
	for v in game.units.values():
		if v.dead or v.kind=="shrine": continue
		if game.units.has(game.local_id) and game.has_method("local_sees972") and not game.local_sees972(v): continue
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
			var p=position_on_map(ping.pos); var ink=Color(game.PING_COLORS[ping.kind],smoothstep(0.,.31,ping.life))
			draw_circle(p,2.6,ink)
			draw_arc(p,4+fmod(1.35-ping.life,.45)*16,0,TAU,24,ink,2,true)

func map_world75(p:Vector2)->Vector3:
	if game!=null and game.get("practice_mode87")==true:
		var delta=(p-size*.5)/maxf(1.0,minf(size.x,size.y)*.88)
		return Vector3(delta.x*48.0,0,delta.y*36.0)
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
