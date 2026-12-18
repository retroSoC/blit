# SPDX-License-Identifier: MIT
"""An independent, MSB-first monochrome framebuffer for desktop experiments."""
import argparse
import json
import time
from pathlib import Path

W, H = 48, 32
TIMELINE = (("happy", 600), ("blink", 100), ("happy", 400), ("curious", 900))


def render(mood):
    frame = bytearray(W * H // 8)

    def dot(x, y):
        if not (0 <= x < W and 0 <= y < H):
            raise ValueError((x, y))
        frame[y * (W // 8) + x // 8] |= 0x80 >> (x % 8)

    def mark(x, y, w=2, h=2):
        for j in range(y, y+h):
            for i in range(x, x+w):
                dot(i, j)

    for side in (0, 1):
        cx = 11 + 25*side
        if mood == "blink":
            mark(cx-4, 13, 9)
        elif mood == "happy":
            for i in range(-4, 5):
                mark(cx+i, 10+abs(i), 1, 3)
        elif mood == "curious":
            mark(cx-2, 8+side*4, 4, 7)
            mark(cx-4, 4+side*4, 8)
        else:
            raise ValueError(mood)
        for x in (-3, 0, 3):
            mark(cx+x, 18, 1, 3)
    if mood == "curious":
        mark(22, 21, 5)
        mark(21, 22, 2, 4)
        mark(26, 22, 2, 4)
        mark(22, 25, 5)
    else:
        for x in range(-6, 7):
            mark(24+x, 25 - (x*x)//9, 1, 2)
    return bytes(frame)


def rows(frame):
    return [format(b, "08b") for b in frame]


def sequence():
    pictures = {}
    for name, _ in TIMELINE:
        bits = "".join(rows(render(name)))
        pictures[name] = [bits[i:i+W] for i in range(0, W*H, W)]
    return dict(width=W, height=H, frames=pictures, timeline=TIMELINE)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--play", action="store_true", help="Play one timed sequence in an ANSI terminal")
    parser.add_argument("--json", action="store_true")
    parser.add_argument("--pbm", type=Path, help="Folder for the three binary PBM images")
    args = parser.parse_args()
    demo = sequence()
    if args.pbm:
        args.pbm.mkdir(parents=True, exist_ok=True)
        for mood in demo["frames"]:
            pixels = bytes(b ^ 255 for b in render(mood))  # PBM uses 1 for black.
            (args.pbm / (mood+".pbm")).write_bytes(f"P4\n{W} {H}\n".encode() + pixels)
    if args.json:
        print(json.dumps(demo))
    else:
        for mood, ms in TIMELINE:
            if args.play:
                print("\033[2J\033[H", end="")
            print(f"{mood} / {ms} ms")
            for line in demo["frames"][mood]:
                print("".join("##" if bit == "1" else "  " for bit in line))
            if args.play:
                time.sleep(ms / 1000)
