"""Cut the TeamHub logo out of docs/brand/logo-source.webp (a mock-up on a dark
green gradient) into transparent PNGs under assets/brand/.

    python3 tool/extract_logo.py

Needs Pillow + numpy. The background is estimated per pixel with a smooth
2-D polynomial fitted to the border of each crop; alpha grows with the colour
distance from that estimate. The result is committed, so this only has to be
re-run when the source image changes.
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "docs/brand/logo-source.webp"
OUT = ROOT / "assets/brand"

# (left, top, right, bottom) in the 1146x912 source.
MARK_BOX = (405, 285, 745, 545)
LOCKUP_BOX = (330, 130, 820, 780)


def _poly_terms(x, y):
    return np.stack([np.ones_like(x), x, y, x * y, x * x, y * y], axis=-1)


def key_out(crop: Image.Image, lo: float, hi: float) -> Image.Image:
    a = np.asarray(crop.convert("RGB")).astype(np.float64)
    h, w, _ = a.shape
    yy, xx = np.mgrid[0:h, 0:w]
    xn, yn = xx / w, yy / h
    ring = np.zeros((h, w), bool)
    r = 6
    ring[:r, :] = ring[-r:, :] = ring[:, :r] = ring[:, -r:] = True
    terms = _poly_terms(xn, yn)
    bg = np.empty_like(a)
    for c in range(3):
        coef, *_ = np.linalg.lstsq(terms[ring], a[..., c][ring], rcond=None)
        bg[..., c] = terms @ coef
    dist = np.sqrt(((a - bg) ** 2).sum(-1))
    alpha = np.clip((dist - lo) / (hi - lo), 0, 1)
    alpha = alpha * alpha * (3 - 2 * alpha)  # smoothstep
    # Un-premultiply: colour = (pixel - (1-alpha)*bg) / alpha
    al = alpha[..., None]
    col = np.where(al > 0.02, (a - (1 - al) * bg) / np.maximum(al, 0.02), a)
    col = np.clip(col, 0, 255)
    rgba = np.dstack([col, alpha * 255]).astype(np.uint8)
    return Image.fromarray(rgba, "RGBA")


def trim(img: Image.Image, pad: int = 0) -> Image.Image:
    bbox = img.getchannel("A").point(lambda v: 255 if v > 24 else 0).getbbox()
    img = img.crop(bbox)
    if pad:
        out = Image.new("RGBA", (img.width + 2 * pad, img.height + 2 * pad))
        out.paste(img, (pad, pad))
        return out
    return img


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    src = Image.open(SRC).convert("RGB")
    mark = trim(key_out(src.crop(MARK_BOX), 22, 46))
    lockup = trim(key_out(src.crop(LOCKUP_BOX), 22, 46))
    for name, img in (("logo_mark", mark), ("logo_lockup", lockup)):
        big = img.resize((img.width * 2, img.height * 2), Image.LANCZOS)
        big.save(OUT / f"{name}.png", optimize=True)
        print(name, big.size)


if __name__ == "__main__":
    main()
