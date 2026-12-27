#!/usr/bin/env python3
"""Генератор вики бестиария из data/bestiary.

Создаёт:
  docs/wiki/Bestiary.md              — выбор биома
  docs/wiki/Bestiary-<biome>.md      — список монстров биома, sorted by tier
  docs/wiki/Bestiary-all.md          — все монстры по tier
  docs/wiki/bestiary/<id>.md         — карточка монстра (описание, параметры, ассет, промпт)
"""
from __future__ import annotations

import json
import math
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BESTIARY = ROOT / "data" / "bestiary"
WIKI = ROOT / "docs" / "wiki"
CARDS_DIR = WIKI / "bestiary"

ACTIVE_BIOMES = {"meadow", "dark_forest", "bog", "rocky_ridge", "old_road", "rock_cliff"}
BIOME_ID_TO_PAGE = {}

ROLE_LABELS = {
    "filler": "филлер",
    "ranged": "дальний бой",
    "neutral_charger": "нейтральный таран",
    "skirmisher": "застрельщик",
    "brute": "брут",
    "ranged_skirmisher": "дальний застрельщик",
    "ranged_contoller": "дальний контроллер",
    "ranged_controller": "дальний контроллер",
    "ambusher": "засадник",
    "controller": "контроллер",
    "grappler": "хвататель",
    "tank": "танк",
    "controller_tank": "контроллер-танк",
    "heavy_infantry": "тяжёлая пехота",
    "caster": "кастер",
    "regen_tank": "регенерирующий танк",
    "elite_boss": "элитный босс",
    "siege_boss": "осадный босс",
    "boss": "босс",
    "apex_boss": "апекс-босс",
}

STATUS_LABELS = {
    "anchor": "якорь (в игре)",
    "ready": "готов (не внедрён)",
    "stub": "заготовка",
}

ASSET_LABELS = {
    "existing": "существующий",
    "accepted": "принят",
    "needs_work": "доработать",
}


def load_cards() -> list[dict]:
    cards = []
    for path in sorted((BESTIARY / "monsters").glob("*.json")):
        cards.append(json.loads(path.read_text(encoding="utf-8")))
    return cards


def load_biomes() -> list[dict]:
    return json.loads((BESTIARY / "biomes.json").read_text(encoding="utf-8"))["biomes"]


def derive_level1(stats: dict) -> dict:
    hp = stats["base_hp"] + stats["strength"]
    dmg = stats["base_dmg"] + math.floor(stats["strength"] / 2)
    spd = stats["base_speed"] + stats["agility"]
    cd = stats["base_cooldown"] - 0.02 * stats["agility"]
    return {"hp": hp, "dmg": dmg, "spd": spd, "cd": round(max(0.3, cd), 2)}


def parse_new_prompts() -> dict[str, dict]:
    text = (WIKI / "MonsterRosterPrompts.md").read_text(encoding="utf-8")
    result: dict[str, dict] = {}
    matches = list(re.finditer(r'<a id="([a-z0-9_]+)"></a>\s*\n#### ([^\n]+)', text))
    for i, m in enumerate(matches):
        start = m.start()
        end = matches[i + 1].start() if i + 1 < len(matches) else len(text)
        block = text[start:end]
        code = re.search(r"```text\s*\n(.*?)\n```", block, re.S)
        quote = re.search(r"^> (.+)$", block, re.M)
        result[m.group(1)] = {
            "anchor": m.group(1),
            "heading": m.group(2).strip(),
            "role_line": quote.group(1).strip() if quote else "",
            "text": code.group(1).strip() if code else "",
            "source": "docs/wiki/MonsterRosterPrompts.md",
        }
    return result


def parse_anchor_prompt(path: Path) -> dict:
    text = path.read_text(encoding="utf-8")
    m = re.search(r"```text\s*\n(.*?)\n```", text, re.S)
    heading = ""
    for line in text.splitlines():
        if line.startswith("# "):
            heading = line[2:].strip()
            break
    return {
        "anchor": "",
        "heading": heading,
        "role_line": "",
        "text": m.group(1).strip() if m else "",
        "source": str(path.relative_to(ROOT)),
    }


def prompt_for(card: dict, new_prompts: dict[str, dict]) -> dict:
    prompt = card.get("prompt", {})
    anchor = prompt.get("anchor", "")
    if anchor:
        return new_prompts.get(anchor, {"anchor": anchor, "heading": "", "role_line": "", "text": "", "source": prompt.get("file", "")})
    path = ROOT / prompt.get("file", "")
    if path.exists():
        return parse_anchor_prompt(path)
    return {"anchor": "", "heading": "", "role_line": "", "text": "", "source": prompt.get("file", "")}


def card_link_from_wiki(card_id: str) -> str:
    return f"bestiary/{card_id}.md"


def card_link_from_card(card_id: str) -> str:
    return f"{card_id}.md"


def biome_page(biome_id: str) -> str:
    return f"Bestiary-{biome_id}.md"


def status_badge(card: dict) -> str:
    if card["status"] == "anchor":
        return "якорь"
    return "готов" if card["asset_status"] == "accepted" else "доработать"


def cards_for_biome(cards: list[dict], biome_id: str) -> list[dict]:
    selected = []
    for card in cards:
        biomes = card.get("biomes", [])
        if "any" in biomes or biome_id in biomes:
            selected.append(card)
    selected.sort(key=lambda c: (c["tier"], c["name_ru"].lower(), c["id"]))
    return selected


def render_indext(cards: list[dict], biomes: list[dict]) -> str:
    lines = [
        "# Бестиарий монстров",
        "",
        "Выберите биом, чтобы увидеть его монстров, отсортированных по тиру. Нажмите на монстра в списке — откроется карточка с описанием, параметрами, ассетом и промптом.",
        "",
        f"В бестиарии **{len(cards)} карточки**: 6 существующих якорей и 18 новых монстров из `GK_Arts_Reserv` (новые пока не внедрены в игровой код).",
        "",
        "## Выбор биома",
        "",
    ]
    for b in biomes:
        bid = b["id"]
        own = [c for c in cards if bid in c.get("biomes", []) and "any" not in c.get("biomes", [])]
        common = [c for c in cards if "any" in c.get("biomes", [])]
        tiers = sorted({c["tier"] for c in own})
        tier_line = ", ".join(f"T{t}" for t in tiers) if tiers else "пока только общие монстры"
        lines += [
            f"### [{b['name_ru']}]({biome_page(bid)}) · `{bid}`",
            "",
            b["description_ru"],
            "",
            f"Своих монстров: **{len(own)}** ({tier_line}) · общих для всех биомов: **{len(common)}**.",
            "",
            f"→ [Открыть список монстров биома «{b['name_ru']}»]({biome_page(bid)})",
            "",
        ]
    lines += [
        "## Дополнительно",
        "",
        f"- [Все монстры по тиру](Bestiary-all.md) — единый список без разбивки по биомам.",
        "- [Ростер и дизайн-план](MonsterRoster.md) — 180 монстров, целевые статы и таблица совпадений.",
        "- [Промпты монстров](MonsterRosterPrompts.md) — полные EN-промпты с якорями.",
        "- [Как устроен бестиарий в git](../../data/bestiary/README.md) — JSON-карточки, схема, валидатор и генератор.",
        "",
    ]
    return "\n".join(lines)


def render_biome_page(biome: dict, cards: list[dict]) -> str:
    bid = biome["id"]
    rows = cards_for_biome(cards, bid)
    lines = [
        f"# Бестиарий: {biome['name_ru']} (`{bid}`)",
        "",
        f"[← Выбор биома](Bestiary.md) · [Все монстры](Bestiary-all.md) · [Ростер](MonsterRoster.md) · [Промпты](MonsterRosterPrompts.md)",
        "",
        biome["description_ru"],
        "",
        f"Монстров в списке: **{len(rows)}** (сначала общие для всех биомов, затем местные; сортировка по тиру).",
        "",
        "| Тир | Монстр | Роль | HP | Урон | Скорость | Броня | Статус |",
        "|---:|---|---|---:|---:|---:|---:|---|",
    ]
    for c in rows:
        d = derive_level1(c["stats"])
        common = " *(любой биом)*" if "any" in c.get("biomes", []) else ""
        lines.append(
            f"| T{c['tier']} | [{c['name_ru']}{common}]({card_link_from_wiki(c['id'])}) | "
            f"{ROLE_LABELS.get(c['role'], c['role'])} | {d['hp']} | {d['dmg']} | {d['spd']:.0f} | "
            f"{c['stats']['armor']} | {status_badge(c)} |"
        )
    lines += [
        "",
        "> HP, урон и скорость — значения 1 уровня без давления мира. В карточке монстра есть полные базовые параметры, ИИ, правила спавна, ассет и промпт.",
        "",
        f"[← Выбор биома](Bestiary.md) · [Все монстры](Bestiary-all.md)",
        "",
    ]
    return "\n".join(lines)


def render_all_page(cards: list[dict]) -> str:
    rows = sorted(cards, key=lambda c: (c["tier"], c["name_ru"].lower(), c["id"]))
    lines = [
        "# Бестиарий: все монстры по тиру",
        "",
        "[← Выбор биома](Bestiary.md) · [Ростер](MonsterRoster.md) · [Промпты](MonsterRosterPrompts.md)",
        "",
        "| Тир | Биом | Монстр | Роль | В игре |",
        "|---:|---|---|---|---|",
    ]
    for c in rows:
        biomes = "любой" if "any" in c.get("biomes", []) else ", ".join(c.get("biomes", []))
        lines.append(
            f"| T{c['tier']} | {biomes} | [{c['name_ru']}]({card_link_from_wiki(c['id'])}) | "
            f"{ROLE_LABELS.get(c['role'], c['role'])} | {'да' if c['in_game'] else 'нет'} |"
        )
    lines += ["", "[← Выбор биома](Bestiary.md)", ""]
    return "\n".join(lines)


def render_card(card: dict, biomes_by_id: dict[str, dict], prompt: dict) -> str:
    cid = card["id"]
    d = derive_level1(card["stats"])
    s = card["stats"]
    ai = card["ai"]
    sp = card["spawn"]
    assets = card["assets"]

    biome_links = []
    for bid in card.get("biomes", []):
        if bid == "any":
            continue
        name = biomes_by_id.get(bid, {}).get("name_ru", bid)
        biome_links.append(f"[{name}](../{biome_page(bid)})")
    if "any" in card.get("biomes", []):
        biome_links.append("любой биом")

    lines = [
        f"# {card['name_ru']} — `{cid}`",
        "",
        f"[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · Биомы: {', '.join(biome_links)} · [Ростер](../MonsterRoster.md)",
        "",
        f"**Tier {card['tier']}** · роль: **{ROLE_LABELS.get(card['role'], card['role'])}** · статус: **{STATUS_LABELS.get(card['status'], card['status'])}** · ассет: **{ASSET_LABELS.get(card['asset_status'], card['asset_status'])}** · в игре: **{'да' if card['in_game'] else 'нет'}**",
        "",
        f"`enemy_type`: `{card['enemy_type']}` (индекс {card['enum_index']}, {card['enum_status']})",
        "",
        "## Описание",
        "",
        card["description_ru"],
        "",
    ]
    if card.get("design_notes_ru") and card["design_notes_ru"] != card["description_ru"]:
        lines += ["**Заметки дизайна:** " + card["design_notes_ru"], ""]
    if card.get("tags"):
        lines += ["Теги: " + ", ".join(f"`{t}`" for t in card["tags"]), ""]

    # Ассет
    lines += [
        "## Ассет монстра",
        "",
        f"<img src=\"../../../{assets['preview']}\" width=\"360\" alt=\"{card['name_ru']} — превью\">",
        "",
        f"- [Лист 4×8 (sheet)](../../../{assets['sheet']})",
        f"- [Превью](../../../{assets['preview']})",
        f"- [Папка ассета](../../../{assets['dir']}/)",
        f"- [meta.json](../../../{assets['meta']})",
        "",
        f"Сетка: `{assets['grid'][0]}×{assets['grid'][1]}` · клетка в игре: **{assets['cell_px_game']}×{assets['cell_px_game']} px**"
        + (f" · нативный размер кадра: `{assets['native_cell_size'][0]}×{assets['native_cell_size'][1]} px`" if assets.get("native_cell_size") else ""),
        "",
    ]

    # Параметры
    lines += [
        "## Параметры",
        "",
        "| Параметр | Базовое (JSON) | На 1 уровне |",
        "|---|---:|---:|",
        f"| HP | {s['base_hp']} + Сила {s['strength']} | **{d['hp']}** |",
        f"| Урон | {s['base_dmg']} + floor(Сила/2) | **{d['dmg']}** |",
        f"| Скорость | {s['base_speed']} + Ловкость {s['agility']} | **{d['spd']:.1f}** |",
        f"| Задержка атаки | {s['base_cooldown']:.2f} − 0.02×Ловкость | **{d['cd']:.2f} с** |",
        f"| Дальность атаки | {s['attack_range']:.0f} | — |",
        f"| Радиус агра/дома/поводка | {s['aggro_range']:.0f} / {s['home_radius']:.0f} / {s['leash_radius']:.0f} | — |",
        f"| Броня / бронепробитие | {s['armor']} / {s['armor_pen']} | — |",
        f"| Опыт за убийство | {s['exp_reward']} | — |",
        f"| Бонус к золоту | +{s['gold_bonus']} | — |",
        f"| Пассивный опыт | каждые {s['passive_xp_interval']:.0f} с | — |",
        "",
        "> Формулы соответствуют `scripts/enemy.gd::_apply_type_stats` / `_recalc_stats`. Значения 1 уровня — расчётные, без давления мира.",
        "",
        "### Поведение и ИИ",
        "",
        "| Свойство | Значение |",
        "|---|---|",
        f"| Умный / нейтральный / предпочитает короля | {'да' if ai['is_smart'] else 'нет'} / {'да' if ai['neutral'] else 'нет'} / {'да' if ai['prefers_king'] else 'нет'} |",
        f"| Кайт | `{ai['kiting']}`" + (f" (мин. дистанция {ai['kite_min_range']:.0f})" if ai.get('kite_min_range') else "") + " |",
        f"| Замедление ударом | " + (f"×{ai['slow_on_hit']['mult']:.2f} на {ai['slow_on_hit']['time']:.1f} с" if ai['slow_on_hit']['time'] > 0 else "нет") + " |",
        f"| Рывок / реген | ×{ai.get('charge_speed_mult', 1.0):.2f} / {ai.get('regen_pct_per_sec', 0.0):.1f}%/с |",
        f"| Отступление | `{ai['retreat']['mode']}` (порог {ai['retreat']['ratio']:.2f}) |",
        f"| В волне охотится на короля | {'да' if ai.get('wave_hunts_king_default', True) else 'нет'} |",
        "",
    ]
    if ai.get("notes"):
        lines += [ai["notes"], ""]

    lines += [
        "### Спавн",
        "",
        "| Свойство | Значение |",
        "|---|---|",
        f"| Биомы | {', '.join(sp['biomes'])} |",
        f"| Давление | {sp['pressure_min']}…{sp['pressure_max'] if sp['pressure_max'] is not None else '∞'} |",
        f"| Слоты волн | {', '.join(sp['wave_slots']) if sp['wave_slots'] else 'нет'} |",
        f"| Логова | {', '.join(sp['lair_types']) if sp['lair_types'] else 'нет'} |",
        f"| Роли охраны | {', '.join(sp['guard_roles']) if sp['guard_roles'] else 'нет'} |",
        f"| Обитатель биома / босс | {'да' if sp['biome_inhabitant'] else 'нет'} / {'да' if sp['boss'] else 'нет'} |",
        "",
    ]
    if sp.get("notes"):
        lines += [sp["notes"], ""]

    # Промпт
    lines += ["## Промпт монстра", ""]
    prompt_file = card["prompt"]["file"]
    if card["prompt"].get("anchor"):
        prompt_link = f"../MonsterRosterPrompts.md#{card['prompt']['anchor']}"
    else:
        rel = Path(prompt_file).relative_to("docs")
        prompt_link = "../../" + rel.as_posix()
    lines += [f"Источник: [{prompt_file}]({prompt_link})"]
    if prompt.get("heading"):
        lines += [f"Заголовок: {prompt['heading']}"]
    if prompt.get("role_line"):
        lines += ["", f"> {prompt['role_line']}"]
    lines += [""]
    if prompt.get("text"):
        lines += [
            "<details>",
            "<summary>Показать текст промпта</summary>",
            "",
            "```text",
            prompt["text"],
            "```",
            "",
            "</details>",
            "",
        ]
    else:
        lines += ["_Текст промпта не найден в источнике — откройте ссылку выше._", ""]

    if prompt.get("anchor"):
        lines += [f"См. также: [MonsterRosterPrompts.md#{prompt['anchor']}](../MonsterRosterPrompts.md#{prompt['anchor']})", ""]

    lines += [
        "---",
        f"[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · [Ростер](../MonsterRoster.md) · [Данные JSON](../../../data/bestiary/monsters/{cid}.json)",
        "",
    ]
    return "\n".join(lines)


def main() -> None:
    cards = load_cards()
    biomes = load_biomes()
    biomes_by_id = {b["id"]: b for b in biomes}
    new_prompts = parse_new_prompts()
    CARDS_DIR.mkdir(parents=True, exist_ok=True)

    (WIKI / "Bestiary.md").write_text(render_indext(cards, biomes), encoding="utf-8")
    (WIKI / "Bestiary-all.md").write_text(render_all_page(cards), encoding="utf-8")
    for b in biomes:
        (WIKI / biome_page(b["id"])).write_text(render_biome_page(b, cards), encoding="utf-8")
    for card in cards:
        prompt = prompt_for(card, new_prompts)
        (CARDS_DIR / f"{card['id']}.md").write_text(
            render_card(card, biomes_by_id, prompt), encoding="utf-8"
        )
    print(
        f"generated: Bestiary.md, Bestiary-all.md, {len(biomes)} biome pages, "
        f"{len(cards)} monster cards"
    )


if __name__ == "__main__":
    main()
