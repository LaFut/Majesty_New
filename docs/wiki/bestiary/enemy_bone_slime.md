# Лесной вор-слизень — `enemy_bone_slime`

[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · Биомы: [Тёмный лес](../Bestiary-dark_forest.md) · [Ростер](../MonsterRoster.md)

**Tier 3** · роль: **контроллер** · статус: **готов (не внедрён)** · ассет: **принят** · в игре: **нет**

`enemy_type`: `BONE_SLIME` (индекс 9, planned_append_only)

## Описание

Клейкий лесной слизень: медленный контроллер, чей удар замедляет гоблинов и ворует темп боя.

**Заметки дизайна:** T3 контроль темпа: 24 HP/броня 1/мало урона, но 2–3 слизня дают постоянное замедление — не больше одного контроллера на волну.

Теги: `new`, `controller`, `slow`, `ooze`, `dark_forest`

## Ассет монстра

<img src="../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_bone_slime/enemy_bone_slime_preview.png" width="360" alt="Лесной вор-слизень — превью">

- [Лист 4×8 (sheet)](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_bone_slime/enemy_bone_slime_sheet.png)
- [Превью](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_bone_slime/enemy_bone_slime_preview.png)
- [Папка ассета](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_bone_slime/)
- [meta.json](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_bone_slime/meta.json)

Сетка: `4×8` · клетка в игре: **64×64 px** · нативный размер кадра: `338×138 px`

## Параметры

| Параметр | Базовое (JSON) | На 1 уровне |
|---|---:|---:|
| HP | 20 + Сила 4 | **24** |
| Урон | 2 + floor(Сила/2) | **4** |
| Скорость | 44 + Ловкость 2 | **46.0** |
| Задержка атаки | 1.14 − 0.02×Ловкость | **1.10 с** |
| Дальность атаки | 16 | — |
| Радиус агра/дома/поводка | 140 / 90 / 220 | — |
| Броня / бронепробитие | 1 / 0 | — |
| Опыт за убийство | 12 | — |
| Бонус к золоту | +2 | — |
| Пассивный опыт | каждые 35 с | — |

> Формулы соответствуют `scripts/enemy.gd::_apply_type_stats` / `_recalc_stats`. Значения 1 уровня — расчётные, без давления мира.

### Поведение и ИИ

| Свойство | Значение |
|---|---|
| Умный / нейтральный / предпочитает короля | нет / нет / нет |
| Кайт | `none` |
| Замедление ударом | ×0.70 на 2.0 с |
| Рывок / реген | ×1.00 / 0.0%/с |
| Отступление | `default` (порог 0.30) |
| В волне охотится на короля | да |

Удар замедляет 0.70×/2.0с (хук H2); медленный, вязкий; в кампании отступает на 30%.

### Спавн

| Свойство | Значение |
|---|---|
| Биомы | dark_forest |
| Давление | 8…16 |
| Слоты волн | controller |
| Логова | rot_hollow |
| Роли охраны | нет |
| Обитатель биома / босс | да / нет |

Пулы волн тёмного леса P8–16 (контроллер-слот ≤1 на волну); логово rot_hollow (resident).

## Промпт монстра

Источник: [docs/wiki/MonsterRosterPrompts.md](../MonsterRosterPrompts.md#dark_forest_t3_3)
Заголовок: 3. Лесной вор-слизень — T3, Тёмный лес

> Роль: клейкий контроль · Боевая модель: замедляет слизью, ворует темп боя

<details>
<summary>Показать текст промпта</summary>

```text
2D fantasy strategy game enemy sprite sheet, cute chibi cartoon style, hand-drawn digital painting. Clean thick dark-brown outlines (#2f2a1c), soft cel shading, smooth gradients, subtle painterly texture, muted earthy palette with one saturated accent color on key features, chunky readable silhouette, polished illustration, readable at small size. Flat neutral warm-gray background (#b5b5ae), no scenery, no environment, no ground shadow. Monster: Лесной вор-слизень. Appearance: чёрно-зелёный слизень с костями внутри. Biome flavor: Тёмный лес (tier 3/10). Role/behavior cue: клейкий контроль; замедляет слизью, ворует темп боя. Small simple shapes, low-threat silhouette. Full body, centered, exactly ONE character in each cell, feet on the same ground line. Sprite sheet: 4 columns (down, left, right, up) x 8 rows (idle, move, run, attack, shot, sniff, flee, rest), 32 cells, equal cell size, thin dark-gray grid lines, margins around the sheet, same camera angle and same scale in every cell, the SAME character in every cell, only the pose changes, weapon/colors/proportions never change. Generate at 1024x2048 or larger; final in-game cell 64x64 px. No pixel art, no 3D render, no photorealism, no blur, no complex background, no scenery, no scene shadow, no text, no labels, no watermark, no logo, no extra limbs, no cropped character, no different characters in different cells, no changing clothes or colors, no missing or morphing weapon, no neon or oversaturated colors, no several characters in one cell, no uneven grid, no transparent or checkerboard background.
```

</details>

См. также: [MonsterRosterPrompts.md#dark_forest_t3_3](../MonsterRosterPrompts.md#dark_forest_t3_3)

---
[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · [Ростер](../MonsterRoster.md) · [Данные JSON](../../../data/bestiary/monsters/enemy_bone_slime.json)
