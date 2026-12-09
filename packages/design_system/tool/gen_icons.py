"""Convert Lucide SVG icons into lib/src/atoms/nb_icons.dart.

Usage: python tool/gen_icons.py <folder with lucide *.svg files>
Download icons from https://github.com/lucide-icons/lucide/tree/main/icons (ISC).
"""
import io
import os
import re
import sys


def attrs(tag):
    return dict(re.findall(r'([\w-]+)="([^"]*)"', tag))


def camel(n):
    p = n.split('-')
    return p[0] + ''.join(x.capitalize() for x in p[1:])


RENAMES = {'house': 'home', 'ellipsis': 'more'}


def element_paths(svg):
    ds = []
    for kind, raw in re.findall(r'<(path|circle|line|rect|polyline|polygon)\b([^>]*)/?>', svg):
        a = attrs(raw)
        if kind == 'path':
            ds.append(a['d'])
        elif kind == 'circle':
            cx, cy, r = float(a['cx']), float(a['cy']), float(a['r'])
            ds.append(f"M{cx - r} {cy}a{r} {r} 0 1 0 {2 * r} 0a{r} {r} 0 1 0 {-2 * r} 0")
        elif kind == 'line':
            ds.append(f"M{a['x1']} {a['y1']}L{a['x2']} {a['y2']}")
        elif kind in ('polyline', 'polygon'):
            pts = a['points'].split()
            ds.append('M' + ' L'.join(pts) + ('Z' if kind == 'polygon' else ''))
        elif kind == 'rect':
            x, y, w, h = [float(a[z]) for z in ('x', 'y', 'width', 'height')]
            rx = float(a.get('rx', 0))
            if rx:
                ds.append(
                    f"M{x + rx} {y}h{w - 2 * rx}a{rx} {rx} 0 0 1 {rx} {rx}v{h - 2 * rx}"
                    f"a{rx} {rx} 0 0 1 {-rx} {rx}h{-(w - 2 * rx)}a{rx} {rx} 0 0 1 {-rx} {-rx}"
                    f"v{-(h - 2 * rx)}a{rx} {rx} 0 0 1 {rx} {-rx}z")
            else:
                ds.append(f"M{x} {y}h{w}v{h}h{-w}z")
    return ds


def main(src):
    icons = []
    for f in sorted(os.listdir(src)):
        if f.endswith('.svg'):
            name = f[:-4]
            icons.append((camel(RENAMES.get(name, name)), name,
                          element_paths(open(os.path.join(src, f)).read())))
    icons.sort()
    out = ["// Path data converted from Lucide icons (ISC licence, assets/icons/LUCIDE_LICENSE.txt).\n"
           "// Regenerate with tool/gen_icons.py; do not edit by hand.\n"
           "// Path data cannot be wrapped without changing it.\n"
           "// ignore_for_file: lines_longer_than_80_chars\n\n"
           "/// Stroked 24×24 icon outlines used by `NbIcon` (SPEC §9.5).\n"
           "enum NbIcons {\n"]
    for i, (n, orig, ds) in enumerate(icons):
        lst = ', '.join("'" + d + "'" for d in ds)
        end = ';' if i == len(icons) - 1 else ','
        out.append(f"  /// Lucide `{orig}`.\n  {n}([{lst}]){end}\n\n")
    out.append("  new(this.paths);\n\n"
               "  /// SVG path data in a 24×24 viewBox, drawn with a round stroke.\n"
               "  final List<String> paths;\n}\n")
    io.open('lib/src/atoms/nb_icons.dart', 'w', encoding='utf-8', newline='\n').write(''.join(out))


if __name__ == '__main__':
    main(sys.argv[1])
