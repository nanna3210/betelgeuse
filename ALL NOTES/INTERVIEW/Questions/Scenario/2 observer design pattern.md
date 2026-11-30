---
notion_page_id: 3f5db6aa-17a8-81cc-bd22-cd6352699293
---
Great question 👍 Let’s go step by step.

---

## 🔹 **What is the Observer Design Pattern?**

The **Observer Pattern** is a **behavioral design pattern** where an object (called the **Subject**) maintains a list of dependents (called **Observers**) and automatically notifies them of any state changes.

It is often described as a **one-to-many relationship** between objects.

---

## 🔹 **Problem it Solves**

Imagine you have an object whose **state changes** should be reflected in other objects.  
Without this pattern, you might write **tight coupling** code like:

- Every time `AccountBalance` changes, directly call `EmailService`, `SMSService`, `DashboardService`.
    
- That means `AccountBalance` needs to know about all services.
    
- This makes the code **hard to maintain** (if you add/remove a service, you must change the `AccountBalance` code).
    

The **Observer Pattern** solves this by **decoupling** the subject from the observers.

---

## 🔹 **How It Works**

1. **Subject (Publisher)** – maintains a list of observers, and provides methods to attach/detach observers.
    
2. **Observers (Subscribers)** – register with the subject and get notified automatically when the subject changes.
    
3. **Notification Mechanism** – whenever the subject’s state changes, it calls `update()` on all registered observers.
    

---

## 🔹 **Banking Example**

Let’s take a **Bank Account** system.  
Whenever the **balance changes**:

- Customer should get an **SMS**.
    
- Customer should get an **Email**.
    
- Admin dashboard should be **updated**.
    

Instead of hardcoding these notifications into `BankAccount`, we use the **Observer Pattern**.

---

### ✅ **Step 1: Define Observer Interface**

```java
interface Observer {
    void update(double balance);
}
```

---

### ✅ **Step 2: Define Subject Interface**

```java
interface Subject {
    void attach(Observer observer);
    void detach(Observer observer);
    void notifyObservers();
}
```

---

### ✅ **Step 3: Concrete Subject (Bank Account)**

```java
import java.util.ArrayList;
import java.util.List;

class BankAccount implements Subject {
    private List<Observer> observers = new ArrayList<>();
    private double balance;

    @Override
    public void attach(Observer observer) {
        observers.add(observer);
    }

    @Override
    public void detach(Observer observer) {
        observers.remove(observer);
    }

    @Override
    public void notifyObservers() {
        for (Observer o : observers) {
            o.update(balance);
        }
    }

    public void deposit(double amount) {
        balance += amount;
        notifyObservers();
    }

    public void withdraw(double amount) {
        balance -= amount;
        notifyObservers();
    }
}
```

---

### ✅ **Step 4: Concrete Observers**

```java
class SMSNotifier implements Observer {
    @Override
    public void update(double balance) {
        System.out.println("SMS: Your new balance is " + balance);
    }
}

class EmailNotifier implements Observer {
    @Override
    public void update(double balance) {
        System.out.println("Email: Your new balance is " + balance);
    }
}

class Dashboard implements Observer {
    @Override
    public void update(double balance) {
        System.out.println("Dashboard updated: Current balance is " + balance);
    }
}
```

---

### ✅ **Step 5: Demo**

```java
public class ObserverPatternDemo {
    public static void main(String[] args) {
        BankAccount account = new BankAccount();

        Observer sms = new SMSNotifier();
        Observer email = new EmailNotifier();
        Observer dashboard = new Dashboard();

        account.attach(sms);
        account.attach(email);
        account.attach(dashboard);

        account.deposit(1000);
        account.withdraw(200);
    }
}
```

---

## 🔹 **Output**

```
SMS: Your new balance is 1000.0
Email: Your new balance is 1000.0
Dashboard updated: Current balance is 1000.0

SMS: Your new balance is 800.0
Email: Your new balance is 800.0
Dashboard updated: Current balance is 800.0
```

---

## 🔹 **Key Takeaways**

- **Decouples** subject and observers.
    
- Easy to add/remove observers without changing subject code.
    
- Used in GUI frameworks, event systems, stock trading apps, banking systems, etc.
    

---

👉 Nanna, do you want me to also compare **Observer Design Pattern vs Pub/Sub Model** with a **banking example** so you can clearly see the difference?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

