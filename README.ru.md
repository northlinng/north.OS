<p align="center"><img src="docs/banners/hero.png" alt="north.OS: рабочий стол на Arch Linux + Hyprland с единой QML-оболочкой" width="100%"></p>

<p align="center">
  <a href="README.md">English</a> ·
  <a href="docs/ROADMAP.md">Роадмапа</a> ·
  <a href="docs/CHANGELOG.md">Список изменений</a> ·
  <a href="docs/ARCHITECTURE.md">Устройство</a> ·
  <a href="docs/CREDITS.md">Благодарности</a>
</p>

# north.OS

Рабочий стол на Arch Linux + Hyprland, собранный вокруг **одной** QML-оболочки вместо кучи отдельных панелей, меню и виджетов. Панель, лаунчер, дашборд, уведомления, экран блокировки, настройки, обзор столов, плеер, выбор обоев и карточки на столе живут в одном процессе, берут цвета из одной палитры и двигаются на одних и тех же пружинных анимациях.

> **Статус:** релиз-кандидат. Проверен на живой машине с Arch + Hyprland, идёт к 0.10.0. Шероховатости ещё есть, об ошибках пиши смело. Прошлое поколение проекта (на Waybar) лежит в ветке [`old`](../../tree/old).

![Рабочий стол north.OS](docs/desktop.jpg)

## Что тут есть

- **Одна оболочка.** Форк [caelestia-shell](https://github.com/caelestia-dots/shell) 2.5.0, наши модули в `shell/modules/northling/`.
- **Пять живых скинов:** Классика, Космос, Море, Минимализм, Арт. Меняются палитра, шрифты, скругления, анимации и рамки окон, у каждого свой анимированный стол.
- **Анимации везде:** каскады, пружины, крен при перетаскивании.
- **Карточки на столе:** часы, сессия, железо, напоминалки, цитаты, погода, песочница и (по желанию) помодоро. Двигаются, прячутся, стеклянные.
- **Всё нужное под рукой:** обзор столов с живыми окнами, большой плеер, выбор обоев, шпаргалка по клавишам и окно настроек (Nexus) со своей страницей north.OS.
- **Терминал в тон:** kitty перекрашивается вместе со скином.
- **Русский интерфейс** из коробки.

![Скины](docs/banners/skins.png)

## Установка

Запускай из TTY (например, Ctrl+Alt+F3):

    git clone https://github.com/northlinng/north.OS
    cd north.OS
    bash install.sh --dry-run   # сначала посмотреть, что будет сделано
    bash install.sh

Оболочка собирается из исходников через `paru -Bi`, первая сборка небыстрая. Если сборка упадёт, твои конфиги не тронуты. Всё заменяемое копируется в `~/.local/share/northling/backups/`, `bash uninstall.sh` возвращает как было.

Обновление (из TTY):

    northling update --full

## Горячие клавиши

| Клавиши | Что делает |
|---|---|
| Super+E | Файлы (neonexp; Super+Shift+E — Dolphin) |
| Super+R | Лаунчер (действия `>pkg`, `>clip`, `>skin`, `>calc`) |
| Super+I | Настройки |
| Super+Tab | Обзор столов |
| Super+W | Выбор обоев |
| Super+B | Большой плеер |
| Super+/ | Шпаргалка по клавишам |
| Super+T | Следующий скин |
| Super+V | История буфера обмена |
| Super+A / Super+N | Дашборд / уведомления |
| Super+L | Блокировка |
| Super+Q / E / C | Терминал / файлы / закрыть окно |
| Super+G | Игровой режим |
| Print / Shift+Print | Скриншот области / экрана |
| Ctrl+Alt+Del | Меню выключения |
| Ctrl+Super+Alt+R | Перезапуск оболочки |

## Настройка

    northling skin sea                  # сменить скин
    northling skin color primary '#8686fe'
    northling skin mode light
    northling skin motion jelly
    northling skin live off             # статичные обои вместо живой сцены
    northling skin glass off            # без прозрачности
    northling skin wall auto            # арт по времени суток

- **Город для погоды:** Настройки (Super+I) → north.OS → Погода, можно писать по-русски или по-английски.
- **Свои скины:** скопируй файл из `skins/` в `~/.config/northling/skins/`, поменяй `id` и цвета, запусти `northling skin <id>`.
- **Файлы настроек:** `~/.config/northling/northling.json` (наш), `~/.config/caelestia/shell.json` (оболочка).
- **Свои цитаты:** `~/.config/northling/quotes.json`.

Прочие команды: `northling update [--full] · skin · pkg · doctor · diag · wallpaper · shell restart|rebuild|log · snapshot · sddm · boot · sound · gamemode`.

## Что дальше

Следующий крупный апдейт — 0.10.0: сетка и свободный режим карточек с авто-раскладкой, светлые и тёмные варианты скинов, полностью русский интерфейс, тема SDDM, свои программы (файлы, калькулятор) и новые идеи из end-4/dots-hyprland. Подробности в [роадмапе](docs/ROADMAP.md).

## Благодарности и лицензии

north.OS стоит на плечах опенсорса: [caelestia-shell](https://github.com/caelestia-dots/shell) (soramanew), [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (идеи и вдохновение), [Hyprland](https://hyprland.org), [Quickshell](https://quickshell.org). Полный список в [docs/CREDITS.md](docs/CREDITS.md).

- `shell/` под [GPL-3.0](shell/LICENSE) (код caelestia-shell и наши дополнения).
- Шрифты в `assets/fonts/` под SIL OFL, тексты лицензий лежат рядом.
- Всё остальное под [MIT](LICENSE).
