# Заросший тролль — `enemy_moss_troll`

[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · Биомы: [Луга](../Bestiary-meadow.md) · [Ростер](../MonsterRoster.md)

**Tier 6** · роль: **регенерирующий танк** · статус: **готов (не внедрён)** · ассет: **принят** · в игре: **нет**

`enemy_type`: `MOSS_TROLL` (индекс 17, planned_append_only)

## Описание

Заросший тролль лугов: медленный регенерирующий танк с тяжёлым ударом и пробитием брони.

**Заметки дизайна:** T6 реген-танк: 68 HP/12 dmg/броня 2/pen 2; реген только вне боя, иначе волна с троллём на P36 становится непробиваемой.

Теги: `new`, `brute`, `tank`, `regen`, `heavy`, `meadow`

## Ассет монстра

<img src="../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_moss_troll/enemy_moss_troll_preview.png" width="360" alt="Заросший тролль — превью">

- [Лист 4×8 (sheet)](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_moss_troll/enemy_moss_troll_sheet.png)
- [Превью](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_moss_troll/enemy_moss_troll_preview.png)
- [Папка ассета](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_moss_troll/)
- [meta.json](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_moss_troll/meta.json)

Сетка: `4×8` · клетка в игре: **64×64 px** · нативный размер кадра: `159×144 px`

## Параметры

| Параметр | Базовое (JSON) | На 1 уровне |
|---|---:|---:|
| HP | 59 + Сила 9 | **68** |
| Урон | 8 + floor(Сила/2) | **12** |
| Скорость | 37 + Ловкость 1 | **38.0** |
| Задержка атаки | 1.42 − 0.02×Ловкость | **1.40 с** |
| Дальность атаки | 22 | — |
| Радиус агра/дома/поводка | 240 / 110 / 280 | — |
| Броня / бронепробитие | 2 / 2 | — |
| Опыт за убийство | 30 | — |
| Бонус к золоту | +4 | — |
| Пассивный опыт | каждые 70 с | — |

> Формулы соответствуют `scripts/enemy.gd::_apply_type_stats` / `_recalc_stats`. Значения 1 уровня — расчётные, без давления мира.

### Поведение и ИИ

| Свойство | Значение |
|---|---|
| Умный / нейтральный / предпочитает короля | нет / нет / да |
| Кайт | `none` |
| Замедление ударом | нет |
| Рывок / реген | ×1.00 / 1.0%/с |
| Отступление | `ratio` (порог 0.25) |
| В волне охотится на короля | да |

Брут-регент: prefers_king (H3), реген 1%/с только вне боя (H6, суммарно с логовом ≤2.5%/с), отступление при 25%.

### Спавн

| Свойство | Значение |
|---|---|
| Биомы | meadow |
| Давление | 36…52 |
| Слоты волн | heavy |
| Логова | troll_ravine |
| Роли охраны | нет |
| Обитатель биома / босс | да / нет |

Очень поздний тяжёлый слот волн лугов P36–52 (≤1, hunts_king=false); позже логово troll_ravine.

## Промпт монстра

Источник: [docs/wiki/MonsterRosterPrompts.md](../MonsterRosterPrompts.md#meadow_t6_3)
Заголовок: 3. Заросший тролль — T6, Луга

> Роль: регенерирующий танк · Боевая модель: медленный, бьёт тяжело, медленно восстанавливается вне огня

<details>
<summary>Показать текст промпта</summary>

```text
2D fantasy strategy game enemy sprite sheet, cute chibi cartoon style, hand-drawn digital painting. Clean thick dark-brown outlines (#2f2a1c), soft cel shading, smooth gradients, subtle painterly texture, muted earthy palette with one saturated accent color on key features, chunky readable silhouette, polished illustration, readable at small size. Flat neutral warm-gray background (#b5b5ae), no scenery, no environment, no ground shadow. Monster: Заросший тролль. Appearance: моховой тролль с корнями вместо волос. Biome flavor: Луга (tier 6/10). Role/behavior cue: регенерирующий танк; медленный, бьёт тяжело, медленно восстанавливается вне огня. Mid-threat, clear combat silhouette. Full body, centered, exactly ONE character in each cell, feet on the same ground line. Sprite sheet: 4 columns (down, left, right, up) x 8 rows (idle, move, run, attack, shot, sniff, flee, rest), 32 cells, equal cell size, thin dark-gray grid lines, margins around the sheet, same camera angle and same scale in every cell, the SAME character in every cell, only the pose changes, weapon/colors/proportions never change. Generate at 1024x2048 or larger; final in-game cell 64x64 px. No pixel art, no 3D render, no photorealism, no blur, no complex background, no scenery, no scene shadow, no text, no labels, no watermark, no logo, no extra limbs, no cropped character, no different characters in different cells, no changing clothes or colors, no missing or morphing weapon, no neon or oversaturated colors, no several characters in one cell, no uneven grid, no transparent or checkerboard background.
```

</details>

См. также: [MonsterRosterPrompts.md#meadow_t6_3](../MonsterRosterPrompts.md#meadow_t6_3)

---
[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · [Ростер](../MonsterRoster.md) · [Данные JSON](../../../data/bestiary/monsters/enemy_moss_troll.json)
