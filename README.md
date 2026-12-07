# Northling Arch :3

Arch Linux + Hyprland с одной оболочкой на QML вместо набора отдельных панелей и меню.
**Версия 0.2.0-alpha.1.** Это альфа: на живой системе её ещё не запускали. Прежняя версия лежит в ветке [`old`](../../tree/old).

## Что внутри
- **Northling Shell** (`shell/`): форк [caelestia-shell](https://github.com/caelestia-dots/shell) 2.5.0. Панель, лаунчер, дашборд, уведомления, обои, блокировка.
- **Желе:** панели пружинят (`appearance.deformScale`), окна колышутся при перетаскивании, Hyprland анимирует пружинами.
- **Палитра Northling Midnight** и шрифт Nunito.

## Установка
Только из TTY (Ctrl+Alt+F3):

```sh
git clone https://github.com/northlinng/nyarch && cd nyarch
bash install.sh --dry-run   # посмотреть, что будет
bash install.sh
```

Оболочка собирается из исходников (`paru -Bi`), первый раз это долго. Если сборка упала, конфиги не меняются.

**Переход с 0.1.x:** тоже из TTY, `northling update --full`.

## Клавиши
| Клавиши | Действие |
|---|---|
| Super+R | Лаунчер (`>` действия) |
| Super+A | Дашборд |
| Super+N | Уведомления |
| Super+L | Блокировка |
| Super+V | Буфер обмена |
| Super+Q / E / C | Терминал / файлы / закрыть |
| Super+G | Игровой режим |
| Print / Shift+Print | Скриншот области / экрана |
| Ctrl+Alt+Del | Меню питания |
| Ctrl+Super+Alt+R | Перезапуск оболочки |

## Команды
`northling update [--full]` · `doctor` · `diag` · `wallpaper` · `shell restart|rebuild|log|midnight` · `snapshot` · `sddm` · `boot` · `sound` · `gamemode`

Настройки оболочки: `~/.config/caelestia/shell.json` (твои правки обновление не затирает).
Анимации окон: `~/.config/hypr/hyprland.lua` (перезаписывается при обновлении).

## Откат
`bash uninstall.sh` вернёт прежние файлы из бэкапа. Бэкапы: `~/.local/share/northling/backups/`.

## Дальше по плану
Скины (Классика, Космос, Море, Минимализм, Арт) с интерактивным фоном, док, поиск по AUR в лаунчере.

## Лицензии
`shell/` под [GPL-3.0](shell/LICENSE) (код caelestia-shell). Остальное под [MIT](LICENSE).
