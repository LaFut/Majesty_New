# Грибной шмыг — `enemy_mushroom_sprout`

[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · Биомы: [Тёмный лес](../Bestiary-dark_forest.md) · [Ростер](../MonsterRoster.md)

**Tier 1** · роль: **дальний контроллер** · статус: **готов (не внедрён)** · ассет: **принят** · в игре: **нет**

`enemy_type`: `MUSHROOM_SPROUT` (индекс 7, planned_append_only)

## Описание

Грибной дальник тёмного леса: плюётся спорами с 110 px, замедляет, кайтит и убегает.

**Заметки дизайна:** T1 ranged-засадник: слабый урон, но раздражает и учит снимать стрелков; строго в общем ranged cap.

Теги: `new`, `beast`, `ranged`, `venom`, `slow`, `early_game`, `dark_forest`

## Ассет монстра

<img src="../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_mushroom_sprout/enemy_mushroom_sprout_preview.png" width="360" alt="Грибной шмыг — превью">

- [Лист 4×8 (sheet)](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_mushroom_sprout/enemy_mushroom_sprout_sheet.png)
- [Превью](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_mushroom_sprout/enemy_mushroom_sprout_preview.png)
- [Папка ассета](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_mushroom_sprout/)
- [meta.json](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_mushroom_sprout/meta.json)

Сетка: `4×8` · клетка в игре: **64×64 px** · нативный размер кадра: `167×135 px`

## Параметры

| Параметр | Базовое (JSON) | На 1 уровне |
|---|---:|---:|
| HP | 8 + Сила 1 | **9** |
| Урон | 2 + floor(Сила/2) | **2** |
| Скорость | 52 + Ловкость 4 | **56.0** |
| Задержка атаки | 1.88 − 0.02×Ловкость | **1.80 с** |
| Дальность атаки | 110 | — |
| Радиус агра/дома/поводка | 170 / 70 / 180 | — |
| Броня / бронепробитие | 0 / 0 | — |
| Опыт за убийство | 6 | — |
| Бонус к золоту | +0 | — |
| Пассивный опыт | каждые 30 с | — |

> Формулы соответствуют `scripts/enemy.gd::_apply_type_stats` / `_recalc_stats`. Значения 1 уровня — расчётные, без давления мира.

### Поведение и ИИ

| Свойство | Значение |
|---|---|
| Умный / нейтральный / предпочитает короля | да / нет / нет |
| Кайт | `backoff` (мин. дистанция 55) |
| Замедление ударом | ×0.80 на 0.8 с |
| Рывок / реген | ×1.00 / 0.0%/с |
| Отступление | `ratio` (порог 0.40) |
| В волне охотится на короля | да |

Дальний споромёт: кайтит при d<55 (хук H1), при HP<40% отступает (H4); учитывается в общем ranged cap 3 (H7).

### Спавн

| Свойство | Значение |
|---|---|
| Биомы | dark_forest |
| Давление | 0…10 |
| Слоты волн | ranged |
| Логова | нет |
| Роли охраны | нет |
| Обитатель биома / босс | да / нет |

Пулы волн тёмного леса P0–10 (ranged-слот, общий cap 3); биом-население 2–3.

## Промпт монстра

Источник: [docs/wiki/MonsterRosterPrompts.md](../MonsterRosterPrompts.md#dark_forest_t1_1)
Заголовок: 1. Грибной шмыг — T1, Тёмный лес

> Роль: мелкий ядозник · Боевая модель: плюётся спорами, убегает

<details>
<summary>Показать текст промпта</summary>

```text
2D fantasy strategy game enemy sprite sheet, cute chibi cartoon style, hand-drawn digital painting. Clean thick dark-brown outlines (#2f2a1c), soft cel shading, smooth gradients, subtle painterly texture, muted earthy palette with one saturated accent color on key features, chunky readable silhouette, polished illustration, readable at small size. Flat neutral warm-gray background (#b5b5ae), no scenery, no environment, no ground shadow. Monster: Грибной шмыг. Appearance: маленький грибной гуманоид с пятнистой шляпкой. Biome flavor: Тёмный лес (tier 1/10). Role/behavior cue: мелкий ядозник; плюётся спорами, убегает. Small simple shapes, low-threat silhouette. Full body, centered, exactly ONE character in each cell, feet on the same ground line. Sprite sheet: 4 columns (down, left, right, up) x 8 rows (idle, move, run, attack, shot, sniff, flee, rest), 32 cells, equal cell size, thin dark-gray grid lines, margins around the sheet, same camera angle and same scale in every cell, the SAME character in every cell, only the pose changes, weapon/colors/proportions never change. Generate at 1024x2048 or larger; final in-game cell 64x64 px. No pixel art, no 3D render, no photorealism, no blur, no complex background, no scenery, no scene shadow, no text, no labels, no watermark, no logo, no extra limbs, no cropped character, no different characters in different cells, no changing clothes or colors, no missing or morphing weapon, no neon or oversaturated colors, no several characters in one cell, no uneven grid, no transparent or checkerboard background.
```

</details>

См. также: [MonsterRosterPrompts.md#dark_forest_t1_1](../MonsterRosterPrompts.md#dark_forest_t1_1)

---
[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · [Ростер](../MonsterRoster.md) · [Данные JSON](../../../data/bestiary/monsters/enemy_mushroom_sprout.json)
