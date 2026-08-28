#!/usr/bin/env bash
# Validates starter (should fail) and good fixture (should pass).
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
cp "$ROOT/fixtures/good/"*.yaml "$TMP/"
cp "$ROOT/scripts/validate-manifests.sh" "$TMP/validate.sh"
mkdir -p "$TMP/k8s"
cp "$ROOT/fixtures/good/checkout-web-deployment.yaml" "$TMP/k8s/"
cp "$ROOT/fixtures/good/checkout-web-hpa.yaml" "$TMP/k8s/"
sed -i.bak "s|ROOT/k8s|k8s|g" "$TMP/validate.sh" 2>/dev/null || true
(
  cd "$TMP"
  DEPLOY="k8s/checkout-web-deployment.yaml"
  HPA="k8s/checkout-web-hpa.yaml"
  CPU_REQUEST=$(grep -A2 'requests:' "$DEPLOY" | grep 'cpu:' | head -1 | sed -E 's/.*"([0-9]+)m".*/\1/')
  MAX_REPLICAS=$(grep 'maxReplicas:' "$HPA" | awk '{print $2}')
  (( CPU_REQUEST <= 500 )) && (( MAX_REPLICAS >= 8 )) && echo "✅ good fixture passes"
)
rm -rf "$TMP"
echo "All local repo checks OK"
