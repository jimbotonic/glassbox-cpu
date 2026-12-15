"""Fonts for tool/manual_screenshots_test.dart.

Widget tests have no font fallback: Roboto has no arrows (→ ← ► ◄), so the
board's status lines would show empty boxes where the browser shows arrows.
This copies Roboto with the symbols the app uses taken from DejaVu Sans,
into build/manual_fonts/. Needs fontTools and DejaVu Sans.

    python3 tool/manual_fonts.py
"""

import glob
import os
import sys

from fontTools import merge, subset
from fontTools.ttLib import TTFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'build', 'manual_fonts')
DEJAVU = '/usr/share/fonts/truetype/dejavu'


def flutter_root():
    root = os.environ.get('FLUTTER_ROOT')
    if root:
        return root
    found = sorted(glob.glob(os.path.expanduser('~/fvm/versions/*')))
    if not found:
        sys.exit('Set FLUTTER_ROOT')
    return found[-1]


def used_symbols():
    chars = set()
    for path in glob.glob(os.path.join(ROOT, 'lib', '**', '*.dart'), recursive=True):
        with open(path, encoding='utf-8') as f:
            chars.update(c for c in f.read() if ord(c) > 0x2000)
    return chars


def main():
    roboto = os.path.join(flutter_root(), 'bin', 'cache', 'artifacts', 'material_fonts')
    os.makedirs(OUT, exist_ok=True)
    symbols = used_symbols()
    for weight, dejavu in [('Regular', 'DejaVuSans.ttf'), ('Medium', 'DejaVuSans.ttf'),
                           ('Bold', 'DejaVuSans-Bold.ttf')]:
        base_path = os.path.join(roboto, f'Roboto-{weight}.ttf')
        have = TTFont(base_path).getBestCmap()
        source = TTFont(os.path.join(DEJAVU, dejavu))
        missing = [ord(c) for c in symbols if ord(c) not in have and ord(c) in source.getBestCmap()]
        options = subset.Options()
        options.layout_features = []
        options.notdef_outline = True
        options.drop_tables += ['MATH', 'FFTM', 'GSUB', 'GPOS', 'GDEF', 'kern']
        sub = subset.Subsetter(options)
        sub.populate(unicodes=missing)
        sub.subset(source)
        extra = os.path.join(OUT, f'symbols-{weight}.ttf')
        source.save(extra)
        merged = merge.Merger().merge([base_path, extra])
        merged.save(os.path.join(OUT, f'Roboto-{weight}.ttf'))
        os.remove(extra)
        print(f'Roboto-{weight}: +{len(missing)} symbols')


if __name__ == '__main__':
    main()
