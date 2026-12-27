# Друид-отступник — `enemy_fallen_druid`

[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · Биомы: [Тёмный лес](../Bestiary-dark_forest.md) · [Ростер](../MonsterRoster.md)

**Tier 7** · роль: **элитный босс** · статус: **готов (не внедрён)** · ассет: **доработать** · в игре: **нет**

`enemy_type`: `FALLEN_DRUID` (индекс 18, planned_append_only)

## Описание

Друид-отступник — уникальный босс каменного круга: дальний кастер с пробитием брони; в v2 задуман как хилер/призыватель зверей.

**Заметки дизайна:** T7 уникальный POI-босс: 150 HP/21 dmg/броня 1/pen 2 (×2.5 HP и ×1.5 урона), не в волнах; каменный круг — арена, лечение/шипы в v2.

Теги: `new`, `caster`, `ranged`, `magic`, `boss`, `dark_forest`

## Ассет монстра

<img src="../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_fallen_druid/enemy_fallen_druid_preview.png" width="360" alt="Друид-отступник — превью">

- [Лист 4×8 (sheet)](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_fallen_druid/enemy_fallen_druid_sheet.png)
- [Превью](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_fallen_druid/enemy_fallen_druid_preview.png)
- [Папка ассета](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_fallen_druid/)
- [meta.json](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_fallen_druid/meta.json)

Сетка: `4×8` · клетка в игре: **64×64 px** · нативный размер кадра: `310×156 px`

## Параметры

| Параметр | Базовое (JSON) | На 1 уровне |
|---|---:|---:|
| HP | 144 + Сила 6 | **150** |
| Урон | 18 + floor(Сила/2) | **21** |
| Скорость | 42 + Ловкость 4 | **46.0** |
| Задержка атаки | 1.68 − 0.02×Ловкость | **1.60 с** |
| Дальность атаки | 150 | — |
| Радиус агра/дома/поводка | 260 / 120 / 320 | — |
| Броня / бронепробитие | 1 / 2 | — |
| Опыт за убийство | 42 | — |
| Бонус к золоту | +6 | — |
| Пассивный опыт | каждые 55 с | — |

> Формулы соответствуют `scripts/enemy.gd::_apply_type_stats` / `_recalc_stats`. Значения 1 уровня — расчётные, без давления мира.

### Поведение и ИИ

| Свойство | Значение |
|---|---|
| Умный / нейтральный / предпочитает короля | да / нет / нет |
| Кайт | `backoff` |
| Замедление ударом | нет |
| Рывок / реген | ×1.00 / 0.0%/с |
| Отступление | `default` (порог 0.30) |
| В волне охотится на короля | да |

Умный дальний кастер: range 150, кайт H1; лечение/шипы — v2 (только с капом и не в волнах); в v1 — дальник с pen 2.

### Спавн

| Свойство | Значение |
|---|---|
| Биомы | dark_forest |
| Давление | 40…∞ |
| Слоты волн | нет |
| Логова | нет |
| Роли охраны | boss_poi |
| Обитатель биома / босс | нет / да |

Только тёмный лес: уникальный POI-босс «каменный круг» (role=guard, boss_poi), не в волнах и не в логовах.

## Промпт монстра

Источник: [docs/wiki/MonsterRosterPrompts.md](../MonsterRosterPrompts.md#dark_forest_t7_3)
Заголовок: 3. Друид-отступник — T7, Тёмный лес

> Роль: маг/призыватель · Боевая модель: шипы лоз, лечит зверей

<details>
<summary>Показать текст промпта</summary>

```text
2D fantasy strategy game enemy sprite sheet, cute chibi cartoon style, hand-drawn digital painting. Clean thick dark-brown outlines (#2f2a1c), soft cel shading, smooth gradients, subtle painterly texture, muted earthy palette with one saturated accent color on key features, chunky readable silhouette, polished illustration, readable at small size. Flat neutral warm-gray background (#b5b5ae), no scenery, no environment, no ground shadow. Monster: Друид-отступник. Appearance: человек в коре и оленьем черепе. Biome flavor: Тёмный лес (tier 7/10). Role/behavior cue: маг/призыватель; шипы лоз, лечит зверей. Mid-threat, clear combat silhouette. Full body, centered, exactly ONE character in each cell, feet on the same ground line. Sprite sheet: 4 columns (down, left, right, up) x 8 rows (idle, move, run, attack, shot, sniff, flee, rest), 32 cells, equal cell size, thin dark-gray grid lines, margins around the sheet, same camera angle and same scale in every cell, the SAME character in every cell, only the pose changes, weapon/colors/proportions never change. Generate at 1024x2048 or larger; final in-game cell 64x64 px. No pixel art, no 3D render, no photorealism, no blur, no complex background, no scenery, no scene shadow, no text, no labels, no watermark, no logo, no extra limbs, no cropped character, no different characters in different cells, no changing clothes or colors, no missing or morphing weapon, no neon or oversaturated colors, no several characters in one cell, no uneven grid, no transparent or checkerboard background.
```

</details>

См. также: [MonsterRosterPrompts.md#dark_forest_t7_3](../MonsterRosterPrompts.md#dark_forest_t7_3)

---
[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · [Ростер](../MonsterRoster.md) · [Данные JSON](../../../data/bestiary/monsters/enemy_fallen_druid.json)
