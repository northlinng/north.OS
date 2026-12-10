"""Рендерит баннеры из HTML в PNG:  python3 docs/banners/build.py  (нужен playwright + chromium)."""
from pathlib import Path
from playwright.sync_api import sync_playwright
here = Path(__file__).resolve().parent
jobs = [("hero.html", "hero.png", 1600, 520, 1), ("strip.html", "skins.png", 1600, 360, 1)]
with sync_playwright() as p:
    b = p.chromium.launch(args=["--allow-file-access-from-files"])
    for src, out, w, h, s in jobs:
        pg = b.new_page(viewport={"width": w, "height": h}, device_scale_factor=1)
        pg.goto((here / src).as_uri()); pg.wait_for_timeout(500)
        pg.screenshot(path=str(here / out)); pg.close()
    pg = b.new_page(viewport={"width": 1600, "height": 800})
    pg.goto((here / "hero.html").as_uri())
    pg.add_style_tag(content="body{height:800px!important}body>*:not(.stars){margin-top:140px}")
    pg.wait_for_timeout(500)
    pg.screenshot(path=str(here / "social-raw.png")); pg.close()
    b.close()

# превью для соцсетей GitHub: ровно 1280x640
from PIL import Image
Image.open(here / "social-raw.png").convert("RGB").resize((1280, 640), Image.LANCZOS).save(here / "social.png")
(here / "social-raw.png").unlink()

