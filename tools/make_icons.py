#!/usr/bin/env python3
"""Render the Busy Bee launcher icons from the SVG logo.

Usage (from the project root):
    python3 -m venv .venv-tools && .venv-tools/bin/pip install cairosvg
    .venv-tools/bin/python tools/make_icons.py

Writes:
  * Android legacy icons (mipmap-*/ic_launcher.png, round disc)
  * Android adaptive icon (green background + bee foreground, API 26+)
  * iOS AppIcon set (square, no transparency), so the iOS build is ready later
"""
from __future__ import annotations

import io
import json
import re
from pathlib import Path

import cairosvg

ROOT = Path(__file__).resolve().parent.parent
LOGO = ROOT / "assets/logo/bee.svg"
FOREGROUND = ROOT / "assets/logo/bee_foreground.svg"
RES = ROOT / "android/app/src/main/res"
IOS_SET = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
GREEN = "#7CB342"

DENSITIES = {"mdpi": 1.0, "hdpi": 1.5, "xhdpi": 2.0, "xxhdpi": 3.0, "xxxhdpi": 4.0}


def render(svg: str, size: int) -> bytes:
    return cairosvg.svg2png(bytestring=svg.encode(), output_width=size, output_height=size)


def inner(svg: str) -> str:
    return svg.split(">", 1)[1].rsplit("</svg>", 1)[0]


def foreground_svg(scale: float) -> str:
    """Bee centred in a 512 box, scaled to fit the adaptive icon safe zone."""
    body = inner(FOREGROUND.read_text())
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">'
        f'<g transform="translate(256 256) scale({scale}) translate(-262 -250)">{body}</g></svg>'
    )


def square_svg() -> str:
    """Full-bleed green square with the bee, for iOS (the OS applies its own mask)."""
    body = inner(FOREGROUND.read_text())
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">'
        f'<rect width="512" height="512" fill="{GREEN}"/>'
        f'<g transform="translate(256 256) scale(0.8) translate(-262 -250)">{body}</g></svg>'
    )


def main() -> None:
    logo = LOGO.read_text()
    fg = foreground_svg(0.58)  # 66/108 safe zone, with a little margin

    for name, factor in DENSITIES.items():
        folder = RES / f"mipmap-{name}"
        folder.mkdir(parents=True, exist_ok=True)
        (folder / "ic_launcher.png").write_bytes(render(logo, round(48 * factor)))
        (folder / "ic_launcher_foreground.png").write_bytes(render(fg, round(108 * factor)))

    anydpi = RES / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    (anydpi / "ic_launcher.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
        "</adaptive-icon>\n"
    )
    values = RES / "values"
    values.mkdir(parents=True, exist_ok=True)
    (values / "ic_launcher_background.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        f'    <color name="ic_launcher_background">{GREEN}</color>\n</resources>\n'
    )

    # iOS: render every size listed in Contents.json, without an alpha channel look.
    contents = IOS_SET / "Contents.json"
    if contents.exists():
        square = square_svg()
        for image in json.loads(contents.read_text())["images"]:
            filename = image.get("filename")
            if not filename:
                continue
            points = float(re.match(r"([\d.]+)x", image["size"]).group(1))
            scale = int(image["scale"].rstrip("x"))
            (IOS_SET / filename).write_bytes(render(square, round(points * scale)))

    print("Icons written.")


if __name__ == "__main__":
    main()
