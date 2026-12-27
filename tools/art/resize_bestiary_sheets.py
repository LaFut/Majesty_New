#!/usr/bin/env python3
"""Готовит игровые листы 4×8 для новых монстров из GK_Arts_Reserv: T1–T7 64px, T8–T10 96px.

Читает data/bestiary/monsters/*.json и art/generated/.../sliced/<id>/<id>_sheet.png,
пишет assets/sprites/enemies/<id>/ (+ manifest.json), сохраняя прозрачность и пропорции кадра.
"""
from __future__ import annotations
import json
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
BESTIARY = ROOT / "data" / "bestiary"
SRC = ROOT / "art" / "generated" / "incoming_gk_arts_reserv" / "sliced"
DST = ROOT / "assets" / "sprites" / "enemies"
COLS, ROWS = 4, 8
ROWS_NAMES = ["idle", "move", "run", "attack", "shot", "sniff", "flee", "rest"]
COLS_NAMES = ["down", "left", "right", "up"]


def fit_cell(cell: Image.Image, size: int) -> Image.Image:
    """Вписать непустой bbox кадра в клетку size×size, низ по pivot 0.89, без растяжения."""
    cell = cell.convert("RGBA")
    bbox = cell.getbbox()
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    if bbox is None:
        return out
    sprite = cell.crop(bbox)
    pad = max(2, size // 16)
    max_w = size - pad * 2
    max_h = size - pad * 2
    scale = min(max_w / sprite.width, max_h / sprite.height)
    nw = max(1, int(round(sprite.width * scale)))
    nh = max(1, int(round(sprite.height * scale)))
    resized = sprite.resize((nw, nh), Image.Resampling.LANCZOS)
    x = (size - nw) // 2
    ground_y = int(round(size * 0.94))
    y = max(pad, ground_y - nh)
    out.alpha_composite(resized, (x, y))
    return out


def main() -> None:
    manifest_path = ROOT / "assets" / "sprites" / "manifest.json"
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    entries = manifest.setdefault("characters", {})
    made = 0
    for path in sorted((BESTIARY / "monsters").glob("enemy_*.json")):
        card = json.loads(path.read_text(encoding="utf-8"))
        if card["status"] != "ready":
            continue
        cid = card["id"]
        size = int(card["assets"]["cell_px_game"])
        src_sheet = SRC / cid / f"{cid}_sheet.png"
        if not src_sheet.exists():
            raise SystemExit(f"missing source sheet: {src_sheet}")
        src = Image.open(src_sheet).convert("RGBA")
        cw, ch = src.width // COLS, src.height // ROWS
        out = Image.new("RGBA", (cw and size * COLS or size * COLS, size * ROWS), (0, 0, 0, 0))
        out = Image.new("RGBA", (size * COLS, size * ROWS), (0, 0, 0, 0))
        for r in range(ROWS):
            for c in range(COLS):
                cell = src.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch))
                out.alpha_composite(fit_cell(cell, size), (c * size, r * size))
        dst_dir = DST / cid
        dst_dir.mkdir(parents=True, exist_ok=True)
        sheet_name = f"{cid}_sheet.png"
        out.save(dst_dir / sheet_name)
        preview = out.copy()
        preview.thumbnail((256, 512), Image.Resampling.LANCZOS)
        preview.save(dst_dir / f"{cid}_preview.png")
        meta = {
            "name": cid,
            "category": "enemies",
            "style": "AI-generated (GK_Arts_Reserv, нативный лист адаптирован под клетку %d)" % size,
            "cell": [size, size],
            "columns": COLS_NAMES,
            "rows": ROWS_NAMES,
            "grid": [COLS, ROWS],
            "pivot": "bottom-center",
            "pivot_ratio": [0.5, 0.89],
            "transparent": True,
            "order": "row-major, column = facing, row = action",
            "source": f"art/generated/incoming_gk_arts_reserv/sliced/{cid}/{cid}_sheet.png",
            "notes": "Сгенерировано tools/art/resize_bestiary_sheets.py из нативного листа 4×8.",
        }
        (dst_dir / f"{cid}_sheet.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        entries[cid] = {
            "category": "enemies",
            "dir": f"enemies/{cid}",
            "sheet": f"enemies/{cid}/{cid}_sheet.png",
            "meta": f"enemies/{cid}/{cid}_sheet.json",
            "preview": f"enemies/{cid}/{cid}_preview.png",
            "grid": [COLS, ROWS],
            "cell": [size, size],
            "columns": COLS_NAMES,
            "rows": ROWS_NAMES,
            "source": meta["source"],
            "style": meta["style"],
        }
        made += 1
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"prepared {made} enemy sheets; manifest characters={len(entries)}")


if __name__ == "__main__":
    main()
