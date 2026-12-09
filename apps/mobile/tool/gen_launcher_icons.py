"""Generate Android launcher + notification icons from brand/ (SPEC §10).

Replaces flutter_launcher_icons, which cannot resolve in the pub workspace
(cli_util ^0.4 vs melos 8) — ADR 0018 fallback "manual adaptive-icon XML".

Run from the repo root:  python apps/mobile/tool/gen_launcher_icons.py
Requires Pillow.
"""

from pathlib import Path
import shutil

from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
BRAND = ROOT / "brand" / "android"
RES = ROOT / "apps" / "mobile" / "android" / "app" / "src" / "main" / "res"

# density -> (legacy icon px, adaptive layer px = 108dp)
DENSITIES = {
    "mdpi": (48, 108),
    "hdpi": (72, 162),
    "xhdpi": (96, 216),
    "xxhdpi": (144, 324),
    "xxxhdpi": (192, 432),
}

ADAPTIVE_XML = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />
</adaptive-icon>
"""

COLORS_XML = """<?xml version="1.0" encoding="utf-8"?>
<resources>
    <!-- Adaptive launcher icon background (SPEC §10). -->
    <color name="ic_launcher_background">#FFFFFF</color>
    <!-- FCM default notification accent (SPEC §10). -->
    <color name="nb_notification_accent">#2455C5</color>
</resources>
"""


def resize(src: Path, size: int, dest: Path) -> None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    with Image.open(src) as img:
        img.convert("RGBA").resize((size, size), Image.Resampling.LANCZOS).save(
            dest, optimize=True
        )


def main() -> None:
    for density, (legacy, adaptive) in DENSITIES.items():
        mipmap = RES / f"mipmap-{density}"
        resize(BRAND / "app_icon_1024.png", legacy, mipmap / "ic_launcher.png")
        resize(
            BRAND / "adaptive_foreground_1024.png",
            adaptive,
            mipmap / "ic_launcher_foreground.png",
        )
        resize(
            BRAND / "adaptive_monochrome_1024.png",
            adaptive,
            mipmap / "ic_launcher_monochrome.png",
        )
        note = BRAND / "notification" / f"drawable-{density}" / "ic_stat_nearbae.png"
        dest = RES / f"drawable-{density}" / "ic_stat_nearbae.png"
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(note, dest)

    anydpi = RES / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    (anydpi / "ic_launcher.xml").write_text(ADAPTIVE_XML, encoding="utf-8")
    (RES / "values" / "colors.xml").write_text(COLORS_XML, encoding="utf-8")
    print("launcher + notification icons written to", RES)


if __name__ == "__main__":
    main()
