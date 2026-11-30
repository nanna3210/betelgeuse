---
notion_page_id: 3f5db6aa-17a8-8124-9fb8-d24e85fb7774
---
Nice one Nanna 👌  
An **ATM Machine** is actually one of the **best candidates** to combine **State Pattern** and **Chain of Responsibility Pattern**. Let’s do an LLD breakdown.

---

# 🏦 ATM LLD with **State Pattern + Chain of Responsibility**

---

## 🎯 Why State Pattern?

The ATM behaves differently depending on its state:

- **NoCard** → only accept card.
    
- **HasCard** → expect PIN entry.
    
- **Authenticated** → allow transactions (withdraw, deposit, check balance).
    
- **OutOfMoney** → reject withdrawals.
    

👉 This avoids a big `if-else` mess.

---

## 🎯 Why Chain of Responsibility?

When withdrawing cash, ATM must **dispense different denominations**.  
Example: ₹3800 →

- 3 × 1000 notes
    
- 1 × 500 note
    
- 3 × 100 notes
    

Instead of one huge function → we build a chain:  
`2000Handler → 500Handler → 200Handler → 100Handler`.

---

## 🏗️ LLD Design

### 1. State Pattern

#### `ATMState` interface

```java
public interface ATMState {
    void insertCard(ATMContext context);
    void enterPin(ATMContext context, int pin);
    void withdraw(ATMContext context, int amount);
}
```

#### Context (ATM machine)

```java
public class ATMContext {
    private ATMState currentState;
    private int atmBalance;

    public ATMContext(int atmBalance) {
        this.atmBalance = atmBalance;
        this.currentState = new NoCardState(); // initial state
    }

    public void setState(ATMState state) {
        this.currentState = state;
    }

    public int getAtmBalance() {
        return atmBalance;
    }

    public void deductBalance(int amount) {
        atmBalance -= amount;
    }

    // Delegate calls
    public void insertCard() {
        currentState.insertCard(this);
    }

    public void enterPin(int pin) {
        currentState.enterPin(this, pin);
    }

    public void withdraw(int amount) {
        currentState.withdraw(this, amount);
    }
}
```

#### `NoCardState`

```java
public class NoCardState implements ATMState {
    @Override
    public void insertCard(ATMContext context) {
        System.out.println("Card inserted.");
        context.setState(new HasCardState());
    }

    @Override
    public void enterPin(ATMContext context, int pin) {
        System.out.println("Insert card first.");
    }

    @Override
    public void withdraw(ATMContext context, int amount) {
        System.out.println("Insert card first.");
    }
}
```

#### `HasCardState`

```java
public class HasCardState implements ATMState {
    @Override
    public void insertCard(ATMContext context) {
        System.out.println("Card already inserted.");
    }

    @Override
    public void enterPin(ATMContext context, int pin) {
        if (pin == 1234) {
            System.out.println("PIN accepted.");
            context.setState(new AuthenticatedState());
        } else {
            System.out.println("Wrong PIN. Card ejected.");
            context.setState(new NoCardState());
        }
    }

    @Override
    public void withdraw(ATMContext context, int amount) {
        System.out.println("Enter PIN first.");
    }
}
```

#### `AuthenticatedState` (with Chain of Responsibility inside withdraw)

```java
public class AuthenticatedState implements ATMState {
    @Override
    public void insertCard(ATMContext context) {
        System.out.println("Card already inserted.");
    }

    @Override
    public void enterPin(ATMContext context, int pin) {
        System.out.println("PIN already entered.");
    }

    @Override
    public void withdraw(ATMContext context, int amount) {
        if (context.getAtmBalance() < amount) {
            System.out.println("ATM has insufficient funds.");
            context.setState(new OutOfMoneyState());
            return;
        }
        System.out.println("Processing withdrawal of ₹" + amount);

        // Create chain
        DispenseHandler handler2000 = new Note2000Handler();
        DispenseHandler handler500 = new Note500Handler();
        DispenseHandler handler200 = new Note200Handler();
        DispenseHandler handler100 = new Note100Handler();

        handler2000.setNext(handler500);
        handler500.setNext(handler200);
        handler200.setNext(handler100);

        handler2000.dispense(amount);

        context.deductBalance(amount);
        context.setState(new NoCardState()); // back to initial
    }
}
```

#### `OutOfMoneyState`

```java
public class OutOfMoneyState implements ATMState {
    @Override
    public void insertCard(ATMContext context) {
        System.out.println("ATM out of service.");
    }

    @Override
    public void enterPin(ATMContext context, int pin) {
        System.out.println("ATM out of service.");
    }

    @Override
    public void withdraw(ATMContext context, int amount) {
        System.out.println("ATM out of service.");
    }
}
```

---

### 2. Chain of Responsibility

#### Handler interface

```java
public interface DispenseHandler {
    void setNext(DispenseHandler next);
    void dispense(int amount);
}
```

#### Handlers

```java
public class Note2000Handler implements DispenseHandler {
    private DispenseHandler next;

    @Override
    public void setNext(DispenseHandler next) {
        this.next = next;
    }

    @Override
    public void dispense(int amount) {
        int num = amount / 2000;
        int remainder = amount % 2000;

        if (num > 0) {
            System.out.println("Dispensing " + num + " × ₹2000 notes");
        }
        if (remainder > 0 && next != null) {
            next.dispense(remainder);
        }
    }
}
```

(similar for `Note500Handler`, `Note200Handler`, `Note100Handler`)

---

### 3. Test it

```java
public class ATMTest {
    public static void main(String[] args) {
        ATMContext atm = new ATMContext(10000);

        atm.insertCard();
        atm.enterPin(1234);
        atm.withdraw(3800);

        atm.insertCard();
        atm.enterPin(1234);
        atm.withdraw(7500);
    }
}
```

---

## ✅ Key Benefits

- **State Pattern** → cleanly manages ATM states (`NoCard`, `HasCard`, `Authenticated`, `OutOfMoney`).
    
- **Chain of Responsibility** → modular, extendable way to dispense notes of different denominations.
    

---

👉 Do you want me to extend this into a **Spring Boot + JPA version** (where ATM balance & transactions are stored in DB), or keep it as a **pure design pattern example** for LLD practice?