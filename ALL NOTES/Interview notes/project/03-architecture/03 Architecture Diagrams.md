---
notion_page_id: 3f5db6aa-17a8-810a-859c-c366dc5cb3b9
---
# Architecture Diagrams

## 1. Request Routing (Synchronous)

```mermaid
flowchart LR
Client --> APIGateway
APIGateway --> AuthService
APIGateway --> UserService
APIGateway --> AccountService
APIGateway --> LoanService
APIGateway --> WalletService
AccountService --> TransactionService
TransactionService --> ExternalGatewayService
```

## 2. Event-Driven Flow (Asynchronous)

```mermaid
flowchart LR
TransactionService --> Kafka[(Kafka)]
Kafka --> LedgerService
Kafka --> NotificationService
Kafka --> FraudService
FraudService --> AuditService
AccountService --> AuditService
LoanService --> AuditService
PaymentOrchestratorService --> Kafka
Kafka --> WalletService
```

## 3. Deployment View

```mermaid
flowchart TB
subgraph K8sCluster
  subgraph Platform
    APIGateway
    ConfigServer
    DiscoveryServer
  end

  subgraph BusinessServices
    AuthService
    UserService
    RolePermissionService
    AccountService
    TransactionService
    LedgerService
    NotificationService
    FraudService
    AuditService
    PaymentOrchestratorService
    WalletService
    LoanService
    ExternalGatewayService
  end

  Kafka
  Redis
  MySQL[(MySQL - schema per service)]
end

Client --> APIGateway
BusinessServices --> Kafka
BusinessServices --> Redis
BusinessServices --> MySQL
APIGateway --> BusinessServices
```

## 4. Dependency boundaries

- Gateway knows routes, not business logic.
- Each service owns its schema tables.
- Ledger service is immutable-write only.
- Audit service receives events, not direct table writes from other services.

## 5. Build sequence for code generation

1. Platform bootstrap (`config-server`, `discovery-server`, `api-gateway`).
2. Auth, User, Role-Permission services.
3. Account and Transaction services.
4. Ledger, Notification, Fraud, Audit.
5. Payment Orchestrator, Wallet, Loan, External Gateway.
