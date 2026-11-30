# Câu hỏi Thường gặp & Xử lý Sự cố (FAQ / Troubleshooting) — CS-PROTOCOL

> **Đối tượng**: Người chơi, QA và Lập trình viên  
> **Ngôn ngữ**: [English](../../en/05-operations-history/troubleshooting-faq.md) | Tiếng Việt

---

## 1. FAQ về Lối chơi & Điều khiển

### Hỏi: Tại sao đầu mỗi hiệp tôi không di chuyển hay bắn được trong 3 giây?
**Trả lời**: Đây là **Đếm ngược Xuất phát 3 giây** (`3 → 2 → 1 → LET'S GO!`) theo đúng phong cách FPS chiến thuật. Trong 3 giây này, di chuyển, bắn súng, gồng lựu đạn và Bot tạm khóa, nhưng bạn vẫn xoay được camera và mở Kho Vũ Khí để mua trang bị.

### Hỏi: Trên macOS, vừa giữ `Ctrl` để ngồi vừa bấm chuột bắn có bị lỗi không?
**Trả lời**: Không. macOS mặc định ánh xạ `Ctrl + Chuột trái` thành `MOUSE_BUTTON_RIGHT`. `FpsGameController` đã xử lý riêng tình huống này để nhận diện `Ctrl + Right-Click` trên macOS là bắn súng (`_mouse_down`), trong khi bấm chuột phải thông thường (hoặc ngồi bằng `C` rồi bấm chuột phải) vẫn bật ống ngắm AWP chuẩn xác.

### Hỏi: Tại sao bắn xong 1 viên AWP lại tự thoát ống ngắm?
**Trả lời**: Đây là cơ chế kéo chốt (bolt-action) chân thực của AWP. Ngay khi bắn, súng tự thoát ống ngắm để kéo chốt lên đạn và **tự động mở lại ống ngắm** sau khi chu trình kéo chốt hoàn tất.

### Hỏi: Tôi đang giữ nút ném lựu đạn nhưng đổi súng thì mất quả lựu đạn không?
**Trả lời**: Không. Đổi sang ô vũ khí khác (`1`–`5`) hoặc bấm Chuột phải sẽ **hủy gồng an toàn** mà không tiêu hao lựu đạn. Chỉ khi thả phím `G`/`F` (hoặc thả nút lựu đạn cảm ứng) lựu đạn mới được ném ra.

### Hỏi: Vì sao trên điện thoại có nút `SỬA JOYCON` còn trên PC không thấy?
**Trả lời**: Trình chỉnh sửa bố cục Joycon chỉ hiển thị ở chế độ **Mobile / Cảm ứng** và chỉ mở được trước trận (từ Màn hình chính hoặc Cài đặt). Nếu muốn thử trên máy tính, hãy vào **Cài đặt → Tay cầm cảm ứng → BẬT**.

### Hỏi: Bị hạ sớm khi đồng đội Bot vẫn còn sống thì làm sao qua hiệp nhanh?
**Trả lời**: Bấm phím **`Space`** (Máy tính) hoặc chạm nút **`QUA HIỆP`** (Điện thoại) khi đang ở chế độ Quan sát để chuyển ngay sang hiệp kế tiếp.

---

## 2. Xử lý Sự cố trên Web & Trình duyệt Di động

| Triệu chứng | Nguyên nhân | Cách khắc phục |
| --- | --- | --- |
| Trình duyệt bị cuộn trang, phóng to hoặc bật menu chuột phải khi chơi trên Mobile Web | Thiếu HTML head tùy chỉnh hoặc dùng bản export cũ | Export lại bằng preset `Web` trong `export_presets.cfg` (đã chèn `touch-action: none`, `overscroll-behavior: none` và chặn `contextmenu`). |
| Mở game Web lên chưa thấy có tiếng ngay | Chính sách trình duyệt chặn Autoplay Audio trước tương tác người dùng | Nhấn/chạm bất kỳ nút nào trên Màn hình chính để mở khóa Web Audio. |
| Không khóa được con trỏ chuột trên Desktop Web | Trình duyệt yêu cầu click trực tiếp vào thẻ `<canvas>` | Bấm trực tiếp vào vùng đấu trường 3D; ngoài ra vẫn có thể xoay góc nhìn bằng phím mũi tên (`↑ ↓ ← →`). |
| Lỗi `SharedArrayBuffer` / thiếu `COOP`/`COEP` trên GitHub Pages | Vô tình bật `variant/thread_support` | Giữ `variant/thread_support=false` trong `export_presets.cfg` (`preset.2`). |

---

## 3. Xử lý Sự cố Build Mobile & AdMob

| Triệu chứng | Nguyên nhân | Cách khắc phục |
| --- | --- | --- |
| App crash ngay lập tức khi mở trên Android hoặc iOS | Thiếu hoặc sai **App ID** AdMob trong `project.godot` (ví dụ dán nhầm Ad Unit ID có dấu `/` thay vì App ID có dấu `~`) | Kiểm tra mục `[admob]` trong `project.godot` đảm bảo đúng App ID có dấu `~` cho cả Android và iOS. |
| Bấm nút Rewarded báo *"Quảng cáo chưa sẵn sàng trên nền tảng này"* | Đang chạy bản Release trên Web hoặc Desktop (không có plugin mobile) | Hành vi đúng thiết kế. Trên mobile, kiểm tra plugin `addons/admob` đã bật và thiết bị có mạng. |
| Bấm nút Rewarded báo *"Đang tải quảng cáo, vui lòng thử lại..."* | Yêu cầu quảng cáo đầu tiên đang tải hoặc mạng yếu | Đợi vài giây (`AdManagerNode` tự tải lại Rewarded sau `30s`, Interstitial sau `60s`) và kiểm tra `adb logcat -s godot poing-godot-admob`. |
| Hiện quảng cáo thật khi đang test trên máy cá nhân | Export bản Release với `FORCE_TEST_IDS = false` | Luôn dùng **Export With Debug** khi QA, hoặc đặt tạm `FORCE_TEST_IDS = true` cho bản TestFlight / Closed Testing; đồng thời thêm thiết bị vào Test Devices trên AdMob Console. |
| App Store từ chối `ios_appstore_1024.png` vì có kênh alpha | Ảnh lưu dạng `RGBA8` thay vì `RGB8` | Chạy lại `tools/bake_store_icons.gd` (tự động ép `Image.FORMAT_RGB8`) và xác nhận qua `tests/run_tests.gd`. |
| Lỗi build iOS do phiên bản tối thiểu hoặc Xcode SDK | `min_ios_version < 15.0` hoặc dùng Xcode cũ | Giữ `min_ios_version="15.0"` (khớp AdMob SPM) và build bằng Xcode 26+ / iOS 26 SDK. |

---

## 4. Xử lý Sự cố Phát triển & Headless Test

### Thông báo `get_system_ca_certificates` khi chạy test headless trên macOS
Khi chạy Godot headless với `HOME=/tmp/godot_home`, macOS có thể in cảnh báo `get_system_ca_certificates` vô hại trước khi test bắt đầu. Chỉ cần kiểm tra dòng tổng kết cuối (`=== RESULTS: 344 passed, 0 failed ===`) và mã thoát (`0`).

### Lỗi test: *"All GameUI PanelContainers/Buttons have 0px sharp corners"*
Một thành phần UI mới thêm vào đang dùng `StyleBoxFlat` có bo góc khác `0`. Hãy luôn tạo style qua `GameUI._style_box()` / `_style_button()` / `_style_progress_bar()` / `_style_slider()`.

### Lỗi test: *"0 raw BoxMesh"*
Mô hình vũ khí, súng rơi hoặc nhân vật mới thêm đang khởi tạo trực tiếp `BoxMesh`. Hãy thay bằng helper của `ProceduralModels` (`_add_rbox`, `_add_cyl`, `_add_capsule`, `_add_spline_tube`, `_add_organic_loft`).

### Lỗi test: *"Map `<id>` provides 10 CT and 10 T spawn points"*
Mọi bản đồ trong `MapData` bắt buộc cung cấp đủ `10` điểm spawn CT và `10` điểm spawn T thông qua `_build_standard_team_spawns()` để tương thích trận đấu `10v10`.
