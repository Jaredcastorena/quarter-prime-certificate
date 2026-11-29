#!/usr/bin/env bash
# Stable entry point; the implementation lives with the other runner scripts.
set -euo pipefail
exec bash "$(dirname -- "$0")/scripts/verify.sh" "$@"
