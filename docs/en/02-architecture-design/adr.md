# Architecture Decision Records (ADR) — CS-PROTOCOL

> **Format**: Lightweight ADR (Context · Decision · Consequences)  
> **Language**: English | [Tiếng Việt](../../vi/02-architecture-design/adr.md)

---

## ADR-001: Procedural 3D Geometry, Textures, Icons & Core SFX (Near Zero-Asset)

- **Status**: Accepted
- **Context**: Distributing a 3D FPS simultaneously on WebGL (fast cold load on static hosting) and mobile stores imposes strict bundle-size budgets and licensing overhead for external 3D/audio packs.
- **Decision**: Procedurally generate all 6 arena layouts, matte textures (`ProceduralTextures`), smooth/rounded weapon & character meshes (`ProceduralModels`, forbidding raw `BoxMesh`), SVG weapon thumbnails (`WeaponIcons`), and 22 core WAV SFX (`TacticalAudio`). Bundle only essential lightweight binary assets: 2 UI fonts, baked store/app icons, and 12 short faction voice announcer WAV clips (`assets/audio/voices/`).
- **Consequences**:
  - **Pros**: Extremely small Web `.pck` and mobile binaries; zero third-party asset licensing risk; easy theme/faction customization via code.
  - **Cons**: Higher initial engineering complexity for organic sculpting (spline tubes, organic lofts, 5-finger hands) and slightly longer startup (~tens of milliseconds) while synthesizing meshes/WAV buffers.

---

## ADR-002: GL Compatibility Renderer Across All Platforms

- **Status**: Accepted
- **Context**: Godot 4 offers `Forward+`, `Mobile`, and `GL Compatibility`. CS-PROTOCOL targets WebGL2 browsers, older Android devices (`min_sdk=24`), iOS (`15.0+`), and desktop machines from one unified codebase.
- **Decision**: Standardize on `gl_compatibility` (`project.godot` for both desktop and mobile) with `msaa_3d=1` and ETC2/ASTC VRAM compression.
- **Consequences**:
  - **Pros**: Single lighting/material look across Desktop, Web, Android, and iOS; reliable WebGL2 support without shader fallbacks.
  - **Cons**: No Forward+-only post-processing (SSR/SDFGI/Volumetric Fog); visual fidelity relies on clean silhouettes, balanced tonemap exposure, and procedural lighting.

---

## ADR-003: Pure `RefCounted` Domain Layer + Unrolled Zero-Allocation AABB Math

- **Status**: Accepted
- **Context**: Ballistics, bot LOS, cover queries, and horizontal movement execute thousands of times per second. Coupling rules to `Node3D` complicates unit testing and increases heap churn.
- **Decision**: Isolate all rules into static functions on `RefCounted` classes (`GameTypes`, `GameRules`, `MapData`, `Localization`) and implement `GameRules.intersect_segment_aabb()` with unrolled float slab math (zero `Array` allocations).
- **Consequences**:
  - **Pros**: Eliminates ~50k–150k heap allocations/sec; entire rule set is verifiable in headless `SceneTree` tests in under 3 seconds.
  - **Cons**: Collision shapes are constrained to AABB approximations rather than arbitrary concave triangle meshes.

---

## ADR-004: Removal of Banner Ads; Focus on Opt-in Rewarded + Paced Game Over Interstitial

- **Status**: Accepted
- **Context**: CS-PROTOCOL is a landscape-only tactical FPS. Banner ads consume scarce vertical HUD real estate, cause accidental clicks near touch/slot controls (Invalid Traffic policy risk), and consume WebView RAM on budget Android phones.
- **Decision**: Permanently remove Banner ads from `AdManagerNode` (verified by automated test assertions). Monetize exclusively through:
  1. **Rewarded Video**: `+$1,500` in Buy Menu and `+$1,500` Next Match on Game Over.
  2. **Interstitial**: Only when leaving Game Over (`Play Again` / `Main Menu`), gated by `120s` session grace, `180s` cooldown, and `6/session` cap.
- **Consequences**:
  - **Pros**: Protects player retention, eliminates accidental-click policy strikes, and frees vertical screen space on phones with Dynamic Island / Home Indicator.
  - **Cons**: Lower raw ad impression volume compared to aggressive banner/mid-round interstitial apps, compensated by higher Rewarded eCPM.

---

## ADR-005: Dynamic Global-Class Discovery for AdMob Plugin

- **Status**: Accepted
- **Context**: Web builds strip `addons/` to stay lightweight and avoid mobile-only GDExtension/GDScript plugin dependencies. Direct typed references to `MobileAds` or `RewardedAdLoader` would break Web compilation.
- **Decision**: In `scripts/autoload/ad_manager.gd`, discover plugin classes dynamically via `ProjectSettings.get_global_class_list()` + `load()` only on Android/iOS. On Desktop/Web/Headless, fall back cleanly to no-op or debug reward simulation.
- **Consequences**:
  - **Pros**: Web exports (`exclude_filter="..., addons/*"`) and headless CI tests compile and run cleanly with zero `#ifdef` hacks or stub files.
  - **Cons**: Loss of static compile-time type checking on plugin method calls; mitigated by explicit `_script_has()` / `has_method()` guards and headless tests.

---

## ADR-006: Strict Multi-Touch Zone Isolation & Per-Finger Delta Tracking

- **Status**: Accepted
- **Context**: Mobile Web browsers emit synthetic mouse events alongside touch events and occasionally produce erroneous `InputEventScreenDrag.relative` spikes when multiple fingers touch or lift simultaneously.
- **Decision**: Separate the screen strictly into a left movement zone (`x < 48%`) and right look/action zone (`x >= 48%`), track every `finger_id` position manually in `_finger_last_pos`, clamp per-frame look steps (`MAX_LOOK_STEP_PX = 180.0`), and block mouse events inside `FpsGameController` whenever touch mode is active.
- **Consequences**:
  - **Pros**: Rock-solid simultaneous move + aim + fire across Android, iOS, and Mobile Safari/Chrome.
  - **Cons**: Players cannot drag-aim starting from the far-left half of the screen; mitigated by the customizable Pre-Match Joycon Layout Editor.

---

## ADR-007: Disable Web Threads (`thread_support=false`) for Static Hosting

- **Status**: Accepted
- **Context**: Godot 4 threaded Web exports require `SharedArrayBuffer`, which browsers block unless the server sets `COOP` and `COEP` headers (unsupported on standard GitHub Pages without service-worker workarounds).
- **Decision**: Export Web with `variant/thread_support=false` and `variant/extensions_support=false`.
- **Consequences**:
  - **Pros**: Zero-config deployment to GitHub Pages, Netlify, itch.io, or any static CDN.
  - **Cons**: Single-threaded WebAssembly execution; makes the zero-thrash optimization work (ADR-003 & Section 5 of SDD) essential to maintain smooth frame rates in browsers.

---

## ADR-008: Sharp-Corner (`0px`) Tactical UI & Dynamic Safe Area Margining

- **Status**: Accepted
- **Context**: Modern iPhones feature Dynamic Island cutouts and Home Indicator bars in landscape orientation, while rounded Material-style boxes diluted the military tactical HUD aesthetic.
- **Decision**: Enforce `0px` corner radius across all `StyleBoxFlat` panels, buttons, progress bars, and sliders (verified automatically in `tests/run_tests.gd`), and dynamically compute Safe Area insets from `DisplayServer.get_display_safe_area()` (polled every `0.40s` on mobile to catch 180° landscape flips).
- **Consequences**:
  - **Pros**: Consistent tactical visual identity and App Store UI compliance across notched/Dynamic Island devices.
  - **Cons**: Any new UI panel must go through `_style_box()` / Safe Area containers to keep the test suite green.
