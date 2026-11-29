# Reproducing the certificate

Run these commands from the repository root with Bend 2.0.38, Node.js, Python 3.9+
and Bash installed. The optional Make targets are aliases for the scripts.

```sh
make verify
make reproduce
```

`make verify` checks the Bend definitions and finite control proofs, executes the
seed and finite scans, and compiles the analytic calculation to JavaScript. The
analytic script runs its reference separately, then compares the exact outputs.
`make reproduce` also runs the Python oracles and JavaScript references, checks
expected coverage counts, and refreshes `results/` and the source hash manifest.
Updating measured logs creates an intentional Git diff.

## Individual checks

```sh
bend src/seed.bend --verdict
bend src/seed.bend
bend tests/finite_proof.bend --verdict
bend src/finite.bend
bash scripts/analytic_run.sh
python3 reference/seed_reference.py --compare-bend
python3 reference/finite_reference.py --compare-bend
node reference/verify-quarter-seeds.js
node reference/verify-quarter-finite.js
node reference/verify-quarter-analytic.js
```

The Python comparison scripts resolve Bend source paths relative to their own
location. The shell entry points resolve the repository root themselves, so an
absolute script path also works from another working directory.

## Evidence and trust

- `results/verification.json`: actual executed commands, versions and outcomes.
- `results/source-manifest.json`: SHA-256 identities of computational inputs.
- `results/*.log`: full stdout/stderr from each command group.
- `results/analytic-details.json`: reference diagnostic class and coefficient data.

The diagnostic export is not a third independent verifier. The expected counts
are regression assertions, not replacements for running the calculations.
The direct-beta experiment is not run by either Make target.

The arithmetic-domain arguments and mathematical trust boundary are explained
in [the certificate notes](certificate.md) and [the paper](../paper/paper.md).
