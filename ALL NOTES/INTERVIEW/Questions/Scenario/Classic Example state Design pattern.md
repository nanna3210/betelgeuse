---
notion_page_id: 3f5db6aa-17a8-8121-b75b-ec1e608e6fe5
---
Great question 👍 The **State Design Pattern** is one of the behavioral GoF (Gang of Four) patterns, and its classic examples are situations where an object’s **behavior changes depending on its internal state**.

Here are the **classic examples** you’ll see in books, interviews, and real-world systems:

---

## 🏆 Classic Examples of State Design Pattern

### 1. **Vending Machine**

- **States**: `NoCoin`, `HasCoin`, `Dispensing`, `OutOfStock`.
    
- Behavior: inserting a coin, selecting an item, or dispensing depends on the machine’s state.
    
- 👉 We already did this one.
    

---

### 2. **Traffic Light System**

- **States**: `Red`, `Green`, `Yellow`.
    
- Behavior: transitions automatically from one to another after a timer.
    
- Without State Pattern → giant `if-else`.
    
- With State Pattern → each light is a state class controlling the next transition.
    

---

### 3. **ATM Machine**

- **States**: `NoCard`, `HasCard`, `Authenticated`, `OutOfMoney`.
    
- Behavior: inserting card, entering PIN, withdrawing money → depends on state.
    
- Example: can’t withdraw money if state is `NoCard` or `OutOfMoney`.
    

---

### 4. **Document Workflow** (Publishing System)

- **States**: `Draft`, `Moderation`, `Published`.
    
- Behavior:
    
    - From `Draft` → submit for review.
        
    - From `Moderation` → approve or reject.
        
    - From `Published` → archive.
        
- Used in content management systems.
    

---

### 5. **Media Player**

- **States**: `Playing`, `Paused`, `Stopped`.
    
- Behavior: calling `play()`, `pause()`, or `stop()` works differently depending on state.
    
- Example: calling `pause()` when already `Stopped` does nothing.
    

---

### 6. **TCP Connection (Networking Example)**

- **States**: `Established`, `Listening`, `Closed`.
    
- Behavior: sending/receiving packets differs depending on state.
    
- Used in socket programming examples in GoF book.
    

---

### 7. **Order Processing in E-Commerce**

- **States**: `New`, `Processing`, `Shipped`, `Delivered`, `Cancelled`.
    
- Behavior:
    
    - Payment can only be made in `New`.
        
    - Cancel only possible in `New` or `Processing`.
        
    - Once `Shipped`, no cancel allowed.
        
- Classic real-world case of State Pattern.
    

---

## 🎯 When to Use State Pattern

- Object has **multiple states**.
    
- Behavior **changes** depending on current state.
    
- Avoid `if-else` or `switch` scattered everywhere.
    
- Need **easy extensibility** → adding new state = adding a new class.
    

---

👉 Among these, the **ATM**, **Traffic Light**, and **Media Player** are usually taught as the “textbook” examples, while **Order Workflow** and **Vending Machine** are industry favorites.

Would you like me to **pick one (say ATM or Media Player)** and implement a **step-by-step Java example** just like we did for the vending machine?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

