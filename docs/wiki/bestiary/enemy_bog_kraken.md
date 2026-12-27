# Кракен топей — `enemy_bog_kraken`

[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · Биомы: [Топь](../Bestiary-bog.md) · [Ростер](../MonsterRoster.md)

**Tier 10** · роль: **апекс-босс** · статус: **готов (не внедрён)** · ассет: **доработать** · в игре: **нет**

`enemy_type`: `BOG_KRAKEN` (индекс 23, planned_append_only)

## Описание

Кракен топей: апекс-босс болот, затаившийся в воде; хватает щупальцами, замедляет и наносит огромный урон.

**Заметки дизайна:** T10 апекс-босс: 480 HP/51 dmg/броня 5/pen 4/скорость 32 (×2 HP и ×1.5 урона); хватка замедляет; утягивание/AoE в v2. При провале фокуса снижать dmg, а не HP.

Теги: `new`, `boss`, `apex`, `bog`, `apex_predator`

## Ассет монстра

<img src="../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_bog_kraken/enemy_bog_kraken_preview.png" width="360" alt="Кракен топей — превью">

- [Лист 4×8 (sheet)](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_bog_kraken/enemy_bog_kraken_sheet.png)
- [Превью](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_bog_kraken/enemy_bog_kraken_preview.png)
- [Папка ассета](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_bog_kraken/)
- [meta.json](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_bog_kraken/meta.json)

Сетка: `4×8` · клетка в игре: **96×96 px** · нативный размер кадра: `250×144 px`

## Параметры

| Параметр | Базовое (JSON) | На 1 уровне |
|---|---:|---:|
| HP | 466 + Сила 14 | **480** |
| Урон | 44 + floor(Сила/2) | **51** |
| Скорость | 31 + Ловкость 1 | **32.0** |
| Задержка атаки | 1.52 − 0.02×Ловкость | **1.50 с** |
| Дальность атаки | 30 | — |
| Радиус агра/дома/поводка | 220 / 80 / 260 | — |
| Броня / бронепробитие | 5 / 4 | — |
| Опыт за убийство | 120 | — |
| Бонус к золоту | +21 | — |
| Пассивный опыт | каждые 120 с | — |

> Формулы соответствуют `scripts/enemy.gd::_apply_type_stats` / `_recalc_stats`. Значения 1 уровня — расчётные, без давления мира.

### Поведение и ИИ

| Свойство | Значение |
|---|---|
| Умный / нейтральный / предпочитает короля | да / нет / нет |
| Кайт | `none` |
| Замедление ударом | ×0.60 на 2.0 с |
| Рывок / реген | ×1.00 / 0.0%/с |
| Отступление | `never` (порог 0.00) |
| В волне охотится на короля | да |

Апекс-босс: хватка замедляет 0.60×/2.0с (H2), не отступает, pen 4; цель — гоблины, чтобы отряд мог танковать; утягивание/AoE — v2.

### Спавн

| Свойство | Значение |
|---|---|
| Биомы | bog |
| Давление | 64…∞ |
| Слоты волн | нет |
| Логова | нет |
| Роли охраны | boss_poi |
| Обитатель биома / босс | нет / да |

Только топь: уникальный апекс-POI «сердце топей» (role=guard, boss_poi), P64+; никогда в волны.

## Промпт монстра

Источник: [docs/wiki/MonsterRosterPrompts.md](../MonsterRosterPrompts.md#bog_t10_2)
Заголовок: 2. Кракен топей — T10, Топь

> Роль: апекс-засада · Боевая модель: щупальца из воды, утягивает

<details>
<summary>Показать текст промпта</summary>

```text
2D fantasy strategy game enemy sprite sheet, cute chibi cartoon style, hand-drawn digital painting. Clean thick dark-brown outlines (#2f2a1c), soft cel shading, smooth gradients, subtle painterly texture, muted earthy palette with one saturated accent color on key features, chunky readable silhouette, polished illustration, readable at small size. Flat neutral warm-gray background (#b5b5ae), no scenery, no environment, no ground shadow. Monster: Кракен топей. Appearance: щупальцевое чудовище из чёрной воды. Biome flavor: Топь (tier 10/10). Role/behavior cue: апекс-засада; щупальца из воды, утягивает. Large boss-tier silhouette, menacing but stylized, bulky, battle-scarred, extra readable. Full body, centered, exactly ONE character in each cell, feet on the same ground line. Sprite sheet: 4 columns (down, left, right, up) x 8 rows (idle, move, run, attack, shot, sniff, flee, rest), 32 cells, equal cell size, thin dark-gray grid lines, margins around the sheet, same camera angle and same scale in every cell, the SAME character in every cell, only the pose changes, weapon/colors/proportions never change. Generate at 1024x2048 or larger; final in-game cell 96x96 px. No pixel art, no 3D render, no photorealism, no blur, no complex background, no scenery, no scene shadow, no text, no labels, no watermark, no logo, no extra limbs, no cropped character, no different characters in different cells, no changing clothes or colors, no missing or morphing weapon, no neon or oversaturated colors, no several characters in one cell, no uneven grid, no transparent or checkerboard background.
```

</details>

См. также: [MonsterRosterPrompts.md#bog_t10_2](../MonsterRosterPrompts.md#bog_t10_2)

---
[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · [Ростер](../MonsterRoster.md) · [Данные JSON](../../../data/bestiary/monsters/enemy_bog_kraken.json)
