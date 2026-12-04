extends SceneTree

## Chụp icon vũ khí từ model 3D (dựng giống hệt súng/bong bóng đang cầm trên tay) cho Buy Menu và HUD.
## Súng nằm ngang, nòng chĩa sang phải, nền trong suốt. Súng có 2 bộ màu theo phe (dog/cat).
## Cần có màn hình để render 3D (máy có desktop, hoặc xvfb-run trên Linux):
##   godot --path . --rendering-driver opengl3 -s tools/render_weapon_icons.gd
##   xvfb-run -a godot --path . --rendering-driver opengl3 -s tools/render_weapon_icons.gd

const OUT_DIR := "res://assets/icons/weapons/"
const ICON_SIZE := Vector2i(400, 168)
const MARGIN := 0.06
const BUBBLE_IDS: Array[String] = ["he_grenade", "flashbang", "smoke_grenade"]

var _vp: SubViewport
var _cam: Camera3D
var _holder: Node3D
var _jobs: Array = []

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	for wid in ProceduralModels.GUN_GLB_IDS:
		_jobs.append([wid, GameTypes.Team.CT, "%s_dog" % wid])
		_jobs.append([wid, GameTypes.Team.T, "%s_cat" % wid])
	for bid in BUBBLE_IDS:
		_jobs.append([bid, GameTypes.Team.CT, bid])

	_vp = SubViewport.new()
	_vp.size = ICON_SIZE
	_vp.transparent_bg = true
	_vp.own_world_3d = true
	_vp.msaa_3d = Viewport.MSAA_4X
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_vp)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.85, 0.88, 0.95)
	e.ambient_light_energy = 0.75
	env.environment = e
	_vp.add_child(env)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-35, 60, 0)
	key.light_energy = 1.1
	_vp.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-10, 150, 0)
	fill.light_energy = 0.35
	_vp.add_child(fill)
	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_vp.add_child(_cam)
	_render_all.call_deferred()

func _build(wid: String, team: GameTypes.Team) -> Node3D:
	var n := Node3D.new()
	if wid in BUBBLE_IDS:
		ProceduralModels._build_bubble_item(n, wid, Vector3.ZERO, 0.048)
	else:
		ProceduralModels.apply_viewmodel_team_theme(team)
		ProceduralModels.build_gun_visual(n, wid, ProceduralModels.water_gun_mats("fp"))
	return n

func _aabb(n: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for c in n.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = c
		var b: AABB = mi.global_transform * mi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box

func _render_all() -> void:
	for job in _jobs:
		var wid: String = job[0]
		_holder = _build(wid, job[1])
		_vp.add_child(_holder)
		var box := _aabb(_holder)
		var c := box.get_center()
		# Camera bên hông (+X) nhìn sang -X: trục -Z (nòng súng) nằm ngang chĩa sang phải
		_cam.position = c + Vector3(box.size.x + 2.0, 0, 0)
		_cam.look_at(c, Vector3.UP)
		var aspect: float = float(ICON_SIZE.x) / float(ICON_SIZE.y)
		var w: float = box.size.z * (1.0 + MARGIN * 2.0)
		var h: float = box.size.y * (1.0 + MARGIN * 2.0)
		_cam.keep_aspect = Camera3D.KEEP_HEIGHT
		_cam.size = maxf(h, w / aspect)
		for i in 6:
			await process_frame
		var img: Image = _vp.get_texture().get_image()
		# Cắt sát phần có hình (chừa 4px) để súng dài lấp đầy khung icon
		var used: Rect2i = img.get_used_rect().grow(4).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
		if used.has_area():
			img = img.get_region(used)
		var path: String = OUT_DIR + String(job[2]) + ".png"
		img.save_png(ProjectSettings.globalize_path(path))
		print("%s -> saved" % path)
		_holder.free()
	quit()
