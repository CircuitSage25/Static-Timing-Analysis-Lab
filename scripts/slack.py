"""Test the timing model, including a deliberately failing setup case."""
import re
from pathlib import Path

def parse(name):
    report = Path("build/"+name+".rpt").read_text()
    assert not re.search(r"Error:|not constrained|unconstrained endpoint", report, re.I)
    values = re.findall(r"(-?\d+\.\d+)\s+slack \((?:MET|VIOLATED)\)", report)
    assert len(values) == 4, report[-1200:]
    assert re.findall(r"^(REGISTER|GLOBAL) (max|min)$", report, re.M) == [
        ("REGISTER","max"), ("GLOBAL","max"), ("REGISTER","min"), ("GLOBAL","min")]
    reg_setup, global_setup, reg_hold, global_hold = map(float, values)
    return [reg_setup, reg_hold, global_setup, global_hold]

baseline = parse("nominal")
stress = parse("stress")
assert min(baseline) >= 0, baseline
assert stress[0] < 0 and stress[2] < 0 and min(stress[1::2]) >= 0, stress
assert abs(baseline[0] - stress[0] - 1.85) < .001
assert abs(baseline[1] - stress[1]) < .001
print("Clock (ns) | reg setup | reg hold | global setup | global hold (ns)")
for period, slacks in ((2.00,baseline),(.15,stress)):
    print(f"{period:10.2f}",*(f"{s:11.4f}" for s in slacks))
print("PASS nominal setup and hold, expected setup failure at 0.15 ns")
