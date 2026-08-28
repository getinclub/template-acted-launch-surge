#!/usr/bin/env bash
# Validates checkout-web scaling manifests for Launch Day Surge.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEPLOY="$ROOT/k8s/checkout-web-deployment.yaml"
HPA="$ROOT/k8s/checkout-web-hpa.yaml"

fail() {
  echo "❌ $1"
  echo "   Hint: lower CPU requests (≤500m) and raise maxReplicas (≥8) for launch headroom."
  exit 1
}

pass() {
  echo "✅ $1"
}

[[ -f "$DEPLOY" ]] || fail "Missing $DEPLOY"
[[ -f "$HPA" ]] || fail "Missing $HPA"

# Extract CPU request (millicores)
CPU_REQUEST=$(grep -A2 'requests:' "$DEPLOY" | grep 'cpu:' | head -1 | sed -E 's/.*"([0-9]+)m".*/\1/')
MAX_REPLICAS=$(grep 'maxReplicas:' "$HPA" | awk '{print $2}')

if [[ -z "${CPU_REQUEST:-}" ]]; then
  fail "Could not parse CPU request from deployment manifest"
fi

if [[ -z "${MAX_REPLICAS:-}" ]]; then
  fail "Could not parse maxReplicas from HPA manifest"
fi

echo "── Manifest check ─────────────────────────"
echo "  CPU request: ${CPU_REQUEST}m"
echo "  maxReplicas: ${MAX_REPLICAS}"

if (( CPU_REQUEST > 500 )); then
  fail "CPU request ${CPU_REQUEST}m is too high — pods cannot schedule under launch load (target ≤500m)"
fi

if (( MAX_REPLICAS < 8 )); then
  fail "maxReplicas ${MAX_REPLICAS} is too low for launch traffic (target ≥8)"
fi

pass "CPU requests and maxReplicas look healthy for launch day"
