# SPDX-License-Identifier: MIT
"""Run the published simulation in a disposable directory and compare its CSV."""
import csv
import json
import sys
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

from common import check_issue, cli, parser, read_json
from structure import require


def examples(args):
    src = check_issue(args.issue)
    if args.issue != "000":
        raise ValueError("No simulation runner registered for this issue")
    scenario = next(a["example"] for a in read_json(src / "issue.json")["articles"] if "example" in a)
    search = next(a["program"] for a in read_json(src / "issue.json")["articles"] if "program" in a)
    trace = src / "assets/classroom/search.json"
    paths = [scenario["rtl"], scenario["testbench"], str(src / "assets/trace.csv"), search, str(trace)]
    if args.base:
        rev = subprocess.check_output(["git", "rev-parse", "--verify", "--end-of-options",
                                       args.base + "^{commit}"], text=True).strip()
        changed = subprocess.run(["git", "diff", "--quiet", rev, "--", *paths, str(src / "issue.json")]).returncode
        require(changed in (0, 1), "Cannot determine example changes")
        if not changed:
            return dict(message="Simulation inputs unchanged", simulation="unchanged")
    computed = json.loads(subprocess.check_output([sys.executable, "-B", search], timeout=30))
    require(computed == read_json(trace), "Pathfinding trace differs from the article input")
    with TemporaryDirectory() as tmp:
        for half in (1, 4, 7):
            cmd = ["iverilog", "-g2012", "-Wall", "-s", "tb", f"-Ptb.HALF={half}", "-o", "sim",
                   *(str(Path(p).resolve()) for p in paths[:2])]
            subprocess.run(cmd, cwd=tmp, check=True, timeout=60, capture_output=True)
            run = subprocess.run(["vvp", "sim", "+csv=trace.csv"], cwd=tmp, check=True,
                                 timeout=60, capture_output=True, text=True)
            require(f"PASS HALF={half}, period={2 * half} clocks" in run.stdout, "No PASS verdict")
            with (Path(tmp) / "trace.csv").open() as file:
                rows = list(csv.DictReader(file))
            observed = [tuple(map(int, row.values())) for row in rows]
            expected = [(n, int(n == 0), n % half, (n // half) % 2) for n in range(4 * half + 2)]
            require(observed == expected, f"Unexpected states for HALF={half}")
            if half == 4:
                require((Path(tmp) / "trace.csv").read_text() == Path(paths[2]).read_text(),
                        "Simulation and versioned chart data differ")
    return dict(message="Verified A* trace, HALF=1, 4 and 7 and the chart input", simulation="passed")


if __name__ == "__main__":
    p = parser(__doc__)
    p.add_argument("--base", help="Run only when simulation inputs changed from this Git revision")
    cli(p, examples)
