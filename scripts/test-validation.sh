#!/usr/bin/env bash
# Verifies starter fails and good fixture passes (run before publishing template).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "== Starter manifests (expect FAIL) =="
if "$ROOT/scripts/validate-manifests.sh"; then
  echo "ERROR: starter should fail validation"
  exit 1
fi
echo "(starter failed as expected)"
echo

echo "== Good fixture (expect PASS) =="
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/k8s"
cp "$ROOT/fixtures/good/"*.yaml "$TMP/k8s/"

DEPLOY="$TMP/k8s/checkout-web-deployment.yaml"
HPA="$TMP/k8s/checkout-web-hpa.yaml"
CPU_REQUEST=$(grep -A2 'requests:' "$DEPLOY" | grep 'cpu:' | head -1 | sed -E 's/.*"([0-9]+)m".*/\1/')
MAX_REPLICAS=$(grep 'maxReplicas:' "$HPA" | awk '{print $2}')

echo "  CPU request: ${CPU_REQUEST}m"
echo "  maxReplicas: ${MAX_REPLICAS}"

if (( CPU_REQUEST > 500 )); then
  echo "ERROR: good fixture CPU request too high"
  exit 1
fi
if (( MAX_REPLICAS < 8 )); then
  echo "ERROR: good fixture maxReplicas too low"
  exit 1
fi
echo "✅ good fixture passes scaling rules"
echo
echo "All maintainer checks OK"
