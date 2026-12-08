# Northling Arch :3

Arch Linux + Hyprland с одной оболочкой на QML вместо набора отдельных панелей и меню.
**Версия 0.3.0-alpha.1.** Это альфа: на настоящем Arch с Hyprland её ещё не запускали, оболочка проверялась на виртуальном экране. Прежняя версия лежит в ветке [`old`](../../tree/old).

![Пять скинов](docs/skins.jpg)

## Пять скинов
| Скин | Что на рабочем столе | Что можно делать мышкой | Шрифт |
|---|---|---|---|
| **Классика** | пузыри и облака | пузыри уворачиваются, клик лопает их в сердечки и `nya~` | Nunito |
| **Космос** | звёзды с параллаксом, планета | клик запускает комету | Unbounded + Nunito |
| **Море** | волны и кораблик, небо по времени суток | вода тянется за курсором, клик пускает круги, кораблик плывёт туда | Comfortaa |
| **Минимализм** | ровный фон и пятно света | свет идёт за курсором; все цвета настраиваются | Rubik |
| **Арт** | лист бумаги и самолётики | рисуй мышкой, клик ставит кляксу | Caveat + Nunito |

Скин меняет палитру, шрифты, скругления, характер пружин и рамки окон. Переключить: **Super+T** (по кругу), **Super+R → `>skin`** или `northling skin sea`.

Живой фон замирает, когда на столе есть окна.

## Что внутри
- **Northling Shell** (`shell/`): форк [caelestia-shell](https://github.com/caelestia-dots/shell) 2.5.0: панель, лаунчер, дашборд, уведомления, обои, блокировка. Наше лежит в `shell/modules/northling/`.
- **Панель снизу:** меню и рабочие столы слева, приложения в центре, трей, статус и часы справа. Значки увеличиваются под курсором, правая кнопка закрепляет и открепляет.
  Клик по часам открывает дашборд, по статусу или в самый правый нижний угол экрана — быстрые переключатели.
- **Лаунчер:** `>pkg имя` ищет в репозиториях и AUR, `>clip` история буфера, `>skin` скины, `>calc` калькулятор.
- **Желе:** панели пружинят, окна колышутся при перетаскивании.

## Установка
Только из TTY (Ctrl+Alt+F3):

```sh
git clone https://github.com/northlinng/nyarch && cd nyarch
bash install.sh --dry-run   # посмотреть, что будет
bash install.sh
```

Оболочка собирается из исходников (`paru -Bi`), первый раз это долго. Если сборка упала, конфиги не меняются.

**Уже стоит прежняя версия:** тоже из TTY, `northling update --full`.

## Клавиши
| Клавиши | Действие |
|---|---|
| Super+R | Лаунчер (`>` действия) |
| Super+T | Следующий скин |
| Super+V | Буфер обмена |
| Super+A | Дашборд |
| Super+N | Уведомления |
| Super+L | Блокировка |
| Super+Q / E / C | Терминал / файлы / закрыть |
| Super+G | Игровой режим |
| Print / Shift+Print | Скриншот области / экрана |
| Ctrl+Alt+Del | Меню питания |
| Ctrl+Super+Alt+R | Перезапуск оболочки |

## Настройка
```sh
northling skin color primary '#ff8800'   # background text primary secondary tertiary
northling skin mode light                # светлый Минимализм
northling skin motion jelly              # soft | bouncy | jelly | auto
northling skin live off                  # статичный фон
northling skin phrases off               # без каомодзи
northling skin dock off                  # убрать значки приложений из панели
```

- Свой скин: скопируй любой JSON из `skins/` в `~/.config/northling/skins/`, поменяй `id` и цвета, потом `northling skin <id>`.
- Настройки Northling: `~/.config/northling/northling.json` (в том числе `pauseWhenCovered` и закреплённые в панели приложения).
- Свои обои из лаунчера (`>wallpaper`) выключают живую сцену. Вернуть: выбрать скин заново.
- Настройки оболочки: `~/.config/caelestia/shell.json`.

## Команды
`northling update [--full]` · `skin` · `pkg` · `doctor` · `diag` · `wallpaper` · `shell restart|rebuild|log` · `snapshot` · `sddm` · `boot` · `sound` · `gamemode`

## Откат
`bash uninstall.sh` вернёт прежние файлы из бэкапа. Бэкапы: `~/.local/share/northling/backups/`.

## Лицензии
`shell/` под [GPL-3.0](shell/LICENSE) (код caelestia-shell). Шрифты в `assets/fonts/` под SIL OFL (тексты рядом). Остальное под [MIT](LICENSE).
