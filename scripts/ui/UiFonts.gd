class_name UiFonts
extends RefCounted

## Font UI chính (Noto Sans, đủ dấu tiếng Việt) + chuỗi fallback Noto CJK/Thái, sắp xếp theo ngôn ngữ đang chọn
## để chữ Hán hiện đúng nét chuẩn từng vùng (ja / zh_TW / zh_CN).

const FALLBACK_PATHS: Dictionary = {
	"ja": "res://assets/fonts/NotoSansJP-subset.ttf",
	"zh_TW": "res://assets/fonts/NotoSansTC-subset.ttf",
	"zh_CN": "res://assets/fonts/NotoSansSC-subset.ttf",
	"ko": "res://assets/fonts/NotoSansKR-subset.ttf",
	"th": "res://assets/fonts/NotoSansThai-subset.ttf",
}
const FALLBACK_ORDER: Array[String] = ["ja", "zh_TW", "zh_CN", "ko", "th"]
const BASE_FONT_PATHS: Array[String] = [
	"res://assets/fonts/ui_font.ttf",
	"res://assets/fonts/ui_font_bold.ttf",
]

static var _fallbacks: Dictionary = {}

static func _ensure_fallbacks_loaded() -> void:
	if not _fallbacks.is_empty():
		return
	for code in FALLBACK_PATHS:
		var path: String = FALLBACK_PATHS[code]
		if ResourceLoader.exists(path):
			var f: Font = load(path)
			if f != null:
				_fallbacks[code] = f

static func ordered_fallbacks(lang: String) -> Array[Font]:
	_ensure_fallbacks_loaded()
	var list: Array[Font] = []
	if _fallbacks.has(lang):
		list.append(_fallbacks[lang])
	for code in FALLBACK_ORDER:
		if _fallbacks.has(code) and not list.has(_fallbacks[code]):
			list.append(_fallbacks[code])
	return list

static func _apply_to(font: Font, ordered: Array[Font]) -> void:
	if font is FontFile:
		(font as FontFile).fallbacks = ordered
	elif font is FontVariation and (font as FontVariation).base_font is FontFile:
		((font as FontVariation).base_font as FontFile).fallbacks = ordered

## Gọi khi khởi động và mỗi lần đổi ngôn ngữ
static func set_language(lang: String) -> void:
	var ordered := ordered_fallbacks(lang)
	for path in BASE_FONT_PATHS:
		if ResourceLoader.exists(path):
			_apply_to(load(path), ordered)
	if ThemeDB.fallback_font != null:
		_apply_to(ThemeDB.fallback_font, ordered)
