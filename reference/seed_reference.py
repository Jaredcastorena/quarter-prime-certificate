"""Independent unbounded-integer check of the complete seed runner."""
import math
import subprocess
import sys
from pathlib import Path

SCALE = 32768
HEAD = 10000

def prime(n):
    return n >= 2 and all(n % d for d in range(2, math.isqrt(n) + 1))

def floorceil(a, b):
    q, r = divmod(a, b)
    return q, q + bool(r)

def box(j, e, wheel, actual):
    pad = floorceil(SCALE * j**e, 2*(e-1) * (j+HEAD+1)**(e-1))[1]
    lo, hi = SCALE-pad, SCALE+pad
    for m in range(j+2, j+HEAD+1, 2):
        if math.gcd(m, wheel) != 1:
            continue
        a, b = floorceil(SCALE * j**e, m**e)
        if (m-j) % 4:
            lo -= b
            if actual:
                hi -= a
        else:
            hi += b
            if actual:
                lo += a
    return lo if actual else max(0, lo), hi

def run(p, mutation=False):
    e = (p+3)//4
    wheel = math.prod(r for r in range(2,p+1) if prime(r))
    q = next(x for x in range(p+1,p+9) if prime(x))
    assert e == (129*p+499)//500 and (p, q, wheel) in [(5,7,30),(7,11,210),(11,13,2310)]
    # The wheel is the prime-product prefix, without a redundant second factor 2.
    # This has the same coprimality predicate as the reference's wheel.
    lo, hi = box(q, e, wheel, True)
    rivals = [
        j for j in range(p+1,p+9)
        if (j != q or mutation) and j % 4 == q % 4 and math.gcd(j,wheel)==1
    ]
    margin = lo
    for j in rivals:
        assert j >= q
        a, b = box(j, e, wheel, False)
        l, h = floorceil(SCALE*q**e, j**e)
        margin = min(margin, max(0, a*l // SCALE - hi, lo - floorceil(b*h, SCALE)[1]))
    assert (1000*margin > SCALE) != mutation
    return (
        ("overlap mutation: " if mutation else "") +
        f"p={p} q={q} e={e} lo={lo} hi={hi} rivals={len(rivals)} min_margin={margin}"
    )

rows = [run(5), run(7), run(11), run(5,True)]
if "--compare-bend" in sys.argv:
    out = subprocess.run(["bend", str(Path(__file__).resolve().parents[1] / "src/seed.bend")],check=True,capture_output=True,text=True)
    expected = rows + ["PASS seed certificate: 3 seeds, overlap mutation rejected"]
    assert out.stdout.splitlines() == expected, (out.stdout, expected)
for row in rows:
    print(row)
