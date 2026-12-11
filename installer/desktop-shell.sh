#!/usr/bin/env bash
# Сборка и установка Northling Shell (пакет из папки shell/).
# Пока оболочка не стоит, конфиги НЕ раскладываются: иначе можно остаться без панели и меню.

SHELL_PKGDIR="$NL_ROOT/packages/northling-shell"
SHELL_STAMP="$NL_STATE/shell.rev"

# Отпечаток исходников: меняется → нужна пересборка
shell_src_rev() {
  local a b
  a="$(git -C "$NL_ROOT" rev-parse HEAD:shell 2>/dev/null)"
  b="$(sha256sum "$SHELL_PKGDIR/PKGBUILD" 2>/dev/null | cut -c1-12)"
  printf '%s-%s' "${a:-nogit}" "$b"
}

shell_installed() { pacman -Qq northling-shell >/dev/null 2>&1; }
shell_current()   { shell_installed && [ "$(cat "$SHELL_STAMP" 2>/dev/null)" = "$(shell_src_rev)" ]; }

# shell_build [force]
shell_build() {
  if [ "${1:-}" != force ] && shell_current; then ok_dim "Northling Shell уже собрана из этой версии"; return 0; fi
  if [ "$DRY_RUN" = 1 ]; then
    printf '  %s[пробный запуск]%s paru -Bi %s\n' "$C_SKY" "$C_RESET" "$(tilde "$SHELL_PKGDIR")"
    return 0
  fi
  [ "$(id -u)" -eq 0 ] && [ "${NL_ALLOW_ROOT:-0}" != 1 ] && { err "AUR и сборка от root запрещены."; return 1; }
  aur_ready || { err "Без paru оболочку не собрать."; return 1; }
  info "Собираю Northling Shell. Первый раз это долго (компилируется Quickshell)."
  pacman -Qq caelestia-shell >/dev/null 2>&1 &&
    warn "Стоит caelestia-shell из AUR. Pacman спросит, удалить ли его: ответь «y»."
  # Старый собранный пакет лежит рядом с PKGBUILD (папка не чистится сама): makepkg видит
  # «пакет уже собран» и ставит СТАРУЮ версию, не собирая новую. Убираем следы прошлых сборок.
  rm -rf "$SHELL_PKGDIR/src" "$SHELL_PKGDIR/pkg" "$SHELL_PKGDIR"/*.pkg.tar.* 2>/dev/null
  # --noconfirm здесь не передаём: на вопрос о конфликте он ответил бы «нет»
  # shellcheck disable=SC2046
  run paru -Bi $(pkg_skipreview) "$SHELL_PKGDIR" || return 1
  shell_installed || { err "paru отработал, но пакет northling-shell не установлен."; return 1; }
  mkdir -p "$NL_STATE"; shell_src_rev > "$SHELL_STAMP"
  [ -e "$XDG_CONFIG/quickshell/caelestia" ] &&
    warn "Папка $(tilde "$XDG_CONFIG/quickshell/caelestia") перекрывает установленную оболочку. Переименуй её, если делал не специально."
  ok "Northling Shell установлена"
}

# Файлы прошлой версии (classic): убираем только те, что положили мы и ты не менял.
# Записи манифеста остаются, поэтому uninstall.sh всё ещё вернёт твои прежние файлы.
retire_old_files() {
  [ -f "$NL_MANIFEST" ] || return 0
  local sha path bk n=0
  while IFS=$'\t' read -r sha path bk; do
    case "$path" in
      "$XDG_CONFIG"/waybar/*|"$XDG_CONFIG"/rofi/*|"$XDG_CONFIG"/swaync/*) ;;
      "$XDG_CONFIG"/hypr/hyprlock.conf|"$XDG_CONFIG"/hypr/hypridle.conf) ;;
      "$HOME"/.local/bin/northling-control|"$HOME"/.local/bin/northling-dock|"$HOME"/.local/bin/northling-info) ;;
      "$HOME"/.local/bin/northling-mascot|"$HOME"/.local/bin/northling-start|"$HOME"/.local/bin/northling-widgets) ;;
      "$HOME"/.local/share/dbus-1/services/org.freedesktop.Notifications.service) ;;   # иначе swaync перехватит уведомления
      "$NL_STATE"/widgets/*|"$NL_STATE"/north/*) ;;
      *) continue ;;
    esac
    [ -f "$path" ] && [ "$(sha_of "$path")" = "$sha" ] || continue
    run rm -f "$path" && n=$((n+1))
  done < <(cat "$NL_MANIFEST")
  if [ "$n" -gt 0 ]; then ok "Убрано файлов старой версии: $n"; fi
  return 0
}

stop_old_processes() {
  [ "$DRY_RUN" = 1 ] && return 0
  local p
  for p in waybar swaync swaybg hypridle mako dunst; do pkill -x "$p" 2>/dev/null; done
  pkill -f 'northling_(widgets|dock|start|control)\.py' 2>/dev/null
  return 0
}
