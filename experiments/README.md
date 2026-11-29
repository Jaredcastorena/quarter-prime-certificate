# Earlier direct-beta experiment

`direct-beta-0_258-at-400009.js` is the supplied historical pilot at p = 400009,
using s = 103203 (approximately 0.258p). It has different bounds and a different
decoder from the quarter-exponent certificate.

It is deliberately not invoked by `make verify` or `make reproduce`, and it was
not rerun when preparing this repository. Changing its exponent to ceil(p/4)
would require a separate analysis and verification of its numerical bounds.

To run the historical experiment explicitly from the repository root:

```sh
node experiments/direct-beta-0_258-at-400009.js
```

The supplied notes say this may take several minutes. Its timing is not a
benchmark of a general prime generator.
