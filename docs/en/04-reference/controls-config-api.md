# Controls, Configuration & Module API Reference — CS-PROTOCOL

> **Framework**: Diátaxis (Technical Reference)  
> **Language**: English | [Tiếng Việt](../../vi/04-reference/controls-config-api.md)

---

## 1. Input Map & Controls Reference

### 1.1 Godot Input Actions (`project.godot` `[input]`)

| Action Name | Bound Keys / Buttons | Behavior |
| --- | --- | --- |
| `move_forward` | `W` | Move forward |
| `move_back` | `S` | Move backward |
| `move_left` | `A` | Strafe left |
| `move_right` | `D` | Strafe right |
| `jump` | `Space` | Jump (also skips round while spectating) |
| `crouch` | `Ctrl`, `C` | Hold to crouch (`1.3m` height, `×0.72` spread) |
| `walk` | `Shift` | Silent walk (`3.8 m/s`, suppresses footsteps) |
| `reload` | `R` | Reload active weapon |
| `fire` | Mouse Left (`button_index = 1`) | Primary fire / throw held grenade *(macOS `Ctrl + Click` remapped `RMB` also fires)* |
| `scope` | Mouse Right (`button_index = 2`) | Toggle AWP scope / cancel grenade charge |
| `buy_menu` | `B` | Open/close Tactical Armory |
| `pause_game` | `Esc`, `P` | Toggle Pause modal (closes Buy Menu/Settings if open) |
| `mute_audio` | `M` | Toggle audio mute |

Additional direct keys handled in `FpsGameController._unhandled_input()` / `_update_player()`:
- `1`–`5`: Select inventory slot (Primary, Pistol, Knife, HE, Flash)
- `G` / `F`: Hold to charge and release to throw HE / Flashbang
- `E`: Tap to pickup/swap nearby dropped weapon; hold on bomb site / planted C4 to plant or defuse
- `↑` `↓` `←` `→`: Keyboard camera look fallback

### 1.2 TouchControls Zones & Editable Controls (`TouchControls.gd`)

| Parameter / Control ID | Default / Range | Description |
| --- | --- | --- |
| Left Zone (Move) | `x < 48%`, `y >= 24%` | Bound exclusively to `_move_finger`; deadzone `0.12`, base radius `108px`, knob `44px`. |
| Right Zone (Look & Buttons) | `x >= 48%` | Bound to `_look_finger` and action icons; `MAX_LOOK_STEP_PX = 180.0`. |
| Editable Control IDs (`EDIT_ORDER`) | `joystick`, `fire`, `jump`, `crouch`, `reload`, `scope`, `pickup`, `bomb`, `he`, `flash` | Configurable in Pre-Match Joycon Editor: normalized `x, y ∈ [0, 1]`, `scale ∈ [0.60, 1.60]`, `alpha ∈ [0.25, 1.00]`. |

---

## 2. Configuration Files Reference

### 2.1 `project.godot` Key Sections

| Section | Key | Current Value / Purpose |
| --- | --- | --- |
| `[application]` | `config/name`, `config/version`, `run/main_scene` | `"CS-PROTOCOL // Tactical Bot FPS"`, `"1.0.0"`, `"res://scenes/Main.tscn"` |
| `[app_info]` | `short_name`, `developer`, `website`, `privacy_policy_path`, `support_email` | Read via `AppInfo` (`scripts/util/app_info.gd`). Single source of truth for store & privacy links. |
| `[admob]` | `general/android/app_id`, `general/ios/app_id` | Google AdMob App IDs (replace Google sample `~` IDs with real App IDs before production release). |
| `[autoload]` | `TacticalAudio`, `AdManager` | Global singletons loaded before `Main.tscn`. |
| `[display]` | `viewport_width/height`, `stretch/mode`, `stretch/aspect`, `handheld/orientation` | `1280×720`, `canvas_items`, `expand`, `6` (`sensor_landscape`). |
| `[rendering]` | `renderer/rendering_method(.mobile)`, `msaa_3d`, `import_etc2_astc` | `gl_compatibility`, `msaa_3d = 1`, ETC2/ASTC enabled. |

### 2.2 User Persistence (`user://settings.cfg`)

| Section | Key | Type / Values | Owner |
| --- | --- | --- | --- |
| `[ui]` | `language` | `"vi"` (default) \| `"en"` | `Localization` |
| `[input]` | `touch_mode` | `"auto"` (default) \| `"on"` \| `"off"` | `Localization` |
| `[input]` | `camera_sensitivity` | `float` clamped `[0.25, 3.0]` (default `1.0`) | `Localization` |
| `[input]` | `invert_mouse_x`, `invert_mouse_y` | `bool` (default `false`) | `Localization` |
| `[touch_layout]` | `<control_id>` (10 keys) | `Dictionary {x, y, scale, alpha}` | `Localization` / `TouchControls` |
| `[ads]` | `removed` | `bool` (default `false`) | `AdManagerNode` |

---

## 3. Core Module APIs & Signals

### 3.1 `FpsGameController` (`scripts/game/FpsGameController.gd`)

**Signals**:
- `hud_updated(snapshot: Dictionary)` — Emitted on state transitions and throttled during `PLAYING` to drive all HUD components.
- `phase_changed(next_phase: GameTypes.GamePhase)` — Emitted on phase transitions (`TITLE`, `PLAYING`, `PAUSED`, `GAMEOVER`).

**Key Public Methods**:
- `start_new_match(diff, count, map_id, team)` — Initializes a fresh 5-round match, clears dropped weapons, applies any queued ad bonus cash, spawns teams, and starts the 3s freeze countdown.
- `select_map(map_id: String)` / `set_player_team(team: GameTypes.Team)` — Live-updates arena preview and player shadow/viewmodel faction theme.
- `set_phase(next_phase)` / `set_buy_menu_open(open_state: bool)`
- `buy_item(item: String) -> Dictionary` — Validates via `GameRules.evaluate_purchase()`, deducts cash, equips/grants item.
- `grant_ad_bonus_cash(amount: int = 1500)` / `queue_next_match_bonus_cash(amount: int = 1500)`
- `select_slot(slot_idx: int, force_equip: bool = false)`
- `start_grenade_charge(kind, source)` / `release_grenade_charge(source)` / `cancel_grenade_charge()`
- `try_pickup_nearby_weapon() -> bool` / `skip_spectator_round()`
- Virtual touch bindings: `set_virtual_move(vec)`, `apply_virtual_look(delta_px)`, `set_virtual_fire(pressed)`, `set_virtual_crouch(active)`, `set_virtual_bomb_hold(held)`, `trigger_virtual_jump()`, `trigger_virtual_reload()`, `trigger_virtual_scope()`, `trigger_virtual_grenade(kind, charge)`, `trigger_virtual_pickup()`, `reset_virtual_inputs()`.
- `step_simulation(dt: float)` — Deterministic simulation step used both by `_physics_process()` and headless tests.
- `get_hud_snapshot() -> Dictionary` / `push_hud_snapshot()`

### 3.2 `hud_updated` Snapshot Schema (Key Fields)

| Group | Fields |
| --- | --- |
| **Phase & Match** | `phase`, `round`, `max_rounds`, `player_score`, `bot_score`, `is_victory`, `difficulty`, `bot_count`, `map_id`, `map_mode`, `player_team`, `freeze_timer`, `is_frozen`, `lets_go_timer` |
| **Vitals & Economy** | `hp`, `armor`, `has_helmet`, `cash`, `is_crouching` |
| **Squads & Radar** | `bots_alive`, `total_bots`, `ally_alive`, `ally_total`, `ct_alive`, `ct_total`, `t_alive`, `t_total`, `radar_blips`, `player_x`, `player_z`, `player_yaw` |
| **Weapons & Reload** | `active_slot`, `active_weapon_id`, `active_weapon_name`, `ammo_in_mag`, `reserve_ammo`, `is_reloading`, `reload_progress`, `is_equipping`, `equip_progress`, `is_scoped`, `awp_bolt_cycling`, `awp_rescope_pending`, `slots`, `he_count`, `flash_count`, `nearby_pickup_weapon_id` |
| **Bomb & Spectator** | `bomb_state`, `bomb_site_label`, `bomb_timer`, `bomb_pos_x`, `bomb_pos_z`, `bomb_action_progress`, `bomb_prompt_action`, `bomb_prompt_site`, `spectating`, `spectate_ally_name` |
| **Combat Feedback** | `crosshair_spread`, `flash_alpha`, `damage_flash_alpha`, `hitmarker_type`, `grenade_charging`, `grenade_charge_ratio`, `grenade_charge_kind`, `round_banner`, `round_banner_key`, `round_banner_arg`, `killfeed`, `killfeed_version`, `kill_streak_count`, `kill_streak_event_id`, `kill_streak_headshot` |
| **Stats & Input** | `kills`, `headshots`, `shots_fired`, `shots_hit`, `damage_dealt`, `pointer_locked`, `touch_controls_enabled` |

### 3.3 `AdManagerNode` (`scripts/autoload/ad_manager.gd`)

**Signals**:
- `rewarded_finished(tag: String, earned: bool)`
- `status_message(message: String)`

**Public Methods**:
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
- **Editor API**: `set_edit_mode(enabled)`, `select_edit_control(id)`, `set_control_position(id, screen_pos)`, `set_selected_control_scale(val)`, `set_selected_control_alpha(val)`, `get_control_rect_info(id)`, `load_custom_layout(dict)`, `get_custom_layout()`, `reset_custom_layout()`.
