# SPDX-License-Identifier: MIT
"""Print evidence for the synthesis and controlled mutation articles."""
import json
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[2]


def capture():
    rtl = (ROOT / "examples/blink/blink.v").read_text(encoding="utf8")
    tb = ROOT / "examples/blink/tb.sv"
    good, late = "count == HALF - 1", "count == HALF"
    if rtl.count(good) != 1:
        raise ValueError("Expected one divider comparison")
    command = "read_verilog examples/blink/blink.v; hierarchy -top blink; proc; opt; stat"
    result = subprocess.check_output(["yosys", "-p", command], cwd=ROOT, text=True)
    summary = result.split("=== blink ===")[-1]
    counts = dict((kind, int(n)) for n, kind in re.findall(r"^\s+(\d+)\s+(\$\w+)$", summary, re.M))
    if not counts:
        raise RuntimeError("No Yosys cell counts")
    errors = []
    with TemporaryDirectory() as tmp:
        source = Path(tmp) / "late.v"
        source.write_text(rtl.replace(good, late), encoding="utf8")
        for half in (1, 4, 7):
            subprocess.run(["iverilog", "-g2012", "-s", "tb", f"-Ptb.HALF={half}",
                            "-o", "sim", str(source), str(tb)], cwd=tmp, check=True)
            run = subprocess.run(["vvp", "sim"], cwd=tmp, capture_output=True, text=True)
            expected = f"edge {half}: count={half} led=0, expected 0 1"
            if not run.returncode or expected not in run.stdout:
                raise RuntimeError(f"Unexpected mutation result for HALF={half}")
            errors.append(expected)
    return dict(yosys=subprocess.check_output(["yosys", "-V"], text=True).split()[1],
                command=command, cells=counts, original=good, mutation=late,
                iverilog=subprocess.check_output(["iverilog", "-V"], text=True).split()[3], failures=errors)


if __name__ == "__main__":
    print(json.dumps(capture(), indent=2))
