---
notion_page_id: 3f5db6aa-17a8-81ed-bf49-c97fd8cb77dd
---
Perfect 👌 Let’s ground the **Decorator Pattern** in a **banking domain** example.

---

## 🔹 The Problem (if we only use inheritance)

Suppose you’re building a **Bank Account system**.

- You start with a simple class:
    
    ```java
    class BankAccount {
        public void openAccount() {
            System.out.println("Open a basic bank account");
        }
    }
    ```
    

Now the bank wants to add **new responsibilities**:

- Secure account with **SMS alert**
    
- Add **Insurance protection**
    
- Add **Overdraft facility**
    

If you use **inheritance**, you’d end up with:

- `BankAccountWithSMS`
    
- `BankAccountWithInsurance`
    
- `BankAccountWithOverdraft`
    
- `BankAccountWithSMSAndInsurance`
    
- `BankAccountWithInsuranceAndOverdraft`
    
- … (class explosion 🚨)
    

👉 The problem: **every new feature requires multiple subclasses** for each combination. Maintenance nightmare.

---

## 🔹 The Solution: Decorator Pattern

Instead of inheritance, we use **composition**: wrap a base account and add new responsibilities dynamically.

---

### 1. Component Interface

```java
interface Account {
    void openAccount();
}
```

### 2. Concrete Component

```java
class SavingAccount implements Account {
    public void openAccount() {
        System.out.println("Opened a Saving Account");
    }
}
```

### 3. Base Decorator

```java
abstract class AccountDecorator implements Account {
    protected Account decoratedAccount;

    public AccountDecorator(Account account) {
        this.decoratedAccount = account;
    }

    public void openAccount() {
        decoratedAccount.openAccount(); // delegate
    }
}
```

### 4. Concrete Decorators

```java
class SMSNotifier extends AccountDecorator {
    public SMSNotifier(Account account) {
        super(account);
    }

    public void openAccount() {
        super.openAccount();
        System.out.println(" -> Added SMS Notification Service");
    }
}

class Insurance extends AccountDecorator {
    public Insurance(Account account) {
        super(account);
    }

    public void openAccount() {
        super.openAccount();
        System.out.println(" -> Added Insurance Protection");
    }
}
```

### 5. Client

```java
public class Main {
    public static void main(String[] args) {
        Account basic = new SavingAccount();

        // Add SMS notifications
        Account smsAccount = new SMSNotifier(basic);

        // Add Insurance on top of SMS
        Account insuredSmsAccount = new Insurance(smsAccount);

        System.out.println("Customer opens account:");
        insuredSmsAccount.openAccount();
    }
}
```

---

## 🔵 Output

```
Customer opens account:
Opened a Saving Account
 -> Added SMS Notification Service
 -> Added Insurance Protection
```

---

## ✅ Banking Domain Problem Recap

- Without decorators → explosion of subclasses (`AccountWithXAndYAndZ`).
    
- With decorators → just **wrap** the account with whatever features you need, at runtime.
    

👉 **Decorator Pattern = flexible way to add new banking services on top of existing accounts without modifying the core class or creating endless subclasses.**

---

Would you like me to also make a **diagram showing how the decorators wrap around the account** (like layers of services)? That makes the “wrapping” concept crystal clear.
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

