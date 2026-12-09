#!/usr/bin/env bash
# Прогон сценариев установки/обновления/удаления на поддельной системе.  bash tests/run-mock-tests.sh
set -u
R="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
. "$R/tests/mock-env.sh"
PASS=0; FAIL=0
t() { if eval "$2"; then PASS=$((PASS+1)); echo "  PASS  $1"; else FAIL=$((FAIL+1)); echo "  FAIL  $1   [$2]"; fi; }
snap() { ( cd "$HOME" && find . -type f -o -type l | sort ) ; }
yes_pty() { python3 -I - "$@" <<'PY'
import os,pty,sys,time
cmd=sys.argv[1:]
pid,fd=pty.fork()
if pid==0: os.execvp(cmd[0],cmd)
out=b""; sent=0
while True:
    try: d=os.read(fd,4096)
    except OSError: break
    if not d: break
    out+=d
    if "д/Н]".encode() in d or "Д/н]".encode() in d:
        os.write(fd,"д\n".encode())
_,st=os.waitpid(pid,0); sys.stdout.write(out.decode("utf-8","replace")); sys.exit(os.WEXITSTATUS(st))
PY
}

echo "== 0. Синтаксис всех скриптов"
for f in "$R"/install.sh "$R"/update.sh "$R"/uninstall.sh "$R"/installer/*.sh $(grep -l "^#!.*bash" "$R"/scripts/bin/*) "$R"/packages/northling-shell/PKGBUILD "$R"/tests/*.sh; do
  t "bash -n $(basename "$f")" "bash -n '$f'"
done
if command -v shellcheck >/dev/null; then t "shellcheck (ошибки)" "shellcheck -S error -x '$R'/install.sh '$R'/update.sh '$R'/uninstall.sh '$R'/installer/*.sh"; fi
for f in "$R"/scripts/bin/northling-skin "$R"/scripts/bin/northling-pkg; do
  t "python компилируется: $(basename "$f")" "python3 -I -c 'import sys;compile(open(sys.argv[1]).read(),sys.argv[1],\"exec\")' '$f'"
done
t "SDDM metadata.desktop содержит MainScript" "grep -q '^MainScript=Main.qml' '$R/themes/sddm/northling-midnight/metadata.desktop'"
t ".vsix собран и содержит тему" "python3 -c \"import zipfile,glob;z=zipfile.ZipFile(glob.glob('$R/themes/vscode/dist/*.vsix')[0]);assert 'extension/package.json' in z.namelist()\""
for f in "$R"/dotfiles/caelestia/shell.json "$R"/dotfiles/caelestia/cli.json "$R"/skins/*.json "$R"/share/northling/actions.json "$R"/dotfiles/vscode/settings.json "$R"/themes/vscode/northling-midnight/package.json "$R"/themes/vscode/northling-midnight/themes/*.json; do
  t "JSON $(basename "$f")" "python3 -c \"import json,sys;json.load(open(sys.argv[1]))\" '$f'"
done

if command -v luac >/dev/null; then t "luac hyprland.lua" "luac -p '$R/dotfiles/hypr/hyprland.lua'"; fi

echo "== 1. Пробный запуск ничего не меняет"
mock_setup
mkdir -p "$HOME/.config/hypr"; echo "-- OLD HYPR (мой старый конфиг) --" > "$HOME/.config/hypr/hyprland.lua"; echo "# old zshrc" > "$HOME/.zshrc"
before="$(snap)"; bash "$R/install.sh" --dry-run --yes >"$T/dry.log" 2>&1; rc=$?
t "dry-run завершился успешно" "[ $rc -eq 0 ]"
t "dry-run не изменил файлы в HOME" "[ \"\$before\" = \"\$(snap)\" ]"
t "dry-run не создал бэкапов/манифеста" "[ ! -e '$HOME/.local/share/northling' ]"
t "dry-run ничего не поставил в pacman" "[ ! -s '$FAKE/installed' ]"

echo "== 2. Реальная установка"
bash "$R/install.sh" --yes >"$T/i1.log" 2>&1; rc=$?
t "установка завершилась кодом 0" "[ $rc -eq 0 ]"
t "pacman -Syu вызван" "grep -q 'system upgraded' '$T/i1.log'"
t "новые пакеты установлены" "grep -qx hyprland '$FAKE/installed' && grep -qx northling-shell '$FAKE/installed' && ! grep -qx waybar '$FAKE/installed'"
t "nv-пакет libva-nvidia-driver поставлен (GPU=1)" "grep -qx libva-nvidia-driver '$FAKE/installed'"
t "драйвер nvidia НЕ ставился/не трогался" "! grep -qE '^nvidia' '$FAKE/installed'"
t "Bluetooth не ставился" "! grep -qiE 'bluez|blueman' '$FAKE/installed'"
t "пакет без репо (kdeconnect) пропущен с предупреждением" "grep -q 'kdeconnect' '$T/i1.log' && ! grep -qx kdeconnect '$FAKE/installed'"
t "тема SDDM лежит в (мок-)каталоге тем" "[ -s '$T/sddm/themes/northling-midnight/Main.qml' ] && [ -s '$T/sddm/themes/northling-midnight/metadata.desktop' ]"
t "тема SDDM по умолчанию НЕ включена без проверки" "[ ! -e '$T/sddm/etc/sddm.conf.d/zz-northling-theme.conf' ]"
t "автозапуск оболочки прописан в hyprland.lua" "grep -q 'caelestia shell -d' '$HOME/.config/hypr/hyprland.lua'"
t "VS Code (официальный) ставился через paru" "grep -qx visual-studio-code-bin '$FAKE/installed'"
for f in .config/hypr/hyprland.lua .config/caelestia/shell.json .local/state/caelestia/scheme.json .local/state/caelestia/wallpaper/path.txt .config/kitty/kitty.conf .config/northling/kitty-theme.conf .config/kdeglobals \
         .config/fastfetch/config.jsonc .config/gtk-3.0/settings.ini .zshrc .p10k.zsh .config/Code/User/settings.json .local/bin/northling .local/bin/northling-wallpaper \
         .local/share/applications/northling-update.desktop .config/northling/colors.env .config/northling/repo-path; do
  t "создан ~/$f" "[ -s '$HOME/$f' ]"
done
t "VS Code тема лежит в ~/.vscode/extensions" "[ -s '$HOME/.vscode/extensions/northling.northling-midnight-0.1.0/package.json' ]"
t "скрипты исполняемые" "[ -x '$HOME/.local/bin/northling' ] && [ -x '$HOME/.local/bin/northling-shell' ]"
t "@HOME@ подставлен в .desktop" "grep -q \"Exec=kitty --title .* $HOME/.local/bin/northling-run\" '$HOME/.local/share/applications/northling-update.desktop'"
t "NVIDIA-блок остался в hyprland.lua (GPU=1)" "grep -q 'LIBVA_DRIVER_NAME' '$HOME/.config/hypr/hyprland.lua'"
t "мой старый hyprland.lua сохранён в бэкап" "grep -rq 'OLD HYPR' '$HOME/.local/share/northling/backups'"
t "мой старый .zshrc сохранён в бэкап" "grep -rq '# old zshrc' '$HOME/.local/share/northling/backups'"
t "обои скопированы (3 стандартных + 2 фурри)" "[ \$(ls '$HOME/Pictures/Wallpapers/Northling/default' | wc -l) -eq 3 ] && [ \$(ls '$HOME/Pictures/Wallpapers/Northling/furry' | wc -l) -eq 2 ]"
t "симлинк активных обоев рабочий" "[ -L '$HOME/.config/northling/wallpaper' ] && [ -e '$HOME/.config/northling/wallpaper' ]"
t "манифест записан" "[ \$(wc -l < '$HOME/.local/share/northling/manifest.tsv') -gt 20 ]"
t "Oh My Zsh/p10k «склонированы»" "[ -d '$HOME/.oh-my-zsh/custom/themes/powerlevel10k' ]"
t "твои и прежние обои не в манифесте" "! grep -q 'Wallpapers/Northling' '$HOME/.local/share/northling/manifest.tsv'"
t "выбран скин «Классика»" "grep -q '\"skin\": \"classic\"' '$HOME/.config/northling/northling.json'"
t "палитра, пружины и действия лаунчера записаны" "grep -q '\"northlingSkin\": \"classic\"' '$HOME/.local/state/caelestia/scheme.json' && [ -s '$HOME/.config/northling/hypr-skin.lua' ] && grep -q 'autocomplete' '$HOME/.config/caelestia/shell.json'"
t "активные обои — рисунок «Классики» (живая сцена включится)" "grep -qE '/northling-classic-(morning-glory|sleepy-snep)\.jpg\$' '$HOME/.local/state/caelestia/wallpaper/path.txt'"
t "скины и шрифты установлены" "[ \$(ls '$HOME/.local/share/northling/skins' | wc -l) -eq 5 ] && [ -s '$HOME/.local/share/fonts/northling/Caveat.ttf' ]"

echo "== 3. Повторный запуск (идемпотентность)"
nb_before="$(find "$HOME/.local/share/northling/backups" -type f | wc -l)"; snap_before="$(snap | grep -v '/logs\|\.log$')"
: > "$FAKE/installed.keep"; cp "$FAKE/installed" "$FAKE/installed.keep"
bash "$R/install.sh" --yes --reinstall >"$T/i2.log" 2>&1; rc=$?
t "повторная установка: код 0" "[ $rc -eq 0 ]"
t "повтор: новых бэкапов не появилось" "[ \$(find '$HOME/.local/share/northling/backups' -type f | wc -l) -eq $nb_before ]"
t "повтор: файлы без изменений" "grep -q 'создано 0, обновлено 0' '$T/i2.log'"
t "повтор: пакеты не переустанавливаются" "[ \$(wc -l < '$FAKE/installed') -eq \$(wc -l < '$FAKE/installed.keep') ]"

echo "== 3b. Скины"
for s in space sea minimal art classic; do
  "$HOME/.local/bin/northling" skin $s >"$T/sk.log" 2>&1
  t "скин $s включается" "grep -q '\"northlingSkin\": \"$s\"' '$HOME/.local/state/caelestia/scheme.json'"
done
"$HOME/.local/bin/northling" skin color primary '#ff8800' >/dev/null 2>&1
t "свой цвет Минимализма применяется" "grep -q 'rgba(ff8800ee)' '$HOME/.config/northling/hypr-skin.lua'"
t "кривой цвет отвергается" "! '$HOME/.local/bin/northling' skin color primary red >/dev/null 2>&1"
t "неизвестная команда отвергается" "! '$HOME/.local/bin/northling' skin banana >/dev/null 2>&1"
"$HOME/.local/bin/northling" skin sea >/dev/null 2>&1
bash "$R/install.sh" --yes --reinstall >"$T/sk2.log" 2>&1
t "переустановка не сбрасывает выбранный скин" "grep -q '\"skin\": \"sea\"' '$HOME/.config/northling/northling.json'"
t "палитры читаемы (контраст текста >= 7, акцентов >= 3.5)" "python3 -I '$R/tests/check-skins.py' '$R'"
t "разбор выдачи pacman и AUR" "python3 -I '$R/tests/check-pkg.py' '$R'"

echo "== 4. Мои правки: seed не трогаем, own — заменяем с бэкапом"
echo "# my own alias line" >> "$HOME/.zshrc"
echo "-- user tweak --" >> "$HOME/.config/hypr/hyprland.lua"
bash "$R/install.sh" --yes --reinstall >"$T/i3.log" 2>&1
t ".zshrc с моими правками не перезаписан" "grep -q 'my own alias line' '$HOME/.zshrc'"
t "об этом предупреждено" "grep -q 'ты менял этот файл сам' '$T/i3.log'"
t "hyprland.lua (own) заменён на версию проекта" "! grep -q 'user tweak' '$HOME/.config/hypr/hyprland.lua'"
t "моя правка hyprland.lua попала в бэкап" "grep -rq 'user tweak' '$HOME/.local/share/northling/backups'"

echo "== 5. Ошибка конфига Hyprland → предлагается откат"
export HYPRLAND_INSTANCE_SIGNATURE=mock; echo "Config error in file hyprland.lua at line 5: boom" > "$FAKE/hypr_error"
yes_pty bash "$HOME/.local/bin/northling" doctor > "$T/v.log" 2>&1
t "doctor видит ошибку конфига" "grep -q 'ошибках в конфиге' '$T/v.log'"
unset HYPRLAND_INSTANCE_SIGNATURE; rm -f "$FAKE/hypr_error"

echo "== 6. Без NVIDIA: блок вырезается, nv-пакеты не ставятся"
NL_FORCE_NVIDIA=0 mock_setup; export NL_FORCE_NVIDIA=0
bash "$R/install.sh" --yes >"$T/i4.log" 2>&1
t "в hyprland.lua нет NVIDIA-переменных" "! grep -q 'LIBVA_DRIVER_NAME\|NORTHLING:NVIDIA' '$HOME/.config/hypr/hyprland.lua'"
t "libva-nvidia-driver не ставился" "! grep -qx libva-nvidia-driver '$FAKE/installed'"
export NL_FORCE_NVIDIA=1

echo "== 7. Удаление: возвращает мои старые файлы, не трогает обои и изменённое"
mock_setup
mkdir -p "$HOME/.config/hypr"; echo "-- OLD HYPR --" > "$HOME/.config/hypr/hyprland.lua"; echo "# old zshrc" > "$HOME/.zshrc"; mkdir -p "$HOME/Documents"; echo "doc" > "$HOME/Documents/a.txt"
bash "$R/install.sh" --yes >/dev/null 2>&1
echo "# мои правки" >> "$HOME/.config/kitty/kitty.conf"
bash "$R/uninstall.sh" --yes >"$T/u0.log" 2>&1
t "--yes при удалении НЕ удаляет (деструктивное по умолчанию «нет»)" "[ -s '$HOME/.config/fastfetch/config.jsonc' ]"
yes_pty bash "$R/uninstall.sh" > "$T/u1.log" 2>&1; rc=$?
t "удаление: код 0" "[ $rc -eq 0 ]"
t "старый hyprland.lua возвращён" "grep -q 'OLD HYPR' '$HOME/.config/hypr/hyprland.lua'"
t "старый .zshrc возвращён" "grep -q '# old zshrc' '$HOME/.zshrc'"
t "fastfetch удалён" "[ ! -e '$HOME/.config/fastfetch/config.jsonc' ]"
t "kitty.conf с моими правками оставлен" "grep -q 'мои правки' '$HOME/.config/kitty/kitty.conf'"
t "документы целы" "grep -q doc '$HOME/Documents/a.txt'"
t "обои не удалены" "[ -s '$HOME/Pictures/Wallpapers/Northling/furry/01-leopard-night.png' ]"
t "манифест без удалённых файлов" "! grep -q fastfetch '$HOME/.local/share/northling/manifest.tsv'"

echo "== 7b. Защита: установка из графической сессии"
mock_setup
HYPRLAND_INSTANCE_SIGNATURE=mock bash "$R/install.sh" --yes >"$T/g1.log" 2>&1; rc=$?
t "из графической сессии установка отказывается (код != 0)" "[ $rc -ne 0 ]"
t "объясняет, как сделать из TTY" "grep -q 'Ctrl+Alt+F3' '$T/g1.log'"
t "ничего не поставила" "[ ! -s '$FAKE/installed' ]"
HYPRLAND_INSTANCE_SIGNATURE=mock bash "$R/install.sh" --yes --in-session >"$T/g2.log" 2>&1; rc=$?
t "с --in-session работает" "[ $rc -eq 0 ] && [ -s '$HOME/.config/hypr/hyprland.lua' ]"
bash "$R/install.sh" --yes >"$T/g3.log" 2>&1
t "повторная install.sh на установленной системе предлагает/запускает обновление" "grep -q 'уже установлен' '$T/g3.log' && grep -q 'Обновление Northling Arch' '$T/g3.log'"
bash "$R/update.sh" --yes --fast --no-pull >"$T/g4.log" 2>&1; rc=$?
t "быстрое обновление: код 0, система не обновлялась" "[ $rc -eq 0 ] && ! grep -q 'system upgraded' '$T/g4.log'"
bash "$R/update.sh" --yes --full --no-pull --in-session >"$T/g5.log" 2>&1; rc=$?
t "полное обновление обновляет систему" "[ $rc -eq 0 ] && grep -q 'Обновление системы' '$T/g5.log' && ! grep -q 'Пропущено (быстрый режим)' '$T/g5.log'"

echo "== 7c. SDDM: старая тема перебивает нашу"
mock_setup
mkdir -p "$T/sddm/etc/sddm.conf.d"
printf '[Theme]\nCurrent=sddm-astronaut-theme\n' > "$T/sddm/etc/sddm.conf.d/theme.conf"
printf '[Theme]\nCurrent=breeze\n' > "$T/sddm/etc/sddm.conf"
bash "$R/install.sh" --yes >/dev/null 2>&1
bash "$R/installer/sddm.sh" status >"$T/s0.log" 2>&1
t "status видит конфликтующие Current=" "grep -q 'theme.conf' '$T/s0.log' && grep -q 'sddm.conf' '$T/s0.log'"
bash "$R/installer/sddm.sh" enable </dev/null >"$T/s1.log" 2>&1
t "наша тема включена" "grep -q 'Current=northling-midnight' '$T/sddm/etc/sddm.conf.d/zz-northling-theme.conf'"
t "старые Current= закомментированы" "! grep -qE '^Current=' '$T/sddm/etc/sddm.conf.d/theme.conf' '$T/sddm/etc/sddm.conf' && grep -q '# northling: Current=sddm-astronaut-theme' '$T/sddm/etc/sddm.conf.d/theme.conf'"
bash "$R/installer/sddm.sh" disable </dev/null >"$T/s2.log" 2>&1
t "disable убирает нашу тему" "[ ! -e '$T/sddm/etc/sddm.conf.d/zz-northling-theme.conf' ]"
t "disable возвращает прежние настройки" "grep -qE '^Current=sddm-astronaut-theme' '$T/sddm/etc/sddm.conf.d/theme.conf' && grep -qE '^Current=breeze' '$T/sddm/etc/sddm.conf'"

echo "== 7d. Оболочка не собралась: конфиги не тронуты"
mock_setup
mkdir -p "$HOME/.config/hypr"; echo "-- OLD HYPR --" > "$HOME/.config/hypr/hyprland.lua"; : > "$FAKE/build_fail"
bash "$R/install.sh" --yes >"$T/b1.log" 2>&1; rc=$?
t "установка остановилась" "[ $rc -ne 0 ]"
t "старый hyprland.lua не тронут" "grep -q 'OLD HYPR' '$HOME/.config/hypr/hyprland.lua'"

echo "== 7e. Переход со старой версии"
mock_setup
S="$HOME/.local/share/northling"; mkdir -p "$S" "$HOME/.config/waybar" "$HOME/.local/share/dbus-1/services"
echo bar > "$HOME/.config/waybar/config.jsonc"; echo mine > "$HOME/.config/waybar/style.css"; echo svc > "$HOME/.local/share/dbus-1/services/org.freedesktop.Notifications.service"
for f in "$HOME/.config/waybar/config.jsonc" "$HOME/.local/share/dbus-1/services/org.freedesktop.Notifications.service"; do printf '%s\t%s\t-\n' "$(sha256sum "$f" | cut -d' ' -f1)" "$f" >> "$S/manifest.tsv"; done
printf 'deadbeef\t%s\t-\n' "$HOME/.config/waybar/style.css" >> "$S/manifest.tsv"
bash "$R/update.sh" --yes --fast --no-pull >"$T/m1.log" 2>&1; rc=$?
t "быстрое обновление без оболочки отказывается" "[ $rc -ne 0 ] && grep -q 'update --full' '$T/m1.log' && [ -e '$HOME/.config/waybar/config.jsonc' ]"
bash "$R/update.sh" --yes --full --no-pull --in-session >"$T/m2.log" 2>&1; rc=$?
t "полное обновление проходит" "[ $rc -eq 0 ] && [ -s '$HOME/.config/caelestia/shell.json' ]"
t "старые наши файлы убраны" "[ ! -e '$HOME/.config/waybar/config.jsonc' ] && [ ! -e '$HOME/.local/share/dbus-1/services/org.freedesktop.Notifications.service' ]"
t "изменённый тобой файл оставлен" "grep -q mine '$HOME/.config/waybar/style.css'"

echo "== 8. update.sh (пробный)"
mock_setup
bash "$R/install.sh" --yes >/dev/null 2>&1
bash "$R/update.sh" --dry-run --yes --no-pull >"$T/up.log" 2>&1; rc=$?
t "update --dry-run: код 0" "[ $rc -eq 0 ]"
t "update: показан снимок и обновление конфигов" "grep -q 'Снимок' '$T/up.log' && grep -q 'Обновление конфигов проекта' '$T/up.log'"
bash "$R/update.sh" --yes --no-pull >"$T/up2.log" 2>&1; rc=$?
t "update (реальный на моках): код 0" "[ $rc -eq 0 ]"
t "update: снимок-архив создан" "ls '$HOME/.local/share/northling/backups'/pre-update-*.tar.gz >/dev/null 2>&1"

echo; echo "ИТОГО: PASS=$PASS FAIL=$FAIL"; [ "$FAIL" -eq 0 ]
