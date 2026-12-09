#!/usr/bin/env bash
# Этап 11: обои и скин.
#  • Копии обоев проекта — в ~/Pictures/Wallpapers/Northling/{default,furry}/ (существующие файлы НЕ перезаписываются)
#  • Кадры скинов — ~/Pictures/Wallpapers/northling-*.png: пока выбран такой, рисуется живая сцена
#  • Твои личные обои кладёшь прямо в ~/Pictures/Wallpapers/ — проект их не трогает
#  • Активные обои — симлинк ~/.config/northling/wallpaper. Выбор не сбрасывается при обновлении.

WALL_ROOT="$HOME/Pictures/Wallpapers"
WALL_LINK="$NL_CONF/wallpaper"

wall_install() {
  local sub f dst
  run mkdir -p "$WALL_ROOT"
  for sub in default furry; do
    for f in "$NL_ROOT/wallpapers/$sub"/*; do
      [ -f "$f" ] || continue
      dst="$WALL_ROOT/Northling/$sub/${f##*/}"
      if [ -e "$dst" ]; then ok_dim "уже есть: $(tilde "$dst")"; else run install -Dm644 "$f" "$dst" && ok "обои: $(tilde "$dst")"; fi
    done
  done

  # кадры скинов: статичный фон на случай выключенной живой сцены
  for f in "$NL_ROOT"/wallpapers/northling-*.{png,jpg}; do
    [ -f "$f" ] && nl_put "$f" "$WALL_ROOT/${f##*/}" 644 own
  done
  skin_setup
}

# При первом запуске спрашивает скин, потом только освежает его настройки
skin_setup() {
  local tool="$NL_ROOT/scripts/bin/northling-skin" ids=(classic space sea minimal art)
  if [ "$DRY_RUN" = 1 ]; then info "[пробный запуск] настроил бы скин"; return 0; fi
  if [ -s "$NL_CONF/northling.json" ]; then
    "$tool" apply && ok "скин применён (сменить: northling skin или Super+T)" || warn "не удалось применить скин"
    return 0
  fi
  choose "Какой скин включить? (потом: Super+T или Super+R → >skin)" 1 \
    "Классика: пузырики, сердечки, nya~" "Космос: звёзды и кометы" "Море: волны и кораблик" \
    "Минимализм: тишина и свои цвета" "Арт: бумага, на которой можно рисовать"
  "$tool" "${ids[$((CHOICE-1))]}" || warn "не удалось включить скин"
  return 0
}
