"""Compare the two reconstructions with the raster in the published Figure 6.

Usage: python3 verify_print.py paper.pdf points.csv
This is a reader for one known, hash-checked image, not a general PDF parser.
"""

import csv
import hashlib
import math
from pathlib import Path
import sys
import zlib

PAPER = "46bb2f03216447a6ca75d09647f74f2911dfddac2e6a35f06805e1ec1b78682a"
WIDTH, HEIGHT = 2067, 1443


def image(path):
    data = Path(path).read_bytes()
    if hashlib.sha256(data).hexdigest() != PAPER:
        raise ValueError("Different PDF. Check the edition and image layout.")
    # Object 216, page 2595. Flate stream with per-row PNG predictors.
    start = data.index(b"stream\n", data.index(b"/Width 2067\n/Height 1443\n")) + 7
    raw = zlib.decompress(data[start:start + 745551])
    stride = 3 * WIDTH + 1
    if len(raw) != stride * HEIGHT:
        raise ValueError("Unexpected image dimensions")
    rows = []
    prev = bytes(stride - 1)
    for i in range(0, len(raw), stride):
        f = raw[i]
        row = bytearray(raw[i+1:i+stride])
        for j in range(len(row)):
            left = row[j-3] if j >= 3 else 0
            up = prev[j]
            if f == 4:  # Paeth, with ties resolved left, up, then upper left.
                ul = prev[j-3] if j >= 3 else 0
                a, b, c = abs(up-ul), abs(left-ul), abs(left+up-2*ul)
                pred = left if a <= min(b, c) else (up if b <= c else ul)
            else:
                pred = (0, left, up, (left+up)//2)[f]
            row[j] = (row[j] + pred) & 255
        rows.append(row)
        prev = row
    return rows


def compare(rows, points):
    def pixel(x, y):
        return rows[y][3*x:3*x+3]

    def dark(x, y):
        return sum(pixel(x, y)) < 3 * 165

    # Independently check five tick centres per axis, labelled 1 to 10,000.
    xt = [x for x in range(WIDTH) if sum(dark(x, y) for y in range(1343, 1349)) >= 4]
    yt = [y for y in range(HEIGHT) if sum(dark(x, y) for x in range(158, 164)) >= 4]
    if xt != [237+394*i+j for i in range(5) for j in range(4)] or \
       yt != [137+293*i+j for i in range(5) for j in range(4)]:
        raise ValueError("Axis ticks do not match the calibration")

    def hits(x, y):
        patch = [pixel(i, j) for i in range(round(x)-5, round(x)+6)
                 for j in range(round(y)-5, round(y)+6)]
        chroma = [max(p)-min(p) for p in patch]
        return [sum(c > t for c in chroma) > len(patch)/2 for t in (10, 25, 50)]

    def locations(field):
        return [(238.5 + 394 * math.log10(float(p["dating"])),
                 1310.5 - 293 * math.log10(float(p[field]))) for p in points if p[field]]

    window, pair = locations("window"), locations("paired")
    if (len(window), len(pair)) != (3493, 2132):
        raise ValueError("Expected all Figure 6 positions")
    for name, proposed, rival in (("ranges", window, pair), ("pairs", pair, window)):
        # Exclude the legend and edges. Reject centres close to ANY rival point.
        separated = [hits(x, y) for x, y in proposed
                     if 180 < x < 2052 and 14 < y < 1327 and not (x >= 1550 and y >= 760)
                     and all((x-a)**2 + (y-b)**2 > 25**2 for a, b in rival)]
        found = [sum(z) for z in zip(*separated)]
        print(name, "separated", len(separated), "hits at thresholds 10, 25, 50", found)
        yield len(separated), found


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("Usage: python3 verify_print.py paper.pdf points.csv")
    with open(sys.argv[2], encoding="utf-8", newline="") as source:
        result = list(compare(image(sys.argv[1]), list(csv.DictReader(source))))
    if result != [(67, [65, 62, 49]), (158, [1, 1, 0])]:
        sys.exit("Unexpected counts. Inspect the input points and print.")
