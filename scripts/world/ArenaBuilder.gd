class_name ArenaBuilder
extends RefCounted

## Builds themed 3D arenas for all 6 maps (Watering Can & Team Battle): backyard, water park, kitchen, bedroom, bathroom, garage

static func build_arena(parent: Node3D, textures: Dictionary, map_id: String = MapData.DEFAULT_MAP_ID) -> Node3D:
	var map_spec: Dictionary = MapData.get_map(map_id)
	var theme: Dictionary = map_spec["theme"]
	var half_size: float = float(map_spec["half_size"])
	var floor_span: float = (half_size + 2.0) * 2.0

	var arena_root := Node3D.new()
	arena_root.name = "Arena"
	parent.add_child(arena_root)

	_setup_environment_and_lighting(arena_root, theme)

	# Extended outer terrain (240x240m)
	var outer_mat := StandardMaterial3D.new()
	outer_mat.albedo_color = theme["outer_floor"]
	outer_mat.roughness = 0.96
	outer_mat.metallic = 0.0
	outer_mat.metallic_specular = 0.16
	_add_plane(arena_root, Vector2(240.0, 240.0), Vector3(0.0, -0.03, 0.0), outer_mat)

	# Playable Arena Floor
	var floor_mat := StandardMaterial3D.new()
	var floor_tex_key: String = String(theme.get("floor_tex", "sandstone"))
	floor_mat.albedo_texture = textures.get(floor_tex_key, textures["sandstone"])
	floor_mat.albedo_color = theme.get("floor_tint", Color.WHITE)
	var tile_count: float = floor_span / 3.0
	floor_mat.uv1_scale = Vector3(tile_count, tile_count, 1.0)
	floor_mat.roughness = 0.92
	floor_mat.metallic = 0.0
	floor_mat.metallic_specular = 0.20
	_add_plane(arena_root, Vector2(floor_span, floor_span), Vector3(0.0, 0.0, 0.0), floor_mat)

	# Bomb Site Decals & Zone Rings (only on Bomb Defusal maps)
	var sites: Array = map_spec.get("bomb_sites", [])
	for site in sites:
		var lbl: String = String(site["label"])
		var spos: Vector3 = site["pos"]
		var tex: Texture2D = textures["site_a"] if lbl == "A" else textures["site_b"]
		_add_site_decal(arena_root, tex, Vector3(spos.x, spos.y + 0.025, spos.z))

	# Shared themed prop materials
	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_texture = textures["concrete"]
	wall_mat.albedo_color = theme.get("wall_tint", Color.WHITE)
	wall_mat.uv1_scale = Vector3(2.0, 1.0, 1.0)
	wall_mat.roughness = 0.90
	wall_mat.metallic = 0.0
	wall_mat.metallic_specular = 0.22

	var trim_mat := StandardMaterial3D.new()
	trim_mat.albedo_color = theme.get("trim_color", Color("#5d4b39"))
	trim_mat.roughness = 0.80
	trim_mat.metallic = 0.08
	trim_mat.metallic_specular = 0.28

	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_texture = textures["wood"]
	wood_mat.roughness = 0.84
	wood_mat.metallic = 0.02
	wood_mat.metallic_specular = 0.24

	var sandbag_mat := StandardMaterial3D.new()
	sandbag_mat.albedo_color = Color("#877355") if map_id != "snow_outpost" else Color("#9aa9b8")
	sandbag_mat.roughness = 0.95
	sandbag_mat.metallic = 0.0
	sandbag_mat.metallic_specular = 0.14

	var barrel_mat := StandardMaterial3D.new()
	barrel_mat.albedo_color = Color("#8c2d23") if map_id != "night_refinery" else Color("#475569")
	barrel_mat.roughness = 0.46
	barrel_mat.metallic = 0.56

	var style: String = String(theme.get("style", ""))
	var props: Array = map_spec["props"]
	var container_mats: Dictionary = {}
	for p in props:
		var group := Node3D.new()
		group.name = p["id"]
		var px: float = float(p["x"])
		var py: float = float(p["y"])
		var pz: float = float(p["z"])
		var w: float = float(p["w"])
		var h: float = float(p["h"])
		var d: float = float(p["d"])
		var kind: String = p["kind"]
		group.position = Vector3(px, py, pz)

		if not style.is_empty() and _build_styled_prop(group, style, kind, w, h, d, p, textures):
			pass
		elif kind == "wall" or kind == "arch" or kind == "ramp_block":
			_add_box(group, Vector3(w, h, d), Vector3(0, h * 0.5, 0), wall_mat)
			_add_box(group, Vector3(w + 0.14, 0.14, d + 0.14), Vector3(0, h - 0.05, 0), trim_mat)
		elif kind == "crate":
			_add_box(group, Vector3(w, h, d), Vector3(0, h * 0.5, 0), wood_mat)
			_add_box(group, Vector3(w + 0.04, 0.10, d + 0.04), Vector3(0, h * 0.5, 0), trim_mat)
		elif kind == "container":
			var tint: Color = p.get("tint", Color("#334d5c"))
			var c_mat: StandardMaterial3D = container_mats.get(tint, null)
			if c_mat == null:
				c_mat = StandardMaterial3D.new()
				c_mat.albedo_color = tint.darkened(0.08)
				c_mat.albedo_texture = textures["metal"]
				c_mat.uv1_scale = Vector3(2.0, 1.0, 1.0)
				c_mat.roughness = 0.54
				c_mat.metallic = 0.48
				container_mats[tint] = c_mat
			_add_box(group, Vector3(w, h, d), Vector3(0, h * 0.5, 0), c_mat)
			var corners := [
				Vector2(-w * 0.5 + 0.08, -d * 0.5 + 0.08),
				Vector2(w * 0.5 - 0.08, -d * 0.5 + 0.08),
				Vector2(-w * 0.5 + 0.08, d * 0.5 - 0.08),
				Vector2(w * 0.5 - 0.08, d * 0.5 - 0.08),
			]
			for c in corners:
				_add_box(group, Vector3(0.16, h + 0.04, 0.16), Vector3(c.x, h * 0.5, c.y), trim_mat)
		elif kind == "sandbag":
			var rows: int = 3
			var count: int = 4
			var bag_w: float = w / float(count)
			var bag_h: float = h / float(rows)
			for r in range(rows):
				for i in range(count):
					var offset_x: float = 0.05 if r % 2 == 0 else -0.05
					var bag := MeshInstance3D.new()
					var cap := CapsuleMesh.new()
					cap.radius = minf(bag_h * 0.52, d * 0.48)
					cap.height = maxf(cap.radius * 2.0 + 0.04, bag_w * 0.96)
					cap.radial_segments = 8
					cap.rings = 2
					bag.mesh = cap
					bag.material_override = sandbag_mat
					bag.position = Vector3(-w * 0.5 + bag_w * (float(i) + 0.5) + offset_x, (float(r) + 0.5) * bag_h, 0.0)
					bag.rotation.z = PI * 0.5
					group.add_child(bag)
		elif kind == "barrel":
			_add_cyl(group, w * 0.5, w * 0.5, h, Vector3(0, h * 0.5, 0), barrel_mat, 12)
			for ry_frac in [0.28, 0.72]:
				_add_cyl(group, w * 0.52, w * 0.52, maxf(0.08, h * 0.06), Vector3(0, h * ry_frac, 0), trim_mat, 12)

		arena_root.add_child(group)

	# Perimeter Compound Walls
	var wall_offset: float = half_size + 0.5
	var wall_len: float = (half_size + 1.0) * 2.0
	var wall_h: float = 5.5 if map_id == "killhouse" else 4.2
	var perim_specs := [
		[Vector3(0.0, wall_h * 0.5, -wall_offset), Vector3(wall_len, wall_h, 1.5)],
		[Vector3(0.0, wall_h * 0.5, wall_offset), Vector3(wall_len, wall_h, 1.5)],
		[Vector3(-wall_offset, wall_h * 0.5, 0.0), Vector3(1.5, wall_h, wall_len)],
		[Vector3(wall_offset, wall_h * 0.5, 0.0), Vector3(1.5, wall_h, wall_len)],
	]
	var perim_mat: Material = _perimeter_material(style, textures, wall_mat)
	for ps in perim_specs:
		_add_box(arena_root, ps[1], ps[0], perim_mat)

	if not _build_style_landmark(arena_root, String(theme.get("landmark", "")), half_size):
		_build_landmark(arena_root, String(theme.get("landmark", "watchtower")), half_size, wall_mat, trim_mat, barrel_mat)

	# Map trong nhà (bếp, phòng ngủ, phòng tắm, gara) không có đồi núi phía xa.
	if style in ["kitchen", "bedroom", "bathroom", "garage"]:
		return arena_root

	# Distant Backdrop Silhouette (Canyon Rocks / Ice Peaks / Harbor Stacks)
	var rock_mesh := SphereMesh.new()
	rock_mesh.radius = 1.0
	rock_mesh.height = 2.0
	rock_mesh.radial_segments = 10
	rock_mesh.rings = 6
	var rock_mat := StandardMaterial3D.new()
	rock_mat.albedo_color = theme.get("rock_color", Color("#927454"))
	rock_mat.roughness = 0.96
	rock_mat.metallic = 0.0
	rock_mat.metallic_specular = 0.15
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "BackdropRidges"
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = rock_mesh
	mm.instance_count = 32
	for i in range(32):
		var angle: float = (float(i) / 32.0) * TAU
		var dist: float = half_size + 18.0 + float(i % 4) * 14.0
		var pos := Vector3(cos(angle) * dist, 2.0 + float(i % 3) * 1.6, sin(angle) * dist)
		var height_boost: float = 1.5 if map_id == "snow_outpost" else 1.0
		var scl := Vector3(6.0 + float(i % 5) * 2.5, (5.0 + float(i % 4) * 3.5) * height_boost, 6.0 + float((i + 2) % 5) * 2.2)
		var basis := Basis(Vector3.UP, angle * 1.7).scaled(scl)
		mm.set_instance_transform(i, Transform3D(basis, pos))
	mmi.multimesh = mm
	mmi.material_override = rock_mat
	arena_root.add_child(mmi)

	return arena_root

static func _perimeter_material(style: String, textures: Dictionary, fallback: Material) -> Material:
	match style:
		"backyard":
			return _tmat(textures["wood"], Color("#d9a46a"), Vector3(24.0, 2.0, 1.0), 0.85)
		"waterpark":
			return _tmat(textures["pool_tiles"], Color.WHITE, Vector3(30.0, 3.0, 1.0), 0.35)
		"kitchen":
			return _smat("#f3e3c3", 0.8)
		"bedroom":
			return _smat("#c5cae9", 0.85)
		"bathroom":
			return _tmat(textures["bath_tiles"], Color("#9fd8dc"), Vector3(24.0, 3.0, 1.0), 0.4)
		"garage":
			return _smat("#8a6f5a", 0.9)
	return fallback

static func _build_landmark(parent: Node3D, kind: String, half_size: float, wall_mat: Material, trim_mat: Material, accent_mat: Material) -> void:
	var lm := Node3D.new()
	lm.name = "MapLandmark"
	if kind == "harbor_crane":
		lm.position = Vector3(16.0, 0.0, -half_size - 3.5)
		_add_box(lm, Vector3(2.2, 16.0, 2.2), Vector3(-6.0, 8.0, 0.0), accent_mat)
		_add_box(lm, Vector3(2.2, 16.0, 2.2), Vector3(6.0, 8.0, 0.0), accent_mat)
		_add_box(lm, Vector3(22.0, 1.8, 2.2), Vector3(0.0, 16.2, 0.0), trim_mat)
	elif kind == "citadel_dome":
		lm.position = Vector3(0.0, 0.0, -half_size - 3.0)
		_add_box(lm, Vector3(8.5, 9.5, 8.5), Vector3(0.0, 4.75, 0.0), wall_mat)
		var dome := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 4.2
		sm.height = 6.2
		dome.mesh = sm
		dome.material_override = trim_mat
		dome.position = Vector3(0.0, 9.6, 0.0)
		lm.add_child(dome)
	elif kind == "radar_tower":
		lm.position = Vector3(-12.0, 0.0, -half_size - 2.5)
		_add_box(lm, Vector3(4.0, 10.0, 4.0), Vector3(0.0, 5.0, 0.0), wall_mat)
		_add_cyl(lm, 0.22, 0.32, 6.0, Vector3(0.0, 13.0, 0.0), trim_mat, 12)
		var dish := MeshInstance3D.new()
		var dm := CylinderMesh.new()
		dm.top_radius = 2.6
		dm.bottom_radius = 0.6
		dm.height = 0.7
		dish.mesh = dm
		dish.material_override = accent_mat
		dish.position = Vector3(0.0, 15.2, 0.6)
		dish.rotation.x = 0.85
		lm.add_child(dish)
	elif kind == "warehouse_truss":
		for tz in [-12.0, 0.0, 12.0]:
			_add_box(lm, Vector3(half_size * 2.0 + 1.0, 0.65, 0.85), Vector3(0.0, 6.2, tz), trim_mat)
	elif kind == "refinery_stack":
		lm.position = Vector3(14.0, 0.0, -half_size - 3.0)
		_add_cyl(lm, 1.4, 2.2, 18.0, Vector3(0.0, 9.0, 0.0), wall_mat, 18)
		_add_cyl(lm, 1.55, 1.55, 0.9, Vector3(0.0, 15.5, 0.0), trim_mat, 18)
		var flare := MeshInstance3D.new()
		var fm := SphereMesh.new()
		fm.radius = 0.9
		flare.mesh = fm
		var fmat := StandardMaterial3D.new()
		fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		fmat.albedo_color = Color("#f59e0b")
		flare.material_override = fmat
		flare.position = Vector3(0.0, 18.6, 0.0)
		flare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lm.add_child(flare)
	else:
		# Default North Watchtower (Dust Sector)
		lm.position = Vector3(-10.0, 0.0, -half_size - 0.5)
		_add_box(lm, Vector3(4.5, 11.0, 4.5), Vector3(0.0, 5.5, 0.0), wall_mat)
		_add_box(lm, Vector3(5.2, 1.2, 5.2), Vector3(0.0, 11.4, 0.0), trim_mat)
		_add_cyl(lm, 0.08, 0.14, 4.5, Vector3(1.2, 13.8, 0.0), accent_mat, 14)
	parent.add_child(lm)

static func _setup_environment_and_lighting(parent: Node3D, theme: Dictionary) -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = theme["sky_top"]
	sky_mat.sky_horizon_color = theme["sky_horizon"]
	sky_mat.sky_curve = 0.14
	sky_mat.ground_bottom_color = theme["ground_bottom"]
	sky_mat.ground_horizon_color = theme["ground_horizon"]
	sky_mat.ground_curve = 0.08
	sky_mat.sun_angle_max = 16.0
	sky_mat.sun_curve = 0.10

	var sky := Sky.new()
	sky.sky_material = sky_mat

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.65
	env.ambient_light_color = theme["ambient"]
	env.ambient_light_energy = float(theme["ambient_energy"])
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY

	env.fog_enabled = true
	env.fog_light_color = theme["fog_color"]
	env.fog_light_energy = 0.65
	env.fog_density = float(theme["fog_density"])

	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.88
	env.tonemap_white = 4.2
	env.glow_enabled = false

	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	we.environment = env
	parent.add_child(we)

	var sun := DirectionalLight3D.new()
	sun.name = "SunLight"
	sun.light_color = theme["sun_color"]
	sun.light_energy = float(theme["sun_energy"])
	sun.shadow_enabled = true
	sun.shadow_bias = 0.025
	sun.shadow_normal_bias = 1.15
	sun.shadow_blur = 1.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 45.0
	sun.look_at_from_position(theme["sun_pos"], Vector3.ZERO, Vector3.UP)
	parent.add_child(sun)

	var rim := DirectionalLight3D.new()
	rim.name = "RimLight"
	rim.light_color = theme["rim_color"]
	rim.light_energy = float(theme["rim_energy"])
	rim.shadow_enabled = false
	rim.look_at_from_position(Vector3(-26.0, 18.0, -30.0), Vector3.ZERO, Vector3.UP)
	parent.add_child(rim)

static func _add_plane(parent: Node3D, size: Vector2, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

static func _add_site_decal(parent: Node3D, tex: Texture2D, pos: Vector3) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1, 1, 1, 0.84)
	mat.roughness = 0.92
	var mi := _add_plane(parent, Vector2(3.4, 3.4), pos, mat)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

static func _add_cyl(parent: Node3D, rt: float, rb: float, h: float, pos: Vector3, mat: Material, seg: int) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = rt
	mesh.bottom_radius = rb
	mesh.height = h
	mesh.radial_segments = seg
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

# ---------------------------------------------------------------------------
# Water Cat Dog: đồ vật theo bối cảnh. Hình dạng nằm gọn trong khung va chạm (w x h x d) của prop
# nên bố cục, chỗ núp và bot AI giữ nguyên như map cũ.
# ---------------------------------------------------------------------------

static var _style_mats: Dictionary = {}

static func _smat(hex: String, rough: float = 0.6, metal: float = 0.0) -> StandardMaterial3D:
	var key := "%s|%s|%s" % [hex, rough, metal]
	if _style_mats.has(key):
		return _style_mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.roughness = rough
	m.metallic = metal
	_style_mats[key] = m
	return m

static func _tmat(tex: Texture2D, tint: Color, uv: Vector3, rough: float = 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.albedo_color = tint
	m.uv1_scale = uv
	m.roughness = rough
	return m

static func _clear_water_mat() -> StandardMaterial3D:
	if _style_mats.has("__water"):
		return _style_mats["__water"]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.20, 0.65, 0.95, 0.80)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.05
	_style_mats["__water"] = m
	return m

static func _add_sphere(parent: Node3D, r: float, pos: Vector3, mat: Material, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 12
	sm.rings = 6
	mi.mesh = sm
	mi.material_override = mat
	mi.position = pos
	mi.scale = scl
	parent.add_child(mi)
	return mi

static func _add_torus(parent: Node3D, inner_r: float, outer_r: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = inner_r
	tm.outer_radius = outer_r
	tm.rings = 16
	tm.ring_segments = 8
	mi.mesh = tm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

## Trục dài của prop: true nếu dài theo X.
static func _long_x(w: float, d: float) -> bool:
	return w >= d

static func _build_styled_prop(g: Node3D, style: String, kind: String, w: float, h: float, d: float, p: Dictionary, textures: Dictionary) -> bool:
	var tint: Color = p.get("tint", Color("#5c7a99"))
	match style:
		"backyard":
			return _prop_backyard(g, kind, w, h, d, tint, textures)
		"waterpark":
			return _prop_waterpark(g, kind, w, h, d, tint)
		"kitchen":
			return _prop_kitchen(g, kind, w, h, d, tint)
		"bedroom":
			return _prop_bedroom(g, kind, w, h, d, tint)
		"bathroom":
			return _prop_bathroom(g, kind, w, h, d, tint)
		"garage":
			return _prop_garage(g, kind, w, h, d, tint)
	return false

# --- Đồ dùng chung -----------------------------------------------------------

static func _cardboard_box(g: Node3D, w: float, h: float, d: float) -> void:
	_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat("#c49a6c", 0.9))
	_add_box(g, Vector3(w + 0.02, h * 0.08, d * 0.22), Vector3(0, h, 0), _smat("#e8d3a8", 0.7))
	_add_box(g, Vector3(w * 0.22, h * 0.6, d + 0.02), Vector3(-w * 0.22, h * 0.5, 0), _smat("#a87c50", 0.9))

static func _plank_wall(g: Node3D, w: float, h: float, d: float, wood: String, dark: String) -> void:
	_add_box(g, Vector3(w, h, d * 0.55), Vector3(0, h * 0.5, 0), _smat(dark, 0.9))
	var along_x := _long_x(w, d)
	var span: float = w if along_x else d
	var n: int = maxi(2, int(span / 0.32))
	var pw: float = span / float(n)
	for i in range(n):
		var off: float = -span * 0.5 + pw * (float(i) + 0.5)
		var ph: float = h * (1.0 if i % 2 == 0 else 0.96)
		var size := Vector3(pw * 0.86, ph, d) if along_x else Vector3(w, ph, pw * 0.86)
		var pos := Vector3(off, ph * 0.5, 0) if along_x else Vector3(0, ph * 0.5, off)
		_add_box(g, size, pos, _smat(wood, 0.85))

static func _tiled_block(g: Node3D, w: float, h: float, d: float, tex: Texture2D, tint: Color, trim: String) -> void:
	_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _tmat(tex, tint, Vector3(maxf(1.0, maxf(w, d) / 1.2), maxf(1.0, h / 1.2), 1.0), 0.4))
	_add_box(g, Vector3(w + 0.10, 0.12, d + 0.10), Vector3(0, h - 0.04, 0), _smat(trim, 0.4))

static func _rounded_bag_row(g: Node3D, w: float, h: float, d: float, colors: Array) -> void:
	var along_x := _long_x(w, d)
	var span: float = w if along_x else d
	var depth: float = d if along_x else w
	var n: int = maxi(2, int(span / 0.9))
	var bw: float = span / float(n)
	for i in range(n):
		var off: float = -span * 0.5 + bw * (float(i) + 0.5)
		var bag := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.radius = minf(depth * 0.48, h * 0.5)
		cap.height = maxf(cap.radius * 2.0 + 0.02, h)
		cap.radial_segments = 10
		cap.rings = 3
		bag.mesh = cap
		bag.material_override = _smat(String(colors[i % colors.size()]), 0.85)
		bag.position = Vector3(off, h * 0.5, 0) if along_x else Vector3(0, h * 0.5, off)
		bag.scale = Vector3(bw / (cap.radius * 2.0), 1.0, 1.0) if along_x else Vector3(1.0, 1.0, bw / (cap.radius * 2.0))
		g.add_child(bag)

static func _gable_roof(g: Node3D, w: float, h0: float, rh: float, d: float, mat: Material) -> void:
	var along_x := _long_x(w, d)
	var pm := PrismMesh.new()
	pm.size = Vector3(d if along_x else w, rh, w if along_x else d)
	var mi := MeshInstance3D.new()
	mi.mesh = pm
	mi.material_override = mat
	mi.position = Vector3(0, h0 + rh * 0.5, 0)
	if along_x:
		mi.rotation.y = PI * 0.5
	g.add_child(mi)

# --- Sân sau nhà -------------------------------------------------------------

static func _prop_backyard(g: Node3D, kind: String, w: float, h: float, d: float, tint: Color, textures: Dictionary) -> bool:
	match kind:
		"wall":
			_plank_wall(g, w, h, d, "#d7a46b", "#8a5a32")
			_add_box(g, Vector3(w + 0.06, 0.10, d + 0.06), Vector3(0, h * 0.62, 0), _smat("#a8743f", 0.85))
		"arch":
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat("#a8743f", 0.85))
			for i in range(int(w / 0.8)):
				_add_sphere(g, 0.32, Vector3(-w * 0.5 + 0.4 + 0.8 * i, -0.05, 0), _smat("#4caf50", 0.9), Vector3(1.0, 0.7, d / 0.7))
		"ramp_block":
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _tmat(textures["wood"], Color("#d9a46a"), Vector3(maxf(1.0, w / 1.5), maxf(1.0, d / 1.5), 1.0)))
		"crate":
			_cardboard_box(g, w, h, d)
		"container":
			var hw: float = h * 0.72
			_add_box(g, Vector3(w, hw, d), Vector3(0, hw * 0.5, 0), _smat(tint.lightened(0.25).to_html(false), 0.8))
			_gable_roof(g, w, hw, h - hw, d, _smat("#b23a2e", 0.7))
			var along_x := _long_x(w, d)
			var door := Vector3(minf(w, d) * 0.4, hw * 0.62, 0.04)
			if along_x:
				_add_box(g, door, Vector3(0, door.y * 0.5, d * 0.5 + 0.01), _smat("#2b1d14", 0.9))
			else:
				_add_box(g, Vector3(0.04, door.y, door.x), Vector3(w * 0.5 + 0.01, door.y * 0.5, 0), _smat("#2b1d14", 0.9))
		"sandbag":
			_rounded_bag_row(g, w, h, d, ["#e57373", "#ffb74d", "#81c784", "#64b5f6"])
		"barrel":
			_add_cyl(g, w * 0.5, w * 0.36, h * 0.62, Vector3(0, h * 0.31, 0), _smat("#c8643b", 0.85), 14)
			_add_cyl(g, w * 0.53, w * 0.53, h * 0.08, Vector3(0, h * 0.62, 0), _smat("#a84f2c", 0.85), 14)
			_add_sphere(g, w * 0.5, Vector3(0, h * 0.78, 0), _smat("#43a047", 0.9), Vector3(1.0, 0.75, 1.0))
		_:
			return false
	return true

# --- Công viên nước ----------------------------------------------------------

static func _prop_waterpark(g: Node3D, kind: String, w: float, h: float, d: float, tint: Color) -> bool:
	var bright: Array = ["#ff7043", "#ffca28", "#26c6da", "#ec407a", "#66bb6a"]
	match kind:
		"wall":
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat("#e0f2f7", 0.45))
			_add_box(g, Vector3(w + 0.04, h * 0.18, d + 0.04), Vector3(0, h * 0.18, 0), _smat("#0288d1", 0.4))
			_add_box(g, Vector3(w + 0.08, 0.14, d + 0.08), Vector3(0, h - 0.05, 0), _smat("#ffca28", 0.4))
		"arch":
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat("#ff7043", 0.4))
			for i in range(int(w / 1.2)):
				_add_cyl(g, 0.08, 0.12, 0.25, Vector3(-w * 0.5 + 0.6 + 1.2 * i, -0.12, 0), _smat("#26c6da", 0.4), 10)
		"ramp_block":
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat("#4fc3f7", 0.4))
			_add_box(g, Vector3(w + 0.06, 0.10, d + 0.06), Vector3(0, h - 0.03, 0), _smat("#f5f5f5", 0.4))
		"crate":
			_add_box(g, Vector3(w, h * 0.55, d), Vector3(0, h * 0.275, 0), _smat("#f5f5f5", 0.5))
			_add_box(g, Vector3(w * 0.96, h * 0.22, d * 0.96), Vector3(0, h * 0.66, 0), _smat("#29b6f6", 0.6))
			_add_box(g, Vector3(w * 0.96, h * 0.45, d * 0.25), Vector3(0, h * 0.78, -d * 0.36), _smat("#29b6f6", 0.6))
		"container":
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat(tint.lightened(0.35).to_html(false), 0.4))
			var along_x := _long_x(w, d)
			var span: float = w if along_x else d
			for i in range(int(span / 1.1)):
				var off: float = -span * 0.5 + 0.55 + 1.1 * i
				var col: String = bright[i % bright.size()]
				if along_x:
					_add_box(g, Vector3(0.5, h + 0.02, d + 0.02), Vector3(off, h * 0.5, 0), _smat(col, 0.4))
				else:
					_add_box(g, Vector3(w + 0.02, h + 0.02, 0.5), Vector3(0, h * 0.5, off), _smat(col, 0.4))
			_add_box(g, Vector3(w * 0.9, 0.06, d * 0.9), Vector3(0, h + 0.01, 0), _clear_water_mat())
		"sandbag":
			_rounded_bag_row(g, w, h, d, bright)
		"barrel":
			var rings: int = maxi(2, int(h / 0.32))
			for i in range(rings):
				var t := _add_torus(g, w * 0.18, w * 0.5, Vector3(0, h / float(rings) * (float(i) + 0.5), 0), _smat("#ff5252" if i % 2 == 0 else "#fafafa", 0.5))
				t.scale.y = (h / float(rings)) / (w * 0.32)
			_add_cyl(g, w * 0.2, w * 0.2, h, Vector3(0, h * 0.5, 0), _smat("#fafafa", 0.5), 10)
		_:
			return false
	return true

# --- Nhà bếp -----------------------------------------------------------------

static func _prop_kitchen(g: Node3D, kind: String, w: float, h: float, d: float, tint: Color) -> bool:
	match kind:
		"wall":
			_add_box(g, Vector3(w, h * 0.92, d), Vector3(0, h * 0.46, 0), _smat("#a9714b", 0.75))
			_add_box(g, Vector3(w + 0.10, h * 0.08, d + 0.10), Vector3(0, h * 0.96, 0), _smat("#eceff1", 0.3))
			var along_x := _long_x(w, d)
			var span: float = w if along_x else d
			for i in range(int(span / 1.0)):
				var off: float = -span * 0.5 + 0.5 + 1.0 * i
				if along_x:
					_add_box(g, Vector3(0.9, h * 0.8, 0.02), Vector3(off, h * 0.46, d * 0.5 + 0.01), _smat("#c08a5f", 0.7))
					_add_box(g, Vector3(0.22, 0.05, 0.05), Vector3(off, h * 0.75, d * 0.5 + 0.04), _smat("#cfd8dc", 0.3, 0.8))
				else:
					_add_box(g, Vector3(0.02, h * 0.8, 0.9), Vector3(w * 0.5 + 0.01, h * 0.46, off), _smat("#c08a5f", 0.7))
					_add_box(g, Vector3(0.05, 0.05, 0.22), Vector3(w * 0.5 + 0.04, h * 0.75, off), _smat("#cfd8dc", 0.3, 0.8))
		"arch":
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat("#8d5a34", 0.7))
			for i in range(int(w / 0.9)):
				_add_cyl(g, 0.14, 0.12, 0.30, Vector3(-w * 0.5 + 0.45 + 0.9 * i, h + 0.15, 0), _smat(["#ef5350", "#ffca28", "#66bb6a"][i % 3], 0.5), 10)
		"ramp_block":
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat("#d7a86e", 0.75))
			_add_box(g, Vector3(w + 0.04, 0.06, d + 0.04), Vector3(0, h - 0.02, 0), _smat("#b8864f", 0.75))
		"crate":
			var cols: Array = ["#fdd835", "#ef5350", "#42a5f5", "#ab47bc"]
			var c: String = cols[int(absf(w * 7.0 + d * 3.0)) % cols.size()]
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat(c, 0.6))
			_add_box(g, Vector3(w * 0.7, h * 0.35, d + 0.02), Vector3(0, h * 0.55, 0), _smat("#fafafa", 0.6))
			_add_sphere(g, minf(w, h) * 0.12, Vector3(0, h * 0.55, d * 0.5 + 0.02), _smat("#ff9800", 0.6), Vector3(1.0, 1.0, 0.2))
		"container":
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat("#eceff1", 0.35))
			_add_box(g, Vector3(w + 0.02, 0.04, d + 0.02), Vector3(0, h * 0.62, 0), _smat("#90a4ae", 0.4))
			var along_x := _long_x(w, d)
			if along_x:
				_add_box(g, Vector3(0.06, h * 0.25, 0.06), Vector3(w * 0.35, h * 0.80, d * 0.5 + 0.04), _smat("#90a4ae", 0.3, 0.8))
				_add_box(g, Vector3(0.06, h * 0.30, 0.06), Vector3(w * 0.35, h * 0.32, d * 0.5 + 0.04), _smat("#90a4ae", 0.3, 0.8))
				_add_box(g, Vector3(0.4, 0.3, 0.02), Vector3(-w * 0.2, h * 0.8, d * 0.5 + 0.01), _smat(tint.lightened(0.3).to_html(false), 0.5))
			else:
				_add_box(g, Vector3(0.06, h * 0.25, 0.06), Vector3(w * 0.5 + 0.04, h * 0.80, d * 0.35), _smat("#90a4ae", 0.3, 0.8))
				_add_box(g, Vector3(0.06, h * 0.30, 0.06), Vector3(w * 0.5 + 0.04, h * 0.32, d * 0.35), _smat("#90a4ae", 0.3, 0.8))
				_add_box(g, Vector3(0.02, 0.3, 0.4), Vector3(w * 0.5 + 0.01, h * 0.8, -d * 0.2), _smat(tint.lightened(0.3).to_html(false), 0.5))
		"sandbag":
			_rounded_bag_row(g, w, h, d, ["#d7a15e", "#c98c47", "#f5e6c8"])
		"barrel":
			_add_cyl(g, w * 0.5, w * 0.46, h * 0.86, Vector3(0, h * 0.43, 0), _smat("#b0bec5", 0.25, 0.85), 18)
			_add_cyl(g, w * 0.52, w * 0.52, h * 0.06, Vector3(0, h * 0.89, 0), _smat("#90a4ae", 0.25, 0.85), 18)
			_add_sphere(g, w * 0.08, Vector3(0, h * 0.96, 0), _smat("#212121", 0.4))
			_add_box(g, Vector3(w * 1.25, h * 0.06, w * 0.12), Vector3(0, h * 0.7, 0), _smat("#212121", 0.5))
		_:
			return false
	return true

# --- Phòng chủ (phòng ngủ) ---------------------------------------------------

static func _prop_bedroom(g: Node3D, kind: String, w: float, h: float, d: float, tint: Color) -> bool:
	match kind:
		"wall":
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat("#8d6e63", 0.7))
			_add_box(g, Vector3(w + 0.02, 0.08, d + 0.02), Vector3(0, h * 0.5, 0), _smat("#6d4c41", 0.7))
			_add_box(g, Vector3(w + 0.06, 0.12, d + 0.06), Vector3(0, h - 0.04, 0), _smat("#5d4037", 0.7))
		"arch":
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat("#a1887f", 0.7))
		"ramp_block":
			var layers: int = maxi(1, int(h / 0.18))
			var cols: Array = ["#ef5350", "#42a5f5", "#66bb6a", "#ffca28", "#ab47bc"]
			for i in range(layers):
				var lh: float = h / float(layers)
				_add_box(g, Vector3(w * (0.96 + 0.04 * float(i % 2)), lh * 0.96, d * (0.97 + 0.03 * float(i % 2))), Vector3(0, lh * (float(i) + 0.5), 0), _smat(cols[i % cols.size()], 0.7))
		"crate":
			_add_box(g, Vector3(w, h * 0.82, d), Vector3(0, h * 0.41, 0), _smat("#ff8a65", 0.7))
			_add_box(g, Vector3(w + 0.06, h * 0.2, d + 0.06), Vector3(0, h * 0.9, 0), _smat("#f4511e", 0.7))
		"container":
			var along_x := _long_x(w, d)
			_add_box(g, Vector3(w, h * 0.30, d), Vector3(0, h * 0.15, 0), _smat("#8d6e63", 0.7))
			_add_box(g, Vector3(w * 0.98, h * 0.30, d * 0.98), Vector3(0, h * 0.45, 0), _smat("#fafafa", 0.85))
			_add_box(g, Vector3(w * 0.99, h * 0.22, d * 0.99), Vector3(0, h * 0.62, 0), _smat(tint.lightened(0.35).to_html(false), 0.9))
			if along_x:
				_add_box(g, Vector3(0.2, h, d), Vector3(-w * 0.5 + 0.1, h * 0.5, 0), _smat("#6d4c41", 0.7))
				_add_sphere(g, d * 0.3, Vector3(-w * 0.5 + 0.6, h * 0.78, 0), _smat("#fafafa", 0.9), Vector3(0.6, 0.4, 1.3))
			else:
				_add_box(g, Vector3(w, h, 0.2), Vector3(0, h * 0.5, -d * 0.5 + 0.1), _smat("#6d4c41", 0.7))
				_add_sphere(g, w * 0.3, Vector3(0, h * 0.78, -d * 0.5 + 0.6), _smat("#fafafa", 0.9), Vector3(1.3, 0.4, 0.6))
		"sandbag":
			_rounded_bag_row(g, w, h, d, ["#f8bbd0", "#bbdefb", "#fff9c4", "#c8e6c9"])
		"barrel":
			_add_cyl(g, w * 0.5, w * 0.44, h * 0.9, Vector3(0, h * 0.45, 0), _smat("#ffb74d", 0.7), 14)
			_add_torus(g, w * 0.42, w * 0.52, Vector3(0, h * 0.9, 0), _smat("#fb8c00", 0.7))
			_add_sphere(g, w * 0.2, Vector3(w * 0.1, h * 0.9, 0), _smat("#e53935", 0.5))
			_add_box(g, Vector3(w * 0.3, w * 0.3, w * 0.3), Vector3(-w * 0.12, h * 0.9, w * 0.1), _smat("#42a5f5", 0.6))
		_:
			return false
	return true

# --- Phòng tắm ---------------------------------------------------------------

static func _prop_bathroom(g: Node3D, kind: String, w: float, h: float, d: float, tint: Color) -> bool:
	match kind:
		"wall":
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat("#80cbc4", 0.4))
			_add_box(g, Vector3(w + 0.04, h * 0.4, d + 0.04), Vector3(0, h * 0.2, 0), _smat("#26a69a", 0.4))
			_add_box(g, Vector3(w + 0.06, 0.08, d + 0.06), Vector3(0, h * 0.4, 0), _smat("#00838f", 0.3))
		"arch":
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat("#cfd8dc", 0.25, 0.8))
			for i in range(int(w / 1.6)):
				_add_box(g, Vector3(0.9, 0.8, 0.06), Vector3(-w * 0.5 + 0.8 + 1.6 * i, -0.4, 0), _smat(["#f48fb1", "#80deea", "#fff59d"][i % 3], 0.9))
		"ramp_block":
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat("#80cbc4", 0.8))
			_add_box(g, Vector3(w + 0.04, 0.05, d + 0.04), Vector3(0, h - 0.02, 0), _smat("#4db6ac", 0.8))
		"crate":
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat("#e1f5fe", 0.5))
			_add_sphere(g, minf(w, d) * 0.22, Vector3(0, h + 0.02, 0), _smat("#ffffff", 0.9), Vector3(1.0, 0.8, 1.0))
		"container":
			var along_x := _long_x(w, d)
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat("#fafafa", 0.25))
			_add_box(g, Vector3(w * 0.86, 0.06, d * 0.80), Vector3(0, h - 0.06, 0), _clear_water_mat())
			for k in range(6):
				_add_sphere(g, minf(w, d) * 0.10, Vector3((float(k % 3) - 1.0) * w * 0.2, h + 0.02, (float(k / 3) - 0.5) * d * 0.3), _smat("#ffffff", 0.95))
			if along_x:
				_add_cyl(g, 0.06, 0.06, 0.5, Vector3(w * 0.5 - 0.25, h + 0.25, 0), _smat("#b0bec5", 0.2, 0.9), 10)
			else:
				_add_cyl(g, 0.06, 0.06, 0.5, Vector3(0, h + 0.25, d * 0.5 - 0.25), _smat("#b0bec5", 0.2, 0.9), 10)
		"sandbag":
			_rounded_bag_row(g, w, h, d, ["#f48fb1", "#80deea", "#fff59d", "#ce93d8"])
		"barrel":
			_add_cyl(g, w * 0.5, w * 0.42, h * 0.95, Vector3(0, h * 0.475, 0), _smat("#4fc3f7", 0.5), 14)
			_add_torus(g, w * 0.44, w * 0.52, Vector3(0, h * 0.95, 0), _smat("#0288d1", 0.5))
			_add_sphere(g, w * 0.32, Vector3(0, h * 0.95, 0), _smat("#ffffff", 0.95), Vector3(1.0, 0.5, 1.0))
		_:
			return false
	return true

# --- Gara ban đêm ------------------------------------------------------------

static func _prop_garage(g: Node3D, kind: String, w: float, h: float, d: float, tint: Color) -> bool:
	match kind:
		"wall":
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat("#6d4c41", 0.9))
			for i in range(int(h / 0.9)):
				_add_box(g, Vector3(w + 0.06, 0.06, d + 0.06), Vector3(0, 0.5 + 0.9 * i, 0), _smat("#90a4ae", 0.4, 0.7))
		"arch":
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat("#f9a825", 0.5, 0.4))
			_add_box(g, Vector3(w + 0.02, h * 0.3, d + 0.02), Vector3(0, h * 0.5, 0), _smat("#212121", 0.6))
		"ramp_block":
			_add_box(g, Vector3(w, h, d), Vector3(0, h * 0.5, 0), _smat("#78909c", 0.6, 0.5))
			_add_box(g, Vector3(w + 0.04, 0.06, d + 0.04), Vector3(0, h - 0.02, 0), _smat("#f9a825", 0.5))
		"crate":
			_add_box(g, Vector3(w, h * 0.85, d), Vector3(0, h * 0.425, 0), _smat("#d32f2f", 0.45, 0.3))
			_add_box(g, Vector3(w * 0.6, h * 0.12, d * 0.12), Vector3(0, h * 0.92, 0), _smat("#212121", 0.5))
			_add_box(g, Vector3(w + 0.02, h * 0.04, d + 0.02), Vector3(0, h * 0.55, 0), _smat("#b71c1c", 0.45))
		"container":
			var along_x := _long_x(w, d)
			var body_h: float = h * 0.5
			var c_mat := _smat(tint.lightened(0.15).to_html(false), 0.3, 0.6)
			_add_box(g, Vector3(w, body_h, d), Vector3(0, body_h * 0.5 + h * 0.08, 0), c_mat)
			var cab := Vector3(w * 0.55, h - body_h - h * 0.08, d * 0.9) if along_x else Vector3(w * 0.9, h - body_h - h * 0.08, d * 0.55)
			_add_box(g, cab, Vector3(0, body_h + h * 0.08 + cab.y * 0.5, 0), c_mat)
			_add_box(g, cab * Vector3(1.02, 0.62, 1.02), Vector3(0, body_h + h * 0.08 + cab.y * 0.55, 0), _smat("#263238", 0.1, 0.3))
			var r: float = h * 0.17
			var span: float = (w if along_x else d) * 0.32
			var side: float = (d if along_x else w) * 0.5
			for sx in [-1.0, 1.0]:
				for sz in [-1.0, 1.0]:
					var wheel := _add_cyl(g, r, r, 0.22, Vector3(sx * span, r, sz * side) if along_x else Vector3(sz * side, r, sx * span), _smat("#212121", 0.8), 14)
					if along_x:
						wheel.rotation.x = PI * 0.5
					else:
						wheel.rotation.z = PI * 0.5
			var light_pos := Vector3(w * 0.5 + 0.01, body_h * 0.8, d * 0.3) if along_x else Vector3(w * 0.3, body_h * 0.8, d * 0.5 + 0.01)
			_add_sphere(g, 0.12, light_pos, _smat("#fff59d", 0.2))
		"sandbag":
			var along_x := _long_x(w, d)
			var span: float = w if along_x else d
			var n: int = maxi(2, int(span / 0.8))
			for i in range(n):
				var off: float = -span * 0.5 + span / float(n) * (float(i) + 0.5)
				var t := _add_torus(g, h * 0.22, h * 0.5, Vector3(off, h * 0.5, 0) if along_x else Vector3(0, h * 0.5, off), _smat("#212121", 0.85))
				if along_x:
					t.rotation.x = PI * 0.5
				else:
					t.rotation.z = PI * 0.5
		"barrel":
			_add_cyl(g, w * 0.5, w * 0.5, h * 0.9, Vector3(0, h * 0.45, 0), _smat("#1e88e5", 0.4, 0.3), 14)
			_add_cyl(g, w * 0.52, w * 0.52, h * 0.08, Vector3(0, h * 0.9, 0), _smat("#b0bec5", 0.3, 0.8), 14)
			_add_box(g, Vector3(w * 0.5, h * 0.25, w * 0.08), Vector3(0, h * 1.0, 0), _smat("#212121", 0.5))
		_:
			return false
	return true

## Cột mốc nhìn thấy từ xa cho từng bối cảnh (thay tháp canh / cẩu cảng cũ).
static func _build_style_landmark(parent: Node3D, kind: String, half_size: float) -> bool:
	var lm := Node3D.new()
	lm.name = "MapLandmark"
	match kind:
		"house":
			lm.position = Vector3(-6.0, 0.0, -half_size - 7.0)
			_add_box(lm, Vector3(16.0, 7.0, 9.0), Vector3(0, 3.5, 0), _smat("#fff3e0", 0.8))
			_gable_roof(lm, 16.0, 7.0, 3.5, 9.0, _smat("#c0392b", 0.7))
			_add_box(lm, Vector3(2.2, 3.6, 0.2), Vector3(0, 1.8, 4.55), _smat("#6d4c41", 0.8))
			for wx in [-5.0, 5.0]:
				_add_box(lm, Vector3(2.4, 2.0, 0.2), Vector3(wx, 4.2, 4.55), _smat("#81d4fa", 0.1))
		"slide_tower":
			lm.position = Vector3(16.0, 0.0, -half_size - 5.0)
			_add_box(lm, Vector3(5.0, 12.0, 5.0), Vector3(0, 6.0, 0), _smat("#ffca28", 0.4))
			for i in range(5):
				var seg := _add_cyl(lm, 1.0, 1.0, 4.0, Vector3(-3.0 - i * 2.2, 10.0 - i * 2.2, 2.0), _smat(["#ff7043", "#26c6da", "#ec407a"][i % 3], 0.3), 14)
				seg.rotation = Vector3(0.0, 0.0, 0.8)
		"kitchen_window":
			lm.position = Vector3(0.0, 0.0, -half_size - 1.2)
			_add_box(lm, Vector3(18.0, 9.0, 0.6), Vector3(0, 8.5, 0), _smat("#8d5a34", 0.7))
			_add_box(lm, Vector3(16.0, 7.0, 0.3), Vector3(0, 8.5, 0.2), _smat("#b3e5fc", 0.1))
			_add_box(lm, Vector3(0.4, 7.0, 0.5), Vector3(0, 8.5, 0.3), _smat("#8d5a34", 0.7))
		"bed_lamp":
			lm.position = Vector3(-12.0, 0.0, -half_size - 3.0)
			_add_cyl(lm, 0.5, 1.6, 0.6, Vector3(0, 0.3, 0), _smat("#5c6bc0", 0.5), 16)
			_add_cyl(lm, 0.25, 0.25, 9.0, Vector3(0, 5.0, 0), _smat("#cfd8dc", 0.3, 0.8), 12)
			var shade_mat := StandardMaterial3D.new()
			shade_mat.albedo_color = Color("#fff59d")
			shade_mat.emission_enabled = true
			shade_mat.emission = Color("#fff176")
			shade_mat.emission_energy_multiplier = 0.6
			_add_cyl(lm, 1.6, 3.0, 3.0, Vector3(0, 10.5, 0), shade_mat, 18)
		"bath_mirror":
			lm.position = Vector3(0.0, 0.0, -half_size - 1.0)
			_add_box(lm, Vector3(14.0, 8.0, 0.4), Vector3(0, 9.0, 0), _smat("#00838f", 0.3))
			_add_box(lm, Vector3(13.0, 7.0, 0.2), Vector3(0, 9.0, 0.2), _smat("#e0f7fa", 0.02, 0.9))
		"garage_door":
			lm.position = Vector3(0.0, 0.0, -half_size - 1.0)
			_add_box(lm, Vector3(16.0, 9.0, 0.5), Vector3(0, 4.5, 0), _smat("#b0bec5", 0.4, 0.6))
			for i in range(8):
				_add_box(lm, Vector3(16.2, 0.12, 0.6), Vector3(0, 0.6 + 1.1 * i, 0.05), _smat("#78909c", 0.4, 0.6))
		_:
			lm.free()
			return false
	parent.add_child(lm)
	return true
