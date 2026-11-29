# Native Bend2 analytic certificate

From this directory run:

```sh
bash scripts/analytic_run.sh
```

The runner requires Bend 2.0.38 and Node.js. It first asks Bend's proof kernel
to check the program, then compiles the Bend source to a temporary JavaScript
module and executes it. The Bash runner separately executes the included JavaScript BigInt reference,
then Node reads that fresh output and compares all reported integer statistics.
This avoids Node child-process restrictions encountered during verification.
The certificate itself does not use imported tables, host preprocessing,
host floating-point arithmetic, an external big-number library, or an
assumed pass bit. The JavaScript host converts output limbs for the reference
comparison. The C/ELF backend was not run: clang is not installed here.

## What is checked

- The Dusart numerical log and tail-prefactor prerequisites at 396,737, the
  strict-cutoff endpoint being composite by `396737 = 11 * 36067`, and the
  numerical tail budget. The external prime-gap theorem itself is a
  mathematical premise, not formalized here.
- Taylor interval evaluation for the exponentials uses 128 terms and one
  outward-rounded bound on the omitted tail (arguments are nonnegative
  and below 32, so successive omitted terms shrink by less than one half).
  All scalings are at the same exact decimal scales as the reference:
  `T = 10^32`, `Q = 10^20`.
- For all 16 units modulo 60, Bend constructs both alternatives at each
  allowed offset through 32, adds directed signed tail padding through
  offset 120 and the (10^{-12}) tail budget, checks positivity, and
  coalesces the resulting intervals into sorted unions.
- Bend compares the resulting candidate unions for all congruent gaps
  4 through 60 inclusive with directed rescaling, and checks the uniform
  far-gap bound. Required separation in both checks is (10^{-6}).
  A second run demanding (10^{-3}) rejects on an actual band pair.

All arithmetic used inside the verifier stays exact: base-65,536
unsigned limbs and ordinary U32 arithmetic whose intermediate values
stay within the U32 range. For multiplication a single limb product plus
carry is at most (65,535^2+65,534<2^{32}). Restoring division works bit by
bit: the partial remainder is doubled and reduced by the positive
divisor when necessary. Endpoints are represented with a common positive
bias during signed interval construction; every enclosure magnitude
included in the table is checked at most (Q), and at most 60 terms
can be subtracted. Bias is removed only after a strict positivity test.

The expected comparison count is 29,440 and the maximum merged count per
class is 380. In units of (Q^{-1}), the minimum near gap is
16,372,449,184,192,077 (class 11, gap 8) and the smallest endpoint is
13,785,786,751,863,710,918. The mutations test actual evaluation, not
fabricated verdict strings. Bend's kernel checked the types and
termination of the code. Correctness of the mathematical reduction from
Euler residuals and of the limb invariants is documented and argued,
not proved in the Bend kernel in this port.
