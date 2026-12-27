# Падший рыцарь-труп — `enemy_fallen_knight`

[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · Биомы: [Луга](../Bestiary-meadow.md) · [Ростер](../MonsterRoster.md)

**Tier 7** · роль: **элитный босс** · статус: **готов (не внедрён)** · ассет: **принят** · в игре: **нет**

`enemy_type`: `FALLEN_KNIGHT` (индекс 19, planned_append_only)

## Описание

Падший рыцарь-труп — уникальный босс старого поля боя: тяжёлый пехотинец со щитом, высокой бронёй и медленным разворотом; не отступает.

**Заметки дизайна:** T7 уникальный POI-босс: 165 HP/21 dmg/броня 3/pen 2 (×2.5 HP и ×1.5 урона к рядовому T7), не в волнах; арена — старое поле боя.

Теги: `new`, `undead`, `tank`, `boss`, `heavy`, `meadow`

## Ассет монстра

<img src="../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_fallen_knight/enemy_fallen_knight_preview.png" width="360" alt="Падший рыцарь-труп — превью">

- [Лист 4×8 (sheet)](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_fallen_knight/enemy_fallen_knight_sheet.png)
- [Превью](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_fallen_knight/enemy_fallen_knight_preview.png)
- [Папка ассета](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_fallen_knight/)
- [meta.json](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_fallen_knight/meta.json)

Сетка: `4×8` · клетка в игре: **64×64 px** · нативный размер кадра: `159×144 px`

## Параметры

| Параметр | Базовое (JSON) | На 1 уровне |
|---|---:|---:|
| HP | 155 + Сила 10 | **165** |
| Урон | 16 + floor(Сила/2) | **21** |
| Скорость | 34 + Ловкость 2 | **36.0** |
| Задержка атаки | 1.24 − 0.02×Ловкость | **1.20 с** |
| Дальность атаки | 22 | — |
| Радиус агра/дома/поводка | 240 / 110 / 280 | — |
| Броня / бронепробитие | 3 / 2 | — |
| Опыт за убийство | 40 | — |
| Бонус к золоту | +4 | — |
| Пассивный опыт | каждые 65 с | — |

> Формулы соответствуют `scripts/enemy.gd::_apply_type_stats` / `_recalc_stats`. Значения 1 уровня — расчётные, без давления мира.

### Поведение и ИИ

| Свойство | Значение |
|---|---|
| Умный / нейтральный / предпочитает короля | нет / нет / нет |
| Кайт | `none` |
| Замедление ударом | нет |
| Рывок / реген | ×1.00 / 0.0%/с |
| Отступление | `never` (порог 0.00) |
| В волне охотится на короля | да |

Нежить: не отступает (H4); не smart, короля не предпочитает; броня 3 — предел, иначе отряд ур.1–2 почти не пробивает.

### Спавн

| Свойство | Значение |
|---|---|
| Биомы | meadow |
| Давление | 40…52 |
| Слоты волн | нет |
| Логова | нет |
| Роли охраны | boss_poi |
| Обитатель биома / босс | нет / да |

Только луга: уникальный POI-босс «старое поле боя» (role=guard, boss_poi), не в волнах и не в логовах.

## Промпт монстра

Источник: [docs/wiki/MonsterRosterPrompts.md](../MonsterRosterPrompts.md#meadow_t7_3)
Заголовок: 3. Падший рыцарь-труп — T7, Луга

> Роль: тяжёлый пехотинец · Боевая модель: щит+меч, высокий армор, медленный разворот

<details>
<summary>Показать текст промпта</summary>

```text
2D fantasy strategy game enemy sprite sheet, cute chibi cartoon style, hand-drawn digital painting. Clean thick dark-brown outlines (#2f2a1c), soft cel shading, smooth gradients, subtle painterly texture, muted earthy palette with one saturated accent color on key features, chunky readable silhouette, polished illustration, readable at small size. Flat neutral warm-gray background (#b5b5ae), no scenery, no environment, no ground shadow. Monster: Падший рыцарь-труп. Appearance: заржавевший рыцарь-нежить в поле, травы в щелях брони. Biome flavor: Луга (tier 7/10). Role/behavior cue: тяжёлый пехотинец; щит+меч, высокий армор, медленный разворот. Mid-threat, clear combat silhouette. Full body, centered, exactly ONE character in each cell, feet on the same ground line. Sprite sheet: 4 columns (down, left, right, up) x 8 rows (idle, move, run, attack, shot, sniff, flee, rest), 32 cells, equal cell size, thin dark-gray grid lines, margins around the sheet, same camera angle and same scale in every cell, the SAME character in every cell, only the pose changes, weapon/colors/proportions never change. Generate at 1024x2048 or larger; final in-game cell 64x64 px. No pixel art, no 3D render, no photorealism, no blur, no complex background, no scenery, no scene shadow, no text, no labels, no watermark, no logo, no extra limbs, no cropped character, no different characters in different cells, no changing clothes or colors, no missing or morphing weapon, no neon or oversaturated colors, no several characters in one cell, no uneven grid, no transparent or checkerboard background.
```

</details>

См. также: [MonsterRosterPrompts.md#meadow_t7_3](../MonsterRosterPrompts.md#meadow_t7_3)

---
[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · [Ростер](../MonsterRoster.md) · [Данные JSON](../../../data/bestiary/monsters/enemy_fallen_knight.json)
