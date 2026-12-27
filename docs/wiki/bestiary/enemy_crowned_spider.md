# Король пауков — `enemy_crowned_spider`

[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · Биомы: [Тёмный лес](../Bestiary-dark_forest.md) · [Ростер](../MonsterRoster.md)

**Tier 9** · роль: **босс** · статус: **готов (не внедрён)** · ассет: **доработать** · в игре: **нет**

`enemy_type`: `CROWNED_SPIDER` (индекс 22, planned_append_only)

## Описание

Король пауков: босс-засадник тёмного леса с паутиной-замедлением, высокой броней и скоростью; призыв паучат в v2.

**Заметки дизайна:** T9 босс: 170 HP/24 dmg/броня 4/pen 4/скорость 78. Решение по ассету требует подтверждения: T9 Король пауков (dark_forest) или переназначить на Топь T3 Грязекраб (bog_t3_3, отдельный ассет позже).

Теги: `new`, `boss`, `apex`, `dark_forest`, `venom`, `slow`, `needs_decision`

## Ассет монстра

<img src="../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_crowned_spider/enemy_crowned_spider_preview.png" width="360" alt="Король пауков — превью">

- [Лист 4×8 (sheet)](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_crowned_spider/enemy_crowned_spider_sheet.png)
- [Превью](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_crowned_spider/enemy_crowned_spider_preview.png)
- [Папка ассета](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_crowned_spider/)
- [meta.json](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_crowned_spider/meta.json)

Сетка: `4×8` · клетка в игре: **96×96 px** · нативный размер кадра: `309×150 px`

## Параметры

| Параметр | Базовое (JSON) | На 1 уровне |
|---|---:|---:|
| HP | 158 + Сила 12 | **170** |
| Урон | 18 + floor(Сила/2) | **24** |
| Скорость | 68 + Ловкость 10 | **78.0** |
| Задержка атаки | 1.20 − 0.02×Ловкость | **1.00 с** |
| Дальность атаки | 18 | — |
| Радиус агра/дома/поводка | 300 / 120 / 340 | — |
| Броня / бронепробитие | 4 / 4 | — |
| Опыт за убийство | 80 | — |
| Бонус к золоту | +13 | — |
| Пассивный опыт | каждые 75 с | — |

> Формулы соответствуют `scripts/enemy.gd::_apply_type_stats` / `_recalc_stats`. Значения 1 уровня — расчётные, без давления мира.

### Поведение и ИИ

| Свойство | Значение |
|---|---|
| Умный / нейтральный / предпочитает короля | да / нет / нет |
| Кайт | `none` |
| Замедление ударом | ×0.65 на 2.0 с |
| Рывок / реген | ×1.00 / 0.0%/с |
| Отступление | `never` (порог 0.00) |
| В волне охотится на короля | да |

Босс-засадник: паутина замедляет 0.65×/2.0с (H2), не отступает, призыв паучат — v2; цель — гоблины (король только если рядом никого).

### Спавн

| Свойство | Значение |
|---|---|
| Биомы | dark_forest |
| Давление | 64…∞ |
| Слоты волн | нет |
| Логова | нет |
| Роли охраны | boss_poi |
| Обитатель биома / босс | нет / да |

Только тёмный лес: «паучья бездна», уникальный POI-страж (role=guard, boss_poi), P64+; никогда в волны.

## Промпт монстра

Источник: [docs/wiki/MonsterRosterPrompts.md](../MonsterRosterPrompts.md#dark_forest_t9_2)
Заголовок: 2. Король пауков — T9, Тёмный лес

> Роль: босс-засадник · Боевая модель: массовая паутина, прыжки, яд

<details>
<summary>Показать текст промпта</summary>

```text
2D fantasy strategy game enemy sprite sheet, cute chibi cartoon style, hand-drawn digital painting. Clean thick dark-brown outlines (#2f2a1c), soft cel shading, smooth gradients, subtle painterly texture, muted earthy palette with one saturated accent color on key features, chunky readable silhouette, polished illustration, readable at small size. Flat neutral warm-gray background (#b5b5ae), no scenery, no environment, no ground shadow. Monster: Король пауков. Appearance: гигантский паук с короной хитина. Biome flavor: Тёмный лес (tier 9/10). Role/behavior cue: босс-засадник; массовая паутина, прыжки, яд. Large boss-tier silhouette, menacing but stylized, bulky, battle-scarred, extra readable. Full body, centered, exactly ONE character in each cell, feet on the same ground line. Sprite sheet: 4 columns (down, left, right, up) x 8 rows (idle, move, run, attack, shot, sniff, flee, rest), 32 cells, equal cell size, thin dark-gray grid lines, margins around the sheet, same camera angle and same scale in every cell, the SAME character in every cell, only the pose changes, weapon/colors/proportions never change. Generate at 1024x2048 or larger; final in-game cell 96x96 px. No pixel art, no 3D render, no photorealism, no blur, no complex background, no scenery, no scene shadow, no text, no labels, no watermark, no logo, no extra limbs, no cropped character, no different characters in different cells, no changing clothes or colors, no missing or morphing weapon, no neon or oversaturated colors, no several characters in one cell, no uneven grid, no transparent or checkerboard background.
```

</details>

См. также: [MonsterRosterPrompts.md#dark_forest_t9_2](../MonsterRosterPrompts.md#dark_forest_t9_2)

---
[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · [Ростер](../MonsterRoster.md) · [Данные JSON](../../../data/bestiary/monsters/enemy_crowned_spider.json)
