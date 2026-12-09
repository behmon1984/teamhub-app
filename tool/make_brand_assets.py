"""Generate launcher icons, splash images and web icons from assets/brand/.

    python3 tool/make_brand_assets.py

Run tool/extract_logo.py first when the source logo changes. Needs Pillow.
Outputs are committed.
"""
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
BRAND = ROOT / "assets/brand"
RES = ROOT / "android/app/src/main/res"
WEB = ROOT / "web"

BG_CENTER = (23, 66, 54)   # #174236
BG_EDGE = (7, 26, 20)      # #071A14
BG_FLAT = "#0D2B22"        # splash / theme-colour (mid of the gradient)

DENSITY = {"mdpi": 1.0, "hdpi": 1.5, "xhdpi": 2.0, "xxhdpi": 3.0, "xxxhdpi": 4.0}


def gradient(size: int) -> Image.Image:
    y, x = np.mgrid[0:size, 0:size].astype(np.float64)
    c = (size - 1) / 2
    t = np.clip(np.sqrt((x - c) ** 2 + (y - c) ** 2) / (size * 0.72), 0, 1)[..., None]
    rgb = np.array(BG_CENTER) * (1 - t) + np.array(BG_EDGE) * t
    return Image.fromarray(rgb.astype(np.uint8), "RGB").convert("RGBA")


def fit(img: Image.Image, width: int) -> Image.Image:
    h = round(img.height * width / img.width)
    return img.resize((width, h), Image.LANCZOS)


def mark_on(canvas: Image.Image, mark: Image.Image, frac: float) -> Image.Image:
    m = fit(mark, round(canvas.width * frac))
    out = canvas.copy()
    out.alpha_composite(m, ((canvas.width - m.width) // 2, (canvas.height - m.height) // 2))
    return out


def transparent(size: int) -> Image.Image:
    return Image.new("RGBA", (size, size), (0, 0, 0, 0))


def save(img: Image.Image, path: Path, size: int | None = None) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    if size and img.width != size:
        img = img.resize((size, size), Image.LANCZOS)
    img.save(path, optimize=True)


def main() -> None:
    mark = Image.open(BRAND / "logo_mark.png").convert("RGBA")
    lockup = Image.open(BRAND / "logo_lockup.png").convert("RGBA")
    master_bg = gradient(1024)

    # Full-bleed icon (legacy launcher + web "any").
    full = mark_on(master_bg, mark, 0.62)
    # Maskable web icon: content inside the central 80% circle.
    maskable = mark_on(master_bg, mark, 0.50)

    for d, k in DENSITY.items():
        save(full, RES / f"mipmap-{d}/ic_launcher.png", round(48 * k))
        fg_px = round(108 * k)
        # Adaptive layers are 108dp; the visible circle is the central 72dp.
        save(mark_on(transparent(1024), mark, 0.54), RES / f"mipmap-{d}/ic_launcher_foreground.png", fg_px)
        save(master_bg, RES / f"mipmap-{d}/ic_launcher_background.png", fg_px)
        # Themed (monochrome) icon: alpha only, drawn flat white.
        flat = mark_on(transparent(1024), mark, 0.54)
        r, g, b, a = flat.split()
        white = Image.merge("RGBA", (a.point(lambda _: 255),) * 3 + (a,))
        save(white, RES / f"mipmap-{d}/ic_launcher_monochrome.png", fg_px)
        # Native splash: the full lockup, 150dp tall.
        h = round(150 * k)
        w = round(lockup.width * h / lockup.height)
        save(lockup.resize((w, h), Image.LANCZOS), RES / f"drawable-{d}/splash_logo.png")

    save(full, WEB / "icons/Icon-512.png", 512)
    save(full, WEB / "icons/Icon-192.png", 192)
    save(maskable, WEB / "icons/Icon-maskable-512.png", 512)
    save(maskable, WEB / "icons/Icon-maskable-192.png", 192)
    save(full, WEB / "favicon.png", 64)
    h = 360
    save(lockup.resize((round(lockup.width * h / lockup.height), h), Image.LANCZOS), WEB / "icons/logo-lockup.png")
    # Master (not shipped): handy for the store listing.
    save(full, ROOT / "docs/brand/app-icon-1024.png")
    print("ok", BG_FLAT)


if __name__ == "__main__":
    main()
