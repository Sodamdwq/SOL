extends "res://scripts/client_ui.gd"

var ability_sheet:Texture2D
var ability_tiles={}
var compact_face:TextureRect
var compact939:PanelContainer
var compact_level:Label
var compact_gold:Button
var compact_score:Label
var compact_cs982:Label
var compact_clock982:Label
var compact_blue:Label
var compact_red:Label
var korean_voice=""
var cue_queue80:Array[String]=[]
var cue_active80=""
var cue_tts80=false
var cue_wait80=0.0
var cue_poll80=0.0
const CUE_PHRASES80={"ownkill":"적을 처치했습니다","allykill":"아군이 적을 처치했습니다","enemykill":"아군이 처치당했습니다","death":"처치당했습니다","kill2":"더블 킬","kill3":"트리플 킬","kill4":"쿼드라 킬","kill5":"펜타 킬","shutdown":"연속 처치를 차단했습니다","victory":"승리","defeat":"패배"}
var compact_map_name:Label
var compact_stats:Array=[]
var compact_cooldowns:Array=[]
var compact_shades:Array=[]
var compact_keys:Array=[]
var compact_ranks:Array=[]
var compact_items_cd:Array=[]
var compact_items_shade:Array=[]
var compact_items_keys:Array=[]
var compact_feed:Array=[]
var compact_deaths=0
var portal_rims:Array=[]
var portal_crystals:Array=[]
var portal_clock=0.0

func _ready():
	if ResourceLoader.exists("res://assets/abilities.webp"):
		ability_sheet=load("res://assets/abilities.webp")
	super._ready()
	if OS.get_name()=="Windows" and DisplayServer.get_name()!="headless":
		var voices=DisplayServer.tts_get_voices_for_language("ko")
		if not voices.is_empty(): korean_voice=voices[0]

func ability_tile(hero:int,slot:int)->Texture2D:
	if ability_sheet==null: return atlas(hero)
	var id=hero*5+slot
	if not ability_tiles.has(id):
		var t=AtlasTexture.new(); t.atlas=ability_sheet; t.region=Rect2(slot*48,hero*48,48,48); t.filter_clip=true; ability_tiles[id]=t
	return ability_tiles[id]

func ability_icon(hero:int,i:int)->Texture2D:
	if i<4 and hero>=0 and hero<12: return ability_tile(hero,i+1)
	return super.ability_icon(hero,i)

func spell_icon(i:int)->Texture2D:
	var key="v62spell"+str(i)
	if not ability_tiles.has(key):
		var pairs=[[8,3],[5,2],[3,1],[2,2],[5,0],[0,3],[9,3],[10,0],[3,3],[0,2]]
		var colors=["ffda66","80e9a2","ff6944","f3d181","9de8ff","83c9ff","b9a1ef","d9edff","79e6dc","c1d2f1"]
		var im=ability_tile(pairs[i][0],pairs[i][1]).get_image()
		if im==null or im.is_empty(): return super.spell_icon(i)
		im.convert(Image.FORMAT_RGBA8)
		var base=super.spell_icon(i).get_image(); base.resize(im.get_width(),im.get_height())
		var col=Color(colors[i]); var w=im.get_width(); var h=im.get_height()
		for y in range(h):
			for x in range(w):
				var c=im.get_pixel(x,y).darkened(0.18); var b=base.get_pixel(x,y); var light=b.get_luminance()
				if light>0.42: c=c.lerp(col.lightened(0.32),clampf((light-0.42)*1.7,0.0,0.8))
				if x<2 or y<2 or x>=w-2 or y>=h-2: c=col.darkened(0.25)
				im.set_pixel(x,y,c)
		ability_tiles[key]=ImageTexture.create_from_image(im)
	return ability_tiles[key]

func hud_style(c:Color=Color("0d1826"),edge:Color=Color("9e8050"),margin:int=4)->StyleBoxFlat:
	var s=StyleBoxFlat.new(); s.bg_color=c; s.border_color=edge; s.set_border_width_all(1); s.set_corner_radius_all(3); s.set_content_margin_all(margin); return s

func hud_label(parent:Node,txt:String,sz:int=12,col:Color=Color.WHITE)->Label:
	var l=label(parent,txt,sz); l.modulate=col; l.mouse_filter=Control.MOUSE_FILTER_IGNORE; l.add_theme_color_override("font_shadow_color",Color("10151c")); l.add_theme_constant_override("shadow_offset_x",1); l.add_theme_constant_override("shadow_offset_y",1); return l

func icon_shell(b:Button,sz:int)->Array:
	b.custom_minimum_size=Vector2(sz,sz); b.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; b.size_flags_vertical=Control.SIZE_SHRINK_CENTER; b.expand_icon=true; b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER; b.vertical_icon_alignment=VERTICAL_ALIGNMENT_CENTER; b.add_theme_constant_override("icon_max_width",sz-4); b.text=""
	for style in ["normal","hover","pressed","disabled","focus"]:
		b.add_theme_stylebox_override(style,hud_style(Color("101b2a"),Color("e5c67e") if style=="hover" else Color("8a724d"),1))
	var shade=ColorRect.new(); b.add_child(shade); shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); shade.offset_left=2; shade.offset_top=2; shade.offset_right=-2; shade.offset_bottom=-2; shade.color=Color(0.01,0.025,0.05,0.68); shade.mouse_filter=Control.MOUSE_FILTER_IGNORE; shade.hide()
	var cd=hud_label(b,"",19); cd.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); cd.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; cd.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var key=hud_label(b,"",10,Color("f5e6c1")); key.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT); key.offset_left=3; key.offset_top=-14; key.offset_right=25; key.offset_bottom=-1
	return [shade,cd,key]

func build_ui():
	super.build_ui()
	# The old widgets are retained as gameplay references, but moved into a compact HUD.
	var bc=hp_bar.get_parent(); var old_bottom=bc.get_parent(); var old_rank=rank_info.get_parent(); var pb=hud.find_child("Passive",true,false) as Button
	compact939=PanelContainer.new()
	hud.add_child(compact939)
	compact939.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	compact939.grow_horizontal=Control.GROW_DIRECTION_BOTH
	compact939.grow_vertical=Control.GROW_DIRECTION_BEGIN
	compact939.add_theme_stylebox_override("panel",hud_style(Color("081422"),Color("a68b59"),3))
	var outer=HBoxContainer.new()
	compact939.add_child(outer)
	outer.add_theme_constant_override("separation",4)
	var facecol=VBoxContainer.new()
	outer.add_child(facecol)
	facecol.add_theme_constant_override("separation",0)
	var facepanel=PanelContainer.new()
	facecol.add_child(facepanel)
	facepanel.add_theme_stylebox_override("panel",hud_style(Color("111d2d"),Color("d9b575"),2))
	compact_face=portrait(facepanel,0,80)
	compact_level=hud_label(facecol,"3",13,Color("e8c987"))
	compact_level.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var middle=VBoxContainer.new()
	outer.add_child(middle)
	middle.add_theme_constant_override("separation",1)
	var row=HBoxContainer.new()
	middle.add_child(row)
	row.add_theme_constant_override("separation",2)
	var passive_col=VBoxContainer.new()
	row.add_child(passive_col)
	pb.reparent(passive_col)
	icon_shell(pb,44)
	for i in range(6):
		var v=VBoxContainer.new()
		row.add_child(v)
		v.add_theme_constant_override("separation",0)
		var b=skill_buttons[i]
		b.reparent(v)
		var arr=icon_shell(b,46 if i<4 else 40)
		compact_shades.append(arr[0])
		compact_cooldowns.append(arr[1])
		compact_keys.append(arr[2])
		if i<4:
			var rb=rank_buttons[i]
			rb.reparent(b,false)
			rb.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
			rb.offset_top=-24
			rb.offset_bottom=-6
			rb.custom_minimum_size=Vector2(0,18)
			rb.add_theme_font_size_override("font_size",12)
			for mode in ["normal","pressed","hover","disabled","focus"]:
				rb.add_theme_stylebox_override(mode,hud_style(Color("85642d") if mode=="hover" else Color("55401f"),Color("e3bc63"),0))
			rb.hide()
		else:
			# Center the smaller spell in the same vertical band as QWER.
			var inset=Control.new()
			inset.custom_minimum_size.y=3
			v.add_child(inset)
			v.move_child(inset,0)
		var rank=hud_label(v,"",8,Color("e4c36e"))
		rank.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		rank.custom_minimum_size.y=13
		compact_ranks.append(rank)
	for bar in [hud_xp,hp_bar,mp_bar,hud_passive]:
		bar.reparent(middle); bar.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	hud_xp.custom_minimum_size.y=3; hp_bar.custom_minimum_size.y=13; mp_bar.custom_minimum_size.y=11; hud_passive.custom_minimum_size.y=5
	for l in [hud_hp_text,hud_mp_text]:
		l.add_theme_font_size_override("font_size",10); l.add_theme_color_override("font_color",Color.WHITE); l.add_theme_color_override("font_outline_color",Color("15202b")); l.add_theme_constant_override("outline_size",2)
	hud_passive_text.hide()
	var inv=VBoxContainer.new(); outer.add_child(inv); inv.alignment=BoxContainer.ALIGNMENT_CENTER; inv.add_theme_constant_override("separation",2); var ig=GridContainer.new(); inv.add_child(ig); ig.columns=3; ig.add_theme_constant_override("h_separation",2); ig.add_theme_constant_override("v_separation",2)
	for i in range(6):
		var b=item_buttons[i]; b.reparent(ig); var a=icon_shell(b,38); compact_items_shade.append(a[0]); compact_items_cd.append(a[1]); compact_items_keys.append(a[2]); a[1].add_theme_font_size_override("font_size",13)
	compact_gold=button(inv,"상점  ◆ 0",toggle_shop)
	compact_gold.custom_minimum_size=Vector2(118,24)
	compact_gold.clip_text=true
	compact_gold.add_theme_font_size_override("font_size",13)
	compact_gold.add_theme_color_override("font_color",Color("ffe396"))
	compact_gold.tooltip_text="아이템 상점 열기 / 닫기"
	compact_gold.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	for mode in ["normal","hover","pressed","focus"]:
		var style=hud_style(Color("19293a") if mode=="normal" else Color("394558"),Color("9f8658"),3)
		style.set_content_margin_all(2)
		compact_gold.add_theme_stylebox_override(mode,style)
	old_rank.hide(); old_bottom.hide()
	var stats_panel=stat_label.get_parent().get_parent(); var stats_col=stat_label.get_parent(); for_old_stats(stats_col)
	stats_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); stats_panel.offset_left=6; stats_panel.offset_right=158; stats_panel.offset_top=-99; stats_panel.offset_bottom=-2; stats_panel.add_theme_stylebox_override("panel",hud_style(Color(0.025,0.045,0.075,0.91)))
	var statgrid=GridContainer.new(); stats_col.add_child(statgrid); statgrid.columns=2; statgrid.add_theme_constant_override("h_separation",5); statgrid.add_theme_constant_override("v_separation",1)
	var marks=["1","R","W","3","E","5","Q","D","6","P"]
	var colors=["f1c77b","bb9bf1","d5b878","78cee6","f6d377","abdac1","ee897e","a0cce9","e8b7a1","d3a5ed"]
	var names=["공격력","주문력","방어력","마법 저항력","공격 속도","이동 속도","치명타 확률","스킬 가속","물리 관통력","마법 관통력"]
	for i in range(10):
		var sr=HBoxContainer.new(); statgrid.add_child(sr); sr.custom_minimum_size.x=66; sr.add_theme_constant_override("separation",4)
		score_icon(sr,glyph(marks[i],Color(colors[i])),names[i],14)
		var l=hud_label(sr,"0",11,Color("e5ebf1")); l.mouse_filter=Control.MOUSE_FILTER_PASS; l.tooltip_text=names[i]; compact_stats.append(l)
	var mini_col=minimap.get_parent(); var mini_panel=mini_col.get_parent()
	for ch in mini_col.get_children():
		if ch!=minimap: ch.hide()
	mini_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT); mini_panel.offset_left=-152; mini_panel.offset_right=-6; mini_panel.offset_top=-152; mini_panel.offset_bottom=-2; mini_panel.add_theme_stylebox_override("panel",hud_style(Color("0b1724"),Color("ac905a"),3)); minimap.custom_minimum_size=Vector2(138,138)
	var oldtop=top_info.get_parent(); oldtop.set_anchors_preset(Control.PRESET_CENTER_TOP); oldtop.offset_left=-125; oldtop.offset_right=125; oldtop.offset_top=27; oldtop.offset_bottom=50; oldtop.add_theme_stylebox_override("panel",hud_style(Color(0.02,0.035,0.06,0.78))); top_info.add_theme_font_size_override("font_size",13)
	compact_map_name=hud_label(hud,"청팀  ·  황혼의 경계  ·  홍팀",12,Color("dfd3b4")); compact_map_name.set_anchors_preset(Control.PRESET_CENTER_TOP); compact_map_name.offset_left=-170; compact_map_name.offset_right=170; compact_map_name.offset_top=5; compact_map_name.offset_bottom=25; compact_map_name.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var tp=PanelContainer.new(); hud.add_child(tp)
	tp.set_anchors_preset(Control.PRESET_TOP_RIGHT); tp.offset_left=-318; tp.offset_right=-6
	tp.grow_horizontal=Control.GROW_DIRECTION_BEGIN; tp.offset_top=5; tp.offset_bottom=30
	tp.add_theme_stylebox_override("panel",hud_style(Color(0.025,0.045,0.075,0.92),Color("9e8050"),5))
	var ts=HBoxContainer.new(); tp.add_child(ts); ts.alignment=BoxContainer.ALIGNMENT_CENTER; ts.add_theme_constant_override("separation",4)
	compact_blue=score_cell982(ts,"0",29,14,Color("79c9ff"))
	score_cell982(ts,":",8,13,Color("d8c8a8"))
	compact_red=score_cell982(ts,"0",29,14,Color("fa9b96"))
	score_divider982(ts)
	compact_score=score_cell982(ts,"⚔ 0/0/0",94,13,Color("f0dbad"))
	score_divider982(ts)
	compact_cs982=score_cell982(ts,"CS 0",56,13,Color("f0dbad"))
	score_divider982(ts)
	compact_clock982=score_cell982(ts,"00:00",49,13,Color("f0dbad"))
	feed_panel.offset_left=-260; feed_panel.offset_right=-5; feed_panel.offset_top=36; feed_panel.offset_bottom=38; feed_panel.add_theme_stylebox_override("panel",hud_style(Color(0,0,0,0),Color(0,0,0,0),0)); feed.add_theme_constant_override("separation",2)
	announce.offset_top=55; announce.offset_bottom=93; announce.add_theme_font_size_override("font_size",25)
	# Make all dialog frames share the same restrained dark/gold visual language.
	for p in [score,shop,pause_panel,result_panel]: p.add_theme_stylebox_override("panel",hud_style(Color(0.035,0.065,0.11,0.98),Color("ad925e"),9))
	score.offset_left=-410; score.offset_right=410; score.offset_top=-284; score.offset_bottom=220
	hud.move_child(score,hud.get_child_count()-1); hud.move_child(shop,hud.get_child_count()-1)

# Reserve a column for each number instead of a space-padded string.
func score_cell982(parent:Node,txt:String,w:float,font_size:int,ink:Color)->Label:
	var l=hud_label(parent,txt,font_size,ink)
	l.custom_minimum_size.x=w
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	return l

func score_divider982(parent:Node):
	var sep=ColorRect.new(); sep.color=Color("665d50")
	sep.custom_minimum_size=Vector2(1,14)
	sep.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	sep.mouse_filter=Control.MOUSE_FILTER_IGNORE; parent.add_child(sep)

func for_old_stats(c:Node):
	for ch in c.get_children():
		if ch is Control: ch.hide()

func update_hud():
	super.update_hud()
	if not units.has(local_id) or not is_instance_valid(compact_face): return
	var u=units[local_id]; compact_face.texture=atlas(u.hero); compact_level.text="Lv. %d" % u.level; compact_gold.text="상점  ◆ %d" % int(u.gold)
	var values=[str(int(u.ad)),str(int(u.ap)),str(int(u.armor)),str(int(u.mr)),"%.2f"%(u["as"]*kane_rate912(u)),"%.1f"%u.speed,"%d%%"%int(u.crit*100),str(int(u.haste)),str(int(u.get("armor_pen",0))),str(int(u.get("magic_pen",0)))]
	for i in range(10): compact_stats[i].text=values[i]
	var t=int(match_time); compact_blue.text=str(team_kills[0]); compact_red.text=str(team_kills[1]); compact_score.text="⚔ %d/%d/%d" % [u.kills,u.deaths,u.assists]; compact_cs982.text="CS %d" % u.get("cs",0); compact_clock982.text="%02d:%02d" % [t/60,t%60]
	var tp=top_info.get_parent(); tp.visible=u.dead or ended or message_time>0 or u.get("portal_until",0.0)>match_time
	if u.dead: top_info.text="부활  %.1f초"%maxf(0,u.respawn)
	var pb=passive917; pb.icon=ability_tile(u.hero,0); pb.text=""; pb.add_theme_constant_override("icon_max_width",42); pb.modulate=Color.WHITE
	for i in range(6):
		var b=skill_buttons[i]; b.text=""; b.modulate=Color.WHITE; b.icon=ability_icon(u.hero,i) if i<4 else spell_icon(u.spells[i-4]); compact_keys[i].text=key_name(i)
		var unlearned=i<4 and skill_rank(u,i)==0; var cd=float(u.cd[i]); var low=i<4 and u.mp<D.HEROES[u.hero].cost[i]
		compact_shades[i].visible=unlearned or cd>0 or low or u.dead; compact_cooldowns[i].text=str(ceili(cd)) if cd>0 else ""
		if i<4:
			var rank=skill_rank(u,i); rank_buttons[i].visible=can_rank(u,i); rank_buttons[i].text="+" if rank_buttons[i].visible else ""; rank_buttons[i].modulate=Color.WHITE; compact_ranks[i].text="●".repeat(rank)+"·".repeat((4 if u.hero==3 and i==3 else (3 if i==3 else 5))-rank)
		if u.get("mark_slot935",-1)==i and u.mark_timer>0:
			b.tooltip_text="표식 재사용 · 적중한 대상에게 날아갑니다"
		var ib=item_buttons[i]; ib.text=""; ib.modulate=Color.WHITE
	hud_hp_text.text="%d / %d%s" % [int(u.hp),int(u.maxhp)," +%d" % int(u.shield) if u.shield>0 else ""]
	hud_passive.tooltip_text=D.PASSIVES[u.hero]+"\n"+passive_meter(u)[2]

func score_icon(parent:Node,tex:Texture2D,tip:String,w:int)->TextureRect:
	var tr=TextureRect.new(); parent.add_child(tr); tr.texture=tex; tr.custom_minimum_size=Vector2(w,w); tr.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; tr.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED; tr.tooltip_text=tip; tr.mouse_filter=Control.MOUSE_FILTER_PASS; return tr

func update_score():
	if not is_instance_valid(score_content): return
	var rows=[]
	for u in units.values():
		if u.kind=="hero": rows.append([u.id,u.hero,u.team,u.level,u.kills,u.deaths,u.assists,u.get("cs",0),u.items,u.dead,u.spells,u.get("bounty",0)])
	var sig=str(rows)+str(team_kills)
	if sig==score_signature:
		for id in score_live:
			if units.has(id): score_live[id][1].text=str(int(units[id].gold)); score_live[id][0].text=D.HEROES[units[id].hero].name+(" · %d초" % ceili(units[id].respawn) if units[id].dead else "")
		return
	score_signature=sig; score_live.clear()
	for c in score_content.get_children(): score_content.remove_child(c); c.queue_free()
	var title=label(score_content,"%d     :     %d" % team_kills,25); title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; title.modulate=Color("eacb8a")
	for t in [0,1]:
		var head=HBoxContainer.new(); score_content.add_child(head); score_cell(head,"청팀" if t==0 else "홍팀",148,team_color(t)); score_cell(head,"LV",30); score_cell(head,"K / D / A",90); score_cell(head,"CS",38); score_cell(head,"스펠",66); score_cell(head,"장비",232); score_cell(head,"골드",70)
		for u in units.values():
			if u.kind!="hero" or u.team!=t: continue
			var panel=PanelContainer.new(); score_content.add_child(panel); panel.add_theme_stylebox_override("panel",hud_style(Color("23384b") if u.id==local_id else Color("111e2d"),team_color(t).darkened(0.45),3))
			var r=HBoxContainer.new(); panel.add_child(r); r.add_theme_constant_override("separation",5); score_icon(r,atlas(u.hero),D.HEROES[u.hero].role,29)
			var name=score_cell(r,D.HEROES[u.hero].name,108,team_color(t).lightened(0.4)); name.tooltip_text=D.HEROES[u.hero].role+" · 현상금 %d G"%u.get("bounty",0)
			score_cell(r,str(u.level),30); score_cell(r,"%d / %d / %d"%[u.kills,u.deaths,u.assists],90); score_cell(r,str(u.get("cs",0)),38)
			for i in u.spells: score_icon(r,spell_icon(i),D.SPELLS[i]+"\n"+SPELL_DESC[i],27)
			for i in range(6):
				var it=u.items[i]; score_icon(r,gear_icon(i,it),D.SLOTS[i] if it<0 else D.ITEMS[i][it][0]+"\n"+item_text(i,it),32)
			var gold=score_cell(r,str(int(u.gold)),70,Color("e6c47b")); score_live[u.id]=[name,gold]
			if u.dead: r.modulate=Color("9aa5af")

func handle_events():
	if not is_instance_valid(feed) or not units.has(local_id): return
	var me=units[local_id]; var events=[]; var chosen_priority=-1; var chosen_text=""; var chosen_sound=""
	for u in units.values():
		if u.kind=="hero" and u.has("feed975") and u.feed975.event_serial>event_cursor: events.append(u.feed975)
	events.sort_custom(func(a,b):return a.event_serial<b.event_serial)
	var local_death_queued80=false
	for u in events:
		event_cursor=maxi(event_cursor,u.event_serial)
		var entry=PanelContainer.new(); feed.add_child(entry); entry.mouse_filter=Control.MOUSE_FILTER_IGNORE; entry.add_theme_stylebox_override("panel",hud_style(Color(0.035,0.065,0.10,0.85),team_color(u.team).darkened(0.3),2)); var r=HBoxContainer.new(); entry.add_child(r); r.mouse_filter=Control.MOUSE_FILTER_IGNORE; r.add_theme_constant_override("separation",4)
		if u.event_type=="execution":
			hud_label(r,"처형",12,Color("ffbe91"))
		else:
			portrait(r,u.hero,22)
			hud_label(r,D.HEROES[u.hero].name,10,team_color(u.team).lightened(.4))
			for h in u.assists: portrait(r,h,15)
			hud_label(r,"⚔",12,Color("e6c88a"))
		if u.event_target>=0: portrait(r,u.event_target,22); hud_label(r,D.HEROES[u.event_target].name,10,Color("d6dce4"))
		compact_feed.append({"node":entry,"life":5.0}); feed_panel.show()
		while compact_feed.size()>5:
			var f=compact_feed.pop_front(); f.node.queue_free()
		var victim_is_me=u.victim==me.id; var kind=String(u.event_type)
		var priority=2 if kind!="kill1" else 1; var msg=""; var sound=kind
		if kind=="execution":
			priority=5 if victim_is_me else 2
			msg="처형당했습니다" if victim_is_me else u.event_text
			sound="death" if victim_is_me else ""
		elif victim_is_me:
			priority=5; msg="처치당했습니다"; sound="death"
		elif u.id==local_id:
			priority=4; msg=u.event_text; sound=kind if kind!="kill1" else "ownkill"
		elif u.team==me.team:
			msg="아군이 적을 처치했습니다" if kind=="kill1" else "아군 · "+u.event_text; sound="allykill" if kind=="kill1" else kind
		else:
			msg="아군이 처치당했습니다" if kind=="kill1" else "적군 · "+u.event_text; sound="enemykill" if kind=="kill1" else kind
		if sound!="death" or not local_death_queued80:
			play_cue(sound)
			if sound=="death": local_death_queued80=true
		if priority>=chosen_priority: chosen_priority=priority; chosen_text=msg; chosen_sound=sound
	if me.deaths>compact_deaths:
		compact_deaths=me.deaths
		if not local_death_queued80: chosen_text="처치당했습니다"; chosen_sound="death"; chosen_priority=5
		if not local_death_queued80: play_cue("death")
	if chosen_priority>=0:
		announce.text=chosen_text; announce.modulate=Color("f9b3ae") if chosen_sound in ["death","enemykill"] else Color("ffe5a3"); announce_time=2.6; announce.show()

# One shared FIFO for speech and prerecorded/fallback announcer sounds.
func play_cue(k:String):
	if not CUE_PHRASES80.has(k) and not audio_streams.has(k): return
	if k=="alert":
		if is_instance_valid(tower_audio935):
			tower_audio935.volume_db=linear_to_db(maxf(.00001,float(get("fx_gain81"))*.49))
			tower_audio935.play()
		return
	if cue_queue80.size()>=24: cue_queue80.pop_front()
	cue_queue80.append(k)

func advance_cue80(dt:float):
	if cue_active80=="" and cue_queue80.is_empty(): return
	cue_wait80=maxf(0.0,cue_wait80-dt)
	cue_poll80=maxf(0.0,cue_poll80-dt)
	if cue_wait80>0.0 or cue_poll80>0.0: return
	if cue_active80!="":
		cue_poll80=.08
		var busy=DisplayServer.tts_is_speaking() if cue_tts80 else (is_instance_valid(announce_audio) and announce_audio.playing)
		if busy: return
		cue_active80=""
		cue_tts80=false
		cue_wait80=.18
		return
	if cue_queue80.is_empty(): return
	cue_active80=cue_queue80.pop_front()
	cue_tts80=korean_voice!="" and CUE_PHRASES80.has(cue_active80)
	if cue_tts80:
		# Do not interrupt speech. Allow the OS voice backend time to start.
		DisplayServer.tts_speak(CUE_PHRASES80[cue_active80],korean_voice,85,0.92,1.0,0,false)
		cue_wait80=.55
	else:
		super.play_cue(cue_active80)
		cue_wait80=.10

var tower_audio935:AudioStreamPlayer
func reset_cues80():
	tower_threat=false
	if is_instance_valid(tower_audio935): tower_audio935.stop()
	cue_queue80.clear()
	cue_active80=""
	cue_tts80=false
	cue_wait80=0.0
	cue_poll80=0.0
	if korean_voice!="": DisplayServer.tts_stop()
	if is_instance_valid(announce_audio): announce_audio.stop()

func _unhandled_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT and playing and load_left<=0 and not ended and not shop.visible and not pause_panel.visible and not bind_panel.visible and not score.visible and units.has(local_id):
		var u=units[local_id]
		if not u.dead and in_base(u):
			var p=portals[u.team].position; var center=camera.unproject_position(p+Vector3(0,1.35,0)); var r=maxf(18.0,center.distance_to(camera.unproject_position(p+Vector3(1.65,1.35,0))))
			if event.position.distance_to(center)<r or ground_point().distance_to(p)<1.7:
				aim=-1; mouse_hold=false; send_action("move",p); cursor_marker.position=p; cursor_marker.show(); cursor_timer=0.55; get_viewport().set_input_as_handled(); return
	super._unhandled_input(event)

func build_world():
	super.build_world()
	for n in get_children():
		if n is WorldEnvironment: n.environment.background_color=Color("121d2d"); n.environment.ambient_light_energy=0.38
		if n is DirectionalLight3D: n.light_energy=0.72; n.light_color=Color("eff2fa")

	for k in ["ownkill","allykill","enemykill","death"]: audio_streams[k]=cue(k)
	for i in range(portals.size()):
		var p=portals[i]; var c=team_color(i); var dark=Color("26394e"); var trim=Color("b99a62")
		for ch in p.get_children():
			if ch is Label3D: ch.hide()
		V.cylinder(p,Vector3(0,0.11,0),1.6,1.78,0.22,dark,0,12); V.cylinder(p,Vector3(0,0.27,0),1.48,1.58,0.12,Color("637991"),0,12); V.ring(p,Vector3(0,0.36,0),1.4,c,0.055)
		var rotor=Node3D.new(); p.add_child(rotor); rotor.position=Vector3(0,1.85,-0.18); portal_rims.append(rotor)
		var ring=V.ring(rotor,Vector3.ZERO,0.95,c.lightened(0.35),0.065); ring.rotation.x=PI/2
		var inner=V.ring(rotor,Vector3.ZERO,0.70,c,0.035); inner.rotation.x=PI/2; inner.rotation.y=PI/5
		V.ball(rotor,Vector3.ZERO,Vector3(1.18,1.18,0.08),Color(c.r,c.g,c.b,0.28),0.8)
		var crystal=Node3D.new(); p.add_child(crystal); crystal.position=Vector3(0,1.85,-0.18); portal_crystals.append(crystal)
		V.cylinder(crystal,Vector3(0,0.29,0),0,0.37,0.62,c.lightened(0.25),0.95,5); V.cylinder(crystal,Vector3(0,-0.26,0),0.37,0,0.5,c,0.9,5)
		for side in [-1,1]:
			var x=side*1.24; V.cylinder(p,Vector3(x,0.49,0),0.25,0.44,0.65,dark,0,6); V.cylinder(p,Vector3(x,0.85,0),0.3,0.32,0.10,trim,0,6); V.segment(p,Vector3(x,0.84,0),Vector3(side*0.95,2.43,-0.18),0.20,0.15,dark); V.ball(p,Vector3(side*0.95,2.43,-0.18),Vector3(0.35,0.35,0.35),c,0.8)

func _process(dt):
	super._process(dt)
	advance_cue80(dt)
	portal_clock+=dt
	for i in range(portal_rims.size()):
		if is_instance_valid(portal_rims[i]): portal_rims[i].rotation.y=portal_clock*0.7; portal_crystals[i].rotation.y=-portal_clock*0.9; portal_crystals[i].position.y=1.85+sin(portal_clock*2.0)*0.10
	for i in range(compact_feed.size()-1,-1,-1):
		var f=compact_feed[i]; f.life-=dt
		if f.life<=0: f.node.queue_free(); compact_feed.remove_at(i)
		else: f.node.modulate.a=clampf(f.life/1.1,0.0,1.0)
	if is_instance_valid(feed_panel) and compact_feed.is_empty(): feed_panel.hide()

func clear_match():
	reset_cues80()
	compact_feed.clear(); compact_deaths=0
	super.clear_match()
