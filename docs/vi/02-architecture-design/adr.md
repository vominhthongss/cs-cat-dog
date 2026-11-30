# Nhật ký Quyết định Kiến trúc (ADR) — CS-PROTOCOL

> **Định dạng**: ADR gọn nhẹ (Bối cảnh · Quyết định · Hệ quả)  
> **Ngôn ngữ**: [English](../../en/02-architecture-design/adr.md) | Tiếng Việt

---

## ADR-001: Sinh thủ tục 3D, Texture, Icon & SFX cốt lõi (Gần như Zero-Asset)

- **Trạng thái**: Đã phê duyệt (Accepted)
- **Bối cảnh**: Phát hành cùng lúc một game FPS 3D lên WebGL (yêu cầu tải nhanh trên static host) và Store di động đặt ra giới hạn rất chặt về dung lượng gói cài đặt cũng như rủi ro bản quyền gói asset ngoài.
- **Quyết định**: Sinh thủ tục toàn bộ 6 đấu trường, texture bề mặt (`ProceduralTextures`), lưới vũ khí & nhân vật bo tròn (`ProceduralModels`, cấm dùng `BoxMesh` thô), thumbnail vũ khí SVG (`WeaponIcons`) và 22 hiệu ứng âm thanh WAV cốt lõi (`TacticalAudio`). Chỉ đóng gói những tài nguyên nhẹ tối thiểu: 2 font UI, bộ icon đã bake và 12 clip giọng đọc thông báo theo phe (`assets/audio/voices/`).
- **Hệ quả**:
  - **Ưu điểm**: Gói `.pck` Web và bộ cài Mobile cực nhẹ; không lo bản quyền tài sản 3D/SFX ngoài; dễ tùy biến chủ đề bản đồ và phe bằng code.
  - **Nhược điểm**: Mã dựng hình hữu cơ (spline tube, organic loft, bàn tay 5 ngón) phức tạp hơn và tốn thêm vài chục mili-giây lúc khởi động để tổng hợp mesh/WAV.

---

## ADR-002: Thống nhất Renderer `GL Compatibility` trên mọi nền tảng

- **Trạng thái**: Đã phê duyệt (Accepted)
- **Bối cảnh**: Godot 4 hỗ trợ `Forward+`, `Mobile` và `GL Compatibility`. CS-PROTOCOL cần chạy đồng nhất trên trình duyệt WebGL2, máy Android đời cũ (`min_sdk=24`), iOS (`15.0+`) và Desktop từ cùng một codebase.
- **Quyết định**: Chuẩn hóa `gl_compatibility` trong `project.godot` cho cả Desktop lẫn Mobile, bật `msaa_3d=1` và nén VRAM ETC2/ASTC.
- **Hệ quả**:
  - **Ưu điểm**: Màu sắc và ánh sáng đồng nhất giữa Desktop, Web, Android và iOS; tương thích WebGL2 ổn định không phải bảo trì nhiều nhánh shader.
  - **Nhược điểm**: Không sử dụng các hiệu ứng hậu kỳ chỉ có ở `Forward+` (SSR/SDFGI/Volumetric Fog); chất lượng thị giác tập trung vào hình khối rõ nét và cân bằng phơi sáng.

---

## ADR-003: Lớp Nghiệp vụ `RefCounted` thuần & Toán AABB Zero-Allocation

- **Trạng thái**: Đã phê duyệt (Accepted)
- **Bối cảnh**: Tính toán đạn đạo, tầm nhìn Bot, tìm điểm nấp và va chạm di chuyển chạy hàng nghìn lần mỗi giây. Gắn trực tiếp vào `Node3D` gây khó kiểm thử đơn vị và tạo áp lực cấp phát bộ nhớ.
- **Quyết định**: Tách toàn bộ luật chơi thành hàm tĩnh trong các lớp `RefCounted` (`GameTypes`, `GameRules`, `MapData`, `Localization`) và triển khai `GameRules.intersect_segment_aabb()` bằng phép toán slab trải phẳng 3 trục (không tạo mảng tạm).
- **Hệ quả**:
  - **Ưu điểm**: Triệt tiêu ~50k–150k lần cấp phát heap/giây; toàn bộ luật chơi kiểm chứng được bằng headless `SceneTree` trong chưa đầy 3 giây.
  - **Nhược điểm**: Vật cản giới hạn ở dạng hộp AABB thay vì lưới tam giác lõm tự do.

---

## ADR-004: Loại bỏ hoàn toàn Banner; Tập trung Rewarded tự nguyện & Interstitial tại Game Over

- **Trạng thái**: Đã phê duyệt (Accepted)
- **Bối cảnh**: CS-PROTOCOL chơi cố định ở màn hình ngang (Landscape). Quảng cáo Banner chiếm diện tích dọc quý giá, dễ bị người chơi chạm nhầm khi thao tác HUD/cảm ứng (nguy cơ bị phạt Invalid Traffic) và ngốn RAM WebView trên điện thoại giá rẻ.
- **Quyết định**: Xóa bỏ hoàn toàn Banner khỏi `AdManagerNode` (được bảo vệ bằng assertion trong test tự động). Chỉ sử dụng:
  1. **Rewarded Video**: `+$1,500` trong Kho Vũ Khí và `+$1,500` cho trận sau ở Game Over.
  2. **Interstitial**: Chỉ kích hoạt khi rời màn hình Game Over (**Chơi lại** / **Menu chính**), giới hạn `120s` ân hạn đầu phiên, giãn cách `180s` và tối đa `6` lần/phiên.
- **Hệ quả**:
  - **Ưu điểm**: Bảo vệ tỉ lệ giữ chân người chơi (retention), loại trừ rủi ro click nhầm và tối ưu khoảng trống màn hình cho thiết bị có Dynamic Island / Home Indicator.
  - **Nhược điểm**: Lượt hiển thị thô thấp hơn mô hình chèn Banner dày đặc, nhưng được bù đắp bằng eCPM cao của Rewarded.

---

## ADR-005: Nạp động Class AdMob qua Danh sách Global Class

- **Trạng thái**: Đã phê duyệt (Accepted)
- **Bối cảnh**: Bản xuất Web loại bỏ toàn bộ `addons/` để giữ gói nhẹ và không kéo mã native mobile vào HTML5. Tham chiếu tĩnh trực tiếp tới `MobileAds` hoặc `RewardedAdLoader` sẽ làm lỗi biên dịch bản Web.
- **Quyết định**: Trong `scripts/autoload/ad_manager.gd`, chỉ tra cứu và nạp động class của plugin qua `ProjectSettings.get_global_class_list()` + `load()` khi chạy trên Android/iOS. Trên Desktop/Web/Headless tự chuyển về chế độ không tác động hoặc giả lập Rewarded ở bản Debug.
- **Hệ quả**:
  - **Ưu điểm**: Bản Web (`exclude_filter="..., addons/*"`) và bộ test headless chạy sạch hoàn toàn không cần file stub hay nhánh build riêng.
  - **Nhược điểm**: Không có kiểm tra kiểu tĩnh lúc biên dịch với phương thức của plugin; được kiểm soát bằng kiểm tra `_script_has()` / `has_method()` và test tự động.

---

## ADR-006: Tách vùng Cảm ứng Trái/Phải & Theo dõi Delta theo từng Ngón tay

- **Trạng thái**: Đã phê duyệt (Accepted)
- **Bối cảnh**: Trình duyệt di động thường phát sinh sự kiện chuột giả lập song song với sự kiện cảm ứng và đôi khi báo giá trị `InputEventScreenDrag.relative` nhảy vọt khi nhiều ngón tay chạm/nhấc cùng lúc.
- **Quyết định**: Tách cứng vùng di chuyển bên trái (`x < 48%`) và vùng ngắm/nút hành động bên phải (`x >= 48%`), tự tính hiệu tọa độ cho từng `finger_id` qua `_finger_last_pos`, giới hạn bước xoay tối đa (`MAX_LOOK_STEP_PX = 180.0`), và chặn mọi sự kiện chuột trong `FpsGameController` khi chế độ cảm ứng đang bật.
- **Hệ quả**:
  - **Ưu điểm**: Di chuyển + xoay tâm + giữ bắn đồng thời ổn định trên Android, iOS lẫn Mobile Safari/Chrome.
  - **Nhược điểm**: Không thể bắt đầu vuốt xoay camera từ nửa bên trái màn hình; được bù đắp bằng Trình tùy chỉnh bố cục Joycon trước trận.

---

## ADR-007: Tắt Web Threads (`thread_support=false`) để chạy trực tiếp trên Static Host

- **Trạng thái**: Đã phê duyệt (Accepted)
- **Bối cảnh**: Bản Web đa luồng của Godot 4 yêu cầu `SharedArrayBuffer`, bị trình duyệt chặn nếu máy chủ không trả về header `COOP` và `COEP` (không cấu hình mặc định được trên GitHub Pages).
- **Quyết định**: Xuất bản Web với `variant/thread_support=false` và `variant/extensions_support=false`.
- **Hệ quả**:
  - **Ưu điểm**: Triển khai không cần cấu hình lên GitHub Pages, Netlify, itch.io hoặc bất kỳ static CDN nào.
  - **Nhược điểm**: WebAssembly chạy đơn luồng; do đó các tối ưu zero-thrash (ADR-003 và Mục 5 của SDD) đóng vai trò sống còn để giữ tốc độ khung hình ổn định.

---

## ADR-008: Giao diện Góc vuông (`0px`) & Căn lề Safe Area Động

- **Trạng thái**: Đã phê duyệt (Accepted)
- **Bối cảnh**: Các dòng iPhone hiện đại có Dynamic Island và thanh Home Indicator khi xoay ngang, đồng thời các khung bo tròn kiểu Material làm giảm chất quân sự chiến thuật của HUD.
- **Quyết định**: Ép `corner_radius = 0px` trên toàn bộ `StyleBoxFlat` của panel, nút bấm, thanh tiến trình và thanh trượt (được kiểm tra tự động trong `tests/run_tests.gd`), kết hợp đọc `DisplayServer.get_display_safe_area()` định kỳ mỗi `0.40s` trên mobile để bắt cả thao tác xoay lật ngang 180°.
- **Hệ quả**:
  - **Ưu điểm**: Nhận diện thẩm mỹ sắc nét, nhất quán và đáp ứng tiêu chuẩn giao diện Apple App Store trên thiết bị màn hình tai thỏ / Dynamic Island.
  - **Nhược điểm**: Mọi thành phần UI thêm mới bắt buộc đi qua `_style_box()` và container Safe Area để giữ xanh bộ kiểm thử.
