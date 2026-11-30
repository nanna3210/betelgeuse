---
notion_page_id: 3f5db6aa-17a8-81af-b7fd-c158d8ba7113
---
Five years of experience is the "sweet spot" where interviewers stop asking you to reverse a string and start asking how you’d handle **concurrency, system design patterns, and memory efficiency**.

To make this manageable, I’ve categorized these into the core pillars a Senior Java Dev is expected to master.

---

## 1. Multi-threading & Concurrency (The Bread & Butter)

1. Implement a **Bounded Blocking Queue** from scratch without using `java.util.concurrent`.
    
2. Solve the **Producer-Consumer** problem using `Wait/Notify` vs. `Lock/Condition`.
    
3. Create a custom **Thread Pool Executor**.
    
4. Implement a **Thread-Safe Singleton** (Double-checked locking vs. Enum).
    
5. Use `CompletableFuture` to fetch data from three microservices and merge them.
    
6. Write a program to detect a **Deadlock** programmatically.
    
7. Implement a **ReadWriteLock** from scratch.
    
8. Use `CountDownLatch` to coordinate a multi-stage data processing pipeline.
    
9. Solve the **Dining Philosophers** problem.
    
10. Explain and implement a **Fork/Join** task for recursive sum.
    
11. Design a rate limiter using the **Token Bucket** algorithm.
    
12. Demonstrate the difference between `synchronized` block and `ReentrantLock`.
    
13. Implement a **thread-safe LRU Cache** (using `ConcurrentHashMap` and `ConcurrentLinkedQueue`).
    
14. How do you handle `InterruptedException` properly?
    
15. Create a sequence generator that guarantees uniqueness in a distributed-like environment.
    

## 2. Java 8+ Functional Programming & Streams

16. Find the **second highest salary** in a list of Employees using Streams.
    
17. Group a list of objects by a field and count occurrences (e.g., `groupingBy`).
    
18. Flatten a nested list of lists using `flatMap`.
    
19. Convert a List of objects into a Map with error handling for duplicate keys.
    
20. Find the **first non-repeating character** in a string using Streams.
    
21. Partition a list into "even" and "odd" using `Collectors.partitioningBy`.
    
22. Calculate the average age of a filtered list of users.
    
23. Custom Collector: Implement a collector that calculates the product of integers.
    
24. Find the longest string in a list using `reduce`.
    
25. Parallel Streams: When does it actually slow down performance? (Coding demo).
    

## 3. Data Structures (The "Senior" Version)

26. **Invert a Binary Tree** (The classic).
    
27. Check if a Binary Tree is a **Binary Search Tree (BST)**.
    
28. Implement a **Trie (Prefix Tree)** for an autocomplete feature.
    
29. Reverse a Linked List (Iterative and Recursive).
    
30. Find the **Lowest Common Ancestor** in a BST.
    
31. Implement a **Min-Heap**.
    
32. Detect and remove a loop in a Linked List.
    
33. Merge $K$ sorted lists.
    
34. Find the "K-th" largest element in an array (using QuickSelect).
    
35. Implement a **Circular Buffer**.
    
36. Check for balanced parentheses in an expression.
    
37. Implement a **Stack using Queues** (and vice versa).
    
38. Serialize and Deserialize a Binary Tree.
    
39. Find the shortest path in a graph (Dijkstra’s).
    
40. Implement a **Directed Acyclic Graph (DAG)** to detect dependencies.
    

## 4. Algorithms & Logic

41. **Longest Substring Without Repeating Characters.**
    
42. Trapping Rain Water problem.
    
43. **3Sum Problem:** Find all unique triplets that sum to zero.
    
44. Search in a rotated sorted array.
    
45. Find the **Median of Two Sorted Arrays**.
    
46. Edit Distance (Dynamic Programming).
    
47. **Coin Change Problem:** Minimum coins needed for a total.
    
48. Longest Palindromic Substring.
    
49. Word Break Problem.
    
50. Maximum Subarray Sum (Kadane’s Algorithm).
    
51. Implement **Binary Search** for a range.
    
52. Next Permutation algorithm.
    
53. Spiral Matrix traversal.
    
54. **Gas Station Problem:** Can you complete the circuit?
    
55. Climbing Stairs (DP).
    

## 5. System Design & Design Patterns (Code-Heavy)

56. Implement the **Strategy Pattern** for a payment gateway.
    
57. Create an **Observer Pattern** for a stock market ticker.
    
58. Design a **Decorator** for a coffee shop ordering system.
    
59. Implement a **Factory Pattern** for UI components (Windows vs Mac).
    
60. **Proxy Pattern:** Implement a lazy-loading image viewer.
    
61. Build a **Chain of Responsibility** for a logging framework.
    
62. **Adapter Pattern:** Connect a legacy XML service to a JSON UI.
    
63. Design a **Vending Machine** (State Pattern).
    
64. Design a **Parking Lot** with different vehicle types.
    
65. Implement a basic **In-Memory Database** (CRUD + Indexing).
    

## 6. Spring Boot & Microservices Scenarios

66. Write a **Custom Annotation** and its `Aspect` (AOP) for logging execution time.
    
67. Implement a **Global Exception Handler** using `@ControllerAdvice`.
    
68. Write a **Custom Validator** for a DTO.
    
69. Implement **Idempotency** in a POST API.
    
70. Configure a **Circuit Breaker** using Resilience4j (mocked).
    
71. Design a **Saga Pattern** workflow for an Order/Payment system.
    
72. Implement a **Health Check** endpoint from scratch.
    
73. Write a Spring Security filter for **JWT Validation**.
    
74. Implement **Database Sharding** logic at the application level.
    
75. Create a **Batch Job** using Spring Batch to process 1M records.
    

## 7. Database & Persistence (JPA/Hibernate)

76. Handle **Optimistic Locking** using `@Version`.
    
77. Demonstrate the **N+1 Query Problem** and its fix (`EntityGraph`/`JOIN FETCH`).
    
78. Implement a many-to-many relationship with an extra column in the join table.
    
79. Write a **Criteria API** query for dynamic searching.
    
80. Set up a **Soft Delete** mechanism using `@SQLDelete`.
    

## 8. Testing & Quality

81. Write a **Mockito** test for a service with static method dependencies.
    
82. Use **ArgumentCaptor** to verify method arguments.
    
83. Write an **Integration Test** using Testcontainers.
    
84. Mock a REST client call using **WireMock**.
    
85. Write a benchmark test using **JMH** (Java Microbenchmark Harness).
    

## 9. JVM Internals & Memory

86. Write a program that intentionally throws an `OutOfMemoryError` (Heap vs. Metaspace).
    
87. Create a **Memory Leak** using a static Map.
    
88. Identify and fix a **Slow Query** simulated in code.
    
89. Demonstrate the difference between **Strong, Soft, and Weak references**.
    
90. Analyze a **Heap Dump** (Conceptual coding: how to trigger it).
    

## 10. Real-World Engineering Problems

91. Build a **Rate Limiter** middleware.
    
92. Write a **Log Parser** that extracts errors from a 10GB file efficiently.
    
93. Implement a **Message Retry Mechanism** with exponential backoff.
    
94. Design an **Event Bus** within a single JVM.
    
95. Create a **Deep Copy** of a complex object without using `Cloneable`.
    
96. Implement **URL Shortener** logic (Base62 encoding).
    
97. Design a **Leaderboard** using Redis-like data structures (Sorted Sets).
    
98. Write a **File Uploader** that handles chunks to save memory.
    
99. Implement a **TTL (Time To Live) Cache**.
    
100. Build a **Dependency Injection** container (simplified version of Spring IoC).
    

---

### Which area should we dive into first?

If you're prepping for an interview soon, I can provide the **ideal solution and explanation** for any of these. Would you like me to code out the **Bounded Blocking Queue** or perhaps a **Spring AOP Custom Annotation**?