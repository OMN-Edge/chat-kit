#!/usr/bin/env bash
# Every check, the same on a laptop and in CI: types, tests, the build, and what the package would ship.
set -euo pipefail
cd "$(dirname "$0")/.."
npm run typecheck
npm test
npm run build
npm pack --dry-run
