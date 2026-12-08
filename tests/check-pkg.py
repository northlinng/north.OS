"""Разбор выдачи pacman -Ss и ответа AUR (без сети)."""
import importlib.machinery
import importlib.util
import sys
from pathlib import Path

sys.dont_write_bytecode = True
loader = importlib.machinery.SourceFileLoader("pkg", str(Path(sys.argv[1]) / "scripts/bin/northling-pkg"))
pkg = importlib.util.module_from_spec(importlib.util.spec_from_loader("pkg", loader))
loader.exec_module(pkg)

repo = pkg.parse_pacman("extra/firefox 133.0-1 [installed]\n    Web Browser\ncore/bash 5.2-1 (base)\n    Shell\n")
assert [(r["name"], r["installed"], r["desc"]) for r in repo] == [("firefox", True, "Web Browser"), ("bash", False, "Shell")]
aur = pkg.parse_aur({"results": [
    {"Name": "foo-git", "Version": "1", "Popularity": 0.1, "Description": "fire thing"},
    {"Name": "firefox-x", "Version": "2", "Popularity": 5, "Description": None, "OutOfDate": 1},
    {"Name": "other", "Version": "3", "Popularity": 9, "Description": "none"},
]}, ["fire"], {"foo-git"})
assert [a["name"] for a in aur] == ["firefox-x", "foo-git"] and aur[0]["outdated"] and aur[1]["installed"]
assert [i["name"] for i in pkg.rank(aur + repo, "firefox")][:2] == ["firefox", "firefox-x"]
assert pkg.NAME.match("gtk4+") and not pkg.NAME.match("-Rns") and not pkg.NAME.match("a;rm")
