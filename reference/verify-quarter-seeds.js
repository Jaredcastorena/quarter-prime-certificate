console.log((function verifyFiniteCloitreBridge() {
const extent = 401000;
const cutoff = 400000;
const limits = [100, 1000, 10000, 100000, cutoff];
const sieve = new Uint8Array(extent).fill(1, 2);
for (let trial = 2; trial * trial < extent; trial++) {
  if (!sieve[trial]) continue;
  for (let multiple = trial * trial; multiple < extent; multiple += trial) sieve[multiple] = 0;
}
const primes = [];
for (let n = 2; n < extent; n++) if (sieve[n]) primes.push(n);
const gaps = limits.map(limit => {
  let maximum = 0;
  for (let k = 0; primes[k] < limit; k++) maximum = Math.max(maximum, primes[k + 1] - primes[k]);
  return maximum;
});
if (gaps.join() !== "8,20,36,72,112") throw Error("Unexpected gap bounds");
const gcd = (a, b) => b ? gcd(b, a % b) : a;
const wheel = 420;
const allowed = Array.from({length: wheel}, (_, r) => gcd(r, wheel) === 1);
const offsets = allowed.map((permit, r) => {
  const even = [], odd = [];
  if (permit) for (let d = 2; d <= 120; d += 2) {
    if (allowed[(r + d) % wheel]) (d % 4 ? odd : even).push(d);
  }
  return {even, odd};
});
const bits = new DataView(new ArrayBuffer(8));
function adjacent(x, upward) {
  if (x === 0) return upward ? Number.MIN_VALUE : -Number.MIN_VALUE;
  bits.setFloat64(0, x);
  let hi = bits.getUint32(0), lo = bits.getUint32(4);
  if ((x > 0) === upward) {
    if (lo === 0xffffffff) { hi++; lo = 0; } else lo++;
  } else {
    if (lo === 0) { hi--; lo = 0xffffffff; } else lo--;
  }
  bits.setUint32(0, hi);
  bits.setUint32(4, lo);
  return bits.getFloat64(0);
}
const up = x => adjacent(x, true);
const down = x => adjacent(x, false);
// The rounding tree has at most 2*e-1 factors in [1-2^-53, 1+2^-53].
// For e <= 103200 the inverse factors are enclosed by 1 ± 2^-33.
const guard = 2 ** -33;
function power(a, b, e) {
  let x = a / b, y = 1;
  while (e) {
    if (e & 1) y *= x;
    e >>= 1;
    if (e) x *= x;
  }
  return y;
}
const lowerPower = x => down(x * (1 - guard));
const upperPower = x => up(x * (1 + guard));
function upperTail(j, exponent) {
  const prefactor = up(j / (2 * (exponent - 1)));
  return up(prefactor * upperPower(power(j, j + 121, exponent - 1)));
}
let minMargin = Infinity, closest = null, checked = 0, comparisons = 0;
for (let k = 0; k < 0; k++) {
  const p = primes[k], q = primes[k + 1];
  if (p < 13) continue;
  const exponent = Math.ceil(p / 4);
  const tail = upperTail(q, exponent);
  let low = down(1 - tail), high = up(1 + tail);
  if (q * q <= q + 120 || !allowed[q % wheel]) throw Error("Invalid head at " + p);
  for (let i = k + 2; primes[i] <= q + 120; i++) {
    const term = power(q, primes[i], exponent);
    if ((primes[i] - q) % 4) {
      low = down(low - upperPower(term));
      high = up(high - lowerPower(term));
    } else {
      low = down(low + lowerPower(term));
      high = up(high + upperPower(term));
    }
  }
  if (low <= 0.001) throw Error("Sign uncertified at " + p);
  let margin = low, neighbor = null;
  const bound = p + gaps[limits.findIndex(limit => p < limit)];
  for (let j = p + 1; j <= bound; j++) {
    if (j === q || j % 4 !== q % 4 || !allowed[j % wheel]) continue;
    comparisons++;
    const scale = power(q, j, exponent);
    const tail = upperTail(j, exponent);
    const {even, odd} = offsets[j % wheel];
    let candidateLow = down(1 - tail), candidateHigh = up(1 + tail);
    for (const d of odd) candidateLow = down(candidateLow - upperPower(power(j, j + d, exponent)));
    for (const d of even) candidateHigh = up(candidateHigh + upperPower(power(j, j + d, exponent)));
    const a = down(candidateLow * (candidateLow >= 0 ? lowerPower(scale) : upperPower(scale)));
    const b = up(candidateHigh * upperPower(scale));
    const separation = Math.max(down(a - high), down(low - b));
    if (separation < margin) { margin = separation; neighbor = j; }
  }
  if (!(margin > 0.001)) throw Error("Residual unseparated at " + p + ": " + margin);
  if (margin < minMargin) { minMargin = margin; closest = {p, q, neighbor, low, high}; }
  checked++;
}
const smallResults = [];
for (const [p, q, smallWheel] of [[5, 7, 60], [7, 11, 420], [11, 13, 4620]]) {
  const exponent = Math.floor((129 * p + 499) / 500);
  const head = 10000;
  const tailBound = j => up(up(j / (2 * (exponent - 1))) *
    upperPower(power(j, j + head + 1, exponent - 1)));
  const tail = tailBound(q);
  let low = down(1 - tail), high = up(1 + tail);
  for (let d = 2; d <= head; d += 2) {
    if (gcd(q + d, smallWheel) !== 1) continue;
    const term = power(q, q + d, exponent);
    if (d % 4) {
      low = down(low - upperPower(term));
      high = up(high - lowerPower(term));
    } else {
      low = down(low + lowerPower(term));
      high = up(high + upperPower(term));
    }
  }
  let margin = low;
  for (let j = p + 1; j <= p + gaps[0]; j++) {
    if (j === q || j % 4 !== q % 4 || gcd(j, smallWheel) !== 1) continue;
    const scale = power(q, j, exponent);
    const tail = tailBound(j);
    let candidateLow = down(1 - tail), candidateHigh = up(1 + tail);
    for (let d = 2; d <= head; d += 2) {
      if (gcd(j + d, smallWheel) !== 1) continue;
      if (d % 4) candidateLow = down(candidateLow - upperPower(power(j, j + d, exponent)));
      else candidateHigh = up(candidateHigh + upperPower(power(j, j + d, exponent)));
    }
    const a = down(candidateLow * (candidateLow >= 0 ? lowerPower(scale) : upperPower(scale)));
    const b = up(candidateHigh * upperPower(scale));
    margin = Math.min(margin, Math.max(down(a - high), down(low - b)));
  }
  if (!(margin > 0.001)) throw Error("Small residual unseparated at " + p);
  smallResults.push({p, q, low, high, margin});
}
return {smallResults};
})());
