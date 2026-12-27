# Илистый элементаль — `enemy_mud_elemental`

[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · Биомы: [Топь](../Bestiary-bog.md) · [Ростер](../MonsterRoster.md)

**Tier 5** · роль: **контроллер-танк** · статус: **готов (не внедрён)** · ассет: **доработать** · в игре: **нет**

`enemy_type`: `MUD_ELEMENTAL` (индекс 14, planned_append_only)

## Описание

Илистый элементаль топи: тяжёлый контроллер, замедляющий удары и не отступающий.

**Заметки дизайна:** T5 контроллер-танк: 48 HP/броня 2/8 dmg — верх допустимого для T5; держать вне обычных волн до отдельного прогона. Ассет доработать.

Теги: `new`, `elemental`, `controller`, `slow`, `bog`

## Ассет монстра

<img src="../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_mud_elemental/enemy_mud_elemental_preview.png" width="360" alt="Илистый элементаль — превью">

- [Лист 4×8 (sheet)](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_mud_elemental/enemy_mud_elemental_sheet.png)
- [Превью](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_mud_elemental/enemy_mud_elemental_preview.png)
- [Папка ассета](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_mud_elemental/)
- [meta.json](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_mud_elemental/meta.json)

Сетка: `4×8` · клетка в игре: **64×64 px** · нативный размер кадра: `178×159 px`

## Параметры

| Параметр | Базовое (JSON) | На 1 уровне |
|---|---:|---:|
| HP | 41 + Сила 7 | **48** |
| Урон | 5 + floor(Сила/2) | **8** |
| Скорость | 38 + Ловкость 2 | **40.0** |
| Задержка атаки | 1.44 − 0.02×Ловкость | **1.40 с** |
| Дальность атаки | 22 | — |
| Радиус агра/дома/поводка | 170 / 100 / 260 | — |
| Броня / бронепробитие | 2 / 0 | — |
| Опыт за убийство | 22 | — |
| Бонус к золоту | +3 | — |
| Пассивный опыт | каждые 60 с | — |

> Формулы соответствуют `scripts/enemy.gd::_apply_type_stats` / `_recalc_stats`. Значения 1 уровня — расчётные, без давления мира.

### Поведение и ИИ

| Свойство | Значение |
|---|---|
| Умный / нейтральный / предпочитает короля | нет / нет / нет |
| Кайт | `none` |
| Замедление ударом | ×0.70 на 1.5 с |
| Рывок / реген | ×1.00 / 0.0%/с |
| Отступление | `never` (порог 0.00) |
| В волне охотится на короля | да |

Элементаль: удар замедляет 0.70×/1.5с (H2), не отступает; «топкие зоны» — новая подсистема, в v1 пропущены.

### Спавн

| Свойство | Значение |
|---|---|
| Биомы | bog |
| Давление | 20…∞ |
| Слоты волн | нет |
| Логова | bog_hollow |
| Роли охраны | poi |
| Обитатель биома / босс | нет / нет |

v1 — только логово/охрана POI (resident/defender/guard), не в волны; после прогонов можно добавить контроллер-слот P20+.

## Промпт монстра

Источник: [docs/wiki/MonsterRosterPrompts.md](../MonsterRosterPrompts.md#bog_t5_2)
Заголовок: 2. Илистый элементаль — T5, Топь

> Роль: контроль местности · Боевая модель: создаёт топкие зоны, бьёт волной грязи

<details>
<summary>Показать текст промпта</summary>

```text
2D fantasy strategy game enemy sprite sheet, cute chibi cartoon style, hand-drawn digital painting. Clean thick dark-brown outlines (#2f2a1c), soft cel shading, smooth gradients, subtle painterly texture, muted earthy palette with one saturated accent color on key features, chunky readable silhouette, polished illustration, readable at small size. Flat neutral warm-gray background (#b5b5ae), no scenery, no environment, no ground shadow. Monster: Илистый элементаль. Appearance: живой ком грязи и камыша. Biome flavor: Топь (tier 5/10). Role/behavior cue: контроль местности; создаёт топкие зоны, бьёт волной грязи. Mid-threat, clear combat silhouette. Full body, centered, exactly ONE character in each cell, feet on the same ground line. Sprite sheet: 4 columns (down, left, right, up) x 8 rows (idle, move, run, attack, shot, sniff, flee, rest), 32 cells, equal cell size, thin dark-gray grid lines, margins around the sheet, same camera angle and same scale in every cell, the SAME character in every cell, only the pose changes, weapon/colors/proportions never change. Generate at 1024x2048 or larger; final in-game cell 64x64 px. No pixel art, no 3D render, no photorealism, no blur, no complex background, no scenery, no scene shadow, no text, no labels, no watermark, no logo, no extra limbs, no cropped character, no different characters in different cells, no changing clothes or colors, no missing or morphing weapon, no neon or oversaturated colors, no several characters in one cell, no uneven grid, no transparent or checkerboard background.
```

</details>

См. также: [MonsterRosterPrompts.md#bog_t5_2](../MonsterRosterPrompts.md#bog_t5_2)

---
[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · [Ростер](../MonsterRoster.md) · [Данные JSON](../../../data/bestiary/monsters/enemy_mud_elemental.json)
