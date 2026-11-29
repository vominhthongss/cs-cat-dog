class_name Localization
extends RefCounted

## Bilingual Vietnamese (vi) & English (en) string manager

const SETTINGS_PATH: String = "user://settings.cfg"

static var current_lang: String = "vi"
static var touch_mode: String = "auto"
static var camera_sensitivity: float = 1.0
static var invert_mouse_y: bool = false
static var invert_mouse_x: bool = false
static var touch_layout: Dictionary = {}
static var _loaded: bool = false

const TOUCH_CONTROL_IDS: Array[String] = [
	"joystick", "fire", "jump", "crouch", "reload", "scope", "pickup", "bomb", "he", "flash"
]

const STRINGS: Dictionary = {
	"en": {
		"title_sub": "DUST SECTOR // BOT OPS · GODOT 4 EDITION",
		"bot_ai_tier": "BOT AI TIER",
		"diff_recruit": "RECRUIT",
		"diff_tactical": "TACTICAL",
		"diff_elite": "ELITE",
		"hostile_squad": "TEAM SIZE",
		"bots_count": "%d BOTS",
		"squad_size_fmt": "%d v %d",
		"language_label": "LANGUAGE",
		"deploy_match": "DEPLOY MATCH",
		"settings_btn": "SETTINGS",
		"settings_title": "CONTROLS & SETTINGS",
		"settings_close": "CLOSE",
		"camera_sens_label": "CAMERA SENSITIVITY",
		"invert_y_label": "INVERT MOUSE Y",
		"invert_x_label": "INVERT MOUSE X",
		"state_on": "ON",
		"state_off": "OFF",
		"faction_label": "FACTION",
		"team_ct": "POLICE DOGS (CT)",
		"team_t": "ROBBER CATS (T)",
		"team_ct_short": "CT",
		"team_t_short": "T",
		"freeze_countdown_sub": "WEAPONS LOCKED · LOOK AROUND · READY UP",
		"lets_go_banner": "LET'S GO!",
		"map_mode_label": "MAP MODE",
		"mode_bomb": "BOMB DEFUSAL",
		"mode_team": "TEAM BATTLE",
		"map_select_label": "MAP",
		"map_dust_sector": "Dust Sector",
		"map_cargo_dock": "Cargo Dock",
		"map_old_citadel": "Old Citadel",
		"map_snow_outpost": "Snow Outpost",
		"map_killhouse": "Killhouse Warehouse",
		"map_night_refinery": "Night Refinery",
		"bomb_plant_prompt": "[HOLD E] PLANT C4 (%s)",
		"bomb_plant_prompt_touch": "HOLD TO PLANT C4 (%s)",
		"bomb_defuse_prompt": "[HOLD E] DEFUSE C4",
		"bomb_defuse_prompt_touch": "HOLD TO DEFUSE C4",
		"bomb_planting_prog": "PLANTING C4... %d%%",
		"bomb_defusing_prog": "DEFUSING C4... %d%%",
		"bomb_planted_hud": "C4 PLANTED (%s) · %.1fs",
		"banner_bomb_planted": "C4 PLANTED AT SITE %s!",
		"banner_bomb_defused": "BOMB DEFUSED · POLICE WIN",
		"banner_bomb_exploded": "C4 DETONATED · ROBBERS WIN",
		"banner_ct_won": "ROUND WON · POLICE VICTORY",
		"banner_t_won": "ROUND WON · ROBBERS VICTORY",
		"spectating_label": "SPECTATING: %s · [SPACE] SKIP ROUND",
		"spectating_label_touch": "SPECTATING: %s",
		"skip_round_btn": "SKIP ROUND",
		"teams_alive_fmt": "CT %d/%d · T %d/%d",
		"title_features": "6 Maps (Bomb & Team) · Up to 10v10 Bots · CT vs T",
		"controls_hint": "WASD Move · Mouse / Arrows Aim · LMB Fire · RMB Scope · 1-5 Weapons · Hold G/F Grenades · E Pickup · B Buy · Esc Pause",
		"radar": "RADAR",
		"bots_alive": "%d/%d BOTS",
		"you": "YOU",
		"bot": "BOT",
		"bot_squad": "BOT SQUAD",
		"round_short": "R%d/%d",
		"buy_btn": "BUY [B]",
		"buy_btn_touch": "BUY",
		"sfx_on": "SFX ON",
		"muted": "MUTED",
		"pause_btn": "PAUSE",
		"hp": "HP",
		"kevlar_plus": "KEVLAR+",
		"armor": "ARMOR",
		"melee": "MELEE",
		"slot_knife": "KNIFE",
		"slot_he": "HE",
		"slot_flash": "FLASH",
		"weapon_rifle": "RIFLE",
		"weapon_he_frag": "HE FRAG",
		"pointer_hint": "Click Arena to Lock Mouse · Arrows to Look · B to Buy",
		"armory_title": "TACTICAL ARMORY",
		"armory_sub": "Purchase Rifles, SMGs, Sniper, Sidearms, Grenades & Armor",
		"armory_footer": "Press [B] or [Esc] to return to combat",
		"armory_footer_touch": "Tap DONE to return to combat",
		"done": "DONE",
		"equipped": "EQUIPPED",
		"full": "FULL",
		"stat_dmg_mag": "DMG %d · MAG %d",
		"stat_grenade": "RADIUS %dm · UTILITY",
		"kevlar_helmet_title": "KEVLAR + HELMET",
		"kevlar_helmet_desc": "Reduces torso & headshot damage",
		"pause_sub": "TACTICAL PAUSE",
		"pause_title": "MATCH PAUSED",
		"score": "SCORE",
		"kills": "KILLS",
		"accuracy": "ACCURACY",
		"resume_match": "RESUME MATCH",
		"restart_match": "RESTART MATCH",
		"main_menu": "MAIN MENU",
		"mission_accomplished": "MISSION ACCOMPLISHED",
		"squad_eliminated": "SQUAD ELIMINATED",
		"match_victory": "MATCH VICTORY",
		"defeat": "DEFEAT",
		"final_summary": "Final Score %d – %d · Difficulty: %s",
		"eliminations": "ELIMINATIONS",
		"headshots": "HEADSHOTS",
		"total_damage": "TOTAL DAMAGE",
		"play_again": "PLAY AGAIN",
		"try_again": "TRY AGAIN",
		"banner_round_1": "ROUND 1 · ELIMINATE HOSTILES",
		"banner_round_n": "ROUND %d · DEPLOY",
		"banner_round_won": "ROUND WON · ALL HOSTILES ELIMINATED",
		"banner_round_lost": "ROUND LOST · REGROUPING",
		"hint_ak47": "1-Tap Headshot · Heavy 7-Pattern",
		"hint_m4a1s": "Suppressed Precision · Tight Spray",
		"hint_awp": "RMB Scope · 1-Shot Torso/Head",
		"hint_awp_touch": "Optic Scope · 1-Shot Torso/Head",
		"hint_p90": "50-Rd Rush SMG · High Mobility",
		"hint_nova": "8-Pellet Buckshot · $900 Kill Bonus",
		"hint_deagle": ".50 AE Hand Cannon · 1-Tap Head",
		"hint_usps": "Silenced Sidearm · Crisp Accuracy",
		"hint_karambit": "+15% Sprint Speed · $1500 Bonus",
		"hint_he_grenade": "Bouncing Frag · Radial Blast",
		"hint_flashbang": "Tactical Blind · Stuns Bots",
		"name_he_grenade": "HE Grenade",
		"name_flashbang": "Flashbang",
		"name_karambit": "Karambit",
		"ad_bonus_cash_btn": "WATCH AD · +$1500",
		"ad_bonus_granted": "+$1500 TACTICAL SUPPLY GRANTED",
		"ad_next_match_btn": "WATCH AD · +$1500 NEXT MATCH",
		"ad_next_match_claimed": "+$1500 BONUS READY FOR NEXT MATCH",
		"ad_next_match_granted": "+$1500 AD BONUS READY FOR NEXT MATCH",
		"pickup_prompt_desktop": "[E] %s",
		"pickup_prompt_touch": "SWAP %s",
		"ad_simulated": "SIMULATED AD (DEBUG MODE)...",
		"ad_loading": "Loading ad, please try again...",
		"ad_not_ready": "Ads are not available on this platform",
		"privacy_policy_btn": "PRIVACY POLICY",
		"ad_privacy_btn": "AD PRIVACY OPTIONS",
		"ad_privacy_mobile_only": "Ad privacy options are only available on mobile",
		"ad_privacy_failed": "Unable to open ad privacy options right now",
		"touch_controls_label": "TOUCH JOYCON",
		"touch_mode_auto": "AUTO",
		"touch_mode_on": "ON",
		"touch_mode_off": "OFF",
		"touch_fire": "FIRE",
		"touch_jump": "JUMP",
		"touch_crouch": "CROUCH",
		"touch_reload": "RELOAD",
		"touch_scope": "SCOPE",
		"touch_he": "HE",
		"touch_flash": "FLASH",
		"controls_hint_touch": "Left Joycon Move · Right Drag Aim · Hold Fire & Drag to Track · Tap Weapon Slots to Switch",
		"edit_joycon_btn": "EDIT JOYCON",
		"joycon_editor_title": "JOYCON LAYOUT",
		"joycon_editor_hint": "Drag controls to move · Adjust size & opacity",
		"joycon_size_label": "SIZE",
		"joycon_alpha_label": "OPACITY",
		"joycon_reset_btn": "RESET",
		"joycon_cancel_btn": "CANCEL",
		"joycon_save_btn": "SAVE",
		"joycon_saved_toast": "JOYCON LAYOUT SAVED",
		"joycon_reset_toast": "JOYCON LAYOUT RESET TO DEFAULT",
		"joycon_item_joystick": "JOYSTICK",
		"joycon_item_fire": "FIRE",
		"joycon_item_jump": "JUMP",
		"joycon_item_crouch": "CROUCH",
		"joycon_item_reload": "RELOAD",
		"joycon_item_scope": "SCOPE",
		"joycon_item_pickup": "PICKUP",
		"joycon_item_bomb": "C4 BOMB",
		"joycon_item_he": "HE GRENADE",
		"joycon_item_flash": "FLASHBANG",
	},
	"vi": {
		"title_sub": "KHU VỰC SA MẠC // TÁC CHIẾN BOT · BẢN GODOT 4",
		"bot_ai_tier": "ĐỘ KHÓ BOT AI",
		"diff_recruit": "TÂN BINH",
		"diff_tactical": "CHIẾN THUẬT",
		"diff_elite": "TINH NHUỆ",
		"hostile_squad": "QUÂN SỐ MỖI BÊN",
		"bots_count": "%d BOT",
		"squad_size_fmt": "%d v %d",
		"language_label": "NGÔN NGỮ",
		"deploy_match": "BẮT ĐẦU TRẬN ĐẤU",
		"settings_btn": "CÀI ĐẶT",
		"settings_title": "CÀI ĐẶT CAMERA & ĐIỀU KHIỂN",
		"settings_close": "ĐÓNG",
		"camera_sens_label": "ĐỘ NHẠY CAMERA",
		"invert_y_label": "NGHỊCH ĐẢO CHUỘT (Y)",
		"invert_x_label": "NGHỊCH ĐẢO CHUỘT (X)",
		"state_on": "BẬT",
		"state_off": "TẮT",
		"faction_label": "CHỌN PHE",
		"team_ct": "CHÓ CẢNH SÁT (CT)",
		"team_t": "MÈO ĂN CƯỚP (T)",
		"team_ct_short": "CS",
		"team_t_short": "CƯỚP",
		"freeze_countdown_sub": "CHUẨN BỊ XUẤT PHÁT · CHỈ ĐƯỢC XOAY CAMERA",
		"lets_go_banner": "LET'S GO!",
		"map_mode_label": "LOẠI BẢN ĐỒ",
		"mode_bomb": "ĐẶT BOM",
		"mode_team": "ĐẤU ĐỘI",
		"map_select_label": "CHỌN BẢN ĐỒ",
		"map_dust_sector": "Khu Sa Mạc",
		"map_cargo_dock": "Cảng Container",
		"map_old_citadel": "Thành Cổ",
		"map_snow_outpost": "Tiền Đồn Tuyết",
		"map_killhouse": "Nhà Kho CQB",
		"map_night_refinery": "Lọc Dầu Đêm",
		"bomb_plant_prompt": "[GIỮ E] ĐẶT BOM C4 (%s)",
		"bomb_plant_prompt_touch": "GIỮ ĐỂ ĐẶT BOM (%s)",
		"bomb_defuse_prompt": "[GIỮ E] GỠ BOM C4",
		"bomb_defuse_prompt_touch": "GIỮ ĐỂ GỠ BOM",
		"bomb_planting_prog": "ĐANG ĐẶT BOM... %d%%",
		"bomb_defusing_prog": "ĐANG GỠ BOM... %d%%",
		"bomb_planted_hud": "BOM ĐÃ ĐẶT (%s) · %.1fs",
		"banner_bomb_planted": "BOM C4 ĐÃ ĐƯỢC ĐẶT TẠI SITE %s!",
		"banner_bomb_defused": "ĐÃ GỠ BOM · CẢNH SÁT THẮNG HIỆP",
		"banner_bomb_exploded": "BOM ĐÃ NỔ · ĂN CƯỚP THẮNG HIỆP",
		"banner_ct_won": "CẢNH SÁT THẮNG HIỆP",
		"banner_t_won": "ĂN CƯỚP THẮNG HIỆP",
		"spectating_label": "ĐANG XEM ĐỒNG MINH: %s · [SPACE] QUA HIỆP",
		"spectating_label_touch": "ĐANG XEM: %s",
		"skip_round_btn": "QUA HIỆP",
		"teams_alive_fmt": "CS %d/%d · CƯỚP %d/%d",
		"title_features": "6 Bản Đồ (Đặt Bom & Đấu Đội) · Tối Đa 10v10 · Cảnh Sát vs Ăn Cướp",
		"controls_hint": "WASD Di chuyển · Chuột/Mũi tên Ngắm · Trái Bắn · Phải Ống ngắm · 1-5 Đổi súng · Giữ G/F Ném lựu đạn · E Nhặt súng · B Mua đồ · Esc Tạm dừng",
		"radar": "RA-ĐA",
		"bots_alive": "%d/%d BOT",
		"you": "BẠN",
		"bot": "BOT",
		"bot_squad": "ĐỘI BOT",
		"round_short": "HIỆP %d/%d",
		"buy_btn": "MUA [B]",
		"buy_btn_touch": "MUA",
		"sfx_on": "ÂM: BẬT",
		"muted": "ÂM: TẮT",
		"pause_btn": "TẠM DỪNG",
		"hp": "MÁU",
		"kevlar_plus": "GIÁP+MŨ",
		"armor": "GIÁP",
		"melee": "CẬN CHIẾN",
		"slot_knife": "DAO",
		"slot_he": "LỰU NỔ",
		"slot_flash": "CHOÁNG",
		"weapon_rifle": "SÚNG TRƯỜNG",
		"weapon_he_frag": "LỰU NỔ",
		"pointer_hint": "Nhấn vào màn hình để khóa chuột · Mũi tên để xoay · B để mua đồ",
		"armory_title": "KHO VŨ KHÍ CHIẾN THUẬT",
		"armory_sub": "Mua Súng Trường, Tiểu Liên, Bắn Tỉa, Súng Lục, Lựu Đạn & Giáp",
		"armory_footer": "Nhấn [B] hoặc [Esc] để quay lại chiến đấu",
		"armory_footer_touch": "Chạm XONG để quay lại chiến đấu",
		"done": "XONG",
		"equipped": "ĐANG DÙNG",
		"full": "ĐẦY GIÁP",
		"stat_dmg_mag": "SÁT THƯƠNG %d · BĂNG %d",
		"stat_grenade": "BÁN KÍNH %dm · CHIẾN THUẬT",
		"kevlar_helmet_title": "GIÁP KEVLAR + MŨ",
		"kevlar_helmet_desc": "Giảm sát thương thân & đầu",
		"pause_sub": "TẠM DỪNG CHIẾN THUẬT",
		"pause_title": "ĐANG TẠM DỪNG",
		"score": "TỈ SỐ",
		"kills": "HẠ GỤC",
		"accuracy": "CHÍNH XÁC",
		"resume_match": "TIẾP TỤC TRẬN ĐẤU",
		"restart_match": "CHƠI LẠI TỪ ĐẦU",
		"main_menu": "MENU CHÍNH",
		"mission_accomplished": "HOÀN THÀNH NHIỆM VỤ",
		"squad_eliminated": "BẠN ĐÃ BỊ HẠ GỤC",
		"match_victory": "CHIẾN THẮNG",
		"defeat": "THẤT BẠI",
		"final_summary": "Tỉ số chung cuộc %d – %d · Độ khó: %s",
		"eliminations": "MẠNG HẠ GỤC",
		"headshots": "BẮN TRÚNG ĐẦU",
		"total_damage": "TỔNG SÁT THƯƠNG",
		"play_again": "CHƠI LẠI",
		"try_again": "THỬ LẠI",
		"banner_round_1": "HIỆP 1 · TIÊU DIỆT TOÀN BỘ ĐỊCH",
		"banner_round_n": "HIỆP %d · TRIỂN KHAI",
		"banner_round_won": "THẮNG HIỆP · ĐÃ HẠ TOÀN BỘ ĐỊCH",
		"banner_round_lost": "THUA HIỆP · CHUẨN BỊ HIỆP MỚI",
		"hint_ak47": "1 viên trúng đầu · Giật mạnh hình số 7",
		"hint_m4a1s": "Giảm thanh chuẩn xác · Đạn chụm ổn định",
		"hint_awp": "Chuột phải ngắm · 1 viên hạ ngực/đầu",
		"hint_awp_touch": "Có ống ngắm · 1 viên hạ ngực/đầu",
		"hint_p90": "Tiểu liên 50 viên · Cơ động cực cao",
		"hint_nova": "8 viên đạn ghém · Thưởng $900/mạng",
		"hint_deagle": "Súng lục hạng nặng · 1 viên trúng đầu",
		"hint_usps": "Súng phụ giảm thanh · Độ chính xác cao",
		"hint_karambit": "+15% tốc chạy · Thưởng $1500/mạng",
		"hint_he_grenade": "Lựu đạn nảy tường · Nổ sát thương vùng",
		"hint_flashbang": "Gây chói chiến thuật · Làm mù Bot địch",
		"name_he_grenade": "Lựu Đạn Nổ",
		"name_flashbang": "Lựu Đạn Choáng",
		"name_karambit": "Dao Karambit",
		"ad_bonus_cash_btn": "XEM QC · +$1500",
		"ad_bonus_granted": "ĐÃ NHẬN +$1500 TIẾP TẾ CHIẾN THUẬT",
		"ad_next_match_btn": "XEM QC · +$1500 TRẬN SAU",
		"ad_next_match_claimed": "ĐÃ SẴN SÀNG +$1500 CHO TRẬN SAU",
		"ad_next_match_granted": "ĐÃ NHẬN +$1500 THƯỞNG CHO TRẬN KẾ TIẾP",
		"pickup_prompt_desktop": "[E] %s",
		"pickup_prompt_touch": "ĐỔI %s",
		"ad_simulated": "QUẢNG CÁO GIẢ LẬP (CHẾ ĐỘ DEBUG)...",
		"ad_loading": "Đang tải quảng cáo, vui lòng thử lại...",
		"ad_not_ready": "Quảng cáo chưa sẵn sàng trên nền tảng này",
		"privacy_policy_btn": "CHÍNH SÁCH BẢO MẬT",
		"ad_privacy_btn": "TÙY CHỌN QUẢNG CÁO",
		"ad_privacy_mobile_only": "Tùy chọn quảng cáo chỉ khả dụng trên điện thoại",
		"ad_privacy_failed": "Không mở được tùy chọn quảng cáo lúc này",
		"touch_controls_label": "TAY CẦM CẢM ỨNG",
		"touch_mode_auto": "TỰ ĐỘNG",
		"touch_mode_on": "BẬT",
		"touch_mode_off": "TẮT",
		"touch_fire": "BẮN",
		"touch_jump": "NHẢY",
		"touch_crouch": "NGỒI",
		"touch_reload": "NẠP",
		"touch_scope": "NGẮM",
		"touch_he": "NỔ",
		"touch_flash": "CHÓI",
		"controls_hint_touch": "Joycon trái Di chuyển · Vuốt phải Xoay góc nhìn · Giữ nút Bắn + Kéo để lia tâm · Chạm ô vũ khí để đổi súng",
		"edit_joycon_btn": "SỬA JOYCON",
		"joycon_editor_title": "TÙY CHỈNH JOYCON",
		"joycon_editor_hint": "Chạm & kéo nút để đổi vị trí · Chỉnh cỡ & độ mờ",
		"joycon_size_label": "CỠ",
		"joycon_alpha_label": "ĐỘ MỜ",
		"joycon_reset_btn": "MẶC ĐỊNH",
		"joycon_cancel_btn": "HỦY",
		"joycon_save_btn": "LƯU",
		"joycon_saved_toast": "ĐÃ LƯU BỐ CỤC JOYCON",
		"joycon_reset_toast": "ĐÃ ĐẶT LẠI JOYCON MẶC ĐỊNH",
		"joycon_item_joystick": "JOYSTICK",
		"joycon_item_fire": "BẮN",
		"joycon_item_jump": "NHẢY",
		"joycon_item_crouch": "NGỒI",
		"joycon_item_reload": "NẠP ĐẠN",
		"joycon_item_scope": "ỐNG NGẮM",
		"joycon_item_pickup": "NHẶT SÚNG",
		"joycon_item_bomb": "BOM C4",
		"joycon_item_he": "LỰU NỔ",
		"joycon_item_flash": "LỰU CHOÁNG",
	},
}

static func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		var saved: String = String(cfg.get_value("ui", "language", current_lang))
		if STRINGS.has(saved):
			current_lang = saved
		var saved_touch: String = String(cfg.get_value("input", "touch_mode", touch_mode))
		if saved_touch in ["auto", "on", "off"]:
			touch_mode = saved_touch
		camera_sensitivity = clampf(float(cfg.get_value("input", "camera_sensitivity", camera_sensitivity)), 0.25, 3.0)
		invert_mouse_y = bool(cfg.get_value("input", "invert_mouse_y", invert_mouse_y))
		invert_mouse_x = bool(cfg.get_value("input", "invert_mouse_x", invert_mouse_x))
		touch_layout.clear()
		if cfg.has_section("touch_layout"):
			for cid in TOUCH_CONTROL_IDS:
				if cfg.has_section_key("touch_layout", cid):
					var raw = cfg.get_value("touch_layout", cid, null)
					if raw is Dictionary:
						touch_layout[cid] = _sanitize_touch_entry(raw)

static func _sanitize_touch_entry(raw: Dictionary) -> Dictionary:
	return {
		"x": clampf(float(raw.get("x", 0.5)), 0.0, 1.0),
		"y": clampf(float(raw.get("y", 0.5)), 0.0, 1.0),
		"scale": clampf(float(raw.get("scale", 1.0)), 0.60, 1.60),
		"alpha": clampf(float(raw.get("alpha", 1.0)), 0.25, 1.00),
	}

static func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value("ui", "language", current_lang)
	cfg.set_value("input", "touch_mode", touch_mode)
	cfg.set_value("input", "camera_sensitivity", camera_sensitivity)
	cfg.set_value("input", "invert_mouse_y", invert_mouse_y)
	cfg.set_value("input", "invert_mouse_x", invert_mouse_x)
	if cfg.has_section("touch_layout"):
		cfg.erase_section("touch_layout")
	for cid in touch_layout.keys():
		if cid in TOUCH_CONTROL_IDS and touch_layout[cid] is Dictionary:
			cfg.set_value("touch_layout", cid, _sanitize_touch_entry(touch_layout[cid]))
	cfg.save(SETTINGS_PATH)

static func set_language(lang: String) -> void:
	if not STRINGS.has(lang):
		return
	ensure_loaded()
	current_lang = lang
	_save_settings()

static func get_language() -> String:
	ensure_loaded()
	return current_lang

static func set_touch_mode(mode: String) -> void:
	if not (mode in ["auto", "on", "off"]):
		return
	ensure_loaded()
	touch_mode = mode
	_save_settings()

static func get_touch_mode() -> String:
	ensure_loaded()
	return touch_mode

static func set_camera_sensitivity(val: float) -> void:
	ensure_loaded()
	camera_sensitivity = clampf(val, 0.25, 3.0)
	_save_settings()

static func get_camera_sensitivity() -> float:
	ensure_loaded()
	return camera_sensitivity

static func set_invert_mouse_y(val: bool) -> void:
	ensure_loaded()
	invert_mouse_y = val
	_save_settings()

static func get_invert_mouse_y() -> bool:
	ensure_loaded()
	return invert_mouse_y

static func set_invert_mouse_x(val: bool) -> void:
	ensure_loaded()
	invert_mouse_x = val
	_save_settings()

static func get_invert_mouse_x() -> bool:
	ensure_loaded()
	return invert_mouse_x

static func get_touch_layout() -> Dictionary:
	ensure_loaded()
	return touch_layout.duplicate(true)

static func set_touch_layout(layout: Dictionary) -> void:
	ensure_loaded()
	var clean: Dictionary = {}
	for cid in layout.keys():
		if cid in TOUCH_CONTROL_IDS and layout[cid] is Dictionary:
			clean[cid] = _sanitize_touch_entry(layout[cid])
	touch_layout = clean
	_save_settings()

static func reset_touch_layout() -> void:
	ensure_loaded()
	touch_layout.clear()
	_save_settings()

static func tr_key(key: String) -> String:
	ensure_loaded()
	var table: Dictionary = STRINGS.get(current_lang, STRINGS["en"])
	if table.has(key):
		return String(table[key])
	return String(STRINGS["en"].get(key, key))

static func difficulty_label(diff: GameTypes.BotDifficulty) -> String:
	match diff:
		GameTypes.BotDifficulty.RECRUIT:
			return tr_key("diff_recruit")
		GameTypes.BotDifficulty.TACTICAL:
			return tr_key("diff_tactical")
		GameTypes.BotDifficulty.ELITE:
			return tr_key("diff_elite")
	return tr_key("diff_tactical")

static func weapon_display_name(weapon_id: String) -> String:
	var key := "name_" + weapon_id
	var table: Dictionary = STRINGS.get(get_language(), STRINGS["en"])
	if table.has(key):
		return String(table[key])
	if GameTypes.WEAPONS.has(weapon_id):
		return String(GameTypes.WEAPONS[weapon_id]["name"])
	return weapon_id.to_upper()

static func weapon_role_hint(weapon_id: String) -> String:
	var key := "hint_" + weapon_id
	return tr_key(key)

static func team_label(team: GameTypes.Team) -> String:
	return tr_key("team_ct") if team == GameTypes.Team.CT else tr_key("team_t")

static func team_short_label(team: GameTypes.Team) -> String:
	return tr_key("team_ct_short") if team == GameTypes.Team.CT else tr_key("team_t_short")

static func map_mode_label(mode: GameTypes.MapMode) -> String:
	return tr_key("mode_bomb") if mode == GameTypes.MapMode.BOMB else tr_key("mode_team")

static func format_banner(banner_key: String, banner_arg = 0) -> String:
	if banner_key.is_empty():
		return ""
	if banner_key == "banner_round_n":
		return tr_key("banner_round_n") % int(banner_arg)
	if banner_key == "banner_bomb_planted":
		return tr_key("banner_bomb_planted") % String(banner_arg)
	return tr_key(banner_key)
