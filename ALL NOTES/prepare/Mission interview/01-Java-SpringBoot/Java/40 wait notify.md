---
notion_page_id: 3f5db6aa-17a8-814d-a0a0-ee2a50a353c8
---
The **`wait()`** and **`notify()`** methods in Java are used for **inter-thread communication** — allowing one thread to signal another that a certain condition has changed so it can proceed.  
They are part of the **`java.lang.Object`** class, not `Thread`, because **every object in Java can be used as a monitor lock**.

---

## **1. Purpose**

- **`wait()`** → Makes the current thread release the monitor lock and enter the _waiting state_ until another thread calls `notify()` or `notifyAll()` on the same object.
    
- **`notify()`** → Wakes up _one_ waiting thread (chosen arbitrarily) that is waiting on the same object's monitor.
    
- **`notifyAll()`** → Wakes up _all_ waiting threads on the same object.
    

---

## **2. Rules**

1. **Must be called inside a synchronized block/method**  
    Because the thread must own the object's monitor lock to call `wait()`, `notify()`, or `notifyAll()`.
    
2. **Wait releases the lock**  
    When a thread calls `wait()`, it immediately releases the monitor lock and goes into the waiting pool for that object.
    
3. **Notify doesn’t release the lock immediately**  
    When `notify()` is called, the lock is only released after the notifying thread exits the synchronized block.
    

---

## **3. Example**

```java
class SharedResource {
    private boolean dataReady = false;

    public synchronized void produce() {
        System.out.println("Producing data...");
        dataReady = true;
        notify(); // Notify one waiting thread
    }

    public synchronized void consume() {
        while (!dataReady) { // Use while, not if (avoid spurious wakeups)
            try {
                wait(); // Wait until producer notifies
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        }
        System.out.println("Consuming data...");
        dataReady = false;
    }
}

public class WaitNotifyExample {
    public static void main(String[] args) {
        SharedResource resource = new SharedResource();

        Thread consumer = new Thread(resource::consume);
        Thread producer = new Thread(() -> {
            try { Thread.sleep(1000); } catch (InterruptedException ignored) {}
            resource.produce();
        });

        consumer.start();
        producer.start();
    }
}
```

---

## **4. Key Points**

- **Why use `while` instead of `if` when waiting?**  
    To handle **spurious wakeups** — a thread might wake up without `notify()` being called, so it must re-check the condition.
    
- **Difference from `sleep()`**:
    
    - `sleep()` doesn’t release the lock.
        
    - `wait()` releases the lock and pauses until notified.
        
- **notify vs notifyAll**:
    
    - `notify()` → wakes one thread.
        
    - `notifyAll()` → wakes all threads waiting on the object.
        

---

If you want, I can also give you a **diagram** showing how `wait()` and `notify()` move threads between the waiting pool and the ready queue — which makes it easier to visualize.