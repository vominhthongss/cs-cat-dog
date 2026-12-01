class_name ArenaBuilder
extends RefCounted

## Builds themed 3D tactical arenas for all 6 maps (Bomb Defusal & Team Battle)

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

		if kind == "wall" or kind == "arch" or kind == "ramp_block":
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
	for ps in perim_specs:
		_add_box(arena_root, ps[1], ps[0], wall_mat)

	_build_landmark(arena_root, String(theme.get("landmark", "watchtower")), half_size, wall_mat, trim_mat, barrel_mat)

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
