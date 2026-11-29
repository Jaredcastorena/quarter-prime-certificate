# A Quarter-Exponent Separation Certificate for a Signed Prime Residual

Jared Castorena
Thinking Sand Labs
Technical research report • Version 0.1.0 • November 28, 2026

## Abstract

This report documents a reproducible computer-assisted certificate for identifying the next prime from a known complete prime prefix and a sufficiently accurate signed Dirichlet-beta residual. The exponent is s = ceil(p/4), where p is the final prime of the prefix. The certificate combines three exact small cases, an exhaustive finite verification for 13 ≤ p < 396,737, and uniform interval inequalities above that range. The supplied Bend2 implementation checks 33,603 finite predecessors against 346,015 same-sign rivals, visiting 28,206 branch nodes. A separate analytic computation checks 29,440 interval comparisons across the 16 invertible residue classes modulo 60. Its smallest certified near separation is 16,372,449,184,192,077 units at scale 10²⁰, and its least band endpoint is 13,785,786,751,863,710,918 units. Python arbitrary-precision reference computations reproduce the seed and finite results; a JavaScript BigInt reference reproduces the analytic statistics exactly. Deliberately invalid controls are rejected.

The contribution described here is a separation certificate and its reproducible implementation, rather than a direct numerical evaluation of the quarter-exponent residual. Theorem 11.1 states the main separation result with explicit computational hypotheses; Corollary 11.2 gives the resulting residual-decoding implication. The mathematical interpretation depends on the Euler-product identity, elementary logarithmic and integral inequalities, and an explicit prime-gap result of Dusart. Those analytic premises and the general arithmetic invariants are not formalized in the included Bend laws. The report derives the reduction, explains the arithmetic and algorithms, records the observed outputs, identifies the precise trust boundary, and supplies a self-contained repository. It makes no optimality claim for the coefficient 1/4 and no speed claim against sieving.

**Keywords:** prime recurrence; Dirichlet beta function; signed Euler residual; interval arithmetic; computer-assisted proof; Bend2; reproducibility.

<!-- TOC -->

## 1. Purpose, scope, and attribution

### 1.1 The computational question

Suppose every prime through p is known. Let q be the next prime. The motivating question is whether the information remaining in an Euler product after removing the known prime factors can distinguish q from other integers just beyond p, while using an exponent proportional to p. This project studies a signed residual built from the nonprincipal character modulo 4 and uses both the sign and the magnitude of that residual.

The exponent throughout the certificate is s = ceil(p/4). The decoder considered in the analysis enumerates a finite candidate interval, filters candidates by their residue and small-prime divisibility, and compares the measured residual with a union of outward-enclosed candidate bands. This is a more structured decision rule than merely taking an inverse root and rounding it. A quarter coefficient in this decision rule must not be substituted into a different recurrence without a separate proof.

The supplied programs already contain the certificate calculations. This report reorganizes them into a reproducible research release and gives a mathematical account of what their successful outputs establish. The baseline source import is commit 8c1b437. The computational Bend algorithms are preserved, with test import paths adjusted to the repository layout; packaging changes move the JavaScript references into the repository and change how the analytic wrapper obtains the reference output.

### 1.2 Relationship to the literature

Benoit Cloitre's effective-recurrence work provides the immediate motivation. Section 6 of its second arXiv version treats a Dirichlet-character residual and the extraction of residue information from its sign [1]. The present report adopts that setting, but establishes its own certificate interpretation from the supplied sources. It does not assume every quantitative claim in the motivating paper. In particular, a threshold derived from an absolute tail bound is not automatically a necessary threshold for the actual signed residual: failure of a sufficient bound does not prove failure of the underlying sign test. The candidate-union rule studied here also differs from an inverse-root ceiling formula.

The standard L-series and Euler-product identities used below are recorded in the NIST Digital Library of Mathematical Functions [3]. The only explicit large-prime gap theorem needed for this certificate is Dusart's Proposition 6.8 [2]. The implementation uses the Bend language and toolchain [4]. The precise numerical data and code-level descriptions in this report come from the supplied source snapshot and its reruns [5].

### 1.3 Claims and nonclaims

The demonstrated computational result is that the implemented seed, finite, and analytic separation checks succeed and agree with their references. A mathematical implication is then obtained by combining those checked inequalities with the enclosure arguments developed below. This is a conventional computer-assisted argument with a stated trusted computation; it is not a complete theorem proved inside a proof assistant.

The release does not directly compute the residual at the quarter exponent from an arbitrary prefix. It does not implement a production decoder, certify arbitrary user-supplied prime prefixes, prove the coefficient 1/4 optimal, establish a complexity advantage, or demonstrate a native C or GPU build. A separate older direct-beta pilot is included for provenance but is not evidence of quarter-exponent evaluation.

## 2. Definitions and the signed residual

### 2.1 The character, prefix, and rough integers

Let p ≥ 5 be prime, let P(p) denote the product of all primes at most p, and assume the full prefix is known without omissions. An integer n is p-rough here if gcd(n, P(p)) = 1. In particular, every prime factor of a p-rough integer greater than one exceeds p. The character χ₄ takes the value 0 on even integers, +1 on integers congruent to 1 modulo 4, and -1 on integers congruent to 3 modulo 4.

:::math
β(s) = L(s, χ₄) = ∑<sub>n≥1</sub> χ₄(n) n<super>-s</super>,    s &gt; 1.    (1)
:::

Define the residual after removing the known Euler factors:

:::math
R<sub>p</sub>(s) = β(s) ∏<sub>t≤p, t prime</sub> (1 - χ₄(t)t<super>-s</super>) - 1.    (2)
:::

Absolute convergence for s > 1 justifies expanding the remaining Euler product and canceling finitely many known factors [3]. Consequently,

:::math
R<sub>p</sub>(s) = ∑<sub>n&gt;1, gcd(n,P(p))=1</sub> χ₄(n)n<super>-s</super>.    (3)
:::

The sum contains all surviving rough integers, including composites and prime powers. It is not an infinite sum over primes alone. This distinction matters in the small cases and in the tail. The finite verifier uses primes in its short actual head only after checking that no rough composite can lie there.

### 2.2 Normalization by the unknown successor

Let q be the least prime greater than p. It is also the least integer greater than one that is coprime to P(p). With s = ceil(p/4), define the normalized amplitude

:::math
A<sub>q</sub> = χ₄(q)q<super>s</super>R<sub>p</sub>(s).    (4)
:::

Since q is odd, χ₄(q)² = 1. Writing surviving integers after q as q + 2k gives

:::math
A<sub>q</sub> = 1 + ∑<sub>k≥1</sub> ε<sub>k</sub>(-1)<super>k</super>(q/(q+2k))<super>s</super>,    ε<sub>k</sub> ∈ {0,1}.    (5)
:::

Here εₖ is one exactly when q + 2k is p-rough. The alternating sign in (5) follows directly from χ₄(q+2k)χ₄(q) = (-1)ᵏ. The pattern of optional positions depends on q modulo a wheel, while the exact roughness depends on the full prefix.

If an enclosure proves A_q > 0, then the sign of R_p(s) is χ₄(q). Thus a positive residual restricts q to 1 modulo 4 and a negative residual restricts it to 3 modulo 4. The magnitude contains the remaining location information. Positivity is therefore part of the certificate, not an assumed behavior of a signed series.

### 2.3 Candidate bands

For a hypothetical next prime j > p, the leading normalized term is one. Subsequent allowed positions can conservatively be treated as independently absent or present. This relaxation deliberately includes patterns that cannot arise from any actual prime prefix. Enlarging a candidate's set of possible amplitudes is safe: exclusion of the larger set excludes every admissible arithmetic pattern within it.

Let C_j be such a union of normalized amplitude intervals. In residual units its positive-magnitude candidate set is j^(-s) C_j. A correct next-prime hypothesis must contain the true magnitude in this set. The actual finite amplitude is enclosed more tightly, using the offline sieve; each rival is still bounded without asking whether the rival is prime.

The logical distinction is important. The sieve supplies ground truth for an exhaustive finite certificate. It is not a hidden primality query in the hypothetical online candidate decoder. The release verifies that an adequately evaluated residual would distinguish candidates; it does not yet perform that residual evaluation in general.

## 3. Enclosure principles and the decision rule

### 3.1 A midpoint bound for the omitted odd tail

For fixed j > 0 and s > 1, the function f(x) = (j/x)^s is positive, decreasing, and convex. If a head includes all even offsets through an even number H, the remaining odd-integer positions begin at j + H + 2. Convexity implies that each center value is at most the average over its width-two cell. Summing disjoint cells therefore gives

:::math
∑<sub>k≥H/2+1</sub> (j/(j+2k))<super>s</super> ≤ ½ ∫<sub>j+H+1</sub><super>∞</super> (j/x)<super>s</super> dx.    (6)
:::

Evaluating the integral yields the working bound

:::math
T(j,s,d) = j/[2(s-1)] · (j/(j+d))<super>s-1</super>,    d = H+1.    (7)
:::

Dropping wheel restrictions can only enlarge the absolute tail. Thus adding the symmetric interval [-T,T] is safe even though the actual tail has signs, arithmetic exclusions, and correlations. The seed head uses H = 10,000 and d = 10,001. The finite detailed head uses H = 120 and d = 121. A preliminary finite upper gate uses H = 0 and d = 1.

No cancellation assumption is needed for this bound. This is why it can be used for every hypothetical rival, including a composite j that has survived the small wheel. The price is a wider interval, recovered where necessary by branching on the early optional terms.

### 3.2 Directed arithmetic

An interval operation must round its lower endpoint downward and its upper endpoint upward. Exact rational arithmetic is an ideal reference; the implementation instead uses fixed-point integer arithmetic with explicitly directed rounding. If Q is the scale and a,b are nonnegative integers, the scaled ratio is enclosed by floor(Qa/b) and ceil(Qa/b). For scaled nonnegative products, divide the exact integer product by Q and retain a one-unit upward correction if the discarded remainder is nonzero.

A signed endpoint changes which factor endpoint is extremal. Multiplying a negative lower endpoint by a nonnegative interval uses the larger factor and rounds the magnitude upward. Multiplying a positive lower endpoint uses the smaller factor and rounds downward. The upper endpoint uses the complementary choices. Treating negative endpoints like positive ones would invalidate the enclosure; the finite arithmetic implements the signed cases explicitly.

### 3.3 Strict separation

Two closed intervals [a,b] and [c,d] are certified disjoint only if b < c or d < a. Contact at one endpoint is not separation. A union is excluded only after every branch that could contain the actual value has been excluded. A successful sibling cannot compensate for an overlapping branch.

For a true successor q and rival j > q, the finite checker compares the actual normalized interval with the rival interval multiplied by (q/j)^s. For j < q, it scales the actual interval by (j/q)^s instead. This symmetric choice avoids representing large powers greater than one. Both comparisons are equivalent to comparing residual magnitudes because they multiply both sides by the same strictly positive quantity.

### 3.4 What a sufficient residual enclosure would provide

Assume a candidate list contains q, the actual amplitude is positive, and the actual residual value has positive distance from every same-sign rival set. An interval evaluator for R_p(s) can then be refined until its enclosure resolves the sign and intersects only the true candidate's residual set. The candidate list is finite, so the minimum of the finitely many positive distances is positive. Absolute convergence also permits arbitrarily accurate evaluation in principle.

This is an existence and correctness implication, not a timing result. A uniformly scaled analytic gap must be converted back into residual units using a factor of approximately q^(-s). The amount of precision needed can therefore be very large. A robust implementation must check the achieved enclosure, rather than infer that machine floating-point precision is adequate from a normalized gap alone.

## 4. Exact starting cases

### 4.1 Coverage and construction

The induction starts with the known prefix 2,3,5. The seed program checks the transitions after p = 5,7,11. It finds the successor within the eight following integers and constructs the product of the known prefix primes. Its primality predicate is specialized to the actually used range 2 through 19; outside that domain it is not a general primality test.

The resulting wheels are 30, 210, and 2310. The historical JavaScript seed script uses twice these moduli. Repeating a factor of two does not change coprimality, so the admitted odd positions are the same. The exponent is derived from (p+3)//4. A different expression in the older JavaScript seed reference happens to produce the same exponents on these three inputs; it is not an identity for arbitrary p.

For the true seed amplitude, every p-rough term through q + 10,000 is included with its exact sign. This includes rough composites where they occur. Rival heads treat eligible positions as optional. A midpoint tail bound encloses all remaining positions. The scale is Q_seed = 32768 = 2¹⁵.

### 4.2 Observed output

All endpoint and margin entries in the following table are integer units of 1/32768. A seed's minimum margin includes its positive lower endpoint as well as any rival separations; thus a case with zero rivals still has a meaningful positivity margin.

| p | q | s | Lower units | Upper units | Rivals | Minimum margin |
| --- | --- | --- | --- | --- | --- | --- |
| 5 | 7 | 2 | 35,470 | 38,299 | 1 | 6,977 |
| 7 | 11 | 2 | 10,679 | 13,363 | 0 | 10,679 |
| 11 | 13 | 3 | 31,469 | 33,550 | 1 | 9,400 |

The pass condition requires margin > 0.001, implemented as 1000 × margin_units > 32768. Each ordinary seed passes. The deliberate overlap mutation includes the true q itself as a rival. For p = 5 this raises the rival count to two and reduces the minimum margin to zero; the mutation is correctly rejected.

The independent Python oracle forms unrestricted integer powers and integer quotients. Its exact output matches the Bend rows. The older JavaScript floating-point intervals are narrower and have different endpoints, so numerical equality with those endpoints is neither expected nor asserted. Both methods certify the same seed transitions.

### 4.3 Seed arithmetic domain

The largest candidate is 19 and the largest exponent is 3. The numerator in a scaled power ratio is at most 32768 × 19³ = 224,755,712. Denominator exponentiation is capped: once the denominator is known to exceed the numerator, a scaled floor of zero and ceiling of one suffice. Multiplication is guarded before exceeding the cap. Sums contain at most 5,000 candidate terms of at most one unit-scale each.

The code separately accumulates positive and negative contributions, checks the final unsigned endpoint conditions, and requires the upper endpoint to be less than four scale units. Rival scaling only admits j ≥ q in these seeds. This limits scale products to values that fit U32. These are domain arguments for the executed fixtures; they are not universal arithmetic theorems about unrestricted calls to the seed helpers.

## 5. The finite bridge

### 5.1 Sieve extent and gap tiers

The finite cutoff is P₀ = 396,737. The sieve contains all primes below 397,137, leaving room for the next prime and the 120-offset actual head near the end of the checked predecessor range. It is a native Eratosthenes sieve in Bend. The extraction starts at 397,136 and reaches 2. Composite marking includes all necessary bases through 630; 631² exceeds the extent.

The candidate endpoint is p + G(p), with the following gap tiers. The Python reference recomputes the maximum prime gaps and asserts equality with the listed values. Bend checks the successor against the selected bound at each scanned predecessor.

| Condition on p | G(p) | Role |
| --- | --- | --- |
| p < 100 | 8 | Smallest tier, also covers seed windows |
| 100 ≤ p < 1,000 | 20 | Finite candidate interval |
| 1,000 ≤ p < 10,000 | 36 | Finite candidate interval |
| 10,000 ≤ p < 100,000 | 72 | Finite candidate interval |
| 100,000 ≤ p < 396,737 | 112 | Final finite tier |

Every prime predecessor 13 ≤ p < P₀ is counted. There are 33,603 such predecessors. The seed transitions are reported separately, so there is no double counting at p = 11 or p = 13.

### 5.2 Why the true short head uses primes

For each predecessor p, let q be its actual successor from the sieve. A p-rough composite has at least two prime factors, both at least q, so it is at least q². The checker verifies q² > q + 120 before forming the actual head. Therefore every p-rough integer in the interval (q,q+120] is prime, and the complete sieve supplies precisely the needed head terms.

The implementation checks the square inequality through integer division, avoiding a potentially overflowing q × q multiplication. It also verifies that q survives the wheel. With p ≥ 13, the prefix includes 2,3,5,7, so the fixed wheel modulus 420 is valid.

The actual interval is initialized to 1 plus the symmetric tail enclosure. Every later prime through q + 120 adds its directed interval with sign determined by its offset modulo 4. A strictly positive lower endpoint certifies the residual sign at that predecessor.

### 5.3 Rival enumeration and the inexpensive gate

Candidates j lie in (p,p+G(p)], share q's residue modulo 4, survive the 420 wheel, and differ from q. No further primality test is used to exclude a rival. The maximum width 112 means there are at most 28 positions of one residue class before wheel filtering; the loop fuel is 29, sufficient to cover them.

Before building a detailed rival head, the checker uses the all-odd upper bound 1 + T(j,s,1). If its appropriately rescaled upper endpoint is below the actual lower endpoint, the rival is excluded immediately and contributes no branch node. This cheap gate is mathematically conservative because it ignores all negative contributions and includes every possible odd tail position.

### 5.4 Branch-and-bound

If the upper gate fails, the program constructs directed signed coefficient intervals for all wheel-allowed even offsets through 120. Each is optional. Suffix envelopes collect the smallest and largest possible contributions of the remaining slots, including the symmetric tail. At a node, the partial sum plus its suffix envelope is rescaled and compared with the actual interval.

If the intervals are strictly separated, the node succeeds. Otherwise the next slot branches into absence and presence. Both child results must succeed. At the end of the slot list, unresolved overlap fails. The recursion visits a finite tree because every descent removes a slot. Termination alone does not imply success; the explicit Boolean result distinguishes excluded and unresolved leaves.

The output counts 346,015 rivals and 28,206 visited branch nodes. The latter is not the number of rivals or the number of fully expanded combinations. It includes internal and terminal nodes for detailed checks, while rivals handled by the cheap gate contribute zero. The two-child law control below fixes the intended counting convention at three nodes.

### 5.5 Finite results and cross-checks

The native Bend output is:

```text
Finite certificate accepted: 33603 predecessors,
346015 rivals, 28206 branch nodes.
```

The program prints this sentence on one line; the display above wraps it for the page. Python constructs its own sieve, uses unbounded signed integers at the same scale, and reproduces the entire statement exactly. Its directed products use language-level floor division, including for negative inputs, instead of the Bend limb representation.

The JavaScript finite reference uses guarded binary64 arithmetic and reports the same counts with an empty failure list. It records a smallest separation encountered at an accepted detailed node of approximately 0.0008136525922677883, at p = 281609, q = 281621, rival j = 281629, depth 3. This statistic does not cover cheap-gate margins and is not presented as a global finite precision budget. Different arithmetic and scaling strategies need not produce identical endpoint values.

## 6. Finite fixed-point arithmetic and invariants

### 6.1 Representation

The finite implementation stores a nonnegative fixed-point quantity in four little-endian radix-4096 limbs. The scale is Q_f = 4096³ = 2³⁶. The low three limbs represent the fractional part and the fourth carries the integer part. Signed quantities pair a magnitude with a positive or negative tag. An interval has independently signed lower and upper endpoints.

:::math
value(d₀,d₁,d₂,d₃) = (d₀ + 4096d₁ + 4096²d₂ + 4096³d₃)/2³⁶.    (8)
:::

Addition carries across limbs. Subtraction borrows and is used only with the larger magnitude first; sign selection is performed before subtraction. Signed comparison treats the two representations of zero consistently. A negative tagged zero is not strictly below positive tagged zero.

### 6.2 Division and multiplication

A ratio a/b is evaluated by integer division followed by three radix-4096 fractional digits. The final remainder controls the upward correction. All ratio divisors used in the finite scan are below 397,137, so 4096 times a remainder is below 1,626,673,152, safely below 2³¹. This bound is specific to the finite scan and its controls.

Multiplication convolves the four limbs, carrying after every column. The low three output digits are discarded for the fixed-point floor. A bitwise combination of their remainders determines whether the ceiling must increase by one last-place unit. No floating-point conversion enters this calculation.

For canonical limbs below 4096, a central column contains at most four products of size 4095² and a small carry, well within U32. The executed amplitudes and tail prefactors keep the integer limb far below 4096. This invariant must be preserved when extending the parameter range; the type alone does not enforce it.

### 6.3 Powers and magnitude bounds

Repeated squaring composes outward products of nonnegative intervals. Bases are no larger than one because of the choice of rescaling direction. The exponent in the finite bridge is at most 99,184, requiring at most 17 binary digits; the implementation supplies 18 iterations. The tail uses exponent s-1.

Every finite tail prefactor obeys the loose bound

:::math
j/[2(s-1)] ≤ 2(p+112)/(p-4) &lt; 28,    p ≥ 13.    (9)
:::

A head includes at most 60 terms of magnitude at most one, in addition to the leading unit and tail. Intermediate magnitudes are therefore far below the top-limb capacity. This reasoning explains why U32 operations remain exact for this run. The Python comparison provides an independent implementation check, but neither it nor eight concrete laws constitutes a general proof of these invariants for all possible arguments.

## 7. The cutoff and the analytic candidate interval

### 7.1 External gap premise

Dusart's Proposition 6.8 states that for x > 396,738 there is a prime in (x, x(1 + 1/(25 log²x))] [2, p. 8]. This theorem supplies the candidate range beyond the finite bridge. The code checks a numerical prerequisite by enclosing exp(12.8) strictly below 396,738. Since 25 × 12.8² = 4096, the resulting endpoint is bounded by the convenient expression

:::math
B(p) = (4097/4096)p + 2.    (10)
:::

The extra two units make the endpoint slightly more permissive. Integer candidates can be restricted to j ≤ floor(B(p)). The numerical certificate does not prove Dusart's theorem; it checks the constants needed to use this published premise.

### 7.2 No omitted prime at the junction

The finite bridge stops before 396,737, while the strict hypothesis in the published theorem starts above 396,738. Both intervening integers are composite:

:::math
396737 = 11 × 36067,    396738 = 2 × 198369.    (11)
:::

These factorizations are included as closed Bend laws. Therefore no prime predecessor is omitted. The analytic inequalities are bounded using P₀ = 396,737 as a convenient common lower parameter, but the external gap theorem is only invoked where its strict hypothesis holds. The next predecessor on the prime sequence after the finite range is handled by that theorem.

### 7.3 Logarithmic inequalities

For v ≥ 0, the following elementary bounds are sufficient:

:::math
2v/(2+v) ≤ log(1+v) ≤ v,    log(1+v) ≥ v/(1+v).    (12)
:::

For completeness, subtract each proposed lower bound from log(1+v). The derivative of the first difference is v²/[(1+v)(2+v)²], and the derivative of the second is v/(1+v)². Both differences vanish at zero and have nonnegative derivatives. The upper bound follows because the derivative of v-log(1+v) is v/(1+v). These arguments are ordinary real analysis, not encoded Bend laws.

The inequalities translate power weights into exponentials whose arguments are bounded by rational functions of p. The monotonicity of those rational functions permits evaluation at P₀ once and for all.

## 8. Uniform coefficient and tail bounds

### 8.1 Coefficients through offset 120

For p ≥ P₀, p < j ≤ B(p), and 1 ≤ k ≤ 60, write w_k(j,p) = (j/(j+2k))^s. Using s ≤ (p+3)/4 and log(1+v) ≤ v gives an upper bound on the positive exponent -log(w_k). Using s ≥ p/4 and the first lower logarithmic bound gives a lower bound. The resulting constants are

:::math
a<sub>k</sub> = k(2P₀+6)/(4P₀),    b<sub>k</sub> = 2048P₀k/[4097P₀+(k+2)4096].    (13)
:::

:::math
exp(-a<sub>k</sub>) ≤ w<sub>k</sub>(j,p) ≤ exp(-b<sub>k</sub>).    (14)
:::

Indeed, the upper exponent bound k(p+3)/(2p) decreases with p. The lower exponent bound 2048pk/[4097p+(k+2)4096] increases with p. Evaluating both at P₀ is conservative. The same bounds apply to candidate rescaling: if j' = j + g and g = 2k, then (j/j')^s is a weight of this form.

The domains are checked before the Taylor routine is used. All exponential arguments in this certificate are nonnegative and below 32, including the tail prerequisite. These fixed-domain checks are essential to the omitted-series bound.

### 8.2 The uniform far tail

The detailed head ends at offset 120. Its tail magnitude is bounded by T(j,s,121). First,

:::math
j/[2(s-1)] ≤ 2B(p)/(p-4) &lt; 3.    (15)
:::

The final strict inequality holds at P₀ and strengthens as p increases. Next, using log(1+v) ≥ v/(1+v),

:::math
(s-1)log(1+121/j) ≥ λ₀ = 121·1024(P₀-4)/[4097P₀+123·4096].    (16)
:::

The code proves numerically that exp(λ₀) > 3 × 10¹². Therefore the normalized omitted tail is strictly less than 10⁻¹² for every candidate in the analytic range. The interval construction pads each side by exactly that budget, represented at scale 10²⁰.

No statement about the tail's actual sign is needed. Wheel restrictions, absence of early rough composites, and alternating cancellation might allow tighter estimates, but the certificate does not rely on them for this tail bound.

### 8.3 Taylor enclosure

The analytic implementation uses T = 10³² as its working exponential scale. Starting with the exact constant term T, it recursively floors and ceilings each term of the positive Taylor series through degree 128. For a rational argument x = a/b, the recurrence divides by b·k at step k.

:::math
exp(x) = ∑<sub>k=0</sub><super>128</super> x<super>k</super>/k! + remainder.    (17)
:::

For 0 ≤ x < 32, ratios of successive omitted terms are below 32/130 < 1/2. Hence the remaining sum is at most twice the first omitted term. The upper enclosure adds twice an upward-rounded degree-129 term. The lower partial sum needs no remainder correction because every term is nonnegative.

To enclose exp(-x), the checker divides the product Q_aT, where Q_a = 10²⁰, by the opposite endpoint of the exp(x) enclosure. Downward division by the upper endpoint gives the lower reciprocal; upward division by the lower endpoint gives the upper reciprocal. These directed reciprocal bounds become the coefficient intervals in (14).

## 9. Analytic unions and separation

### 9.1 The 16 wheel classes

The analytic range uses the wheel 60 = 2²·3·5. Its invertible classes are 1,7,11,13,17,19,23,29,31,37,41,43,47,49,53,59. A candidate divisible by 2,3, or 5 cannot be the next prime after the known prefix. Unlike the finite wheel, the analytic relaxation does not exclude multiples of 7. This deliberate weakening reduces the number of residue classes and still leaves enough separation.

For each class r, an offset 2k is allowed only when gcd(r+2k,60) = 1. At offsets through 32, corresponding to k ≤ 16, the construction doubles its list of intervals into the absent and present alternatives. A negative coefficient contributes [-upper_k,-lower_k]; a positive coefficient contributes [lower_k,upper_k]. The decisions are independent, so every genuine roughness pattern is included.

### 9.2 Tail padding and merging

For allowed positions 34 through 120, the algorithm does not branch. It adds the full possible magnitude of each negative coefficient to the lower padding and each positive coefficient to the upper padding. Both sides also receive the uniform 10⁻¹² far-tail budget.

Intervals are constructed with a large positive bias to avoid signed arbitrary-length integers. The starting center is 128Q_a; subtracting 127Q_a after the offsets leaves the required leading unit. At most 60 terms, each bounded by Q_a, can be subtracted. Positivity is checked before bias removal. If any band fails, the table is rejected rather than silently accepting a truncated list.

The sorted interval list is coalesced whenever closed intervals overlap or touch. Merging preserves the enclosed set. The largest resulting union contains 380 intervals. This is a merged count, not the number of raw optional configurations and not the number of classes.

### 9.3 Near candidates

The sign restriction makes the difference between same-sign odd candidates a multiple of four. For gaps g = 4,8,...,60, the checker compares the class-r union with the class-(r+g) union scaled down by the enclosure for (j/(j+g))^s. Classes that are not invertible modulo 60 are skipped.

Each comparison traverses two sorted lists. At every pair, a strictly positive separation greater than 10⁻⁶ is required. The list whose current upper endpoint is smaller advances. This sweep is sufficient because all skipped intervals in the other list lie still farther away in the ordering. Directed scaling preserves the endpoint ordering because its factors are nonnegative constants for the comparison.

There are 29,440 visited interval pairs. This count is a deterministic statistic of the sweep, not the size of the Cartesian product of every union with every other union. The minimum encountered separation is at class 11 with gap 8.

### 9.4 Larger gaps

For any same-sign gap greater than 60, monotonicity in the gap bounds the scale factor by the upper coefficient at k = 30. Let L be the smallest lower endpoint over all classes and H the largest upper endpoint. A sufficient common far-gap condition is

:::math
L - H·upper(w₃₀) &gt; 10⁻⁶,    with the product rounded outward.    (18)
:::

This check covers every larger candidate gap without enumeration. It also explains why the finite list of near gaps suffices even though the analytic candidate window grows with p.

### 9.5 Exact analytic output

At Q_a = 10²⁰, the output statistics are:

| Statistic | Observed value |
| --- | --- |
| Compared interval pairs | 29,440 |
| Maximum merged intervals in one class | 380 |
| Worst near class and gap | r = 11, g = 8 |
| Smallest near separation, integer units | 16,372,449,184,192,077 |
| Smallest near separation, normalized | 0.00016372449184192077 |
| Least lower endpoint, integer units | 13,785,786,751,863,710,918 |
| Least lower endpoint, normalized | 0.13785786751863710918 |
| Required near and far margin | Strictly greater than 0.000001 |
| Excessive-margin control | Rejected at r = 11, g = 8 |

The minimum near separation is about 163.72449 times the demanded margin. It is less than 0.001, so a second evaluation requiring a margin greater than 0.001 is correctly rejected. The message `FAIL overlap` names the code's failed separation predicate; in this mutation it means insufficient margin, not necessarily literal intersection of the original bands.

The Bend output encodes large integers as little-endian base-65536 digits. The JavaScript wrapper reconstructs exact BigInts, compares all six reported statistics against a fresh reference run, and separately checks the mutation's rejection string. No prime table, precomputed coefficient, or successful-result bit is passed into the Bend computation.

## 10. Analytic multiword arithmetic

### 10.1 Representation and operations

The analytic code uses variable-length lists of base-65536 limbs, stored least significant first. Zero is the empty list. Normalization removes high zero limbs so that length-sensitive comparisons remain valid. Addition carries a bounded amount across limbs. Subtraction is used with a greater-or-equal minuend, and its branch conditions supply that precondition.

Multiplication combines one-limb products with carries and recursively shifted partial products. The largest one-limb product-plus-carry is 65535² + 65534 = 4,294,901,759, less than 2³². This is why U32 arithmetic can represent the intermediate exactly. It is not sufficient merely to say that the final result is a big integer; each limb operation must also avoid wraparound.

Division is restoring binary long division over the dividend's limbs in most-significant-first order. The partial remainder is doubled, the next bit is added, and the positive divisor is subtracted when needed. The quotient and remainder are multiword integers. The ceil operation increments the quotient exactly when the final remainder is nonzero. Divisors in the certificate are positive; the helper is not a total mathematical division operation at zero.

### 10.2 Bias and collection invariants

The unsigned representation is compatible with alternating contributions only because the band construction maintains a sufficiently large common bias. The algorithm checks each used coefficient's upper bound against Q_a. With no more than 60 subtractions, the initial 128Q_a center stays positive during construction. Removing the bias and lower padding is guarded by a strict positivity comparison.

List operations also depend on invariants. The merge fuel equals the sum of the two input lengths; each step removes one head, so that fuel suffices. The near-comparison fuel is one plus the sum of the band counts. The current implementation contains fallback branches for exhausted fuel or missing lookup entries, but the intended call sites generate all 16 required classes and all 60 required terms. Changes to those domains must preserve these relationships.

These obligations are documented and supported by reference agreement. They are not claimed to be universally quantified Bend theorems. A future formalization should state canonical-digit, sorted-list, coverage, and nonzero-divisor invariants directly and connect them to the output predicates.

## 11. Assembling the certificate

### 11.1 Candidate sets and computational hypotheses

The following statement collects the paper's main mathematical claim. It is a computer-assisted theorem conditional on the explicitly stated computational hypotheses, not a claim of an end-to-end kernel proof.

For a prime p ≥ 5, put s = ceil(p/4), let q be the least prime greater than p, and let R = R_p(s) be the residual in (2), formed from the complete prime prefix. Set P₀ = 396,737. Define the candidate endpoint U(p) to be p + G(p) for p < P₀, using the gap tiers in Section 5.1 (including G(p) = 8 for the seeds), and floor((4097/4096)p + 2) for p ≥ P₀. Define the wheel W(p) to be P(p) for p = 5,7,11; 420 for 13 ≤ p < P₀; and 60 for p ≥ P₀. The finite candidate set is

:::math
K<sub>p</sub> = {j ∈ ℤ : p &lt; j ≤ U(p), gcd(j,W(p)) = 1}.    (19)
:::

For each j in K_p, let C_(p,j) be the normalized optional-head enclosure prescribed in Sections 4, 5, and 9 for the applicable range, intersected with [0,∞). In the seed range this is the wheel-filtered optional head through offset 10,000 with its symmetric tail. In the finite range it is the union of all optional-head branches through offset 120 with its symmetric tail; branch-and-bound may certify exclusion without materializing that whole union. In the analytic range it is the merged class-(j mod 60) union of Section 9. In every case C_(p,j) is a finite union of closed bounded intervals. Define its residual-magnitude set by

:::math
M<sub>p,j</sub> = j<super>-s</super>C<sub>(p,j)</sub>.    (20)
:::

The tighter actual-successor intervals computed from the finite sieve are auxiliary certificates for the proof; they are not substituted for these optional candidate sets in the decoder.

**Computational hypothesis H1 (sound execution).** On the executed domains, the integer and multiword operations have their stated exact semantics, every interval operation rounds outward, and the sieve, candidate enumeration, branch traversal, class lookup, merging, and interval sweep are complete and preserve the enclosures described in Sections 4-10. In particular, no overflow, exhausted-fuel fallback, or missing table entry invalidates a successful check.

**Computational hypothesis H2 (accepted certificate).** The unmodified seed, finite, and analytic certificate runs accept with the coverage and strict inequalities reported in Sections 4.2, 5, and 9.5 and recorded in Appendix E. This includes the finite successor bounds, positive actual lower endpoints, every same-sign rival exclusion, the exponential prerequisites, positive analytic bands, and the near- and far-gap checks. The saved runs and independent reference agreement are evidence for H1-H2; eight closed Bend laws do not establish H1 universally.

### 11.2 Theorem 11.1 - Quarter-exponent successor separation

**Theorem 11.1.** Assume H1-H2, the Euler-product identity (3), the logarithmic and tail inequalities proved in Sections 3 and 7-8, and Dusart's Proposition 6.8 in the range p > 396,738. Then, for every prime p ≥ 5 with its complete prime prefix, the following conclusions hold at s = ceil(p/4):

**(i) Coverage and sign.** The successor q belongs to K_p, the normalized amplitude A_q is strictly positive, and sign(R) = χ₄(q).

**(ii) Containment and exclusion.** The true magnitude belongs to M_(p,q), and it has positive distance from every other candidate set of the same character sign:

:::math
|R| ∈ M<sub>p,q</sub>,    dist(|R|, M<sub>p,j</sub>) &gt; 0<br/>
for every j ∈ K<sub>p</sub> with j ≠ q and χ₄(j) = χ₄(q).    (21)
:::

Here dist(x,S) is inf{|x-y| : y ∈ S}, with distance to the empty set defined as +∞. Thus q is the unique candidate of the observed character sign whose prescribed magnitude set contains |R|. The statement does not assert disjointness of every pair of finite-range candidate sets; it asserts separation of the true residual from each rival.

**Proof.** First, the seed and finite successor-bound checks place q at or below U(p) for p < P₀. For larger prime p, the two identities in (11) exclude p = 396,737 and p = 396,738, so p > 396,738. Dusart's proposition and the exponential prerequisite in Section 7.1 then give q ≤ U(p). Every prime divisor of W(p) belongs to the known prefix and is less than q. Therefore gcd(q,W(p)) = 1, proving q ∈ K_p in every range.

Second, identity (3) gives the normalized expansion (5). Every actual p-rough head position survives the applicable wheel. Its presence or absence is among the optional choices defining C_(p,q), while the midpoint bound (7) encloses the omitted tail. In the analytic range, (14)-(16) enclose the coefficients and tail uniformly for every candidate in (19); interval merging preserves that containment. Once positivity is established below, intersecting the candidate enclosure with [0,∞) does not remove A_q. Consequently A_q ∈ C_(p,q) and |R| ∈ M_(p,q).

Third, for p = 5,7,11, the actual intervals in Section 4.2 have strictly positive lower endpoints. The seed checker exhausts the eight-integer candidate window and certifies a strictly positive gap from every admissible same-sign rival. No smaller same-sign wheel survivor occurs before q in these three cases; the seed checker would reject such an occurrence rather than silently skip it. Directed rescaling by (q/j)^s converts these checks into strict residual-magnitude separation.

Fourth, for 13 ≤ p < P₀, the complete sieve supplies q and its actual head. The checked inequality q² > q + 120 ensures that this short rough head consists exactly of the sieve primes used in Section 5.2. H1-H2 give a positive actual interval and exhaustive rival coverage. A rival is excluded either by the conservative upper gate or by successful traversal of both alternatives at every required branch. For j < q the actual interval is scaled by (j/q)^s; for j > q the rival interval is scaled by (q/j)^s. These are positive common rescalings, so each certified strict gap implies (21).

Fifth, in the analytic range, the positive least band endpoint reported in Section 9.5 proves A_q > 0. Two same-sign candidates have a nonzero gap divisible by four. Order them as a < b. If b-a ≤ 60, the class comparison in Section 9.3 proves C_(p,a) disjoint from (a/b)^s C_(p,b), with a strict positive gap. If b-a > 60, the common far-gap inequality (18) gives the same conclusion. Multiplication by a^(-s) preserves strict separation, yielding disjoint residual-magnitude sets and hence (21). The coefficient bounds are uniform in p, so these finitely many interval checks cover all prime predecessors in this range, not just sampled predecessors.

Finally, the seeds, finite range, and analytic range exhaust all primes p ≥ 5. Since A_q = χ₄(q)q^s R > 0 and q^s > 0, sign(R) = χ₄(q). The containment and strict exclusions above prove uniqueness. This completes the proof under the stated hypotheses.

### 11.3 Corollary 11.2 - Decoding from a sufficiently accurate enclosure

**Corollary 11.2.** Under the hypotheses of Theorem 11.1, for each fixed prime p ≥ 5 there exists a number δ_p > 0 such that any closed interval I containing R_p(s) with width less than δ_p resolves its sign and intersects, in magnitude, exactly one candidate set of that sign: M_(p,q).

**Proof.** Let m = |R| > 0. There are finitely many same-sign rivals. By (21), each nonempty rival set has positive distance from m. Let d be the minimum of those distances, with d = +∞ if there are no nonempty rival sets, and choose δ_p = min(m,d)/2. Every point of an interval containing R and of width less than δ_p lies within δ_p of R, so I avoids zero. Its magnitude interval contains m, meets M_(p,q), and cannot meet any same-sign rival set. Thus the unique surviving candidate is q.

For each fixed p, absolute convergence and a computable tail bound permit arbitrarily narrow residual enclosures in principle. Starting from the known prefix 2,3,5, the corollary therefore supplies a correctness argument for repeated successor recovery if such an evaluator and the prescribed candidate decoder are implemented. It gives no uniform precision bound or efficiency guarantee. The supplied release certifies separation; it does not implement the full evaluator and decoder at arbitrary scale. Neither Theorem 11.1 nor Corollary 11.2 is encoded as a universal Bend law in this release.

### 11.4 Why the quarter coefficient is not claimed optimal

The argument uses relaxations: a small wheel, independent optional terms, symmetric tails, fixed head cutoffs, interval overestimation, and a fixed margin. Failure with a smaller exponent could reflect any of these choices. Conversely, success at one coefficient says nothing by itself about a lower bound for every possible decoder.

The oversized-margin mutation concerns the same coefficient with a more demanding acceptance threshold. It is not a failed experiment at a smaller coefficient. No search over coefficients was performed in this release, and no mathematical obstruction at coefficients below 1/4 is established.

### 11.5 Precision and complexity

The normalized intervals are modest in size, while the raw residual is of order q^(-s). A straightforward absolute representation can require roughly s·log₂q bits just to resolve that scale, before guard precision. With s approximately p/4, that scale grows proportionally to p log p. This is a magnitude estimate, not a full operation-count analysis of an optimized evaluator.

The finite certificate is an offline exhaustive computation and uses a sieve intentionally. The analytic certificate is a fixed computation of universal inequalities. Neither runtime measures the cost of repeatedly evaluating beta, removing prefix factors, and decoding successors. Performance comparisons with sieving require a separate benchmark of the complete operation under matched output and precision requirements.

## 12. Proof controls and the trust boundary

### 12.1 What the kernel checks

The release runs `bend src/seed.bend --verdict`, `bend tests/finite_proof.bend --verdict`, and `bend src/analytic.bend --verdict`. Each returns `ALL PROOFS CHECK`. The finite proof file contains proofs of eight closed equalities. The seed and analytic verdicts check the submitted definitions through Bend's kernel route; they do not assert that their runtime entry points return a successful certificate for all inputs.

The official Bend documentation describes a distinction between its checked semantics and its compilation backends, and identifies translation and backend limitations [4]. This report therefore treats the actual runtime, compiler, translated terms, and external mathematical reasoning as separate layers. A green kernel verdict is valuable evidence for the stated laws, but is not a substitute for specifying the desired theorem.

### 12.2 The eight closed laws

| Law | Concrete obligation |
| --- | --- |
| ratio_brackets_one_third | Directed division encloses 1/3 in the expected two adjacent fixed-point values |
| enclosure_is_strictly_apart | The selected power interval is strictly separated from the unit interval |
| sign_flip_is_not_positive | The deliberately reversed-sign example fails positivity |
| enclosing_original_is_not_separation | A box overlapping its enlarged copy is not separated |
| both_branches_checked | The two-child exclusion fixture succeeds and visits three nodes |
| overlap_of_one_branch_is_rejected | A fixture with one overlapping child fails and visits three nodes |
| bridge_first_integer_is_composite | 11 × 36067 equals 396737 |
| bridge_second_integer_is_composite | 2 × 198369 equals 396738 |

These are specific evaluated statements. They are not general division correctness, universal interval containment, a generic branch-and-bound theorem, or an encoded prime-successor theorem. Their value is to test critical failure modes and verify the narrow equalities that are actually written.

### 12.3 Evidence matrix

The following matrix distinguishes the evidence supplied at each layer from the assumptions that remain outside that evidence.

| Layer | Evidence available | Remaining trust or obligation |
| --- | --- | --- |
| Seed arithmetic | Native output and exact Python equality | U32 domain reasoning and correct encoding |
| Finite scan | Complete native scan and Python integer recomputation | Sieve/enclosure argument and compiler execution |
| Analytic inequalities | Native limb arithmetic and BigInt agreement | Shared mathematical design and arithmetic invariants |
| Closed laws | Eight accepted kernel equalities | Correctly chosen specifications and translation |
| Real reduction | Explicit derivations in this report | Human mathematical review |
| Large candidate bound | Published Dusart proposition | External theorem and its stated hypotheses |
| Direct quarter residual | No general implementation in this release | Evaluator, precision strategy, and decoder integration |

The references are independent implementations to differing degrees. The Python finite oracle uses a different integer representation and its own sieve, but follows the same mathematical construction. The analytic JavaScript reference uses BigInt rather than custom limbs, but shares the constants and interval design. Agreement strongly detects implementation mistakes; it cannot eliminate a conceptual mistake copied into both versions.

## 13. Reproduction and repository engineering

### 13.1 Minimal and full commands

From the repository root, the minimal certificate run is:

```sh
bash verify.sh
```

The full release reproduction adds the Python comparisons, JavaScript references, exact expected-statistic checks, and saved evidence:

```sh
python3 scripts/reproduce.py
```

The required computational tools are Bend 2.0.38, Node.js, Python 3, and Bash. The release was checked with installed Bend 2.0.38 and Node.js v20.20.2. The environment's Python version and actual durations are retained in `results/verification.json`. No compiler upgrade was performed. Reproduction timing is observational and must not be presented as a controlled benchmark.

### 13.2 Packaging changes

The original Bend folder referenced JavaScript files one directory above itself. The three certificate references now reside in `reference/`; the older direct-beta pilot resides in `experiments/`. This makes the research repository self-contained. The first Git commit preserves the supplied Bend sources and references. Later changes repair the runner, add this paper, and add reproduction evidence.

The original analytic wrapper launched its reference using Node's synchronous child-process API. That call returned EPERM in the execution environment, and a minimal Node child-process example reproduced the error. The mathematical computation had already run before the wrapper reached that call. The repository now launches the reference from Bash, writes its fresh output to a temporary file, and supplies that file to the Node comparison wrapper. The same comparisons remain mandatory; no expected output is substituted for evaluation.

The temporary generated module and reference output are removed on exit. No external prime data or interval endpoints are supplied to the Bend module. The wrapper's input reference is used only after both calculations, to compare reported results.

### 13.3 Saved evidence

The `results/` directory retains stdout and stderr from each command, command arrays, exit codes, durations, tool versions, exact analytic statistics, and a SHA-256 manifest of computational inputs. Logs may contain an informational notice that a newer Bend release exists; that notice does not mean the version changed.

The diagnostic `analytic-details.json` also contains all 16 class summaries and the 61 coefficient entries indexed 0 through 60. Entry zero is a reference convenience; the certificate uses entries 1 through 60. These diagnostics are exported from the JavaScript reference and are explicitly not a third independent verifier or inputs to Bend.

A clean checkout can rerun the entire suite. Git history supplies source provenance; hashes identify exact files. Neither cryptographic hashes nor Git commits establish mathematical correctness. Their purpose is to make the computation discussed in the paper unambiguous and reproducible.

## 14. Limitations and next research steps

### 14.1 Complete residual evaluation

The most direct continuation is an outward evaluator for (2) at the quarter exponent, integrated with the candidate-union decoder. It should accept a validated complete prime prefix, report the raw residual enclosure and sign resolution, quantify the selected precision, and stop only when exactly one candidate remains. Known successors may be used for independent test comparison but must not enter the decoder's decision path.

The included older pilot `direct-beta-0_258-at-400009.js` uses approximately 0.258p, with p = 400009 and s = 103203. A quarter-exponent experiment at the same p would use s = 100003. The older pilot has different constants and a different candidate-band calculation. Its mere inclusion does not establish that changing its exponent is sound. It was not executed as part of the present certificate reproduction.

### 14.2 Stronger formalization

A substantial formal extension would prove the limb operations against integer semantics; prove fixed-point outwardness and canonical representation; establish completeness of the sieve, offset enumeration, and list merge; and encode the connection from interval inequalities to the signed residual. The current eight laws are useful footholds, not a substitute for these general statements.

The externally cited prime-gap theorem can remain a clearly named imported theorem or be connected to an independently formalized library. Kernel evaluation of a small arithmetic statement and runtime evaluation of a large finite computation should remain visibly distinguished in the final theorem interface.

### 14.3 Numerical and structural improvements

Possible experimental changes include a stronger wheel, adaptive branching depth, more precise finite intervals, tighter tail cancellation, and a search over coefficients. Every such change needs rerunning the existing controls and checking that the residual interpretation remains valid. Fewer intervals or faster execution is not enough if an enclosure has become inward-rounded or an optional pattern has been omitted.

A useful stress-testing program would compare randomly generated valid-domain arithmetic operations against unbounded integers and deliberately mutate rounding directions, suffix bounds, branch aggregation, and class lookups. Such tests should be presented as testing, not as a general proof. The present release records the supplied negative controls and the completed reproduction; it does not claim that a broad fuzzing campaign has already occurred.

### 14.4 Research status

This is a technical research report accompanying a locally reproduced certificate. It has not been represented as peer reviewed, accepted by a journal, assigned a DOI, or endorsed by the cited authors or organizations. The evidence supports a concrete, inspectable computation and a stated mathematical interpretation. Independent review should examine both the reduction and the implementation trust boundary.

## 15. Authorship, acknowledgments, and contribution record

**Jared Castorena, Thinking Sand Labs** is the named author and project lead for this release. The supplied snapshot is the computational basis of the report. Its earlier file-by-file creation history was not available in the snapshot, so this release does not invent individual provenance for each preexisting implementation file.

OpenAI's ChatGPT/Codex assisted with the present code inspection, numerical reproduction, reference review, mathematical exposition, repository packaging, runner repair, and PDF preparation. AI assistance is disclosed as assistance; it does not imply independent certification, coauthorship by an institution, or endorsement by OpenAI. Specific earlier model assignments are not reconstructed without records.

Credit is due to Benoit Cloitre for the motivating work, Pierre Dusart for the explicit gap theorem, and the mathematical literature underlying Dirichlet characters and Euler products. The project title indicates intellectual context rather than authorship or endorsement of this implementation by Cloitre.

The official Bend project credits creator Victor Taelin and team members Lorenzo W Battistela, Paulo J Cavalcanti, Nico Abril, Vanessa Ostroski, Vitor Chiarelli Neves, and Alex Van de Sande, together with its wider contributors [4]. The wider software foundation includes Lean, Node.js, Python, Git, ReportLab, Poppler, and DejaVu fonts. Third-party tools retain their own licenses. The project code, documentation, and this paper are dedicated to the public domain under CC0 1.0 Universal, to the extent of rights held by Jared Castorena. Citation is appreciated but is not an additional reuse condition. Third-party material and embedded fonts retain their own licences.

## References

[1] Benoit Cloitre. *An effective analytic recurrence for prime numbers*. arXiv:2508.02690v2, revised October 12, 2025. Section 6 is the motivating signed L-function setting. https://arxiv.org/html/2508.02690v2

[2] Pierre Dusart. *Estimates of Some Functions Over Primes without R.H.* arXiv:1002.0442v1, 2010. Proposition 6.8, PDF page 8. https://arxiv.org/pdf/1002.0442v1

[3] NIST Digital Library of Mathematical Functions. §25.15, Dirichlet L-functions, especially equations 25.15.1 and 25.15.2. https://dlmf.nist.gov/25.15

[4] Victor Taelin and Bend contributors. *Bend*, official project repository; README, credits, and limitations. Documentation accessed November 28, 2026. The executed compiler version was 2.0.38. https://github.com/bendlang/bend

[5] Supplied Cloitre quarter-exponent certificate snapshot and this release's reproducibility artifacts. Baseline Git commit 8c1b437; computational identities in `results/source-manifest.json`; observed runs in `results/verification.json` and associated logs.

## Appendix A. Source-to-claim map

| Source file | Main responsibility | Claim boundary |
| --- | --- | --- |
| src/seed.bend | Three seeds, native prefix wheels, successor discovery, overlap control | Fixed small-input domain |
| reference/seed_reference.py | Exact seed oracle and output comparison | Same three seeds |
| src/finite_arith.bend | Four-limb signed directed arithmetic | Domain invariants argued in Section 6 |
| src/finite.bend | Sieve, finite sign tests, rivals, branch exclusion | 13 ≤ p < 396737 |
| reference/finite_reference.py | Independent integer finite recomputation | Same finite range and mathematical design |
| tests/finite_controls.bend | Concrete positive and negative fixtures | Not exhaustive arithmetic testing |
| tests/finite_laws.bend | Eight closed statement specifications | The statements listed in Section 12 |
| tests/finite_proof.bend | Kernel-checkable proofs of those laws | No universal successor theorem |
| src/analytic.bend | Multiword arithmetic, Taylor bounds, unions, separation | Universal numeric inequalities from stated formulas |
| scripts/analytic-run.mjs | Exact decoding and cross-reference assertions | Does not generate Bend's inputs |
| scripts/analytic_run.sh | Kernel check, JS compilation, fresh reference, execution | JS backend only |
| verify.sh | Minimal certificate orchestration | Requires installed tools |
| reference/verify-quarter-seeds.js | Historical floating seed reference | Different endpoint precision |
| reference/verify-quarter-finite.js | Guarded binary64 finite reference | Empty failure list explicitly checked |
| reference/verify-quarter-analytic.js | BigInt analytic reference | Same analytic construction |
| experiments/direct-beta-0_258-at-400009.js | Earlier direct evaluation experiment | Different exponent; not run in this release |
| scripts/reproduce.py | Full execution and evidence capture | Assertions supplement executed computations |
| scripts/analytic_details.mjs | Diagnostic export of reference internals | Not an independent verifier |
| scripts/build_paper.py | PDF generation from this editable source | Presentation only |

## Appendix B. Pseudocode of the finite certificate

```text
sieve all primes below 397137
for each prime predecessor p < 396737:
    q = next prime in sieve
    assert q <= p + tier_bound(p)
    if p < 13: continue
    s = ceil(p/4)
    assert q^2 > q + 120
    Z = actual signed head plus outward tail
    assert lower(Z) > 0
    for each j in (p, p + tier_bound(p)]:
        skip q, wrong residue, and wheel exclusions
        choose scaling with a base at most one
        if all-odd upper gate excludes j: continue
        slots = optional allowed offsets through 120
        assert every recursive branch excludes Z
report predecessors, rivals, and visited nodes
```

The recursive branch test compares the entire suffix envelope before splitting. Each split checks both absence and presence. Counts are collected during the calculation; they are not supplied as the truth of the certificate. Release-level expected counts detect accidental changes in coverage.

## Appendix C. Pseudocode of the analytic certificate

```text
check cutoff, argument-domain, prefactor, tail bounds
compute 60 directed coefficient intervals in Bend
for each invertible residue r modulo 60:
    start at the biased leading unit
    branch on permitted offsets 2 through 32
    pad permitted offsets 34 through 120 by sign
    add symmetric 10^-12 tail padding
    assert positivity, remove bias, merge intervals
assert common far-gap separation > 10^-6
for each class and same-sign gap 4 through 60:
    scale the later class with directed coefficients
    sweep sorted interval lists
    assert each visited separation > 10^-6
report exact statistics
repeat with required margin 10^-3; require rejection
```

The diagnostic supplement records all coefficient intervals and per-class extrema. It is deliberately generated from the reference only after the main calculations, so neither the stored values nor the tables in this report can become hidden inputs to the Bend certificate.

## Appendix D. Analytic class summaries

The following table is generated from the fresh JavaScript BigInt reference. Lower and upper endpoints are shown as exact integer units of 10⁻²⁰. These are extrema of a union, not a claim that every value between the extrema lies in that union. The full disjoint interval geometry is recomputed by the programs.

<!-- CLASS_TABLE -->

## Appendix E. Reproduction record

This release's full verification completed successfully with the actual tool versions and command outcomes below. Durations include compilation and host overhead where applicable and are not suitable as performance comparisons.

<!-- RUN_TABLE -->

The saved machine-readable record contains complete output and error streams. The computational SHA-256 manifest permits exact matching of source files in later reviews. This paper and its builder are versioned alongside the code; changes to mathematical claims should be reviewed together with any corresponding changes to algorithms, constants, or evidence.
