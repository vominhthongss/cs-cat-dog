extends SceneTree

## Xuất các model dựng bằng code của Water Cat Dog ra file GLB (mở được bằng Blender để chỉnh tay).
## Run: godot --headless --path . -s tools/export_water_models.gd
## Kết quả:
##   assets/models/guns/<súng>.glb                 (game load file này cho súng; sửa trong Blender là đổi trong game)
##   assets/models/weapons/<vũ khí>_<dog|cat>.glb  (súng nước 2 bộ màu, xương, khô cá, bong bóng, bình tưới)
##   assets/models/props/<bối cảnh>_<loại>.glb      (đồ vật map theo từng bối cảnh)
## Súng được game load từ assets/models/guns/; các model còn lại game vẫn dựng bằng code lúc chạy.

const WEAPON_DIR := "res://assets/models/weapons/"
const PROP_DIR := "res://assets/models/props/"
const GUN_IDS: Array[String] = ["ak47", "m4a1s", "awp", "p90", "nova", "deagle", "usps"]
const PROP_SIZES: Dictionary = {
	"wall": Vector3(6.0, 3.0, 1.2),
	"arch": Vector3(8.0, 1.2, 2.0),
	"ramp_block": Vector3(4.0, 1.1, 4.0),
	"crate": Vector3(2.2, 1.6, 2.2),
	"container": Vector3(6.6, 2.8, 2.8),
	"sandbag": Vector3(3.4, 1.1, 1.1),
	"barrel": Vector3(1.0, 1.3, 1.0),
}
const STYLES: Array[String] = ["backyard", "waterpark", "kitchen", "bedroom", "bathroom", "garage"]

func _initialize() -> void:
	if "--maps-only" in OS.get_cmdline_user_args():
		print("[export_water_models] Exported %d map GLB files." % _export_maps())
		quit()
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(WEAPON_DIR))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PROP_DIR))
	var count: int = 0
	for palette in ["dog", "cat"]:
		for wid in GUN_IDS:
			var root := Node3D.new()
			root.name = "%s_%s" % [wid, palette]
			ProceduralModels._build_water_gun(root, wid, ProceduralModels.water_gun_mats(palette))
			count += _save(root, WEAPON_DIR + "%s_%s.glb" % [wid, palette])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ProceduralModels.GUN_GLB_DIR))
	for wid in GUN_IDS:
		var gun := Node3D.new()
		gun.name = wid
		var built: Dictionary = ProceduralModels._build_water_gun(gun, wid, ProceduralModels.water_gun_mats("dog"))
		var mp := Node3D.new()
		mp.name = "MuzzlePoint"
		mp.position = built["muzzle"]
		gun.add_child(mp)
		count += _save(gun, ProceduralModels.GUN_GLB_DIR + "%s.glb" % wid)
	for team in [GameTypes.Team.CT, GameTypes.Team.T]:
		ProceduralModels.merge_enabled = false
		var claw: Dictionary = ProceduralModels.build_view_model("karambit", team)
		ProceduralModels.merge_enabled = true
		var claw_root: Node3D = claw["root"]
		var arm: Node3D = claw_root.get_node("ClawR")
		claw_root.remove_child(arm)
		arm.transform = Transform3D.IDENTITY
		claw_root.free()
		count += _save(arm, WEAPON_DIR + ("claw_dog.glb" if team == GameTypes.Team.CT else "claw_cat.glb"))
	for kind in ["he_grenade", "flashbang", "smoke_grenade"]:
		var b := Node3D.new()
		b.name = kind
		ProceduralModels._build_bubble_item(b, kind, Vector3.ZERO, 0.08)
		count += _save(b, WEAPON_DIR + "%s.glb" % kind)
	count += _save(ProceduralModels.build_c4_bomb()["root"], WEAPON_DIR + "giant_watering_can.glb")

	var textures: Dictionary = ProceduralTextures.create_texture_set()
	for style in STYLES:
		for kind in PROP_SIZES.keys():
			var sz: Vector3 = PROP_SIZES[kind]
			var g := Node3D.new()
			g.name = "%s_%s" % [style, kind]
			if ArenaBuilder._build_styled_prop(g, style, kind, sz.x, sz.y, sz.z, {"tint": Color("#3b82f6")}, textures):
				count += _save(g, PROP_DIR + "%s_%s.glb" % [style, kind])
			else:
				g.free()
	count += _export_maps()
	print("[export_water_models] Exported %d GLB files." % count)
	quit()

func _export_maps() -> int:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ArenaBuilder.MAP_GLB_DIR))
	var textures: Dictionary = ProceduralTextures.create_texture_set()
	var n: int = 0
	for map_id in MapData.MAP_ORDER:
		var objs: Node3D = ArenaBuilder.build_map_objects(textures, map_id)
		objs.name = "Map_" + map_id
		n += _save(objs, ArenaBuilder.map_glb_path(map_id))
	return n

func _own(node: Node, owner_node: Node) -> void:
	for c in node.get_children():
		c.owner = owner_node
		_own(c, owner_node)

func _save(root: Node3D, path: String) -> int:
	_own(root, root)
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_scene(root, state)
	if err == OK:
		err = doc.write_to_filesystem(state, ProjectSettings.globalize_path(path))
	root.free()
	if err != OK:
		push_error("GLB export failed: %s (%s)" % [path, error_string(err)])
		return 0
	return 1
