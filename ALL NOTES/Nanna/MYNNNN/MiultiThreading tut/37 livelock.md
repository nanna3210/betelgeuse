---
notion_page_id: 3f5db6aa-17a8-8194-bc49-d76285d089ef
---
A **livelock** in Java (and in concurrent programming in general) is a situation where:

- Two or more threads are **not blocked** (unlike deadlock),
    
- They keep **changing their state in response to each other**,
    
- But they **never make actual progress** toward completing their tasks.
    

You can think of it as:

> "Both threads are politely stepping aside for each other… forever."

---

### 🔹 How it differs from Deadlock

|**Deadlock**|**Livelock**|
|---|---|
|Threads are **stuck waiting** for a resource and can't proceed.|Threads are **actively running** but keep retrying in a way that prevents progress.|
|No CPU usage for stuck threads.|High CPU usage because threads are busy retrying.|
|Static situation.|Dynamic situation — states keep changing.|

---

### 🔹 Real-life analogy

Imagine two people walking toward each other in a hallway.

- They both move left to avoid collision → collide again.
    
- Then both move right → collide again.
    
- Repeat forever. They’re moving, but never getting past each other.
    

---

### 🔹 Java Example of Livelock

```java
class Spoon {
    private Diner owner;
    
    public Spoon(Diner d) { this.owner = d; }
    public Diner getOwner() { return owner; }
    public synchronized void setOwner(Diner d) { owner = d; }
    
    public synchronized void use() {
        System.out.println(owner.getName() + " is eating!");
    }
}

class Diner {
    private String name;
    private boolean isHungry;
    
    public Diner(String n) {
        name = n;
        isHungry = true;
    }
    
    public String getName() { return name; }
    
    public void eatWith(Spoon spoon, Diner other) {
        while (isHungry) {
            if (spoon.getOwner() != this) {
                try { Thread.sleep(1); } catch (InterruptedException e) {}
                continue; // Wait for spoon
            }
            
            if (other.isHungry) {
                System.out.println(name + ": You eat first, " + other.getName());
                spoon.setOwner(other); // Pass spoon
                continue; // Retry later
            }
            
            spoon.use();
            isHungry = false;
            System.out.println(name + " finished eating.");
            spoon.setOwner(other);
        }
    }
}

public class LivelockExample {
    public static void main(String[] args) {
        final Diner husband = new Diner("Husband");
        final Diner wife = new Diner("Wife");
        final Spoon spoon = new Spoon(husband);
        
        new Thread(() -> husband.eatWith(spoon, wife)).start();
        new Thread(() -> wife.eatWith(spoon, husband)).start();
    }
}
```

---

### 🔹 What happens here?

- Husband and Wife both are polite — if the other is hungry, they pass the spoon.
    
- They **keep passing the spoon forever**, but nobody eats.
    
- CPU is busy, but no progress → **livelock**.
    

---

If you want, I can also explain **how to detect and prevent livelocks** in Java with strategies like **timeouts, backoff algorithms, and random delays**.  
Do you want me to go into that?