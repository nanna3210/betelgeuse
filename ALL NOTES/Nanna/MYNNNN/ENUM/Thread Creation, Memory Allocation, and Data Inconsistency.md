# Thread Creation, Memory Allocation, and Data Inconsistency

Let me break this down with code examples, memory diagrams, and visual explanations of how data inconsistency can occur in multi-threaded environments.

## 1. Creating a Thread with Runnable

Here's a complete example of thread creation with memory allocation details:

```java
public class ThreadExample {
    public static void main(String[] args) {
        // Runnable object created in heap
        Runnable task = new Runnable() {
            @Override
            public void run() {
                // Local variables go on thread's stack
                int localCounter = 0;
                for (int i = 0; i < 5; i++) {
                    localCounter++;
                    System.out.println(Thread.currentThread().getName() + 
                                      ": " + localCounter);
                }
            }
        };

        // Thread object created in heap
        Thread workerThread = new Thread(task, "WorkerThread");
        
        // Start the thread (creates new stack)
        workerThread.start();

        // Main thread continues execution
        for (int i = 0; i < 5; i++) {
            System.out.println(Thread.currentThread().getName() + 
                              ": " + i);
        }
    }
}
```

## 2. Memory Allocation Visualization

```
Memory Layout During Execution:

+-----------------------+
|       Heap Memory     |
+-----------------------+
| Runnable task object  | <──┐
| Thread workerThread   |    │
| (references task)     | ───┘
+-----------------------+
           ↑
           │
+-----------------------+
|    Stack Memory       |
+-----------------------+ 
| Main Thread Stack     |
| - args reference      |
| - task reference      |
| - workerThread ref    |
| - local i variable    |
+-----------------------+
           │
           ↓
+-----------------------+
| Worker Thread Stack   |
| - localCounter var    |
| - local i variable    |
+-----------------------+
```

## 3. Data Inconsistency Example

Here's an example showing how data inconsistency can occur when multiple threads access shared data:

```java
public class DataInconsistencyDemo {
    private static int sharedCounter = 0; // Shared variable in heap

    public static void main(String[] args) throws InterruptedException {
        Runnable incrementTask = () -> {
            for (int i = 0; i < 10000; i++) {
                sharedCounter++; // Race condition here
            }
        };

        Thread t1 = new Thread(incrementTask, "Thread-1");
        Thread t2 = new Thread(incrementTask, "Thread-2");

        t1.start();
        t2.start();

        t1.join();
        t2.join();

        System.out.println("Final counter value: " + sharedCounter);
        // Expected: 20000, but often less due to race conditions
    }
}
```

## 4. Visual Explanation of Data Inconsistency

Let's visualize how `sharedCounter++` can lead to inconsistency:

```
Timeline:       Thread 1                     Thread 2
---------------------------------------------------------
Time 1:         Read sharedCounter (value=0)
Time 2:         Increment to 1
Time 3:                             Read sharedCounter (value=0)
Time 4:         Write back 1
Time 5:                             Increment to 1
Time 6:                             Write back 1
                
Final value: 1 (but should be 2 after two increments)
```

## 5. Memory Interaction Details

1. **Heap Allocation**:
   - All objects (Runnable, Thread, shared variables) are allocated in heap
   - Shared by all threads

2. **Stack Allocation**:
   - Each thread gets its own stack
   - Contains method calls, local primitives, object references
   - Thread-specific and not shared

3. **Problem Scenario**:
   - Both threads read `sharedCounter` from heap to their CPU registers/cache
   - Both increment their local copy
   - Both write back to heap
   - Last write wins, losing one increment

## 6. Fixing the Inconsistency

Solutions include:
```java
// Option 1: Synchronized block
synchronized (DataInconsistencyDemo.class) {
    sharedCounter++;
}

// Option 2: AtomicInteger (best solution)
private static AtomicInteger sharedCounter = new AtomicInteger(0);
sharedCounter.incrementAndGet();

// Option 3: Volatile (not sufficient for ++ operation)
private static volatile int sharedCounter = 0;
// Still needs synchronization for compound operations
```

## Key Takeaways

1. **Heap**: Contains shared objects (visible to all threads)
2. **Stack**: Contains thread-local data (primitives, references)
3. **Inconsistency Occurs When**:
   - Multiple threads read-modify-write shared data
   - Operations aren't atomic
   - Changes aren't immediately visible to other threads

The inconsistency happens because the operation `sharedCounter++` is actually three operations:
1. Read current value
2. Increment value
3. Write new value

Without proper synchronization, these operations can interleave between threads.