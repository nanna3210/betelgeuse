---
notion_page_id: 3f5db6aa-17a8-8168-8d3a-f01223275c7a
---
```java
package com.food.ordering.system.payment.service.domain.entity;

import com.food.ordering.system.domain.entity.BaseEntity;
import com.food.ordering.system.domain.valueobject.CustomerId;
import com.food.ordering.system.domain.valueobject.Money;
import com.food.ordering.system.payment.service.domain.valueobject.CreditHistoryId;
import com.food.ordering.system.payment.service.domain.valueobject.TransactionType;

public class CreditHistory extends BaseEntity<CreditHistoryId> {

    private final CustomerId customerId;
    private final Money amount;
    private final TransactionType transactionType;

    private CreditHistory(Builder builder) {
        setId(builder.creditHistoryId);
        customerId = builder.customerId;
        amount = builder.amount;
        transactionType = builder.transactionType;
    }

    public static Builder builder() {
        return new Builder();
    }


    public CustomerId getCustomerId() {
        return customerId;
    }

    public Money getAmount() {
        return amount;
    }

    public TransactionType getTransactionType() {
        return transactionType;
    }

    public static final class Builder {
        private CreditHistoryId creditHistoryId;
        private CustomerId customerId;
        private Money amount;
        private TransactionType transactionType;

        private Builder() {
        }

        public Builder creditHistoryId(CreditHistoryId val) {
            creditHistoryId = val;
            return this;
        }

        public Builder customerId(CustomerId val) {
            customerId = val;
            return this;
        }

        public Builder amount(Money val) {
            amount = val;
            return this;
        }

        public Builder transactionType(TransactionType val) {
            transactionType = val;
            return this;
        }

        public CreditHistory build() {
            return new CreditHistory(this);
        }
    }
}
```

The `CreditHistory` class is another **Domain Entity** in your payment/credit system, but its role is different from `CreditEntry`.

## 🧩 Purpose of `CreditHistory`

- **Audit trail** It records **individual credit transactions** (like deposits, refunds, or deductions) for a customer.
    
- **Immutable record** Unlike `CreditEntry`, which holds the _current balance_, `CreditHistory` captures a _single event_ that happened — it doesn’t change after creation.
    
- **Transaction context** Stores the `TransactionType` (e.g., CREDIT or DEBIT) so you know whether the amount was added or subtracted.
    
- **Traceability** Provides a log of all credit operations, useful for reconciliation, auditing, and debugging.
    

## ⚡ Difference from `CreditEntry`

|Class|Role|Example|
|---|---|---|
|**CreditEntry**|Current balance for a customer|“Customer has ₹750 credit left”|
|**CreditHistory**|Record of one credit transaction|“On Aug 15, added ₹250 as CREDIT”|

So:

- `CreditEntry` = **stateful balance**
    
- `CreditHistory` = **stateless transaction record**
    

## 📊 Example Scenario

1. Customer deposits ₹1000 →
    
    - `CreditEntry.totalCreditAmount = 1000`
        
    - `CreditHistory` entry: `amount=1000, transactionType=CREDIT`
        
2. Customer spends ₹250 →
    
    - `CreditEntry.totalCreditAmount = 750`
        
    - `CreditHistory` entry: `amount=250, transactionType=DEBIT`
        

Over time, the **history** shows _how_ the balance evolved, while the **entry** shows the _current balance_.

## ✅ Takeaway

The `CreditHistory` class exists to **record every credit/debit transaction** for a customer. It complements `CreditEntry` by providing a **chronological log of changes**, ensuring transparency, auditability, and consistency in your domain model.

Would you like me to sketch out how `CreditEntry` and `CreditHistory` typically work together inside a **CreditAccount aggregate** (DDD style), so you see the full picture of balance + transaction history?