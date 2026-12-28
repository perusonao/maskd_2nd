#!/usr/bin/env python3
"""日本語フォント(Noto Sans JP)のサブセットを assets/fonts に生成する。

収録するのは、かな・記号全般と、lib/ 内で実際に使っている文字だけ。
画面の文言に漢字を追加したら再実行すること
(忘れると test/app/bundled_font_test.dart が失敗する)。

準備 (Debian/Ubuntu):
    sudo apt-get install fonts-noto-cjk
    pip install fonttools
実行 (リポジトリ直下):
    python3 tool/subset_fonts.py
"""
import pathlib

from fontTools import subset
from fontTools.ttLib import TTCollection

SOURCE_DIR = pathlib.Path('/usr/share/fonts/opentype/noto')
ROOT = pathlib.Path(__file__).resolve().parent.parent
OUTPUT_DIR = ROOT / 'assets' / 'fonts'

# ASCII、Latin-1、一般句読点、矢印、数学記号、図形、和文記号、かな、全角形。
RANGES = [
    (0x20, 0x7E), (0xA0, 0xFF), (0x2010, 0x206F), (0x2190, 0x21FF),
    (0x2200, 0x22FF), (0x25A0, 0x25FF), (0x3000, 0x30FF), (0xFF00, 0xFFEF),
]


def used_characters():
    chars = set()
    for path in (ROOT / 'lib').rglob('*.dart'):
        chars.update(path.read_text(encoding='utf-8'))
    return {ord(c) for c in chars if ord(c) >= 0x20}


def main():
    codepoints = used_characters()
    for start, end in RANGES:
        codepoints.update(range(start, end + 1))
    for weight in ('Regular', 'Bold'):
        collection = TTCollection(SOURCE_DIR / f'NotoSansCJK-{weight}.ttc')
        font = next(
            f for f in collection.fonts
            if f['name'].getDebugName(1).startswith('Noto Sans CJK JP')
        )
        options = subset.Options()
        options.name_IDs = ['*']
        subsetter = subset.Subsetter(options)
        subsetter.populate(unicodes=codepoints)
        subsetter.subset(font)
        output = OUTPUT_DIR / f'NotoSansJP-{weight}-subset.otf'
        font.save(output)
        print(f'{output.relative_to(ROOT)}: {output.stat().st_size // 1024} KB')


if __name__ == '__main__':
    main()
