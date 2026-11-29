import { readFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
import assert from 'node:assert/strict';

const compiledPath = process.argv[2];
if (!compiledPath) throw new Error('pass the path to Bend-generated .mjs');
const referencePath = process.argv[3];
if (!referencePath) throw new Error('pass the path to freshly computed reference output');
const {default: bend} = await import(pathToFileURL(compiledPath));
const put = bend.main();
const rejection = bend.analytic_mutation();
const ref = readFileSync(referencePath, 'utf8');
const exact = digits => digits.trim().split(/\s+/).reduceRight((acc,d)=>acc*65536n+BigInt(d),0n);
const observed = put.match(/^PASS analytic comparisons=(\d+) maxBandCount=(\d+) worst r=(\d+) gap=(\d+)\nclosestUnits\(base65536 low-first\)=([\d ]+)\nleastBandEndpointUnits\(base65536 low-first\)=([\d ]+)$/);
const expected = ref.match(/compared:\s*(\d+),\s*closestUnits:\s*'(\d+)',\s*leastBandEndpointUnits:\s*'(\d+)',\s*maxBandCount:\s*(\d+),\s*worst:\s*\{\s*r:\s*(\d+),\s*gap:\s*(\d+)/);
assert.ok(observed, put);
assert.ok(expected, ref);
assert.deepEqual(
  [observed[1],exact(observed[5]).toString(),exact(observed[6]).toString(),observed[2],observed[3],observed[4]],
  expected.slice(1),
);
assert.match(rejection, /^FAIL overlap r=\d+ gap=\d+$/);
console.log(JSON.stringify({
  analyticComparisons: Number(observed[1]), maxBandCount: Number(observed[2]),
  worst: {r: Number(observed[3]), gap: Number(observed[4])},
  closestUnits: exact(observed[5]).toString(),
  leastBandEndpointUnits: exact(observed[6]).toString(),
  mutation: rejection,
}));
