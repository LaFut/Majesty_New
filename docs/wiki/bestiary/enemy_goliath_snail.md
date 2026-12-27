# Голиаф-улитка — `enemy_goliath_snail`

[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · Биомы: [Луга](../Bestiary-meadow.md) · [Ростер](../MonsterRoster.md)

**Tier 8** · роль: **осадный босс** · статус: **готов (не внедрён)** · ассет: **доработать** · в игре: **нет**

`enemy_type`: `GOLIATH_SNAIL` (индекс 21, planned_append_only)

## Описание

Голиаф-улитка лугов: осадный босс-стена с огромным запасом HP, слизью-замедлением и медленным давлением.

**Заметки дизайна:** T8 осадный уникальный босс: 260 HP/27 dmg/броня 3/скорость 30 (×2.5 HP и ×1.5 урона) — POI-страж, а не преследователь; кислотная дорожка в v2.

Теги: `new`, `construct`, `boss`, `tank`, `meadow`

## Ассет монстра

<img src="../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_goliath_snail/enemy_goliath_snail_preview.png" width="360" alt="Голиаф-улитка — превью">

- [Лист 4×8 (sheet)](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_goliath_snail/enemy_goliath_snail_sheet.png)
- [Превью](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_goliath_snail/enemy_goliath_snail_preview.png)
- [Папка ассета](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_goliath_snail/)
- [meta.json](../../../art/generated/incoming_gk_arts_reserv/sliced/enemy_goliath_snail/meta.json)

Сетка: `4×8` · клетка в игре: **96×96 px** · нативный размер кадра: `270×153 px`

## Параметры

| Параметр | Базовое (JSON) | На 1 уровне |
|---|---:|---:|
| HP | 250 + Сила 10 | **260** |
| Урон | 22 + floor(Сила/2) | **27** |
| Скорость | 29 + Ловкость 1 | **30.0** |
| Задержка атаки | 1.72 − 0.02×Ловкость | **1.70 с** |
| Дальность атаки | 26 | — |
| Радиус агра/дома/поводка | 180 / 90 / 200 | — |
| Броня / бронепробитие | 3 / 0 | — |
| Опыт за убийство | 60 | — |
| Бонус к золоту | +10 | — |
| Пассивный опыт | каждые 90 с | — |

> Формулы соответствуют `scripts/enemy.gd::_apply_type_stats` / `_recalc_stats`. Значения 1 уровня — расчётные, без давления мира.

### Поведение и ИИ

| Свойство | Значение |
|---|---|
| Умный / нейтральный / предпочитает короля | нет / нет / нет |
| Кайт | `none` |
| Замедление ударом | ×0.70 на 2.0 с |
| Рывок / реген | ×1.00 / 0.0%/с |
| Отступление | `never` (порог 0.00) |
| В волне охотится на короля | да |

Осадный танк: слизь замедляет 0.70×/2.0с (H2), не отступает; кислотная дорожка — новая подсистема, в v1 пропущена.

### Спавн

| Свойство | Значение |
|---|---|
| Биомы | meadow |
| Давление | 52…∞ |
| Слоты волн | нет |
| Логова | нет |
| Роли охраны | boss_poi |
| Обитатель биома / босс | нет / да |

Только луга: уникальный POI-босс «ракушечная впадина» (role=guard, boss_poi), не в волны; можно обойти (аггро 180, лиж 200).

## Промпт монстра

Источник: [docs/wiki/MonsterRosterPrompts.md](../MonsterRosterPrompts.md#meadow_t8_1)
Заголовок: 1. Голиаф-улитка — T8, Луга

> Роль: осадный танк · Боевая модель: очень много HP, кислотная дорожка, давит

<details>
<summary>Показать текст промпта</summary>

```text
2D fantasy strategy game enemy sprite sheet, cute chibi cartoon style, hand-drawn digital painting. Clean thick dark-brown outlines (#2f2a1c), soft cel shading, smooth gradients, subtle painterly texture, muted earthy palette with one saturated accent color on key features, chunky readable silhouette, polished illustration, readable at small size. Flat neutral warm-gray background (#b5b5ae), no scenery, no environment, no ground shadow. Monster: Голиаф-улитка. Appearance: гигантская улитка с каменным панцирем и кислотой. Biome flavor: Луга (tier 8/10). Role/behavior cue: осадный танк; очень много HP, кислотная дорожка, давит. Large boss-tier silhouette, menacing but stylized, bulky, battle-scarred, extra readable. Full body, centered, exactly ONE character in each cell, feet on the same ground line. Sprite sheet: 4 columns (down, left, right, up) x 8 rows (idle, move, run, attack, shot, sniff, flee, rest), 32 cells, equal cell size, thin dark-gray grid lines, margins around the sheet, same camera angle and same scale in every cell, the SAME character in every cell, only the pose changes, weapon/colors/proportions never change. Generate at 1024x2048 or larger; final in-game cell 96x96 px. No pixel art, no 3D render, no photorealism, no blur, no complex background, no scenery, no scene shadow, no text, no labels, no watermark, no logo, no extra limbs, no cropped character, no different characters in different cells, no changing clothes or colors, no missing or morphing weapon, no neon or oversaturated colors, no several characters in one cell, no uneven grid, no transparent or checkerboard background.
```

</details>

См. также: [MonsterRosterPrompts.md#meadow_t8_1](../MonsterRosterPrompts.md#meadow_t8_1)

---
[← Выбор биома](../Bestiary.md) · [Все монстры](../Bestiary-all.md) · [Ростер](../MonsterRoster.md) · [Данные JSON](../../../data/bestiary/monsters/enemy_goliath_snail.json)
