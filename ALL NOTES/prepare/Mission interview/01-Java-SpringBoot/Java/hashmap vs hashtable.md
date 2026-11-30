---
notion_page_id: 3f5db6aa-17a8-817a-9b7c-d5421f267786
---

When comparing `HashMap` and `Hashtable` in Java, `HashMap` is generally faster. Here are the key reasons why:

### 1. **Synchronization**:
- **HashMap**: Not synchronized, meaning it is not thread-safe. Because it doesn't incur the overhead of synchronization, operations are faster in a single-threaded context.
- **Hashtable**: Synchronized, meaning all methods are thread-safe. The synchronization overhead makes operations slower compared to `HashMap`.

### 2. **Concurrent Access**:
- **HashMap**: Designed for non-concurrent use. If thread safety is needed, external synchronization (e.g., `Collections.synchronizedMap`) or using `ConcurrentHashMap` is recommended.
- **Hashtable**: Synchronized methods result in additional overhead, reducing performance in multi-threaded access due to the global lock on methods.

### 3. **Performance**:
- **HashMap**: Better performance due to lack of synchronization. Allows `null` keys and values.
- **Hashtable**: Slower due to synchronization overhead. Does not allow `null` keys or values.

### Example: Performance Benchmark

Here is a simple benchmark to illustrate the difference in performance between `HashMap` and `Hashtable`:

```java
import java.util.HashMap;
import java.util.Hashtable;
import java.util.Map;

public class MapBenchmark {
    private static final int ITERATIONS = 1000000;

    public static void main(String[] args) {
        // Benchmark HashMap
        Map<Integer, Integer> hashMap = new HashMap<>();
        long startTime = System.nanoTime();
        for (int i = 0; i < ITERATIONS; i++) {
            hashMap.put(i, i);
        }
        long endTime = System.nanoTime();
        System.out.println("HashMap put: " + (endTime - startTime) + " ns");

        startTime = System.nanoTime();
        for (int i = 0; i < ITERATIONS; i++) {
            hashMap.get(i);
        }
        endTime = System.nanoTime();
        System.out.println("HashMap get: " + (endTime - startTime) + " ns");

        // Benchmark Hashtable
        Map<Integer, Integer> hashtable = new Hashtable<>();
        startTime = System.nanoTime();
        for (int i = 0; i < ITERATIONS; i++) {
            hashtable.put(i, i);
        }
        endTime = System.nanoTime();
        System.out.println("Hashtable put: " + (endTime - startTime) + " ns");

        startTime = System.nanoTime();
        for (int i = 0; i < ITERATIONS; i++) {
            hashtable.get(i);
        }
        endTime = System.nanoTime();
        System.out.println("Hashtable get: " + (endTime - startTime) + " ns");
    }
}
```

### Expected Results:
- **HashMap put**: Typically much faster due to no synchronization overhead.
- **HashMap get**: Also faster for the same reason.
- **Hashtable put**: Slower because each operation is synchronized.
- **Hashtable get**: Slower due to synchronization.

### Summary:

- **HashMap**: Faster in single-threaded contexts due to no synchronization overhead. Not thread-safe.
- **Hashtable**: Slower due to synchronization overhead. Thread-safe by default.

In most cases, `HashMap` is preferred over `Hashtable` for performance reasons, and `ConcurrentHashMap` should be used if thread safety is required in concurrent applications.