# Test Cases: S03 — Maps, Collision & World Rendering

- **Story:** S03 — Maps, Collision & World Rendering (`MapData.gd`, `ArenaBuilder.gd`, `ProceduralTextures.gd`)
- **Story Type:** Integration
- **Evidence/Output Location:** `production/qa/test-cases/s03-maps-collision-world-cases.md` (Manual AC Walk log; hỗ trợ bổ sung bởi `tests/run_tests.gd` và `tests/zfight_scan.gd`)
- **Gate Level:** WAIVED — Manual AC Walk (`qa.level: minimal`)

---

## TC-S03-01: Va chạm ngang AABB — Không xuyên tường và không kẹt góc

- **Preconditions:**
  - Vào trận đấu tại ít nhất 2 bản đồ có mật độ vật cản cao (`dust_sector` và `cargo_dock`).
- **Steps:**
  1. Di chuyển sát dọc theo tường biên bản đồ, vừa chạy vừa ép chéo (giữ đồng thời `W+A` hoặc `W+D`) vào mặt tường và các góc vuông `90°`.
  2. Chạy áp sát và trượt quanh các cột trụ, thùng container và hẹp lối đi (choke points).
  3. Thử nhảy và ngồi sát vào các góc thùng gỗ, góc tường, bậc thềm.
  4. Kiểm tra xem camera có bị xuyên qua bề mặt tường nhìn thấy khoảng trống bên ngoài (clip through wall) hay không.
- **Expected Result:**
  - Nhân vật trượt mượt dọc theo bề mặt tường khi ép chéo, không bị khựng chết hoặc kẹt cứng tại bất kỳ góc tường/thùng nào.
  - Không thể đi xuyên tường biên hay vật cản đặc; camera không bị xuyên tường để lộ mặt sau/khoảng không ngoài map.
- **Pass Criteria:**
  - `0` lần xuyên tường, `0` lần kẹt góc không thoát ra được, `0` lỗi camera xuyên mặt tường trên các bản đồ kiểm tra.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S03-02: Raycast / Segment AABB — Xuyên đạn qua thùng gỗ vs Chặn đạn tại tường bê tông

- **Preconditions:**
  - Vào trận đấu trên bản đồ `dust_sector` hoặc `old_citadel`.
  - Người chơi cầm súng có khả năng xuyên vật cản (`ak47` hoặc `awp`).
- **Steps:**
  1. Tìm một cụm thùng gỗ mỏng che chắn giữa người chơi và bot địch (hoặc bắn thử kiểm tra vết đạn/trúng đích phía sau thùng).
  2. Bắn 3–5 phát xuyên qua thùng gỗ về phía mục tiêu đứng sau.
  3. Tìm một bức tường bê tông dày / khối kiến trúc đặc ngăn giữa người chơi và bot địch.
  4. Bắn 3–5 phát trực tiếp vào bức tường bê tông dày hướng về phía bot địch phía sau.
  5. Kiểm tra bắn qua khe hở hẹp giữa 2 vật cản (ví dụ giữa 2 thùng hoặc khung cửa vòm) để đảm bảo hitbox vật cản không phình to chắn đạn vô hình (invisible wall).
- **Expected Result:**
  - Đạn đi xuyên được qua thùng gỗ (có phản hồi trúng đích/sát thương lên bot phía sau với sát thương giảm theo độ dày/xuyên tường).
  - Tường bê tông dày chặn hoàn toàn đường đạn, bot phía sau không nhận sát thương.
  - Bắn qua khung cửa/khe hở nhìn thấy được bằng mắt thường cho đạn đi lọt bình thường, không bị tường vô hình chặn.
- **Pass Criteria:**
  - Thùng gỗ cho xuyên đạn đúng thiết kế AND tường bê tông dày chặn `100%` đạn AND không phát hiện tường vô hình chắn đường đạn ở khe mở.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S03-03: Kiểm tra ánh sáng, độ tương phản và khả năng đọc bản đồ (Map Lighting & Visibility)

- **Preconditions:**
  - Kiểm tra lần lượt ít nhất 3 bản đồ có bầu không khí ánh sáng khác nhau: `dust_sector` (ban ngày sáng), `snow_outpost` (tuyết sáng), và `night_refinery` (ban đêm/tối).
- **Steps:**
  1. Tải từng bản đồ và di chuyển vòng quanh các khu vực chính (Mid, Site A/B, hành lang, khu vực bóng râm).
  2. Quan sát độ sáng tổng thể, bóng đổ, bầu trời và độ nổi bật của nhân vật bot (mèo/chó) trên nền tường/sàn.
  3. Kiểm tra tại `night_refinery` xem các góc tối có vẫn đủ nhìn thấy lối đi và nhận diện địch hay bị đen hoàn toàn.
  4. Kiểm tra tại `snow_outpost` xem nền tuyết có bị chói lóa làm mất tâm ngắm (crosshair) hoặc mất dấu bot hay không.
- **Expected Result:**
  - Ánh sáng mỗi bản đồ có sắc thái riêng rõ ràng, không bị tối đen mất định hướng ở bản đồ đêm và không bị cháy sáng ở bản đồ tuyết.
  - Hình dáng nhân vật địch/đồng đội và tâm ngắm luôn dễ phân biệt trên mọi nền vật liệu.
- **Pass Criteria:**
  - Trên cả 3 bản đồ, người chơi nhìn rõ lối đi, ranh giới vật cản và phân biệt được bot địch ở cự ly giao tranh mà không có vùng đen mù hoặc cháy sáng che mất crosshair.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S03-04: Kiểm tra trực quan không Z-fighting và lỗi ghép mặt (Seams / Floating Props)

- **Preconditions:**
  - Vào ít nhất 3 bản đồ (`dust_sector`, `old_citadel`, `owner_house`), kết hợp tham chiếu kết quả `tests/zfight_scan.gd` nếu có.
- **Steps:**
  1. Di chuyển chậm dọc theo các điểm tiếp giáp: chân tường với sàn, hai khối tường giao nhau, bậc cầu thang/bệ cao, thùng gỗ đặt sát tường hoặc chồng lên nhau.
  2. Xoay camera qua lại nhiều góc nhìn (gần ~1m và xa ~20m) tại các vị trí tiếp giáp đó.
  3. Quan sát kỹ hiện tượng nhấp nháy bề mặt trùng nhau (z-fighting / flickering polygons).
  4. Kiểm tra xem có vật thể nào bị lơ lửng khỏi mặt đất (floating props) hoặc bị hở khe nhìn xuyên ra ngoài bản đồ (geometry seams) không.
- **Expected Result:**
  - Bề mặt tường, sàn, thùng, vòm cửa hiển thị ổn định, sắc nét khi di chuyển và xoay camera.
  - Không có hiện tượng nhấp nháy z-fighting, không có vật thể bay lơ lửng vô lý, không có khe hở nhìn xuyên ra khoảng không.
- **Pass Criteria:**
  - `0` lỗi z-fighting nhấp nháy rõ rệt, `0` vật thể lơ lửng bất thường và `0` khe hở xuyên map trong toàn bộ lộ trình đi quanh 3 bản đồ.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S03-05: Tải đầy đủ 7 bản đồ không lỗi dựng hình và đúng cấu trúc chế độ chơi

- **Preconditions:**
  - Ở màn hình Main Menu, có thể chọn lần lượt tất cả 7 bản đồ trong `MapData.MAP_ORDER`: `dust_sector`, `cargo_dock`, `old_citadel`, `snow_outpost`, `killhouse`, `night_refinery`, `owner_house`.
- **Steps:**
  1. Chọn lần lượt từng bản đồ từ danh sách và bấm bắt đầu trận.
  2. Đợi bản đồ tải xong hoàn toàn, xoay camera `360°` và di chuyển tối thiểu 10 giây trên mỗi bản đồ.
  3. Kiểm tra không có texture thiếu (màu hồng/tím lỗi hoặc khối trắng bất thường) và không có lỗi crash/treo khi chuyển từ bản đồ này sang bản đồ khác.
- **Expected Result:**
  - Cả 7/7 bản đồ tải thành công, hiển thị đầy đủ vật liệu procedural/texture, hình khối kiến trúc đúng chủ đề bản đồ và chuyển đổi qua lại mượt mà không rò rỉ đối tượng từ bản đồ cũ sang bản đồ mới.
- **Pass Criteria:**
  - `7/7` bản đồ tải thành công không crash, không có vật thể thừa của bản đồ trước sót lại và không thiếu texture.
- **Actual Result:**
- **Pass/Fail:**
