class_name RadarControl
extends Control

## Tactical Compound Radar Minimap ported from HudOverlay.tsx

const RADAR_SIZE: float = 132.0
const COL_BG: Color = Color("#181511")
const COL_CRATE: Color = Color("#7c5a37")
const COL_WALL: Color = Color("#574c3f")
const COL_BOT_PATROL: Color = Color("#f59e0b")
const COL_BOT_ENGAGE: Color = Color("#ef4444")
const COL_PLAYER: Color = Color("#34d399")

var radar_blips: Array = []
var player_x: float = 0.0
var player_z: float = 24.0
var player_yaw: float = 0.0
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
	_build_static_map_cache()

func _build_static_map_cache() -> void:
	_cached_prop_rects.clear()
	_cached_prop_colors.clear()
	var span: float = MapData.MAP_HALF_SIZE * 2.0
	for p in MapData.MAP_PROPS:
		var px: float = float(p["x"])
		var pz: float = float(p["z"])
		var pw: float = float(p["w"])
		var pd: float = float(p["d"])
		var tl: Vector2 = _to_radar(px - pw * 0.5, pz - pd * 0.5)
		var rw: float = maxf(2.0, (pw / span) * RADAR_SIZE)
		var rh: float = maxf(2.0, (pd / span) * RADAR_SIZE)
		_cached_prop_rects.append(Rect2(tl, Vector2(rw, rh)))
		_cached_prop_colors.append(COL_CRATE if String(p["kind"]) == "crate" else COL_WALL)

func update_state(blips: Array, px: float, pz: float, pyaw: float) -> void:
	radar_blips = blips
	player_x = px
	player_z = pz
	player_yaw = pyaw
	queue_redraw()

func _to_radar(wx: float, wz: float) -> Vector2:
	var span: float = MapData.MAP_HALF_SIZE * 2.0
	return Vector2(
		((wx + MapData.MAP_HALF_SIZE) / span) * RADAR_SIZE,
		((wz + MapData.MAP_HALF_SIZE) / span) * RADAR_SIZE
	)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(RADAR_SIZE, RADAR_SIZE)), COL_BG)

	for i in range(_cached_prop_rects.size()):
		draw_rect(_cached_prop_rects[i], _cached_prop_colors[i])

	for b in radar_blips:
		var pt: Vector2 = _to_radar(float(b["x"]), float(b["z"]))
		var st: GameTypes.BotAIState = b["state"]
		var col: Color = COL_BOT_PATROL
		if st == GameTypes.BotAIState.BLINDED:
			col = Color.WHITE
		elif st == GameTypes.BotAIState.ENGAGE:
			col = COL_BOT_ENGAGE
		draw_circle(pt, 4.2, Color.BLACK)
		draw_circle(pt, 3.2, col)

	var p_pos: Vector2 = _to_radar(player_x, player_z)
	var rot: float = -player_yaw
	for i in range(4):
		var pt_v: Vector2 = p_pos + _arrow_base[i].rotated(rot)
		_arrow_xformed[i] = pt_v
		_arrow_outline[i] = pt_v
	_arrow_outline[4] = _arrow_xformed[0]
	draw_colored_polygon(_arrow_xformed, COL_PLAYER)
	draw_polyline(_arrow_outline, Color.BLACK, 1.0)
