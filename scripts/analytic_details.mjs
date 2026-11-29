// Diagnostic export from the supplied BigInt reference. This is not a new
// independent implementation and is not used as input to the Bend verifier.
import { readFileSync, writeFileSync } from 'node:fs';
import { runInNewContext } from 'node:vm';
const source = readFileSync(new URL('../reference/verify-quarter-analytic.js', import.meta.url), 'utf8');
const marker = 'return {compared:comparisons,';
if (source.split(marker).length !== 2) throw Error('Reference return structure changed; review exporter');
const expanded = source.replace(marker, `return {
  classes: classes.map(r => ({r, count: bands.get(r).length,
    lower: String(bands.get(r)[0][0]), upper: String(bands.get(r).at(-1)[1])})),
  terms: lower.map((x,k) => ({k, lower:String(x), upper:String(upper[k])})),
  globalHigh: String(globalHigh),
  farSeparationUnits: String(globalLow-ceil(globalHigh*upper[30],Q)),
  compared:comparisons,`);
const result = runInNewContext(expanded, { console: { log: value => value } }, {timeout:30000});
writeFileSync(new URL('../results/analytic-details.json', import.meta.url), JSON.stringify(result,null,2)+'\n');
console.log(JSON.stringify(result));
