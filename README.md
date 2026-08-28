# Launch Day Surge — Kubernetes scaling fix

## Scenario
Product launch drove **8× traffic** on `checkout-web`. The HPA hit **maxReplicas (4/4)** and new pods are **Pending** with `FailedScheduling: Insufficient cpu` because CPU **requests are oversized**.

Your job: right-size the deployment and raise HPA headroom so checkout can scale during the next surge.

## What's wrong (starter state)
- `k8s/checkout-web-deployment.yaml` — CPU request **1000m** (too high for the node pool)
- `k8s/checkout-web-hpa.yaml` — **maxReplicas: 4** (too low for launch traffic)

## Your fix
1. Lower CPU **requests** to a realistic value (≤ **500m** recommended)
2. Raise **maxReplicas** to at least **8** (10+ is better headroom)
3. Keep target CPU around **70%**

## Local validation
```bash
chmod +x scripts/validate-manifests.sh
./scripts/validate-manifests.sh
```

Starter manifests **fail** validation on purpose. After your fix, validation should pass.

## CI
- **Pull requests** — full scaling validation (must pass to merge)
- **Main branch** — YAML syntax check only (starter state is intentionally broken)

## Maintainer checks (optional)
```bash
chmod +x scripts/test-validation.sh
./scripts/test-validation.sh
```
Verifies starter fails and the `fixtures/good/` manifests pass the same rules.
