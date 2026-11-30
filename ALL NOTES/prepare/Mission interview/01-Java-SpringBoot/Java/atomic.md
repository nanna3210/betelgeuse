---
notion_page_id: 3f5db6aa-17a8-8106-af76-d8be0437beaa
---
What Are Atomic Operations in Java?

- Atomic means something that happens all at once, without being interrupted. In Java, this is important when multiple threads (parts of a program running at the same time) try to change the same data.
- Normally, if two threads update a number at the same time, it can cause errors (e.g., one update gets lost). Atomic operations prevent this by ensuring the update is done in one step.
How It Works in Java

- Java provides special classes in the java.util.concurrent.atomic package (e.g., AtomicInteger, AtomicLong).
- These classes have methods that update values safely, even with many threads.
- Example: Imagine a counter that multiple people (threads) are updating:
    - Without atomic: One thread might overwrite another's change.
    - With atomic: Each update is guaranteed to happen fully before the next one starts.
```java

import java.util.concurrent.atomic.AtomicInteger;

public class Example {
    public static void main(String[] args) {
        AtomicInteger counter = new AtomicInteger(0); // Starts at 0
        counter.incrementAndGet(); // Safely adds 1, now 1
        System.out.println(counter.get()); // Prints 1
    }
}

```
- incrementAndGet() is an atomic operation—it adds 1 and gets the new value in one step, so no thread can interfere.

Why It’s Useful

- Used for things like counting visitors on a website or tracking tasks in a multi-threaded app.
- Faster than using locks (synchronized) for simple updates.