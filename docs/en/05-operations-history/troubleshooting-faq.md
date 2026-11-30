# Troubleshooting & FAQ — CS-PROTOCOL

> **Audience**: Players, QA Testers, and Developers  
> **Language**: English | [Tiếng Việt](../../vi/05-operations-history/troubleshooting-faq.md)

---

## 1. Gameplay & Controls FAQ

### Q: Why can't I move or fire for the first 3 seconds of each round?
**A**: Every round starts with a intentional **3-second Tactical Freeze Countdown** (`3 → 2 → 1 → LET'S GO!`). Movement, firing, grenade charging, and bots are locked during freeze time, while camera rotation and the Buy Menu remain available so you can orient and purchase gear.

### Q: On macOS, crouching with `Ctrl` and clicking fires or acts weird — is that supported?
**A**: Yes. macOS remaps `Ctrl + Left-Click` to `MOUSE_BUTTON_RIGHT`. `FpsGameController` explicitly detects macOS `Ctrl + Right-Click` and treats it as primary fire (`_mouse_down`), while unmodified `Right-Click` (or crouching with `C` + Right-Click) still toggles the AWP scope.

### Q: Why did my AWP unscope right after shooting?
**A**: That is authentic bolt-action behavior. After firing, the AWP automatically unscopes to cycle the bolt and **automatically re-scopes** once the bolt animation finishes.

### Q: Why didn't my grenade throw when I switched weapons?
**A**: Switching weapon slots (`1`–`5`) or pressing Right-Click intentionally **cancels** an active grenade charge without consuming the grenade. Release `G`/`F` (or the touch grenade button) while holding to throw.

### Q: Why do I see `EDIT JOYCON` on my phone, but not on my PC?
**A**: The Pre-Match Joycon Layout Editor is strictly **Mobile / Touch-Only** and only opens from the Title Screen or Settings *before* a match starts. To test it on Desktop, switch **Settings → Touch Joycon** to **ON**.

### Q: How do I skip waiting after I die when allied bots are still alive?
**A**: Press **`Space`** (Desktop) or tap **`SKIP ROUND`** (Mobile/Touch) during Spectator mode to immediately resolve the round and move to the next round.

---

## 2. Web & Mobile Browser Troubleshooting

| Symptom | Cause | Resolution |
| --- | --- | --- |
| Browser scrolls, zooms, or opens context menu while aiming/firing on Mobile Web | Custom HTML head missing or stale Web export | Re-export using the `Web` preset in `export_presets.cfg`, which injects `touch-action: none`, `overscroll-behavior: none`, and canvas `contextmenu` prevention. |
| No audio plays immediately when opening Web build | Browser autoplay policy requires user gesture | Click or tap anywhere on the Title Screen / Deploy Match button to unlock Web Audio. |
| Mouse does not lock on Desktop Web | Browser requires direct click inside `<canvas>` | Click inside the 3D arena viewport (note the HUD prompt); arrow keys (`↑ ↓ ← →`) also work as fallback look controls. |
| Web build complains about `SharedArrayBuffer` / COOP / COEP | `variant/thread_support` accidentally enabled | Keep `variant/thread_support=false` in `export_presets.cfg` (`preset.2`). |

---

## 3. Mobile Build & AdMob Troubleshooting

| Symptom | Cause | Resolution |
| --- | --- | --- |
| App crashes immediately on launch on Android or iOS | Missing or invalid AdMob **App ID** in `project.godot` (e.g., pasted an Ad Unit ID with `/` instead of an App ID with `~`) | Verify `project.godot` → `[admob]` has valid App IDs containing `~` for both Android and iOS. |
| Rewarded ad button shows *"Ads are not available on this platform"* | Running on Web/Desktop release build without mobile plugin | Expected behavior off-mobile. On mobile debug/release builds, verify `addons/admob` is enabled and internet is connected. |
| Rewarded ad button shows *"Loading ad, please try again..."* | First ad request still in flight or no network fill | Wait a few seconds (`AdManagerNode` retries failed Rewarded loads every `30s`, Interstitial every `60s`) and check `adb logcat -s godot poing-godot-admob`. |
| Real ads appear during local testing | Exported Release build with `FORCE_TEST_IDS = false` | Always use **Export With Debug** during QA, or temporarily set `FORCE_TEST_IDS = true` for internal TestFlight / Closed Testing builds. Register your phone as a Test Device in AdMob Console. |
| App Store rejects `ios_appstore_1024.png` for alpha channel | Icon saved as `RGBA8` instead of `RGB8` | Re-run `tools/bake_store_icons.gd` (which enforces `Image.FORMAT_RGB8`) and verify with `tests/run_tests.gd`. |
| iOS build fails due to minimum deployment target or Xcode SDK | `min_ios_version < 15.0` or outdated Xcode | Keep `min_ios_version="15.0"` (required by AdMob SPM) and build with Xcode 26+ / iOS 26 SDK. |

---

## 4. Developer & Headless Test Troubleshooting

### `get_system_ca_certificates` error printed in macOS headless test output
When running Godot headlessly with `HOME=/tmp/godot_home`, macOS may log a harmless `get_system_ca_certificates` error before the suite starts. Check the final summary line (`=== RESULTS: 344 passed, 0 failed ===`) and process exit code (`0`).

### Test failure: *"All GameUI PanelContainers/Buttons have 0px sharp corners"*
A newly added UI control used a raw `StyleBoxFlat` with non-zero `corner_radius_*`. Route all panel/button styling through `GameUI._style_box()` / `_style_button()` / `_style_progress_bar()` / `_style_slider()`.

### Test failure: *"0 raw BoxMesh"*
A new 3D weapon viewmodel, ground pickup, or character rig node instantiated a `BoxMesh` directly. Replace it with `ProceduralModels._add_rbox()`, `_add_cyl()`, `_add_capsule()`, `_add_spline_tube()`, or `_add_organic_loft()`.

### Test failure: *"Map `<id>` provides 10 CT and 10 T spawn points"*
Every map in `MapData` must provide exactly `10` CT and `10` T spawn positions via `_build_standard_team_spawns()` to support `10v10` squads.
