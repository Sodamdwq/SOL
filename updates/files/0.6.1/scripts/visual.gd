extends RefCounted

static var material_cache = {}

static func mat(c: Color, glow: float = 0.0) -> StandardMaterial3D:
	var key=str(c)+str(glow)
	if material_cache.has(key): return material_cache[key]
	var m = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.84
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	if glow > 0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = glow
	if c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material_cache[key]=m
	return m

static func shape(parent: Node3D, mesh: Mesh, p: Vector3, c: Color, glow: float = 0.0) -> MeshInstance3D:
	var n = MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = mat(c,glow)
	parent.add_child(n)
	n.position = p
	return n

static func box(parent: Node3D, p: Vector3, s: Vector3, c: Color, glow: float = 0.0) -> MeshInstance3D:
	var m = BoxMesh.new()
	m.size = s
	return shape(parent,m,p,c,glow)

static func ball(parent: Node3D, p: Vector3, s: Vector3, c: Color, glow: float = 0.0) -> MeshInstance3D:
	var m = SphereMesh.new()
	m.radius = 0.5
	m.height = 1.0
	m.radial_segments = 12
	m.rings = 6
	var n = shape(parent,m,p,c,glow)
	n.scale = s
	return n

static func cylinder(parent: Node3D,p: Vector3, r1: float,r2: float,h: float,c: Color,glow: float = 0.0, sides: int = 10) -> MeshInstance3D:
	var m = CylinderMesh.new()
	m.top_radius = r1
	m.bottom_radius = r2
	m.height = h
	m.radial_segments = sides
	return shape(parent,m,p,c,glow)

static func ring(parent: Node3D,p: Vector3,r: float,c: Color, thickness: float = 0.045) -> MeshInstance3D:
	var m = TorusMesh.new()
	m.inner_radius = maxf(0.01,r-thickness)
	m.outer_radius = r+thickness
	m.rings = 32
	m.ring_segments = 6
	return shape(parent,m,p,c,0.35)

static func pivot(parent: Node3D,p: Vector3) -> Node3D:
	var n = Node3D.new()
	parent.add_child(n)
	n.position = p
	return n

# Sculpted low-poly mesh profiles, with smooth normals and layered anime silhouettes.
static func profile(parent: Node3D,p: Vector3,rows: Array,c: Color,sides: int=12,glow: float=0.0) -> MeshInstance3D:
	var st=SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(rows.size()-1):
		for i in range(sides):
			var a=TAU*i/sides; var b=TAU*(i+1)/sides
			var r=rows[j]; var q=rows[j+1]
			var v0=Vector3(cos(a)*r[1],r[0],sin(a)*r[2]); var v1=Vector3(cos(b)*r[1],r[0],sin(b)*r[2]); var v2=Vector3(cos(a)*q[1],q[0],sin(a)*q[2]); var v3=Vector3(cos(b)*q[1],q[0],sin(b)*q[2])
			for v in [v0,v1,v2,v1,v3,v2]: st.add_vertex(v)
	st.generate_normals()
	return shape(parent,st.commit(),p,c,glow)

static func segment(parent:Node3D,a:Vector3,b:Vector3,r1:float,r2:float,c:Color,glow:float=0.0,sides:int=10) -> MeshInstance3D:
	var d=b-a; var m=cylinder(parent,(a+b)/2,r2,r1,d.length(),c,glow,sides)
	m.quaternion=Quaternion(Vector3.UP,d.normalized())
	return m

static func sword(parent:Node3D,p:Vector3,length:float,width:float,c:Color,energy:bool=false) -> Node3D:
	var blade=pivot(parent,p); blade.rotation.x=-1.14; blade.rotation.z=-0.22
	cylinder(blade,Vector3(0,0.14,0),width*0.36,width*0.36,0.35,Color("242636"),0,8)
	for i in range(4): cylinder(blade,Vector3(0,0.015+i*0.085,0),width*0.39,width*0.39,0.025,Color("aa8b61"),0,8)
	box(blade,Vector3(0,0.33,0),Vector3(width*2.2,0.07,0.16),Color("d4b278"))
	profile(blade,Vector3(0,0.37,0),[[0,width*0.5,0.048],[length*0.8,width*0.48,0.038],[length,0.002,0.002]],c,4,0.65 if energy else 0.12)
	return blade

static func hero(parent: Node3D, h: Dictionary, team: Color) -> Dictionary:
	var body = pivot(parent,Vector3.ZERO)
	var cloth: Color=h.color.darkened(0.09); var hair: Color=h.hair
	var dark=Color("202638"); var skin=Color("f3cbb5"); var metal=Color("c5d2e4"); var trim=Color("d6b17a")
	var female=h.name in ["아카네","엘리스","세라","아이리스","픽셀"]
	var heavy=h.weapon in ["shield","robot","greatsword"]
	var robot=h.weapon=="robot"; var tech=h.weapon in ["robot","cyber","rifle","drone"]
	var shoulders=0.39 if heavy else (0.31 if female else 0.35)
	var torso_width=0.33 if heavy else (0.24 if female else 0.28)
	var leg_x=0.16 if female else 0.19
	var left=pivot(body,Vector3(-leg_x,0.96,0)); var right=pivot(body,Vector3(leg_x,0.96,0))
	for leg in [left,right]:
		profile(leg,Vector3.ZERO,[[-0.66,0.102,0.11],[-0.43,0.125,0.13],[-0.24,0.12,0.14],[0,0.15 if heavy else 0.12,0.14]],dark)
		profile(leg,Vector3.ZERO,[[-0.86,0.12,0.14],[-0.69,0.14,0.14],[-0.36,0.13,0.115]],cloth.darkened(0.32))
		ball(leg,Vector3(0,-0.77,0.12),Vector3(0.29,0.19,0.40),dark)
		ball(leg,Vector3(0,-0.37,0.12),Vector3(0.22,0.24,0.12),metal if heavy else cloth.lightened(0.2))
		cylinder(leg,Vector3(0,-0.51,0),0.135,0.135,0.035,trim,0,10)
	profile(body,Vector3.ZERO,[[0.88,torso_width*0.84,0.19],[1.04,torso_width*0.83,0.17],[1.27,torso_width*0.72,0.17],[1.48,torso_width,0.19],[1.56,shoulders*0.72,0.15],[1.62,0.12,0.105]],cloth)
	profile(body,Vector3.ZERO,[[0.91,torso_width*0.92,0.20],[1.00,torso_width*0.91,0.20]],dark)
	box(body,Vector3(0,0.96,0.21),Vector3(0.16,0.10,0.06),trim)
	if heavy or tech:
		for x in [-1,1]:
			var plate=ball(body,Vector3(x*torso_width*0.47,1.43,0.16),Vector3(torso_width,0.30,0.14),metal if heavy else cloth.lightened(0.28))
			plate.rotation.z=-x*0.16
		ball(body,Vector3(0,1.38,0.23),Vector3(0.17,0.23,0.09),cloth.lightened(0.55),0.9 if tech else 0.1)
	else:
		for sign_x in [-1,1]:
			segment(body,Vector3(sign_x*0.09,1.04,0.185),Vector3(sign_x*0.23,1.51,0.16),0.019,0.018,trim)
		ball(body,Vector3(0,1.34,0.19),Vector3(0.12,0.17,0.06),trim)
	# Layered coat, skirt or armoured hip flaps.
	var longcoat=h.weapon in ["katana","staff","scythe","greatsword","guns"]
	var cape=pivot(body,Vector3(0,1.48,-0.15))
	if longcoat:
		for sign_x in [-1,1]:
			var flap=profile(body,Vector3(sign_x*0.15,0,0),[[0.42 if h.weapon in ["staff","scythe"] else 0.62,0.19,0.11],[0.80,0.15,0.17],[0.99,0.12,0.16]],cloth.darkened(0.14),8)
			flap.rotation.z=sign_x*0.13
		var back=profile(cape,Vector3(0,-0.1,-0.10),[[-0.86,0.34,0.055],[-0.35,0.27,0.045],[0,0.21,0.04]],cloth.darkened(0.27),8); back.rotation.x=-0.13
	else:
		for sign_x in [-1,1]: ball(body,Vector3(sign_x*0.22,0.89,0.02),Vector3(0.25,0.33,0.28),metal if heavy else cloth.darkened(0.2))
	cylinder(body,Vector3(0,1.65,0),0.095,0.12,0.18,skin if not robot else dark)
	if robot:
		profile(body,Vector3(0,1.68,0),[[0,0.13,0.12],[0.10,0.23,0.19],[0.43,0.21,0.19],[0.50,0.12,0.14]],dark,8)
		box(body,Vector3(0,1.98,0.18),Vector3(0.35,0.10,0.055),cloth.lightened(0.55),1.0)
		for x in [-1,1]: box(body,Vector3(x*0.22,1.93,0),Vector3(0.10,0.30,0.25),metal)
	else:
		# Shaped chin, cheeks, forehead and separate sculpted hair locks.
		profile(body,Vector3(0,1.68,0),[[0,0.06,0.08],[0.08,0.15,0.135],[0.22,0.205,0.18],[0.36,0.207,0.175],[0.49,0.145,0.13],[0.54,0.01,0.01]],skin,16)
		ball(body,Vector3(0,2.08,-0.06),Vector3(0.47,0.39,0.43),hair)
		for j in range(5):
			var x=(j-2)*0.083; var down=0.16+0.04*cos(j*2.0)
			segment(body,Vector3(x*0.8,2.16,0.13),Vector3(x+0.035,2.02-down*0.40,0.187),0.095,0.012,hair,0,7)
		for sign_x in [-1,1]:
			ball(body,Vector3(sign_x*0.20,1.90,-0.035),Vector3(0.14,0.34,0.22),hair)
			if female or h.weapon=="scythe":
				segment(body,Vector3(sign_x*0.18,2.07,-0.08),Vector3(sign_x*0.25,1.46,-0.14),0.12,0.02,hair,0,8)
			var eye=ball(body,Vector3(sign_x*0.089,1.935,0.169),Vector3(0.108,0.071,0.032),Color("fff1e8"))
			eye.rotation.z=sign_x*0.10
			ball(body,Vector3(sign_x*0.089,1.935,0.188),Vector3(0.052,0.064,0.012),cloth.darkened(0.35))
			ball(body,Vector3(sign_x*0.08,1.952,0.197),Vector3(0.018,0.018,0.009),Color.WHITE)
			segment(body,Vector3(sign_x*0.045,1.99,0.17),Vector3(sign_x*0.13,2.0,0.167),0.011,0.009,hair.darkened(0.5),0,6)
		ball(body,Vector3(0,1.875,0.185),Vector3(0.042,0.056,0.045),skin.lightened(0.04))
		ball(body,Vector3(0,1.82,0.15),Vector3(0.06,0.014,0.026),Color("ad7975"))
		if h.weapon in ["daggers","cyber"]:
			profile(body,Vector3.ZERO,[[1.72,0.14,0.12],[1.82,0.20,0.18],[1.9,0.20,0.18]],dark,12)
		if h.weapon in ["staff","scythe"]:
			var crown=ring(body,Vector3(0,2.23,0),0.25,trim,0.023); crown.rotation.z=0.13
		if h.weapon=="guns":
			cylinder(body,Vector3(0,2.16,0),0.37,0.37,0.055,dark,0,20); cylinder(body,Vector3(0,2.25,0),0.20,0.26,0.19,cloth.darkened(0.48),0,12)
		if h.weapon in ["rifle","drone","cyber"]:
			box(body,Vector3(0,2.035,0.19),Vector3(0.35,0.065,0.07),dark); box(body,Vector3(0,2.035,0.23),Vector3(0.31,0.028,0.03),cloth.lightened(0.4),0.7)
	var arm_l=pivot(body,Vector3(-shoulders,1.48,0)); var arm_r=pivot(body,Vector3(shoulders,1.48,0))
	arm_l.rotation.z=-0.12; arm_r.rotation.z=0.14
	for arm in [arm_l,arm_r]:
		ball(arm,Vector3.ZERO,Vector3(0.35 if heavy else 0.24,0.28,0.33 if heavy else 0.25),metal if heavy else cloth.lightened(0.16))
		profile(arm,Vector3.ZERO,[[-0.45,0.083,0.09],[-0.25,0.105,0.10],[-0.08,0.12,0.11],[0,0.13,0.13]],cloth.darkened(0.16))
		profile(arm,Vector3.ZERO,[[-0.51,0.1,0.10],[-0.26,0.12,0.115]],metal if heavy else dark)
		ball(arm,Vector3(0,-0.52,0),Vector3(0.17,0.19,0.17),dark if robot else skin)
	match h.weapon:
		"katana","daggers","greatsword","cyber":
			var length=1.25 if h.weapon=="greatsword" else (0.49 if h.weapon=="daggers" else 0.96)
			sword(arm_r,Vector3(0,-0.49,0.07),length,0.26 if h.weapon=="greatsword" else 0.13,cloth.lightened(0.6) if h.weapon=="cyber" else metal,h.weapon=="cyber")
			if h.weapon in ["daggers","cyber"]: sword(arm_l,Vector3(0,-0.49,0.07),0.48,0.12,metal,h.weapon=="cyber")
		"guns","rifle":
			for arm in ([arm_r] if h.weapon=="rifle" else [arm_l,arm_r]):
				var long=1.10 if h.weapon=="rifle" else 0.46
				box(arm,Vector3(0,-0.48,long*0.34),Vector3(0.17,0.15,long),dark)
				box(arm,Vector3(0,-0.44,long*0.38),Vector3(0.13,0.12,long*0.78),metal)
				segment(arm,Vector3(0,-0.47,long*0.60),Vector3(0,-0.47,long*1.04),0.048,0.037,cloth.lightened(0.4),0.3)
				box(arm,Vector3(0,-0.58,0.04),Vector3(0.12,0.21,0.14),dark)
		"shield":
			var sh=profile(arm_l,Vector3(0,-0.35,0.27),[[-0.48,0.01,0.025],[-0.23,0.31,0.07],[0.32,0.36,0.08],[0.42,0.26,0.05]],metal,6)
			profile(arm_l,Vector3(0,-0.35,0.34),[[-0.37,0.01,0.02],[-0.19,0.24,0.035],[0.27,0.27,0.04],[0.34,0.19,0.02]],cloth,6)
			ball(arm_l,Vector3(0,-0.23,0.42),Vector3(0.23,0.27,0.1),trim)
			segment(arm_r,Vector3(0,-0.16,0.10),Vector3(0,-0.89,0.18),0.055,0.055,dark); ball(arm_r,Vector3(0,-0.85,0.17),Vector3(0.40,0.38,0.38),metal)
		"staff","scythe":
			segment(arm_r,Vector3(0,-1.12,0.14),Vector3(0,0.72,0.14),0.047,0.041,dark)
			var orb=profile(arm_r,Vector3(0,0.79,0.14),[[-0.21,0.01,0.01],[0,0.17,0.17],[0.25,0.01,0.01]],cloth.lightened(0.5),6,0.95)
			if h.weapon=="scythe":
				segment(arm_r,Vector3(0,0.75,0.14),Vector3(0,0.63,0.63),0.14,0.08,metal); segment(arm_r,Vector3(0,0.63,0.63),Vector3(0,0.28,0.89),0.08,0.005,cloth.lightened(0.35),0.4)
			else:
				var halo=ring(arm_r,Vector3(0,0.79,0.14),0.24,trim,0.025); halo.rotation.x=PI/2
		"robot":
			for arm in [arm_l,arm_r]:
				ball(arm,Vector3(0,-0.47,0),Vector3(0.38,0.42,0.38),metal); box(arm,Vector3(0,-0.42,0.19),Vector3(0.19,0.17,0.06),cloth,0.8)
		"drone":
			for x in [-0.67,0.67]:
				ball(body,Vector3(x,1.42,-0.12),Vector3(0.34,0.23,0.34),dark); ball(body,Vector3(x,1.42,0.05),Vector3(0.18,0.13,0.09),cloth,1.0)
				cylinder(body,Vector3(x,1.58,-0.12),0.25,0.25,0.035,metal,0,8)
	var select_ring=ring(parent,Vector3(0,0.045,0),0.59,team,0.037)
	return {"body":body,"legs":[left,right],"arms":[arm_l,arm_r],"ring":select_ring,"cape":cape}

static func minion(parent: Node3D, kind: String, team: Color) -> Dictionary:
	var b = pivot(parent,Vector3.ZERO)
	var dark = team.darkened(0.6)
	if kind == "siege":
		box(b,Vector3(0,0.37,0),Vector3(0.82,0.47,1.05),dark)
		for x in [-0.46,0.46]:
			for z in [-0.29,0.29]:
				ball(b,Vector3(x,0.24,z),Vector3(0.3,0.46,0.46),Color("5b626e"))
		box(b,Vector3(0,0.69,0.24),Vector3(0.24,0.25,0.88),team)
	else:
		cylinder(b,Vector3(0,0.46,0),0.25,0.33,0.67,dark,0.0,8)
		ball(b,Vector3(0,0.90,0),Vector3(0.5,0.45,0.5),team)
		box(b,Vector3(0,0.91,0.23),Vector3(0.30,0.09,0.045),Color("eaf0fa"),0.3)
		if kind == "caster":
			cylinder(b,Vector3(0.32,0.62,0.08),0.04,0.04,1.0,Color("a2a9bb"))
			ball(b,Vector3(0.32,1.14,0.08),Vector3(0.21,0.21,0.21),team,1.0)
		else:
			box(b,Vector3(0.32,0.58,0.18),Vector3(0.10,0.52,0.10),Color("e3e9ed"))
	return {"body":b}

static func structure(parent: Node3D, kind: String, team: Color) -> Dictionary:
	var b=pivot(parent,Vector3.ZERO); var stone=Color("344956"); var pale=Color("78888a"); var gold=Color("a99162")
	if kind=="tower":
		cylinder(b,Vector3(0,0.13,0),1.34,1.48,0.26,stone,0,8)
		cylinder(b,Vector3(0,0.32,0),1.15,1.29,0.17,pale,0,8)
		cylinder(b,Vector3(0,0.64,0),0.78,1.0,0.52,stone,0,8)
		profile(b,Vector3.ZERO,[[0.85,0.68,0.68],[1.15,0.55,0.55],[1.8,0.51,0.51],[2.05,0.77,0.77]],stone,8)
		for i in range(4):
			var a=PI/4+i*PI/2; var x=cos(a); var z=sin(a)
			var pil=box(b,Vector3(x*0.62,1.34,z*0.62),Vector3(0.20,1.22,0.27),pale); pil.rotation.y=-a
			segment(b,Vector3(x*0.62,1.99,z*0.62),Vector3(x*0.91,2.63,z*0.91),0.14,0.05,pale,0,6)
			var slit=box(b,Vector3(x*0.59,1.43,z*0.59),Vector3(0.08,0.48,0.08),team,0.65); slit.rotation.y=-a
		cylinder(b,Vector3(0,1.99,0),0.90,0.66,0.34,pale,0,8)
		cylinder(b,Vector3(0,2.19,0),0.72,0.86,0.12,gold,0,8)
		var gem=profile(b,Vector3(0,2.28,0),[[0,0.02,0.02],[0.25,0.48,0.48],[0.82,0.01,0.01]],team.lightened(0.18),5,0.85)
		gem.rotation.y=PI/5
		var rr=ring(b,Vector3(0,2.53,0),0.59,team,0.036); rr.rotation.z=0.10
	else:
		cylinder(b,Vector3(0,0.16,0),2.25,2.40,0.32,stone,0,10)
		cylinder(b,Vector3(0,0.39,0),1.96,2.16,0.22,pale,0,10)
		cylinder(b,Vector3(0,0.57,0),1.74,1.89,0.14,gold,0,10)
		cylinder(b,Vector3(0,0.75,0),1.44,1.71,0.21,stone,0,10)
		profile(b,Vector3.ZERO,[[0.98,0.01,0.01],[1.65,0.9,0.9],[2.45,0.70,0.70],[3.40,0.01,0.01]],team.lightened(0.1),6,0.8)
		for i in range(5):
			var a=TAU*i/5.0; var v=Vector3(cos(a),0,sin(a)); var pos=v*1.52
			cylinder(b,pos+Vector3(0,0.95,0),0.24,0.38,1.3,stone,0,6)
			segment(b,pos+Vector3(0,1.44,0),v*1.07+Vector3(0,2.7,0),0.20,0.08,pale,0,6)
			ball(b,v*1.07+Vector3(0,2.7,0),Vector3(0.23,0.30,0.23),team,0.6)
		ring(b,Vector3(0,1.12,0),1.43,team,0.045)
	return {"body":b}
