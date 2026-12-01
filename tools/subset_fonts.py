"""Tạo lại font UI (Noto Sans) từ font gốc Google Fonts, chỉ giữ ký tự game xài.

Chạy lại khi thêm chữ mới (test "Font covers all UI text" sẽ báo nếu thiếu):
    pip install fonttools
    python3 tools/subset_fonts.py <thư mục chứa font gốc>
Font gốc (OFL) tải ở github.com/google/fonts/tree/main/ofl:
    NotoSans.ttf, NotoSansJP.ttf, NotoSansSC.ttf, NotoSansTC.ttf, NotoSansKR.ttf, NotoSansThai.ttf
"""
import glob
import sys

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

SRC = sys.argv[1]
OUT = "assets/fonts"


def used_chars() -> set:
    chars = set()
    for f in glob.glob("scripts/**/*.gd", recursive=True) + glob.glob("scenes/**/*.tscn", recursive=True):
        chars.update(ord(c) for c in open(f, encoding="utf-8").read() if ord(c) > 127)
    return chars


def make(src: str, axes: dict, out: str, unicodes) -> None:
    font = TTFont(f"{SRC}/{src}")
    instantiateVariableFont(font, axes, inplace=True)
    opt = subset.Options()
    opt.notdef_outline = True
    opt.hinting = False
    sub = subset.Subsetter(opt)
    sub.populate(unicodes=unicodes)
    sub.subset(font)
    font.save(out)


chars = used_chars()
ascii_ = list(range(0x20, 0x7F))
# Latin đầy đủ (có tiếng Việt), Hy Lạp, Cyrillic, dấu câu, ký hiệu
latin = ascii_ + list(range(0xA0, 0x530)) + list(range(0x1E00, 0x1F00)) + list(range(0x2000, 0x2070))
latin += list(range(0x20A0, 0x20C0)) + list(range(0x2100, 0x2300)) + list(range(0x25A0, 0x2600))
latin += [c for c in chars if c < 0x2E80 and not 0xE00 <= c < 0xE80]
make("NotoSans.ttf", {"wght": 400, "wdth": 100}, f"{OUT}/ui_font.ttf", latin)
make("NotoSans.ttf", {"wght": 700, "wdth": 100}, f"{OUT}/ui_font_bold.ttf", latin)

# CJK: chữ game xài (kể cả ký hiệu như ▼ mà Noto Sans hông có) + trọn bộ kana, dấu câu CJK, ký tự full-width
cjk = ascii_ + [c for c in chars if c >= 0x2000] + list(range(0x3000, 0x3100)) + list(range(0xFF00, 0xFFF0))
for code in ["JP", "TC", "SC", "KR"]:
    make(f"NotoSans{code}.ttf", {"wght": 600}, f"{OUT}/NotoSans{code}-subset.ttf", cjk)
make("NotoSansThai.ttf", {"wght": 500, "wdth": 100}, f"{OUT}/NotoSansThai-subset.ttf", ascii_ + list(range(0xE00, 0xE80)))
