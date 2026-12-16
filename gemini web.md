# gemini web.md — Лог работы агента Gemini Web («Помни, что в коробке»)

> **Назначение файла:** Журнал работы агента **Gemini Web** для параллельной разработки с агентом **Antigravity** (`antigravity.md`). Здесь зафиксированы все сгенерированные ассеты, правки в коде/сценах, решения по предотвращению конфликтов слияния и ссылки на Google Drive.

---

## 1. Ссылки на мастер-ресурсы (Google Drive)

- **Дизайн-документ v3.0 (полный план, сценарий, 100% синхронизация субтитров и VO):**  
  https://docs.google.com/document/d/1QpuK2Yx--BLl5On5pM5urx3e_PQ6G_9ar1tffqTuuyk/edit
- **Корневая папка ассетов `Horror_Quest_Assets`:**  
  https://drive.google.com/drive/folders/1UUzaqs4ON5Y0Yy2XMsvjx5Vu1ZGMAeKc
- **Кат-сцены (`cutscenes/` — 46 кадров stop-motion, 1920×1080):**  
  https://drive.google.com/drive/folders/1Z6fV5BUP8FJ20pfXPmaIqNEF-wQ3Ol3X
  - `01_car_with_liza` (15 кадров): https://drive.google.com/drive/folders/1i17rzmURiv_Z--NeebyrWQnjGlD7V2H0
  - `02_operating_room` (16 кадров): https://drive.google.com/drive/folders/12RFPFoU42nTpyvCuXajscjf3zn0T-oAJ
  - `03_bad_ending` (15 кадров): https://drive.google.com/drive/folders/1p44Cx-FQXZY_MnznzXjg8arHATD42VGC
- **Отдельные спрайты объектов (`objects/`):**  
  https://drive.google.com/drive/folders/1pNB_c7kXKuS1s1-JdMTemR--R7PQkKZT

---

## 2. Что было сделано Gemini Web (до и в рамках текущей интеграции)

### 2.1. Ассеты, сгенерированные и синхронизированные с Google Drive в репозиторий
1. **Фоны (43 шт., `1920×1080`):**
   - Базовые 42 фона (уже перенесены Antigravity) + **новый `assets/backgrounds/bg_loc5_E_with_card.png`** (закрыт п. 1 `TODO.md`): точная img2img-копия `bg_loc5_E.png` с естественно вложенной в полуоткрытый бардачок карточкой №6 «Домик».
2. **Озвучка VO (35/35 файлов, 100% синхронизация с `data/subtitles.json`):**
   - Сгенерирована и добавлена недостающая русская озвучка **`assets/audio/vo/vo_loc3_alex_glovebox.wav`** («Бардачок заклинило… нужно поддеть чем-нибудь плоским.» — закрыт п. 3.1 `TODO.md`).
   - В `data/subtitles.json` обновлена **31 строка**, чтобы все 35 субтитров дословно совпадали с реально произносимым аудио.
3. **Стоп-моушен кат-сцены в стиле визуальной новеллы (46 кадров `1920×1080` JPEG):**
   - `assets/cutscenes/01_car_with_liza/cs1_car_01.jpg .. cs1_car_15.jpg` (15 кадров — поездка с Лизой, ослепляющие фары, столкновение, белая вспышка).
   - `assets/cutscenes/02_operating_room/cs2_or_01.jpg .. cs2_or_16.jpg` (16 кадров — пробуждение под лампой, 6 карточек Бостонского теста, мониторы/коагулятор, кортикальный электрод, новость медсестры о Лизе, доктор Орлов).
   - `assets/cutscenes/03_bad_ending/cs3_bad_01.jpg .. cs3_bad_15.jpg` (15 кадров с жёсткой привязкой композиции — смена времён года за окном палаты и визит Лизы).
4. **Спрайты коробок из `TODO.md` п. 2 (11 RGBA PNG в `assets/objects/`):**
   - Заменены все 11 коробок (закрытые + открытые состояния) с цветовой/световой интеграцией под палитру своих сцен:
     `obj_box1_closed.png`, `obj_box1_open.png`, `obj_box3_tin_open.png`, `obj_box4_open.png`, `obj_box5_closed.png`, `obj_box5_open.png`, `obj_box6_open.png`, `obj_box7_closed.png`, `obj_box7_open.png`, `obj_box8_closed.png`, `obj_box8_open.png`.
   - **Важное архитектурное правило (согласовано с `antigravity.md`):** все 53 прозрачных `16×16` плейсхолдера для объектов, уже нарисованных прямо на фонах, **сохранены нетронутыми**, чтобы поверх фоновой мебели не появлялись «левитирующие» спрайты. Полная библиотека из 44 отдельных спрайтов пропсов сложена в `assets/objects/prop_library/` (для опциональных попапов/зумов).
5. **Hover-спрайты для всех интерактивных объектов (44 файла `*_hover.png` в `assets/objects/`):**
   - Для каждого видимого интерактивного спрайта сгенерирован парный `*_hover.png` с мягким золотистым контуром `#F5C542`, лёгким повышением яркости (`+13%`) и микро-подъёмом — больше никаких грубых жёлтых прямоугольников.

### 2.2. Изменения в коде и сценах Godot 4
1. **`scripts/components/Hotspot.gd`:**
   - Полностью удалена жёлтая прямоугольная рамка `draw_rect(...)`.
   - При загрузке состояния автоматически ищется `path.get_basename() + "_hover.png"` и назначается в `texture_hover`.
   - Добавлена плавная Tween-анимация наведения: лёгкий подъём на `-4 px`, масштаб `×1.035` и мягкая подсветка.
   - Для прозрачных `16×16` зон, врисованных в фон, вместо прямоугольника рисуется мягкое органичное радиальное золотистое свечение (слоистые полупрозрачные круги с плавным fade-in/out).
2. **`scripts/locations/Loc5_Car2.gd` + `scenes/locations/Loc5_Car2.tscn`:**
   - Подключена подмена фона `bg_loc5_E_with_card.png` ↔ `bg_loc5_E.png` после разговора с Лизой и после сбора карточки №6; очищены `state_textures` у `obj_card_house` и выставлен точный прямоугольник по пиксельной маске (`530,375..715,505`).
   - Исправлен найденный при аудите баг перекрытия: `obj_box8_giftbox` перенесён с `540,450..740,600` (где он наползал на карточку и «висел» поверх откинутой крышки бардачка) на коврик пассажирского места `510,640..710,790`.
   - В `_trigger_crash()` встроена 15-кадровая стоп-моушен кат-сцена `01_car_with_liza` (создаётся через динамический `CanvasLayer`, чтобы не конфликтовать с `.tscn`), после чего происходит переход в `Loc6_OperatingRoom.tscn`.
3. **`scripts/locations/Loc6_OperatingRoom.gd`:**
   - 6-кадровая последовательность заменена на полную 16-кадровую стоп-моушен кат-сцену `02_operating_room` с плавным кроссфейдом (`0.45 с`), эффектом Ken Burns (`1.0 → 1.025`) и синхронизацией всех VO, SFX и выпадения левого поля зрения.
4. **`scripts/locations/End_Bad.gd`:**
   - Подключена полная 15-кадровая кат-сцена `03_bad_ending` с плавным кроссфейдом (слой `_front_frame` добавляется программно, без ломки `End_Bad.tscn`).
5. **`scripts/components/HUD.gd` + `scripts/components/LocationBase.gd` (закрыт п. 3.2 `TODO.md`):**
   - Добавлен осмотр любого предмета инвентаря по **ПКМ** на слоте нижней панели (открывает `BoxInspectPopup` с крупной иконкой, названием и описанием; подсказка `(ПКМ — осмотреть)` добавлена в tooltip и строку статуса).
6. **`scripts/locations/Loc3_Car1.gd` (закрыт п. 3.3 `TODO.md`):**
   - Исправлен софтлок: игрок больше не может выйти из машины в `Mini34_Gate.tscn`, не подобрав `item_screwdriver` из кармана двери (иначе в `Mini34_Gate` невозможно открыть задвижку калитки).

---

## 3. Проверка и аудит проекта

Поскольку в облачном контейнере отсутствует установленный бинарник Godot 4.7.2, выполнен полный автоматический аудит целостности проекта и верстки сцен:
- **Все 380 ссылок `res://`** в `.gd`, `.tscn`, `.json` проверены: **0 битых ссылок** в игровых файлах (8 строк в шаблонах/доках плагина `addons/godot_mcp/` к игре не относятся).
- **Аудио и субтитры:** 35/35 ключей `data/subtitles.json` ↔ 35/35 реальных `.wav` в `assets/audio/vo/`.
- **Спрайты и hover-пары:** 44/44 интерактивных спрайта имеют парные `*_hover.png`; все 53 фоновых `16×16` хотспота сохранены.
- **Кат-сцены:** 46/46 кадров (`15 + 16 + 15`), все `1920×1080`.
- **Геометрия сцен (поиск перекрытий и «левитирующих» объектов):** проверены все `scenes/locations/*.tscn`, найдено и устранено единственное реальное перекрытие (`Loc5_Car2.tscn`: `obj_box8_giftbox` ↔ `obj_card_house`).

---

## 4. Рекомендации для Antigravity при следующем запуске

1. После `git pull` прогнать `godot --headless --path . res://tests/VerifyScene.tscn` и `res://tests/E2EPlaythroughTest.tscn` (при необходимости подкрутить таймер ожидания в E2E-тесте с учётом длительности 15/16-кадровых кат-сцен в `Loc5_Car2`, `Loc6_OperatingRoom` и `End_Bad`).
2. Прокликать в живом окне (`F5`):
   - Наведение курсора на отдельные спрайты (hover-текстура + подъём) и на врисованные зоны (мягкое радиальное свечение).
   - ПКМ по слоту инвентаря (осмотр `item_receipt` и др.).
   - Появление карточки в бардачке `Loc5_Car2` и проигрывание всех трёх новых кат-сцен.
3. При желании использовать спрайты из `assets/objects/prop_library/` для попапов крупного плана, не заменяя `16×16` прозрачные зоны на стенах.

---

## 5. Реализация PR `feat/kids-room-puzzle-spec` — загадка детской комнаты (`Loc2_KidsRoom.tscn`)

Ветка `origin/feat/kids-room-puzzle-spec` смерджена в `main`, а ТЗ `docs/KIDS_ROOM_PUZZLE_SPEC.md` реализовано целиком:

- **Новые фоны (`1920×1080` PNG):**
  - `assets/backgrounds/bg_loc2_kidsroom_floor.png` — полумрак детской, низкая тумбочка с 5 кругами под игрушки, прерывистые меловые чёрточки на полу и листок на столике.
  - `assets/backgrounds/bg_loc2_kidsroom_solved.png` — строгий img2img от `bg_loc2_kidsroom_floor.png`: 4 игрушки на тумбочке (`1, 2, 3, 5`), разбившийся керамический домик на полу, лужа красной краски, латунный ключ и чёткий меловой контур лежащего тела.
- **Новые спрайты (`assets/objects/` + парные `*_hover.png`) и иконки (`assets/ui/`):**
  - `obj_toy_clock.png`, `obj_toy_butterfly.png`, `obj_toy_drum.png`, `obj_toy_house.png`, `obj_toy_sticks.png`, `obj_loc2_latch_key_floor.png`, `obj_loc2_rhyme_note.png` (+ 7 `*_hover.png`).
  - `icon_toy_clock.png`, `icon_toy_butterfly.png`, `icon_toy_drum.png`, `icon_toy_house.png`, `icon_toy_sticks.png`, `icon_apartment_latch_key.png`.
- **Новое аудио (`assets/audio/`):**
  - 3 SFX: `sfx_toy_pickup.wav`, `sfx_toy_place.wav`, `sfx_toy_fall_shatter.wav`.
  - 7 русских реплик VO (`vo_loc2_toy_01..05.wav`, `vo_loc2_toy_wrong.wav`, `vo_loc2_alex_outline.wav`) + 100% синхронные записи в `data/subtitles.json` (всего 42 реплики).
- **Сцены, скрипты и тесты:**
  - `data/items.json` — добавлены 6 новых предметов (всего 18).
  - `scenes/locations/Loc2_KidsRoom.tscn` + `scripts/locations/Loc2_KidsRoom.gd` — 5 слотов на тумбочке, промежуточные тени на полу, считалочка Лизы в `BoxInspectPopup`, проверка порядка, мигание света и разбивание домика, подбор `item_apartment_latch_key`, возврат в квартиру.
  - `scenes/locations/Loc2_Home.tscn` + `scripts/locations/Loc2_Home.gd` — поэтапный спавн 5 игрушек после прочтения записки Анны, вход в детскую через дверной проём на `Wall_W`, требование `loc2_kidsroom_solved` + `item_apartment_latch_key` на выходной двери.
  - `tests/E2EPlaythroughTest.gd` и `tests/VisualPlaythrough.gd` — обновлены под полный проход 5 игрушек и детской комнаты, а также таймауты 15/16-кадровых кат-сцен.
