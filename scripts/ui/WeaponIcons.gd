class_name WeaponIcons
extends RefCounted

## Generates crisp tactical SVG weapon & gear thumbnails for the Buy Menu

static var _cache: Dictionary = {}

static func get_icon(item_id: String) -> Texture2D:
	if _cache.has(item_id):
		return _cache[item_id]
	var svg: String = _svg_for_item(item_id)
	var img := Image.new()
	var err := img.load_svg_from_string(svg, 2.0)
	if err != OK or img.is_empty():
		img = Image.create_empty(160, 64, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.2, 0.2, 0.22, 0.35))
	var tex := ImageTexture.create_from_image(img)
	_cache[item_id] = tex
	return tex

## Màu súng nước trong icon (khớp màu phe chó / logo).
const _B := "#ff7043"
const _A := "#ffca28"
const _T := "#e53935"
const _K := "#b3e5fc"
const _W := "#0288d1"
const _O := "#5d2a12"

static func _tank(cx: float, cy: float, rx: float, ry: float) -> String:
	return ('<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s" fill-opacity="0.75" stroke="%s" stroke-width="1.6"/>' % [cx, cy, rx, ry, _K, _O]) + ('<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s"/>' % [cx, cy + ry * 0.18, rx * 0.82, ry * 0.68, _W]) + ('<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="#ffffff" opacity="0.7"/>' % [cx - rx * 0.45, cy - ry * 0.35, rx * 0.18, ry * 0.18])

static func _svg_for_item(item_id: String) -> String:
	var body: String = ""
	var st: String = 'stroke="%s" stroke-width="1.6"' % _O
	match item_id:
		"ak47":
			body = (
				'<rect x="10" y="40" width="34" height="16" rx="6" fill="%s" %s/>' % [_B, st]
				+ '<rect x="8" y="38" width="7" height="20" rx="3" fill="%s" %s/>' % [_A, st]
				+ '<rect x="40" y="36" width="78" height="22" rx="11" fill="%s" %s/>' % [_B, st]
				+ _tank(78, 26, 26, 13)
				+ '<rect x="74" y="10" width="10" height="6" rx="2" fill="%s"/>' % _T
				+ '<path d="M58,56 L70,56 L66,76 L54,76 Z" fill="%s" %s/>' % [_A, st]
				+ '<rect x="116" y="41" width="56" height="9" rx="4" fill="%s" %s/>' % [_A, st]
				+ '<rect x="170" y="38" width="14" height="15" rx="4" fill="%s" %s/>' % [_T, st]
				+ '<rect x="120" y="52" width="40" height="13" rx="6" fill="%s" %s/>' % [_A, st]
				+ '<line x1="130" y1="52" x2="130" y2="65" stroke="%s" stroke-width="3"/><line x1="140" y1="52" x2="140" y2="65" stroke="%s" stroke-width="3"/><line x1="150" y1="52" x2="150" y2="65" stroke="%s" stroke-width="3"/>' % [_T, _T, _T]
				+ '<path d="M186,45 Q192,44 197,41" stroke="%s" stroke-width="3" fill="none" stroke-linecap="round"/>' % _W
			)
		"m4a1s":
			body = (
				'<rect x="10" y="40" width="34" height="14" rx="6" fill="%s" %s/>' % [_B, st]
				+ '<rect x="40" y="36" width="72" height="20" rx="10" fill="%s" %s/>' % [_B, st]
				+ _tank(56, 28, 18, 10)
				+ '<rect x="82" y="24" width="18" height="10" rx="3" fill="#1f2937"/><circle cx="98" cy="29" r="2.6" fill="#38bdf8"/>'
				+ '<path d="M54,54 L66,54 L62,74 L50,74 Z" fill="%s" %s/>' % [_A, st]
				+ '<rect x="110" y="41" width="30" height="8" rx="4" fill="%s" %s/>' % [_A, st]
				+ '<rect x="138" y="36" width="56" height="18" rx="8" fill="%s" %s/>' % [_T, st]
				+ '<rect x="148" y="36" width="5" height="18" fill="%s"/><rect x="178" y="36" width="5" height="18" fill="%s"/>' % [_A, _A]
				+ '<rect x="112" y="51" width="30" height="11" rx="5" fill="%s" %s/>' % [_A, st]
			)
		"awp":
			body = (
				'<rect x="6" y="40" width="40" height="18" rx="7" fill="%s" %s/>' % [_B, st]
				+ '<rect x="42" y="38" width="80" height="18" rx="9" fill="%s" %s/>' % [_B, st]
				+ _tank(30, 30, 14, 9)
				+ '<rect x="58" y="16" width="56" height="10" rx="5" fill="#1f2937" %s/>' % st
				+ '<rect x="104" y="13" width="14" height="16" rx="4" fill="%s" %s/>' % [_T, st]
				+ '<ellipse cx="118" cy="21" rx="2.5" ry="6" fill="#38bdf8"/>'
				+ '<rect x="66" y="26" width="5" height="12" fill="#1f2937"/><rect x="98" y="26" width="5" height="12" fill="#1f2937"/>'
				+ '<path d="M58,56 L68,56 L64,74 L54,74 Z" fill="%s" %s/>' % [_A, st]
				+ '<rect x="120" y="42" width="66" height="7" rx="3" fill="%s" %s/>' % [_A, st]
				+ '<rect x="184" y="39" width="12" height="13" rx="4" fill="%s" %s/>' % [_T, st]
			)
		"p90":
			body = (
				'<rect x="26" y="34" width="124" height="26" rx="12" fill="%s" %s/>' % [_B, st]
				+ _tank(78, 22, 34, 15)
				+ '<rect x="74" y="4" width="10" height="5" rx="2" fill="%s"/>' % _T
				+ '<rect x="40" y="44" width="70" height="6" rx="3" fill="%s"/>' % _A
				+ '<path d="M56,58 L68,58 L64,76 L52,76 Z" fill="%s" %s/>' % [_A, st]
				+ '<rect x="148" y="41" width="28" height="9" rx="4" fill="%s" %s/>' % [_A, st]
				+ '<rect x="174" y="38" width="12" height="15" rx="4" fill="%s" %s/>' % [_T, st]
			)
		"nova":
			body = (
				'<path d="M8,46 L50,38 L54,52 L16,64 Q8,64 8,56 Z" fill="%s" %s/>' % [_B, st]
				+ '<rect x="48" y="34" width="50" height="20" rx="9" fill="%s" %s/>' % [_B, st]
				+ _tank(72, 24, 20, 10)
				+ '<rect x="96" y="38" width="76" height="9" rx="4" fill="%s" %s/>' % [_A, st]
				+ '<path d="M170,32 L194,26 L194,58 L170,52 Z" fill="%s" %s/>' % [_T, st]
				+ '<rect x="110" y="48" width="44" height="14" rx="6" fill="%s" %s/>' % [_A, st]
				+ '<path d="M196,30 L199,28 M196,42 L200,42 M196,54 L199,56" stroke="%s" stroke-width="2.4" stroke-linecap="round"/>' % _W
			)
		"deagle":
			body = (
				'<rect x="44" y="30" width="104" height="22" rx="9" fill="%s" %s/>' % [_B, st]
				+ '<rect x="52" y="22" width="88" height="10" rx="5" fill="%s" %s/>' % [_A, st]
				+ _tank(96, 14, 18, 11)
				+ '<rect x="146" y="34" width="22" height="13" rx="5" fill="%s" %s/>' % [_T, st]
				+ '<path d="M60,50 L80,50 L70,78 Q60,80 52,76 Z" fill="%s" %s/>' % [_A, st]
				+ '<circle cx="90" cy="56" r="6" fill="none" stroke="%s" stroke-width="3"/>' % _T
			)
		"usps":
			body = (
				'<rect x="34" y="32" width="84" height="18" rx="8" fill="%s" %s/>' % [_B, st]
				+ '<rect x="40" y="25" width="74" height="9" rx="4" fill="%s" %s/>' % [_A, st]
				+ _tank(70, 18, 16, 8)
				+ '<rect x="116" y="35" width="68" height="8" rx="4" fill="%s" %s/>' % [_T, st]
				+ '<rect x="140" y="33" width="5" height="12" fill="%s"/><rect x="170" y="33" width="5" height="12" fill="%s"/>' % [_A, _A]
				+ '<path d="M48,48 L64,48 L56,74 Q48,76 42,72 Z" fill="%s" %s/>' % [_A, st]
			)
		"karambit":
			body = (
				'<g transform="rotate(-18 70 44)"><rect x="30" y="38" width="80" height="12" rx="6" fill="#f5ecd7" stroke="#8d7b5a" stroke-width="1.6"/>'
				+ '<circle cx="30" cy="36" r="9" fill="#f5ecd7" stroke="#8d7b5a" stroke-width="1.6"/><circle cx="30" cy="52" r="9" fill="#f5ecd7" stroke="#8d7b5a" stroke-width="1.6"/>'
				+ '<circle cx="110" cy="36" r="9" fill="#f5ecd7" stroke="#8d7b5a" stroke-width="1.6"/><circle cx="110" cy="52" r="9" fill="#f5ecd7" stroke="#8d7b5a" stroke-width="1.6"/></g>'
				+ '<g transform="rotate(14 150 44)"><ellipse cx="150" cy="44" rx="40" ry="12" fill="#c08a4e" stroke="#5d3a1a" stroke-width="1.6"/>'
				+ '<path d="M108,44 L94,32 L96,56 Z" fill="#7a4f2a" stroke="#5d3a1a" stroke-width="1.4"/>'
				+ '<line x1="130" y1="34" x2="130" y2="54" stroke="#7a4f2a" stroke-width="2"/><line x1="144" y1="33" x2="144" y2="55" stroke="#7a4f2a" stroke-width="2"/><line x1="158" y1="33" x2="158" y2="55" stroke="#7a4f2a" stroke-width="2"/>'
				+ '<circle cx="180" cy="41" r="2.4" fill="#1f2937"/></g>'
			)
		"he_grenade":
			body = (
				'<ellipse cx="100" cy="44" rx="24" ry="28" fill="#29b6f6" stroke="#01579b" stroke-width="1.8"/>'
				+ '<path d="M94,71 L106,71 L100,79 Z" fill="#0277bd"/>'
				+ '<ellipse cx="90" cy="32" rx="6" ry="9" fill="#ffffff" opacity="0.7"/>'
				+ '<path d="M70,26 Q66,20 70,14 M132,26 Q136,20 132,14" stroke="#4fc3f7" stroke-width="2.4" fill="none" stroke-linecap="round"/>'
			)
		"flashbang":
			body = (
				'<circle cx="100" cy="42" r="28" fill="#f8bbd0" fill-opacity="0.55" stroke="#ec407a" stroke-width="1.8"/>'
				+ '<path d="M100,28 L104,38 L114,42 L104,46 L100,56 L96,46 L86,42 L96,38 Z" fill="#fff59d" stroke="#f9a825" stroke-width="1.2"/>'
				+ '<ellipse cx="88" cy="30" rx="6" ry="4" fill="#ffffff" opacity="0.8"/>'
				+ '<path d="M62,42 L52,42 M138,42 L148,42 M100,8 L100,2 M74,16 L68,10 M126,16 L132,10" stroke="#f9a825" stroke-width="2.4" stroke-linecap="round"/>'
			)
		"smoke_grenade":
			body = (
				'<circle cx="86" cy="50" r="20" fill="#f1f5f9" stroke="#94a3b8" stroke-width="1.6"/>'
				+ '<circle cx="114" cy="50" r="18" fill="#f1f5f9" stroke="#94a3b8" stroke-width="1.6"/>'
				+ '<circle cx="100" cy="32" r="19" fill="#f8fafc" stroke="#94a3b8" stroke-width="1.6"/>'
				+ '<circle cx="134" cy="22" r="6" fill="none" stroke="#94a3b8" stroke-width="1.6"/><circle cx="66" cy="24" r="4" fill="none" stroke="#94a3b8" stroke-width="1.6"/>'
			)
		"kevlar_helmet":
			body = (
				'<path d="M50,30 Q72,14 96,30 L104,72 Q74,80 44,72 Z" fill="#fdd835" stroke="#8d6e00" stroke-width="1.8"/>'
				+ '<path d="M58,30 Q72,40 88,30" fill="none" stroke="#8d6e00" stroke-width="1.6"/>'
				+ '<line x1="73" y1="40" x2="73" y2="74" stroke="#8d6e00" stroke-width="1.6"/>'
				+ '<circle cx="78" cy="48" r="2" fill="#8d6e00"/><circle cx="78" cy="60" r="2" fill="#8d6e00"/>'
				+ '<path d="M118,56 C118,26 168,26 168,56 Q143,64 118,56 Z" fill="#fdd835" stroke="#8d6e00" stroke-width="1.8"/>'
				+ '<path d="M130,40 Q144,34 158,40" fill="none" stroke="#fff59d" stroke-width="2.4" stroke-linecap="round"/>'
				+ '<path d="M150,8 Q146,16 150,20 Q154,16 150,8 Z M170,14 Q166,22 170,26 Q174,22 170,14 Z" fill="#4fc3f7"/>'
			)
		_:
			body = """
			<rect x="40" y="30" width="120" height="24" rx="8" fill="#525b66" stroke="#1e2228" stroke-width="1.6"/>
			"""

	return '<svg xmlns="http://www.w3.org/2000/svg" width="200" height="84" viewBox="0 0 200 84">' + body + '</svg>'
