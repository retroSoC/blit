# SPDX-License-Identifier: MIT
"""Optional illustration export. Run with the klayout Python package installed."""
from pathlib import Path

import klayout.db as db
import klayout.lay as lay

folder = Path("build/000/klayout")
folder.mkdir(parents=True, exist_ok=True)
layout = db.Layout()
top = layout.create_cell("CROSSINGS")
m1, m2, via = [layout.layer(i, 0) for i in (1, 2, 3)]
for x in (0, 10000):
    top.shapes(m1).insert(db.Box(x-4000, -650, x+4000, 650))
    top.shapes(m2).insert(db.Box(x-650, -3100, x+650, 3100))
top.shapes(via).insert(db.Box(9600, -400, 10400, 400))
layout.write(str(folder / "crossings.gds"))
view = lay.LayoutView()
view.load_layout(str(folder / "crossings.gds"), 0)
for layer, color in zip(view.each_layer(), (0xffdc54, 0x58efe0, 0xff86bc)):
    layer.frame_color = color
    layer.fill_color = color
    layer.width = 3
view.max_hier()
view.zoom_fit()
view.save_image(str(folder / "crossings.png"), 1680, 640)
print("KLayout", db.__version__)
