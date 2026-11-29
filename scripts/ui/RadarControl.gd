class_name RadarControl
extends Control

## Tactical Compound Radar Minimap supporting 6 maps, Bomb Sites, C4 pulse, Allies & Enemies

const RADAR_SIZE: float = 132.0
const COL_CRATE: Color = Color("#7c5a37")
const COL_WALL: Color = Color("#574c3f")
const COL_BOT_PATROL: Color = Color("#f59e0b")
const COL_BOT_ENGAGE: Color = Color("#ef4444")
const COL_ALLY: Color = Color("#38bdf8")
const COL_PLAYER: Color = Color("#34d399")
const COL_SITE: Color = Color(0.98, 0.75, 0.14, 0.34)
const COL_BOMB: Color = Color("#ff3b30")

var _map_id: String = MapData.DEFAULT_MAP_ID
var _map_half_size: float = MapData.MAP_HALF_SIZE
var _bg_color: Color = Color("#181511")
var _site_markers: Array[Dictionary] = []

var radar_blips: Array = []
var player_x: float = 0.0
var player_z: float = 24.0
var player_yaw: float = 0.0
var _player_alive: bool = true
var _bomb_planted: bool = false
var _bomb_pos: Vector2 = Vector2.ZERO

var _cached_prop_rects: Array[Rect2] = []
var _cached_prop_colors: PackedColorArray = PackedColorArray()
var _arrow_base: PackedVector2Array = PackedVector2Array([
	Vector2(0.0, -6.5),
	Vector2(4.5, 5.0),
	Vector2(0.0, 2.5),
	Vector2(-4.5, 5.0),
])
var _arrow_xformed: PackedVector2Array = PackedVector2Array()
var _arrow_outline: PackedVector2Array = PackedVector2Array()

func _ready() -> void:
	custom_minimum_size = Vector2(RADAR_SIZE, RADAR_SIZE)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arrow_xformed.resize(4)
	_arrow_outline.resize(5)
	set_map(MapData.DEFAULT_MAP_ID)

func set_map(map_id: String) -> void:
	_map_id = map_id
	var m: Dictionary = MapData.get_map(map_id)
	_map_half_size = float(m["half_size"])
	_bg_color = m["theme"].get("radar_bg", Color("#181511"))
	_site_markers.clear()
	for s in m.get("bomb_sites", []):
		var sp: Vector3 = s["pos"]
		_site_markers.append({
			"pt": _to_radar(sp.x, sp.z),
			"r": maxf(7.0, (float(s["radius"]) / (_map_half_size * 2.0)) * RADAR_SIZE),
		})
	_build_static_map_cache(m["props"])
	queue_redraw()

func _build_static_map_cache(props: Array) -> void:
	_cached_prop_rects.clear()
	_cached_prop_colors.clear()
	var span: float = _map_half_size * 2.0
	for p in props:
		var px: float = float(p["x"])
		var pz: float = float(p["z"])
		var pw: float = float(p["w"])
		var pd: float = float(p["d"])
		var tl: Vector2 = _to_radar(px - pw * 0.5, pz - pd * 0.5)
		var rw: float = maxf(2.0, (pw / span) * RADAR_SIZE)
		var rh: float = maxf(2.0, (pd / span) * RADAR_SIZE)
		_cached_prop_rects.append(Rect2(tl, Vector2(rw, rh)))
		_cached_prop_colors.append(COL_CRATE if String(p["kind"]) == "crate" else COL_WALL)

func update_state(
	blips: Array,
	px: float,
	pz: float,
	pyaw: float,
	map_id: String = "",
	player_alive: bool = true,
	bomb_planted: bool = false,
	bomb_x: float = 0.0,
	bomb_z: float = 0.0
) -> void:
	if not map_id.is_empty() and map_id != _map_id:
		set_map(map_id)
	radar_blips = blips
	player_x = px
	player_z = pz
	player_yaw = pyaw
	_player_alive = player_alive
	_bomb_planted = bomb_planted
	_bomb_pos = Vector2(bomb_x, bomb_z)
	queue_redraw()

func _to_radar(wx: float, wz: float) -> Vector2:
	var span: float = _map_half_size * 2.0
	return Vector2(
		((wx + _map_half_size) / span) * RADAR_SIZE,
		((wz + _map_half_size) / span) * RADAR_SIZE
	)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(RADAR_SIZE, RADAR_SIZE)), _bg_color)

	for s in _site_markers:
		draw_circle(s["pt"], float(s["r"]), COL_SITE)

	for i in range(_cached_prop_rects.size()):
		draw_rect(_cached_prop_rects[i], _cached_prop_colors[i])

	if _bomb_planted:
		var bpt: Vector2 = _to_radar(_bomb_pos.x, _bomb_pos.y)
		draw_circle(bpt, 6.0, Color(1.0, 0.23, 0.19, 0.42))
		draw_circle(bpt, 3.2, COL_BOMB)

	for b in radar_blips:
		var pt: Vector2 = _to_radar(float(b["x"]), float(b["z"]))
		var is_ally: bool = bool(b.get("is_ally", false))
		var st: GameTypes.BotAIState = b["state"]
		var col: Color
		if is_ally:
			col = Color.WHITE if st == GameTypes.BotAIState.BLINDED else COL_ALLY
		else:
			col = COL_BOT_PATROL
			if st == GameTypes.BotAIState.BLINDED:
				col = Color.WHITE
			elif st == GameTypes.BotAIState.ENGAGE:
				col = COL_BOT_ENGAGE
		draw_circle(pt, 4.0, Color.BLACK)
		draw_circle(pt, 3.0, col)

	if _player_alive:
		var p_pos: Vector2 = _to_radar(player_x, player_z)
		var rot: float = -player_yaw
		for i in range(4):
			var pt_v: Vector2 = p_pos + _arrow_base[i].rotated(rot)
			_arrow_xformed[i] = pt_v
			_arrow_outline[i] = pt_v
		_arrow_outline[4] = _arrow_xformed[0]
		draw_colored_polygon(_arrow_xformed, COL_PLAYER)
		draw_polyline(_arrow_outline, Color.BLACK, 1.0)
