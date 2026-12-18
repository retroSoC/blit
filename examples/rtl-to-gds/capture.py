# SPDX-License-Identifier: MIT
"""Read an actual sky130hd ORFS run. Emit compact KLayout paths and measured values."""
from hashlib import sha256
from pathlib import Path
import json
import re
import sys

import klayout.db as kdb


def snapshot(root):
    run = Path("sky130hd/blink/base")
    results, reports, logs = (root / part / run for part in ("results", "reports", "logs"))
    layout = kdb.Layout()
    gds = results / "6_final.gds"
    layout.read(str(gds))
    top = layout.top_cell()
    if top.name != "blink" or abs(layout.dbu - .001) > 1e-10:
        raise ValueError("Expected the blink top and 1 nm database units")
    floor = (root / "floorplan.def").read_text()
    die = list(map(int, re.search(r"DIEAREA \( (\d+) (\d+) \) \( (\d+) (\d+) \)", floor).groups()))
    if top.bbox() != kdb.Box(*die):
        raise ValueError("GDS and floorplan extents differ")
    rows = [list(map(int, m)) for m in re.findall(
        r"^ROW \S+ \S+ (\d+) (\d+) \S+ DO (\d+) BY 1 STEP (\d+) 0", floor, re.M)]
    if not rows:
        raise ValueError("No floorplan rows")
    scale = 5  # SKY130 grid in database units

    def points(iterator):
        pts = list(iterator)
        if any(pt.x % scale or pt.y % scale for pt in pts):
            raise ValueError("Off-grid coordinate")
        return "M" + " ".join(f"{pt.x//scale},{pt.y//scale}" for pt in pts) + "Z"

    layers = []
    for layer, datatype in [(68, 20), (69, 20), (70, 20), (71, 20), (72, 20), (68, 44)]:
        index = layout.find_layer(layer, datatype)
        if index is None:
            raise ValueError(f"Missing {layer}/{datatype}")
        region = kdb.Region(top.begin_shapes_rec(index)).merged()
        polygons = []
        for poly in region.each():
            polygons.append(points(poly.each_point_hull()))
            polygons.extend(points(poly.each_point_hole(i)) for i in range(poly.holes()))
        layers.append(dict(pair=f"{layer}/{datatype}", path="".join(polygons)))

    blocks = {"logic": [], "register": [], "clock": []}
    for inst in top.each_inst():
        name = inst.cell.name
        if not name.startswith("sky130_fd_sc_hd__") or "__fill_" in name or "__decap_" in name:
            continue
        key = "register" if "__df" in name else "clock" if "__clk" in name else "logic"
        blocks[key].append(points(kdb.Polygon(inst.bbox()).each_point_hull()))
    cells = {key: "".join(items) for key, items in blocks.items()}
    plan = "".join(points(kdb.Polygon(kdb.Box(x, y, x+n*pitch, y+300)).each_point_hull())
                   for x, y, n, pitch in rows)
    dr = json.loads((logs / "5_2_route.json").read_text())
    end = json.loads((logs / "6_report.json").read_text())
    header = (reports / "synth_stat.txt").read_text()
    route = (logs / "5_2_route.log").read_text()
    return dict(top=top.name, klayout=kdb.__version__, grid_nm=scale, side=die[2]//scale,
                plan=plan, rows=len(rows), sites=rows[0][2], pitch=rows[0][3],
                origins=rows[0][:2], cells=cells, layers=layers,
                mapped=int(re.search(r"^\s*(\d+)\s+.* cells$", header, re.M)[1]),
                flops=int(re.search(r"^\s*(\d+)\s+.*sky130_fd_sc_hd__dfxtp_1$", header, re.M)[1]),
                wire=dr["detailedroute__route__wirelength"],
                vias=int(re.findall(r"Total number of vias = (\d+)", route)[-1]),
                passes=[v for key,v in dr.items() if key.startswith("detailedroute__route__drc_errors__iter:")],
                drc=dr["detailedroute__route__drc_errors"],
                setup=end["finish__timing__setup__ws"], hold=end["finish__timing__hold__ws"],
                area=end["finish__design__instance__area"], util=end["finish__design__instance__utilization"],
                sha256={f.name: sha256(f.read_bytes()).hexdigest() for f in
                        [gds, results/"1_2_yosys.v", results/"5_route.odb", reports/"6_finish.rpt",
                         logs/"5_2_route.json", logs/"6_report.json", root/"floorplan.def",
                         Path(__file__).with_name("clock.sdc"), Path(__file__).with_name("config.mk"),
                         Path(__file__).parents[1]/"blink/blink.v"]})


if __name__ == "__main__":
    print(json.dumps(snapshot(Path(sys.argv[1])), indent=2))
