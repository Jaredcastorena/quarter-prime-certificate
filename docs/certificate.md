# Cloitre quarter-exponent certificate in Bend2

**Jared Castorena - Thinking Sand Labs**

Research release 0.1.0. See [the detailed paper](../paper/Cloitre-Quarter-Exponent-Certificate.pdf), its [editable source](../paper/paper.md), [authorship and credits](../AUTHORS.md), and [references](../REFERENCES.md).

The repository is self-contained: the JavaScript references are included in `reference/`. The analytic wrapper computes the reference in Bash and reads its output in Node; it does not require Node child-process spawning.

For the full reproduction with saved evidence:

```sh
python3 scripts/reproduce.py
```

Run in this directory with Bend 2.0.38, Node.js, and Bash:

```sh
./verify.sh
```

This is the port of the **quarter-exponent** supplied JavaScript quarter-exponent certificate,
not the separate earlier `direct-beta-0_258-at-400009.js` experiment.
It verifies the candidate separation proof for s = ceil(p/4) given the known
complete prefix through p, starting with the prefix 2, 3, 5. It does **not**
evaluate the signed beta/Euler-product residual from that prefix, implement an
arbitrary-scale production decoder, benchmark the recurrence against sieving,
or prove that 1/4 is the optimal coefficient.

| Phase | Command | What is constructed and checked |
| --- | --- | --- |
| Seeds | `bend src/seed.bend` | 5→7, 7→11, 11→13, with exponents 2, 2, 3; finds the next prime and prefix wheel natively; rounds the observed and rival enclosures outward, excludes 2 same-sign rivals in total, and rejects a deliberate overlap. |
| Finite bridge | `bend src/finite.bend` | Complete sieve below 397,137, all 33,603 prime predecessors 13 ≤ p < 396,737, 346,015 rivals, and 28,206 branch nodes. Finds true q, checks the candidate gap bound and the sign, and branches until it proves disjointness. |
| Finite proof controls | `bend tests/finite_proof.bend --verdict` | Eight closed law checks: a directed division, a strict separation, rejection of a sign flip and an overlapping box, successful two-branch traversal, rejection when one branch overlaps, and the two junction factorizations. |
| Uniform analytic inequalities | `bash scripts/analytic_run.sh` | 16 residue classes modulo 60, at most 380 merged intervals per class, 29,440 comparisons, strictly positive amplitude and far-gap separation. Recomputes the Taylor and interval arithmetic in Bend. The stronger margin mutation is rejected. |

The analytic runner explicitly uses Bend's JS backend plus Node, not a C
executable. Node executes the generated program and cross-checks its result and numbers with the included independent JS verifier. It does not
supply prime data, interval endpoints, or precomputed branch decisions.
The other phases run directly through the Bend CLI. No GPU, package install, or
compiler upgrade is needed. A direct C executable was not built: the installed
Bend CLI requires Clang and no supported Clang was found on this host.

Optional independent recomputation:

```sh
python3 reference/seed_reference.py --compare-bend
python3 reference/finite_reference.py --compare-bend
node reference/verify-quarter-finite.js
node reference/verify-quarter-analytic.js
```

The Python checks are reference tests only, not host preprocessing. The seed
oracle recomputes every interval with integer arithmetic. The finite oracle
uses Python arbitrary-precision integers as a separate check of the four-limb
Bend arithmetic, builds its own sieve, and compares exact counts. The original
finite JS reference uses directed binary64 instead of fixed point.

## Why the finite interval arithmetic encloses

For `src/finite_arith.bend`, the unit is 2^−36, represented as four radix-4096
digits. Fixed-point division does long division with at most three fractional
digits; its upper endpoint increments exactly when the remainder is nonzero.
Multiplication is the exact integer convolution of those digits: drop the low
three digits for the floor and increment iff any dropped digit was nonzero.
A nonnegative scaling factor uses the appropriate endpoint for each signed
bound. Repeated squaring composes these outward operations, never a rounded
floating-point power. A rival j<q is compared by scaling the true interval down
by (j/q)^s, rather than representing a potentially very large (q/j)^s.
Rivals j>q are scaled down by (q/j)^s.

For the native scan, all ratio divisors are <397,137, so 4096 times a division
remainder is <2^31. Every product column before its carry is below 2^27.
Power bases are ≤1. Every tail prefactor is <28 by
j/[2(s−1)] ≤ 2(p+112)/(p−4), and the interval for a head uses at most 60
terms of magnitude ≤1 plus the unit and tail. Intermediate magnitudes are
therefore far below 4096, the top radix of the representation. Signed
subtraction subtracts the smaller magnitude from the larger. Exponents have
at most 17 bits; 18 iterations suffice. The candidate ranges, even at the
112 gap bound, need at most 28 same-sign offsets.

For p≥13, use a 420 wheel (primes 2,3,5,7 are in the prefix).
In the true head up to q+120, no rough composite can occur because its
prime factors are ≥q and q²>q+120, which the checker tests without overflow.
Each surviving term beyond the leading 1 contributes with sign determined
by its offset modulo 4. Every permitted position in the rival head is treated
as independently optional; the bounds do not use a rival primality oracle.
For offsets after d−1, midpoint integration of the convex x^−s bounds the
sum over odds by j/[2(s−1)] times (j/(j+d))^(s−1), using d=121 for the
detailed head or d=1 for the preliminary upper gate.

## Analytic range and what the kernel verdict means

The uniform argument uses Dusart, Proposition 6.8
(<https://arxiv.org/pdf/1002.0442>, p. 8): for p>396,738,
the next prime is at most p(1+1/(25 log² p)), and is thus below the
weaker endpoint B=4097p/4096+2 once log p≥12.8. Under the strict reading
the excluded integers at the junction are 396,737=11×36,067 and
396,738=2×198,369. No prime predecessor is omitted. Bend certifies the
numeric log condition by an outward Taylor exponential bound, not Dusart
itself.

For p at least the analytic cutoff, the monotone bounds following from
log(1+v)≤v and log(1+v)≥2v/(2+v) apply to every weight
(j/(j+2k))^s for p<j≤B and k≤60. An independent tail bound follows
from log(1+v)≥v/(1+v) and the same midpoint integral. The checker
outward-encloses the explicit bound constants, enumerates optional offsets
2 through 32, encloses later allowed terms by sign, and merges closed
intervals before comparing same-sign candidates. It checks a common far-gap
bound after offset 60 by monotonicity. At scale 10^20 the least certified
near separation is 16,372,449,184,192,077, and the least band lower endpoint
is 13,785,786,751,863,710,918. See `docs/analytic.md` for machine details.

The Bend kernel validates definitions/termination and the *stated* finite
control laws. The exhaustive sieve, branch decisions, and large analytic
integer comparisons are runtime computations. The real-valued Euler-series
identity, log/integral inequalities, and cited prime-gap theorem connect
these checks to the mathematical argument; they are not formalized as
Bend laws. No exhaustive kernel reduction or direct quarter-exponent
beta evaluation is asserted.
