# Костяной дракончик болот — `enemy_bone_dragonkin`

[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · Биомы: [Топь](../Bestiary-bog.md) · [Ростер](../MonsterRoster.md)

**Tier 8** · роль: **элитный босс** · статус: **готов (не внедрён)** · ассет: **доработать** · в игре: **нет**

`enemy_type`: `BONE_DRAGONKIN` (индекс 20, planned_append_only)

## Описание

Костяной дракончик болот: летающая элита-мини-босс с ядовитым дыханием (pen 3) и кайтом вокруг POI.

**Заметки дизайна:** T8 летающий уникальный босс: 260 HP/27 dmg/броня 2/pen 3/скорость 66 (×2.5 HP и ×1.5 урона); лиж 420 ограничивает кайт вокруг POI.

Теги: `new`, `undead`, `boss`, `elite`, `ranged`, `flying`, `bog`

## Ассет монстра

<img src="../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_bone_dragonkin/enemy_bone_dragonkin_preview.png" width="360" alt="Костяной дракончик болот — превью">

- [Лист 4×8 (sheet)](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_bone_dragonkin/enemy_bone_dragonkin_sheet.png)
- [Превью](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_bone_dragonkin/enemy_bone_dragonkin_preview.png)
- [Папка ассета](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_bone_dragonkin/)
- [meta.json](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_bone_dragonkin/meta.json)

Сетка: `4×8` · клетка в игре: **96×96 px** · нативный размер кадра: `227×176 px`

## Параметры

| Параметр | Базовое (JSON) | На 1 уровне |
|---|---:|---:|
| HP | 252 + Сила 8 | **260** |
| Урон | 23 + floor(Сила/2) | **27** |
| Скорость | 60 + Ловкость 6 | **66.0** |
| Задержка атаки | 1.72 − 0.02×Ловкость | **1.60 с** |
| Дальность атаки | 150 | — |
| Радиус агра/дома/поводка | 320 / 150 / 420 | — |
| Броня / бронепробитие | 2 / 3 | — |
| Опыт за убийство | 58 | — |
| Бонус к золоту | +10 | — |
| Пассивный опыт | каждые 80 с | — |

> Формулы соответствуют `scripts/enemy.gd::_apply_type_stats` / `_recalc_stats`. Значения 1 уровня — расчётные, без давления мира.

### Поведение и ИИ

| Свойство | Значение |
|---|---|
| Умный / нейтральный / предпочитает короля | да / нет / нет |
| Кайт | `backoff` |
| Замедление ударом | нет |
| Рывок / реген | ×1.00 / 0.0%/с |
| Отступление | `never` (порог 0.00) |
| В волне охотится на короля | да |

Элита-босс: range 150, кайт H1, pen 3 (яд), не отступает; никогда не в волнах; цель — гоблины/король только в своём POI (guard).

### Спавн

| Свойство | Значение |
|---|---|
| Биомы | bog |
| Давление | 52…∞ |
| Слоты волн | нет |
| Логова | нет |
| Роли охраны | boss_poi |
| Обитатель биома / босс | нет / да |

Только топь: уникальный POI-босс «болотное кладбище» (role=guard, boss_poi), не в волнах/стартовой экспедиции.

## Промпт монстра

Источник: [docs/wiki/MonsterRosterPrompts.md](../MonsterRosterPrompts.md#bog_t8_2)
Заголовок: 2. Костяной дракончик болот — T8, Топь

> Роль: летающий яд · Боевая модель: ядовитое облако, пикирование

<details>
<summary>Показать текст промпта</summary>

```text
2D fantasy strategy game enemy sprite sheet, cute chibi cartoon style, hand-drawn digital painting. Clean thick dark-brown outlines (#2f2a1c), soft cel shading, smooth gradients, subtle painterly texture, muted earthy palette with one saturated accent color on key features, chunky readable silhouette, polished illustration, readable at small size. Flat neutral warm-gray background (#b5b5ae), no scenery, no environment, no ground shadow. Monster: Костяной дракончик болот. Appearance: костлявый дракончик с болотной слизью. Biome flavor: Топь (tier 8/10). Role/behavior cue: летающий яд; ядовитое облако, пикирование. Large boss-tier silhouette, menacing but stylized, bulky, battle-scarred, extra readable. Full body, centered, exactly ONE character in each cell, feet on the same ground line. Sprite sheet: 4 columns (down, left, right, up) x 8 rows (idle, move, run, attack, shot, sniff, flee, rest), 32 cells, equal cell size, thin dark-gray grid lines, margins around the sheet, same camera angle and same scale in every cell, the SAME character in every cell, only the pose changes, weapon/colors/proportions never change. Generate at 1024x2048 or larger; final in-game cell 96x96 px. No pixel art, no 3D render, no photorealism, no blur, no complex background, no scenery, no scene shadow, no text, no labels, no watermark, no logo, no extra limbs, no cropped character, no different characters in different cells, no changing clothes or colors, no missing or morphing weapon, no neon or oversaturated colors, no several characters in one cell, no uneven grid, no transparent or checkerboard background.
```

</details>

См. также: [MonsterRosterPrompts.md#bog_t8_2](../MonsterRosterPrompts.md#bog_t8_2)

---
[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · [Ростер](../MonsterRoster.md) · [Данные JSON](../../../data/bestiary/monsters/enemy_bone_dragonkin.json)
