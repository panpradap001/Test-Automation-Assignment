#!/usr/bin/env bash
# Run the Robot tests with the same Docker build Jenkins uses (no Jenkins needed).
# Usage: ./run-local.sh [tag]   e.g. ./run-local.sh q2
set -euo pipefail
cd "$(dirname "$0")"
rm -rf results
docker build --target robot_report --output type=local,dest=results \
  --build-arg CACHE_BUST="$(date +%s)" --build-arg INCLUDE_TAG="${1:-}" .
echo "failed tests: $(cat results/robot_rc.txt)  ->  open results/report.html"
