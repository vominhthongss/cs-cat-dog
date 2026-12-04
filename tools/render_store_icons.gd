extends SceneTree

## Chụp mặt chính diện của model 3D bot mèo trong game rồi ghép thành icon app, icon Android,
## icon iOS, logo màn hình khởi động và ảnh bìa Play Store.
## Cần có màn hình để render 3D (máy có desktop, hoặc xvfb-run trên Linux):
##   godot --path . --rendering-driver opengl3 -s tools/render_store_icons.gd
##   xvfb-run -a godot --path . --rendering-driver opengl3 -s tools/render_store_icons.gd

const BG_TOP := Color("#4fc3f7")
const BG_BOTTOM := Color("#01579b")
const FONT_PATH := "res://assets/fonts/ui_font_bold.ttf"
const CAT_MODEL_PATH := "res://assets/models/bot_cat_rifle.glb"
const HEAD_CENTER := Vector3(0.0, 1.72, 0.0)
## Phần ảnh dưới tỉ lệ này (dưới cổ áo) bị cắt bỏ để chỉ còn cái đầu
const NECK_CUT := 0.805

var _step: int = 0
var _frames: int = 0
var _gun_vp: SubViewport
var _gun_img: Image
var _jobs: Array = []
var _job_idx: int = 0
var _comp_vp: SubViewport

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/icons"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://store"))
	_gun_vp = SubViewport.new()
	_gun_vp.size = Vector2i(1400, 1400)
	_gun_vp.transparent_bg = true
	_gun_vp.msaa_3d = Viewport.MSAA_4X
	_gun_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_gun_vp)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.78, 0.86, 0.95)
	env.environment.ambient_light_energy = 0.9
	_gun_vp.add_child(env)
	var key := DirectionalLight3D.new()
	key.light_energy = 1.25
	key.rotation = Vector3(-0.55, 0.35, 0.0)
	_gun_vp.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.light_energy = 0.45
	fill.light_color = Color("#9fdcff")
	fill.rotation = Vector3(-0.2, -0.6, 0.0)
	_gun_vp.add_child(fill)

	var cat: Node3D = load(CAT_MODEL_PATH).instantiate()
	_gun_vp.add_child(cat)
	# Model mèo nhìn theo hướng +Z: đặt camera trên trục Z ngang tầm mặt để chụp thẳng, không nghiêng
	var cam := Camera3D.new()
	cam.fov = 12.0
	_gun_vp.add_child(cam)
	cam.look_at_from_position(HEAD_CENTER + Vector3(0.0, 0.0, 3.0), HEAD_CENTER, Vector3.UP)
	cam.current = true

func _process(_delta: float) -> bool:
	_frames += 1
	if _step == 0:
		if _frames < 8:
			return false
		_gun_img = _gun_vp.get_texture().get_image()
		_gun_img = _cut_below_neck(_gun_img)
		_gun_img = _trim_alpha(_gun_img)
		_build_jobs()
		_step = 1
		_frames = 0
		_start_job()
		return false
	if _frames < 4:
		return false
	var job: Dictionary = _jobs[_job_idx]
	var img: Image = _comp_vp.get_texture().get_image()
	if job.get("mono", false):
		img = _to_white_silhouette(img)
	if not job["alpha"]:
		img.convert(Image.FORMAT_RGB8)
	img.save_png(ProjectSettings.globalize_path(job["path"]))
	print("[render_store_icons] %s" % job["path"])
	_comp_vp.queue_free()
	_job_idx += 1
	if _job_idx >= _jobs.size():
		return true
	_frames = 0
	_start_job()
	return false

func _build_jobs() -> void:
	_jobs = [
		{"path": "res://assets/icons/icon_1024.png", "size": Vector2i(1024, 1024), "bg": true, "gun": 0.80, "alpha": true},
		{"path": "res://assets/icons/ios_appstore_1024.png", "size": Vector2i(1024, 1024), "bg": true, "gun": 0.80, "alpha": false},
		{"path": "res://assets/icons/icon_192.png", "size": Vector2i(192, 192), "bg": true, "gun": 0.80, "alpha": true},
		{"path": "res://store/play_store_icon_512.png", "size": Vector2i(512, 512), "bg": true, "gun": 0.80, "alpha": false},
		{"path": "res://assets/icons/adaptive_foreground_432.png", "size": Vector2i(432, 432), "bg": false, "gun": 0.56, "alpha": true},
		{"path": "res://assets/icons/adaptive_background_432.png", "size": Vector2i(432, 432), "bg": true, "gun": 0.0, "alpha": false},
		{"path": "res://assets/icons/adaptive_monochrome_432.png", "size": Vector2i(432, 432), "bg": false, "gun": 0.56, "alpha": true, "mono": true},
		{"path": "res://assets/icons/logo_splash.png", "size": Vector2i(512, 512), "bg": false, "gun": 0.58, "alpha": true, "title": true},
		{"path": "res://store/feature_graphic_1024x500.png", "size": Vector2i(1024, 500), "bg": true, "gun": 0.0, "alpha": false, "feature": true},
	]

func _start_job() -> void:
	var job: Dictionary = _jobs[_job_idx]
	var sz: Vector2i = job["size"]
	_comp_vp = SubViewport.new()
	_comp_vp.size = sz
	_comp_vp.transparent_bg = true
	_comp_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_comp_vp)
	var canvas := Control.new()
	canvas.size = Vector2(sz)
	_comp_vp.add_child(canvas)
	if job["bg"]:
		var bg := TextureRect.new()
		bg.texture = _gradient_texture(sz)
		bg.size = Vector2(sz)
		canvas.add_child(bg)
	var gun_tex := ImageTexture.create_from_image(_gun_img)
	var gun_aspect: float = float(_gun_img.get_height()) / float(_gun_img.get_width())
	if job.get("feature", false):
		var gh: float = sz.y * 0.86
		var gw: float = gh / gun_aspect
		_add_gun(canvas, gun_tex, Vector2(sz.x * 0.26 - gw * 0.5, (sz.y - gh) * 0.5), gw)
		var font: Font = load(FONT_PATH)
		_add_label(canvas, "WATER", font, 104, Color.WHITE, Rect2(sz.x * 0.52, sz.y * 0.20, sz.x * 0.46, 120))
		var row := HBoxContainer.new()
		row.position = Vector2(sz.x * 0.52, sz.y * 0.48)
		row.size = Vector2(sz.x * 0.46, 110)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 22)
		canvas.add_child(row)
		for part in [["CAT", Color("#ec407a")], ["DOG", Color("#ffca28")]]:
			var lbl := _make_label(String(part[0]), font, 84, part[1])
			row.add_child(lbl)
	elif float(job["gun"]) > 0.0:
		var gw2: float = sz.x * float(job["gun"])
		var gy: float = (sz.y - gw2 * gun_aspect) * 0.5
		if job.get("title", false):
			gy = sz.y * 0.06
		_add_gun(canvas, gun_tex, Vector2((sz.x - gw2) * 0.5, gy), gw2)
		if job.get("title", false):
			var font2: Font = load(FONT_PATH)
			_add_label(canvas, "WATER CAT DOG", font2, 58, Color.WHITE, Rect2(0, sz.y * 0.70, sz.x, 90))

func _add_gun(parent: Control, tex: Texture2D, pos: Vector2, width: float) -> void:
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.position = pos
	tr.size = Vector2(width, width * float(tex.get_height()) / float(tex.get_width()))
	parent.add_child(tr)

func _make_label(text: String, font: Font, size: int, col: Color) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_override("font", font)
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color("#01579b"))
	lbl.add_theme_constant_override("outline_size", maxi(6, size / 9))
	return lbl

func _add_label(parent: Control, text: String, font: Font, size: int, col: Color, rect: Rect2) -> void:
	var lbl := _make_label(text, font, size, col)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.position = rect.position
	lbl.size = rect.size
	parent.add_child(lbl)

func _gradient_texture(sz: Vector2i) -> GradientTexture2D:
	var grad := Gradient.new()
	grad.set_color(0, BG_TOP)
	grad.set_color(1, BG_BOTTOM)
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.38)
	tex.fill_to = Vector2(1.15, 1.1)
	tex.width = sz.x
	tex.height = sz.y
	return tex

func _trim_alpha(img: Image) -> Image:
	var used: Rect2i = img.get_used_rect()
	if used.size.x <= 0:
		return img
	var pad: int = 8
	used = used.grow(pad).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	return img.get_region(used)

func _cut_below_neck(img: Image) -> Image:
	img.convert(Image.FORMAT_RGBA8)
	var y0: int = int(img.get_height() * NECK_CUT)
	img.fill_rect(Rect2i(0, y0, img.get_width(), img.get_height() - y0), Color(0, 0, 0, 0))
	return img

func _to_white_silhouette(img: Image) -> Image:
	img.convert(Image.FORMAT_RGBA8)
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var a: float = img.get_pixel(x, y).a
			img.set_pixel(x, y, Color(1, 1, 1, a))
	return img
