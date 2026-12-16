"""run a generated vector testbench against the design in $RTL. exit 0 = PASS."""
import os
import subprocess
import sys

tb = sys.argv[1]
rtl = os.environ["RTL"].split()
here = os.path.dirname(os.path.abspath(tb))
vvp = os.path.join(here, "vec.vvp")
r = subprocess.run(["iverilog", "-g2012", "-o", vvp, os.path.abspath(tb), *rtl])
if r.returncode:
    print("FAIL: design does not compile")
    sys.exit(1)
try:
    p = subprocess.run(["vvp", "-n", vvp], cwd=here, capture_output=True, text=True, timeout=60)
except subprocess.TimeoutExpired:
    print("FAIL: simulation hung (combinational loop or runaway design)")
    sys.exit(1)
print(p.stdout[-3000:])
sys.exit(0 if p.returncode == 0 and "PASS" in p.stdout else 1)
