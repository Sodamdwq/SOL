extends "res://scripts/alice961.gd"

# Actual artwork and combat-state HUD. No icon is baked with text, frame or stack number.
var state_row814:HBoxContainer
var buffs_row814:HBoxContainer
var debuffs_row814:HBoxContainer
var states814:Dictionary={}
var state_separator814:VSeparator

# Six small cartridge silhouettes. Shared art uses actual synchronized ammo, not a progress approximation.
var ammo_art990:Array[Texture2D]=[]
var ammo_hud990:HBoxContainer
var ammo_hud_icons990:Array[TextureRect]=[]

func ammo_icon990(loaded:bool)->Texture2D:
 if ammo_art990.is_empty():
  for full in [false,true]:
   var edge="131b25" if full else "788390"
   var tip="ffe6a8" if full else "303c49"
   var brass="dca34b" if full else "27323e"
   var rim="ffcf70" if full else "465362"
   var im=Image.new()
   im.load_svg_from_string("<svg xmlns='http://www.w3.org/2000/svg' width='24' height='36' viewBox='0 0 24 36'><g stroke='#%s' stroke-width='2' stroke-linejoin='round'><path fill='#%s' d='M5 16 L5 12 Q6 5 12 2 Q18 5 19 12 L19 16 Z'/><path fill='#%s' d='M5 15 H19 V29 H5 Z'/><path fill='#%s' d='M3 29 H21 V34 H3 Z'/></g><path d='M8 17 V27' stroke='#%s' stroke-width='2' opacity='.78'/></svg>"%[edge,tip,brass,rim,tip])
   ammo_art990.append(ImageTexture.create_from_image(im))
 return ammo_art990[1 if loaded else 0]

func ammo_count990(u:Dictionary)->int:
 return clampi(int(u.get("ammo",6)),0,6)

func install_ammo990(m:Dictionary,u:Dictionary):
 var row=V.pivot(m.bar_pivot,Vector3(0,-.335,.075))
 m.ammo_row990=row
 m.ammo_icons990=[]
 for i in 6:
  var bullet=Sprite3D.new()
  row.add_child(bullet)
  bullet.position.x=(i-2.5)*.24
  bullet.texture=ammo_icon990(i<ammo_count990(u))
  bullet.pixel_size=.006
  bullet.no_depth_test=true
  bullet.render_priority=107
  bullet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  bullet.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
  m.ammo_icons990.append(bullet)
 m.passive_bg.hide()
 m.passive_meter.hide()

func install_ammo_hud990():
 ammo_hud990=HBoxContainer.new()
 var parent=hud_passive.get_parent()
 parent.add_child(ammo_hud990)
 parent.move_child(ammo_hud990,hud_passive.get_index()+1)
 ammo_hud990.alignment=BoxContainer.ALIGNMENT_CENTER
 ammo_hud990.add_theme_constant_override("separation",4)
 ammo_hud990.mouse_filter=Control.MOUSE_FILTER_PASS
 ammo_hud_icons990.clear()
 for i in 6:
  var icon=TextureRect.new()
  ammo_hud990.add_child(icon)
  icon.texture=ammo_icon990(true)
  icon.custom_minimum_size=Vector2(9,14)
  icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
  icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
  icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
  ammo_hud_icons990.append(icon)
 ammo_hud990.hide()

func refresh_ammo_hud990(u:Dictionary):
 if not is_instance_valid(ammo_hud990): return
 ammo_hud990.visible=u.hero==1
 if u.hero!=1: return
 hud_passive.hide()
 var count=ammo_count990(u)
 for i in 6:
  var tex=ammo_icon990(i<count)
  if ammo_hud_icons990[i].texture!=tex: ammo_hud_icons990[i].texture=tex
 var remaining=maxf(0.,u.get("reload_end",0.)-match_time)
 ammo_hud990.tooltip_text="리볼버 · %d/6"%count+("\n재장전 %.1f초"%remaining if remaining>0. else "")

func ability_tile(hero:int,slot:int)->Texture2D:
 if hero==3 and slot>=0 and slot<5 and tiles961.size()==8: return tiles961[slot]
 if hero==2 and slot>=0 and slot<=4: return k_icon923(slot)
 if hero==1 and slot>=0 and slot<=4: return painted_art814("k_"+"pqwer"[slot])
 if hero==0 and slot>=0 and slot<=4:
  var key=["status_eye","akane_q","akane_w","akane_e","akane_r"][slot]
  var art=painted_art814(key)
  if art!=null: return art
 return super.ability_tile(hero,slot)

func ability_icon(hero:int,i:int)->Texture2D:
 if hero==3 and i>=0 and i<4: return ability_tile(3,i+1)
 if hero==2 and i>=0 and i<4: return k_icon923(i+1)
 if hero==1 and i>=0 and i<4: return ability_tile(1,i+1)
 if hero==0 and i>=0 and i<4:
  var art=painted_art814(["akane_q","akane_w","akane_e","akane_r"][i])
  if art!=null: return art
 return super.ability_icon(hero,i)

var skill_cooldown_mat832:Array[ShaderMaterial]=[]
var skill_cooldown_total832:Array[float]=[]
var skill_cooldown_previous832:Array[float]=[]
var skill_cooldown_owner832=-1

func build_skill_overlay832():
 var shader=Shader.new()
 shader.code="""
shader_type canvas_item;
render_mode unshaded;
uniform float fraction : hint_range(0.0, 1.0) = 0.0;
uniform float disabled_mask : hint_range(0.0, 1.0) = 0.0;
uniform float glow : hint_range(0.0, 1.0) = 0.0;
uniform vec4 glow_color : source_color = vec4(1.0,0.58,0.2,1.0);
void fragment() {
 vec2 p=UV-vec2(0.5);
 float angle=mod(atan(p.x,-p.y)+6.2831853,6.2831853)/6.2831853;
 float sweep=step(angle, fraction)*step(0.0001,fraction);
 float shade=max(disabled_mask*0.58,sweep*0.76);
 float edge=min(min(UV.x,1.0-UV.x),min(UV.y,1.0-UV.y));
 float pulse=0.76+0.24*sin(TIME*6.0);
 float rim=(1.0-smoothstep(0.024,0.055,edge))*glow*pulse;
 float halo=(1.0-smoothstep(0.04,0.15,edge))*glow*0.27*pulse;
 float light=max(rim,halo);
 COLOR=vec4(mix(vec3(0.012,0.016,0.025),glow_color.rgb,light),max(shade,light));
}
"""
 skill_cooldown_mat832.clear()
 skill_cooldown_total832.clear()
 skill_cooldown_previous832.clear()
 for i in range(6):
  var shade:ColorRect=compact_shades[i]
  var mat=ShaderMaterial.new()
  mat.shader=shader
  shade.material=mat
  shade.color=Color.WHITE
  shade.offset_left=1; shade.offset_top=1; shade.offset_right=-1; shade.offset_bottom=-1
  var item_shade=compact_items_shade[i]
  var item_mat=ShaderMaterial.new()
  item_mat.shader=shader
  item_shade.material=item_mat
  item_shade.color=Color.WHITE
  item_shade.offset_left=1
  item_shade.offset_top=1
  item_shade.offset_right=-1
  item_shade.offset_bottom=-1
  skill_cooldown_mat832.append(mat)
  skill_cooldown_total832.append(0.0)
  skill_cooldown_previous832.append(0.0)
  compact_cooldowns[i].add_theme_font_size_override("font_size",13)
  compact_keys[i].add_theme_font_size_override("font_size",8)
  compact_keys[i].offset_top=-11

func refresh_skill_overlay832(u:Dictionary):
 if skill_cooldown_mat832.size()!=6: return
 if skill_cooldown_owner832!=int(u.id):
  skill_cooldown_owner832=int(u.id)
  for i in range(6):
   skill_cooldown_total832[i]=0.0
   skill_cooldown_previous832[i]=0.0
 for i in range(6):
  var cd=maxf(0.0,float(u.cd[i]))
  var glow=0.0
  var tint=Color("f6cc78")
  var recast=false
  if u.hero==0 and i<4 and not u.dead:
   if i==0 and float(u.get("akane_q_until820",0.0))>match_time:
    recast=true
    glow=1.0
    tint=Color("ffb249") if akane_q_power831(u) else Color("f681ac")
   elif i==2 and float(u.get("akane_e_free820",0.0))>match_time:
    recast=true
    glow=1.0
    tint=Color("f17cfa")
   elif i==3 and akane_awake820(u):
    glow=1.0
    tint=Color("ff446c")
   elif i==1 and akane_awake820(u) and cd<=0.0:
    glow=.8
    tint=Color("73dbff")
  var unlearned=i<4 and skill_rank(u,i)==0
  var low=false
  if i<4:
   var cost=akane_cost820(u,i) if u.hero==0 else float(D.HEROES[u.hero].cost[i])
   low=float(u.mp)<cost or (u.hero==1 and (u.has("action912") or (i!=2 and u.get("ammo",6)==0)))
  var boost=u.hero==3 and i<3 and u.get("burst961",0.)>match_time
  if u.hero==3 and i<4:
   skill_buttons[i].icon=tiles961[i+1]
   low=u.mp<cost961(u,i)
   if boost:
    low=false
    unlearned=false
    glow=1.
    tint=EFX.C[i]
    skill_buttons[i].icon=tiles961[i+5]
   var slot=i+4 if boost else i
   var lv=maxi(1,skill_rank(u,i))
   var tip=SPELL961[slot]+" · "+TEXT961[slot]
   if i<3:
    tip+="\n마법 피해 %.0f + 주문력 %d%% · 사거리 %.1f"%[POWER961[slot]+GROW961[slot]*(lv-1),roundi(RATIO961[slot]*100.),REACH961[slot]]
    if slot==0: tip+="\n화상 %d + 주문력 10%%"%(5+lv*5)
   skill_buttons[i].tooltip_text=tip+"\n시전 %.2f초 · 마나 %d"%[WIND962[slot],cost961(u,i)]+(" · 강화" if boost else " · 재사용 %.1f초"%cd961(u,i))
  if cd<=0.0:
   skill_cooldown_total832[i]=0.0
  elif cd>skill_cooldown_previous832[i]+.06 or skill_cooldown_total832[i]<=0.0:
   skill_cooldown_total832[i]=cd
  skill_cooldown_previous832[i]=cd
  var fraction=clampf(cd/maxf(.001,skill_cooldown_total832[i]),0.0,1.0)
  if recast:
   fraction=clampf(cd/(AKANE_Q_LOCK835 if i==0 else AKANE_E_RECAST_DELAY833),0.0,1.0)
  var snow_ready=u.get("mark_slot935",-1)==i and u.mark_timer>0
  if snow_ready:
   glow=1.
   tint=Color("65eeff")
   fraction=clampf(cd/.16,0.,1.)
  if u.dead: glow=0.0
  if boost: fraction=0.; cd=0.
  var mat=skill_cooldown_mat832[i]
  mat.set_shader_parameter("fraction",fraction)
  mat.set_shader_parameter("disabled_mask",1.0 if unlearned or low or u.dead else 0.0)
  mat.set_shader_parameter("glow",glow)
  mat.set_shader_parameter("glow_color",tint)
  compact_shades[i].visible=fraction>0.0 or unlearned or low or u.dead or glow>0.0
  compact_cooldowns[i].text=str(ceili(cd)) if cd>0.0 and not recast else ""
  if snow_ready: compact_cooldowns[i].text="→%.1f"%u.mark_timer
  skill_buttons[i].modulate=Color.WHITE

func build_ui():
 super.build_ui()
 build_augment976()
 for i in 6:
  skill_buttons[i].add_theme_constant_override("icon_max_width",44 if i<4 else 38)
  item_buttons[i].add_theme_constant_override("icon_max_width",36)
  compact_items_keys[i].add_theme_font_size_override("font_size",9)
 hud_hp_text.add_theme_font_size_override("font_size",10)
 hud_mp_text.add_theme_font_size_override("font_size",10)
 build_skill_overlay832()
 hp_bar.custom_minimum_size.y=17
 mp_bar.custom_minimum_size.y=15
 hud_passive.custom_minimum_size.y=6
 install_ammo_hud990()
 for bar in [hp_bar,mp_bar]: bar.size_flags_vertical=Control.SIZE_EXPAND_FILL
 compact939.set_offsets_preset(Control.PRESET_CENTER_BOTTOM,Control.PRESET_MODE_MINSIZE)
 compact939.custom_minimum_size.y=110
 state_row814=HBoxContainer.new()
 hud.add_child(state_row814)
 state_row814.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
 state_row814.grow_horizontal=Control.GROW_DIRECTION_BOTH
 state_row814.offset_left=-320; state_row814.offset_right=320
 state_row814.offset_top=-147; state_row814.offset_bottom=-113
 state_row814.alignment=BoxContainer.ALIGNMENT_CENTER
 state_row814.add_theme_constant_override("separation",2)
 state_row814.mouse_filter=Control.MOUSE_FILTER_IGNORE
 buffs_row814=HBoxContainer.new(); state_row814.add_child(buffs_row814)
 buffs_row814.add_theme_constant_override("separation",2)
 buffs_row814.mouse_filter=Control.MOUSE_FILTER_IGNORE
 state_separator814=VSeparator.new(); state_row814.add_child(state_separator814)
 debuffs_row814=HBoxContainer.new(); state_row814.add_child(debuffs_row814)
 debuffs_row814.add_theme_constant_override("separation",2)
 debuffs_row814.mouse_filter=Control.MOUSE_FILTER_IGNORE
 state_row814.hide()
 # Dialogs always stay above the status strip.
 for p in [score,shop,pause_panel,result_panel]:
  if p.get_parent()==hud: hud.move_child(p,hud.get_child_count()-1)

const STATUS939=["armor_down","attack","bleed","energy","eye","haste","lifesteal","shield","slow","stun","wound","snow","cylinder","ignite","exhaust","potion"]
var status939={}
func state_art814(key:String)->Texture2D:
 if key.begins_with("item_"): return item_art(int(key.trim_prefix("item_")))
 if status939.is_empty():
  var sheet=Image.new()
  if sheet.load_webp_from_buffer(Marshalls.base64_to_raw(FileAccess.get_file_as_string("res://assets/status939.b64")))==OK:
   for j in STATUS939.size():
    var tile=sheet.get_region(Rect2i(j%4*160+2,floori(j/4.)*160+2,156,156))
    tile.generate_mipmaps()
    status939[STATUS939[j]]=ImageTexture.create_from_image(tile)
 if status939.has(key): return status939[key]
 if key=="karmor": return k_icon923(5)
 if key=="kbash": return k_icon923(0)
 var art=painted_art814("status_"+key)
 if art!=null: return art
 return spell_icon(2)

func state_label814(parent:Control,top:bool)->Label:
 var l=Label.new(); parent.add_child(l)
 l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 l.offset_left=1; l.offset_right=-1
 l.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT if top else HORIZONTAL_ALIGNMENT_CENTER
 l.vertical_alignment=VERTICAL_ALIGNMENT_TOP if top else VERTICAL_ALIGNMENT_BOTTOM
 l.add_theme_font_size_override("font_size",10)
 l.add_theme_color_override("font_color",Color.WHITE)
 l.add_theme_color_override("font_outline_color",Color("07090e"))
 l.add_theme_constant_override("outline_size",3)
 l.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return l

func state_slot814(key:String,art:String,bad:bool)->Dictionary:
 if states814.has(key): return states814[key]
 var shell=PanelContainer.new()
 var row=debuffs_row814 if bad else buffs_row814
 row.add_child(shell)
 shell.custom_minimum_size=Vector2(34,34)
 shell.mouse_filter=Control.MOUSE_FILTER_PASS
 var style=hud_style(Color(.03,.05,.075,.94),Color("c45c68") if bad else Color("73a8c3"),3)
 style.set_content_margin_all(1)
 shell.add_theme_stylebox_override("panel",style)
 var icon=TextureRect.new(); shell.add_child(icon)
 icon.custom_minimum_size=Vector2(32,32)
 icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 icon.texture=state_art814(art)
 icon.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var stack=state_label814(icon,true)
 var remaining=state_label814(icon,false)
 var slot={"shell":shell,"stack":stack,"remaining":remaining}
 states814[key]=slot
 return slot

func show_state814(active:Dictionary,key:String,art:String,name:String,detail:String,bad:bool,remaining:float,count:String=""):
 if remaining<=0.0 and count.is_empty(): return
 var s=state_slot814(key,art,bad)
 active[key]=true
 s.shell.show()
 s.stack.text=count
 s.remaining.text=("%.1f" % remaining if remaining<2.0 else str(ceili(remaining))+"초") if remaining>0.0 else ""
 s.shell.tooltip_text=name+"\n"+detail+("\n남은 시간: %.1f초"%remaining if remaining>0.0 else "")

func refresh_states814(u:Dictionary):
 if not is_instance_valid(state_row814): return
 if u.dead or shop.visible or score.visible or pause_panel.visible:
  state_row814.hide()
  return
 var active={}
 show_state814(active,"mark939","snow","표식","재사용하면 적중한 대상에게 날아갑니다",false,u.mark_timer)
 if snow_immune985(u):
  show_state814(active,"snowflight985","shield","저지 불가","새로운 피해·방해 효과 면역. 돌진 전에 걸린 지속 피해와 디버프는 유지됩니다.",false,0.,"비행")
 if u.hero==0:
  show_state814(active,"akane_parry","shield","무심","전방 공격 연속 방어 · 첫 투사체 반사 · 완벽한 패링 보호막",false,float(u.get("akane_parry_until812",0.0))-match_time)
  show_state814(active,"akane_q2","attack","혈월참" if akane_q_power831(u) else "월영참 역베기","강화 피해 · 넓은 범위 · 방어력 25% 무시" if akane_q_power831(u) else "2차 베기 가능 · 적중 회복",false,float(u.get("akane_q_until820",0.0))-match_time)
  show_state814(active,"akane_reset","haste","잔영보 강화","무료 재돌진 · 피해 40% 증가 · 기절 없음",false,float(u.get("akane_e_free820",0.0))-match_time)
  show_state814(active,"akane_awake","attack","혈월 각성","공격 속도 증가 · 기력 회복 50% 증가 · 강화 조건 완화 · 처치 +3초 / 피해 관여 +2초 · 최대 15초",false,float(u.get("akane_awake_until820",0.0))-match_time)
 elif u.hero==1:
  show_state814(active,"reload","haste","재장전","E로 빠르게 장전",false,u.get("reload_end",0.0)-match_time)
  show_state814(active,"fan","haste","패닝","초당 %.1f발"%(4.75+.25*skill_rank(u,1)),false,u.get("fan_end",0.0)-match_time)
 elif u.hero==2:
  var window=u.get("bash_until924",0.)-match_time
  var cooldown=u.get("bash_cd924",0.)-match_time
  show_state814(active,"kbash","kbash",passive_meter(u)[2],D.PASSIVES[2],false,maxf(window,cooldown),"강화" if window>0 else ("Q·E" if cooldown<=0 else ""))
 elif u.hero in [4,5,8,11]:
  var cap=3
  var count=int(u.stack)%cap
  show_state814(active,"passive","attack","패시브",D.PASSIVES[u.hero],false,0.0,str(count)+"/"+str(cap))
 if u.shield>0:
  show_state814(active,"shield","shield","보호막","남은 보호막 %.0f"%u.shield,false,float(u.shield_time),str(ceili(u.shield)))
 show_state814(active,"buff","haste","이동 속도 증가","이동 가속 효과",false,float(u.buff))
 show_state814(active,"guard","shield","피해 감소","받는 피해 감소",false,float(u.guard))
 show_state814(active,"fortify","karmor","철갑 돌진","방어력·마법 저항력 +%d"%u.get("armor923",0),false,float(u.fortify))
 show_state814(active,"reflect","shield","반사","받은 피해 일부 반사",false,float(u.reflect_spell))
 show_state814(active,"heal","potion","물약 회복","체력 지속 회복",false,float(u.get("pot_heal89",0.0)))
 show_state814(active,"mana","energy","자원 회복","마나 지속 회복",false,float(u.get("pot_mana89",0.0)))
 show_state814(active,"spellblade","attack","주문 검","다음 기본 공격 강화",false,float(u.get("spellblade76_until",0.0))-match_time)
 show_state814(active,"stasis","shield","정적","행동 불가 · 피해 면역",false,float(u.get("stasis83_until",0.0))-match_time)
 if "charged89" in u.get("v71_effects",[]):
  var charge=int(u.get("charge89",0.0))
  show_state814(active,"charge","energy","폭풍 충전","100 충전 시 강화 평타",false,0.0,str(charge))
 if "phantom821" in u.get("v71_effects",[]):
  show_state814(active,"phantom821","haste","분광 연격","공격 속도 중첩",false,maxf(0.0,float(u.get("phantom_until821",0.0))-match_time),str(int(u.get("phantom_stack821",0)) if float(u.get("phantom_until821",0.0))>match_time else 0)+"/4")
 if "glory821" in u.get("v71_effects",[]): show_state814(active,"glory821","attack","흑왕의 위엄","영구 추가 공격력",false,0.0,"+"+str(int(u.get("glory_count821",0))))
 var inventory=inv(u)
 for i in 6:
  var id=int(inventory[i])
  if id<0: continue
  var spec=item_spec(id)
  var ef=spec[3]
  if not ef in TARGET959: continue
  var left=remaining946(u,i,ef,-1)
  if left<=0.: continue
  var key="timer959_"+str(id)
  var slot=state_slot814(key,"item_"+str(id),false)
  if not slot.has("sweep"):
   var icon=slot.stack.get_parent()
   var sweep=ColorRect.new()
   sweep.mouse_filter=Control.MOUSE_FILTER_IGNORE
   sweep.material=ShaderMaterial.new()
   sweep.material.shader=skill_cooldown_mat832[0].shader
   icon.add_child(sweep)
   icon.move_child(sweep,0)
   sweep.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
   slot.sweep=sweep
   slot.remaining.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
   slot.remaining.add_theme_font_size_override("font_size",13)
  slot.sweep.material.set_shader_parameter("fraction",clampf(left/TARGET959[ef],0.,1.))
  var enemy=units.get(u.get("target",0),{})
  var who=D.HEROES[enemy.hero].name if enemy.get("kind","")=="hero" and not enemy.dead else "마지막 발동 대상"
  show_state814(active,key,"item_"+str(id),spec[0],who+" · 대상별 재사용 대기시간",false,left)
  slot.remaining.text=str(ceili(left))
 if "focus821" in u.get("v71_effects",[]): show_state814(active,"focus821","attack","용맹","스킬 피해 증가",false,float(u.get("focus_until821",0.0))-match_time,str(int(u.get("focus_stack821",0)) if float(u.get("focus_until821",0.0))>match_time else 0)+"/4")
 show_state814(active,"tide822","haste","청해의 축복","공격 속도 증가",false,float(u.get("tide_until822",0.0))-match_time)
 show_state814(active,"ultdrive821","haste","천둥 가동","공격 속도와 이동 속도 증가",false,float(u.get("ultdrive_until821",0.0))-match_time)
 show_state814(active,"shieldcut821","wound","보호막 감소","보호막 획득량 감소",true,float(u.get("shieldcut_until821",0.0))-match_time)
 show_state814(active,"carve821","armor_down","방어력 파쇄","방어력 감소",true,float(u.get("carve_until821",0.0))-match_time,str(int(u.get("carve_stack821",0)) if float(u.get("carve_until821",0.0))>match_time else "") )
 show_state814(active,"mshred821","armor_down","마법 저항력 약화","마법 저항력 감소",true,float(u.get("mshred_until821",0.0))-match_time,str(int(u.get("mshred_stack821",0)) if float(u.get("mshred_until821",0.0))>match_time else ""))
 show_state814(active,"ignite","ignite","점화","지속 피해 및 회복 감소",true,float(u.ignite))
 show_state814(active,"exhaust","exhaust","탈진","가하는 피해 감소",true,float(u.exhaust))
 show_state814(active,"steam972","eye","수증기 · 시야 제한","시야가 2.5로 줄어듭니다. 연막 밖으로 이동하면 해제됩니다.",true,mist_left972(u))
 var left=stun_left969(u)
 var ice=minf(left,u.get("frozen969",0.)-match_time)
 show_state814(active,"shrine980","attack","여명의 축복","적응형 능력치: "+("주문력 +30" if u.get("shrine_stat981","")=="ap" else "공격력 +18"),false,u.get("shrine980",0.)-match_time)
 if u.get("stasis83_until",0.)<=match_time:
  if air_left980(u)>0.: show_state814(active,"air980","stun","공중에 뜸","행동 불가 · 강인함/정화로 해제 불가",true,air_left980(u))
  elif ice>0: show_state814(active,"frozen969","snow","빙결","행동 불가",true,ice)
  else: show_state814(active,"stun","stun","기절","행동 불가",true,left)
 show_state814(active,"root969","slow","속박","이동 불가",true,u.get("root961",0.)-match_time)
 show_state814(active,"erosion969","armor_down","침식","방어력과 마법 저항력 15% 감소",true,u.get("erode961",0.)-match_time)
 show_state814(active,"frost969","snow","동상","이동 속도 40%, 공격 속도 30% 감소",true,u.get("frost961",0.)-match_time)
 show_state814(active,"burn969","ignite","화상","지속 마법 피해",true,u.get("burning969",0.)-match_time)
 show_state814(active,"slow","slow","둔화","이동 속도 감소",true,maxf(u.slow,maxf(u.get("damp961",0.),u.get("iceslow961",0.))-match_time))
 show_state814(active,"wound","wound","치유 감소","받는 회복 감소",true,float(u.get("wound71",0.0))-match_time)
 show_state814(active,"bloodmark","eye","혈월의 낙인","각성한 아카네의 평타에 추가 피해",true,float(u.get("akane_mark_until820",0.0))-match_time)
 show_state814(active,"shadowmark","armor_down","잔영보 표식","사망 시 아카네의 E 초기화",true,float(u.get("akane_e_until820",0.0))-match_time)
 show_state814(active,"akane_bleed831","bleed","잔영보 출혈","0.5초 간격으로 물리 피해",true,float(u.get("akane_bleed_until831",0.0))-match_time)
 show_state814(active,"coldchain986","slow","냉철","공격 속도 15% 감소",true,u.get("coldchain986",0.)-match_time)
 show_state814(active,"capacitor986","shield","과부하 방벽","받는 물리·마법 피해 18% 감소, 이동 속도 20% 감소",false,u.get("capacitor986",0.)-match_time)
 show_state814(active,"jadeguard986","shield","수호의 시간","받는 물리·마법 피해 12% 감소",false,u.get("jadeguard986",0.)-match_time)
 show_state814(active,"compass986","attack","적광","다음 적 챔피언 대상 스킬에 추가 마법 피해",false,u.get("compass_ready986",0.)-match_time)
 show_state814(active,"hornmark986","eye","화음의 인장","다른 적 챔피언의 피해로 인장 폭발",true,u.get("hornmark986",{}).get("until",0.)-match_time)
 for key in states814:
  if not active.has(key): states814[key].shell.hide()
 var has_buff=false
 var has_debuff=false
 for child in buffs_row814.get_children():
  if child.visible: has_buff=true
 for child in debuffs_row814.get_children():
  if child.visible: has_debuff=true
 buffs_row814.visible=has_buff
 debuffs_row814.visible=has_debuff
 state_separator814.visible=has_buff and has_debuff
 state_row814.visible=has_buff or has_debuff

var tips968=preload("res://scripts/skill_tips968.gd").new()
func _ready():
 add_child(tips968)
 tips968.setup(self)
 super._ready()

var relic_score981:HBoxContainer
var relic_labels981=[]

func update_score():
 super.update_score()
 if not is_instance_valid(score_content): return
 if not is_instance_valid(relic_score981) or relic_score981.get_parent()!=score_content:
  relic_score981=HBoxContainer.new(); score_content.add_child(relic_score981)
  score_content.move_child(relic_score981,1)
  relic_score981.alignment=BoxContainer.ALIGNMENT_CENTER
  relic_score981.add_theme_constant_override("separation",15)
  relic_labels981.clear()
  for i in 5:
   var l=label(relic_score981,"",13)
   l.custom_minimum_size.x=140.
   l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
   relic_labels981.append(l)
 relic_score981.visible=not practice_mode87 and relics.size()>=5
 if not relic_score981.visible: return
 var order=[2,0,4,1,3]
 var names=["청측 앞 회복","홍측 앞 회복","청측 뒤 회복","홍측 뒤 회복","여명 수정"]
 for i in mini(relics.size(),5):
  var j=order[i]
  var time=float(relics[j])
  relic_labels981[i].text=names[j]+": "+("생성됨" if time==0. else ("%d초"%ceili(absf(time))))
  relic_labels981[i].modulate=Color("ffe19c") if j==4 else (Color("9ee1b5") if time==0. else Color("b9c4ce"))

func _process(dt):
 super._process(dt)
 for p in relic_pads981: p.visible=playing and not practice_mode87
 refresh_visibility978()
 tips968.tick()
 if not playing or not hud.visible: return
 layout_hud939()
 for id in models:
  if not units.has(id): continue
  var m=models[id]; var u=units[id]
  if m.has("crystal976"): m.crystal976.rotation.y=match_time*.45
  if not m.has("head976") or u.dead: continue
  var target=units.get(u.target,{})
  var active=not target.is_empty() and not target.dead and u.pos.distance_to(target.pos)<=u["range"]+.5 and (not models.has(target.id) or models[target.id].node.visible)
  m.beam976.visible=active
  if active:
   var direction=target.pos-u.pos
   m.head976.rotation.y=lerp_angle(m.head976.rotation.y,atan2(direction.x,direction.z),1.-exp(-dt*15.))
   m.weapon976.rotation.x=lerpf(m.weapon976.rotation.x,atan2(1.85,maxf(direction.length(),.1)),1.-exp(-dt*15.))
   var distance=sqrt(direction.length_squared()+1.85*1.85)
   m.beam976.scale.y=maxf(.01,distance-.75)
   m.beam976.position.z=(distance+.75)*.5

# All detached combat visuals use the same local sight/cover rules as units.
# A projectile entering visible space becomes visible without revealing its origin.
var fade_brush978=-2
func refresh_visibility978():
 if not playing or not units.has(local_id): return
 var u=units[local_id]
 for s in shots:
  if is_instance_valid(s.get("node")): s.node.visible=fx_point978(s.node.position)
 for e in effects:
  if not is_instance_valid(e.get("node")): continue
  e.node.visible=fx_point978(e.node.position) and (not e.has("end978") or fx_point978(e.end978))
 for e in live935:
  if not is_instance_valid(e.get("node")): continue
  e.node.visible=fx_point978(e.node.position,int(e.id))
 for e in visuals961:
  if not is_instance_valid(e.get("node")): continue
  e.node.visible=fx_point978(e.node.position,int(e.id) if e.k in [3,19] else 0)
 for e in steam972:
  if is_instance_valid(e.node): e.node.visible=fx_point978(e.p)
 for e in akane_trails814:
  if not is_instance_valid(e.get("node")): continue
  e.node.visible=fx_point978(e.node.position,int(e.follow))
 for e in v71_floaters:
  if is_instance_valid(e.node): e.node.visible=fx_point978(e.node.position)
 for e in procs917:
  if is_instance_valid(e.node): e.node.visible=fx_point978(e.node.position,int(e.id))
 # Imported death poses cannot briefly reappear at a concealed death position.
 for id in models:
  if not units.has(id): continue
  var m=models[id]
  var v=units[id]
  if v.kind=="hero":
   if v.get("shrine980",0.)>match_time and not m.has("shrine_ring981"):
    m.shrine_ring981=V.ring(m.node,Vector3(0,.16,0),.88,Color("ffcb63"),.045)
   if m.has("shrine_ring981"): m.shrine_ring981.visible=not v.dead and v.get("shrine980",0.)>match_time
   if not v.dead and air_left980(v)>0.:
    var duration=maxf(.05,float(v.air_end980-v.get("air_start980",match_time)))
    var progress=clampf(1.-air_left980(v)/duration,0.,1.)
    m.node.position.y=sin(PI*progress)*1.15
    m.air980=true
   elif m.get("air980",false):
    if not v.has("snow_flight935"): m.node.position.y=0.
    m.air980=false
   var size=float(v.get("size979",1.))
   m.node.scale=Vector3.ONE*size
   if m.has("bar_pivot"): m.bar_pivot.scale=Vector3.ONE/size
   var charge=float(u.get("heart_ready979_"+str(id),0.))
   var show_charge=not u.dead and not v.dead and v.team!=u.team and "pulse951" in u.get("v71_effects",[]) and charge>0. and local_sees972(v)
   if show_charge and not m.has("heart979"):
    m.heart979=V.ring(m.node,Vector3(0,.12,0),.93,Color("a24a51"),.025)
    m.heart979_full=V.ring(m.node,Vector3(0,.13,0),1.06,Color("ffc676"),.045)
   if m.has("heart979"):
    m.heart979.visible=show_charge
    m.heart979.scale=Vector3.ONE*(.64+.36*clampf(charge/3.,0.,1.))
    m.heart979_full.visible=show_charge and charge>=2.9999
  if units[id].dead and m.node.visible and not fx_point978(units[id].pos): m.node.hide()
  if m.has("fx923"):
   for key in ["warning","surge","nova","spark"]:
    if m.fx923.has(key):
     var n=m.fx923[key]
     if n.visible and not fx_point978(n.global_position): n.hide()
 var inside=brush_index(u.pos) if not u.dead and not ended else -1
 if inside!=fade_brush978:
  fade_brush978=inside
  for i in brush_models.size():
   var grass=brush_models[i].get_node_or_null("Cover978")
   if not is_instance_valid(grass): continue
   if not grass.has_meta("solid978"):
    var orig=grass.material_override
    grass.set_meta("solid978",orig)
    grass.set_meta("ghost978",faded978(orig,.25))
   grass.material_override=grass.get_meta("ghost978") if i==inside else grass.get_meta("solid978")

func layout_hud939():
 var top=compact939.offset_top-3.
 for rb in rank_buttons:
  if rb.visible:
   top-=21.
   break
 if state_row814.offset_bottom!=top:
  state_row814.offset_top=top-34.
  state_row814.offset_bottom=top
 if cast_bar75.visible:
  var bottom=top-(37. if state_row814.visible else 0.)
  if cast_bar75.offset_bottom!=bottom:
   cast_bar75.offset_top=bottom-22.
   cast_bar75.offset_bottom=bottom

func update_hud():
 super.update_hud()
 if not units.has(local_id): return
 var u=units[local_id]
 refresh_ammo_hud990(u)
 refresh_skill_overlay832(u)
 refresh_states814(u)
 refresh_augment976(u)
 tips968.capture()

func make_model(u:Dictionary)->Dictionary:
 if u.kind=="shrine":
  var n=Node3D.new(); world.add_child(n); n.position=u.pos
  var body=V.pivot(n,Vector3.ZERO)
  var crystal=V.pivot(body,Vector3(0,.48,0))
  V.cylinder(crystal,Vector3(0,.52,0),.47,.045,1.04,Color("ffc842"),.7,6)
  V.cylinder(crystal,Vector3(0,1.23,0),.025,.47,.39,Color("fff09b"),.9,6)
  for j in 4:
   var d=Vector3.RIGHT.rotated(Vector3.UP,TAU*j/4.)
   V.segment(body,d*.95+Vector3.UP*.32,d*.69+Vector3.UP*.77,.115,.038,Color("d7aa4f"),.22,6)
  var p=V.pivot(n,Vector3(0,2.30,0))
  var bg=V.box(p,Vector3.ZERO,Vector3(1.86,.18,.035),Color("222531"))
  var bar=V.box(p,Vector3(0,0,.04),Vector3(1.78,.13,.035),Color("ffcf56"),.45)
  for x in [-.297,.297]: overlay_material(V.box(p,Vector3(x,0,.07),Vector3(.028,.14,.025),Color("28242a")))
  overlay_material(bg); overlay_material(bar)
  var name=Label3D.new(); p.add_child(name); name.position=Vector3(0,.24,.06); name.text="여명 수정"; name.font=korean_font; name.font_size=30; name.pixel_size=.008; name.no_depth_test=true
  return {"node":n,"body":body,"bar_pivot":p,"bar":bar,"bar_width":1.78,"crystal976":crystal}
 var m=super.make_model(u)
 if u.kind=="hero" and u.hero>=2 and not u.get("practice_dummy87",false): preload("res://scripts/roster921.gd").install(m,u.hero)
 if u.kind=="hero" and u.hero==1 and not u.get("practice_dummy87",false): preload("res://scripts/kane_model912.gd").install(m)
 if u.kind=="hero" and u.hero==0 and not u.get("practice_dummy87",false):
  AKANE_RIG836.install836(m)
 if u.kind!="hero":
  preload("res://scripts/world976.gd").model(m,u,team_color(u.team))
  return m
 if u.hero==1 and not u.get("practice_dummy87",false): install_ammo990(m,u)
 if u.hero==0 and not u.get("practice_dummy87",false):
  var aura=V.ring(m.node,Vector3(0,.16,0),1.0,Color("ff355d"),.055)
  aura.hide()
  m.akane_aura820=aura
  var focus=V.ring(m.node,Vector3(0,.32,0),.76,Color("ffc6de"),.035)
  focus.hide()
  m.akane_focus820=focus
 return m

func update_unit_bars(m:Dictionary,u:Dictionary):
 super.update_unit_bars(m,u)
 if u.kind!="hero": return
 if m.has("ammo_icons990"):
  m.passive_bg.hide()
  m.passive_meter.hide()
  var count=ammo_count990(u)
  for i in 6:
   var tex=ammo_icon990(i<count)
   if m.ammo_icons990[i].texture!=tex: m.ammo_icons990[i].texture=tex
 update_cc969(m,u)
 if m.has("akane_aura820"):
  m.akane_aura820.visible=not u.dead and akane_awake820(u)
  m.akane_aura820.scale=Vector3.ONE*(1.0+.08*sin(match_time*8.0))
  m.akane_focus820.visible=not u.dead and (akane_q_power831(u) or float(u.get("akane_e_free820",0.0))>match_time)
 if u.hero==0 and m.has("resource"):
  var mat:StandardMaterial3D=m.resource.material_override
  if mat.albedo_color!=Color("e3bd53"):
   var copy=mat.duplicate()
   copy.albedo_color=Color("e3bd53")
   m.resource.material_override=copy

func clear_match():
 fade_brush978=-2
 if is_instance_valid(augment_panel976): augment_panel976.hide(); augment_button976.hide()
 if is_instance_valid(state_row814): state_row814.hide()
 super.clear_match()

# Replace the legacy whole-arm swing for Akane with the dedicated skeletal rig.
# Runs after the inherited visual and fog updates, without changing simulation.
func animate_akane_pose814(dt:float):
 animate_kane912(dt)
 animate_kairon923(dt)
 for u in units.values():
  if u.kind!="hero" or u.hero!=0 or not models.has(u.id): continue
  var m:Dictionary=models[u.id]
  if not m.has("rig836"): continue
  if not u.dead:
   if float(m.rig_death836)>=0.0:
    m.rig836.reset_bone_poses()
    m.rig_death836=-1.0
    m.bar_pivot.show()
    for child in m.get("rig_death_hidden836",[]):
     if is_instance_valid(child): child.show()
    m.rig_death_hidden836=[]
   m.rig_visible836=m.node.visible
   if m.node.visible:
    AKANE_RIG836.pose836(m,u,match_time,dt)
    AKANE_MESH837.update837(m,float(brush_alpha.get(u.id,1.0)))
   continue
  # A short visual-only death motion is shown only if the unit was visible.
  if bool(m.rig_visible836):
   m.rig_visible836=false
   m.rig_death836=0.0
   m.rig_death_hidden836=[]
   for child in m.node.get_children():
    if child!=m.body and child is Node3D and child.visible:
     m.rig_death_hidden836.append(child)
     child.hide()
  if float(m.rig_death836)<0.0: continue
  m.rig_death836=float(m.rig_death836)+dt
  if float(m.rig_death836)<.70:
   m.node.show()
   m.bar_pivot.hide()
   AKANE_RIG836.pose836(m,u,match_time,dt,float(m.rig_death836)/.70)
   AKANE_MESH837.update837(m,1.0)
  else:
   m.node.hide()

func stun_left969(u):
 return maxf(0.,u.stun-maxf(0.,match_time-u.get("stamp932",match_time)))

# Attach to the existing bar so fog, camera rotation and death visibility stay shared.
func update_cc969(m,u):
 var lock=u.get("stasis83_until",0.)-match_time
 var stun=stun_left969(u)
 var ice=minf(stun,u.get("frozen969",0.)-match_time)
 var root=u.get("root961",0.)-match_time
 var text=""
 var left=0.
 var span=1.
 var tint=Color.WHITE
 if lock>0:
  text="정적"
  left=lock
  span=2.
  tint=Color("ffe594")
 elif air_left980(u)>0.:
  text="공중에 뜸"
  left=air_left980(u)
  span=.85
  tint=Color("f9d89b")
 elif ice>0:
  text="빙결"
  left=ice
  span=1.2
  tint=Color("97efff")
 elif stun>0:
  text="기절"
  left=stun
  span=u.get("span969",stun)
  tint=Color("e5c4ff")
 elif root>0:
  text="속박"
  left=root
  span=.8
  tint=Color("afffe1")
 var nameplate=m.name_label
 if text=="":
  if m.has("cc_track969"): m.cc_track969.hide()
  nameplate.text=D.HEROES[u.hero].name
  nameplate.position.y=.31
 else:
  if not m.has("cc_track969"):
   var bg=V.box(m.bar_pivot,Vector3(0,.175,.095),Vector3(m.bar_width+.04,.1,.01),Color("081120"))
   var fill=V.box(bg,Vector3(0,0,.02),Vector3(m.bar_width,.06,.01),Color.WHITE)
   overlay_material(bg)
   bg.material_override.render_priority=105
   fill.material_override.render_priority=106
   m.cc_track969=bg
   m.cc_fill969=fill
  nameplate.text=text
  nameplate.position.y=.402
  var fraction=clampf(left/maxf(.001,span),.001,1.)
  m.cc_track969.show()
  m.cc_fill969.scale.x=fraction
  m.cc_fill969.position.x=(fraction-1.)*m.bar_width*.5
 nameplate.modulate=tint
 var slow=u.slow>0 or maxf(u.get("damp961",0.),maxf(u.get("iceslow961",0.),u.get("frost961",0.)))>match_time
 motes969(m,"slow969",slow,Color("79ccff"),.37,-.86)
 motes969(m,"fire969",u.ignite>0 or u.get("burning969",0.)>match_time,Color("ff8c33"),.45,1.8)
 motes969(m,"blood969",u.get("akane_bleed_until831",0.)>match_time,Color("ec2148"),1.1,-2.1)

func motes969(m,key,on,tint,y,speed):
 if not m.has(key):
  if not on: return
  var fx=CPUParticles3D.new()
  fx.emitting=false
  fx.amount=14
  fx.lifetime=.38
  fx.local_coords=true
  fx.position.y=y
  fx.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE_SURFACE
  fx.emission_sphere_radius=.43
  fx.direction=Vector3.UP*signf(speed)
  fx.spread=18.
  fx.gravity=Vector3.ZERO
  fx.initial_velocity_min=absf(speed)*.7
  fx.initial_velocity_max=absf(speed)
  fx.scale_amount_min=.55
  fx.scale_amount_max=1.
  fx.color_ramp=Gradient.new()
  fx.color_ramp.colors=PackedColorArray([tint,Color(tint,0.)])
  var mat=StandardMaterial3D.new()
  mat.vertex_color_use_as_albedo=true
  mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  mat.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
  mat.billboard_keep_scale=true
  var quad=QuadMesh.new()
  quad.size=Vector2(.048,.16)
  quad.material=mat
  fx.mesh=quad
  fx.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  m.node.add_child(fx)
  m[key]=fx
 var effect=m[key]
 effect.visible=on
 if effect.emitting!=on: effect.emitting=on

# Only the primary basic attack, not spells, splash or item procs, can
# remove a crystal segment. Ranged attacks count at impact, not at launch.
func basic_attack(u:Dictionary,v:Dictionary):
 # Also guard direct attacks from passives, practice code or a displaced
 # attacker. Already-launched projectiles can resolve normally.
 if v.kind=="tower" and not v.get("inhibitor",false) and not v.get("fountain",false) and v["range"]>0. and u.pos.distance_to(v.pos)>attack_distance(u,v)+.02:return
 if snow_immune985(v) and u.kind!="tower":
  u.atk=maxf(u.atk,.15)
  return
 if v.kind!="shrine":
  super.basic_attack(u,v)
  return
 if u.kind!="hero" or v.dead: return
 var before=shots.size()
 shrine_basic_src981=u.id if u["range"]<=3. else 0
 super.basic_attack(u,v)
 shrine_basic_src981=0
 for i in range(before,shots.size()):
  if shots[i].target==v.id:
   shots[i].shrine_basic981=true
   break

func damage(id:int,src:int,raw:float,dtype:String):
 var v=units.get(id,{})
 var a=units.get(src,{})
 if v.get("kind")=="shrine":
  if src==shrine_basic_src981 and raw>0.:
   shrine_basic_src981=0
   shrine_hit981(v,a)
  return
 if v.is_empty() or snow_immune985(v): return
 var before=float(v.hp)+float(v.shield)
 super.damage(id,src,raw,dtype)
 if raw>0. and not v.dead and float(v.hp)+float(v.shield)<before-.001:
  hit_reveal981(v,a)

func radius(u:Dictionary)->float:
 if u.kind=="shrine": return .75
 return super.radius(u)

# Resolve before the reward, streak, item and on-kill handlers run.
func kill(v:Dictionary,src:int):
 if v.kind=="shrine": return
 if not v.dead and v.kind=="hero" and not v.get("practice_dummy87",false):
  var recent=[]
  for id in v.get("hits975",{}):
   if match_time-v.hits975[id]<=10. and units.has(id) and units[id].team!=v.team: recent.append(id)
  var killer=units.get(src,{})
  if killer.get("kind")!="hero" or killer.team==v.team:
   var last=v.get("latest975",0)
   src=last if last in recent else 0
  recent.erase(src)
  v.assist975=recent if src!=0 else []
  v.erase("hits975")
  v.erase("latest975")
 super.kill(v,src)

func build_world():
 super.build_world()
 portal_rims.clear(); portal_crystals.clear()
 for i in range(portals.size()):
  var p=portals[i]
  for n in p.get_children():
   if n is Node3D: n.hide()
  var parts=preload("res://scripts/world976.gd").portal(p,team_color(i))
  portal_rims.append(parts[0]); portal_crystals.append(parts[1])

const AUGMENT_NAMES976=["Q · 집중","W · 수호","E · 기동","R · 각성"]
const AUGMENT_DESC976=["Q 재사용 대기시간 6% 감소 / 등급","W 시전 시 최대 체력 2.5% 보호막 / 등급 (2초, 8초 재발동 제한)","E 시전 시 이동속도 30% 증가 (등급당 0.5초, 8초 재발동 제한)","R 재사용 대기시간 8% 감소 / 등급"]
var augment_button976:Button
var augment_panel976:PanelContainer
var augment_rows976=[]
var augment_info976:Label
func augment_cost976(u):
 return 1500+int(u.get("augment_n976",0))*600

func augment_allowed976(u,i):
 if i<0 or i>=4 or u.kind!="hero" or u.level<16 or match_time<900. or not shop_allowed(u): return false
 if skill_rank(u,i)<1 or int(u.get("augment_n976",0))>=3 or int(u.get("augment976",[0,0,0,0])[i])>=2: return false
 if u.gold<augment_cost976(u): return false
 for item in inv(u):
  if item<0 or item_tier89(item)<2 or item_tier89(item)==4: return false
 return true

func apply_action(u:Dictionary,kind:String,value):
 if kind=="augment976":
  if not value is int or not augment_allowed976(u,value): return
  u.gold-=augment_cost976(u)
  var ranks=u.get("augment976",[0,0,0,0]).duplicate()
  ranks[value]+=1
  u.augment976=ranks
  u.augment_n976=int(u.get("augment_n976",0))+1
  item_flash917(u,"glory821")
  return
 super.apply_action(u,kind,value)

func on_cast961(u,i):
 super.on_cast961(u,i)
 if u.kind!="hero" or i<0 or i>=4: return
 var rank=int(u.get("augment976",[0,0,0,0])[i])
 if rank<=0: return
 match i:
  0: u.cd[0]*=1.-.06*rank
  1:
   if ready76(u,"augw976",8.):
    u.shield=maxf(u.shield,u.maxhp*.025*rank)
    u.shield_time=maxf(u.shield_time,2.)
  2:
   if ready76(u,"auge976",8.): u.buff=maxf(u.buff,.5*rank)
  3: u.cd[3]*=1.-.08*rank

func build_augment976():
 augment_button976=Button.new()
 hud.add_child(augment_button976)
 augment_button976.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
 augment_button976.offset_left=345; augment_button976.offset_right=465
 augment_button976.offset_top=-146; augment_button976.offset_bottom=-115
 augment_button976.text="스킬 강화"
 augment_button976.pressed.connect(func():augment_panel976.visible=not augment_panel976.visible)
 augment_button976.hide()
 augment_panel976=PanelContainer.new()
 hud.add_child(augment_panel976)
 augment_panel976.set_anchors_preset(Control.PRESET_CENTER)
 augment_panel976.offset_left=-236; augment_panel976.offset_right=236
 augment_panel976.offset_top=-205; augment_panel976.offset_bottom=205
 augment_panel976.add_theme_stylebox_override("panel",hud_style(Color("122131"),Color("bd9b62"),8))
 var box=VBoxContainer.new(); augment_panel976.add_child(box)
 var header=HBoxContainer.new(); box.add_child(header)
 var title=Label.new(); header.add_child(title); title.text="스킬 강화"; title.add_theme_font_size_override("font_size",19); title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 var close=Button.new(); header.add_child(close); close.text="닫기"; close.pressed.connect(augment_panel976.hide)
 augment_info976=Label.new(); box.add_child(augment_info976); augment_info976.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 for i in 4:
  var b=Button.new(); box.add_child(b); b.custom_minimum_size.y=63; b.pressed.connect(func():send_action("augment976",i)); augment_rows976.append(b)
 augment_panel976.hide()

func refresh_augment976(u):
 if not is_instance_valid(augment_button976): return
 augment_button976.visible=playing and not ended and match_time>=900. and u.level>=16
 if not augment_button976.visible: augment_panel976.hide(); return
 if not augment_panel976.visible: return
 augment_info976.text="강화 %d / 3 · %d G\n16레벨 · 15분 이후 · 완성 장비 6개 · 상점 이용 가능 상태"%[u.get("augment_n976",0),augment_cost976(u)]
 for i in 4:
  var b=augment_rows976[i]
  b.icon=ability_icon(u.hero,i)
  b.add_theme_constant_override("icon_max_width",38)
  b.text=AUGMENT_NAMES976[i]+"  %d/2\n"%u.get("augment976",[0,0,0,0])[i]+AUGMENT_DESC976[i]
  b.disabled=not augment_allowed976(u,i)

func bot_shop(u:Dictionary):
 super.bot_shop(u)
 if u.owner==0:
  var order=[1,2,0,3] if u.get("role951","") in ["탱커","전사","서포터"] else ([2,0,3,1] if u.get("role951","")=="원거리 딜러" else [0,3,2,1])
  for i in order:
   if augment_allowed976(u,i):
    apply_action(u,"augment976",i)
    break
