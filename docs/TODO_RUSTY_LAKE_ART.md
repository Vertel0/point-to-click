# Rusty Lake Art Overhaul — Статус и оставшиеся фоны

> **Стилевой референс (обязательно прикладывать в контекст Nano Banana):**
> `docs/rusty_lake_style_sheet.jpg` (официальные скриншоты *Cube Escape Collection*, *Cube Escape: Paradox*, *Underground Blossom*, *Rusty Lake: Roots*).
>
> **Правила стиля:**
> - Чистый минималистичный 2D анимационный стиль Rusty Lake: чёткая чёрная тушевая обводка (`2–4px`), ровные гуашево-акварельные заливки с лёгкой бумажной фактурой.
> - Без грязно-коричневой «постапокалиптической» замусоренности и облупленного гранжа.
> - Насыщенные, эмоциональные цветовые палитры (глубокий индиго/бирюза, тёплый янтарь, винтажный шалфей, пастельный детский сад с яркими акцентами).
> - Сохранять точное расположение всех интерактивных зон из текущих `assets/backgrounds/*.png`.

## Готово (перегенерировано в Nano Banana с референсами Rusty Lake)
- [x] `bg_title_screen.png`
- [x] `bg_loc1_N.png` + `bg_loc1_N_fixed.png`
- [x] `bg_loc1_E.png` + `bg_loc1_E_with_card.png`
- [x] `bg_loc1_S.png` + `bg_loc1_S_with_card.png`
- [x] `bg_loc1_W.png`
- [x] `bg_loc2_N.png`
- [x] `bg_loc2_E.png`
- [x] `bg_loc2_S_with_backpack.png`
- [x] `bg_loc2_W.png` + `bg_loc2_W_with_card.png`
- [x] `bg_loc3_E.png`

## Осталось перегенерировать в Nano Banana (приостановлено из-за лимита квоты 429)
Для каждого файла подать в Nano Banana 2 изображения: `docs/rusty_lake_style_sheet.jpg` (стиль) + текущий файл `assets/backgrounds/<name>.png` (композиция):
- [ ] `bg_mini12_N.png` — подъезд (винтажный мятно-кремовый + охра почтовых ящиков, синяя дверь и домофон)
- [ ] `bg_mini12_E.png` — дверь квартиры №14 (бордовая дерматиновая дверь с латунным замком)
- [ ] `bg_loc2_kidsroom_floor.png` + `bg_loc2_kidsroom_solved.png` — детская комната (звёздные обои, комод с 5 кругами, тёплый ночник, чёткий меловой контур и яркая красная краска в `solved`)
- [ ] `bg_mini23_N.png` + `bg_mini23_E.png` — дождливый двор с синим седаном и окно машины
- [ ] `bg_loc3_N.png` + `bg_loc3_N_with_card.png`, `bg_loc3_S.png`, `bg_loc3_W.png` — салон машины (в палитре нового `bg_loc3_E.png`)
- [ ] `bg_mini34_N.png` + `bg_mini34_E.png` — калитка и вход в детский сад «Солнышко»
- [ ] `bg_loc4_N.png`, `bg_loc4_E.png` + `bg_loc4_E_with_card.png`, `bg_loc4_S.png`, `bg_loc4_W.png` — пастельно-цветной ностальгический детский сад
- [ ] `bg_mini45_N_wreck.png`, `bg_mini45_N_clean.png`, `bg_mini45_S.png` — парковка после дождя
- [ ] `bg_loc5_N.png`, `bg_loc5_E.png` + `bg_loc5_E_with_card.png`, `bg_loc5_S.png`, `bg_loc5_W.png`, `obj_loc5_liza.png` — поездка с Лизой в жёлтом дождевике
- [ ] `bg_end_good_ward.png` + `obj_end_good_anna_liza.png` — солнечная палата хорошей концовки
