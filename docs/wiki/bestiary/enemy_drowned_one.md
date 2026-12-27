# Утопленник-бродяга — `enemy_drowned_one`

[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · Биомы: [Топь](../Bestiary-bog.md) · [Ростер](../MonsterRoster.md)

**Tier 3** · роль: **хвататель** · статус: **готов (не внедрён)** · ассет: **доработать** · в игре: **нет**

`enemy_type`: `DROWNED_ONE` (индекс 10, planned_append_only)

## Описание

Медленный утопленник топи: хватает и замедляет цель, не отступает и держит линию.

**Заметки дизайна:** T3 болотный танк-лайт: 26 HP/4 dmg, медленный, держит и замедляет; не догоняет короля в волне — лучше в логове/охране. Ассет доработать.

Теги: `new`, `undead`, `controller`, `slow`, `bog`

## Ассет монстра

<img src="../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_drowned_one/enemy_drowned_one_preview.png" width="360" alt="Утопленник-бродяга — превью">

- [Лист 4×8 (sheet)](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_drowned_one/enemy_drowned_one_sheet.png)
- [Превью](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_drowned_one/enemy_drowned_one_preview.png)
- [Папка ассета](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_drowned_one/)
- [meta.json](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_drowned_one/meta.json)

Сетка: `4×8` · клетка в игре: **64×64 px** · нативный размер кадра: `170×177 px`

## Параметры

| Параметр | Базовое (JSON) | На 1 уровне |
|---|---:|---:|
| HP | 21 + Сила 5 | **26** |
| Урон | 2 + floor(Сила/2) | **4** |
| Скорость | 37 + Ловкость 1 | **38.0** |
| Задержка атаки | 1.32 − 0.02×Ловкость | **1.30 с** |
| Дальность атаки | 18 | — |
| Радиус агра/дома/поводка | 150 / 90 / 230 | — |
| Броня / бронепробитие | 1 / 0 | — |
| Опыт за убийство | 13 | — |
| Бонус к золоту | +2 | — |
| Пассивный опыт | каждые 45 с | — |

> Формулы соответствуют `scripts/enemy.gd::_apply_type_stats` / `_recalc_stats`. Значения 1 уровня — расчётные, без давления мира.

### Поведение и ИИ

| Свойство | Значение |
|---|---|
| Умный / нейтральный / предпочитает короля | нет / нет / нет |
| Кайт | `none` |
| Замедление ударом | ×0.75 на 1.5 с |
| Рывок / реген | ×1.00 / 0.0%/с |
| Отступление | `never` (порог 0.00) |
| В волне охотится на короля | да |

Очень медленный граббер: удар замедляет 0.75×/1.5с (H2); нежить — не отступает (H4).

### Спавн

| Свойство | Значение |
|---|---|
| Биомы | bog |
| Давление | 10…20 |
| Слоты волн | controller |
| Логова | bog_hollow |
| Роли охраны | нет |
| Обитатель биома / босс | да / нет |

Пулы волн топи P10–20 (контроллер ≤1); логово bog_hollow (resident/defender).

## Промпт монстра

Источник: [docs/wiki/MonsterRosterPrompts.md](../MonsterRosterPrompts.md#bog_t3_1)
Заголовок: 1. Утопленник-бродяга — T3, Топь

> Роль: нежить-медляк · Боевая модель: хватает и тянет, медленный

<details>
<summary>Показать текст промпта</summary>

```text
2D fantasy strategy game enemy sprite sheet, cute chibi cartoon style, hand-drawn digital painting. Clean thick dark-brown outlines (#2f2a1c), soft cel shading, smooth gradients, subtle painterly texture, muted earthy palette with one saturated accent color on key features, chunky readable silhouette, polished illustration, readable at small size. Flat neutral warm-gray background (#b5b5ae), no scenery, no environment, no ground shadow. Monster: Утопленник-бродяга. Appearance: раздувшийся утопленник в водорослях. Biome flavor: Топь (tier 3/10). Role/behavior cue: нежить-медляк; хватает и тянет, медленный. Small simple shapes, low-threat silhouette. Full body, centered, exactly ONE character in each cell, feet on the same ground line. Sprite sheet: 4 columns (down, left, right, up) x 8 rows (idle, move, run, attack, shot, sniff, flee, rest), 32 cells, equal cell size, thin dark-gray grid lines, margins around the sheet, same camera angle and same scale in every cell, the SAME character in every cell, only the pose changes, weapon/colors/proportions never change. Generate at 1024x2048 or larger; final in-game cell 64x64 px. No pixel art, no 3D render, no photorealism, no blur, no complex background, no scenery, no scene shadow, no text, no labels, no watermark, no logo, no extra limbs, no cropped character, no different characters in different cells, no changing clothes or colors, no missing or morphing weapon, no neon or oversaturated colors, no several characters in one cell, no uneven grid, no transparent or checkerboard background.
```

</details>

См. также: [MonsterRosterPrompts.md#bog_t3_1](../MonsterRosterPrompts.md#bog_t3_1)

---
[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · [Ростер](../MonsterRoster.md) · [Данные JSON](../../../data/bestiary/monsters/enemy_drowned_one.json)
