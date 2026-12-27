# Полевой сарычок — `enemy_field_harrier`

[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · Биомы: [Луга](../Bestiary-meadow.md) · [Ростер](../MonsterRoster.md)

**Tier 1** · роль: **застрельщик** · статус: **готов (не внедрён)** · ассет: **принят** · в игре: **нет**

`enemy_type`: `FIELD_HARRIER` (индекс 6, planned_append_only)

## Описание

Быстрый налётчик лугов: кусает одиночных гоблинов и отскакивает; при HP < 35% бежит домой.

**Заметки дизайна:** T1 filler: меньше HP, чем у крысы, компенсирует скоростью; не опасен для отряда 3+, но убивает одиночного сборщика.

Теги: `new`, `beast`, `skirmisher`, `melee`, `early_game`, `meadow`

## Ассет монстра

<img src="../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_field_harrier/enemy_field_harrier_preview.png" width="360" alt="Полевой сарычок — превью">

- [Лист 4×8 (sheet)](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_field_harrier/enemy_field_harrier_sheet.png)
- [Превью](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_field_harrier/enemy_field_harrier_preview.png)
- [Папка ассета](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_field_harrier/)
- [meta.json](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_field_harrier/meta.json)

Сетка: `4×8` · клетка в игре: **64×64 px** · нативный размер кадра: `256×154 px`

## Параметры

| Параметр | Базовое (JSON) | На 1 уровне |
|---|---:|---:|
| HP | 8 + Сила 2 | **10** |
| Урон | 1 + floor(Сила/2) | **2** |
| Скорость | 58 + Ловкость 12 | **70.0** |
| Задержка атаки | 0.84 − 0.02×Ловкость | **0.60 с** |
| Дальность атаки | 16 | — |
| Радиус агра/дома/поводка | 150 / 60 / 160 | — |
| Броня / бронепробитие | 0 / 0 | — |
| Опыт за убийство | 6 | — |
| Бонус к золоту | +0 | — |
| Пассивный опыт | каждые 25 с | — |

> Формулы соответствуют `scripts/enemy.gd::_apply_type_stats` / `_recalc_stats`. Значения 1 уровня — расчётные, без давления мира.

### Поведение и ИИ

| Свойство | Значение |
|---|---|
| Умный / нейтральный / предпочитает короля | нет / нет / нет |
| Кайт | `none` |
| Замедление ударом | нет |
| Рывок / реген | ×1.00 / 0.0%/с |
| Отступление | `ratio` (порог 0.35) |
| В волне охотится на короля | да |

Быстрый налётчик: кусает и отскакивает; при HP < 35% отступает домой (хук H4 stray-retreat).

### Спавн

| Свойство | Значение |
|---|---|
| Биомы | meadow |
| Давление | 0…8 |
| Слоты волн | filler |
| Логова | нет |
| Роли охраны | нет |
| Обитатель биома / босс | да / нет |

Пулы волн лугов P0–8; биом-население 2–3.

## Промпт монстра

Источник: [docs/wiki/MonsterRosterPrompts.md](../MonsterRosterPrompts.md#meadow_t1_1)
Заголовок: 1. Полевой сарычок — T1, Луга

> Роль: налётчик/разведчик · Боевая модель: пикирует на одиночку, быстро отступает

<details>
<summary>Показать текст промпта</summary>

```text
2D fantasy strategy game enemy sprite sheet, cute chibi cartoon style, hand-drawn digital painting. Clean thick dark-brown outlines (#2f2a1c), soft cel shading, smooth gradients, subtle painterly texture, muted earthy palette with one saturated accent color on key features, chunky readable silhouette, polished illustration, readable at small size. Flat neutral warm-gray background (#b5b5ae), no scenery, no environment, no ground shadow. Monster: Полевой сарычок. Appearance: маленькая хищная птица с колючим хохолком, бурые перья, жёлтые глаза. Biome flavor: Луга (tier 1/10). Role/behavior cue: налётчик/разведчик; пикирует на одиночку, быстро отступает. Small simple shapes, low-threat silhouette. Full body, centered, exactly ONE character in each cell, feet on the same ground line. Sprite sheet: 4 columns (down, left, right, up) x 8 rows (idle, move, run, attack, shot, sniff, flee, rest), 32 cells, equal cell size, thin dark-gray grid lines, margins around the sheet, same camera angle and same scale in every cell, the SAME character in every cell, only the pose changes, weapon/colors/proportions never change. Generate at 1024x2048 or larger; final in-game cell 64x64 px. No pixel art, no 3D render, no photorealism, no blur, no complex background, no scenery, no scene shadow, no text, no labels, no watermark, no logo, no extra limbs, no cropped character, no different characters in different cells, no changing clothes or colors, no missing or morphing weapon, no neon or oversaturated colors, no several characters in one cell, no uneven grid, no transparent or checkerboard background.
```

</details>

См. также: [MonsterRosterPrompts.md#meadow_t1_1](../MonsterRosterPrompts.md#meadow_t1_1)

---
[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · [Ростер](../MonsterRoster.md) · [Данные JSON](../../../data/bestiary/monsters/enemy_field_harrier.json)
