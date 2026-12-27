# Огр-камнелом — `enemy_ogre_flame`

[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · Биомы: [Каменистый кряж](../Bestiary-rocky_ridge.md) · [Ростер](../MonsterRoster.md)

**Tier 5** · роль: **брут** · статус: **готов (не внедрён)** · ассет: **доработать** · в игре: **нет**

`enemy_type`: `OGRE_FLAME` (индекс 15, planned_append_only)

## Описание

Огр-камнелом каменистого кряжа: тяжёлый брут с ударом дубиной, идёт к королю, но в охране держит позицию.

**Заметки дизайна:** T5 мини-брут: 40 HP/9 dmg/броня 2/pen 1; сильнее ROAD_RAIDER в ближнем бою, но позже BRUTE и без охоты за королём в волне. Ассет доработать.

Теги: `new`, `brute`, `heavy`, `rocky_ridge`

## Ассет монстра

<img src="../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_ogre_flame/enemy_ogre_flame_preview.png" width="360" alt="Огр-камнелом — превью">

- [Лист 4×8 (sheet)](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_ogre_flame/enemy_ogre_flame_sheet.png)
- [Превью](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_ogre_flame/enemy_ogre_flame_preview.png)
- [Папка ассета](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_ogre_flame/)
- [meta.json](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_ogre_flame/meta.json)

Сетка: `4×8` · клетка в игре: **64×64 px** · нативный размер кадра: `168×145 px`

## Параметры

| Параметр | Базовое (JSON) | На 1 уровне |
|---|---:|---:|
| HP | 34 + Сила 6 | **40** |
| Урон | 6 + floor(Сила/2) | **9** |
| Скорость | 38 + Ловкость 2 | **40.0** |
| Задержка атаки | 1.29 − 0.02×Ловкость | **1.25 с** |
| Дальность атаки | 22 | — |
| Радиус агра/дома/поводка | 220 / 110 / 280 | — |
| Броня / бронепробитие | 2 / 1 | — |
| Опыт за убийство | 22 | — |
| Бонус к золоту | +4 | — |
| Пассивный опыт | каждые 65 с | — |

> Формулы соответствуют `scripts/enemy.gd::_apply_type_stats` / `_recalc_stats`. Значения 1 уровня — расчётные, без давления мира.

### Поведение и ИИ

| Свойство | Значение |
|---|---|
| Умный / нейтральный / предпочитает короля | нет / нет / да |
| Кайт | `none` |
| Замедление ударом | нет |
| Рывок / реген | ×1.00 / 0.0%/с |
| Отступление | `default` (порог 0.30) |
| В волне охотится на короля | да |

Брут: prefers_king (H3), как BRUTE, но в role=guard за королём не охотится; «сбивает с ног» = pen 1 + урон, без оглушения.

### Спавн

| Свойство | Значение |
|---|---|
| Биомы | rocky_ridge |
| Давление | 20…32 |
| Слоты волн | heavy |
| Логова | ogre_cave |
| Роли охраны | poi |
| Обитатель биома / босс | да / нет |

Волны кряжа P20–32 только тяжёлым слотом (≤1 на волну, hunts_king=false); логово ogre_cave позже.

## Промпт монстра

Источник: [docs/wiki/MonsterRosterPrompts.md](../MonsterRosterPrompts.md#rocky_ridge_t5_1)
Заголовок: 1. Огр-камнелом — T5, Каменистый кряж

> Роль: брют · Боевая модель: удар дубиной, сбивает

<details>
<summary>Показать текст промпта</summary>

```text
2D fantasy strategy game enemy sprite sheet, cute chibi cartoon style, hand-drawn digital painting. Clean thick dark-brown outlines (#2f2a1c), soft cel shading, smooth gradients, subtle painterly texture, muted earthy palette with one saturated accent color on key features, chunky readable silhouette, polished illustration, readable at small size. Flat neutral warm-gray background (#b5b5ae), no scenery, no environment, no ground shadow. Monster: Огр-камнелом. Appearance: огр с каменной дубиной. Biome flavor: Каменистый кряж (tier 5/10). Role/behavior cue: брют; удар дубиной, сбивает. Mid-threat, clear combat silhouette. Full body, centered, exactly ONE character in each cell, feet on the same ground line. Sprite sheet: 4 columns (down, left, right, up) x 8 rows (idle, move, run, attack, shot, sniff, flee, rest), 32 cells, equal cell size, thin dark-gray grid lines, margins around the sheet, same camera angle and same scale in every cell, the SAME character in every cell, only the pose changes, weapon/colors/proportions never change. Generate at 1024x2048 or larger; final in-game cell 64x64 px. No pixel art, no 3D render, no photorealism, no blur, no complex background, no scenery, no scene shadow, no text, no labels, no watermark, no logo, no extra limbs, no cropped character, no different characters in different cells, no changing clothes or colors, no missing or morphing weapon, no neon or oversaturated colors, no several characters in one cell, no uneven grid, no transparent or checkerboard background.
```

</details>

См. также: [MonsterRosterPrompts.md#rocky_ridge_t5_1](../MonsterRosterPrompts.md#rocky_ridge_t5_1)

---
[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · [Ростер](../MonsterRoster.md) · [Данные JSON](../../../data/bestiary/monsters/enemy_ogre_flame.json)
