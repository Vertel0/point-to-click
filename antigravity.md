# antigravity.md — Передача проекта второму ИИ-агенту

Этот документ описывает текущее состояние игры **«Помни, что в коробке»** (Godot 4.7.2, `1920×1080`, 2D point-and-click хоррор-квест), что уже реализовано и проверено первым агентом, а также что нужно доделать второму агенту.

---

## 1. Что уже сделано первым агентом (готово и протестировано)

### Окружение и архитектура
- **Движок:** Godot `4.7.2.stable` (`C:/Users/Professional/Tools/Godot/godot.exe`) + установленный аддон `res://addons/godot_mcp` (`2026.11.04`).
- **Конфигурация:** [project.godot](project.godot) (`1920×1080`, `canvas_items`, `keep`), [default_bus_layout.tres](default_bus_layout.tres) (`Ambient`, `SFX`, `VO_Doctor_Muffled` с HighPass 300 Гц + LowPass 2200 Гц + Reverb, `VO_Clean`).
- **6 Autoload-синглтонов** (`scripts/autoload/`):
  - `GameState.gd` — флаги прогресса, `card_1_found..card_6_found`, `box1_seen..box8_seen`, `found_true_crane`, кеш `items.json` и `boxes.json`.
  - `InventoryManager.gd` — инвентарь (12 предметов), выбор/подсветка `#F5C542`.
  - `SubtitleManager.gd` — загрузка `data/subtitles.json` (35 реплик `vo_*`), рендер субтитров и скрамблинг при афазии.
  - `AudioManager.gd` — воспроизведение эмбиентов, SFX и VO; `play_vo(vo_id)` всегда вызывает `SubtitleManager.show_line(vo_id)`; встроенный fallback `.ogg` → `.wav`.
  - `GlitchManager.gd` — 4 шейдера (`post_horror`, `glitch_beep`, `aphasia_blur`, `left_hemifield`), блокер левой трети экрана (`x=0..640`), виртуальный онемевший курсор, паралич в `End_Bad`.
  - `SceneFlow.gd` — плавные переходы между сценами (`Color.BLACK` / `Color.WHITE`).

### Все 18 сцен и игровая логика
- **Core (`scenes/core/`):** `Main.tscn`, `TitleScreen.tscn`, `LocationBase.tscn`, `HUD.tscn`, `KeypadPopup.tscn`, `BoxInspectPopup.tscn`, компонент `Hotspot.gd` (рисование жёлтой рамки при наведении, в том числе на прозрачных зонах поверх фонов).
- **Локации и переходы (`scenes/locations/`):**
  1. `Loc1_Street.tscn` — 4 стены, табличка на столбе (`bg_loc1_N_fixed.png`), карточки №1–2 (вписаны в фоны), проволока, люк с монетой, таксофон (код `4815`), доска, Коробка №1. Выход в `Mini12_Entrance` защищён от софтлока (требуются `loc1_sign_fixed`, `card_1_found`, `card_2_found`, `loc1_phone_used`).
  2. `Mini12_Entrance.tscn` — почтовый ящик №14 (с дописанным `Код домофона: 4815` на квитанции), домофон `4815`, онемение курсора на замке, кнопка «← Назад на улицу».
  3. `Loc2_Home.tscn` — часы `21:47`, фото, записка Анны, батарейка, рюкзак (`bg_loc2_S_with_backpack.png`), автоответчик (карандаш + батарейка), ключница `2147`, карточка №3 (вписана в фон), Коробки №2 (шелест бумаги + тень птицы) и №3.
  4. `Mini23_Yard.tscn` — обучение «Правилу писка» на зонтике и соке, стекло, дверь машины.
  5. `Loc3_Car1.tscn` — анимация дворников, карточка №4 (вписана в фон), козырёк `104.7`, радио, отвёртка (не расходуется до `Mini34`), бардачок, Коробки №4 и №5, предохранитель.
  6. `Mini34_Gate.tscn` — ржавая щеколда, афазия 3.5 сек на вывеске, журнал `19:15`, вход.
  7. `Loc4_Kindergarten.tscn` — выпадение левого поля зрения (`x=0..640`), карточка №5 (вписана в фон), кубики, кроватка Лизы, тумбочка, календарь `06.04`, электрощиток с 3 тумблерами, кодовый замок `0604`, Коробка №6 и **истинная Коробка №7** (без писка, тишина, снятие гемианопсии и тёплый свет на 5 сек).
  8. `Mini45_Parking.tscn` — разбитая машина → крик → откат к целой машине через двор (`S`).
  9. `Loc5_Car2.tscn` — разговор с Лизой, Коробка №8, карточка №6, зеркало + ослепляющие фары + поворот руля вправо.
  10. `Loc6_OperatingRoom.tscn` — 6-кадровый стоп-моушн на `VO_Clean` (отключён хоррор-шейдер) + сетка выбора `2×4` из всех 8 коробок.
  11. `End_Bad.tscn` («Запертый») — паралич курсора, 4 сезона за окном, повзрослевшая Лиза с журавликом, рестарт.
  12. `End_Good.tscn` («Я здесь») — крупный план руки → движение пальцев → солнечная палата, вход Анны и Лизы, титры.

### Проведённые тесты
- `tests/VerifyScene.tscn` (`VERIFY_EXIT:0`) — инстанцирование всех 18 сцен, проверка JSON и ресурсов.
- `tests/VisualPlaythrough.tscn` (`VP3_EXIT:0`) — 97 реальных OpenGL-скриншотов с движением курсора и кликами мыши, визуально проверены все стены, рамки наведения и попапы.
- `tests/E2EPlaythroughTest.tscn` (`E2E3_EXIT:0`) — полный сквозной E2E-прогон до обеих концовок (`End_Good` и `End_Bad`) и возврата в `TitleScreen`.

---

## 2. Что нужно сделать второму агенту (в чём нужна помощь)

Подробные промпты, пути и референсы уже выписаны в [TODO.md](TODO.md) и [Sprites.md](Sprites.md). Основные задачи:

1. **Догенерировать 5 позиций через Nano Banana** (у первого агента закончилась квота `HTTP 429`):
   - `res://assets/backgrounds/bg_loc5_E_with_card.png` — вписать карточку домика в полуоткрытый бардачок на базе `bg_loc5_E.png` и переключить фон в `Loc5_Car2.gd` (убрав накладной `card_house.png` со сцены).
   - `res://assets/objects/obj_box7_closed.png` — жёлтая подарочная коробочка с солнышком (в освещении `bg_loc4_N.png`).
   - `res://assets/objects/obj_box5_closed.png` — пыльный пластиковый контейнер для заднего сиденья (в освещении `bg_loc3_S.png`).
   - `res://assets/objects/obj_box1_closed.png` — влажная обувная коробка у мусорного бака (в освещении `bg_loc1_W.png`; сейчас временно стоит затемнённый вариант от `obj_box6_closed.png`).
   - `res://assets/objects/obj_box8_closed.png` — бордовая подарочная коробочка с лентой в бардачке (в освещении `bg_loc5_E.png`).
   - *(Опционально)* открытые состояния коробок (`obj_box*_open.png`) через img2img от соответствующих `*_closed.png`.

2. **Озвучка `vo_loc3_alex_glovebox.wav`:**
   - Единственная реплика из `data/subtitles.json`, которой не было на Google Drive (сейчас звучит синтезированный плейсхолдер). Добавить реальную озвучку в `res://assets/audio/vo/vo_loc3_alex_glovebox.wav`.

3. **Улучшения UX и защита от софтлоков:**
   - Добавить удобный осмотр предметов инвентаря (например, ПКМ по слоту или кнопка осмотра открывает `BoxInspectPopup` с крупной иконкой и описанием — особенно полезно для квитанции `item_receipt`).
   - Проверить остальные мини-локации (`Mini23_Yard`, `Mini34_Gate`, `Mini45_Parking`) на возможность возврата назад или недопущение входа без нужных предметов (как уже сделано в `Loc1_Street` + `Mini12_Entrance`).
   - Живое аудио-тестирование в окне игры (проверить баланс громкости `Ambient`, `SFX`, `VO_Doctor_Muffled`, `VO_Clean`).

---

## 3. Команды для быстрой проверки после правок

- **Запуск игры в окне:**
  `C:\Users\Professional\Tools\Godot\Godot_v4.7.2-stable_win64.exe --path .`
- **Импорт новых ассетов без GUI:**
  `C:\Users\Professional\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --editor --path . --quit`
- **Сквозной E2E-тест (все сцены + обе концовки):**
  `C:\Users\Professional\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . "res://tests/E2EPlaythroughTest.tscn"`
- **Визуальный прогон со скриншотами (OpenGL):**
  `C:\Users\Professional\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe --path . "res://tests/VisualPlaythrough.tscn"`

После любых существенных правок обязательно обновляйте журнал в [AGENTS.md](AGENTS.md) и реестр в [Sprites.md](Sprites.md).
