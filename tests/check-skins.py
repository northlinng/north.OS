"""Все скины: полная палитра и читаемые цвета."""
import importlib.machinery
import importlib.util
import sys
from pathlib import Path

root = Path(sys.argv[1])
sys.dont_write_bytecode = True
loader = importlib.machinery.SourceFileLoader("skin", str(root / "scripts/bin/northling-skin"))
skin = importlib.util.module_from_spec(importlib.util.spec_from_loader("skin", loader))
loader.exec_module(skin)

skins = skin.load_skins()
assert len(skins) == 5, list(skins)
for sid, data in skins.items():
    colours = skin.build_scheme(sid, data["mode"], data["colors"])["colours"]
    rgb = {k: skin.parse_hex(v) for k, v in colours.items()}
    assert skin.contrast(rgb["onSurface"], rgb["surface"]) >= 6.9, (sid, "text")
    for name in ("primary", "secondary", "tertiary"):
        assert skin.contrast(rgb[name], rgb["surface"]) >= 3.4, (sid, name)
        on = "on" + name.title()
        assert skin.contrast(rgb[on], rgb[name]) >= 3.4, (sid, on, skin.contrast(rgb[on], rgb[name]))
    for key in ("surfaceContainer", "outline", "term15", "success", "onErrorContainer"):
        assert key in colours, (sid, key)

# обои «Классики»: днём Morning Glory, ночью Sleepy Snep, выбор руками не перебивается
classic = skins["classic"]
day, night = classic["wallpapers"]
skin.WALL_DIR = root / "wallpapers"
assert skin.skin_walls(classic) == [day, night], skin.skin_walls(classic)
assert skin.wanted_wall(classic, "auto", 12) == day
assert skin.wanted_wall(classic, "auto", 23) == night
assert skin.wanted_wall(classic, "auto", 3) == night
assert skin.wanted_wall(classic, day, 23) == day
assert skin.skin_walls(skins["space"]) == ["northling-space.png"]
