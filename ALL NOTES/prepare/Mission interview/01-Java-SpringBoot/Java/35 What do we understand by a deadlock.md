---
notion_page_id: 3f5db6aa-17a8-8186-8bd8-ef4e52ee5423
---
A **deadlock** in Java (or any multithreaded system) is a situation where **two or more threads are permanently blocked**, each waiting for the other to release a resource, so none of them can proceed.

Think of it like two people trying to pass through a narrow door from opposite sides —

- Person A says: _"I won’t move until you move."_
    
- Person B says: _"I won’t move until you move."_  
    And so… both stand there forever.
    

---

### **When does deadlock happen?**

Deadlock happens when **four conditions** occur together (called the _Coffman conditions_):

1. **Mutual exclusion** – At least one resource can only be held by one thread at a time.
    
2. **Hold and wait** – A thread holds one resource and waits for another.
    
3. **No preemption** – A resource cannot be forcibly taken away from a thread; it must be released voluntarily.
    
4. **Circular wait** – A chain of threads each waiting for a resource held by the next thread in the chain.
    

---

### **Example of Deadlock in Java**

```java
class Resource {
    String name;
    public Resource(String name) {
        this.name = name;
    }
}

public class DeadlockExample {
    public static void main(String[] args) {
        Resource resource1 = new Resource("Resource1");
        Resource resource2 = new Resource("Resource2");

        Thread t1 = new Thread(() -> {
            synchronized (resource1) {
                System.out.println("Thread 1 locked " + resource1.name);

                try { Thread.sleep(100); } catch (InterruptedException e) {}

                synchronized (resource2) {
                    System.out.println("Thread 1 locked " + resource2.name);
                }
            }
        });

        Thread t2 = new Thread(() -> {
            synchronized (resource2) {
                System.out.println("Thread 2 locked " + resource2.name);

                try { Thread.sleep(100); } catch (InterruptedException e) {}

                synchronized (resource1) {
                    System.out.println("Thread 2 locked " + resource1.name);
                }
            }
        });

        t1.start();
        t2.start();
    }
}
```

---

### **How this deadlocks**

- **Thread 1** locks `resource1` first, then tries to get `resource2`.
    
- **Thread 2** locks `resource2` first, then tries to get `resource1`.
    
- Both keep waiting for each other → Deadlock.
    

---

If you want, I can show you **how to detect and fix deadlocks** in this example using `ThreadMXBean`. That will make it easier to debug such issues in real-world projects.