# Tài liệu Tra cứu Điều khiển, Cấu hình & API — CS-PROTOCOL

> **Phương pháp**: Diátaxis (Tài liệu tra cứu kỹ thuật)  
> **Ngôn ngữ**: [English](../../en/04-reference/controls-config-api.md) | Tiếng Việt

---

## 1. Tra cứu Input Map & Điều khiển

### 1.1 Input Actions trong `project.godot` (`[input]`)

| Tên Action | Phím / Nút gắn | Chức năng |
| --- | --- | --- |
| `move_forward` | `W` | Tiến tới |
| `move_back` | `S` | Lùi lại |
| `move_left` | `A` | Lách trái |
| `move_right` | `D` | Lách phải |
| `jump` | `Space` | Nhảy (đồng thời bỏ qua hiệp khi đang Quan sát) |
| `crouch` | `Ctrl`, `C` | Giữ để ngồi (chiều cao `1.3m`, độ tản đạn `×0.72`) |
| `walk` | `Shift` | Đi nhẹ (`3.8 m/s`, không phát tiếng bước chân) |
| `reload` | `R` | Nạp đạn cho vũ khí đang cầm |
| `fire` | Chuột trái (`button_index = 1`) | Bắn / ném lựu đạn *(trên macOS, `Ctrl + Click` bị đổi thành `RMB` vẫn được xử lý là bắn)* |
| `scope` | Chuột phải (`button_index = 2`) | Bật/tắt ống ngắm AWP / hủy gồng lựu đạn |
| `buy_menu` | `B` | Mở/đóng Kho Vũ Khí |
| `pause_game` | `Esc`, `P` | Mở/đóng Pause (đóng Kho Vũ Khí hoặc Cài đặt nếu đang mở) |
| `mute_audio` | `M` | Bật/tắt tiếng toàn bộ game |

Các phím trực tiếp xử lý trong `FpsGameController._unhandled_input()` / `_update_player()`:
- `1`–`5`: Chọn ô vũ khí (Súng chính, Súng lục, Dao, HE, Flash)
- `G` / `F`: Giữ để gồng lực và thả để ném HE / Flashbang
- `E`: Chạm để nhặt/đổi súng rơi gần nhất; giữ tại Site/C4 để đặt hoặc gỡ bom
- `↑` `↓` `←` `→`: Xoay camera dự phòng bằng bàn phím

### 1.2 Vùng Cảm ứng & Nút tùy chỉnh (`TouchControls.gd`)

| Tham số / ID Nút | Mặc định / Miền giá trị | Mô tả |
| --- | --- | --- |
| Vùng Trái (Di chuyển) | `x < 48%`, `y >= 24%` | Dành riêng cho `_move_finger`; deadzone `0.12`, bán kính gốc `108px`, núm `44px`. |
| Vùng Phải (Ngắm & Nút) | `x >= 48%` | Dành cho `_look_finger` và cụm nút tác chiến; `MAX_LOOK_STEP_PX = 180.0`. |
| 10 Nút sửa được (`EDIT_ORDER`) | `joystick`, `fire`, `jump`, `crouch`, `reload`, `scope`, `pickup`, `bomb`, `he`, `flash` | Tùy chỉnh trong Joycon Editor: tọa độ chuẩn hóa `x, y ∈ [0, 1]`, `scale ∈ [0.60, 1.60]`, `alpha ∈ [0.25, 1.00]`. |

---

## 2. Tra cứu Tệp Cấu hình

### 2.1 Các mục chính trong `project.godot`

| Mục | Khóa | Giá trị / Mục đích |
| --- | --- | --- |
| `[application]` | `config/name`, `config/version`, `run/main_scene` | `"CS-PROTOCOL // Tactical Bot FPS"`, `"1.0.0"`, `"res://scenes/Main.tscn"` |
| `[app_info]` | `short_name`, `developer`, `website`, `privacy_policy_path`, `support_email` | Đọc qua `AppInfo` (`scripts/util/app_info.gd`). Một nguồn duy nhất cho thông tin Store & Chính sách bảo mật. |
| `[admob]` | `general/android/app_id`, `general/ios/app_id` | App ID Google AdMob (thay mã mẫu có dấu `~` bằng App ID thật trước khi nộp Store). |
| `[autoload]` | `TacticalAudio`, `AdManager` | Singleton toàn cục nạp trước `Main.tscn`. |
| `[display]` | `viewport_width/height`, `stretch/mode`, `stretch/aspect`, `handheld/orientation` | `1280×720`, `canvas_items`, `expand`, `6` (`sensor_landscape`). |
| `[rendering]` | `renderer/rendering_method(.mobile)`, `msaa_3d`, `import_etc2_astc` | `gl_compatibility`, `msaa_3d = 1`, bật nén ETC2/ASTC. |

### 2.2 Lưu trữ Cài đặt Người dùng (`user://settings.cfg`)

| Mục | Khóa | Kiểu / Giá trị | Module quản lý |
| --- | --- | --- | --- |
| `[ui]` | `language` | `"vi"` (mặc định) \| `"en"` | `Localization` |
| `[input]` | `touch_mode` | `"auto"` (mặc định) \| `"on"` \| `"off"` | `Localization` |
| `[input]` | `camera_sensitivity` | `float` trong `[0.25, 3.0]` (mặc định `1.0`) | `Localization` |
| `[input]` | `invert_mouse_x`, `invert_mouse_y` | `bool` (mặc định `false`) | `Localization` |
| `[touch_layout]` | `<control_id>` (10 khóa) | `Dictionary {x, y, scale, alpha}` | `Localization` / `TouchControls` |
| `[ads]` | `removed` | `bool` (mặc định `false`) | `AdManagerNode` |

---

## 3. Danh mục API & Signal của các Module cốt lõi

### 3.1 `FpsGameController` (`scripts/game/FpsGameController.gd`)

**Signals**:
- `hud_updated(snapshot: Dictionary)` — Phát khi đổi trạng thái và định kỳ trong `PLAYING` để cập nhật toàn bộ HUD.
- `phase_changed(next_phase: GameTypes.GamePhase)` — Phát khi chuyển giữa `TITLE`, `PLAYING`, `PAUSED`, `GAMEOVER`.

**Phương thức công khai chính**:
- `start_new_match(diff, count, map_id, team)` — Bắt đầu trận 5 hiệp mới, dọn vũ khí rơi, cộng thưởng QC trận sau nếu có, sinh 2 đội và bắt đầu đếm ngược 3s.
- `select_map(map_id: String)` / `set_player_team(team: GameTypes.Team)` — Đổi bản đồ xem trước và cập nhật chủ đề bóng nhân vật/viewmodel theo phe.
- `set_phase(next_phase)` / `set_buy_menu_open(open_state: bool)`
- `buy_item(item: String) -> Dictionary` — Kiểm tra bằng `GameRules.evaluate_purchase()`, trừ tiền và trang bị vật phẩm.
- `grant_ad_bonus_cash(amount: int = 1500)` / `queue_next_match_bonus_cash(amount: int = 1500)`
- `select_slot(slot_idx: int, force_equip: bool = false)`
- `start_grenade_charge(kind, source)` / `release_grenade_charge(source)` / `cancel_grenade_charge()`
- `try_pickup_nearby_weapon() -> bool` / `skip_spectator_round()`
- Liên kết điều khiển cảm ứng ảo: `set_virtual_move(vec)`, `apply_virtual_look(delta_px)`, `set_virtual_fire(pressed)`, `set_virtual_crouch(active)`, `set_virtual_bomb_hold(held)`, `trigger_virtual_jump()`, `trigger_virtual_reload()`, `trigger_virtual_scope()`, `trigger_virtual_grenade(kind, charge)`, `trigger_virtual_pickup()`, `reset_virtual_inputs()`.
- `step_simulation(dt: float)` — Bước mô phỏng tất định dùng chung cho `_physics_process()` và bộ test headless.
- `get_hud_snapshot() -> Dictionary` / `push_hud_snapshot()`

### 3.2 Cấu trúc Snapshot `hud_updated` (Các trường chính)

| Nhóm | Danh sách trường |
| --- | --- |
| **Pha & Trận đấu** | `phase`, `round`, `max_rounds`, `player_score`, `bot_score`, `is_victory`, `difficulty`, `bot_count`, `map_id`, `map_mode`, `player_team`, `freeze_timer`, `is_frozen`, `lets_go_timer` |
| **Sinh lực & Kinh tế** | `hp`, `armor`, `has_helmet`, `cash`, `is_crouching` |
| **Đội hình & Ra-đa** | `bots_alive`, `total_bots`, `ally_alive`, `ally_total`, `ct_alive`, `ct_total`, `t_alive`, `t_total`, `radar_blips`, `player_x`, `player_z`, `player_yaw` |
| **Vũ khí & Nạp đạn** | `active_slot`, `active_weapon_id`, `active_weapon_name`, `ammo_in_mag`, `reserve_ammo`, `is_reloading`, `reload_progress`, `is_equipping`, `equip_progress`, `is_scoped`, `awp_bolt_cycling`, `awp_rescope_pending`, `slots`, `he_count`, `flash_count`, `nearby_pickup_weapon_id` |
| **Bom & Quan sát** | `bomb_state`, `bomb_site_label`, `bomb_timer`, `bomb_pos_x`, `bomb_pos_z`, `bomb_action_progress`, `bomb_prompt_action`, `bomb_prompt_site`, `spectating`, `spectate_ally_name` |
| **Phản hồi Chiến đấu** | `crosshair_spread`, `flash_alpha`, `damage_flash_alpha`, `hitmarker_type`, `grenade_charging`, `grenade_charge_ratio`, `grenade_charge_kind`, `round_banner`, `round_banner_key`, `round_banner_arg`, `killfeed`, `killfeed_version`, `kill_streak_count`, `kill_streak_event_id`, `kill_streak_headshot` |
| **Thống kê & Input** | `kills`, `headshots`, `shots_fired`, `shots_hit`, `damage_dealt`, `pointer_locked`, `touch_controls_enabled` |

### 3.3 `AdManagerNode` (`scripts/autoload/ad_manager.gd`)

**Signals**:
- `rewarded_finished(tag: String, earned: bool)`
- `status_message(message: String)`

**Phương thức công khai**:
- `static use_test_ids() -> bool`
- `ads_enabled_for_user() -> bool` / `set_ads_removed(removed: bool)`
- `can_request_ads() -> bool` / `privacy_options_required() -> bool` / `show_privacy_options()`
- `is_rewarded_ready() -> bool` / `show_rewarded(tag: String, callback: Callable = Callable())`
- `maybe_show_interstitial(_placement: String = "") -> bool`

### 3.4 `TacticalAudioManager` (`scripts/audio/TacticalAudio.gd`)
- `set_muted(val: bool)` / `set_ad_mute(val: bool)`
- `play_gunshot(weapon_id, distance_attenuation)`, `play_weapon_draw(weapon_id, is_rack_phase)`, `play_reload()`, `play_bolt_cycle()`, `play_metallic_click(freq)`
- `play_hitmarker(headshot)`, `play_player_hurt()`, `play_footstep()`, `play_grenade_bounce()`, `play_explosion(is_flash)`
- `play_bomb_beep(urgency)`, `play_countdown_tick(seconds_left)`, `play_lets_go(team)`, `play_multikill(streak, team)`, `play_round_sting(victory)`, `has_voice_stream(key)`

### 3.5 `TouchControls` (`scripts/ui/TouchControls.gd`)
- **Signals**: `move_changed`, `look_dragged`, `fire_changed`, `jump_pressed`, `crouch_toggled`, `reload_pressed`, `scope_pressed`, `grenade_pressed`, `grenade_charge_started`, `grenade_charge_released`, `pickup_pressed`, `bomb_hold_changed`, `touch_input_detected`, `safe_insets_changed`, `edit_selection_changed`.
- **API Trình chỉnh sửa**: `set_edit_mode(enabled)`, `select_edit_control(id)`, `set_control_position(id, screen_pos)`, `set_selected_control_scale(val)`, `set_selected_control_alpha(val)`, `get_control_rect_info(id)`, `load_custom_layout(dict)`, `get_custom_layout()`, `reset_custom_layout()`.
