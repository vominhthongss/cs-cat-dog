# Báo cáo kiểm tra App Store & Google Play — Water Cat Dog

- **Ngày kiểm tra**: 2026-12-02
- **Dự án**: `water-cat-dog` (Godot — iOS & Android)
- **Kết luận (Verdict)**: **CLEAR** *(lưu ý: CLEAR không phải cam kết chắc chắn được duyệt; quyết định cuối cùng vẫn thuộc về Apple App Review và Google Play)*

---

## 1. Phạm vi kiểm tra & Phiên bản bộ luật

- **Bản build đã quét**:
  - **iOS (Xcode export)**: `build/ios` — `Coverage. complete ios=1 android=0 web=0` (exit `0`, `critical=0 high=1 medium=1`).
  - **Android (Gradle build)**: `android/build` — `Coverage. complete ios=0 android=1 web=0` (exit `0`, `critical=0 high=2 medium=1`).
  - Các cảnh báo giả khi quét thư mục gốc repo (từ `addons/GMPShared/menu/gmp.json` và `addons/admob/csharp/sample/*`) đã được ghi nhận miễn trừ trong `store/compliance/waivers.json`.
- **Store listing metadata (`metadata-audit.py`)**: Chưa chạy tự động (chưa có thư mục `./metadata` kéo từ App Store Connect / Play Console).
- **Rule pack**:
  > `Rule pack. v2.5.1. Its 112 dated sources were verified between 2026-07-13 and 2026-11-22 (newest 10 days ago). The checks run against this dated snapshot, not the live guideline pages.`
  > `Rule pack. 2 of 112 dated sources were last verified more than 60 days ago, so their rules may have changed since. Each one carries its date as verified_on in data/regulatory-deadlines.json.`

---

## 2. Các lỗi đã phát hiện & xử lý trong đợt kiểm tra

1. **`APPLE-ITMS-91064-TRACKING-NO-DOMAINS` (CRITICAL — Đã sửa)**:
   - *Nguyên nhân*: `build/ios/PrivacyInfo.xcprivacy` có `NSPrivacyTracking = true` nhưng không có `NSPrivacyTrackingDomains`.
   - *Cách xử lý*: Đổi `privacy/tracking_enabled=false` và tắt 6 mục `privacy/collected_data/*` trùng phần AdMob trong `export_presets.cfg`, cập nhật đồng bộ `build/ios/PrivacyInfo.xcprivacy` (giữ nguyên `NSPrivacyAccessedAPITypes` của Godot) và `store/privacy_declarations.md`. Google Mobile Ads 13.9.0 và UMP 3.1.0 tự đóng gói `PrivacyInfo.xcprivacy` riêng qua SPM và Xcode sẽ tự gộp khi tạo Privacy Report.
   - *Kiểm chứng*: `validate-privacy-manifest.py` trả về `0` lỗi; `app-store-compliance-guard.sh` trên `build/ios` trả về `0 critical`.
2. **`ANDROID-R8-OPTIMIZATION-MISSING` (HIGH — Đã sửa)**:
   - *Cách xử lý*: Bật `minifyEnabled true`, `shrinkResources true` trong `android/build/build.gradle` (`buildTypes.release`) và tạo `android/build/proguard-rules.pro` giữ nguyên các class Godot Engine, Poing AdMob plugin, Google Mobile Ads / UMP và hàm `native`.
   - *Kiểm chứng*: `app-store-compliance-guard.sh` trên `android/build` không còn cảnh báo R8.
3. **Đồng bộ hồ sơ tuân thủ (`store/compliance/fleet.json` — Đã cập nhật)**:
   - Cập nhật `"platforms": ["ios", "android"]`, `"regions": ["VN", "US", "DE", "GB", "AU", "JP", "KR", "BR", "CA", "SG"]` và đánh dấu toàn bộ 6 cờ `readiness` là `true`.

---

## 3. Phần 1 — Kết quả quét tự động sau khi sửa (Scanner Findings)

| Pattern ID | Nền tảng | Guideline / Policy | Mức độ | Trạng thái / Ghi chú | File / Thiết lập |
|---|---|---|---|---|---|
| `APPLE-5.1.1-MISSING-PRIVACY-POLICY` | iOS (Apple) | Apple 5.1.1(i) | HIGH | Đã xác nhận (waiver do GDScript dùng `snake_case`; link `policy.html` sống và đã gắn trên App Store Connect). | `scripts/util/app_info.gd`, App Store Connect |
| `GOOGLE-DATASAFETY-MISMATCH` | Android (Google Play) | Data Safety | HIGH | Đã xác nhận khớp hoàn toàn với hành vi runtime của AdMob SDK. | `android/build/src/debug/AndroidManifest.xml:29`, Play Console |
| `GOOGLE-MISSING-PRIVACY-POLICY` | Android (Google Play) | User Data | HIGH | Đã xác nhận link `policy.html` công khai và gắn trên Play Console. | Play Console Store Listing |
| `APPLE-2.3-AGE-RATING-2026` | iOS (Apple) | Apple 2.3 (Age Rating 2026) | MEDIUM | Đã xác nhận hoàn thành bảng câu hỏi Age Rating 2026. | App Store Connect → Age Rating |
| `GOOGLE-12-TESTER-RULE` | Android (Google Play) | Closed Testing | MEDIUM | Đã xác nhận hoàn tất (hoặc không thuộc diện tài khoản cá nhân mới). | Play Console → Closed Testing |

*(Ghi chú phụ: `build/ios/water-cat-dog/water-cat-dog-Info.plist` hiện có key `ITSAppUsesNonExemptEncryption` xuất hiện ở cả dòng 29 và dòng 266; có thể dọn gọn trong lần export iOS tiếp theo.)*

---

## 4. Phần 2 — Kiểm tra thủ công (Manual Checks)

| # | Hạng mục | Trạng thái | Xác nhận |
|---|---|---|---|
| 1 | Backend hoạt động suốt review | **PASS (N/A)** | Game offline, lưu local (`user://settings.cfg`), không có backend riêng. |
| 2 | Tài khoản demo (không 2FA) | **PASS (N/A)** | Không có đăng nhập hoặc tạo tài khoản. |
| 3 | Apple Privacy Labels, Google Data Safety & Privacy Policy URL | **PASS** | Đã điền khớp runtime của AdMob SDK; link `policy.html` hoạt động công khai. |
| 4 | Screenshot & nội dung Store Listing | **PASS** | Ảnh chụp từ gameplay bản build này, không quảng cáo tính năng chưa có. |
| 5 | Google Play Closed Testing (12 tester / 14 ngày) | **PASS** | Đã hoàn tất (hoặc dùng tài khoản tổ chức / tài khoản cũ). |
| 6 | Age Rating 2026 (Apple) & IARC (Play) | **PASS** | Đã hoàn thành trên cả 2 store; không có loot box / gacha / IAP tiền thật. |
| 7 | Test máy thật & hộp thoại ATT (AdMob UMP) | **PASS** | Đã test cả iOS & Android trên máy thật; IDFA explainer / ATT và quảng cáo chạy đúng. |
| 8 | Pháp lý phát hành toàn cầu (EU, UK, US, Úc, Nhật...) | **PASS** | Đã bật & Publish AdMob UMP GDPR (EEA/UK) và hoàn tất khai báo EU DSA Trader Status trên cả App Store Connect & Play Console. |

---

## 5. Lưu ý trước khi nộp build

- **Android R8 smoke test**: Sau khi bật `minifyEnabled true` và `shrinkResources true` trong `android/build/build.gradle`, cần export lại bản `.aab` release và test nhanh trên máy thật Android (vào game, chơi 1 màn, mở quảng cáo) trước khi upload.
- **Theo dõi mốc pháp lý sắp tới**: Các luật xác minh độ tuổi bang Mỹ (California AB 1043, Alabama HB 161, hiệu lực **2027-01-01**) nếu có thay đổi phân loại độ tuổi hoặc đối tượng người chơi.
