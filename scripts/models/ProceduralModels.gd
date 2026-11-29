class_name ProceduralModels
extends RefCounted

## Smooth, sculpted procedural 3D weapon viewmodels (with full 2-hand 5-finger rigs)
## and anthropomorphic Dog (CT Police) vs Cat (T Robber) tactical character rigs.

static var _mats: Dictionary = {}
static var _rbox_cache: Dictionary = {}
static var _cyl_cache: Dictionary = {}
static var _cap_cache: Dictionary = {}
static var _sph_cache: Dictionary = {}
static var _tor_cache: Dictionary = {}

static func _get_mats() -> Dictionary:
	if not _mats.is_empty():
		return _mats
	_mats["gunmetal_dark"] = _make_mat(Color("#242930"), 0.36, 0.78)
	_mats["gunmetal_steel"] = _make_mat(Color("#5d6670"), 0.28, 0.84)
	_mats["chrome_slide"] = _make_mat(Color("#bfc8d1"), 0.20, 0.90)
	_mats["polymer_black"] = _make_mat(Color("#1b1e23"), 0.74, 0.12)
	_mats["wood_walnut"] = _make_mat(Color("#7a4625"), 0.64, 0.05)
	_mats["awp_olive"] = _make_mat(Color("#475c38"), 0.66, 0.12)
	_mats["blade_titanium"] = _make_mat(Color("#d2dbe4"), 0.16, 0.94)
	_mats["karambit_accent"] = _make_mat(Color("#d97706"), 0.32, 0.70)
	var scope_mat := _make_mat(Color("#2299cc"), 0.10, 0.85)
	scope_mat.emission_enabled = true
	scope_mat.emission = Color("#0c4a6e")
	scope_mat.emission_energy_multiplier = 0.55
	_mats["scope_glass"] = scope_mat
	_mats["glove"] = _make_mat(Color("#252a32"), 0.82, 0.08)
	_mats["glove_knuckle"] = _make_mat(Color("#15181d"), 0.68, 0.22)
	_mats["sleeve"] = _make_mat(Color("#1e334d"), 0.88, 0.03)
	_mats["skin_shadow"] = _make_mat(Color("#20242a"), 0.90, 0.02)

	# Dynamic First-Person ViewModel team materials (swapped live via apply_viewmodel_team_theme)
	_mats["fp_sleeve"] = _make_mat(Color("#1e3552"), 0.86, 0.04)
	_mats["fp_cuff"] = _make_mat(Color("#132032"), 0.78, 0.12)
	_mats["fp_fur"] = _make_mat(Color("#b68b5d"), 0.88, 0.02)
	_mats["fp_glove"] = _make_mat(Color("#222831"), 0.80, 0.08)
	_mats["fp_finger_tip"] = _make_mat(Color("#b68b5d"), 0.86, 0.02)

	# CT Police Dog materials
	_mats["dog_fur"] = _make_mat(Color("#b68b5d"), 0.88, 0.02)
	_mats["dog_fur_dark"] = _make_mat(Color("#3a2f28"), 0.88, 0.03)
	_mats["dog_fur_light"] = _make_mat(Color("#d9be9c"), 0.88, 0.02)
	_mats["dog_ear_inner"] = _make_mat(Color("#946958"), 0.86, 0.02)
	_mats["dog_nose"] = _make_mat(Color("#121316"), 0.26, 0.14)
	_mats["ct_badge"] = _make_mat(Color("#facc15"), 0.25, 0.82)
	_mats["ct_shoe_upper"] = _make_mat(Color("#1b2430"), 0.74, 0.12)
	_mats["ct_shoe_sole"] = _make_mat(Color("#cbd5e1"), 0.88, 0.04)
	_mats["ct_shoe_accent"] = _make_mat(Color("#38bdf8"), 0.50, 0.22)

	# T Robber Cat materials
	_mats["cat_fur"] = _make_mat(Color("#5e5854"), 0.86, 0.02)
	_mats["cat_fur_dark"] = _make_mat(Color("#272423"), 0.88, 0.03)
	_mats["cat_fur_light"] = _make_mat(Color("#ebe0d2"), 0.86, 0.02)
	_mats["cat_ear_inner"] = _make_mat(Color("#d97e8c"), 0.84, 0.02)
	_mats["cat_nose"] = _make_mat(Color("#e07b8b"), 0.34, 0.08)
	_mats["cat_whisker"] = _make_mat(Color("#f1f5f9"), 0.60, 0.05)
	_mats["t_bandana"] = _make_mat(Color("#7f1d1d"), 0.86, 0.04)
	_mats["t_shoe_upper"] = _make_mat(Color("#292524"), 0.78, 0.08)
	_mats["t_shoe_sole"] = _make_mat(Color("#f5f5f4"), 0.88, 0.03)
	_mats["t_shoe_accent"] = _make_mat(Color("#ef4444"), 0.55, 0.16)

	_mats["he_body"] = _make_mat(Color("#415239"), 0.58, 0.26)
	_mats["flash_body"] = _make_mat(Color("#9aa4ae"), 0.36, 0.72)
	_mats["grenade_band"] = _make_mat(Color("#d97706"), 0.42, 0.38)
	var he_band_unshaded := StandardMaterial3D.new()
	he_band_unshaded.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	he_band_unshaded.albedo_color = Color("#f59e0b")
	_mats["he_band_glow"] = he_band_unshaded
	var flash_band_unshaded := StandardMaterial3D.new()
	flash_band_unshaded.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flash_band_unshaded.albedo_color = Color("#38bdf8")
	_mats["flash_band_glow"] = flash_band_unshaded

	# Shared static bot materials
	_mats["bot_pants_ct"] = _make_mat(Color("#1f2c3d"), 0.84, 0.05)
	_mats["bot_pants_t"] = _make_mat(Color("#36312d"), 0.86, 0.04)
	_mats["bot_pants"] = _make_mat(Color("#2d3239"), 0.84, 0.05)
	_mats["bot_boot"] = _make_mat(Color("#191b1f"), 0.88, 0.08)
	_mats["bot_helmet"] = _make_mat(Color("#23282e"), 0.46, 0.42)
	var shadow_mat := StandardMaterial3D.new()
	shadow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow_mat.albedo_color = Color(0.04, 0.035, 0.03, 0.40)
	_mats["bot_shadow"] = shadow_mat
	var pickup_ring_mat := StandardMaterial3D.new()
	pickup_ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pickup_ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pickup_ring_mat.albedo_color = Color(0.98, 0.75, 0.14, 0.55)
	_mats["pickup_ring"] = pickup_ring_mat
	return _mats

static func apply_viewmodel_team_theme(team: GameTypes.Team) -> void:
	var mats := _get_mats()
	var sleeve: StandardMaterial3D = mats["fp_sleeve"]
	var cuff: StandardMaterial3D = mats["fp_cuff"]
	var fur: StandardMaterial3D = mats["fp_fur"]
	var glove: StandardMaterial3D = mats["fp_glove"]
	var ftip: StandardMaterial3D = mats["fp_finger_tip"]
	if team == GameTypes.Team.CT:
		# Police Dog: SWAT navy sleeve + black tactical fingerless glove + tan K9 fur fingers
		sleeve.albedo_color = Color("#1e3552")
		cuff.albedo_color = Color("#122133")
		fur.albedo_color = Color("#b68b5d")
		glove.albedo_color = Color("#202630")
		ftip.albedo_color = Color("#c59a6c")
	else:
		# Robber Cat: Street charcoal-crimson sleeve + dark leather glove + cream/silver cat paws
		sleeve.albedo_color = Color("#4a2222")
		cuff.albedo_color = Color("#241919")
		fur.albedo_color = Color("#6a635e")
		glove.albedo_color = Color("#2b2320")
		ftip.albedo_color = Color("#e3d6c6")

static func _make_mat(col: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m

static func _make_rounded_box_mesh(w: float, h: float, d: float, radius_frac: float = 0.32) -> ArrayMesh:
	var key := "%.4f_%.4f_%.4f_%.2f" % [w, h, d, radius_frac]
	if _rbox_cache.has(key):
		return _rbox_cache[key]

	var box := BoxMesh.new()
	box.size = Vector3(w, h, d)
	box.subdivide_width = 5
	box.subdivide_height = 5
	box.subdivide_depth = 5
	var arrays: Array = box.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]

	var hx: float = w * 0.5
	var hy: float = h * 0.5
	var hz: float = d * 0.5
	var r: float = minf(minf(hx, hy), hz) * clampf(radius_frac, 0.10, 0.48)
	var cx: float = maxf(0.0, hx - r)
	var cy: float = maxf(0.0, hy - r)
	var cz: float = maxf(0.0, hz - r)

	for i in range(verts.size()):
		var p: Vector3 = verts[i]
		var nx: float = p.x / maxf(hx, 0.0001)
		var ny: float = p.y / maxf(hy, 0.0001)
		var nz: float = p.z / maxf(hz, 0.0001)
		var bx: float = signf(nx) * (1.0 - pow(1.0 - minf(1.0, absf(nx)), 1.65)) * hx
		var by: float = signf(ny) * (1.0 - pow(1.0 - minf(1.0, absf(ny)), 1.65)) * hy
		var bz: float = signf(nz) * (1.0 - pow(1.0 - minf(1.0, absf(nz)), 1.65)) * hz
		var bp := Vector3(bx, by, bz)
		var q := Vector3(
			clampf(bp.x, -cx, cx),
			clampf(bp.y, -cy, cy),
			clampf(bp.z, -cz, cz)
		)
		var delta: Vector3 = bp - q
		var dlen: float = delta.length()
		var dir: Vector3 = (delta / dlen) if dlen > 0.00001 else norms[i].normalized()
		verts[i] = q + dir * r
		norms[i] = dir

	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_rbox_cache[key] = mesh
	return mesh

static func _add_rbox(
	parent: Node3D,
	w: float,
	h: float,
	d: float,
	pos: Vector3,
	mat: Material,
	rot: Vector3 = Vector3.ZERO,
	radius_frac: float = 0.34
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _make_rounded_box_mesh(w, h, d, radius_frac)
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

static func _get_cyl_mesh(rt: float, rb: float, h: float, seg: int) -> CylinderMesh:
	var key := "%.4f_%.4f_%.4f_%d" % [rt, rb, h, seg]
	if _cyl_cache.has(key):
		return _cyl_cache[key]
	var mesh := CylinderMesh.new()
	mesh.top_radius = rt
	mesh.bottom_radius = rb
	mesh.height = h
	mesh.radial_segments = seg
	_cyl_cache[key] = mesh
	return mesh

static func _get_capsule_mesh(radius: float, height: float, radial_seg: int, rings: int) -> CapsuleMesh:
	var h: float = maxf(height, radius * 2.0 + 0.002)
	var key := "%.4f_%.4f_%d_%d" % [radius, h, radial_seg, rings]
	if _cap_cache.has(key):
		return _cap_cache[key]
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = h
	mesh.radial_segments = radial_seg
	mesh.rings = rings
	_cap_cache[key] = mesh
	return mesh

static func _get_sphere_mesh(radius: float, radial_seg: int, rings: int) -> SphereMesh:
	var key := "%.4f_%d_%d" % [radius, radial_seg, rings]
	if _sph_cache.has(key):
		return _sph_cache[key]
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = radial_seg
	mesh.rings = rings
	_sph_cache[key] = mesh
	return mesh

static func _get_torus_mesh(inner_r: float, outer_r: float, rings: int, ring_seg: int) -> TorusMesh:
	var key := "%.4f_%.4f_%d_%d" % [inner_r, outer_r, rings, ring_seg]
	if _tor_cache.has(key):
		return _tor_cache[key]
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner_r
	mesh.outer_radius = outer_r
	mesh.rings = rings
	mesh.ring_segments = ring_seg
	_tor_cache[key] = mesh
	return mesh

static func _add_cyl(
	parent: Node3D,
	rt: float,
	rb: float,
	h: float,
	pos: Vector3,
	mat: Material,
	rx: float = PI * 0.5,
	seg: int = 16
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _get_cyl_mesh(rt, rb, h, seg)
	mi.material_override = mat
	mi.position = pos
	mi.rotation.x = rx
	parent.add_child(mi)
	return mi

static func _add_capsule(
	parent: Node3D,
	radius: float,
	height: float,
	pos: Vector3,
	mat: Material,
	rot: Vector3 = Vector3.ZERO,
	radial_seg: int = 14,
	rings: int = 5
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _get_capsule_mesh(radius, height, radial_seg, rings)
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

static func _add_sphere(
	parent: Node3D,
	radius: float,
	pos: Vector3,
	mat: Material,
	scl: Vector3 = Vector3.ONE,
	radial_seg: int = 14,
	rings: int = 8
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _get_sphere_mesh(radius, radial_seg, rings)
	mi.material_override = mat
	mi.position = pos
	mi.scale = scl
	parent.add_child(mi)
	return mi

static func _add_torus(
	parent: Node3D,
	inner_r: float,
	outer_r: float,
	pos: Vector3,
	mat: Material,
	rot: Vector3 = Vector3.ZERO,
	rings: int = 16,
	ring_seg: int = 8
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _get_torus_mesh(inner_r, outer_r, rings, ring_seg)
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

static func _add_limb_between(
	parent: Node3D,
	p0: Vector3,
	p1: Vector3,
	radius: float,
	mat: Material,
	radial_seg: int = 14
) -> MeshInstance3D:
	var delta: Vector3 = p1 - p0
	var length: float = delta.length()
	var mi := MeshInstance3D.new()
	mi.mesh = _get_capsule_mesh(radius, maxf(length + radius * 1.1, radius * 2.02), radial_seg, 5)
	mi.material_override = mat
	mi.position = (p0 + p1) * 0.5
	if length > 0.0001:
		var dir: Vector3 = delta / length
		var up := Vector3.UP
		if absf(dir.dot(up)) > 0.995:
			up = Vector3.RIGHT
		var x_axis: Vector3 = up.cross(dir).normalized()
		var z_axis: Vector3 = x_axis.cross(dir).normalized()
		mi.basis = Basis(x_axis, dir, z_axis)
	parent.add_child(mi)
	return mi

## Builds an anatomical 5-finger hand (palm + thumb + 4 individually articulated fingers).
## `side`: 1.0 for Right hand, -1.0 for Left hand.
## `pose`: "grip" (pistol/rifle grip with trigger index finger), "cradle" (support hand under forend), "open" (guard/knife/pin pull).
static func _build_five_finger_hand(
	parent: Node3D,
	hand_name: String,
	pos: Vector3,
	rot: Vector3,
	side: float,
	pose: String,
	palm_mat: Material,
	finger_mat: Material,
	knuckle_mat: Material,
	scale_val: float = 1.0
) -> Node3D:
	var hand := Node3D.new()
	hand.name = hand_name
	hand.position = pos
	hand.rotation = rot
	hand.scale = Vector3.ONE * scale_val
	parent.add_child(hand)

	# Palm + armored knuckle guard on back of hand
	_add_rbox(hand, 0.068, 0.026, 0.076, Vector3(0.0, 0.0, -0.024), palm_mat, Vector3.ZERO, 0.42)
	_add_rbox(hand, 0.064, 0.011, 0.022, Vector3(0.0, 0.014, -0.052), knuckle_mat, Vector3.ZERO, 0.40)

	# 4 individual fingers: index, middle, ring, pinky (ordered from inner thumb side outward)
	var f_lengths: Array[float] = [0.056, 0.062, 0.057, 0.045]
	var f_radii: Array[float] = [0.0082, 0.0084, 0.0079, 0.0069]
	var f_offsets_x: Array[float] = [-0.024 * side, -0.008 * side, 0.008 * side, 0.023 * side]

	for i in range(4):
		var fn := Node3D.new()
		fn.name = "Finger_%d" % i
		var fx: float = f_offsets_x[i]
		var fl: float = f_lengths[i]
		var fr: float = f_radii[i]
		fn.position = Vector3(fx, 0.002, -0.058)
		hand.add_child(fn)

		var curl_base: float = 0.65
		var curl_tip: float = 0.85
		if pose == "grip":
			if i == 0:
				# Index finger extended forward onto trigger
				curl_base = 0.22
				curl_tip = 0.42
			else:
				curl_base = 0.88 + float(i) * 0.08
				curl_tip = 1.05
		elif pose == "cradle":
			# Curled upward/inward to hug handguard barrel cleanly
			curl_base = -0.58 - float(i) * 0.05
			curl_tip = -0.68
		elif pose == "open":
			curl_base = 0.28 + float(i) * 0.07
			curl_tip = 0.36

		# Proximal phalanx
		var seg1_len: float = fl * 0.56
		var seg1_dir := Vector3(0.0, -sin(curl_base), -cos(curl_base))
		var p1: Vector3 = seg1_dir * seg1_len
		_add_limb_between(fn, Vector3.ZERO, p1, fr, palm_mat, 10)
		# Distal phalanx (finger tip — fur/skin tip visible on fingerless tactical gloves!)
		var seg2_len: float = fl * 0.48
		var total_ang: float = curl_base + curl_tip
		var seg2_dir := Vector3(0.0, -sin(total_ang), -cos(total_ang))
		var p2: Vector3 = p1 + seg2_dir * seg2_len
		_add_limb_between(fn, p1, p2, fr * 0.88, finger_mat, 10)

	# Opposable Thumb (2 phalanges)
	var thumb := Node3D.new()
	thumb.name = "Thumb"
	thumb.position = Vector3(-0.032 * side, -0.002, -0.022)
	hand.add_child(thumb)
	var t_p1 := Vector3(-0.020 * side, -0.006 if pose == "grip" else 0.012, -0.024)
	var t_p2 := t_p1 + Vector3(-0.008 * side, -0.004 if pose == "grip" else 0.014, -0.026)
	_add_limb_between(thumb, Vector3.ZERO, t_p1, 0.0095, palm_mat, 10)
	_add_limb_between(thumb, t_p1, t_p2, 0.0084, finger_mat, 10)

	return hand

## Builds a complete First-Person forearm + wrist + 5-finger hand anchored cleanly into camera space.
static func _add_fp_arm_and_hand(
	root: Node3D,
	arm_name: String,
	elbow_pos: Vector3,
	wrist_pos: Vector3,
	hand_rot: Vector3,
	side: float,
	pose: String,
	mats: Dictionary
) -> Node3D:
	var arm_root := Node3D.new()
	arm_root.name = arm_name
	root.add_child(arm_root)

	# Tactical sleeved forearm + reinforced cuff + fur wrist glimpse
	var cuff_pos: Vector3 = elbow_pos.lerp(wrist_pos, 0.84)
	_add_limb_between(arm_root, elbow_pos, cuff_pos, 0.044, mats["fp_sleeve"], 18)
	_add_limb_between(arm_root, cuff_pos, wrist_pos, 0.038, mats["fp_cuff"], 16)
	_add_sphere(arm_root, 0.033, wrist_pos, mats["fp_fur"], Vector3(1.0, 0.85, 1.0), 14, 8)

	var hand := _build_five_finger_hand(
		arm_root,
		"Hand_" + ("R" if side > 0.0 else "L"),
		wrist_pos,
		hand_rot,
		side,
		pose,
		mats["fp_glove"],
		mats["fp_finger_tip"],
		mats["glove_knuckle"],
		1.06
	)
	return hand

static func build_view_model(weapon_id: String, team: GameTypes.Team = GameTypes.Team.CT) -> Dictionary:
	var mats := _get_mats()
	apply_viewmodel_team_theme(team)
	var root := Node3D.new()
	root.name = "VM_" + weapon_id
	var muzzle := Node3D.new()
	muzzle.name = "MuzzlePoint"
	muzzle.position = Vector3(0.0, 0.04, -0.78)
	root.add_child(muzzle)

	var slide_or_bolt: Node3D = null
	var right_hand: Node3D = null
	var left_hand: Node3D = null

	if weapon_id == "ak47":
		# Rounded receiver & domed steel dust cover
		_add_rbox(root, 0.052, 0.068, 0.34, Vector3(0, 0, -0.04), mats["gunmetal_dark"], Vector3.ZERO, 0.38)
		_add_capsule(root, 0.023, 0.27, Vector3(0, 0.032, -0.03), mats["gunmetal_steel"], Vector3(PI * 0.5, 0, 0), 20, 6)
		# Sculpted walnut buttstock with rounded buttpad
		_add_rbox(root, 0.044, 0.082, 0.24, Vector3(0, -0.02, 0.235), mats["wood_walnut"], Vector3(0.14, 0, 0), 0.44)
		_add_capsule(root, 0.022, 0.082, Vector3(0, -0.036, 0.345), mats["polymer_black"], Vector3(0.14, 0, 0), 16, 5)
		# Rounded walnut handguard (lower + upper heatshield)
		_add_capsule(root, 0.027, 0.235, Vector3(0, -0.008, -0.31), mats["wood_walnut"], Vector3(PI * 0.5, 0, 0), 22, 6)
		_add_capsule(root, 0.021, 0.185, Vector3(0, 0.024, -0.30), mats["wood_walnut"], Vector3(PI * 0.5, 0, 0), 18, 6)
		# Ergonomic rounded pistol grip
		_add_capsule(root, 0.020, 0.115, Vector3(0, -0.078, 0.048), mats["wood_walnut"], Vector3(-0.35, 0, 0), 18, 5)
		# Smooth fluted barrel, gas tube, slant brake & hooded front sight
		_add_cyl(root, 0.011, 0.0125, 0.39, Vector3(0, 0.012, -0.52), mats["gunmetal_steel"], PI * 0.5, 22)
		_add_cyl(root, 0.0095, 0.0095, 0.22, Vector3(0, 0.033, -0.36), mats["gunmetal_dark"], PI * 0.5, 18)
		_add_cyl(root, 0.015, 0.013, 0.045, Vector3(0, 0.012, -0.71), mats["gunmetal_dark"], PI * 0.5, 20)
		_add_torus(root, 0.008, 0.014, Vector3(0, 0.034, -0.65), mats["gunmetal_dark"], Vector3(PI * 0.5, 0, 0), 18, 8)
		# Smooth curved multi-segment banana magazine
		_add_rbox(root, 0.030, 0.125, 0.062, Vector3(0, -0.088, -0.108), mats["gunmetal_steel"], Vector3(0.20, 0, 0), 0.42)
		_add_rbox(root, 0.029, 0.115, 0.058, Vector3(0, -0.185, -0.148), mats["gunmetal_dark"], Vector3(0.46, 0, 0), 0.42)
		right_hand = _add_fp_arm_and_hand(root, "RightArm", Vector3(0.15, -0.20, 0.32), Vector3(0.024, -0.076, 0.075), Vector3(0.18, 0.12, -1.25), 1.0, "grip", mats)
		left_hand = _add_fp_arm_and_hand(root, "LeftArm", Vector3(-0.34, -0.22, 0.06), Vector3(-0.026, -0.044, -0.25), Vector3(0.12, -0.36, 0.42), -1.0, "cradle", mats)
		muzzle.position = Vector3(0.0, 0.012, -0.73)
	elif weapon_id == "m4a1s":
		_add_rbox(root, 0.050, 0.066, 0.32, Vector3(0, 0, -0.04), mats["gunmetal_dark"], Vector3.ZERO, 0.38)
		_add_rbox(root, 0.038, 0.018, 0.36, Vector3(0, 0.041, -0.14), mats["polymer_black"], Vector3.ZERO, 0.40)
		_add_cyl(root, 0.017, 0.017, 0.22, Vector3(0, 0.012, 0.20), mats["gunmetal_steel"], PI * 0.5, 20)
		_add_rbox(root, 0.048, 0.072, 0.20, Vector3(0, -0.012, 0.23), mats["polymer_black"], Vector3.ZERO, 0.44)
		_add_capsule(root, 0.028, 0.245, Vector3(0, 0.004, -0.30), mats["polymer_black"], Vector3(PI * 0.5, 0, 0), 22, 6)
		_add_cyl(root, 0.031, 0.031, 0.022, Vector3(0, 0.004, -0.20), mats["gunmetal_steel"], PI * 0.5, 20)
		_add_cyl(root, 0.030, 0.030, 0.020, Vector3(0, 0.004, -0.40), mats["gunmetal_steel"], PI * 0.5, 20)
		_add_capsule(root, 0.019, 0.112, Vector3(0, -0.078, 0.048), mats["polymer_black"], Vector3(-0.32, 0, 0), 18, 5)
		_add_rbox(root, 0.029, 0.155, 0.056, Vector3(0, -0.108, -0.102), mats["gunmetal_steel"], Vector3(0.08, 0, 0), 0.38)
		_add_rbox(root, 0.024, 0.022, 0.044, Vector3(0, 0.056, -0.06), mats["gunmetal_dark"], Vector3.ZERO, 0.36)
		_add_cyl(root, 0.020, 0.020, 0.084, Vector3(0, 0.076, -0.06), mats["gunmetal_dark"], PI * 0.5, 22)
		_add_cyl(root, 0.016, 0.016, 0.010, Vector3(0, 0.076, -0.10), mats["scope_glass"], PI * 0.5, 18)
		_add_cyl(root, 0.019, 0.019, 0.27, Vector3(0, 0.008, -0.56), mats["gunmetal_steel"], PI * 0.5, 24)
		_add_cyl(root, 0.021, 0.021, 0.026, Vector3(0, 0.008, -0.44), mats["gunmetal_dark"], PI * 0.5, 22)
		right_hand = _add_fp_arm_and_hand(root, "RightArm", Vector3(0.15, -0.20, 0.32), Vector3(0.024, -0.076, 0.075), Vector3(0.18, 0.12, -1.25), 1.0, "grip", mats)
		left_hand = _add_fp_arm_and_hand(root, "LeftArm", Vector3(-0.34, -0.22, 0.06), Vector3(-0.026, -0.040, -0.25), Vector3(0.12, -0.36, 0.42), -1.0, "cradle", mats)
		muzzle.position = Vector3(0.0, 0.008, -0.71)
	elif weapon_id == "awp":
		_add_rbox(root, 0.056, 0.076, 0.46, Vector3(0, -0.008, -0.06), mats["awp_olive"], Vector3.ZERO, 0.42)
		_add_rbox(root, 0.050, 0.090, 0.26, Vector3(0, -0.022, 0.24), mats["awp_olive"], Vector3.ZERO, 0.44)
		_add_capsule(root, 0.024, 0.14, Vector3(0, 0.032, 0.23), mats["polymer_black"], Vector3(PI * 0.5, 0, 0), 18, 5)
		_add_cyl(root, 0.024, 0.024, 0.24, Vector3(0, 0.036, -0.04), mats["gunmetal_dark"], PI * 0.5, 22)
		_add_cyl(root, 0.013, 0.016, 0.56, Vector3(0, 0.030, -0.52), mats["gunmetal_steel"], PI * 0.5, 24)
		_add_rbox(root, 0.028, 0.026, 0.058, Vector3(0, 0.030, -0.80), mats["gunmetal_dark"], Vector3.ZERO, 0.36)
		_add_torus(root, 0.017, 0.025, Vector3(0, 0.088, -0.12), mats["gunmetal_dark"], Vector3(PI * 0.5, 0, 0), 20, 8)
		_add_torus(root, 0.017, 0.025, Vector3(0, 0.088, 0.01), mats["gunmetal_dark"], Vector3(PI * 0.5, 0, 0), 20, 8)
		_add_cyl(root, 0.018, 0.018, 0.30, Vector3(0, 0.090, -0.06), mats["gunmetal_dark"], PI * 0.5, 22)
		_add_cyl(root, 0.026, 0.018, 0.10, Vector3(0, 0.090, -0.22), mats["gunmetal_dark"], PI * 0.5, 24)
		_add_cyl(root, 0.023, 0.018, 0.07, Vector3(0, 0.090, 0.09), mats["gunmetal_dark"], PI * 0.5, 22)
		_add_cyl(root, 0.020, 0.020, 0.010, Vector3(0, 0.090, 0.125), mats["scope_glass"], PI * 0.5, 20)
		_add_cyl(root, 0.008, 0.008, 0.022, Vector3(0, 0.112, -0.06), mats["gunmetal_steel"], 0.0, 16)
		var bolt_pivot := Node3D.new()
		bolt_pivot.position = Vector3(0.030, 0.040, 0.04)
		_add_cyl(bolt_pivot, 0.0055, 0.0055, 0.042, Vector3(0.012, 0.0, 0.0), mats["chrome_slide"], 0.0, 14).rotation.z = PI * 0.5
		_add_sphere(bolt_pivot, 0.012, Vector3(0.032, -0.006, 0.0), mats["chrome_slide"], Vector3.ONE, 16, 10)
		root.add_child(bolt_pivot)
		slide_or_bolt = bolt_pivot
		right_hand = _add_fp_arm_and_hand(root, "RightArm", Vector3(0.16, -0.20, 0.34), Vector3(0.028, -0.064, 0.095), Vector3(0.15, 0.12, -1.25), 1.0, "grip", mats)
		left_hand = _add_fp_arm_and_hand(root, "LeftArm", Vector3(-0.35, -0.23, 0.05), Vector3(-0.028, -0.052, -0.23), Vector3(0.10, -0.35, 0.42), -1.0, "cradle", mats)
		muzzle.position = Vector3(0.0, 0.030, -0.83)
	elif weapon_id == "p90":
		_add_rbox(root, 0.056, 0.090, 0.42, Vector3(0, -0.012, -0.06), mats["polymer_black"], Vector3.ZERO, 0.45)
		_add_capsule(root, 0.025, 0.30, Vector3(0, 0.042, -0.04), mats["gunmetal_steel"], Vector3(PI * 0.5, 0, 0), 22, 6)
		_add_rbox(root, 0.040, 0.038, 0.084, Vector3(0, 0.078, -0.12), mats["gunmetal_dark"], Vector3.ZERO, 0.42)
		_add_cyl(root, 0.013, 0.013, 0.010, Vector3(0, 0.080, -0.16), mats["scope_glass"], PI * 0.5, 18)
		_add_cyl(root, 0.013, 0.013, 0.15, Vector3(0, 0.008, -0.32), mats["gunmetal_steel"], PI * 0.5, 20)
		right_hand = _add_fp_arm_and_hand(root, "RightArm", Vector3(0.15, -0.19, 0.30), Vector3(0.024, -0.068, 0.05), Vector3(0.16, 0.10, -1.25), 1.0, "grip", mats)
		left_hand = _add_fp_arm_and_hand(root, "LeftArm", Vector3(-0.32, -0.21, 0.06), Vector3(-0.032, -0.052, -0.19), Vector3(0.12, -0.38, 0.46), -1.0, "cradle", mats)
		muzzle.position = Vector3(0.0, 0.008, -0.41)
	elif weapon_id == "nova":
		_add_rbox(root, 0.052, 0.068, 0.28, Vector3(0, 0, -0.02), mats["gunmetal_dark"], Vector3.ZERO, 0.42)
		_add_rbox(root, 0.044, 0.082, 0.26, Vector3(0, -0.026, 0.23), mats["polymer_black"], Vector3(0.18, 0, 0), 0.45)
		_add_cyl(root, 0.0155, 0.0155, 0.49, Vector3(0, 0.022, -0.38), mats["gunmetal_steel"], PI * 0.5, 22)
		_add_cyl(root, 0.0135, 0.0135, 0.42, Vector3(0, -0.008, -0.35), mats["gunmetal_dark"], PI * 0.5, 20)
		_add_sphere(root, 0.005, Vector3(0, 0.040, -0.61), mats["karambit_accent"], Vector3.ONE, 12, 8)
		var pump := _add_capsule(root, 0.027, 0.185, Vector3(0, -0.014, -0.32), mats["polymer_black"], Vector3(PI * 0.5, 0, 0), 22, 6)
		slide_or_bolt = pump
		right_hand = _add_fp_arm_and_hand(root, "RightArm", Vector3(0.16, -0.20, 0.33), Vector3(0.024, -0.068, 0.09), Vector3(0.16, 0.12, -1.25), 1.0, "grip", mats)
		left_hand = _add_fp_arm_and_hand(root, "LeftArm", Vector3(-0.35, -0.22, 0.05), Vector3(-0.030, -0.052, -0.29), Vector3(0.10, -0.34, 0.44), -1.0, "cradle", mats)
		muzzle.position = Vector3(0.0, 0.022, -0.64)
	elif weapon_id == "deagle":
		_add_rbox(root, 0.044, 0.042, 0.24, Vector3(0, 0.008, -0.10), mats["gunmetal_dark"], Vector3.ZERO, 0.36)
		slide_or_bolt = _add_rbox(root, 0.046, 0.044, 0.275, Vector3(0, 0.036, -0.112), mats["chrome_slide"], Vector3.ZERO, 0.34)
		_add_cyl(root, 0.012, 0.012, 0.03, Vector3(0, 0.036, -0.25), mats["gunmetal_dark"], PI * 0.5, 18)
		_add_capsule(root, 0.022, 0.115, Vector3(0, -0.056, -0.012), mats["polymer_black"], Vector3(-0.28, 0, 0), 18, 5)
		_add_torus(root, 0.014, 0.020, Vector3(0, -0.020, -0.075), mats["gunmetal_dark"], Vector3(0, 0, PI * 0.5), 16, 8)
		_add_rbox(root, 0.014, 0.014, 0.018, Vector3(0, 0.062, -0.22), mats["gunmetal_dark"], Vector3.ZERO, 0.35)
		# Authentic two-hand tactical pistol grip (left support hand wrapping over right)
		right_hand = _add_fp_arm_and_hand(root, "RightArm", Vector3(0.16, -0.20, 0.27), Vector3(0.022, -0.058, 0.026), Vector3(0.14, 0.10, -1.28), 1.0, "grip", mats)
		left_hand = _add_fp_arm_and_hand(root, "LeftArm", Vector3(-0.26, -0.22, 0.24), Vector3(-0.026, -0.064, 0.018), Vector3(0.16, -0.22, 1.18), -1.0, "grip", mats)
		muzzle.position = Vector3(0.0, 0.036, -0.27)
	elif weapon_id == "usps":
		_add_rbox(root, 0.038, 0.034, 0.19, Vector3(0, 0.008, -0.08), mats["polymer_black"], Vector3.ZERO, 0.38)
		slide_or_bolt = _add_rbox(root, 0.040, 0.034, 0.21, Vector3(0, 0.032, -0.09), mats["gunmetal_dark"], Vector3.ZERO, 0.36)
		_add_cyl(root, 0.0155, 0.0155, 0.185, Vector3(0, 0.026, -0.28), mats["gunmetal_steel"], PI * 0.5, 22)
		_add_capsule(root, 0.019, 0.102, Vector3(0, -0.050, -0.012), mats["polymer_black"], Vector3(-0.25, 0, 0), 18, 5)
		_add_torus(root, 0.012, 0.017, Vector3(0, -0.016, -0.068), mats["polymer_black"], Vector3(0, 0, PI * 0.5), 16, 8)
		right_hand = _add_fp_arm_and_hand(root, "RightArm", Vector3(0.16, -0.20, 0.27), Vector3(0.020, -0.054, 0.024), Vector3(0.14, 0.10, -1.28), 1.0, "grip", mats)
		left_hand = _add_fp_arm_and_hand(root, "LeftArm", Vector3(-0.26, -0.22, 0.24), Vector3(-0.024, -0.060, 0.016), Vector3(0.16, -0.22, 1.18), -1.0, "grip", mats)
		muzzle.position = Vector3(0.0, 0.026, -0.39)
	elif weapon_id == "karambit":
		_add_capsule(root, 0.016, 0.108, Vector3(0, -0.008, -0.048), mats["polymer_black"], Vector3(0.45, 0, 0), 18, 5)
		_add_torus(root, 0.012, 0.021, Vector3(0, -0.052, -0.018), mats["karambit_accent"], Vector3(0, 0, PI * 0.5), 22, 10)
		_add_rbox(root, 0.008, 0.065, 0.030, Vector3(0.0, 0.028, -0.092), mats["blade_titanium"], Vector3(-0.55, 0, 0), 0.42)
		_add_rbox(root, 0.007, 0.060, 0.026, Vector3(0.0, 0.054, -0.138), mats["blade_titanium"], Vector3(-0.92, 0, 0), 0.42)
		_add_rbox(root, 0.006, 0.054, 0.021, Vector3(0.0, 0.066, -0.182), mats["blade_titanium"], Vector3(-1.35, 0, 0), 0.42)
		_add_rbox(root, 0.005, 0.044, 0.014, Vector3(0.0, 0.056, -0.218), mats["blade_titanium"], Vector3(-1.82, 0, 0), 0.42)
		right_hand = _add_fp_arm_and_hand(root, "RightArm", Vector3(0.16, -0.20, 0.25), Vector3(0.018, -0.032, 0.010), Vector3(0.25, 0.15, -1.35), 1.0, "grip", mats)
		left_hand = _add_fp_arm_and_hand(root, "LeftArm", Vector3(-0.42, -0.22, 0.14), Vector3(-0.26, -0.055, -0.12), Vector3(0.18, -0.45, 0.65), -1.0, "open", mats)
		muzzle.position = Vector3(0.0, 0.02, -0.25)
	elif weapon_id == "he_grenade":
		_add_sphere(root, 0.046, Vector3(0, 0.005, -0.10), mats["he_body"], Vector3(0.95, 1.24, 0.95), 22, 14)
		_add_torus(root, 0.040, 0.046, Vector3(0, 0.012, -0.10), mats["grenade_band"], Vector3.ZERO, 20, 8)
		_add_cyl(root, 0.015, 0.018, 0.032, Vector3(0, 0.068, -0.10), mats["gunmetal_steel"], 0.0, 18)
		_add_capsule(root, 0.007, 0.075, Vector3(0.036, 0.030, -0.10), mats["gunmetal_steel"], Vector3(0, 0, -0.35), 12, 4)
		_add_torus(root, 0.012, 0.016, Vector3(-0.024, 0.072, -0.10), mats["chrome_slide"], Vector3(PI * 0.5, 0, 0), 18, 8)
		right_hand = _add_fp_arm_and_hand(root, "RightArm", Vector3(0.16, -0.20, 0.22), Vector3(0.036, -0.024, -0.045), Vector3(0.18, 0.18, -1.25), 1.0, "grip", mats)
		left_hand = _add_fp_arm_and_hand(root, "LeftArm", Vector3(-0.34, -0.19, 0.14), Vector3(-0.095, 0.038, -0.065), Vector3(0.10, -0.58, 0.92), -1.0, "open", mats)
		muzzle.position = Vector3(0.0, 0.02, -0.22)
	else:
		_add_capsule(root, 0.040, 0.126, Vector3(0, 0.008, -0.10), mats["flash_body"], Vector3.ZERO, 22, 6)
		_add_cyl(root, 0.042, 0.042, 0.022, Vector3(0, 0.016, -0.10), mats["grenade_band"], 0.0, 22)
		_add_cyl(root, 0.016, 0.018, 0.030, Vector3(0, 0.076, -0.10), mats["gunmetal_dark"], 0.0, 18)
		_add_capsule(root, 0.007, 0.078, Vector3(0.038, 0.036, -0.10), mats["gunmetal_steel"], Vector3(0, 0, -0.18), 12, 4)
		_add_torus(root, 0.012, 0.016, Vector3(-0.024, 0.078, -0.10), mats["chrome_slide"], Vector3(PI * 0.5, 0, 0), 18, 8)
		right_hand = _add_fp_arm_and_hand(root, "RightArm", Vector3(0.16, -0.20, 0.22), Vector3(0.036, -0.024, -0.045), Vector3(0.18, 0.18, -1.25), 1.0, "grip", mats)
		left_hand = _add_fp_arm_and_hand(root, "LeftArm", Vector3(-0.34, -0.19, 0.14), Vector3(-0.095, 0.042, -0.065), Vector3(0.10, -0.58, 0.92), -1.0, "open", mats)
		muzzle.position = Vector3(0.0, 0.02, -0.22)

	_set_shadow_mode(root, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)

	return {
		"root": root,
		"muzzle_point": muzzle,
		"slide_or_bolt": slide_or_bolt,
		"right_hand": right_hand,
		"left_hand": left_hand,
	}

static func _set_shadow_mode(node: Node, mode: GeometryInstance3D.ShadowCastingSetting) -> void:
	if node is GeometryInstance3D:
		node.cast_shadow = mode
	for child in node.get_children():
		_set_shadow_mode(child, mode)

## Builds a sculpted human leg with separate knee joint & detailed tactical sneaker/shoe.
static func _build_articulated_leg(
	leg: Node3D,
	pants_mat: Material,
	knee_pad_mat: Material,
	shoe_upper_mat: Material,
	shoe_sole_mat: Material,
	shoe_accent_mat: Material,
	forward_sign: float = 1.0
) -> Node3D:
	# Upper thigh
	_add_capsule(leg, 0.092, 0.42, Vector3(0.0, -0.20, 0.0), pants_mat, Vector3.ZERO, 12, 4)

	# Articulated Knee Pivot (rotates in X during walk/run cycle!)
	var knee := Node3D.new()
	knee.name = "KneePivot"
	knee.position = Vector3(0.0, -0.41, 0.0)
	leg.add_child(knee)

	# Knee pad + tapered calf
	_add_sphere(knee, 0.082, Vector3(0.0, 0.01, 0.045 * forward_sign), knee_pad_mat, Vector3(0.95, 1.05, 0.62), 12, 6)
	_add_capsule(knee, 0.078, 0.36, Vector3(0.0, -0.17, -0.01 * forward_sign), pants_mat, Vector3.ZERO, 12, 4)

	# Detailed Tactical Shoe / Sneaker (ankle collar, upper, tongue, toe box, contrasting rubber sole & stripe)
	var shoe := Node3D.new()
	shoe.name = "Shoe"
	shoe.position = Vector3(0.0, -0.37, 0.0)
	knee.add_child(shoe)
	# Padded shoe collar
	_add_cyl(shoe, 0.078, 0.084, 0.11, Vector3(0.0, 0.025, -0.01 * forward_sign), shoe_upper_mat, 0.0, 12)
	# Main shoe body & rounded toe box
	_add_rbox(shoe, 0.145, 0.095, 0.28, Vector3(0.0, -0.032, 0.052 * forward_sign), shoe_upper_mat, Vector3.ZERO, 0.42)
	_add_sphere(shoe, 0.068, Vector3(0.0, -0.036, 0.155 * forward_sign), shoe_upper_mat, Vector3(1.04, 0.68, 1.08), 12, 6)
	# Contrasting thick athletic/tactical rubber midsole & tread
	_add_rbox(shoe, 0.154, 0.034, 0.315, Vector3(0.0, -0.072, 0.058 * forward_sign), shoe_sole_mat, Vector3.ZERO, 0.30)
	# Side stripe accent & laces tongue highlight
	_add_rbox(shoe, 0.152, 0.022, 0.12, Vector3(0.0, -0.034, 0.055 * forward_sign), shoe_accent_mat, Vector3.ZERO, 0.35)
	_add_rbox(shoe, 0.066, 0.032, 0.085, Vector3(0.0, 0.018, 0.055 * forward_sign), shoe_accent_mat, Vector3(-0.32 * forward_sign, 0.0, 0.0), 0.38)

	return knee

## Builds the Dog (CT Police) or Cat (T Robber) anthropomorphic head with ears, snout, visor & headgear.
static func _build_species_head(
	head_group: Node3D,
	team: GameTypes.Team,
	helmet_mat: Material,
	visor_mat: Material,
	mats: Dictionary,
	forward_sign: float = 1.0
) -> MeshInstance3D:
	var visor_mesh: MeshInstance3D
	if team == GameTypes.Team.CT:
		# === POLICE DOG (K9 Tactical) ===
		# Cranium & furry cheeks
		_add_sphere(head_group, 0.148, Vector3(0.0, 0.0, 0.0), mats["dog_fur"], Vector3(0.98, 1.02, 1.04), 18, 10)
		_add_sphere(head_group, 0.065, Vector3(-0.10, -0.035, 0.05 * forward_sign), mats["dog_fur_light"], Vector3(0.85, 0.85, 1.0), 12, 6)
		_add_sphere(head_group, 0.065, Vector3(0.10, -0.035, 0.05 * forward_sign), mats["dog_fur_light"], Vector3(0.85, 0.85, 1.0), 12, 6)
		# Protruding canine snout / muzzle + dark nose bridge + black nose + lower jaw
		_add_rbox(head_group, 0.112, 0.088, 0.165, Vector3(0.0, -0.036, 0.145 * forward_sign), mats["dog_fur_light"], Vector3(0.08 * forward_sign, 0.0, 0.0), 0.44)
		_add_rbox(head_group, 0.072, 0.032, 0.135, Vector3(0.0, -0.002, 0.145 * forward_sign), mats["dog_fur_dark"], Vector3(0.10 * forward_sign, 0.0, 0.0), 0.42)
		_add_rbox(head_group, 0.088, 0.042, 0.125, Vector3(0.0, -0.082, 0.132 * forward_sign), mats["dog_fur_dark"], Vector3.ZERO, 0.42)
		_add_sphere(head_group, 0.034, Vector3(0.0, -0.020, 0.228 * forward_sign), mats["dog_nose"], Vector3(1.18, 0.85, 0.85), 14, 8)

		# Two upright K9 German Shepherd pointed ears (slightly angled outward & forward)
		for sx in [-1.0, 1.0]:
			var ear := Node3D.new()
			ear.name = "DogEar_" + ("L" if sx < 0.0 else "R")
			ear.position = Vector3(sx * 0.098, 0.135, -0.012 * forward_sign)
			ear.rotation = Vector3(0.16 * forward_sign, sx * 0.18, -sx * 0.22)
			head_group.add_child(ear)
			_add_cyl(ear, 0.008, 0.056, 0.165, Vector3(0.0, 0.072, 0.0), mats["dog_fur_dark"], 0.0, 10)
			_add_cyl(ear, 0.005, 0.036, 0.125, Vector3(0.0, 0.062, 0.016 * forward_sign), mats["dog_ear_inner"], 0.0, 8)

		# Police SWAT tactical cap/helmet shell fitted cleanly between ears + front brim
		_add_sphere(head_group, 0.156, Vector3(0.0, 0.048, -0.016 * forward_sign), helmet_mat, Vector3(1.02, 0.72, 1.04), 18, 10)
		_add_rbox(head_group, 0.21, 0.022, 0.11, Vector3(0.0, 0.072, 0.125 * forward_sign), helmet_mat, Vector3(0.18 * forward_sign, 0.0, 0.0), 0.36)
		_add_rbox(head_group, 0.044, 0.040, 0.018, Vector3(0.0, 0.112, 0.132 * forward_sign), mats["ct_badge"], Vector3.ZERO, 0.30)

		# Glowing cyan police tactical goggles
		visor_mesh = _add_capsule(head_group, 0.038, 0.225, Vector3(0.0, 0.030, 0.132 * forward_sign), visor_mat, Vector3(0.0, 0.0, PI * 0.5), 18, 6)
		visor_mesh.scale = Vector3(0.86, 1.0, 0.55)
	else:
		# === ROBBER CAT (Alley Cat Tactical) ===
		# Sleek feline head & cream muzzle cheeks
		_add_sphere(head_group, 0.142, Vector3(0.0, 0.0, 0.0), mats["cat_fur"], Vector3(1.04, 0.96, 0.98), 18, 10)
		_add_sphere(head_group, 0.056, Vector3(-0.044, -0.044, 0.125 * forward_sign), mats["cat_fur_light"], Vector3(1.12, 0.85, 0.90), 12, 6)
		_add_sphere(head_group, 0.056, Vector3(0.044, -0.044, 0.125 * forward_sign), mats["cat_fur_light"], Vector3(1.12, 0.85, 0.90), 12, 6)
		_add_sphere(head_group, 0.044, Vector3(0.0, -0.078, 0.112 * forward_sign), mats["cat_fur_light"], Vector3(1.0, 0.72, 0.85), 12, 6)
		# Small triangular pink cat nose
		_add_sphere(head_group, 0.022, Vector3(0.0, -0.024, 0.168 * forward_sign), mats["cat_nose"], Vector3(1.15, 0.80, 0.80), 12, 6)

		# 6 Crisp White Cat Whiskers (3 each cheek)
		for sx in [-1.0, 1.0]:
			for wi in range(3):
				var wy: float = -0.030 - float(wi) * 0.015
				var wz_ang: float = (0.14 - float(wi) * 0.14) * sx
				_add_rbox(
					head_group,
					0.115,
					0.005,
					0.005,
					Vector3(sx * 0.125, wy, 0.118 * forward_sign),
					mats["cat_whisker"],
					Vector3(0.0, -sx * 0.25 * forward_sign, wz_ang),
					0.30
				)

		# Two sharp pointed triangular Cat Ears (wider base, crisp tips, pink inner triangle)
		for sx in [-1.0, 1.0]:
			var ear := Node3D.new()
			ear.name = "CatEar_" + ("L" if sx < 0.0 else "R")
			ear.position = Vector3(sx * 0.095, 0.112, 0.005 * forward_sign)
			ear.rotation = Vector3(0.06 * forward_sign, sx * 0.12, -sx * 0.34)
			head_group.add_child(ear)
			_add_cyl(ear, 0.006, 0.062, 0.150, Vector3(0.0, 0.066, 0.0), mats["cat_fur_dark"], 0.0, 8)
			_add_cyl(ear, 0.004, 0.040, 0.112, Vector3(0.0, 0.056, 0.018 * forward_sign), mats["cat_ear_inner"], 0.0, 8)

		# Robber street beanie cap fitted between ears + red bandana collar
		_add_sphere(head_group, 0.148, Vector3(0.0, 0.045, -0.014 * forward_sign), mats["t_bandana"], Vector3(1.03, 0.68, 1.02), 18, 10)
		_add_torus(head_group, 0.022, 0.148, Vector3(0.0, 0.058, -0.008 * forward_sign), mats["cat_fur_dark"], Vector3.ZERO, 18, 8)

		# Fierce slanted amber feline tactical eye-visor
		visor_mesh = _add_capsule(head_group, 0.032, 0.228, Vector3(0.0, 0.020, 0.130 * forward_sign), visor_mat, Vector3(0.0, 0.0, PI * 0.5), 18, 6)
		visor_mesh.scale = Vector3(0.88, 0.85, 0.55)
	return visor_mesh

static func build_player_shadow_body(team: GameTypes.Team = GameTypes.Team.CT) -> Dictionary:
	var mats := _get_mats()
	var root := Node3D.new()
	root.name = "PlayerShadowBody"

	var body_pivot := Node3D.new()
	body_pivot.name = "BodyPivot"
	root.add_child(body_pivot)

	var shadow_caster_mat: Material = mats["bot_pants"]

	var leg_l := Node3D.new()
	leg_l.position = Vector3(-0.145, 0.86, 0.0)
	var knee_l := _build_articulated_leg(leg_l, shadow_caster_mat, shadow_caster_mat, shadow_caster_mat, shadow_caster_mat, shadow_caster_mat, -1.0)
	body_pivot.add_child(leg_l)

	var leg_r := Node3D.new()
	leg_r.position = Vector3(0.145, 0.86, 0.0)
	var knee_r := _build_articulated_leg(leg_r, shadow_caster_mat, shadow_caster_mat, shadow_caster_mat, shadow_caster_mat, shadow_caster_mat, -1.0)
	body_pivot.add_child(leg_r)

	# Pelvis & species tail facing -Z (player forward)
	_add_capsule(body_pivot, 0.140, 0.42, Vector3(0, 0.89, 0), shadow_caster_mat, Vector3(0, 0, PI * 0.5), 12, 4)
	if team == GameTypes.Team.T:
		_add_capsule(body_pivot, 0.032, 0.42, Vector3(0, 0.82, 0.24), shadow_caster_mat, Vector3(0.75, 0, 0), 10, 4)
	else:
		_add_capsule(body_pivot, 0.038, 0.26, Vector3(0, 0.84, 0.20), shadow_caster_mat, Vector3(0.95, 0, 0), 10, 4)

	# Torso pivot rotated slightly into bladed FPS gun stance
	var torso_pivot := Node3D.new()
	torso_pivot.position = Vector3(0.0, 0.92, 0.0)
	torso_pivot.rotation.y = -0.34
	body_pivot.add_child(torso_pivot)

	_add_rbox(torso_pivot, 0.44, 0.54, 0.26, Vector3(0, 0.28, 0.0), shadow_caster_mat, Vector3.ZERO, 0.40)
	_add_rbox(torso_pivot, 0.28, 0.36, 0.15, Vector3(0, 0.30, 0.19), shadow_caster_mat, Vector3.ZERO, 0.42)

	var head_group := Node3D.new()
	head_group.position = Vector3(0.0, 0.72, 0.0)
	head_group.rotation.y = 0.34
	_build_species_head(head_group, team, shadow_caster_mat, shadow_caster_mat, mats, -1.0)
	torso_pivot.add_child(head_group)

	# Angled tactical arms holding rifle forward (-Z in player space)
	var arm_r := Node3D.new()
	arm_r.position = Vector3(0.24, 0.44, 0.06)
	arm_r.rotation.y = 0.34
	_add_limb_between(arm_r, Vector3.ZERO, Vector3(0.03, -0.14, -0.16), 0.064, shadow_caster_mat, 10)
	_add_limb_between(arm_r, Vector3(0.03, -0.14, -0.16), Vector3(-0.08, -0.08, -0.36), 0.056, shadow_caster_mat, 10)
	var gun_shadow := Node3D.new()
	gun_shadow.name = "GunShadow"
	_add_rbox(gun_shadow, 0.058, 0.086, 0.56, Vector3(-0.10, -0.04, -0.44), shadow_caster_mat, Vector3.ZERO, 0.35)
	_add_cyl(gun_shadow, 0.016, 0.018, 0.44, Vector3(-0.10, -0.02, -0.84), shadow_caster_mat, PI * 0.5, 10)
	arm_r.add_child(gun_shadow)
	torso_pivot.add_child(arm_r)

	# Support left arm reaching across to cradle barrel
	var arm_l := Node3D.new()
	arm_l.position = Vector3(-0.24, 0.44, -0.05)
	arm_l.rotation.y = 0.34
	_add_limb_between(arm_l, Vector3.ZERO, Vector3(-0.04, -0.14, -0.22), 0.064, shadow_caster_mat, 10)
	_add_limb_between(arm_l, Vector3(-0.04, -0.14, -0.22), Vector3(0.24, -0.08, -0.50), 0.056, shadow_caster_mat, 10)
	torso_pivot.add_child(arm_l)

	# Cast real directional sun shadow ONLY — invisible to first-person camera!
	_set_shadow_mode(body_pivot, GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY)

	var contact_shadow := MeshInstance3D.new()
	contact_shadow.mesh = _get_cyl_mesh(0.52, 0.52, 0.01, 16)
	contact_shadow.material_override = mats["bot_shadow"]
	contact_shadow.position = Vector3(0.0, 0.015, 0.0)
	contact_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(contact_shadow)

	return {
		"root": root,
		"body_pivot": body_pivot,
		"torso_pivot": torso_pivot,
		"head_group": head_group,
		"leg_l": leg_l,
		"leg_r": leg_r,
		"knee_l": knee_l,
		"knee_r": knee_r,
		"arm_r": arm_r,
		"arm_l": arm_l,
		"gun_shadow": gun_shadow,
		"contact_shadow": contact_shadow,
		"team": team,
	}

static func build_c4_bomb() -> Dictionary:
	var mats := _get_mats()
	var root := Node3D.new()
	root.name = "PlantedC4"

	_add_rbox(root, 0.30, 0.10, 0.20, Vector3(0.0, 0.05, 0.0), mats["awp_olive"], Vector3.ZERO, 0.25)
	_add_rbox(root, 0.16, 0.04, 0.12, Vector3(0.0, 0.11, 0.0), mats["polymer_black"], Vector3.ZERO, 0.20)
	var led_mat := StandardMaterial3D.new()
	led_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	led_mat.albedo_color = Color("#ff3b30")
	var led := _add_sphere(root, 0.028, Vector3(0.05, 0.135, 0.02), led_mat, Vector3.ONE, 10, 6)
	led.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var ring := _add_torus(root, 0.36, 0.42, Vector3(0.0, 0.025, 0.0), led_mat, Vector3.ZERO, 20, 6)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	return {
		"root": root,
		"led": led,
		"led_mat": led_mat,
		"ring": ring,
	}

static func build_grenade_projectile(kind: String) -> Node3D:
	var mats := _get_mats()
	var mesh := Node3D.new()
	var body := MeshInstance3D.new()
	body.mesh = _get_cyl_mesh(0.06, 0.06, 0.14, 10)
	body.material_override = mats["he_body"] if kind == "he_grenade" else mats["flash_body"]
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh.add_child(body)

	var band := MeshInstance3D.new()
	band.mesh = _get_cyl_mesh(0.064, 0.064, 0.03, 10)
	band.material_override = mats["he_band_glow"] if kind == "he_grenade" else mats["flash_band_glow"]
	band.position.y = 0.02
	band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh.add_child(band)
	return mesh

static func build_world_weapon_pickup(weapon_id: String) -> Node3D:
	var mats := _get_mats()
	var root := Node3D.new()
	root.name = "Pickup_" + weapon_id

	var ring := _add_torus(root, 0.34, 0.40, Vector3(0.0, 0.03, 0.0), mats["pickup_ring"], Vector3.ZERO, 20, 6)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var gun := Node3D.new()
	gun.name = "GunVisual"
	gun.position = Vector3(0.0, 0.16, 0.0)
	gun.rotation = Vector3(0.0, 0.0, PI * 0.42)
	root.add_child(gun)

	if weapon_id == "awp":
		_add_rbox(gun, 0.062, 0.088, 0.62, Vector3(0, 0, -0.04), mats["awp_olive"], Vector3.ZERO, 0.40)
		_add_rbox(gun, 0.056, 0.098, 0.28, Vector3(0, -0.018, 0.30), mats["awp_olive"], Vector3.ZERO, 0.42)
		_add_cyl(gun, 0.015, 0.018, 0.64, Vector3(0, 0.024, -0.58), mats["gunmetal_steel"], PI * 0.5, 14)
		_add_cyl(gun, 0.024, 0.020, 0.32, Vector3(0, 0.095, -0.05), mats["gunmetal_dark"], PI * 0.5, 14)
		_add_cyl(gun, 0.021, 0.021, 0.012, Vector3(0, 0.095, -0.21), mats["scope_glass"], PI * 0.5, 12)
	elif weapon_id == "ak47":
		_add_rbox(gun, 0.058, 0.078, 0.42, Vector3(0, 0, -0.04), mats["gunmetal_dark"], Vector3.ZERO, 0.38)
		_add_rbox(gun, 0.050, 0.088, 0.26, Vector3(0, -0.02, 0.26), mats["wood_walnut"], Vector3(0.12, 0, 0), 0.42)
		_add_capsule(gun, 0.030, 0.25, Vector3(0, 0.0, -0.32), mats["wood_walnut"], Vector3(PI * 0.5, 0, 0), 14, 5)
		_add_cyl(gun, 0.013, 0.014, 0.42, Vector3(0, 0.016, -0.56), mats["gunmetal_steel"], PI * 0.5, 12)
		_add_rbox(gun, 0.034, 0.19, 0.068, Vector3(0, -0.12, -0.12), mats["gunmetal_steel"], Vector3(0.30, 0, 0), 0.40)
	elif weapon_id == "m4a1s":
		_add_rbox(gun, 0.056, 0.076, 0.40, Vector3(0, 0, -0.04), mats["gunmetal_dark"], Vector3.ZERO, 0.38)
		_add_rbox(gun, 0.052, 0.078, 0.22, Vector3(0, -0.01, 0.25), mats["polymer_black"], Vector3.ZERO, 0.42)
		_add_capsule(gun, 0.030, 0.26, Vector3(0, 0.005, -0.32), mats["polymer_black"], Vector3(PI * 0.5, 0, 0), 14, 5)
		_add_cyl(gun, 0.021, 0.021, 0.30, Vector3(0, 0.010, -0.58), mats["gunmetal_steel"], PI * 0.5, 14)
		_add_rbox(gun, 0.032, 0.16, 0.060, Vector3(0, -0.11, -0.11), mats["gunmetal_steel"], Vector3(0.08, 0, 0), 0.38)
		_add_cyl(gun, 0.020, 0.020, 0.085, Vector3(0, 0.076, -0.05), mats["gunmetal_dark"], PI * 0.5, 12)
	elif weapon_id == "p90":
		_add_rbox(gun, 0.062, 0.098, 0.48, Vector3(0, 0, -0.04), mats["polymer_black"], Vector3.ZERO, 0.44)
		_add_capsule(gun, 0.026, 0.32, Vector3(0, 0.05, -0.04), mats["gunmetal_steel"], Vector3(PI * 0.5, 0, 0), 14, 5)
		_add_cyl(gun, 0.015, 0.015, 0.16, Vector3(0, 0.01, -0.34), mats["gunmetal_steel"], PI * 0.5, 12)
	elif weapon_id == "nova":
		_add_rbox(gun, 0.058, 0.076, 0.34, Vector3(0, 0, -0.02), mats["gunmetal_dark"], Vector3.ZERO, 0.40)
		_add_rbox(gun, 0.050, 0.088, 0.26, Vector3(0, -0.024, 0.24), mats["polymer_black"], Vector3(0.16, 0, 0), 0.44)
		_add_cyl(gun, 0.017, 0.017, 0.54, Vector3(0, 0.022, -0.40), mats["gunmetal_steel"], PI * 0.5, 14)
		_add_capsule(gun, 0.029, 0.20, Vector3(0, -0.014, -0.34), mats["polymer_black"], Vector3(PI * 0.5, 0, 0), 14, 5)
	elif weapon_id == "deagle":
		_add_rbox(gun, 0.048, 0.050, 0.28, Vector3(0, 0.01, -0.06), mats["gunmetal_dark"], Vector3.ZERO, 0.36)
		_add_rbox(gun, 0.052, 0.048, 0.32, Vector3(0, 0.04, -0.08), mats["chrome_slide"], Vector3.ZERO, 0.34)
		_add_capsule(gun, 0.024, 0.13, Vector3(0, -0.06, 0.03), mats["polymer_black"], Vector3(-0.28, 0, 0), 12, 4)
	else:
		_add_rbox(gun, 0.042, 0.040, 0.22, Vector3(0, 0.01, -0.04), mats["polymer_black"], Vector3.ZERO, 0.38)
		_add_rbox(gun, 0.044, 0.038, 0.24, Vector3(0, 0.036, -0.05), mats["gunmetal_dark"], Vector3.ZERO, 0.36)
		_add_cyl(gun, 0.017, 0.017, 0.20, Vector3(0, 0.030, -0.25), mats["gunmetal_steel"], PI * 0.5, 12)
		_add_capsule(gun, 0.020, 0.11, Vector3(0, -0.052, 0.03), mats["polymer_black"], Vector3(-0.25, 0, 0), 12, 4)

	return root

static func _attach_hitbox(parent: Node3D, size: Vector3, pos: Vector3, region: GameTypes.HitRegion, bot_id: String) -> Area3D:
	var area := Area3D.new()
	area.collision_layer = 2
	area.collision_mask = 0
	area.monitoring = false
	area.monitorable = true
	area.position = pos
	area.set_meta("hit_region", region)
	area.set_meta("bot_id", bot_id)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	area.add_child(col)
	parent.add_child(area)
	return area

static func build_bot_rig(bot_id: String, archetype: GameTypes.BotArchetype, team: GameTypes.Team = GameTypes.Team.T) -> Dictionary:
	var mats := _get_mats()
	var is_ct: bool = (team == GameTypes.Team.CT)
	var root := Node3D.new()
	root.name = "Bot_" + bot_id
	var body_pivot := Node3D.new()
	body_pivot.name = "BodyPivot"
	root.add_child(body_pivot)

	var primary_col := Color("#8c3e2c")
	if is_ct:
		primary_col = Color("#1e3a5f")
		if archetype == GameTypes.BotArchetype.ENTRY:
			primary_col = Color("#2563eb")
		elif archetype == GameTypes.BotArchetype.SNIPER:
			primary_col = Color("#1e4e5f")
	else:
		primary_col = Color("#8c3e2c")
		if archetype == GameTypes.BotArchetype.ANCHOR:
			primary_col = Color("#6e4c2e")
		elif archetype == GameTypes.BotArchetype.SNIPER:
			primary_col = Color("#4a5335")

	var armor_mat := _make_mat(primary_col, 0.70, 0.14)
	var pants_mat: Material = mats["bot_pants_ct"] if is_ct else mats["bot_pants_t"]
	var helmet_mat: Material = mats["bot_helmet"]
	var fur_mat: Material = mats["dog_fur"] if is_ct else mats["cat_fur_light"]
	var shoe_upper: Material = mats["ct_shoe_upper"] if is_ct else mats["t_shoe_upper"]
	var shoe_sole: Material = mats["ct_shoe_sole"] if is_ct else mats["t_shoe_sole"]
	var shoe_accent: Material = mats["ct_shoe_accent"] if is_ct else mats["t_shoe_accent"]

	var default_visor_col: Color = Color("#38bdf8") if is_ct else Color("#f59e0b")
	var visor_mat := _make_mat(default_visor_col, 0.22, 0.72)
	visor_mat.emission_enabled = true
	visor_mat.emission = default_visor_col.darkened(0.18)
	visor_mat.emission_energy_multiplier = 0.75

	# Sculpted Humanoid Legs with Articulated Knees & Detailed Sneakers/Boots
	var leg_l := Node3D.new()
	leg_l.name = "LegL"
	leg_l.position = Vector3(-0.145, 0.86, 0.0)
	var knee_l := _build_articulated_leg(leg_l, pants_mat, helmet_mat, shoe_upper, shoe_sole, shoe_accent, 1.0)
	_attach_hitbox(leg_l, Vector3(0.22, 0.86, 0.26), Vector3(0, -0.43, 0), GameTypes.HitRegion.LIMB, bot_id)
	body_pivot.add_child(leg_l)

	var leg_r := Node3D.new()
	leg_r.name = "LegR"
	leg_r.position = Vector3(0.145, 0.86, 0.0)
	var knee_r := _build_articulated_leg(leg_r, pants_mat, helmet_mat, shoe_upper, shoe_sole, shoe_accent, 1.0)
	_attach_hitbox(leg_r, Vector3(0.22, 0.86, 0.26), Vector3(0, -0.43, 0), GameTypes.HitRegion.LIMB, bot_id)
	body_pivot.add_child(leg_r)

	# Pelvis, Tactical Belt & Animated Species Tail
	_add_capsule(body_pivot, 0.140, 0.42, Vector3(0, 0.89, 0), pants_mat, Vector3(0, 0, PI * 0.5), 16, 5)
	_add_rbox(body_pivot, 0.45, 0.08, 0.29, Vector3(0, 0.92, 0.0), helmet_mat, Vector3.ZERO, 0.44)

	var tail_pivot := Node3D.new()
	tail_pivot.name = "TailPivot"
	tail_pivot.position = Vector3(0.0, 0.88, -0.16)
	body_pivot.add_child(tail_pivot)
	if is_ct:
		# Bushy K9 dog tail angled slightly down-back
		_add_limb_between(tail_pivot, Vector3.ZERO, Vector3(0.0, -0.10, -0.22), 0.042, mats["dog_fur_dark"], 10)
		_add_limb_between(tail_pivot, Vector3(0.0, -0.10, -0.22), Vector3(0.0, -0.04, -0.34), 0.030, mats["dog_fur"], 10)
	else:
		# Sleek S-curved robber cat tail
		_add_limb_between(tail_pivot, Vector3.ZERO, Vector3(0.0, -0.08, -0.22), 0.028, mats["cat_fur"], 10)
		_add_limb_between(tail_pivot, Vector3(0.0, -0.08, -0.22), Vector3(0.0, 0.06, -0.38), 0.023, mats["cat_fur_dark"], 10)

	# === INDEPENDENT UPPER-BODY TORSO PIVOT (rotates smoothly for torso twist, breathing & recoil!) ===
	var torso_pivot := Node3D.new()
	torso_pivot.name = "TorsoPivot"
	torso_pivot.position = Vector3(0.0, 0.92, 0.0)
	body_pivot.add_child(torso_pivot)

	# Chest, Tactical Vest, Mag Pouches & Backpack (angled slightly in bladed combat posture inside a sub-frame)
	# Base torso yaw offset ~22 deg bladed stance is driven smoothly by FpsGameController; keep torso local forward = +Z
	_add_rbox(torso_pivot, 0.45, 0.54, 0.26, Vector3(0, 0.28, 0.0), armor_mat, Vector3.ZERO, 0.44)
	_add_rbox(torso_pivot, 0.39, 0.40, 0.31, Vector3(0, 0.30, 0.02), helmet_mat, Vector3.ZERO, 0.42)
	for px in [-0.10, 0.0, 0.10]:
		_add_rbox(torso_pivot, 0.072, 0.125, 0.062, Vector3(px, 0.20, 0.165), armor_mat, Vector3.ZERO, 0.42)
	if is_ct:
		# Golden Police K9 chest badge
		_add_rbox(torso_pivot, 0.055, 0.065, 0.020, Vector3(0.11, 0.40, 0.168), mats["ct_badge"], Vector3.ZERO, 0.32)
	else:
		# Street robber scarf / bandana drape across collar
		_add_torus(torso_pivot, 0.030, 0.125, Vector3(0.0, 0.54, 0.01), mats["t_bandana"], Vector3.ZERO, 16, 8)
	_add_rbox(torso_pivot, 0.30, 0.38, 0.16, Vector3(0, 0.30, -0.19), pants_mat, Vector3.ZERO, 0.45)
	_add_capsule(torso_pivot, 0.052, 0.28, Vector3(0, 0.50, -0.19), armor_mat, Vector3(0, 0, PI * 0.5), 14, 5)
	# Fur neck
	_add_cyl(torso_pivot, 0.078, 0.092, 0.13, Vector3(0, 0.60, 0.0), mats["dog_fur"] if is_ct else mats["cat_fur"], 0.0, 14)
	_attach_hitbox(torso_pivot, Vector3(0.52, 0.68, 0.38), Vector3(0, 0.26, -0.02), GameTypes.HitRegion.CHEST, bot_id)

	# === INDEPENDENT HEAD GROUP (rotates smoothly to track targets / look around!) ===
	var head_group := Node3D.new()
	head_group.name = "HeadGroup"
	head_group.position = Vector3(0.0, 0.74, 0.0)
	var visor_mesh: MeshInstance3D = _build_species_head(head_group, team, helmet_mat, visor_mat, mats, 1.0)
	_attach_hitbox(head_group, Vector3(0.36, 0.34, 0.36), Vector3(0, 0.02, 0), GameTypes.HitRegion.HEAD, bot_id)
	torso_pivot.add_child(head_group)

	# === ANGLED TACTICAL FPS RIFLE STANCE (Bladed Right-Shoulder Aim Pose with 5-Finger Hands) ===
	# Weapon & both arms sit in `arm_r` (upper weapon rig) so aiming pitch & recoil move both hands + rifle together cleanly!
	var arm_r := Node3D.new()
	arm_r.name = "WeaponArmsPivot"
	arm_r.position = Vector3(0.0, 0.44, 0.04)
	torso_pivot.add_child(arm_r)

	# Weapon coordinates angled slightly inward across the chest from right shoulder toward forward +Z aim line
	var gun_root := Node3D.new()
	gun_root.name = "BotWeapon"
	# Placed slightly right of center, buttstock nestled against right shoulder, canted subtly (~8 deg roll) like CS tactical rifle stance
	gun_root.position = Vector3(0.11, -0.05, 0.34)
	gun_root.rotation = Vector3(0.02, -0.14, -0.14)
	arm_r.add_child(gun_root)

	var is_sniper: bool = (archetype == GameTypes.BotArchetype.SNIPER)
	var body_mat: Material = mats["awp_olive"] if is_sniper else (mats["gunmetal_dark"] if is_ct else mats["wood_walnut"])
	# Buttstock tucked solidly into right shoulder pocket
	_add_rbox(gun_root, 0.048, 0.095, 0.24, Vector3(0.0, -0.015, -0.25), body_mat, Vector3(-0.08, 0.0, 0.0), 0.40)
	# Receiver & dust cover
	_add_rbox(gun_root, 0.058, 0.082, 0.42, Vector3(0.0, 0.0, 0.04), mats["awp_olive"] if is_sniper else mats["gunmetal_dark"], Vector3.ZERO, 0.38)
	# Ergonomic pistol grip
	_add_capsule(gun_root, 0.022, 0.11, Vector3(0.0, -0.085, -0.07), mats["polymer_black"], Vector3(0.32, 0.0, 0.0), 12, 4)
	# Curved magazine
	_add_rbox(gun_root, 0.034, 0.145, 0.064, Vector3(0.0, -0.10, 0.11), mats["gunmetal_steel"], Vector3(-0.20, 0.0, 0.0), 0.38)
	# Handguard + Barrel
	_add_capsule(gun_root, 0.028, 0.24, Vector3(0.0, 0.0, 0.32), body_mat, Vector3(PI * 0.5, 0.0, 0.0), 14, 5)
	_add_cyl(gun_root, 0.015, 0.017, 0.56 if is_sniper else 0.36, Vector3(0.0, 0.012, 0.62 if is_sniper else 0.54), mats["gunmetal_steel"], PI * 0.5, 16)
	if is_sniper:
		_add_cyl(gun_root, 0.024, 0.020, 0.28, Vector3(0.0, 0.072, 0.08), mats["gunmetal_dark"], PI * 0.5, 16)
		_add_cyl(gun_root, 0.020, 0.020, 0.012, Vector3(0.0, 0.072, 0.22), mats["scope_glass"], PI * 0.5, 14)

	var muzzle_point := Node3D.new()
	muzzle_point.name = "MuzzlePoint"
	muzzle_point.position = Vector3(0.0, 0.012, 0.92 if is_sniper else 0.74)
	gun_root.add_child(muzzle_point)

	# Right shoulder -> bent right elbow -> right wrist gripping pistol grip + 5-finger hand
	var r_shoulder := Vector3(0.25, 0.02, -0.04)
	var r_elbow := Vector3(0.29, -0.16, 0.06)
	var r_wrist := Vector3(0.14, -0.13, 0.25)
	_add_sphere(arm_r, 0.098, r_shoulder, armor_mat, Vector3(1.0, 0.92, 1.0), 14, 8)
	_add_limb_between(arm_r, r_shoulder, r_elbow, 0.066, armor_mat, 14)
	_add_sphere(arm_r, 0.062, r_elbow, helmet_mat, Vector3.ONE, 12, 6)
	_add_limb_between(arm_r, r_elbow, r_wrist, 0.056, armor_mat, 14)
	var bot_hand_r := _build_five_finger_hand(
		arm_r,
		"BotRightHand",
		r_wrist,
		Vector3(0.08, PI - 0.18, -1.25),
		1.0,
		"grip",
		mats["glove"],
		fur_mat,
		mats["glove_knuckle"],
		1.12
	)

	# Left shoulder -> forward-angled left elbow -> left wrist cradling handguard + 5-finger hand
	var arm_l := Node3D.new()
	arm_l.name = "LeftSupportArm"
	arm_r.add_child(arm_l)
	var l_shoulder := Vector3(-0.25, 0.02, -0.02)
	var l_elbow := Vector3(-0.24, -0.15, 0.24)
	var l_wrist := Vector3(0.02, -0.09, 0.54)
	_add_sphere(arm_l, 0.098, l_shoulder, armor_mat, Vector3(1.0, 0.92, 1.0), 14, 8)
	_add_limb_between(arm_l, l_shoulder, l_elbow, 0.066, armor_mat, 14)
	_add_sphere(arm_l, 0.062, l_elbow, helmet_mat, Vector3.ONE, 12, 6)
	_add_limb_between(arm_l, l_elbow, l_wrist, 0.056, armor_mat, 14)
	var bot_hand_l := _build_five_finger_hand(
		arm_l,
		"BotLeftHand",
		l_wrist,
		Vector3(0.14, PI + 0.36, 0.50),
		-1.0,
		"cradle",
		mats["glove"],
		fur_mat,
		mats["glove_knuckle"],
		1.12
	)
	_attach_hitbox(torso_pivot, Vector3(0.20, 0.46, 0.24), Vector3(-0.28, 0.32, 0.10), GameTypes.HitRegion.LIMB, bot_id)

	# Grounded contact shadow disc
	var contact_shadow := MeshInstance3D.new()
	contact_shadow.mesh = _get_cyl_mesh(0.55, 0.55, 0.01, 16)
	contact_shadow.material_override = mats["bot_shadow"]
	contact_shadow.position = Vector3(0.0, 0.015, 0.0)
	contact_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(contact_shadow)

	return {
		"root": root,
		"body_pivot": body_pivot,
		"torso_pivot": torso_pivot,
		"tail_pivot": tail_pivot,
		"leg_l": leg_l,
		"leg_r": leg_r,
		"knee_l": knee_l,
		"knee_r": knee_r,
		"arm_r": arm_r,
		"arm_l": arm_l,
		"hand_r": bot_hand_r,
		"hand_l": bot_hand_l,
		"head_group": head_group,
		"visor_mesh": visor_mesh,
		"visor_mat": visor_mat,
		"armor_mat": armor_mat,
		"muzzle_point": muzzle_point,
		"contact_shadow": contact_shadow,
		"species": "dog" if is_ct else "cat",
	}
