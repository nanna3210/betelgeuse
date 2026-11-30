---
notion_page_id: 3f5db6aa-17a8-8138-b104-ece86152d771
---
Perfect — using **`Lock`** and **`Condition`** from `java.util.concurrent.locks` makes this code cleaner and avoids some of the quirks of `wait()`/`notify()`.

---

### ✅ **Producer–Consumer using Lock and Condition**

```java
import java.util.*;
import java.util.concurrent.locks.*;

class Buffer {
    private final List<Integer> list = new ArrayList<>();
    private final int LIMIT = 1; // can change to larger buffer if needed

    private final Lock lock = new ReentrantLock();
    private final Condition notFull = lock.newCondition();
    private final Condition notEmpty = lock.newCondition();

    // Producer adds integers
    public void produce(int x) throws InterruptedException {
        lock.lock();
        try {
            while (list.size() == LIMIT) {
                System.out.println("Buffer full. Producer waiting...");
                notFull.await(); // wait until space is available
            }
            list.add(x);
            System.out.println(Thread.currentThread().getName() + " produced " + x);
            notEmpty.signal(); // signal consumer
        } finally {
            lock.unlock();
        }
    }

    // Consumer removes integers
    public void consume() throws InterruptedException {
        lock.lock();
        try {
            while (list.isEmpty()) {
                System.out.println("Buffer empty. Consumer waiting...");
                notEmpty.await(); // wait until something to consume
            }
            int value = list.remove(0);
            System.out.println(Thread.currentThread().getName() + " consumed " + value);
            notFull.signal(); // signal producer
        } finally {
            lock.unlock();
        }
    }
}

class Producer implements Runnable {
    private final Buffer buffer;

    public Producer(Buffer buffer) {
        this.buffer = buffer;
    }

    @Override
    public void run() {
        for (int i = 1; i <= 10; i++) {
            try {
                buffer.produce(i);
                Thread.sleep(500); // simulate production delay
            } catch (InterruptedException e) {
                e.printStackTrace();
            }
        }
    }
}

class Consumer implements Runnable {
    private final Buffer buffer;

    public Consumer(Buffer buffer) {
        this.buffer = buffer;
    }

    @Override
    public void run() {
        for (int i = 1; i <= 10; i++) {
            try {
                buffer.consume();
                Thread.sleep(1000); // simulate slower consumption
            } catch (InterruptedException e) {
                e.printStackTrace();
            }
        }
    }
}

public class ProducerConsumerLockCondition {
    public static void main(String[] args) {
        Buffer buffer = new Buffer();

        Thread producerThread = new Thread(new Producer(buffer), "Producer");
        Thread consumerThread = new Thread(new Consumer(buffer), "Consumer");

        producerThread.start();
        consumerThread.start();
    }
}
```

---

### 🔍 **What changed compared to `wait()`/`notify()` version?**

✅ Instead of `synchronized`, we use an **explicit `ReentrantLock`**.  
✅ Instead of `wait()`/`notifyAll()`, we use:

- `Condition.await()` → waits and releases the lock.
    
- `Condition.signal()` (or `signalAll()`) → wakes up waiting threads.
    

✅ Separate **conditions** for producer and consumer:

- `notFull` → producer waits here when buffer is full.
    
- `notEmpty` → consumer waits here when buffer is empty.
    

---

### 📌 Why is this better?

✔ **More control** – You can have **multiple conditions** for different situations (not possible with a single monitor).  
✔ **No accidental mix-up** of which object you synchronized on vs. called `wait()`/`notify()` on.  
✔ Used in modern Java concurrency code (recommended over raw `wait()`/`notify()`).

---

👉 Want me to **extend the buffer size to 5** and make the producer produce freely until full (classic bounded-buffer)?