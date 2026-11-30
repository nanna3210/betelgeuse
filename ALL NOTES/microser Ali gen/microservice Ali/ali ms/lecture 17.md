---
notion_page_id: 3f5db6aa-17a8-81d5-8093-d6d6e62c0167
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
The `CreditEntry` class is a **Domain Entity** in a DDD (Domain‑Driven Design) style payment/credit system. Its purpose is to represent the **credit balance of a customer** and provide domain logic for adjusting that balance. Let’s break it down:

## 🧩 Key Responsibilities

- **Identity** Extends `BaseEntity<CreditEntryId>`, meaning it has a unique identifier (`CreditEntryId`) that distinguishes one credit entry from another.
    
- **Customer association** Holds a `CustomerId` → ties this credit entry to a specific customer.
    
- **Credit amount** Maintains the customer’s total credit balance (`Money totalCreditAmount`).
    
- **Domain logic**
    
    - `addCreditAmount(Money amount)` → increases the balance.
        
    - `subtractCreditAmount(Money amount)` → decreases the balance. These methods encapsulate business rules instead of letting external code manipulate the balance directly.
        

## ⚡ Why This Class Exists

- **Represents a ledger entry**: Tracks how much credit a customer has available.
    
- **Encapsulates invariants**: Ensures balance changes happen through controlled methods (`add`, `subtract`).
    
- **Supports business processes**: Used when validating payments, refunds, or credit limits.
    
- **DDD principle**: Keeps the domain model expressive and self‑contained, rather than scattering credit logic across services.
    

## 📊 Example Scenario

Imagine a food ordering system:

1. Customer deposits ₹1000 → `addCreditAmount(new Money(1000))`.
    
2. Customer places an order worth ₹250 → `subtractCreditAmount(new Money(250))`.
    
3. The `CreditEntry` now reflects a balance of ₹750.
    

This entity acts like the **customer’s credit account record** in the domain.

## ✅ Takeaway

The `CreditEntry` class is the **domain representation of a customer’s credit balance**. It ensures that credit adjustments are made consistently and safely through domain methods, supporting the larger payment/ordering workflow.

Would you like me to also show you how this `CreditEntry` typically interacts with a `DebitEntry` or `CreditHistory` **aggregate** in a payment domain, so you see the full accounting picture?