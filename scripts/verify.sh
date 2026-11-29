#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
bend src/seed.bend --verdict
bend src/seed.bend
bend tests/finite_proof.bend --verdict
bend src/finite.bend
bash scripts/analytic_run.sh
