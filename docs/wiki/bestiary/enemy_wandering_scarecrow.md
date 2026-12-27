# Пугало-блуждун — `enemy_wandering_scarecrow`

[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · Биомы: [Луга](../Bestiary-meadow.md) · [Ростер](../MonsterRoster.md)

**Tier 2** · роль: **засадник** · статус: **готов (не внедрён)** · ассет: **доработать** · в игре: **нет**

`enemy_type`: `WANDERING_SCARECROW` (индекс 8, planned_append_only)

## Описание

Ожившее пугало: неподвижно стоит в траве, пока его не тронут, затем бросается с коротким рывком; слаб в бою.

**Заметки дизайна:** T2 хитрая мина: игрок сам решает, тревожить ли её; урон 3, 16 HP — не ломает ранний баланс. Ассет доработать.

Теги: `new`, `neutral`, `ambush`, `meadow`, `trap`

## Ассет монстра

<img src="../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_wandering_scarecrow/enemy_wandering_scarecrow_preview.png" width="360" alt="Пугало-блуждун — превью">

- [Лист 4×8 (sheet)](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_wandering_scarecrow/enemy_wandering_scarecrow_sheet.png)
- [Превью](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_wandering_scarecrow/enemy_wandering_scarecrow_preview.png)
- [Папка ассета](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_wandering_scarecrow/)
- [meta.json](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_wandering_scarecrow/meta.json)

Сетка: `4×8` · клетка в игре: **64×64 px** · нативный размер кадра: `333×144 px`

## Параметры

| Параметр | Базовое (JSON) | На 1 уровне |
|---|---:|---:|
| HP | 13 + Сила 3 | **16** |
| Урон | 2 + floor(Сила/2) | **3** |
| Скорость | 52 + Ловкость 2 | **54.0** |
| Задержка атаки | 1.24 − 0.02×Ловкость | **1.20 с** |
| Дальность атаки | 18 | — |
| Радиус агра/дома/поводка | 110 / 60 / 150 | — |
| Броня / бронепробитие | 0 / 0 | — |
| Опыт за убийство | 8 | — |
| Бонус к золоту | +1 | — |
| Пассивный опыт | каждые 40 с | — |

> Формулы соответствуют `scripts/enemy.gd::_apply_type_stats` / `_recalc_stats`. Значения 1 уровня — расчётные, без давления мира.

### Поведение и ИИ

| Свойство | Значение |
|---|---|
| Умный / нейтральный / предпочитает короля | нет / да / нет |
| Кайт | `none` |
| Замедление ударом | нет |
| Рывок / реген | ×1.40 / 0.0%/с |
| Отступление | `never` (порог 0.00) |
| В волне охотится на короля | да |

Нейтрал-обманка: стоит до провокации (аггро 110), после удара — короткий рывок ×1.4; не отступает. Страх как подсистема в v1 не вводится.

### Спавн

| Свойство | Значение |
|---|---|
| Биомы | meadow |
| Давление | 0…∞ |
| Слоты волн | нет |
| Логова | нет |
| Роли охраны | нет |
| Обитатель биома / босс | да / нет |

Не в волнах (нейтрал); биом-население 1–2 у полей; позже страж POI/логово-пугало.

## Промпт монстра

Источник: [docs/wiki/MonsterRosterPrompts.md](../MonsterRosterPrompts.md#meadow_t2_3)
Заголовок: 3. Пугало-блуждун — T2, Луга

> Роль: обманная угроза · Боевая модель: стоит неподвижно, пугает рывком, слаб в бою

<details>
<summary>Показать текст промпта</summary>

```text
2D fantasy strategy game enemy sprite sheet, cute chibi cartoon style, hand-drawn digital painting. Clean thick dark-brown outlines (#2f2a1c), soft cel shading, smooth gradients, subtle painterly texture, muted earthy palette with one saturated accent color on key features, chunky readable silhouette, polished illustration, readable at small size. Flat neutral warm-gray background (#b5b5ae), no scenery, no environment, no ground shadow. Monster: Пугало-блуждун. Appearance: ожившее пугало из мешковины и соломы, перекошенная тыквенная голова. Biome flavor: Луга (tier 2/10). Role/behavior cue: обманная угроза; стоит неподвижно, пугает рывком, слаб в бою. Small simple shapes, low-threat silhouette. Full body, centered, exactly ONE character in each cell, feet on the same ground line. Sprite sheet: 4 columns (down, left, right, up) x 8 rows (idle, move, run, attack, shot, sniff, flee, rest), 32 cells, equal cell size, thin dark-gray grid lines, margins around the sheet, same camera angle and same scale in every cell, the SAME character in every cell, only the pose changes, weapon/colors/proportions never change. Generate at 1024x2048 or larger; final in-game cell 64x64 px. No pixel art, no 3D render, no photorealism, no blur, no complex background, no scenery, no scene shadow, no text, no labels, no watermark, no logo, no extra limbs, no cropped character, no different characters in different cells, no changing clothes or colors, no missing or morphing weapon, no neon or oversaturated colors, no several characters in one cell, no uneven grid, no transparent or checkerboard background.
```

</details>

См. также: [MonsterRosterPrompts.md#meadow_t2_3](../MonsterRosterPrompts.md#meadow_t2_3)

---
[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · [Ростер](../MonsterRoster.md) · [Данные JSON](../../../data/bestiary/monsters/enemy_wandering_scarecrow.json)
