# Соломенный голем — `enemy_straw_golem`

[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · Биомы: [Луга](../Bestiary-meadow.md) · [Ростер](../MonsterRoster.md)

**Tier 4** · роль: **танк** · статус: **готов (не внедрён)** · ассет: **принят** · в игре: **нет**

`enemy_type`: `STRAW_GOLEM` (индекс 11, planned_append_only)

## Описание

Соломенный голем лугов: неповоротливая танковая стена с запасом HP и слабым, но вязким ударом.

**Заметки дизайна:** T4 танк-стена: 44 HP/броня 2/5 dmg, очень медленный; «боится огня» без огненной подсистемы не реализуется.

Теги: `new`, `construct`, `tank`, `guard`, `meadow`

## Ассет монстра

<img src="../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_straw_golem/enemy_straw_golem_preview.png" width="360" alt="Соломенный голем — превью">

- [Лист 4×8 (sheet)](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_straw_golem/enemy_straw_golem_sheet.png)
- [Превью](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_straw_golem/enemy_straw_golem_preview.png)
- [Папка ассета](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_straw_golem/)
- [meta.json](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_straw_golem/meta.json)

Сетка: `4×8` · клетка в игре: **64×64 px** · нативный размер кадра: `162×144 px`

## Параметры

| Параметр | Базовое (JSON) | На 1 уровне |
|---|---:|---:|
| HP | 37 + Сила 7 | **44** |
| Урон | 2 + floor(Сила/2) | **5** |
| Скорость | 29 + Ловкость 1 | **30.0** |
| Задержка атаки | 1.52 − 0.02×Ловкость | **1.50 с** |
| Дальность атаки | 20 | — |
| Радиус агра/дома/поводка | 160 / 90 / 220 | — |
| Броня / бронепробитие | 2 / 0 | — |
| Опыт за убийство | 17 | — |
| Бонус к золоту | +2 | — |
| Пассивный опыт | каждые 70 с | — |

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

Конструкт: не отступает (H4), не спит; броня 2 — не поднимать выше, иначе низкоуровневый отряд не пробьёт.

### Спавн

| Свойство | Значение |
|---|---|
| Биомы | meadow |
| Давление | 0…∞ |
| Слоты волн | нет |
| Логова | нет |
| Роли охраны | key, cell, poi |
| Обитатель биома / босс | да / нет |

Не в волны (не догонит); биом-население 1; охрана ключей/клеток/POI (guard); логово соломенной фермы — позже.

## Промпт монстра

Источник: [docs/wiki/MonsterRosterPrompts.md](../MonsterRosterPrompts.md#meadow_t4_2)
Заголовок: 2. Соломенный голем — T4, Луга

> Роль: медленный танк · Боевая модель: много HP, слабый но вязкий урон, боится огня

<details>
<summary>Показать текст промпта</summary>

```text
2D fantasy strategy game enemy sprite sheet, cute chibi cartoon style, hand-drawn digital painting. Clean thick dark-brown outlines (#2f2a1c), soft cel shading, smooth gradients, subtle painterly texture, muted earthy palette with one saturated accent color on key features, chunky readable silhouette, polished illustration, readable at small size. Flat neutral warm-gray background (#b5b5ae), no scenery, no environment, no ground shadow. Monster: Соломенный голем. Appearance: грубый голем из соломы и верёвок, светящиеся угли внутри. Biome flavor: Луга (tier 4/10). Role/behavior cue: медленный танк; много HP, слабый но вязкий урон, боится огня. Mid-threat, clear combat silhouette. Full body, centered, exactly ONE character in each cell, feet on the same ground line. Sprite sheet: 4 columns (down, left, right, up) x 8 rows (idle, move, run, attack, shot, sniff, flee, rest), 32 cells, equal cell size, thin dark-gray grid lines, margins around the sheet, same camera angle and same scale in every cell, the SAME character in every cell, only the pose changes, weapon/colors/proportions never change. Generate at 1024x2048 or larger; final in-game cell 64x64 px. No pixel art, no 3D render, no photorealism, no blur, no complex background, no scenery, no scene shadow, no text, no labels, no watermark, no logo, no extra limbs, no cropped character, no different characters in different cells, no changing clothes or colors, no missing or morphing weapon, no neon or oversaturated colors, no several characters in one cell, no uneven grid, no transparent or checkerboard background.
```

</details>

См. также: [MonsterRosterPrompts.md#meadow_t4_2](../MonsterRosterPrompts.md#meadow_t4_2)

---
[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · [Ростер](../MonsterRoster.md) · [Данные JSON](../../../data/bestiary/monsters/enemy_straw_golem.json)
