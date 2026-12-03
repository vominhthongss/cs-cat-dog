# Test Cases: S05 — HUD, Menus & Touch Controls

- **Story:** S05 — HUD, Menus & Touch Controls (`GameUI.gd`, `TouchControls.gd`, `CrosshairControl.gd`, `RadarControl.gd`, `KillBadgeControl.gd`, `WeaponIcons.gd`, `UiFonts.gd`, `UiPalette.gd`)
- **Story Type:** UI
- **Evidence/Output Location:** `production/qa/evidence/s05-ui-touch/` (BẮT BUỘC lưu retained screenshots mọi màn hình chính)
- **Gate Level:** BLOCKING (Yêu cầu screenshot đầy đủ các màn hình UI & Touch)

---

## TC-S05-01: Màn hình Main Menu — Bố cục, Chọn Map / Chế độ / Độ khó & Điều hướng

- **Preconditions:**
  - Khởi chạy game sạch (`scenes/Main.tscn`), game vào màn hình Main Menu (`GamePhase.TITLE`).
- **Steps:**
  1. Kiểm tra toàn bộ thành phần trên Main Menu: tiêu đề game, chọn bản đồ (7 bản đồ), chọn chế độ chơi (`BOMB`, `TEAM_BATTLE`, `BOSS`), chọn độ khó (`RECRUIT`, `TACTICAL`, `ELITE`), nút Settings/Ngôn ngữ, nút Bắt đầu chơi.
  2. Chụp screenshot Main Menu lưu tại `production/qa/evidence/s05-ui-touch/s05-main-menu.png`.
  3. Thay đổi từng tùy chọn (map, mode, difficulty) và bấm Bắt đầu trận đấu.
  4. Kiểm tra không có nút nào bị che khuất, chồng chữ hoặc bấm không phản hồi.
- **Expected Result:**
  - Mọi phần tử trên Main Menu căn chỉnh gọn gàng trong vùng an toàn (safe area), chữ dễ đọc, tương phản tốt, không tràn khung.
  - Chọn cấu hình nào thì trận đấu khởi tạo đúng cấu hình đó.
- **Pass Criteria:**
  - `0` lỗi chồng lấn/tràn khung trên Main Menu AND mọi nút đều phản hồi đúng chức năng AND đã lưu screenshot chứng cứ.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S05-02: HUD trong trận — Máu/Giáp, Đạn, Tỉ số, Radar, Crosshair & Kill Badge

- **Preconditions:**
  - Đang trong trận đấu (`GamePhase.PLAYING`), có bot đồng đội và địch đang hoạt động.
- **Steps:**
  1. Kiểm tra tất cả thành phần HUD: thanh/số HP & Armor, số tiền (`$`), tên/biểu tượng vũ khí & số đạn (`băng / dự trữ`), đồng hồ & tỉ số 2 phe.
  2. Quan sát **Radar** (`RadarControl.gd`): xoay nhân vật `360°` và di chuyển, đối chiếu hướng mũi tên người chơi, vị trí đồng đội và chấm đỏ địch khi phát hiện/bắn súng.
  3. Quan sát **Crosshair** (`CrosshairControl.gd`): đứng yên, ngồi, chạy và bắn liên thanh; kiểm tra tâm ngắm giãn nở động đúng trạng thái và luôn nằm chính giữa màn hình.
  4. Hạ gục liên tiếp 1–2 bot địch (bao gồm 1 phát headshot) và quan sát **Kill Badge** (`KillBadgeControl.gd`) cùng killfeed.
  5. Chụp screenshot HUD đang giao tranh (có Radar, Crosshair, Kill Badge) lưu tại `production/qa/evidence/s05-ui-touch/s05-hud-inmatch.png`.
- **Expected Result:**
  - Tất cả chỉ số HUD cập nhật tức thời theo sự kiện thực tế (mất máu, bắn tốn đạn, nạp đạn, cộng tiền/điểm).
  - Radar phản ánh đúng hướng nhìn và vị trí tương đối; Crosshair giãn nở mượt theo vận tốc/bắn; Kill Badge hiện rõ biểu tượng hạ gục/headshot rồi mờ dần gọn gàng.
- **Pass Criteria:**
  - `100%` thành phần HUD (HP, đạn, tiền, tỉ số, Radar, Crosshair, Kill Badge) hiển thị đúng dữ liệu thời gian thực, không chồng lấn nhau AND đã lưu screenshot chứng cứ.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S05-03: Kho Vũ Khí (Buy Menu) — Hiển thị Icon, Giá, Trạng thái Đủ/Thiếu tiền & Đóng mở nhanh

- **Preconditions:**
  - Đang trong trận đấu ở thời điểm được phép mua vũ khí.
- **Steps:**
  1. Mở Buy Menu (phím `B` hoặc nút Buy trên HUD/Touch).
  2. Kiểm tra danh sách đầy đủ vũ khí có thể mua (`ak47`, `m4a1s`, `awp`, `p90`, `nova`, `deagle`, `he_grenade`, `flashbang`, `smoke_grenade`), biểu tượng vũ khí (`WeaponIcons.gd`), tên và giá tiền.
  3. Chụp screenshot Buy Menu lưu tại `production/qa/evidence/s05-ui-touch/s05-buy-menu.png`.
  4. So sánh trực quan giữa món đủ tiền mua và món không đủ tiền mua (màu sắc/trạng thái disabled).
  5. Mua 1 vật phẩm, sau đó đóng Buy Menu (nút đóng hoặc bấm `B`/`Esc`) và xác nhận điều khiển nhân vật/chuột quay lại bình thường ngay lập tức.
- **Expected Result:**
  - Buy Menu hiển thị rõ ràng, icon sắc nét, phân biệt trực quan món đủ tiền vs thiếu tiền; nút tiếp tế thưởng (nếu có) không đè lên danh sách súng.
  - Sau khi đóng Buy Menu, con trỏ/camera khóa lại đúng trạng thái chơi, không bị kẹt trạng thái UI cản bắn.
- **Pass Criteria:**
  - Tất cả vật phẩm hiển thị đúng icon/giá không vỡ bố cục, đóng mở Buy Menu trả lại điều khiển gameplay tức thì AND đã lưu screenshot chứng cứ.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S05-04: Màn hình Pause / Settings và Màn hình Kết thúc trận (End Match / Game Over)

- **Preconditions:**
  - Đang trong trận đấu (`GamePhase.PLAYING`).
- **Steps:**
  1. Mở menu **Pause / Settings** (phím `Esc` hoặc nút Pause trên HUD). Kiểm tra game có thực sự tạm dừng không (bot ngừng di chuyển/bắn, đồng hồ dừng).
  2. Chụp screenshot Pause/Settings lưu tại `production/qa/evidence/s05-ui-touch/s05-pause-settings.png`.
  3. Thay đổi một thiết lập (ví dụ độ nhạy chuột/xoay camera hoặc âm lượng), bấm Tiếp tục (Resume) và xác nhận thiết lập có hiệu lực ngay.
  4. Chơi tới khi kết thúc trận để mở màn hình **End Match / Game Over**.
  5. Chụp screenshot End Match lưu tại `production/qa/evidence/s05-ui-touch/s05-end-match.png`.
  6. Kiểm tra bảng thống kê, trạng thái thắng/thua và các nút hành động (Chơi lại, Về Menu, nhận thưởng quảng cáo nếu có).
- **Expected Result:**
  - Pause dừng toàn bộ diễn biến trận đấu; Resume trả lại trận đấu liền mạch, áp dụng ngay thay đổi trong Settings.
  - Màn hình End Match hiển thị đầy đủ kết quả, bố cục cân đối, nút bấm dễ thao tác.
- **Pass Criteria:**
  - Pause/Resume không gây trôi thời gian hay lỗi input, cài đặt lưu có hiệu lực ngay, màn hình End Match đầy đủ thông tin không tràn chữ AND đã lưu cả 2 screenshot chứng cứ.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S05-05: Touch Controls & Virtual Joycon trên màn hình cảm ứng (Landscape Mobile)

- **Preconditions:**
  - Chạy trên thiết bị cảm ứng (Android/iOS) hoặc bật chế độ giả lập Touch Controls trên màn hình tỷ lệ ngang (Landscape, ví dụ `16:9` và `19.5:9` có notch/tai thỏ).
- **Steps:**
  1. Vào trận đấu, quan sát vị trí toàn bộ nút cảm ứng: Joycon di chuyển (trái), vùng vuốt ngắm (phải), nút Bắn (Fire), Ngắm (Scope), Nạp đạn (Reload), Ngồi (Crouch), Nhảy (Jump), Đổi súng, Ném lựu đạn, Buy, Pause.
  2. Chụp screenshot bố cục Touch Controls trong trận lưu tại `production/qa/evidence/s05-ui-touch/s05-touch-controls.png`.
  3. Thực hiện thao tác đa điểm (multi-touch): vừa giữ Joycon di chuyển bằng ngón cái trái, vừa vuốt xoay góc nhìn và bấm nút Bắn bằng tay phải.
  4. Kiểm tra các nút gần mép màn hình (notch/home bar) có bị cắt mất hoặc khó bấm không.
  5. Thử thả tay đột ngột khỏi Joycon và nút Bắn để kiểm tra xem nhân vật có bị kẹt chạy tự động hay kẹt bắn liên tục (stuck input) không.
- **Expected Result:**
  - Không có nút cảm ứng nào chồng lên nhau hoặc che mất Radar/HP/Crosshair trung tâm; kích thước vùng chạm đủ thoải mái cho ngón tay.
  - Multi-touch hoạt động mượt mà (di chuyển + xoay tâm + bắn đồng thời); thả tay là dừng di chuyển/ngừng bắn ngay lập tức.
- **Pass Criteria:**
  - `0` lỗi chồng lấn nút cảm ứng với HUD, thao tác multi-touch (di chuyển + ngắm + bắn cùng lúc) phản hồi chính xác, `0` lỗi kẹt nút khi thả tay AND đã lưu screenshot chứng cứ.
- **Actual Result:**
- **Pass/Fail:**
