---
notion_page_id: 3f5db6aa-17a8-81c6-8606-c349d3ddac93
---
# Monorepo Folder Architecture (Enterprise Baseline)

This is the recommended structure for the `sri bank` code workspace.

## Root layout

```text
sri bank/
  README.md
  .gitignore
  Makefile
  docs/
    architecture/
    runbooks/
    adr/
  infra/
    docker/
      docker-compose.local.yml
    k8s/
      base/
      overlays/
        dev/
        qa/
        prod/
    terraform/
      envs/
        dev/
        qa/
        prod/
  scripts/
    setup/
    db/
    test/
  contracts/
    openapi/
    events/
  shared/
    libs/
      common-exception/
      common-security/
      common-observability/
      common-test/
  platform/
    api-gateway/
    config-server/
    discovery-server/
  services/
    auth-service/
    user-service/
    role-permission-service/
    account-service/
    transaction-service/
    ledger-service/
    notification-service/
    fraud-service/
    audit-service/
    payment-orchestrator-service/
    wallet-service/
    loan-service/
    external-gateway-service/
  test-suites/
    integration/
    contract/
    performance/
    chaos/
```

## Why this structure

- `services/` isolates domain microservices.
- `platform/` separates gateway/config/discovery from business services.
- `shared/libs/` keeps reusable code explicit and minimal.
- `contracts/` centralizes API and event schema ownership.
- `infra/` cleanly separates local, Kubernetes, and IaC concerns.
- `test-suites/` supports system-level tests independent of service repos.

## Rules

- No business logic in `shared/libs`.
- No direct DB access across services.
- Cross-service integration only by API or Kafka events.
- Every service must publish OpenAPI and event contracts.
