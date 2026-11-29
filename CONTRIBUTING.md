# Contributing

Read the [paper](paper/paper.md) and [reproduction guide](docs/REPRODUCING.md)
before changing a mathematical bound or acceptance predicate.

## Verification

Use Bend 2.0.38 for comparable results. If editing Bend, read `bend guide`.
Run `make reproduce` after code, import, arithmetic, or runner changes. If a
mathematical constant or coverage range changes, update both the explanation
and relevant independent reference, and explain why the enclosure remains valid.
Expected counts must not be updated merely to make a failing check pass.

## Important invariants

- Every interval operation rounds outward, including signed products.
- Touching closed intervals are not strictly separated.
- Both children of a branch must be excluded.
- The finite sieve and loop bounds cover the entire stated predecessor range.
- Large-prime cutoff conditions match the external theorem's strict inequality.
- Negative controls must reject for the intended reason.
- Kernel-proved laws, runtime computations, and analytic assumptions remain
  separately described.

Keep historical experiments in `experiments/`. Do not use their results to claim
quarter-exponent direct evaluation. Preserve attribution in AUTHORS.md and
REFERENCES.md. Avoid claiming optimality, a benchmark advantage, or a universal
formal theorem without supporting work.

For documentation-only changes, check links and rebuild/inspect the PDF if the
manuscript changed. PDF builds require ReportLab and DejaVu fonts; see paper/BUILD.md.
