#!/usr/bin/env python3
"""Optional independent oracle for finite.bend; not imported by the Bend run."""
import argparse
import math
import time
from pathlib import Path
import subprocess

CUTOFF = 396737
EXTENT = CUTOFF + 400
Q = 1 << 36


def primes():
    flags = bytearray(b"\1" * EXTENT)
    flags[:2] = b"\0\0"
    for d in range(2, math.isqrt(EXTENT - 1) + 1):
        if flags[d]:
            flags[d * d :: d] = bytes((EXTENT - 1 - d * d) // d + 1)
    return [n for n, is_p in enumerate(flags) if is_p]


def ratio(a, b):
    q, r = divmod(a * Q, b)
    return q, q + bool(r)


def product(iv, jv):
    # The first interval can be signed, the second is nonnegative.
    a, b = iv
    c, d = jv
    return a * (c if a >= 0 else d) // Q, -(-b * (d if b >= 0 else c) // Q)


def power(a, b, e):
    x = ratio(a, b)
    y = (Q, Q)
    while e:
        if e & 1:
            y = product(y, x)
        x = product(x, x)
        e //= 2
    return y


def tail(j, e, d):
    return product(ratio(j, 2 * (e - 1)), power(j, j + d, e - 1))[1]


def separation(x, y):
    return max(x[0] - y[1], y[0] - x[1])


def run():
    pset = primes()
    heads = {}
    for r in range(420):
        if math.gcd(r, 420) == 1:
            heads[r] = [d for d in range(2, 121, 2) if math.gcd(r + d, 420) == 1]
    checked = rivals = nodes = 0
    bounds = [(100, 8), (1000, 20), (10000, 36), (100000, 72), (CUTOFF, 112)]
    maxima = [0] * len(bounds)
    for i, p in enumerate(pset):
        if p >= CUTOFF:
            break
        q = pset[i + 1]
        for index, (limit, _) in enumerate(bounds):
            if p < limit:
                maxima[index] = max(maxima[index], q - p)
        if p < 13:
            continue
        assert q * q > q + 120 and q % 420 in heads
        e = (p + 3) // 4
        t = tail(q, e, 121)
        u, v = Q - t, Q + t
        k = i + 2
        while pset[k] <= q + 120:
            n = pset[k]
            a, b = power(q, n, e)
            if (n - q) % 4:
                u, v = u - b, v - a
            else:
                u, v = u + a, v + b
            k += 1
        assert u > 0, (p, q, u)
        bound = next(b for limit, b in bounds if p < limit)
        assert q <= p + bound
        for j in range(p + 1, p + bound + 1):
            if j == q or (j - q) % 4 or j % 420 not in heads:
                continue
            rivals += 1
            if j < q:
                actual = product((u, v), power(j, q, e))
                factor = (Q, Q)
            else:
                actual = u, v
                factor = power(q, j, e)
            if product((Q, Q + tail(j, e, 1)), factor)[1] < actual[0]:
                continue
            jtail = tail(j, e, 121)
            dlist = heads[j % 420]
            coeff = [None] * len(dlist)
            suffix = [(-jtail, jtail)] * (len(dlist) + 1)
            for a_idx in range(len(dlist) - 1, -1, -1):
                d = dlist[a_idx]
                a, b = power(j, j + d, e)
                coeff[a_idx] = (-b, -a) if d % 4 else (a, b)
                r, s = suffix[a_idx + 1]
                suffix[a_idx] = r + min(0, coeff[a_idx][0]), s + max(0, coeff[a_idx][1])
            stack = [(0, (Q, Q))]
            while stack:
                ix, (a, b) = stack.pop()
                nodes += 1
                r, s = suffix[ix]
                if separation(product((a + r, b + s), factor), actual) > 0:
                    continue
                assert ix < len(dlist), (p, q, j)
                c, d = coeff[ix]
                stack.append((ix + 1, (a + c, b + d)))
                stack.append((ix + 1, (a, b)))
        checked += 1
    assert maxima == [b for _, b in bounds]
    return f"Finite certificate accepted: {checked} predecessors, {rivals} rivals, {nodes} branch nodes."


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compare-bend", action="store_true")
    args = parser.parse_args()
    start = time.monotonic()
    statement = run()
    print(statement)
    if args.compare_bend:
        src = Path(__file__).resolve().parents[1] / "src/finite.bend"
        result = subprocess.run(["bend", str(src)], text=True, check=True, capture_output=True)
        assert result.stdout.strip() == statement, result.stdout
        print("Bend output matches the direct Python integer calculation.")
    print(f"Elapsed: {time.monotonic()-start:.2f} s")
