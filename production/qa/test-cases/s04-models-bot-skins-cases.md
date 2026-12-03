# Test Cases: S04 — Models & Bot Skins

- **Story:** S04 — Models & Bot Skins (`ProceduralModels.gd`, `BotSkinSync.gd`, `assets/models/*.glb`)
- **Story Type:** Visual/Feel
- **Evidence/Output Location:** `production/qa/evidence/s04-models-skins/` (BẮT BUỘC lưu retained screenshots rõ nét)
- **Gate Level:** BLOCKING (Yêu cầu screenshot chứng cứ + QA Lead sign-off)

---

## TC-S04-01: Hiển thị đúng Model Mèo / Chó (Rifle & Sniper) không biến dạng

- **Preconditions:**
  - Vào trận đấu có cả 2 phe (`CT` và `T`) trên bản đồ sáng (`dust_sector`).
  - Chuẩn bị công cụ chụp màn hình để lưu vào `production/qa/evidence/s04-models-skins/`.
- **Steps:**
  1. Tiếp cận bot đồng đội và bot địch ở cự ly gần (~3–6m), quan sát tổng thể ngoại hình model nhân vật Mèo và Chó.
  2. Tìm ít nhất 1 bot cầm súng trường (`ak47`/`m4a1s`) và 1 bot cầm súng bắn tỉa (`awp`).
  3. Quan sát tỷ lệ cơ thể (đầu, tai, thân, tay cầm súng, chân), hướng quay mặt của model so với hướng di chuyển và hướng bắn.
  4. Chụp screenshot cận cảnh model Mèo và model Chó, lưu vào `production/qa/evidence/s04-models-skins/s04-models-cat-dog.png`.
- **Expected Result:**
  - Model Mèo và Chó hiển thị đầy đủ chi tiết, tỷ lệ cân đối, không bị ngược mặt, không mất bộ phận hay biến dạng mesh/UV.
  - Vũ khí trên tay bot nằm đúng vị trí tay cầm, nòng súng hướng đúng về phía trước theo hướng ngắm của bot.
- **Pass Criteria:**
  - Cả model Mèo và Chó (rifle & sniper) hiển thị trọn vẹn, đúng hướng, không lỗi mesh/clipping nặng AND đã lưu screenshot chứng cứ tại `production/qa/evidence/s04-models-skins/`.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S04-02: Đồng bộ Skin Bot theo Phe (CT vs T) và Vũ khí đang cầm (`BotSkinSync`)

- **Preconditions:**
  - Vào trận đấu có đủ đồng đội và địch (ví dụ 4v4 hoặc 5v5) trên bản đồ `dust_sector` hoặc `cargo_dock`.
- **Steps:**
  1. Quan sát tất cả bot cùng phe (đồng đội) và khác phe (địch) trong vòng đầu tiên.
  2. Kiểm tra xem màu sắc trang phục/nhận diện phe (Mèo vs Chó) có đồng nhất theo đúng phe hay bị lẫn skin phe đối lập không.
  3. Quan sát bot chuyển đổi hoặc cầm các loại vũ khí khác nhau (súng trường vs sniper vs súng lục) qua các vòng đấu.
  4. Chụp screenshot thể hiện rõ sự phân biệt giữa đồng đội và địch, lưu tại `production/qa/evidence/s04-models-skins/s04-bot-skin-sync.png`.
- **Expected Result:**
  - Mọi bot phe `CT` đều mang skin/nhận diện của phe `CT`, mọi bot phe `T` đều mang skin/nhận diện của phe `T`; không có bot nào mang nhầm skin phe đối phương.
  - Model vũ khí hiển thị trên tay bot khớp với loại vũ khí bot thực sự bắn ra (ví dụ bot bắn tiếng/sát thương `awp` thì trên tay cầm model `awp`).
- **Pass Criteria:**
  - `100%` bot trong trận hiển thị đúng skin theo phe AND model súng trên tay khớp với loại đạn/vũ khí bot sử dụng AND đã lưu screenshot chứng cứ.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S04-03: Model vũ khí góc nhìn thứ nhất (Viewmodel) & Animation bắn / nạp đạn / đổi súng

- **Preconditions:**
  - Vào trận đấu, người chơi có thể mua và chuyển đổi qua các nhóm vũ khí: súng trường (`ak47` hoặc `m4a1s`), súng bắn tỉa (`awp`), súng lục (`usps`/`deagle`) và lựu đạn (`he_grenade`/`flashbang`).
- **Steps:**
  1. Chuyển lần lượt giữa từng vũ khí trên tay (phím số hoặc nút đổi súng trên touch).
  2. Bắn thử từng loại vũ khí để kiểm tra độ giật viewmodel (kickback), hiệu ứng tia nước/đầu nòng (muzzle flash/splash).
  3. Thực hiện nạp đạn (`R` hoặc nút Reload) cho mỗi súng và quan sát chuyển động nạp đạn.
  4. Bật và tắt ống ngắm (Scope) trên `awp`, kiểm tra độ mượt chuyển cảnh giữa viewmodel và lớp phủ ống ngắm.
  5. Chụp screenshot viewmodel khi cầm súng và khi ngắm `awp`, lưu tại `production/qa/evidence/s04-models-skins/s04-viewmodel-scope.png`.
- **Expected Result:**
  - Mỗi loại vũ khí có viewmodel riêng biệt, không bị cắt xén bởi camera near-plane và không che khuất tầm nhìn trung tâm.
  - Animation đổi súng, giật khi bắn và nạp đạn mượt mà, khớp thời gian thực tế (`equip_time`, `reload_time`); không bị kẹt tư thế viewmodel sau khi nạp đạn hoặc tắt scope.
- **Pass Criteria:**
  - Tất cả nhóm vũ khí kiểm tra hiển thị viewmodel sạch, animation bắn/nạp đạn/đổi súng/scope không lỗi kẹt khung hình AND đã lưu screenshot chứng cứ.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S04-04: Cảm giác ngắm bắn, Hiệu ứng VFX (Tia nước / Hit feedback / Lựu đạn / Hạ gục)

- **Preconditions:**
  - Vào trận đấu có bot địch, người chơi có súng chính và lựu đạn (`he_grenade`, `flashbang`, `smoke_grenade`).
- **Steps:**
  1. Bắn trúng thân và trúng đầu bot địch; quan sát hiệu ứng va chạm (VFX bắn trúng/nước văng, hitmarker nếu có) và phản ứng khi bot bị hạ gục (`KO`).
  2. Ném lần lượt `he_grenade` (nổ), `flashbang` (chớp sáng) và `smoke_grenade` (khói/sương mù) xuống mặt sàn trống.
  3. Quan sát hiệu ứng VFX của từng loại lựu đạn cho đến khi kết thúc hoàn toàn.
  4. Chụp screenshot hiệu ứng giao tranh/VFX (ví dụ khói/nổ/bắn trúng), lưu tại `production/qa/evidence/s04-models-skins/s04-combat-vfx.png`.
- **Expected Result:**
  - Bắn trúng địch tạo phản hồi thị giác tức thì, rõ ràng; bot bị hạ gục chuyển trạng thái `KO` rõ ràng (không đứng đơ như còn sống gây nhầm lẫn).
  - Cả 3 loại lựu đạn tạo hiệu ứng VFX đặc trưng, rõ ràng và tự biến mất sạch sau thời lượng hiệu lực (không để lại hạt/khói vĩnh viễn qua vòng sau).
- **Pass Criteria:**
  - Phản hồi bắn trúng và hạ gục rõ ràng trong `< 100ms`, cả 3 loại lựu đạn hiển thị VFX đúng và tự dọn sạch sau khi hết hiệu lực AND đã lưu screenshot chứng cứ.
- **Actual Result:**
- **Pass/Fail:**
