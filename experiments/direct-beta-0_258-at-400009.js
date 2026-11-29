console.log((function (report) {
function boundedPower(n, exponent, cap) {
  const originalExponent = exponent;
  let didTruncate = false;
  function mul([a, shiftA], [b, shiftB]) {
    let mantissa = a * b, shift = shiftA + shiftB;
    const cut = mantissa.toString(2).length - cap;
    if (cut > 0) {
      mantissa >>= BigInt(cut);
      shift += cut;
      didTruncate = true;
    }
    return [mantissa, shift];
  }
  let x = [BigInt(n), 0], y = [1n, 0];
  while (exponent) {
    if (exponent & 1n) y = mul(y, x);
    exponent >>= 1n;
    if (exponent) x = mul(x, x);
  }
  const [mantissa, shift] = y;
  if (!didTruncate) return [mantissa, mantissa, shift];
  if (originalExponent >= (1n << BigInt(cap - 2))) throw Error("Power bound guard");
  return [mantissa, mantissa + 4n * (originalExponent - 1n), shift];
}
const wheelModulus = 15015;
const wheelPeriod = 4 * wheelModulus;
function gcd(a,b){return b?gcd(b,a%b):a;}
const wheelAllowed = Uint8Array.from({length:wheelModulus},(_,n)=>gcd(n,wheelModulus)===1);
let partial=0, minimum=0, maximum=0;
for (let n=1;n<=wheelPeriod;n+=2) {
  if (wheelAllowed[n%wheelModulus]) partial += n%4===1?1:-1;
  minimum=Math.min(minimum,partial);
  maximum=Math.max(maximum,partial);
}
if (partial!==0) throw Error("Incomplete wheel cancellation");
const tailRange = maximum-minimum;
function successor(prefix, mode, report) {
  const p = prefix.at(-1);
  if (p < 400000) throw Error("This fixture uses the analytic candidate bounds");
  const s = BigInt(Math.floor((129 * p + 499) / 500));
  const B = Math.floor(4097 * p / 4096 + 2);
  const Bpower = BigInt(B) ** s;
  const bits = Bpower.toString(2).length + 48;
  const scale = 1n << BigInt(bits);
  const power = n => BigInt(n) ** s;
  const upDiv = (n, d) => (n + d - 1n) / d;
  const inverse = n => { const den = power(n); return [scale / den, upDiv(scale, den)]; };
  const sign = n => n % 4 === 1 ? 1 : -1;
  const betaStart = Date.now();
  const useWheel = p >= 13;
  let cutoff = Math.min(p, Math.max(useWheel ? 13 : 2, Math.ceil(Math.sqrt(B + 64))));
  const tailDen = y => (s - 1n) * BigInt(y * y) ** (s - 1n);
  while (cutoff < p && tailDen(cutoff) < (Bpower << 18n)) cutoff++;
  const cancelEarly = mode === "cancel" && s >= 19n && useWheel;
  let correctionCut = p;
  const correctedTailDen = h => power(17) * (s - 1n) * (BigInt(h) ** (s - 1n));
  if (cancelEarly) {
    correctionCut = Math.max(cutoff, Math.min(p, Math.ceil((B + 64) / 17)));
    while (correctionCut < p && correctedTailDen(correctionCut) < (Bpower << 22n)) correctionCut++;
  }
  let skipped = 0;
  const known = new Set(prefix.filter(k => k > cutoff));
  let sumLo = 0n, sumHi = 0n, lo = scale, hi = scale, omitted = 3, betaTerms = 1;
  const budget = (Bpower << 18n) * BigInt(useWheel ? tailRange : 1);
  let boundary = Math.max(3, Math.round(B * Math.exp(Math.log(2 ** 18 * (useWheel ? tailRange : 1)) / Number(s))));
  while (power(boundary) < budget) boundary++;
  while (boundary > 3 && power(boundary - 1) >= budget) boundary--;
  let fallbacks = 0;
  while (true) {
    if (useWheel && !wheelAllowed[omitted % wheelModulus]) { omitted += 2; continue; }
    if (omitted >= boundary) break;
    const primeTerm = known.has(omitted);
    if (cancelEarly && primeTerm && omitted > correctionCut) { skipped++; omitted += 2; continue; }
    betaTerms++;
    if (betaTerms % 5000 === 0) report({terms:betaTerms, index:omitted, elapsedMs:Date.now()-betaStart});
    let a, b;
    if (mode !== 'exact') {
      const cap = Math.max(64, Math.ceil(bits - Number(s) * Math.log2(omitted) + 2 * Math.log2(Number(s)) + 12));
      const [lower, upper, shift] = boundedPower(omitted,s,cap);
      if (shift <= bits) {
        const numerator = 1n << BigInt(bits-shift);
        a = numerator / upper;
        b = upDiv(numerator, lower);
      } else {
        a = 0n;
        b = 1n;
      }
      if (b - a > 3n) { a=undefined; fallbacks++; }
    }
    if (a === undefined) { a = scale / power(omitted); b = a + 1n; }
    if (known.has(omitted)) {
      if (sign(omitted) === 1) { sumLo += a; sumHi += b; } else { sumLo -= b; sumHi -= a; }
    }
    if (!(cancelEarly && primeTerm)) {
      if (sign(omitted) === 1) { lo += a; hi += b; } else { lo -= b; hi -= a; }
    }
    omitted += 2;
  }
  if (useWheel) {
    const tail = upDiv(scale * BigInt(tailRange), power(omitted));
    lo -= tail;
    hi += tail;
  } else {
    const tail = inverse(omitted)[1];
    if (sign(omitted) === 1) hi += tail; else lo -= tail;
  }

  const betaMs = Date.now() - betaStart, productStart = Date.now();
  if (!cancelEarly) {
    for (const k of prefix) {
      if (k === 2 || (useWheel && wheelModulus % k === 0)) continue;
      if (k > cutoff) break;
      const den = power(k);
      if (sign(k) === 1) {
        lo -= upDiv(lo, den);
        hi -= hi / den;
      } else {
        lo += lo / den;
        hi += upDiv(hi, den);
      }
    }
    if (cutoff < p) {
      if (omitted <= p) throw Error('Prefix term omitted');
      const tail = upDiv(scale, tailDen(cutoff));
      lo -= sumHi + tail;
      hi -= sumLo - tail;
    }
  } else {
    let pl = scale, pu = scale;
    for (const k of prefix) {
      if (k === 2 || wheelModulus % k === 0) continue;
      if (k > cutoff) break;
      const den = power(k);
      if (sign(k) === 1) {
        pl -= upDiv(pl, den);
        pu -= pu / den;
      } else {
        pl += pl / den;
        pu += upDiv(pu, den);
      }
    }
    const floorScale = n => n >> BigInt(bits);
    const ceilScale = n => -floorScale(-n);
    function multiplySigned(a, b, c, d) {
      const products = [a*c, a*d, b*c, b*d];
      const min = products.reduce((x,y)=>x<y?x:y);
      const max = products.reduce((x,y)=>x>y?x:y);
      return [floorScale(min), ceilScale(max)];
    }
    const [totalLo, totalHi] = multiplySigned(lo, hi, pl, pu);
    const [correctionLo, correctionHi] = multiplySigned(sumLo, sumHi, pl - scale, pu - scale);
    const tail = cutoff < p ? upDiv(scale, tailDen(cutoff)) : 0n;
    const correctionTail = correctionCut < p ? upDiv(4n * scale, correctedTailDen(correctionCut)) : 0n;
    lo = totalLo + correctionLo - tail - correctionTail;
    hi = totalHi + correctionHi + tail + correctionTail;
  }
  const productMs = Date.now() - productStart;
  const decodeStart = Date.now();
  lo -= scale;
  hi -= scale;
  if (lo <= 0n && hi >= 0n) throw Error("Sign unresolved at " + p);
  const side = lo > 0n ? 1 : -1;
  if (side < 0) [lo, hi] = [-hi, -lo];
  if ((hi - lo) * 32768n * Bpower >= scale) throw Error("Residual enclosure too wide at " + p);
  const N = 5971n, D = 10000n, E = 10n ** 12n;
  const T = D ** 30n - N ** 30n;
  const weights = Array.from({length:31},(_,i)=>N**BigInt(i)*D**BigInt(30-i));
  const possible = [];
  let candidates = 0;
  for (let j = p + 1; j <= B; j++) {
    if (sign(j) !== side || gcd(j, 60) !== 1) continue;
    candidates++;
    let opposite = 0n, same = 0n;
    for (let i = 1; i <= 30; i++) {
      if (gcd(j+2*i,60)!==1) continue;
      if (i % 2) opposite += weights[i];
      else same += weights[i];
    }
    const lower = E * (T - opposite) - T;
    const upper = E * (T + same) + T;
    if (lower <= 0n) throw Error("Nonpositive band");
    const den = E * T * power(j);
    if (scale * lower / den <= hi && upDiv(scale * upper, den) >= lo) possible.push(j);
  }
  if (possible.length !== 1) throw Error("Ambiguity at " + p + ": " + possible);
  const q = possible[0], qp = power(q), decimalScale = 10n**12n;
  return {p,q,B,s:Number(s),bits,betaTerms,skipped,candidates,correctionCut,fallbacks,betaMs,productMs,decodeMs:Date.now()-decodeStart,
    normalizedResidualTimes1e12:[String(lo*qp*decimalScale/scale),String(upDiv(hi*qp*decimalScale,scale))]};
}
const p=400009;
const sieve=new Uint8Array(400300).fill(1,2);
for(let k=2;k*k<sieve.length;k++)if(sieve[k])for(let n=k*k;n<sieve.length;n+=k)sieve[n]=0;
const prefix=Array.from(sieve.keys()).filter(n=>n<=p&&sieve[n]);
const r=successor(prefix,"cancel",report);
if (r.q!==sieve.findIndex((v,n)=>n>p&&v)) throw Error("Fixture did not match verifier");
return r;

})(console.error));
