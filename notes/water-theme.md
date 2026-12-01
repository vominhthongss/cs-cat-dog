# Ghi chú: đổi chủ đề sang súng nước

Trạng thái: đang bàn, CHƯA sửa code.

## Đã chốt
- Tên game mới: **Water Cat Dog**.
- Súng thật → súng nước làm sẵn (không có tự chế).
- Mỗi phe một bộ skin súng riêng, chỉ số giống nhau. Tên súng hai phe xài chung.
- Trúng đạn: chỉ hiệu ứng tóe nước, máu giữ như cũ (không có "độ ướt").
- Tiếng súng → tiếng xịt nước.
- Cận chiến: xương (phe chó), khô cá dài (phe mèo).
- Lựu đạn nổ (HE) → bong bóng nước.
- Flashbang → bong bóng choáng.
- Smoke → bong bóng khói (món MỚI, hiện game chưa có smoke).
- C4 → bình tưới khổng lồ.

## Tên súng (đề xuất, chờ Thông xác nhận)
| Hiện tại | Tên mới |
|---|---|
| AK-47 | Súng Nước Trường |
| M4A1-S | Súng Nước Trường Êm (có giảm thanh) |
| AWP | Súng Nước Tỉa |
| P90 | Súng Nước Liên Thanh |
| Nova | Súng Nước Chùm |
| Desert Eagle | Súng Nước Lục Lớn |
| USP-S | Súng Nước Lục Êm (có giảm thanh) |

Quy tắc: tên súng có chữ "nước". Tên mới do Thông đặt, phải hỏi Thông trước.

## Còn chưa chốt
- "Súng nước trùng" Thông ghi là gõ nhầm "trường" hay ý khác.
- Tên tiếng Anh (Thông đặt hay tui đề xuất).
- Làm từng bước hay làm hết một lần.

## File liên quan
- `scripts/core/GameTypes.gd`: khai báo vũ khí.
- `scripts/core/Localization.gd`: chữ vi/en.
- `scripts/models/ProceduralModels.gd`: model súng, lựu đạn, C4.
- `scripts/ui/WeaponIcons.gd`: icon.
- `scripts/game/FpsGameController.gd`: chớp nòng, tracer, hiệu ứng trúng.
- `scripts/audio/TacticalAudio.gd`: âm thanh.
- `assets/models/bot_*.glb` + `tools/export_bot_models.gd`: bot cầm súng.
- `project.godot`, `store/`: tên game.
