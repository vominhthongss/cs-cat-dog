# Test Cases: S01 — Core Combat, Ballistics & Economy

- **Story:** S01 — Core Combat, Ballistics & Economy (`GameRules.gd`, `GameTypes.gd`, `FpsGameController.gd`)
- **Story Type:** Logic
- **Evidence/Output Location:** `production/qa/test-cases/s01-core-combat-economy-cases.md` (Manual AC Walk log; hỗ trợ bổ sung bởi `tests/run_tests.gd`)
- **Gate Level:** WAIVED — Manual AC Walk (`qa.level: minimal`)

---

## TC-S01-01: AK-47 (Water Rifle) Headshot có mũ giáp vs không mũ giáp

- **Preconditions:**
  - Khởi chạy bản build `v1.0.0`, vào trận đấu (chế độ `TEAM_BATTLE` hoặc `BOMB`, bản đồ `dust_sector`).
  - Người chơi sở hữu và đang cầm `ak47` (`Water Rifle`, giá `$2700`, sát thương cơ bản `36.0`, hệ số headshot `3.9`, xuyên giáp `0.775`).
  - Có ít nhất 2 bot địch còn `100 HP`: một mục tiêu có mũ giáp (helmet/armor) và một mục tiêu không có mũ giáp.
- **Steps:**
  1. Đứng yên ở khoảng cách trung bình (~10–15m), không di chuyển.
  2. Ngắm chính xác vào vùng đầu (`HitRegion.HEAD`) của bot địch **không có mũ giáp** và bắn đúng 1 viên đơn (tap fire).
  3. Quan sát lượng sát thương/trạng thái hạ gục và Kill Badge hiển thị.
  4. Lặp lại bước 1–2 với bot địch **có mũ giáp**.
  5. Bắn 1 viên vào vùng thân (`HitRegion.CHEST`) của bot địch còn `100 HP` để đối chiếu.
- **Expected Result:**
  - Cả hai phát bắn headshot bằng `ak47` (có mũ và không mũ) đều gây sát thương `>= 100 HP` (1-tap kill), hạ gục ngay lập tức và kích hoạt thông báo/huy hiệu headshot.
  - Phát bắn vào thân không hạ gục ngay trong 1 viên (`< 100 HP`), bot vẫn sống và mất một phần máu tương ứng.
- **Pass Criteria:**
  - `ak47` headshot hạ gục 1-tap `100%` ở cả 2 trường hợp (không mũ và có mũ) AND bắn 1 viên vào thân KHÔNG hạ gục bot `100 HP`.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S01-02: AWP Wallbang (xuyên vật cản) và So sánh độ tản đạn Scoped vs Hip-fire

- **Preconditions:**
  - Người chơi vào trận tại bản đồ `dust_sector` (hoặc `cargo_dock`) có thùng gỗ xuyên đạn được và tường bê tông dày.
  - Người chơi mua và trang bị `awp`.
  - Có bot địch đứng phía sau thùng gỗ và bot địch ở tầm nhìn thoáng.
- **Steps:**
  1. Đứng yên, KHÔNG bật ống ngắm (hip-fire), ngắm tâm vào bot địch ở khoảng cách `>= 15m` và bắn 5 phát liên tiếp (chờ hồi giữa các phát). Ghi nhận số phát lệch rõ rệt khỏi tâm.
  2. Bật ống ngắm (scoped), đứng yên, ngắm vào thân bot địch ở khoảng cách `>= 15m` và bắn 3 phát.
  3. Quan sát bot địch đứng sau thùng gỗ (vật cản mỏng/xuyên được), bật ống ngắm bắn xuyên qua thùng gỗ về phía vị trí bot.
  4. Thử bắn xuyên qua tường bê tông dày/biên bản đồ nơi có bot phía sau.
- **Expected Result:**
  - Hip-fire của `awp` có độ tản đạn (spread) lớn rõ rệt so với khi bật scope (đạn bay lệch đáng kể ở cự ly xa).
  - Khi bật scope và đứng yên, đạn đi chính xác vào tâm ngắm và hạ gục mục tiêu.
  - Đạn `awp` xuyên được qua thùng gỗ (wallbang), gây sát thương giảm theo hệ số xuyên tường lên bot phía sau; không xuyên vô lý qua tường bê tông dày đặc không cho xuyên.
- **Pass Criteria:**
  - Scoped đứng yên trúng mục tiêu `3/3` phát AND hip-fire thể hiện độ lệch rõ rệt hơn scoped AND wallbang qua thùng gỗ gây sát thương hợp lệ nhưng không xuyên qua tường bê tông dày.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S01-03: Recoil Pattern và Dynamic Spread theo tư thế (Đứng / Chạy / Ngồi)

- **Preconditions:**
  - Người chơi vào trận, đứng đối diện một bức tường phẳng ở khoảng cách ~10m, cầm `ak47` đầy băng đạn (`30/90`).
- **Steps:**
  1. Đứng yên, giữ nút bắn liên thanh hết 12 viên đầu tiên mà không kéo tâm bù giật; quan sát quỹ đạo giật của tâm ngắm và vết đạn trên tường.
  2. Thay đạn, ngồi xuống (crouch) và bắn loạt 5–8 viên ở cùng khoảng cách, so sánh độ cụm của vết đạn.
  3. Thay đạn, vừa chạy ngang (strafe tốc độ tối đa) vừa bắn 8–10 viên vào tường, quan sát độ nở của crosshair và độ phân tán vết đạn.
- **Expected Result:**
  - Bắn liên thanh bằng `ak47` tạo quỹ đạo giật rõ ràng (giật lên trước rồi đảo ngang theo mẫu hình chữ 7/pattern 12 viên của `ak47`).
  - Khi ngồi, độ tản đạn nhỏ hơn hoặc gọn hơn khi đứng; khi chạy, crosshair nở rộng rõ rệt và vết đạn tản rộng hơn nhiều so với đứng yên.
- **Pass Criteria:**
  - Quỹ đạo recoil đi lên và lệch ngang nhất quán khi xả băng AND độ tản đạn thỏa mãn thứ tự: `Ngồi <= Đứng yên < Chạy`.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S01-04: Kinh tế mua đồ (Buy Menu) — Đủ tiền, Thiếu tiền và Trừ tiền chính xác

- **Preconditions:**
  - Bắt đầu một vòng đấu mới trong giai đoạn có thể mở Kho Vũ Khí (Buy Menu).
  - Kiểm tra số dư tiền hiện tại hiển thị trên HUD (ví dụ `$800` hoặc số dư sau khi nhận thưởng/tiếp tế).
- **Steps:**
  1. Mở Buy Menu, ghi lại số tiền ban đầu `M0`.
  2. Thử bấm mua một vũ khí có giá cao hơn `M0` (ví dụ `awp` hoặc `ak47` `$2700` khi `M0 < 2700`).
  3. Xác nhận phản hồi UI và kiểm tra số tiền có bị âm hoặc trừ nhầm không.
  4. Tích lũy hoặc dùng tiền có sẵn sao cho `M1 >= giá vật phẩm` (ví dụ mua `deagle`, `flashbang` hoặc `ak47` `$2700`). Bấm mua.
  5. Ghi lại số tiền sau khi mua `M2` và kiểm tra trang bị trên tay/slot của người chơi.
- **Expected Result:**
  - Khi thiếu tiền: không cho mua, tiền giữ nguyên `M0` (không âm, không trừ sai), vũ khí không được cấp.
  - Khi đủ tiền: tiền giảm đúng bằng giá niêm yết (`M2 == M1 - giá`), vũ khí/lựu đạn xuất hiện ngay đúng slot và có thể sử dụng được.
- **Pass Criteria:**
  - Mua khi thiếu tiền thất bại và `M_sau == M0` (không bao giờ `< 0`) AND mua khi đủ tiền trừ chính xác `M2 == M1 - giá` AND vật phẩm được trang bị đầy đủ.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S01-05: Điều kiện thắng/thua vòng (Round Win/Loss) và Cập nhật điểm/tiền thưởng

- **Preconditions:**
  - Khởi chạy trận đấu chế độ `BOMB` và chế độ `TEAM_BATTLE`.
- **Steps:**
  1. Trong chế độ `TEAM_BATTLE` (hoặc `BOMB`): hạ gục toàn bộ bot đội địch (elimination). Quan sát kết quả vòng đấu, điểm số đội trên HUD và tiền thưởng cộng thêm ở vòng tiếp theo.
  2. Ở vòng tiếp theo, để bot địch hạ gục người chơi và toàn bộ đồng đội (hoặc để hết giờ/bom nổ trong chế độ `BOMB`).
  3. Trong chế độ `BOMB`: kiểm tra tối thiểu 1 kịch bản bom (`PLANTED` -> `DEFUSED` hoặc `EXPLODED`).
  4. Quan sát quá trình chuyển sang vòng mới: máu/vị trí/thời gian vòng có được reset đúng không.
- **Expected Result:**
  - Khi diệt hết địch hoặc gỡ bom thành công (`DEFUSED`), đội thắng được cộng đúng `1` điểm vòng, hiển thị thông báo kết quả vòng và cộng tiền thưởng hợp lệ.
  - Khi toàn đội bị hạ hoặc bom phát nổ (`EXPLODED`), đội địch được cộng đúng `1` điểm vòng.
  - Vòng mới khởi tạo sạch: HP về `100`, bộ đếm thời gian vòng reset, không kẹt ở trạng thái kết thúc vòng.
- **Pass Criteria:**
  - Mỗi điều kiện thắng/thua cộng chính xác `+1` điểm cho đúng phe thắng AND vòng mới tự động bắt đầu sạch sau thời gian nghỉ mà không treo game.
- **Actual Result:**
- **Pass/Fail:**
