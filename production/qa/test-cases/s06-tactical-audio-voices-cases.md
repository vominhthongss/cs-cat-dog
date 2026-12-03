# Test Cases: S06 — Tactical Audio & Voices

- **Story:** S06 — Tactical Audio & Voices (`TacticalAudio.gd`, `assets/audio/voices/`)
- **Story Type:** Visual/Feel
- **Evidence/Output Location:** `production/qa/evidence/s06-audio-voices/` (BẮT BUỘC lưu log xác nhận audio / ảnh cài đặt âm thanh / clip ngắn nếu có)
- **Gate Level:** BLOCKING (Yêu cầu evidence tại `production/qa/evidence/s06-audio-voices/` + QA Lead sign-off)

---

## TC-S06-01: Phân biệt tiếng súng từng loại vũ khí (Rifle, Silenced, Sniper, SMG, Shotgun, Pistol)

- **Preconditions:**
  - Thiết bị bật loa/tai nghe ở mức âm lượng bình thường; cài đặt âm thanh trong game đang bật (`> 50%`).
  - Vào trận đấu có đủ tiền mua và thử các vũ khí chính.
- **Steps:**
  1. Bắn thử từng loại vũ khí khác nhau: `ak47` (Water Rifle), `m4a1s` (Silent Water Rifle — có giảm thanh), `awp` (Sniper), `p90` (SMG), `nova` (Shotgun), và `usps`/`deagle` (Pistol).
  2. Lắng nghe âm sắc, độ vang, độ lớn và âm nạp đạn (reload) / hết đạn (empty click) của từng khẩu.
  3. Xả liên thanh 15–20 viên bằng `ak47` hoặc `p90` để kiểm tra xem âm thanh có bị vỡ tiếng (clipping), rè hay ngắt quãng do tràn kênh âm thanh không.
  4. Ghi nhận kết quả chi tiết vào file evidence `production/qa/evidence/s06-audio-voices/s06-audio-verification-log.md`.
- **Expected Result:**
  - Mỗi dòng vũ khí có đặc trưng âm thanh dễ phân biệt (`m4a1s` êm/giảm thanh rõ so với `ak47`; `awp` uy lực, vang lớn; `nova` giòn/nặng).
  - Bắn liên thanh tốc độ cao không bị rè, vỡ tiếng, méo âm hay mất đột ngột tiếng súng.
- **Pass Criteria:**
  - Phân biệt rõ âm thanh giữa súng giảm thanh, súng trường thường, súng bắn tỉa và súng lục AND `0` hiện tượng rè/vỡ tiếng/mất kênh khi xả băng liên thanh AND đã ghi nhận evidence.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S06-02: Âm thanh tác chiến, bước chân (Footsteps) & Định hướng không gian (3D Spatial Audio)

- **Preconditions:**
  - Đeo tai nghe stereo (khuyến nghị) để kiểm tra âm thanh trái/phải.
  - Vào trận đấu chế độ `BOMB` hoặc `TEAM_BATTLE`.
- **Steps:**
  1. Chạy thường và so sánh với đi chậm/ngồi (crouch): lắng nghe âm thanh bước chân của chính người chơi.
  2. Đứng gần khu vực có bot di chuyển hoặc giao tranh bên trái và bên phải màn hình, lắng nghe độ lớn và hướng phát âm (panning trái/phải, gần to xa nhỏ).
  3. Ném và kích nổ `he_grenade`, `flashbang`, `smoke_grenade`; lắng nghe tiếng nảy, tiếng nổ/chớp/xì khói.
  4. Kiểm tra âm thanh phản hồi trúng đích (hit/headshot), âm đặt bom/gỡ bom/tít-tít (nếu ở chế độ `BOMB`).
- **Expected Result:**
  - Tiếng bước chân khớp nhịp di chuyển, giảm rõ rệt hoặc im khi ngồi/đi chậm.
  - Tiếng súng và bước chân của bot phát đúng hướng trái/phải và suy giảm hợp lý theo khoảng cách.
  - Toàn bộ âm thanh tác chiến (lựu đạn, hit, headshot, bom) phát đúng thời điểm đồng bộ với hình ảnh, không bị trễ.
- **Pass Criteria:**
  - Âm thanh bước chân, lựu đạn, hit/headshot phát đầy đủ đồng bộ `< 100ms` với hình ảnh AND âm thanh 3D phân biệt được hướng trái/phải và gần/xa AND đã ghi nhận evidence.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S06-03: Giọng nói chiến thuật (Tactical Voices — `assets/audio/voices/`)

- **Preconditions:**
  - Âm thanh và giọng nói (Voices) đang bật trong cài đặt.
  - Vào trận đấu, thực hiện các sự kiện kích hoạt voice (bắt đầu vòng, hạ gục/headshot, đặt/gỡ bom, ném lựu đạn, thắng/thua vòng).
- **Steps:**
  1. Chơi liên tục tối thiểu 2–3 vòng đấu, kích hoạt các sự kiện chính: vào vòng mới, hạ gục địch, ném lựu đạn, thắng vòng, thua vòng.
  2. Lắng nghe chất lượng file giọng nói: âm lượng có cân bằng với tiếng súng/SFX không (không quá nhỏ bị chìm hoặc quá to gây chói tai).
  3. Kiểm tra khi nhiều sự kiện xảy ra sát nhau (ví dụ hạ gục liên tiếp 2 bot): giọng nói không bị chồng đè hỗn loạn nhiều câu nói cùng lúc.
  4. Lưu ghi nhận kiểm tra giọng nói vào `production/qa/evidence/s06-audio-voices/s06-audio-verification-log.md`.
- **Expected Result:**
  - Giọng nói phát rõ ràng, sạch tiếng, đúng ngữ cảnh sự kiện trong trận.
  - Âm lượng giọng nói hài hòa với SFX; khi có nhiều sự kiện sát nhau, hệ thống xử lý gọn (ưu tiên/xếp hàng hoặc cắt chuyển mượt), không gây ồn hỗn loạn.
- **Pass Criteria:**
  - Giọng nói phát đúng ngữ cảnh, nghe rõ trên nền tiếng súng, không bị cắt cụt lỗi file hoặc chồng chéo hỗn loạn AND đã lưu evidence.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S06-04: Điều chỉnh âm lượng & Bật/Tắt tiếng (Mute / Volume Sliders)

- **Preconditions:**
  - Đang ở Main Menu hoặc trong menu Pause -> Settings.
- **Steps:**
  1. Mở Settings, chụp screenshot thanh cài đặt âm lượng lưu tại `production/qa/evidence/s06-audio-voices/s06-audio-settings.png`.
  2. Kéo thanh âm lượng về `0%` (hoặc bấm Mute), quay lại trận đấu, bắn súng, di chuyển và ném lựu đạn.
  3. Mở lại Settings, tăng âm lượng lên `50%`, kiểm tra độ lớn âm thanh trong trận.
  4. Tăng âm lượng lên `100%`, kiểm tra độ lớn và chất lượng âm thanh.
  5. Khởi động lại game (hoặc quay ra Main Menu rồi vào trận mới) và kiểm tra mức âm lượng đã chỉnh có được giữ nguyên không.
- **Expected Result:**
  - Ở `0%` / Mute: hoàn toàn im lặng, không có bất kỳ tiếng SFX hay voice nào rò rỉ ra ngoài.
  - Độ lớn thay đổi tuyến tính rõ rệt giữa `0%`, `50%`, `100%` ngay lập tức sau khi chỉnh.
  - Mức âm lượng được lưu lại đúng khi chuyển màn hoặc khởi chạy lại phiên chơi.
- **Pass Criteria:**
  - Mute im lặng `100%` (không rò tiếng), thay đổi âm lượng có hiệu lực tức thì và được lưu bền vững AND đã lưu screenshot chứng cứ.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S06-05: Ổn định âm thanh khi chuyển màn, Pause/Resume, ẩn ứng dụng (Background) và đóng Quảng cáo (Ad)

- **Preconditions:**
  - Đang trong trận đấu có âm thanh hoạt động bình thường.
- **Steps:**
  1. Mở Pause, đợi 5 giây rồi bấm Resume; bắn thử và di chuyển để kiểm tra âm thanh.
  2. Chuyển từ trận đấu về Main Menu rồi vào một bản đồ khác; kiểm tra âm thanh có bị mất, bị lặp vòng vô hạn (audio loop stuck) từ trận cũ hoặc bị rè không.
  3. Trên thiết bị di động (hoặc desktop): đưa ứng dụng xuống nền (Home/Alt-Tab) trong 5 giây rồi mở lại game; kiểm tra âm thanh có phục hồi bình thường không.
  4. Kích hoạt 1 quảng cáo test (Rewarded/Interstitial) trong Buy Menu hoặc Game Over, xem và đóng quảng cáo; quay lại game bắn thử kiểm tra tiếng súng và giọng nói.
- **Expected Result:**
  - Không còn âm thanh thừa của màn cũ khi chuyển màn/về menu.
  - Sau khi Pause/Resume, đưa app ra nền rồi mở lại, hoặc đóng quảng cáo, toàn bộ âm thanh (tiếng súng, bước chân, giọng nói) phục hồi `100%` không bị mất tiếng hay rè.
- **Pass Criteria:**
  - `0` trường hợp mất tiếng, rè tiếng hoặc kẹt âm lặp lại sau tất cả 4 kịch bản chuyển trạng thái (Pause, đổi map, app background, đóng Ad) AND đã ghi nhận evidence.
- **Actual Result:**
- **Pass/Fail:**
