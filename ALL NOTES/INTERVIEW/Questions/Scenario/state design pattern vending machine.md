---
notion_page_id: 3f5db6aa-17a8-81eb-a031-c9af7e015eec
---

Perfect example for practicing **State Design Pattern** 👍  
A **Vending Machine** fits very well because its behavior changes depending on the **current state** (e.g., no coin, has coin, dispensing, out of stock).

---

## 🎯 Purpose

- A **vending machine** has multiple states.
    
- The same method (`insertCoin`, `selectItem`, `dispense`) behaves differently depending on the **current state**.
    
- The **State Pattern** encapsulates each state into a separate class.
    

---

## ⚠️ Problem Without State Pattern

If we don’t use the State Pattern, we usually end up with a giant `if-else` or `switch` in each method:

```java
class VendingMachine {
    private String state;

    void insertCoin() {
        if (state.equals("NO_COIN")) { ... }
        else if (state.equals("HAS_COIN")) { ... }
        else if (state.equals("OUT_OF_STOCK")) { ... }
    }
    
    void selectItem() {
        if (state.equals("NO_COIN")) { ... }
        else if (state.equals("HAS_COIN")) { ... }
    }
}
```

👉 This is hard to maintain, not extensible.

---

## ✅ Solution with State Pattern

### Step 1: Create `State` interface

```java
public interface VendingMachineState {
    void insertCoin(VendingMachineContext context);
    void selectItem(VendingMachineContext context);
    void dispense(VendingMachineContext context);
}
```

---

### Step 2: Context class (holds current state)

```java
public class VendingMachineContext {
    private VendingMachineState currentState;

    public VendingMachineContext() {
        this.currentState = new NoCoinState(); // initial state
    }

    public void setState(VendingMachineState state) {
        this.currentState = state;
    }

    public void insertCoin() {
        currentState.insertCoin(this);
    }

    public void selectItem() {
        currentState.selectItem(this);
    }

    public void dispense() {
        currentState.dispense(this);
    }
}
```

---

### Step 3: Implement different states

#### No Coin State

```java
public class NoCoinState implements VendingMachineState {
    @Override
    public void insertCoin(VendingMachineContext context) {
        System.out.println("Coin inserted.");
        context.setState(new HasCoinState());
    }

    @Override
    public void selectItem(VendingMachineContext context) {
        System.out.println("Insert coin first!");
    }

    @Override
    public void dispense(VendingMachineContext context) {
        System.out.println("Insert coin first!");
    }
}
```

#### Has Coin State

```java
public class HasCoinState implements VendingMachineState {
    @Override
    public void insertCoin(VendingMachineContext context) {
        System.out.println("Coin already inserted.");
    }

    @Override
    public void selectItem(VendingMachineContext context) {
        System.out.println("Item selected.");
        context.setState(new DispensingState());
    }

    @Override
    public void dispense(VendingMachineContext context) {
        System.out.println("Select item first!");
    }
}
```

#### Dispensing State

```java
public class DispensingState implements VendingMachineState {
    @Override
    public void insertCoin(VendingMachineContext context) {
        System.out.println("Please wait, dispensing item...");
    }

    @Override
    public void selectItem(VendingMachineContext context) {
        System.out.println("Already dispensing!");
    }

    @Override
    public void dispense(VendingMachineContext context) {
        System.out.println("Dispensing item...");
        context.setState(new NoCoinState()); // back to start
    }
}
```

#### Out of Stock State

```java
public class OutOfStockState implements VendingMachineState {
    @Override
    public void insertCoin(VendingMachineContext context) {
        System.out.println("Machine out of stock. Coin rejected.");
    }

    @Override
    public void selectItem(VendingMachineContext context) {
        System.out.println("Machine out of stock.");
    }

    @Override
    public void dispense(VendingMachineContext context) {
        System.out.println("Machine out of stock.");
    }
}
```

---

### Step 4: Test it

```java
public class VendingMachineTest {
    public static void main(String[] args) {
        VendingMachineContext machine = new VendingMachineContext();

        machine.insertCoin();
        machine.selectItem();
        machine.dispense();

        machine.selectItem();
        machine.insertCoin();
        machine.dispense();
    }
}
```

---

### 🔑 Key Idea

- `VendingMachineContext` holds a reference to the **current state**.
    
- Each state class knows **how to transition** to the next state.
    
- No `if-else` mess. Adding a new state = adding a new class.
    

---

👉 Do you want me to extend this example into a **Spring Boot app with JPA** (like tracking inventory of items in DB), or keep it as a pure **design pattern practice example**?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

