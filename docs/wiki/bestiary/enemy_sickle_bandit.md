# Косарь-разбойничек — `enemy_sickle_bandit`

[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · Биомы: [Луга](../Bestiary-meadow.md) · [Ростер](../MonsterRoster.md)

**Tier 4** · роль: **застрельщик** · статус: **готов (не внедрён)** · ассет: **принят** · в игре: **нет**

`enemy_type`: `SICKLE_BANDIT` (индекс 12, planned_append_only)

## Описание

Пеший застрельщик с косой: умный дуэлянт, держит дистанцию 34 px и отходит при сближении.

**Заметки дизайна:** T4 пеший дуэлянт: 26 HP/7 dmg/броня 1/pen 1; ближе, чем ROAD_RAIDER (range 170), но заметно больнее в упор.

Теги: `new`, `humanoid`, `skirmisher`, `melee`, `meadow`

## Ассет монстра

<img src="../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_sickle_bandit/enemy_sickle_bandit_preview.png" width="360" alt="Косарь-разбойничек — превью">

- [Лист 4×8 (sheet)](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_sickle_bandit/enemy_sickle_bandit_sheet.png)
- [Превью](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_sickle_bandit/enemy_sickle_bandit_preview.png)
- [Папка ассета](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_sickle_bandit/)
- [meta.json](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_sickle_bandit/meta.json)

Сетка: `4×8` · клетка в игре: **64×64 px** · нативный размер кадра: `199×145 px`

## Параметры

| Параметр | Базовое (JSON) | На 1 уровне |
|---|---:|---:|
| HP | 22 + Сила 4 | **26** |
| Урон | 5 + floor(Сила/2) | **7** |
| Скорость | 57 + Ловкость 5 | **62.0** |
| Задержка атаки | 1.15 − 0.02×Ловкость | **1.05 с** |
| Дальность атаки | 34 | — |
| Радиус агра/дома/поводка | 220 / 130 / 300 | — |
| Броня / бронепробитие | 1 / 1 | — |
| Опыт за убийство | 16 | — |
| Бонус к золоту | +3 | — |
| Пассивный опыт | каждые 45 с | — |

> Формулы соответствуют `scripts/enemy.gd::_apply_type_stats` / `_recalc_stats`. Значения 1 уровня — расчётные, без давления мира.

### Поведение и ИИ

| Свойство | Значение |
|---|---|
| Умный / нейтральный / предпочитает короля | да / нет / нет |
| Кайт | `backoff` (мин. дистанция 22) |
| Замедление ударом | нет |
| Рывок / реген | ×1.00 / 0.0%/с |
| Отступление | `default` (порог 0.30) |
| В волне охотится на короля | да |

Умный дуэлянт: range 34, короткий кайт-отход (H1), cd 1.05 — не снижать.

### Спавн

| Свойство | Значение |
|---|---|
| Биомы | meadow, old_road |
| Давление | 16…28 |
| Слоты волн | melee |
| Логова | нет |
| Роли охраны | нет |
| Обитатель биома / босс | да / нет |

Пулы волн лугов/старой дороги P16–28; биом-население 2–3; позже охрана ключей/клеток.

## Промпт монстра

Источник: [docs/wiki/MonsterRosterPrompts.md](../MonsterRosterPrompts.md#meadow_t4_3)
Заголовок: 3. Косарь-разбойничек — T4, Луга

> Роль: пеший застрельщик · Боевая модель: держит дистанцию серпом/косой, режет при сближении

<details>
<summary>Показать текст промпта</summary>

```text
2D fantasy strategy game enemy sprite sheet, cute chibi cartoon style, hand-drawn digital painting. Clean thick dark-brown outlines (#2f2a1c), soft cel shading, smooth gradients, subtle painterly texture, muted earthy palette with one saturated accent color on key features, chunky readable silhouette, polished illustration, readable at small size. Flat neutral warm-gray background (#b5b5ae), no scenery, no environment, no ground shadow. Monster: Косарь-разбойничек. Appearance: худой бандит в соломенной шляпе с кривой косой. Biome flavor: Луга (tier 4/10). Role/behavior cue: пеший застрельщик; держит дистанцию серпом/косой, режет при сближении. Mid-threat, clear combat silhouette. Full body, centered, exactly ONE character in each cell, feet on the same ground line. Sprite sheet: 4 columns (down, left, right, up) x 8 rows (idle, move, run, attack, shot, sniff, flee, rest), 32 cells, equal cell size, thin dark-gray grid lines, margins around the sheet, same camera angle and same scale in every cell, the SAME character in every cell, only the pose changes, weapon/colors/proportions never change. Generate at 1024x2048 or larger; final in-game cell 64x64 px. No pixel art, no 3D render, no photorealism, no blur, no complex background, no scenery, no scene shadow, no text, no labels, no watermark, no logo, no extra limbs, no cropped character, no different characters in different cells, no changing clothes or colors, no missing or morphing weapon, no neon or oversaturated colors, no several characters in one cell, no uneven grid, no transparent or checkerboard background.
```

</details>

См. также: [MonsterRosterPrompts.md#meadow_t4_3](../MonsterRosterPrompts.md#meadow_t4_3)

---
[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · [Ростер](../MonsterRoster.md) · [Данные JSON](../../../data/bestiary/monsters/enemy_sickle_bandit.json)
