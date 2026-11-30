---
notion_page_id: 3f5db6aa-17a8-81ff-a046-cae07e775e5c
---
Perfect 👍 Let’s now go through the **State Design Pattern** in the same structured way as we did for Strategy.

---

## 🌐 What is State Design Pattern?

The **State Pattern** is a **behavioral design pattern** that allows an object to change its behavior when its internal **state** changes.

It’s like having different "modes" of operation for an object.  
Instead of writing complex `if-else` or `switch` statements, each state is represented by a separate class.

---

## 🔑 Key Concepts

1. **Context** → The object whose behavior changes with state.
    
2. **State Interface** → Declares common operations.
    
3. **Concrete States** → Implement behavior for a specific state.
    
4. **State Transition** → Context can switch from one state to another.
    

---

## ✅ Example: Vending Machine

A vending machine can be in different states:

- **NoCoinState** → Waiting for coin
    
- **HasCoinState** → Waiting for product selection
    
- **DispenseState** → Dispensing product
    

---

### 1. State Interface

```java
// State
public interface VendingMachineState {
    void insertCoin();
    void pressButton();
    void dispense();
}
```

### 2. Concrete States

```java
public class NoCoinState implements VendingMachineState {
    @Override
    public void insertCoin() {
        System.out.println("Coin inserted. Machine ready.");
    }

    @Override
    public void pressButton() {
        System.out.println("Insert coin first.");
    }

    @Override
    public void dispense() {
        System.out.println("Insert coin first.");
    }
}

public class HasCoinState implements VendingMachineState {
    @Override
    public void insertCoin() {
        System.out.println("Coin already inserted.");
    }

    @Override
    public void pressButton() {
        System.out.println("Product selected.");
    }

    @Override
    public void dispense() {
        System.out.println("Please press button to dispense.");
    }
}

public class DispenseState implements VendingMachineState {
    @Override
    public void insertCoin() {
        System.out.println("Please wait, dispensing in progress.");
    }

    @Override
    public void pressButton() {
        System.out.println("Please wait, dispensing in progress.");
    }

    @Override
    public void dispense() {
        System.out.println("Product dispensed!");
    }
}
```

### 3. Context

```java
public class VendingMachine {
    private VendingMachineState state;

    public VendingMachine() {
        this.state = new NoCoinState(); // initial state
    }

    public void setState(VendingMachineState state) {
        this.state = state;
    }

    public void insertCoin() {
        state.insertCoin();
    }

    public void pressButton() {
        state.pressButton();
    }

    public void dispense() {
        state.dispense();
    }
}
```

### 4. Usage

```java
public class Main {
    public static void main(String[] args) {
        VendingMachine vm = new VendingMachine();

        vm.insertCoin();  // Coin inserted
        vm.setState(new HasCoinState());

        vm.pressButton(); // Product selected
        vm.setState(new DispenseState());

        vm.dispense();    // Product dispensed
        vm.setState(new NoCoinState()); // Reset back to initial state
    }
}
```

---

## 🖼️ Mermaid Diagram

```mermaid
classDiagram
    class VendingMachineState {
        <<interface>>
        +insertCoin()
        +pressButton()
        +dispense()
    }

    class NoCoinState {
        +insertCoin()
        +pressButton()
        +dispense()
    }

    class HasCoinState {
        +insertCoin()
        +pressButton()
        +dispense()
    }

    class DispenseState {
        +insertCoin()
        +pressButton()
        +dispense()
    }

    class VendingMachine {
        -VendingMachineState state
        +setState(state: VendingMachineState)
        +insertCoin()
        +pressButton()
        +dispense()
    }

    VendingMachineState <|.. NoCoinState
    VendingMachineState <|.. HasCoinState
    VendingMachineState <|.. DispenseState
    VendingMachine --> VendingMachineState
```

---

## 🎯 Difference: Strategy vs State

- **Strategy** → Chooses algorithm **explicitly** (decided by client).
    
- **State** → Changes behavior **implicitly** based on internal state transitions.
    

---

👉 Do you also want me to create a **real-world analogy** (like a mobile phone being in Silent, Ringing, or Vibrate state) to make the **State Pattern** even more intuitive, like I did with travel modes for Strategy?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

