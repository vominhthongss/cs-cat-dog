class_name CrosshairControl
extends Control

## Full-screen overlay drawing dynamic crosshair, hitmarker, AWP scope, flashbang & damage vignette

var is_scoped: bool = false
var crosshair_spread: float = 0.003
var _style_sig: String = ""
var flash_alpha: float = 0.0
var damage_flash_alpha: float = 0.0
var hp: int = 100
var hitmarker_type: String = "none"
var grenade_charging: bool = false
var grenade_charge_ratio: float = 0.0
var grenade_charge_kind: String = ""

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func update_state(hud: Dictionary) -> void:
	var n_scoped: bool = bool(hud["is_scoped"])
	var n_spread: float = float(hud["crosshair_spread"])
	var n_flash: float = float(hud["flash_alpha"])
	var n_dmg: float = float(hud["damage_flash_alpha"])
	var n_hp: int = int(hud["hp"])
	var n_hm: String = String(hud["hitmarker_type"])
	var n_gchg: bool = bool(hud.get("grenade_charging", false))
	var n_gratio: float = float(hud.get("grenade_charge_ratio", 0.0))
	var n_gkind: String = String(hud.get("grenade_charge_kind", ""))
	var n_style_sig: String = Localization.get_crosshair_style() + "|" + Localization.get_crosshair_color()

	var changed: bool = (
		n_scoped != is_scoped
		or absf(n_spread - crosshair_spread) > 0.0004
		or absf(n_flash - flash_alpha) > 0.004
		or absf(n_dmg - damage_flash_alpha) > 0.004
		or (n_hp <= 25) != (hp <= 25)
		or n_hm != hitmarker_type
		or n_gchg != grenade_charging
		or absf(n_gratio - grenade_charge_ratio) > 0.008
		or n_gkind != grenade_charge_kind
		or n_style_sig != _style_sig
	)
	_style_sig = n_style_sig
	is_scoped = n_scoped
	crosshair_spread = n_spread
	flash_alpha = n_flash
	damage_flash_alpha = n_dmg
	hp = n_hp
	hitmarker_type = n_hm
	grenade_charging = n_gchg
	grenade_charge_ratio = n_gratio
	grenade_charge_kind = n_gkind
	if changed:
		queue_redraw()

func _draw() -> void:
	var sz: Vector2 = size
	var center: Vector2 = sz * 0.5

	# AWP Scope overlay
	if is_scoped:
		var radius: float = minf(sz.x, sz.y) * 0.36
		var dark := Color(0.03, 0.035, 0.04, 0.96)
		# Mask outside circle with thick ring + surrounding rects
		var left_x: float = center.x - radius
		var right_x: float = center.x + radius
		var top_y: float = center.y - radius
		var bot_y: float = center.y + radius
		draw_rect(Rect2(0, 0, sz.x, maxf(0.0, top_y)), dark)
		draw_rect(Rect2(0, bot_y, sz.x, maxf(0.0, sz.y - bot_y)), dark)
		draw_rect(Rect2(0, top_y, maxf(0.0, left_x), radius * 2.0), dark)
		draw_rect(Rect2(right_x, top_y, maxf(0.0, sz.x - right_x), radius * 2.0), dark)
		# Corner arcs approximated by thick outer arc
		draw_arc(center, radius * 1.28, 0.0, TAU, 64, dark, radius * 0.56, true)
		draw_arc(center, radius, 0.0, TAU, 64, Color(0.02, 0.02, 0.02, 1.0), 4.0, true)
		# Reticle lines & red dot
		draw_line(Vector2(0, center.y), Vector2(sz.x, center.y), Color(0.05, 0.05, 0.05, 0.92), 1.5)
		draw_line(Vector2(center.x, 0), Vector2(center.x, sz.y), Color(0.05, 0.05, 0.05, 0.92), 1.5)
		draw_circle(center, 3.2, Color("#ef4444"))
	else:
		# Tâm ngắm động: kiểu & màu theo cài đặt người chơi
		var gap: float = clampf(round(crosshair_spread * 420.0), 4.0, 34.0)
		var col: Color = Localization.crosshair_color_value()
		var outline := Color(0, 0, 0, 0.85)
		if Localization.get_crosshair_style() == "circle":
			var r: float = gap + 5.0
			draw_arc(center, r, 0.0, TAU, 48, outline, 4.0, true)
			draw_arc(center, r, 0.0, TAU, 48, col, 2.0, true)
			draw_circle(center, 2.5, outline)
			draw_circle(center, 1.6, col)
		else:
			var bar_len: float = 10.0
			# Top, Bottom, Left, Right bars with 1px dark outline
			for rect in [
				Rect2(center.x - 1.0, center.y - gap - bar_len, 2.0, bar_len),
				Rect2(center.x - 1.0, center.y + gap, 2.0, bar_len),
				Rect2(center.x - gap - bar_len, center.y - 1.0, bar_len, 2.0),
				Rect2(center.x + gap, center.y - 1.0, bar_len, 2.0),
			]:
				draw_rect(rect.grow(1.0), outline)
				draw_rect(rect, col)
			draw_rect(Rect2(center.x - 1.0, center.y - 1.0, 2.0, 2.0), col)

	# Hitmarker X
	if hitmarker_type != "none":
		var hcol := Color.WHITE
		if hitmarker_type == "kill":
			hcol = Color("#ef4444")
		elif hitmarker_type == "head":
			hcol = Color("#f59e0b")
		var inner: float = 5.0
		var outer: float = 12.0
		draw_line(center + Vector2(-outer, -outer), center + Vector2(-inner, -inner), hcol, 2.5)
		draw_line(center + Vector2(outer, -outer), center + Vector2(inner, -inner), hcol, 2.5)
		draw_line(center + Vector2(-outer, outer), center + Vector2(-inner, inner), hcol, 2.5)
		draw_line(center + Vector2(outer, outer), center + Vector2(inner, inner), hcol, 2.5)

	# Grenade throw power charge bar (below crosshair)
	if grenade_charging:
		var ratio: float = clampf(grenade_charge_ratio, 0.0, 1.0)
		var bar_w: float = 128.0
		var bar_h: float = 8.0
		var bx: float = center.x - bar_w * 0.5
		var by: float = center.y + 38.0
		draw_rect(Rect2(bx - 2.0, by - 2.0, bar_w + 4.0, bar_h + 4.0), Color(0.05, 0.045, 0.04, 0.85))
		var fill_col: Color = Color("#38bdf8").lerp(Color("#e0f2fe"), ratio) if grenade_charge_kind == "flashbang" else Color("#f59e0b").lerp(Color("#ef4444"), ratio)
		draw_rect(Rect2(bx, by, bar_w * ratio, bar_h), fill_col)
		# Mid-range & max-range tick marks
		draw_line(Vector2(bx + bar_w * 0.5, by - 1.0), Vector2(bx + bar_w * 0.5, by + bar_h + 1.0), Color(1, 1, 1, 0.45), 1.0)
		draw_rect(Rect2(bx - 1.0, by - 1.0, bar_w + 2.0, bar_h + 2.0), Color(1.0, 0.92, 0.75, 0.65), false, 1.2)

	# Damage / Low HP vignette
	var dmg_a: float = maxf(damage_flash_alpha, 0.35 if hp <= 25 else 0.0)
	if dmg_a > 0.01:
		var edge := Color(0.16, 0.56, 0.96, dmg_a * 0.50)
		var bw: float = 42.0
		draw_rect(Rect2(0, 0, sz.x, bw), edge)
		draw_rect(Rect2(0, sz.y - bw, sz.x, bw), edge)
		draw_rect(Rect2(0, bw, bw, sz.y - bw * 2.0), edge)
		draw_rect(Rect2(sz.x - bw, bw, bw, sz.y - bw * 2.0), edge)

	# Flashbang whiteout
	if flash_alpha > 0.01:
		draw_rect(Rect2(Vector2.ZERO, sz), Color(1.0, 1.0, 1.0, clampf(flash_alpha, 0.0, 1.0)))
