#!/usr/bin/env python3
"""Re-slice GK_Arts_Reserv assets at native resolution with adaptive grid detection.

Source: art/generated/incoming_gk_arts_reserv/clean/<uuid>.png (RGBA, transparent background,
1024x1024). Originals had irregular grids (4x6/4x8/6x6/6x7/6x8/8x8, non-uniform cell spacing),
so we detect actual sprite cell centers via 1-D k-means over opaque pixel coordinates and cut
between cells at the minimal-coverage boundary. No downscaling: cells are saved at native
source resolution; the sheet is a uniform grid of cropped cells (bottom-center aligned).
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
BASE = ROOT / "art/generated/incoming_gk_arts_reserv"
CLEAN = BASE / "clean"
SLICED = BASE / "sliced"

CANON_MONSTER_ROWS = ["idle", "move", "run", "attack", "shot", "sniff", "flee", "rest"]
CANON_COLS = ["down", "left", "right", "up"]
MAX_PREVIEW_SIDE = 1024
PAD = 8
ALPHA_THR = 20


def kmeans1d(vals: np.ndarray, k: int, iters: int = 40) -> np.ndarray:
    vals = vals.astype(np.float32)
    qs = np.quantile(vals, (np.arange(k) + 0.5) / k)
    ctr = np.sort(qs.astype(np.float32))
    for _ in range(iters):
        if k == 1:
            break
        bounds = (ctr[:-1] + ctr[1:]) / 2.0
        idx = np.searchsorted(bounds, vals)
        new = np.array([
            vals[idx == j].mean() if (idx == j).any() else ctr[j]
            for j in range(k)
        ], dtype=np.float32)
        new = np.sort(new)
        if np.allclose(new, ctr, atol=0.25):
            ctr = new
            break
        ctr = new
    return ctr


def find_boundaries(profile: np.ndarray, centers: np.ndarray) -> list[int]:
    """Boundaries between adjacent cluster centers: minimum of projection in the gap."""
    h = len(profile)
    bounds = [0]
    for i in range(len(centers) - 1):
        a = int(math.floor(centers[i]))
        b = int(math.ceil(centers[i + 1]))
        a = max(0, a)
        b = min(h, b)
        if b <= a:
            bounds.append(max(1, min(h - 1, int(round((centers[i] + centers[i + 1]) / 2)))))
            continue
        seg = profile[a:b]
        # pick minimum; among ties prefer the middle of the largest zero/near-zero run
        mn = seg.min()
        idxs = np.where(seg <= mn + max(1.0, 0.02 * float(seg.max() or 1.0)))[0] + a
        # choose the index closest to the middle of the tie run nearest the midpoint
        mid = (a + b) / 2.0
        best = min(idxs.tolist(), key=lambda x: abs(x - mid))
        bounds.append(int(best))
    bounds.append(h)
    return bounds


def matte_from_raw(raw_path: Path, kind: str = "monster") -> np.ndarray:
    """Remove baked checkerboard / solid-gray background (and grid lines on human sheets).

    Background squares are neutral light grays (white ~248 and gray ~150-200). Monster sheets
    have one connected checkerboard field reaching the border; human 4x4 sheets have a solid
    gray background enclosed by dark grid lines, so additionally drop enclosed cell backgrounds
    and the dark grid-line component.
    """
    rgb = np.array(Image.open(raw_path).convert("RGB")).astype(np.int16)
    mx = rgb.max(axis=2)
    mn = rgb.min(axis=2)
    bg_like = ((mx - mn) <= 20) & (mx >= 115)
    num, labels, stats, _ = cv2.connectedComponentsWithStats(bg_like.astype(np.uint8), 4)
    h, w = bg_like.shape
    border = np.concatenate([labels[0, :], labels[-1, :], labels[:, 0], labels[:, -1]])
    border_labels = set(int(v) for v in np.unique(border) if int(v) != 0)
    bg = np.isin(labels, list(border_labels))
    if kind == "human":
        border_px = np.concatenate([rgb[0, :, :], rgb[-1, :, :], rgb[:, 0, :], rgb[:, -1, :]], axis=0)
        bg_col = np.median(border_px, axis=0)
        for i in range(1, num):
            if i in border_labels:
                continue
            area = int(stats[i, cv2.CC_STAT_AREA])
            if area < 250:
                continue
            m = labels == i
            mean_col = rgb[m].mean(axis=0)
            if float(np.abs(mean_col - bg_col).max()) <= 18.0:
                bg |= m
    alpha = np.where(bg, 0, 255).astype(np.uint8)
    if kind == "human":
        # dark grid lines: thin/wide or thin/tall components spanning the sheet, plus border frame
        n2, lab2, st2, _ = cv2.connectedComponentsWithStats((alpha > 0).astype(np.uint8), 8)
        for i in range(1, n2):
            x, y, cw, ch, area = st2[i]
            bbox_area = max(1, int(cw) * int(ch))
            fill = float(area) / float(bbox_area)
            spans = (cw >= int(w * 0.9) and ch >= int(h * 0.9))
            if spans and fill < 0.10:
                alpha[lab2 == i] = 0
            elif (cw >= w - 6 and ch <= 8) or (ch >= h - 6 and cw <= 8):
                alpha[lab2 == i] = 0
    rgba = np.dstack([rgb.astype(np.uint8), alpha])
    return rgba


def clean_alpha(img: np.ndarray, min_area: int = 14, drop_border_components: bool = True) -> np.ndarray:
    """Drop tiny matte specks and (for sprite sheets) baked background/scenery props touching borders."""
    a = (img[:, :, 3] > ALPHA_THR).astype(np.uint8)
    h, w = a.shape
    n, labels, stats, _ = cv2.connectedComponentsWithStats(a, 8)
    keep = np.zeros_like(a)
    for i in range(1, n):
        x, y, cw, ch, area = stats[i]
        if int(area) < min_area:
            continue
        if drop_border_components and (x <= 2 or y <= 2 or x + cw >= w - 2 or y + ch >= h - 2):
            # Background scenery (grass, bushes, ground) touching the sheet border is not part of a sprite cell.
            continue
        keep[labels == i] = 1
    out = img.copy()
    out[keep == 0, 3] = 0
    return out


def _interior_mask(alpha: np.ndarray, drop_components: bool = True) -> np.ndarray:
    """Mask of sprite components, optionally excluding border-touching scenery/props."""
    if not drop_components:
        return alpha
    h, w = alpha.shape
    n, labels, stats, _ = cv2.connectedComponentsWithStats(alpha, 8)
    keep = np.zeros_like(alpha)
    for i in range(1, n):
        x, y, cw, ch, area = stats[i]
        if int(area) < 14:
            continue
        if x <= 2 or y <= 2 or x + cw >= w - 2 or y + ch >= h - 2:
            continue
        keep[labels == i] = 1
    return keep


def detect_grid(img: np.ndarray, cols: int, rows: int):
    """Return cell boxes (r, c) -> (x0, y0, x1, y1) based on pixel-coordinate clusters."""
    alpha = (img[:, :, 3] > ALPHA_THR).astype(np.uint8)
    # Sprite centers/boundaries are computed from interior components only: baked props
    # touching the sheet border (grass, bushes) must not shift a column/row cluster.
    core = _interior_mask(alpha, drop_components=(cols > 1 or rows > 1))
    ys, xs = np.where(core > 0)
    if len(xs) < 50:
        ys, xs = np.where(alpha > 0)
    if len(xs) == 0:
        return {}, np.zeros(cols), np.zeros(rows)
    # deterministic subsample for speed
    step = max(1, len(xs) // 30000)
    xs_s = xs[::step].astype(np.float32)
    ys_s = ys[::step].astype(np.float32)
    xc = kmeans1d(xs_s, cols)
    yc = kmeans1d(ys_s, rows)
    col_prof = core.sum(axis=0)
    row_prof = core.sum(axis=1)
    xb = find_boundaries(col_prof, xc)
    yb = find_boundaries(row_prof, yc)
    cells = {}
    for r in range(rows):
        for c in range(cols):
            cells[(r, c)] = (xb[c], yb[r], xb[c + 1], yb[r + 1])
    return cells, xc, yc


def drop_border_components(img: np.ndarray) -> np.ndarray:
    """Zero out components that touch the image border (baked scenery/props, not sprite cells)."""
    alpha = (img[:, :, 3] > ALPHA_THR).astype(np.uint8)
    h, w = alpha.shape
    n, labels, stats, _ = cv2.connectedComponentsWithStats(alpha, 8)
    out = img.copy()
    for i in range(1, n):
        x, y, cw, ch, area = stats[i]
        if int(area) < 14:
            out[labels == i, 3] = 0
            continue
        if x <= 2 or y <= 2 or x + cw >= w - 2 or y + ch >= h - 2:
            out[labels == i, 3] = 0
    return out


def crop_cell(img: np.ndarray, box) -> Image.Image | None:
    x0, y0, x1, y1 = box
    sub = img[y0:y1, x0:x1]
    a = sub[:, :, 3] > ALPHA_THR
    ys, xs = np.where(a)
    if len(xs) == 0:
        return None
    bx0, bx1 = int(xs.min()), int(xs.max()) + 1
    by0, by1 = int(ys.min()), int(ys.max()) + 1
    # keep a 1px transparent margin around the crop (alpha 0 pixels are already transparent)
    canvas = np.zeros((by1 - by0 + 2, bx1 - bx0 + 2, 4), dtype=np.uint8)
    canvas[1:-1, 1:-1] = sub[by0:by1, bx0:bx1]
    return Image.fromarray(canvas, "RGBA")


def make_sheet(cells: dict, mapped: dict, pad: int = PAD) -> tuple[Image.Image | None, tuple[int, int]]:
    """mapped: (out_r, out_c) -> PIL cell. Returns sheet and (cell_w, cell_h)."""
    imgs = [im for im in mapped.values() if im is not None]
    if not imgs:
        return None, (0, 0)
    max_w = max(im.width for im in imgs)
    max_h = max(im.height for im in imgs)
    cw = max_w + pad * 2
    ch = max_h + pad * 2
    rows = max(r for r, _ in mapped.keys()) + 1
    cols = max(c for _, c in mapped.keys()) + 1
    sheet = Image.new("RGBA", (cols * cw, rows * ch), (0, 0, 0, 0))
    for (r, c), im in mapped.items():
        if im is None:
            continue
        # horizontal center on the cell, bottom aligned to the ground line (bottom-center pivot)
        ox = c * cw + (cw - im.width) // 2
        oy = r * ch + (ch - pad - im.height)
        sheet.alpha_composite(im, (max(0, ox), max(0, oy)))
    return sheet, (cw, ch)


def preview_image(sheet: Image.Image) -> Image.Image:
    w, h = sheet.size
    scale = min(1.0, float(MAX_PREVIEW_SIDE) / float(max(w, h)))
    if scale >= 0.999:
        return sheet
    nw = max(1, int(round(w * scale)))
    nh = max(1, int(round(h * scale)))
    return sheet.resize((nw, nh), Image.Resampling.LANCZOS)


def process_asset(meta: dict) -> dict:
    asset_id = str(meta["id"])
    kind = str(meta.get("kind", "monster"))
    src_file = str(meta["source_file"])
    raw_path = BASE / "raw" / src_file
    if not raw_path.exists():
        raise FileNotFoundError(raw_path)
    # Always rebuild the matte from the raw original: the old clean/ pass left checkerboard
    # remnants on some sources (e.g. enemy_shadow_archer).
    img = clean_alpha(matte_from_raw(raw_path, kind=kind), drop_border_components=False)
    CLEAN.mkdir(parents=True, exist_ok=True)
    Image.fromarray(img, "RGBA").save(CLEAN / src_file)
    out_dir = SLICED / asset_id
    out_dir.mkdir(parents=True, exist_ok=True)
    for old in out_dir.glob("cell_r*_c*.png"):
        old.unlink()
    for name in (f"{asset_id}_sheet.png", f"{asset_id}_preview.png", f"{asset_id}.png"):
        p = out_dir / name
        if p.exists():
            p.unlink()

    sg = meta.get("source_grid") or {"cols": 1, "rows": 1}
    src_cols = max(1, int(sg.get("cols", 1)))
    src_rows = max(1, int(sg.get("rows", 1)))
    if kind == "human" and src_cols == 4 and src_rows == 4:
        # Human sheets have an explicit uniform 4x4 grid in the source image.
        hh, ww = img.shape[:2]
        cells = {}
        xc = np.array([(c + 0.5) * ww / 4.0 for c in range(4)], dtype=np.float32)
        yc = np.array([(r + 0.5) * hh / 4.0 for r in range(4)], dtype=np.float32)
        inset = 4  # skip residual grid-line pixels on cell borders
        for r in range(4):
            for c in range(4):
                cells[(r, c)] = (int(round(c * ww / 4.0)) + inset, int(round(r * hh / 4.0)) + inset,
                                 int(round((c + 1) * ww / 4.0)) - inset, int(round((r + 1) * hh / 4.0)) - inset)
    else:
        cells, xc, yc = detect_grid(img, src_cols, src_rows)
    crop_img = img
    new_meta = dict(meta)
    new_meta["source_grid"] = {"cols": src_cols, "rows": src_rows}
    new_meta["source_cell_centers"] = {
        "x": [round(float(v), 1) for v in xc],
        "y": [round(float(v), 1) for v in yc],
    }

    if kind in ("monster", "human"):
        canon_rows = 8 if kind == "monster" else 4
        out_cols = min(4, src_cols)
        out_rows = min(canon_rows, src_rows)
        mapped = {}
        for r in range(out_rows):
            for c in range(out_cols):
                mapped[(r, c)] = crop_cell(crop_img, cells[(r, c)])
        # keep canonical grid size (4 x canon_rows): empty rows stay transparent
        sheet, (cw, ch) = make_sheet(cells, mapped)
        if sheet is not None and kind == "monster":
            # pad empty canonical rows (when source has fewer than 8 rows)
            if sheet.height < canon_rows * ch:
                full = Image.new("RGBA", (sheet.width, canon_rows * ch), (0, 0, 0, 0))
                full.alpha_composite(sheet, (0, 0))
                sheet = full
        if sheet is None:
            raise RuntimeError(f"no cells detected for {asset_id}")
        if out_cols < 4:
            full = Image.new("RGBA", (4 * cw, sheet.height), (0, 0, 0, 0))
            full.alpha_composite(sheet, (0, 0))
            sheet = full
        sheet.save(out_dir / f"{asset_id}_sheet.png")
        prev = preview_image(sheet)
        prev.save(out_dir / f"{asset_id}_preview.png")
        # per-cell frames: exact crops of the sheet cells
        for r in range(canon_rows):
            for c in range(4):
                cell = sheet.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch))
                cell.save(out_dir / f"cell_r{r}_c{c}.png")
        new_meta["cell_size"] = [int(cw), int(ch)]
        new_meta["scale"] = 1.0
        new_meta["native_resolution"] = True
        new_meta["mapped_columns"] = out_cols
        new_meta["mapped_rows"] = out_rows
        new_meta["canonical_grid"] = {
            "cols": 4,
            "rows": canon_rows,
        }
        if kind == "monster":
            new_meta["canonical_grid"]["rows"] = CANON_MONSTER_ROWS
            new_meta["canonical_grid"]["columns"] = CANON_COLS
        new_meta["sheet"] = f"{asset_id}_sheet.png"
        new_meta["preview"] = f"{asset_id}_preview.png"
        new_meta.pop("cell_final", None)
    else:
        # 1x1 icons/scenes: native-resolution tight crop of the whole image
        box = cells[(0, 0)]
        im = crop_cell(img, box)
        if im is None:
            raise RuntimeError(f"empty asset {asset_id}")
        im.save(out_dir / f"{asset_id}.png")
        im.save(out_dir / "cell_r0_c0.png")
        new_meta["cell_size"] = [int(im.width), int(im.height)]
        new_meta["scale"] = 1.0
        new_meta["native_resolution"] = True
        new_meta["sheet"] = f"{asset_id}.png"
        new_meta["preview"] = f"{asset_id}.png"
        new_meta.pop("cell_final", None)
    new_meta["slicer"] = "tools/art/slice_gk_arts_reserv.py"
    (out_dir / "meta.json").write_text(json.dumps(new_meta, ensure_ascii=False, indent=2) + "\n")
    return new_meta


def main() -> int:
    only = set(sys.argv[1:])
    metas = []
    for mf in sorted(SLICED.glob("*/meta.json")):
        meta = json.loads(mf.read_text())
        if only and str(meta.get("id")) not in only:
            continue
        metas.append(meta)
    manifest = []
    for meta in metas:
        out = process_asset(meta)
        manifest.append({
            "id": out["id"],
            "source_key": out.get("source_key", ""),
            "source_file": out.get("source_file", ""),
            "kind": out.get("kind", ""),
            "verdict": out.get("verdict", ""),
            "biome_tier": out.get("biome_tier", 0),
            "source_grid": out["source_grid"],
            "canonical_grid": out.get("canonical_grid", out["source_grid"]),
            "cell_size": out["cell_size"],
            "scale": out["scale"],
            "native_resolution": True,
            "sheet": out["sheet"],
            "preview": out["preview"],
        })
        print(f"OK {out['id']:32s} grid {out['source_grid']['cols']}x{out['source_grid']['rows']} cell {out['cell_size']}")
    if not only:
        (BASE / "sliced_manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=1) + "\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
