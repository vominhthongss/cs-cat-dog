extends SceneTree

## Bakes the procedural Dog/Cat bot rigs into skinned GLB models (1 mesh, up to 3 surfaces, 12 bones).
## Vertices near a joint are weighted to both bones so knees, hips, shoulders and neck bend smoothly.
## Run: godot --headless -s tools/export_bot_models.gd
## Surfaces: bot_base (sRGB vertex color + UV2 roughness/metallic), bot_armor and bot_visor (runtime-tinted materials).

func _initialize() -> void:
	var variants := [
		[GameTypes.Team.CT, false],
		[GameTypes.Team.CT, true],
		[GameTypes.Team.T, false],
		[GameTypes.Team.T, true],
	]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ProceduralModels.BOT_MODEL_DIR))
	for v in variants:
		var team: GameTypes.Team = v[0]
		var is_sniper: bool = v[1]
		var arch := GameTypes.BotArchetype.SNIPER if is_sniper else GameTypes.BotArchetype.ENTRY
		var rig: Dictionary = ProceduralModels.build_bot_rig_procedural("export", arch, team)
		var path := ProceduralModels.bot_model_path(team, is_sniper)
		var err := _export_rig(rig, path)
		print("%s -> %s" % [path, error_string(err)])
		rig["root"].free()
	quit()

func _rel_xform(node: Node3D, root: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var n: Node = node
	while n != root and n != null:
		t = (n as Node3D).transform * t
		n = n.get_parent()
	return t

func _export_rig(rig: Dictionary, path: String) -> Error:
	var root: Node3D = rig["root"]
	var bones: Array[String] = ProceduralModels.BOT_BONES
	var pivots: Array[Node3D] = []
	for bname in bones:
		pivots.append(rig[bname])

	var skel := Skeleton3D.new()
	skel.name = "Skeleton3D"
	var skin := Skin.new()
	for i in range(bones.size()):
		skel.add_bone(bones[i])
	for i in range(bones.size()):
		var parent_idx: int = pivots.find(pivots[i].get_parent())
		skel.set_bone_parent(i, parent_idx)
		skel.set_bone_rest(i, pivots[i].transform)
		skel.reset_bone_pose(i)
		skin.add_named_bind(bones[i], _rel_xform(pivots[i], root).affine_inverse())

	# Surface buckets: 0 = base, 1 = armor, 2 = visor
	var buckets: Array = []
	for _b in range(3):
		buckets.append({
			"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(),
			"uv2": PackedVector2Array(), "b": PackedInt32Array(), "w": PackedFloat32Array(), "i": PackedInt32Array(),
		})
	var piece_count: int = 0
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = node
		if mi == rig["contact_shadow"]:
			continue
		var bone_idx: int = -1
		var anc: Node = mi.get_parent()
		while anc != null and anc != root:
			bone_idx = pivots.find(anc)
			if bone_idx >= 0:
				break
			anc = anc.get_parent()
		if bone_idx < 0:
			push_error("Mesh not under a bone pivot: " + str(mi.get_path()))
			continue
		piece_count += 1
		var xf := _rel_xform(mi, root)
		var nbasis := xf.basis.inverse().transposed()
		var flip: bool = xf.basis.determinant() < 0.0
		for si in range(mi.mesh.get_surface_count()):
			var mat: Material = mi.material_override
			if mat == null:
				mat = mi.get_surface_override_material(si)
			if mat == null:
				mat = mi.mesh.surface_get_material(si)
			var bucket_idx: int = 0
			if mat == rig["armor_mat"]:
				bucket_idx = 1
			elif mat == rig["visor_mat"]:
				bucket_idx = 2
			var col := Color.WHITE
			var uv2 := Vector2(1.0, 0.0)
			if bucket_idx == 0:
				var sm: StandardMaterial3D = mat
				# sRGB in vertex color (8-bit friendly); shader converts to linear
				col = Color(sm.albedo_color.r, sm.albedo_color.g, sm.albedo_color.b, 1.0)
				var lin: Color = sm.albedo_color.srgb_to_linear()
				if sm.emission_enabled:
					var e: Color = sm.emission.srgb_to_linear() * sm.emission_energy_multiplier
					var k: float = clampf((e.r + e.g + e.b) / maxf(lin.r + lin.g + lin.b, 0.001), 0.0, 1.0)
					col.a = 1.0 - k
				uv2 = Vector2(sm.roughness, sm.metallic)
			var b: Dictionary = buckets[bucket_idx]
			var arrays: Array = mi.mesh.surface_get_arrays(si)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			var base: int = (b["v"] as PackedVector3Array).size()
			for vi in range(verts.size()):
				b["v"].append(xf * verts[vi])
				b["n"].append((nbasis * norms[vi]).normalized() if norms.size() == verts.size() else Vector3.UP)
				b["c"].append(col)
				b["uv2"].append(uv2)
				b["b"].append_array(PackedInt32Array([bone_idx, 0, 0, 0]))
				b["w"].append_array(PackedFloat32Array([1.0, 0.0, 0.0, 0.0]))
			var idx = arrays[Mesh.ARRAY_INDEX]
			var tri: PackedInt32Array = idx if idx != null and (idx as PackedInt32Array).size() > 0 else PackedInt32Array(range(verts.size()))
			for t in range(0, tri.size(), 3):
				if flip:
					b["i"].append_array(PackedInt32Array([base + tri[t], base + tri[t + 2], base + tri[t + 1]]))
				else:
					b["i"].append_array(PackedInt32Array([base + tri[t], base + tri[t + 1], base + tri[t + 2]]))

	_smooth_joint_weights(buckets, pivots, root)

	var mesh := ArrayMesh.new()
	var names := [ProceduralModels.BOT_SURFACE_BASE, ProceduralModels.BOT_SURFACE_ARMOR, ProceduralModels.BOT_SURFACE_VISOR]
	var total_verts: int = 0
	for bi in range(3):
		var b: Dictionary = buckets[bi]
		if (b["v"] as PackedVector3Array).is_empty():
			continue
		var arr: Array = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = b["v"]
		arr[Mesh.ARRAY_NORMAL] = b["n"]
		arr[Mesh.ARRAY_COLOR] = b["c"]
		arr[Mesh.ARRAY_TEX_UV2] = b["uv2"]
		arr[Mesh.ARRAY_BONES] = b["b"]
		arr[Mesh.ARRAY_WEIGHTS] = b["w"]
		arr[Mesh.ARRAY_INDEX] = b["i"]
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var placeholder := StandardMaterial3D.new()
		placeholder.resource_name = names[bi]
		placeholder.vertex_color_use_as_albedo = true
		mesh.surface_set_material(mesh.get_surface_count() - 1, placeholder)
		total_verts += (b["v"] as PackedVector3Array).size()

	var scene_root := Node3D.new()
	scene_root.name = "BotModel"
	scene_root.add_child(skel)
	skel.owner = scene_root
	var body := MeshInstance3D.new()
	body.name = "Body"
	body.mesh = mesh
	body.skin = skin
	skel.add_child(body)
	body.owner = scene_root
	body.skeleton = NodePath("..")
	print("  merged %d pieces -> %d surfaces, %d vertices" % [piece_count, mesh.get_surface_count(), total_verts])

	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_scene(scene_root, state)
	if err == OK:
		err = doc.write_to_filesystem(state, ProjectSettings.globalize_path(path))
	scene_root.free()
	return err

## Nửa bề rộng vùng uốn mềm quanh mỗi khớp (m) và bán kính ảnh hưởng.
const JOINT_BLEND := {"knee_l": 0.08, "knee_r": 0.08, "leg_l": 0.07, "leg_r": 0.07, "foot_l": 0.035, "foot_r": 0.035,
	"torso_pivot": 0.09, "head_group": 0.05, "arm_r": 0.06, "arm_l": 0.06, "tail_pivot": 0.05}
const JOINT_RADIUS := 0.24

## Đỉnh gần khớp được chia trọng số cho xương con và xương cha (smoothstep theo trục xương con),
## nên chỗ gập uốn cong liền mạch thay vì gãy khúc. Bộ giáp/kính (surface 1, 2) giữ cứng.
func _smooth_joint_weights(buckets: Array, pivots: Array[Node3D], root: Node3D) -> void:
	var n: int = pivots.size()
	var parent := PackedInt32Array()
	var joint: Array[Vector3] = []
	var sums: Array[Vector3] = []
	var counts := PackedInt32Array()
	for i in range(n):
		parent.append(pivots.find(pivots[i].get_parent()))
		joint.append(_rel_xform(pivots[i], root).origin)
		sums.append(Vector3.ZERO)
		counts.append(0)
	var base: Dictionary = buckets[0]
	var verts: PackedVector3Array = base["v"]
	var bones: PackedInt32Array = base["b"]
	for vi in range(verts.size()):
		var bi: int = bones[vi * 4]
		sums[bi] += verts[vi]
		counts[bi] += 1
	var axis: Array[Vector3] = []
	for i in range(n):
		var c: Vector3 = sums[i] / float(maxi(1, counts[i]))
		var ax: Vector3 = c - joint[i]
		axis.append(ax.normalized() if ax.length() > 0.001 else Vector3.DOWN)
	var weights: PackedFloat32Array = base["w"]
	var blended: int = 0
	for vi in range(verts.size()):
		var v: Vector3 = verts[vi]
		var own: int = bones[vi * 4]
		# Ứng viên: khớp của chính xương này (với cha) và khớp của các xương con
		var best_j: int = -1
		var best_d: float = JOINT_RADIUS
		for j in range(n):
			if parent[j] < 0 or not JOINT_BLEND.has(String(ProceduralModels.BOT_BONES[j])):
				continue
			if j != own and parent[j] != own:
				continue
			var d: float = v.distance_to(joint[j])
			if d < best_d:
				best_d = d
				best_j = j
		if best_j < 0:
			continue
		var h: float = float(JOINT_BLEND[String(ProceduralModels.BOT_BONES[best_j])])
		var sd: float = (v - joint[best_j]).dot(axis[best_j])
		var w_child: float = smoothstep(-h, h, sd)
		# Đỉnh của xương con chỉ nhả bớt trọng số cho xương cha, và ngược lại
		if own == best_j:
			w_child = maxf(w_child, 0.5) if sd > 0.0 else w_child
		else:
			w_child = minf(w_child, 0.5) if sd < 0.0 else w_child
		if w_child <= 0.001 or w_child >= 0.999:
			continue
		var p: int = parent[best_j]
		bones[vi * 4] = best_j
		bones[vi * 4 + 1] = p
		weights[vi * 4] = w_child
		weights[vi * 4 + 1] = 1.0 - w_child
		blended += 1
	base["b"] = bones
	base["w"] = weights
	print("  smooth-weighted %d / %d vertices" % [blended, verts.size()])
