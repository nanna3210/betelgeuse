---
notion_page_id: 3f5db6aa-17a8-8123-907d-e8e7a2c5a575
---
# BlockingQueue in Executor Framework - Complete Deep Dive

Excellent question! This is a **critical concept** for understanding thread pools. Let me explain step by step.

---

## 🎯 Why Executor Framework Uses BlockingQueue?

### The Problem Without BlockingQueue---
```java
// PROBLEM: Without BlockingQueue - Manual Thread Management Nightmare

import java.util.ArrayList;
import java.util.List;

class BankWithoutBlockingQueue {
    private List<String> taskQueue = new ArrayList<>();
    private boolean isRunning = true;
    
    // Producer: Adding tasks
    public void submitTransaction(String transaction) {
        synchronized (taskQueue) {
            taskQueue.add(transaction);
            System.out.println("✅ Task submitted: " + transaction);
            taskQueue.notify(); // Wake up waiting thread
        }
    }
    
    // Consumer: Worker thread processing tasks
    class WorkerThread extends Thread {
        public void run() {
            while (isRunning) {
                String task = null;
                
                synchronized (taskQueue) {
                    // Problem 1: Manual wait/notify logic (error-prone!)
                    while (taskQueue.isEmpty() && isRunning) {
                        try {
                            System.out.println(getName() + " - Waiting for tasks...");
                            taskQueue.wait(); // Wait until notified
                        } catch (InterruptedException e) {
                            break;
                        }
                    }
                    
                    // Problem 2: Manual queue management
                    if (!taskQueue.isEmpty()) {
                        task = taskQueue.remove(0);
                    }
                }
                
                // Problem 3: Processing outside synchronized block
                if (task != null) {
                    System.out.println(getName() + " - Processing: " + task);
                    try {
                        Thread.sleep(1000); // Simulate work
                    } catch (InterruptedException e) {
                        break;
                    }
                }
            }
        }
    }
    
    public void shutdown() {
        synchronized (taskQueue) {
            isRunning = false;
            taskQueue.notifyAll();
        }
    }
}

public class ProblemWithoutBlockingQueue {
    public static void main(String[] args) throws InterruptedException {
        System.out.println("🏦 PROBLEMS WITHOUT BLOCKINGQUEUE\n");
        
        BankWithoutBlockingQueue bank = new BankWithoutBlockingQueue();
        
        // Start worker threads
        BankWithoutBlockingQueue.WorkerThread worker1 = bank.new WorkerThread();
        BankWithoutBlockingQueue.WorkerThread worker2 = bank.new WorkerThread();
        
        worker1.setName("Worker-1");
        worker2.setName("Worker-2");
        
        worker1.start();
        worker2.start();
        
        Thread.sleep(500);
        
        // Submit tasks
        bank.submitTransaction("Transfer $500");
        bank.submitTransaction("Deposit $1000");
        bank.submitTransaction("Withdrawal $200");
        
        Thread.sleep(4000);
        bank.shutdown();
        
        worker1.join();
        worker2.join();
        
        System.out.println("\n" + "=".repeat(60));
        System.out.println("PROBLEMS WITH MANUAL APPROACH:");
        System.out.println("=".repeat(60));
        System.out.println("❌ Complex synchronization logic (wait/notify)");
        System.out.println("❌ Easy to introduce bugs (missed signals, deadlocks)");
        System.out.println("❌ No built-in capacity limits");
        System.out.println("❌ Manual queue management (add/remove)");
        System.out.println("❌ Poor code readability");
        System.out.println("❌ Thread interruption handling is tricky");
        System.out.println("\n✅ BlockingQueue solves ALL these problems!");
        System.out.println("=".repeat(60));
    }
}

/* OUTPUT:
🏦 PROBLEMS WITHOUT BLOCKINGQUEUE

Worker-1 - Waiting for tasks...
Worker-2 - Waiting for tasks...
✅ Task submitted: Transfer $500
✅ Task submitted: Deposit $1000
✅ Task submitted: Withdrawal $200
Worker-1 - Processing: Transfer $500
Worker-2 - Processing: Deposit $1000
Worker-1 - Processing: Withdrawal $200
Worker-1 - Waiting for tasks...
Worker-2 - Waiting for tasks...

============================================================
PROBLEMS WITH MANUAL APPROACH:
============================================================
❌ Complex synchronization logic (wait/notify)
❌ Easy to introduce bugs (missed signals, deadlocks)
❌ No built-in capacity limits
❌ Manual queue management (add/remove)
❌ Poor code readability
❌ Thread interruption handling is tricky

✅ BlockingQueue solves ALL these problems!
============================================================
*/
```

## 🔥 Solution: BlockingQueue to the Rescue!

### What is BlockingQueue?

**BlockingQueue** is a thread-safe queue that:

1. **Blocks** when trying to take from empty queue
2. **Blocks** when trying to put into full queue
3. Handles all synchronization internally
4. Perfect for **Producer-Consumer** pattern

### Why Executor Uses It?

```
┌─────────────────────────────────────────────────────┐
│            THREAD POOL EXECUTOR                      │
│                                                      │
│  ┌──────────┐      ┌──────────────┐    ┌────────┐  │
│  │ Producer │─────▶│ BlockingQueue│───▶│Worker-1│  │
│  │  (You)   │      │              │    │ Thread │  │
│  └──────────┘      │  [Task1]     │    └────────┘  │
│                    │  [Task2]     │                 │
│  submit(task)      │  [Task3]     │    ┌────────┐  │
│      ↓             │  [Task4]     │───▶│Worker-2│  │
│  Adds to queue     │  [Task5]     │    │ Thread │  │
│                    │   ...        │    └────────┘  │
│                    └──────────────┘                 │
│                         ↑                           │
│                    Automatic                        │
│                 synchronization!                    │
└─────────────────────────────────────────────────────┘

Workers BLOCK when queue is empty (automatic wait)
Queue BLOCKS when full (automatic backpressure)
```

---

## 🔧 How BlockingQueue Works---
```java
// BLOCKINGQUEUE BASICS - How it works

import java.util.concurrent.BlockingQueue;
import java.util.concurrent.ArrayBlockingQueue;

public class BlockingQueueBasics {
    public static void main(String[] args) throws InterruptedException {
        System.out.println("🏦 BLOCKINGQUEUE - BASIC OPERATIONS\n");
        
        // Create BlockingQueue with capacity of 3
        BlockingQueue<String> queue = new ArrayBlockingQueue<>(3);
        
        System.out.println("Created BlockingQueue with capacity: 3");
        System.out.println("Initial size: " + queue.size());
        System.out.println("Remaining capacity: " + queue.remainingCapacity());
        System.out.println("\n" + "=".repeat(60));
        
        // OPERATION 1: put() - Blocks if queue is full
        System.out.println("\n1️⃣  put() - Blocking insertion");
        System.out.println("=".repeat(60));
        
        queue.put("Transfer-1");
        System.out.println("✅ Added: Transfer-1 | Size: " + queue.size());
        
        queue.put("Transfer-2");
        System.out.println("✅ Added: Transfer-2 | Size: " + queue.size());
        
        queue.put("Transfer-3");
        System.out.println("✅ Added: Transfer-3 | Size: " + queue.size());
        
        System.out.println("\n⚠️  Queue is now FULL (capacity: 3)");
        System.out.println("Next put() will BLOCK until space is available...");
        
        // OPERATION 2: take() - Blocks if queue is empty
        System.out.println("\n2️⃣  take() - Blocking retrieval");
        System.out.println("=".repeat(60));
        
        String task1 = queue.take();
        System.out.println("✅ Took: " + task1 + " | Remaining: " + queue.size());
        
        String task2 = queue.take();
        System.out.println("✅ Took: " + task2 + " | Remaining: " + queue.size());
        
        String task3 = queue.take();
        System.out.println("✅ Took: " + task3 + " | Remaining: " + queue.size());
        
        System.out.println("\n⚠️  Queue is now EMPTY");
        System.out.println("Next take() will BLOCK until element is available...");
        
        // OPERATION 3: offer() - Non-blocking (returns false if full)
        System.out.println("\n3️⃣  offer() - Non-blocking insertion");
        System.out.println("=".repeat(60));
        
        boolean added1 = queue.offer("Transfer-4");
        System.out.println("offer(Transfer-4): " + added1 + " | Size: " + queue.size());
        
        boolean added2 = queue.offer("Transfer-5");
        System.out.println("offer(Transfer-5): " + added2 + " | Size: " + queue.size());
        
        boolean added3 = queue.offer("Transfer-6");
        System.out.println("offer(Transfer-6): " + added3 + " | Size: " + queue.size());
        
        boolean added4 = queue.offer("Transfer-7");
        System.out.println("offer(Transfer-7): " + added4 + " ← Queue is full!");
        
        // OPERATION 4: poll() - Non-blocking (returns null if empty)
        System.out.println("\n4️⃣  poll() - Non-blocking retrieval");
        System.out.println("=".repeat(60));
        
        System.out.println("poll(): " + queue.poll() + " | Remaining: " + queue.size());
        System.out.println("poll(): " + queue.poll() + " | Remaining: " + queue.size());
        System.out.println("poll(): " + queue.poll() + " | Remaining: " + queue.size());
        System.out.println("poll(): " + queue.poll() + " ← Queue is empty!");
        
        // SUMMARY
        System.out.println("\n" + "=".repeat(60));
        System.out.println("BLOCKINGQUEUE METHOD SUMMARY:");
        System.out.println("=".repeat(60));
        System.out.println("┌─────────────┬───────────────┬──────────────────┐");
        System.out.println("│ Operation   │ Blocking      │ Non-Blocking     │");
        System.out.println("├─────────────┼───────────────┼──────────────────┤");
        System.out.println("│ Insert      │ put()         │ offer()          │");
        System.out.println("│             │ (waits)       │ (returns false)  │");
        System.out.println("├─────────────┼───────────────┼──────────────────┤");
        System.out.println("│ Remove      │ take()        │ poll()           │");
        System.out.println("│             │ (waits)       │ (returns null)   │");
        System.out.println("├─────────────┼───────────────┼──────────────────┤");
        System.out.println("│ Examine     │ N/A           │ peek()           │");
        System.out.println("│             │               │ (returns null)   │");
        System.out.println("└─────────────┴───────────────┴──────────────────┘");
        System.out.println("\n✅ All operations are THREAD-SAFE!");
        System.out.println("✅ No manual synchronization needed!");
        System.out.println("=".repeat(60));
    }
}

/* OUTPUT:
🏦 BLOCKINGQUEUE - BASIC OPERATIONS

Created BlockingQueue with capacity: 3
Initial size: 0
Remaining capacity: 3

============================================================

1️⃣  put() - Blocking insertion
============================================================
✅ Added: Transfer-1 | Size: 1
✅ Added: Transfer-2 | Size: 2
✅ Added: Transfer-3 | Size: 3

⚠️  Queue is now FULL (capacity: 3)
Next put() will BLOCK until space is available...

2️⃣  take() - Blocking retrieval
============================================================
✅ Took: Transfer-1 | Remaining: 2
✅ Took: Transfer-2 | Remaining: 1
✅ Took: Transfer-3 | Remaining: 0

⚠️  Queue is now EMPTY
Next take() will BLOCK until element is available...

3️⃣  offer() - Non-blocking insertion
============================================================
offer(Transfer-4): true | Size: 1
offer(Transfer-5): true | Size: 2
offer(Transfer-6): true | Size: 3
offer(Transfer-7): false ← Queue is full!

4️⃣  poll() - Non-blocking retrieval
============================================================
poll(): Transfer-4 | Remaining: 2
poll(): Transfer-5 | Remaining: 1
poll(): Transfer-6 | Remaining: 0
poll(): null ← Queue is empty!

============================================================
BLOCKINGQUEUE METHOD SUMMARY:
============================================================
┌─────────────┬───────────────┬──────────────────┐
│ Operation   │ Blocking      │ Non-Blocking     │
├─────────────┼───────────────┼──────────────────┤
│ Insert      │ put()         │ offer()          │
│             │ (waits)       │ (returns false)  │
├─────────────┼───────────────┼──────────────────┤
│ Remove      │ take()        │ poll()           │
│             │ (waits)       │ (returns null)   │
├─────────────┼───────────────┼──────────────────┤
│ Examine     │ N/A           │ peek()           │
│             │               │ (returns null)   │
└─────────────┴───────────────┴──────────────────┘

✅ All operations are THREAD-SAFE!
✅ No manual synchronization needed!
============================================================
*/
```

## 🎭 Producer-Consumer Pattern with BlockingQueue---
```java
// PRODUCER-CONSUMER PATTERN - The Heart of Executor Framework

import java.util.concurrent.BlockingQueue;
import java.util.concurrent.ArrayBlockingQueue;

class BankTransaction {
    private String transactionId;
    private String type;
    private double amount;
    
    public BankTransaction(String transactionId, String type, double amount) {
        this.transactionId = transactionId;
        this.type = type;
        this.amount = amount;
    }
    
    @Override
    public String toString() {
        return transactionId + " [" + type + " $" + amount + "]";
    }
}

// PRODUCER: Adds tasks to queue (like calling executor.submit())
class TransactionProducer implements Runnable {
    private BlockingQueue<BankTransaction> queue;
    private String producerName;
    
    public TransactionProducer(BlockingQueue<BankTransaction> queue, String name) {
        this.queue = queue;
        this.producerName = name;
    }
    
    @Override
    public void run() {
        try {
            for (int i = 1; i <= 5; i++) {
                BankTransaction txn = new BankTransaction(
                    producerName + "-TXN-" + i,
                    i % 2 == 0 ? "Deposit" : "Withdrawal",
                    Math.random() * 1000
                );
                
                System.out.println("📥 [PRODUCER-" + producerName + "] Submitting: " + txn);
                
                // Blocks if queue is full!
                queue.put(txn);
                
                System.out.println("   ✅ Submitted. Queue size: " + queue.size());
                Thread.sleep(500); // Simulate time between submissions
            }
            
            System.out.println("🏁 [PRODUCER-" + producerName + "] Finished submitting tasks\n");
            
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
}

// CONSUMER: Takes tasks from queue (like worker threads in executor)
class TransactionConsumer implements Runnable {
    private BlockingQueue<BankTransaction> queue;
    private String workerName;
    private volatile boolean running = true;
    
    public TransactionConsumer(BlockingQueue<BankTransaction> queue, String name) {
        this.queue = queue;
        this.workerName = name;
    }
    
    @Override
    public void run() {
        try {
            while (running) {
                System.out.println("⏳ [" + workerName + "] Waiting for task...");
                
                // Blocks if queue is empty!
                BankTransaction txn = queue.take();
                
                System.out.println("🔧 [" + workerName + "] Processing: " + txn);
                Thread.sleep(1000); // Simulate processing time
                
                System.out.println("✅ [" + workerName + "] Completed: " + txn + "\n");
            }
        } catch (InterruptedException e) {
            System.out.println("🛑 [" + workerName + "] Interrupted, shutting down...");
            Thread.currentThread().interrupt();
        }
    }
    
    public void shutdown() {
        running = false;
    }
}

public class ProducerConsumerPattern {
    public static void main(String[] args) throws InterruptedException {
        System.out.println("🏦 PRODUCER-CONSUMER PATTERN WITH BLOCKINGQUEUE");
        System.out.println("=".repeat(70));
        System.out.println("This is EXACTLY how ExecutorService works internally!");
        System.out.println("=".repeat(70) + "\n");
        
        // Shared BlockingQueue (capacity: 3)
        BlockingQueue<BankTransaction> taskQueue = new ArrayBlockingQueue<>(3);
        
        System.out.println("📦 Created BlockingQueue with capacity: 3");
        System.out.println("🔹 Producers will BLOCK if queue is full");
        System.out.println("🔹 Consumers will BLOCK if queue is empty\n");
        
        // Start CONSUMERS (Worker Threads)
        Thread worker1 = new Thread(
            new TransactionConsumer(taskQueue, "Worker-1"), 
            "Worker-1"
        );
        Thread worker2 = new Thread(
            new TransactionConsumer(taskQueue, "Worker-2"), 
            "Worker-2"
        );
        
        worker1.start();
        worker2.start();
        
        Thread.sleep(1000); // Let workers start waiting
        
        System.out.println("=".repeat(70));
        System.out.println("Starting PRODUCERS...");
        System.out.println("=".repeat(70) + "\n");
        
        // Start PRODUCERS (Task Submitters)
        Thread producer1 = new Thread(
            new TransactionProducer(taskQueue, "ATM-1"),
            "Producer-1"
        );
        Thread producer2 = new Thread(
            new TransactionProducer(taskQueue, "ATM-2"),
            "Producer-2"
        );
        
        producer1.start();
        producer2.start();
        
        // Wait for producers to finish
        producer1.join();
        producer2.join();
        
        // Wait a bit for consumers to finish processing
        Thread.sleep(8000);
        
        // Interrupt workers (in real executor, this is done by shutdown())
        worker1.interrupt();
        worker2.interrupt();
        
        worker1.join();
        worker2.join();
        
        System.out.println("\n" + "=".repeat(70));
        System.out.println("KEY OBSERVATIONS:");
        System.out.println("=".repeat(70));
        System.out.println("✅ Producers submitted tasks → queue.put()");
        System.out.println("✅ Consumers processed tasks → queue.take()");
        System.out.println("✅ No manual synchronization needed!");
        System.out.println("✅ Automatic blocking when queue full/empty");
        System.out.println("✅ Thread-safe operations built-in");
        System.out.println("\n🎯 This is EXACTLY what ThreadPoolExecutor does!");
        System.out.println("   executor.submit(task) → queue.put(task)");
        System.out.println("   Worker threads → queue.take()");
        System.out.println("=".repeat(70));
    }
}

/* SAMPLE OUTPUT:
🏦 PRODUCER-CONSUMER PATTERN WITH BLOCKINGQUEUE
======================================================================
This is EXACTLY how ExecutorService works internally!
======================================================================

📦 Created BlockingQueue with capacity: 3
🔹 Producers will BLOCK if queue is full
🔹 Consumers will BLOCK if queue is empty

⏳ [Worker-1] Waiting for task...
⏳ [Worker-2] Waiting for task...
======================================================================
Starting PRODUCERS...
======================================================================

📥 [PRODUCER-ATM-1] Submitting: ATM-1-TXN-1 [Withdrawal $523.45]
   ✅ Submitted. Queue size: 1
📥 [PRODUCER-ATM-2] Submitting: ATM-2-TXN-1 [Withdrawal $789.12]
   ✅ Submitted. Queue size: 2
🔧 [Worker-1] Processing: ATM-1-TXN-1 [Withdrawal $523.45]
🔧 [Worker-2] Processing: ATM-2-TXN-1 [Withdrawal $789.12]
📥 [PRODUCER-ATM-1] Submitting: ATM-1-TXN-2 [Deposit $345.67]
   ✅ Submitted. Queue size: 1
📥 [PRODUCER-ATM-2] Submitting: ATM-2-TXN-2 [Deposit $456.78]
   ✅ Submitted. Queue size: 2
✅ [Worker-1] Completed: ATM-1-TXN-1 [Withdrawal $523.45]

⏳ [Worker-1] Waiting for task...
🔧 [Worker-1] Processing: ATM-1-TXN-2 [Deposit $345.67]
✅ [Worker-2] Completed: ATM-2-TXN-1 [Withdrawal $789.12]

⏳ [Worker-2] Waiting for task...
🔧 [Worker-2] Processing: ATM-2-TXN-2 [Deposit $456.78]
...
[More transactions processed...]
...
======================================================================
KEY OBSERVATIONS:
======================================================================
✅ Producers submitted tasks → queue.put()
✅ Consumers processed tasks → queue.take()
✅ No manual synchronization needed!
✅ Automatic blocking when queue full/empty
✅ Thread-safe operations built-in

🎯 This is EXACTLY what ThreadPoolExecutor does!
   executor.submit(task) → queue.put(task)
   Worker threads → queue.take()
======================================================================
*/
```

## 🔬 How BlockingQueue Works Internally (ArrayBlockingQueue)---
```java
// SIMPLIFIED INTERNAL IMPLEMENTATION OF ARRAYBLOCKINGQUEUE
// This shows how BlockingQueue works under the hood

import java.util.concurrent.locks.Condition;
import java.util.concurrent.locks.ReentrantLock;

/**
 * Simplified version of ArrayBlockingQueue to understand internals
 * Real implementation is more complex with optimizations
 */
class SimpleBlockingQueue<E> {
    
    // Internal array to store elements
    private final Object[] items;
    
    // Index for next take (read position)
    private int takeIndex = 0;
    
    // Index for next put (write position)
    private int putIndex = 0;
    
    // Number of elements currently in queue
    private int count = 0;
    
    // THE LOCK - ensures thread safety
    private final ReentrantLock lock;
    
    // CONDITION VARIABLES - for blocking/waking threads
    private final Condition notEmpty;  // Signals when queue has items
    private final Condition notFull;   // Signals when queue has space
    
    public SimpleBlockingQueue(int capacity) {
        if (capacity <= 0) {
            throw new IllegalArgumentException();
        }
        
        this.items = new Object[capacity];
        this.lock = new ReentrantLock(true); // Fair lock
        this.notEmpty = lock.newCondition();
        this.notFull = lock.newCondition();
        
        System.out.println("🔧 Created SimpleBlockingQueue:");
        System.out.println("   ├─ Capacity: " + capacity);
        System.out.println("   ├─ Internal array: new Object[" + capacity + "]");
        System.out.println("   ├─ Lock: ReentrantLock");
        System.out.println("   ├─ Condition: notEmpty (for consumers)");
        System.out.println("   └─ Condition: notFull (for producers)\n");
    }
    
    /**
     * BLOCKING PUT - Adds element, blocks if full
     */
    public void put(E element) throws InterruptedException {
        if (element == null) throw new NullPointerException();
        
        System.out.println("📥 [" + Thread.currentThread().getName() + 
                         "] Attempting PUT: " + element);
        
        lock.lock(); // Acquire lock
        System.out.println("   🔒 Lock acquired by " + Thread.currentThread().getName());
        
        try {
            // WAIT while queue is full
            while (count == items.length) {
                System.out.println("   ⚠️  Queue FULL! " + Thread.currentThread().getName() + 
                                 " waiting on notFull condition...");
                notFull.await(); // Release lock and wait
                System.out.println("   ✅ " + Thread.currentThread().getName() + 
                                 " woken up! Retrying...");
            }
            
            // Add element to queue
            enqueue(element);
            System.out.println("   ✅ Element added at index " + 
                             ((putIndex - 1 + items.length) % items.length));
            System.out.println("   📊 Queue size: " + count + "/" + items.length);
            
            // Signal waiting consumers
            notEmpty.signal();
            System.out.println("   📢 Signaled notEmpty (waking up consumers)\n");
            
        } finally {
            lock.unlock(); // Always release lock
            System.out.println("   🔓 Lock released by " + Thread.currentThread().getName());
        }
    }
    
    /**
     * BLOCKING TAKE - Removes element, blocks if empty
     */
    @SuppressWarnings("unchecked")
    public E take() throws InterruptedException {
        System.out.println("📤 [" + Thread.currentThread().getName() + 
                         "] Attempting TAKE");
        
        lock.lock(); // Acquire lock
        System.out.println("   🔒 Lock acquired by " + Thread.currentThread().getName());
        
        try {
            // WAIT while queue is empty
            while (count == 0) {
                System.out.println("   ⚠️  Queue EMPTY! " + Thread.currentThread().getName() + 
                                 " waiting on notEmpty condition...");
                notEmpty.await(); // Release lock and wait
                System.out.println("   ✅ " + Thread.currentThread().getName() + 
                                 " woken up! Retrying...");
            }
            
            // Remove element from queue
            E element = dequeue();
            System.out.println("   ✅ Element removed: " + element);
            System.out.println("   📊 Queue size: " + count + "/" + items.length);
            
            // Signal waiting producers
            notFull.signal();
            System.out.println("   📢 Signaled notFull (waking up producers)\n");
            
            return element;
            
        } finally {
            lock.unlock(); // Always release lock
            System.out.println("   🔓 Lock released by " + Thread.currentThread().getName());
        }
    }
    
    /**
     * Internal method to add element (circular array)
     */
    private void enqueue(E element) {
        items[putIndex] = element;
        if (++putIndex == items.length) {
            putIndex = 0; // Wrap around (circular buffer)
        }
        count++;
    }
    
    /**
     * Internal method to remove element (circular array)
     */
    @SuppressWarnings("unchecked")
    private E dequeue() {
        E element = (E) items[takeIndex];
        items[takeIndex] = null;
        if (++takeIndex == items.length) {
            takeIndex = 0; // Wrap around (circular buffer)
        }
        count--;
        return element;
    }
    
    public int size() {
        lock.lock();
        try {
            return count;
        } finally {
            lock.unlock();
        }
    }
}

// Demo class
public class BlockingQueueInternals {
    public static void main(String[] args) throws InterruptedException {
        System.out.println("🏦 BLOCKINGQUEUE INTERNAL IMPLEMENTATION\n");
        System.out.println("=".repeat(70) + "\n");
        
        SimpleBlockingQueue<String> queue = new SimpleBlockingQueue<>(2);
        
        System.out.println("=".repeat(70));
        System.out.println("SCENARIO: 2 Producers, 1 Consumer, Queue Capacity: 2");
        System.out.println("=".repeat(70) + "\n");
        
        // Consumer thread
        Thread consumer = new Thread(() -> {
            try {
                Thread.sleep(3000); // Wait before consuming
                queue.take();
                Thread.sleep(2000);
                queue.take();
                Thread.sleep(2000);
                queue.take();
            } catch (InterruptedException e) {
                e.printStackTrace();
            }
        }, "Consumer");
        
        // Producer 1
        Thread producer1 = new Thread(() -> {
            try {
                queue.put("Task-1");
                queue.put("Task-2");
            } catch (InterruptedException e) {
                e.printStackTrace();
            }
        }, "Producer-1");
        
        // Producer 2
        Thread producer2 = new Thread(() -> {
            try {
                Thread.sleep(500);
                queue.put("Task-3"); // Will block when queue is full
            } catch (InterruptedException e) {
                e.printStackTrace();
            }
        }, "Producer-2");
        
        consumer.start();
        producer1.start();
        producer2.start();
        
        producer1.join();
        producer2.join();
        consumer.join();
        
        System.out.println("\n" + "=".repeat(70));
        System.out.println("KEY INTERNAL MECHANISMS:");
        System.out.println("=".repeat(70));
        System.out.println("1. ReentrantLock: Ensures only 1 thread modifies queue at a time");
        System.out.println("2. Condition Variables:");
        System.out.println("   • notEmpty: Consumers wait here when queue is empty");
        System.out.println("   • notFull: Producers wait here when queue is full");
        System.out.println("3. await(): Releases lock and puts thread to sleep");
        System.out.println("4. signal(): Wakes up ONE waiting thread");
        System.out.println("5. Circular Array: Efficient memory usage (no shifting)");
        System.out.println("=".repeat(70));
    }
}

/* SAMPLE OUTPUT:
🏦 BLOCKINGQUEUE INTERNAL IMPLEMENTATION

======================================================================

🔧 Created SimpleBlockingQueue:
   ├─ Capacity: 2
   ├─ Internal array: new Object[2]
   ├─ Lock: ReentrantLock
   ├─ Condition: notEmpty (for consumers)
   └─ Condition: notFull (for producers)

======================================================================
SCENARIO: 2 Producers, 1 Consumer, Queue Capacity: 2
======================================================================

📥 [Producer-1] Attempting PUT: Task-1
   🔒 Lock acquired by Producer-1
   ✅ Element added at index 0
   📊 Queue size: 1/2
   📢 Signaled notEmpty (waking up consumers)

   🔓 Lock released by Producer-1
📥 [Producer-1] Attempting PUT: Task-2
   🔒 Lock acquired by Producer-1
   ✅ Element added at index 1
   📊 Queue size: 2/2
   📢 Signaled notEmpty (waking up consumers)

   🔓 Lock released by Producer-1
📥 [Producer-2] Attempting PUT: Task-3
   🔒 Lock acquired by Producer-2
   ⚠️  Queue FULL! Producer-2 waiting on notFull condition...
📤 [Consumer] Attempting TAKE
   🔒 Lock acquired by Consumer
   ✅ Element removed: Task-1
   📊 Queue size: 1/2
   📢 Signaled notFull (waking up producers)

   🔓 Lock released by Consumer
   ✅ Producer-2 woken up! Retrying...
   ✅ Element added at index 0
   📊 Queue size: 2/2
   📢 Signaled notEmpty (waking up consumers)

   🔓 Lock released by Producer-2
...

======================================================================
KEY INTERNAL MECHANISMS:
======================================================================
1. ReentrantLock: Ensures only 1 thread modifies queue at a time
2. Condition Variables:
   • notEmpty: Consumers wait here when queue is empty
   • notFull: Producers wait here when queue is full
3. await(): Releases lock and puts thread to sleep
4. signal(): Wakes up ONE waiting thread
5. Circular Array: Efficient memory usage (no shifting)
======================================================================
*/
```

## 🎯 Types of BlockingQueue in Java---
```java
// TYPES OF BLOCKINGQUEUE IN JAVA

import java.util.concurrent.*;

public class BlockingQueueTypes {
    public static void main(String[] args) throws InterruptedException {
        System.out.println("🏦 TYPES OF BLOCKINGQUEUE IN JAVA\n");
        
        // ==========================================
        // 1. ArrayBlockingQueue
        // ==========================================
        System.out.println("1️⃣  ArrayBlockingQueue (Bounded, Array-based)");
        System.out.println("=".repeat(70));
        
        BlockingQueue<String> arrayQueue = new ArrayBlockingQueue<>(3);
        
        arrayQueue.put("Task-1");
        arrayQueue.put("Task-2");
        arrayQueue.put("Task-3");
        
        System.out.println("✅ Capacity: Fixed (3 elements)");
        System.out.println("✅ Implementation: Circular array");
        System.out.println("✅ Ordering: FIFO (First-In-First-Out)");
        System.out.println("✅ Fairness: Optional (can use fair lock)");
        System.out.println("✅ Use Case: ThreadPoolExecutor with fixed capacity");
        System.out.println("✅ Elements: " + arrayQueue);
        System.out.println();
        
        // ==========================================
        // 2. LinkedBlockingQueue
        // ==========================================
        System.out.println("2️⃣  LinkedBlockingQueue (Optionally Bounded, Node-based)");
        System.out.println("=".repeat(70));
        
        BlockingQueue<String> linkedQueue = new LinkedBlockingQueue<>(5);
        
        linkedQueue.put("Transfer-1");
        linkedQueue.put("Transfer-2");
        linkedQueue.put("Transfer-3");
        
        System.out.println("✅ Capacity: Optional (unbounded by default, Integer.MAX_VALUE)");
        System.out.println("✅ Implementation: Linked nodes");
        System.out.println("✅ Ordering: FIFO");
        System.out.println("✅ Fairness: N/A (uses separate locks for put/take)");
        System.out.println("✅ Performance: Better throughput (separate head/tail locks)");
        System.out.println("✅ Use Case: Executors.newFixedThreadPool() uses this");
        System.out.println("✅ Elements: " + linkedQueue);
        System.out.println();
        
        // ==========================================
        // 3. PriorityBlockingQueue
        // ==========================================
        System.out.println("3️⃣  PriorityBlockingQueue (Unbounded, Heap-based)");
        System.out.println("=".repeat(70));
        
        BlockingQueue<Transaction> priorityQueue = new PriorityBlockingQueue<>();
        
        priorityQueue.put(new Transaction("Low Priority", 3));
        priorityQueue.put(new Transaction("High Priority", 1));
        priorityQueue.put(new Transaction("Medium Priority", 2));
        
        System.out.println("✅ Capacity: Unbounded (grows dynamically)");
        System.out.println("✅ Implementation: Binary heap");
        System.out.println("✅ Ordering: Natural order or Comparator");
        System.out.println("✅ Fairness: N/A");
        System.out.println("✅ Use Case: Task scheduling with priorities");
        System.out.println("✅ Elements (ordered by priority):");
        System.out.println("   - " + priorityQueue.take());
        System.out.println("   - " + priorityQueue.take());
        System.out.println("   - " + priorityQueue.take());
        System.out.println();
        
        // ==========================================
        // 4. DelayQueue
        // ==========================================
        System.out.println("4️⃣  DelayQueue (Unbounded, Delayed elements)");
        System.out.println("=".repeat(70));
        
        DelayQueue<DelayedTransaction> delayQueue = new DelayQueue<>();
        
        long now = System.currentTimeMillis();
        delayQueue.put(new DelayedTransaction("Scheduled-1", now + 1000)); // 1 sec
        delayQueue.put(new DelayedTransaction("Scheduled-2", now + 2000)); // 2 sec
        
        System.out.println("✅ Capacity: Unbounded");
        System.out.println("✅ Implementation: PriorityQueue with delays");
        System.out.println("✅ Ordering: By delay time");
        System.out.println("✅ Behavior: Elements can only be taken after delay expires");
        System.out.println("✅ Use Case: Scheduled task execution, caching with TTL");
        System.out.println();
        
        // ==========================================
        // 5. SynchronousQueue
        // ==========================================
        System.out.println("5️⃣  SynchronousQueue (Zero capacity, Handoff)");
        System.out.println("=".repeat(70));
        
        BlockingQueue<String> syncQueue = new SynchronousQueue<>();
        
        System.out.println("✅ Capacity: 0 (no storage!)");
        System.out.println("✅ Implementation: Direct handoff");
        System.out.println("✅ Behavior: put() blocks until take() is called");
        System.out.println("✅ Fairness: Optional");
        System.out.println("✅ Use Case: Executors.newCachedThreadPool() uses this");
        System.out.println("✅ Example:");
        
        // Producer thread
        new Thread(() -> {
            try {
                System.out.println("   Producer: Putting item (will block)...");
                syncQueue.put("Direct-Handoff");
                System.out.println("   Producer: Item handed off!");
            } catch (InterruptedException e) {
                e.printStackTrace();
            }
        }).start();
        
        Thread.sleep(1000);
        
        // Consumer thread
        new Thread(() -> {
            try {
                System.out.println("   Consumer: Taking item...");
                String item = syncQueue.take();
                System.out.println("   Consumer: Received " + item);
            } catch (InterruptedException e) {
                e.printStackTrace();
            }
        }).start();
        
        Thread.sleep(2000);
        System.out.println();
        
        // ==========================================
        // 6. LinkedTransferQueue
        // ==========================================
        System.out.println("6️⃣  LinkedTransferQueue (Unbounded, Transfer)");
        System.out.println("=".repeat(70));
        
        TransferQueue<String> transferQueue = new LinkedTransferQueue<>();
        
        System.out.println("✅ Capacity: Unbounded");
        System.out.println("✅ Implementation: CAS-based linked nodes");
        System.out.println("✅ Special: Has transfer() method (waits for consumer)");
        System.out.println("✅ Ordering: FIFO");
        System.out.println("✅ Use Case: When you need transfer semantics");
        System.out.println();
        
        // Summary Table
        System.out.println("=".repeat(70));
        System.out.println("SUMMARY TABLE:");
        System.out.println("=".repeat(70));
        System.out.println("┌───────────────────────┬──────────┬─────────────┬────────────┐");
        System.out.println("│ Type                  │ Capacity │ Ordering    │ Use Case   │");
        System.out.println("├───────────────────────┼──────────┼─────────────┼────────────┤");
        System.out.println("│ ArrayBlockingQueue    │ Bounded  │ FIFO        │ Fixed pool │");
        System.out.println("│ LinkedBlockingQueue   │ Optional │ FIFO        │ Most pools │");
        System.out.println("│ PriorityBlockingQueue │ Unbounded│ Priority    │ Scheduling │");
        System.out.println("│ DelayQueue            │ Unbounded│ Delay       │ Scheduled  │");
        System.out.println("│ SynchronousQueue      │ 0        │ Direct      │ Cached pool│");
        System.out.println("│ LinkedTransferQueue   │ Unbounded│ FIFO        │ Transfer   │");
        System.out.println("└───────────────────────┴──────────┴─────────────┴────────────┘");
        System.out.println();
        
        System.out.println("🎯 Executor Framework uses:");
        System.out.println("   • FixedThreadPool → LinkedBlockingQueue");
        System.out.println("   • CachedThreadPool → SynchronousQueue");
        System.out.println("   • ScheduledThreadPool → DelayedWorkQueue");
        System.out.println("=".repeat(70));
    }
}

// Helper class for PriorityBlockingQueue
class Transaction implements Comparable<Transaction> {
    String name;
    int priority;
    
    public Transaction(String name, int priority) {
        this.name = name;
        this.priority = priority;
    }
    
    @Override
    public int compareTo(Transaction other) {
        return Integer.compare(this.priority, other.priority);
    }
    
    @Override
    public String toString() {
        return name + " (Priority: " + priority + ")";
    }
}

// Helper class for DelayQueue
class DelayedTransaction implements Delayed {
    String name;
    long executeTime;
    
    public DelayedTransaction(String name, long executeTime) {
        this.name = name;
        this.executeTime = executeTime;
    }
    
    @Override
    public long getDelay(TimeUnit unit) {
        long diff = executeTime - System.currentTimeMillis();
        return unit.convert(diff, TimeUnit.MILLISECONDS);
    }
    
    @Override
    public int compareTo(Delayed other) {
        return Long.compare(this.executeTime, ((DelayedTransaction) other).executeTime);
    }
}

/* OUTPUT:
🏦 TYPES OF BLOCKINGQUEUE IN JAVA

1️⃣  ArrayBlockingQueue (Bounded, Array-based)
======================================================================
✅ Capacity: Fixed (3 elements)
✅ Implementation: Circular array
✅ Ordering: FIFO (First-In-First-Out)
✅ Fairness: Optional (can use fair lock)
✅ Use Case: ThreadPoolExecutor with fixed capacity
✅ Elements: [Task-1, Task-2, Task-3]

2️⃣  LinkedBlockingQueue (Optionally Bounded, Node-based)
======================================================================
✅ Capacity: Optional (unbounded by default, Integer.MAX_VALUE)
✅ Implementation: Linked nodes
✅ Ordering: FIFO
✅ Fairness: N/A (uses separate locks for put/take)
✅ Performance: Better throughput (separate head/tail locks)
✅ Use Case: Executors.newFixedThreadPool() uses this
✅ Elements: [Transfer-1, Transfer-2, Transfer-3]

3️⃣  PriorityBlockingQueue (Unbounded, Heap-based)
======================================================================
✅ Capacity: Unbounded (grows dynamically)
✅ Implementation: Binary heap
✅ Ordering: Natural order or Comparator
✅ Fairness: N/A
✅ Use Case: Task scheduling with priorities
✅ Elements (ordered by priority):
   - High Priority (Priority: 1)
   - Medium Priority (Priority: 2)
   - Low Priority (Priority: 3)

4️⃣  DelayQueue (Unbounded, Delayed elements)
======================================================================
✅ Capacity: Unbounded
✅ Implementation: PriorityQueue with delays
✅ Ordering: By delay time
✅ Behavior: Elements can only be taken after delay expires
✅ Use Case: Scheduled task execution, caching with TTL

5️⃣  SynchronousQueue (Zero capacity, Handoff)
======================================================================
✅ Capacity: 0 (no storage!)
✅ Implementation: Direct handoff
✅ Behavior: put() blocks until take() is called
✅ Fairness: Optional
✅ Use Case: Executors.newCachedThreadPool() uses this
✅ Example:
   Producer: Putting item (will block)...
   Consumer: Taking item...
   Consumer: Received Direct-Handoff
   Producer: Item handed off!

6️⃣  LinkedTransferQueue (Unbounded, Transfer)
======================================================================
✅ Capacity: Unbounded
✅ Implementation: CAS-based linked nodes
✅ Special: Has transfer() method (waits for consumer)
✅ Ordering: FIFO
✅ Use Case: When you need transfer semantics

======================================================================
SUMMARY TABLE:
======================================================================
┌───────────────────────┬──────────┬─────────────┬────────────┐
│ Type                  │ Capacity │ Ordering    │ Use Case   │
├───────────────────────┼──────────┼─────────────┼────────────┤
│ ArrayBlockingQueue    │ Bounded  │ FIFO        │ Fixed pool │
│ LinkedBlockingQueue   │ Optional │ FIFO        │ Most pools │
│ PriorityBlockingQueue │ Unbounded│ Priority    │ Scheduling │
│ DelayQueue            │ Unbounded│ Delay       │ Scheduled  │
│ SynchronousQueue      │ 0        │ Direct      │ Cached pool│
│ LinkedTransferQueue   │ Unbounded│ FIFO        │ Transfer   │
└───────────────────────┴──────────┴─────────────┴────────────┘

🎯 Executor Framework uses:
   • FixedThreadPool → LinkedBlockingQueue
   • CachedThreadPool → SynchronousQueue
   • ScheduledThreadPool → DelayedWorkQueue
======================================================================
*/
```

## 🎯 Complete Example: How ThreadPoolExecutor Uses BlockingQueue---
```java
// HOW THREADPOOLEXECUTOR USES BLOCKINGQUEUE

import java.util.concurrent.*;

public class ExecutorBlockingQueueDemo {
    public static void main(String[] args) throws InterruptedException {
        System.out.println("🏦 EXECUTOR FRAMEWORK WITH BLOCKINGQUEUE\n");
        System.out.println("=".repeat(70));
        
        // Create custom ThreadPoolExecutor with visible BlockingQueue
        BlockingQueue<Runnable> taskQueue = new ArrayBlockingQueue<>(3);
        
        ThreadPoolExecutor executor = new ThreadPoolExecutor(
            2,                      // Core pool size: 2 threads
            4,                      // Max pool size: 4 threads
            60L,                    // Keep-alive time
            TimeUnit.SECONDS,       // Time unit
            taskQueue,              // THE BLOCKINGQUEUE!
            new ThreadPoolExecutor.CallerRunsPolicy() // Rejection policy
        );
        
        System.out.println("Created ThreadPoolExecutor:");
        System.out.println("  ├─ Core threads: 2");
        System.out.println("  ├─ Max threads: 4");
        System.out.println("  ├─ Queue: ArrayBlockingQueue (capacity: 3)");
        System.out.println("  └─ Rejection policy: CallerRunsPolicy");
        System.out.println("=".repeat(70) + "\n");
        
        // Monitor thread to show queue state
        Thread monitor = new Thread(() -> {
            while (!Thread.currentThread().isInterrupted()) {
                try {
                    System.out.println("📊 [Monitor] Active threads: " + 
                                     executor.getActiveCount() + 
                                     " | Queue size: " + taskQueue.size() + 
                                     " | Pool size: " + executor.getPoolSize());
                    Thread.sleep(500);
                } catch (InterruptedException e) {
                    break;
                }
            }
        });
        monitor.start();
        
        // Submit 10 tasks
        System.out.println("Submitting 10 banking transactions...\n");
        
        for (int i = 1; i <= 10; i++) {
            final int taskId = i;
            
            System.out.println("➡️  Submitting Task-" + taskId);
            
            executor.submit(() -> {
                System.out.println("   🔧 [" + Thread.currentThread().getName() + 
                                 "] Started Task-" + taskId);
                try {
                    Thread.sleep(2000); // Simulate work
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
                System.out.println("   ✅ [" + Thread.currentThread().getName() + 
                                 "] Completed Task-" + taskId);
            });
            
            Thread.sleep(200); // Small delay between submissions
        }
        
        System.out.println("\n" + "=".repeat(70));
        System.out.println("All tasks submitted. Waiting for completion...");
        System.out.println("=".repeat(70) + "\n");
        
        // Shutdown and wait
        executor.shutdown();
        executor.awaitTermination(30, TimeUnit.SECONDS);
        
        monitor.interrupt();
        monitor.join();
        
        System.out.println("\n" + "=".repeat(70));
        System.out.println("HOW IT WORKED:");
        System.out.println("=".repeat(70));
        System.out.println("1. Tasks 1-2: Immediately picked up by core threads");
        System.out.println("2. Tasks 3-5: Queued in BlockingQueue (capacity: 3)");
        System.out.println("3. Tasks 6-7: Created new threads (up to max: 4)");
        System.out.println("4. Tasks 8-10: Handled by rejection policy");
        System.out.println("\n✅ BlockingQueue acts as buffer between submitter and workers!");
        System.out.println("=".repeat(70));
        
        // Demonstrate different queue types
        demonstrateQueueTypes();
    }
    
    private static void demonstrateQueueTypes() throws InterruptedException {
        System.out.println("\n" + "=".repeat(70));
        System.out.println("DIFFERENT EXECUTOR TYPES USE DIFFERENT QUEUES:");
        System.out.println("=".repeat(70) + "\n");
        
        // 1. FixedThreadPool - LinkedBlockingQueue
        System.out.println("1️⃣  Executors.newFixedThreadPool(2)");
        ExecutorService fixedPool = Executors.newFixedThreadPool(2);
        System.out.println("   → Uses LinkedBlockingQueue (unbounded)");
        System.out.println("   → Core threads: 2, Max threads: 2");
        System.out.println("   → Queue grows infinitely if needed\n");
        
        // 2. CachedThreadPool - SynchronousQueue
        System.out.println("2️⃣  Executors.newCachedThreadPool()");
        ExecutorService cachedPool = Executors.newCachedThreadPool();
        System.out.println("   → Uses SynchronousQueue (no capacity!)");
        System.out.println("   → Core threads: 0, Max threads: Integer.MAX_VALUE");
        System.out.println("   → Creates new thread for each task if no idle thread\n");
        
        // 3. ScheduledThreadPool - DelayedWorkQueue
        System.out.println("3️⃣  Executors.newScheduledThreadPool(2)");
        ScheduledExecutorService scheduledPool = Executors.newScheduledThreadPool(2);
        System.out.println("   → Uses DelayedWorkQueue (priority queue)");
        System.out.println("   → Executes tasks after delay or periodically");
        System.out.println("   → Orders tasks by execution time\n");
        
        // 4. SingleThreadExecutor - LinkedBlockingQueue
        System.out.println("4️⃣  Executors.newSingleThreadExecutor()");
        ExecutorService singlePool = Executors.newSingleThreadExecutor();
        System.out.println("   → Uses LinkedBlockingQueue (unbounded)");
        System.out.println("   → Core threads: 1, Max threads: 1");
        System.out.println("   → Tasks execute sequentially\n");
        
        // Cleanup
        fixedPool.shutdown();
        cachedPool.shutdown();
        scheduledPool.shutdown();
        singlePool.shutdown();
        
        System.out.println("=".repeat(70));
        System.out.println("KEY INSIGHT: Different queue types = different behavior!");
        System.out.println("=".repeat(70));
    }
}

/* SAMPLE OUTPUT:
🏦 EXECUTOR FRAMEWORK WITH BLOCKINGQUEUE

======================================================================
Created ThreadPoolExecutor:
  ├─ Core threads: 2
  ├─ Max threads: 4
  ├─ Queue: ArrayBlockingQueue (capacity: 3)
  └─ Rejection policy: CallerRunsPolicy
======================================================================

Submitting 10 banking transactions...

➡️  Submitting Task-1
📊 [Monitor] Active threads: 1 | Queue size: 0 | Pool size: 1
   🔧 [pool-1-thread-1] Started Task-1
➡️  Submitting Task-2
   🔧 [pool-1-thread-2] Started Task-2
📊 [Monitor] Active threads: 2 | Queue size: 0 | Pool size: 2
➡️  Submitting Task-3
📊 [Monitor] Active threads: 2 | Queue size: 1 | Pool size: 2
➡️  Submitting Task-4
📊 [Monitor] Active threads: 2 | Queue size: 2 | Pool size: 2
➡️  Submitting Task-5
📊 [Monitor] Active threads: 2 | Queue size: 3 | Pool size: 2
➡️  Submitting Task-6
   🔧 [pool-1-thread-3] Started Task-6
📊 [Monitor] Active threads: 3 | Queue size: 3 | Pool size: 3
➡️  Submitting Task-7
   🔧 [pool-1-thread-4] Started Task-7
📊 [Monitor] Active threads: 4 | Queue size: 3 | Pool size: 4
➡️  Submitting Task-8
   🔧 [main] Started Task-8  ← Rejection policy: CallerRunsPolicy
➡️  Submitting Task-9
➡️  Submitting Task-10
   ✅ [pool-1-thread-1] Completed Task-1
   🔧 [pool-1-thread-1] Started Task-3
...

======================================================================
HOW IT WORKED:
======================================================================
1. Tasks 1-2: Immediately picked up by core threads
2. Tasks 3-5: Queued in BlockingQueue (capacity: 3)
3. Tasks 6-7: Created new threads (up to max: 4)
4. Tasks 8-10: Handled by rejection policy

✅ BlockingQueue acts as buffer between submitter and workers!
======================================================================
*/
```

## 📚 Complete Summary

### Why Executor Uses BlockingQueue?

1. **Automatic Synchronization** - No manual wait/notify needed
2. **Thread-Safe** - Multiple producers and consumers can work safely
3. **Blocking Behavior** - Workers wait when queue is empty (efficient)
4. **Backpressure** - Producers block when queue is full (prevents overload)
5. **Clean Code** - Simpler than manual synchronization

### Internal Working (ArrayBlockingQueue):

```
┌─────────────────────────────────────┐
│    ArrayBlockingQueue Internals     │
├─────────────────────────────────────┤
│ 1. Object[] items (circular array)  │
│ 2. ReentrantLock lock               │
│ 3. Condition notEmpty               │
│ 4. Condition notFull                │
│ 5. int takeIndex, putIndex, count   │
└─────────────────────────────────────┘

put():
  1. Acquire lock
  2. While full → await(notFull)
  3. Add element to array
  4. signal(notEmpty)
  5. Release lock

take():
  1. Acquire lock
  2. While empty → await(notEmpty)
  3. Remove element from array
  4. signal(notFull)
  5. Release lock
```

### Key Methods:

|Method|Blocking?|Throws Exception?|Returns|
|---|---|---|---|
|**put(e)**|✅ Yes|Yes|void|
|**take()**|✅ Yes|Yes|E|
|**offer(e)**|❌ No|No|boolean|
|**poll()**|❌ No|No|E or null|
|**offer(e, time, unit)**|⏱️ Timeout|Yes|boolean|
|**poll(time, unit)**|⏱️ Timeout|Yes|E or null|

---

## 🚀 What's Next?

Now that you understand BlockingQueue, you're ready for:

**Topic 19: Executor Framework** (Full coverage)

- ThreadPoolExecutor in detail
- Different executor types
- Task submission patterns
- Shutdown procedures

**Topic 14: Semaphore** (Another concurrency utility)

- How it works
- Use cases
- Internal implementation

**Or would you like to:**

- Continue with the original plan (Topic 3: Thread Lifecycle)?
- Jump to Topic 5: Java Memory Model (JMM)?
- See more BlockingQueue examples?

Let me know where you'd like to go next! 😊