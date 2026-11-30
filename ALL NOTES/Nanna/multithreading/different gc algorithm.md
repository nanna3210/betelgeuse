---
notion_page_id: 3f5db6aa-17a8-81f7-9340-ed235402dc9e
---
**Here’s the evolution of default Garbage Collectors in Java: Java 8 used Parallel GC, Java 11 and Java 17 switched to G1 GC, and Java 21 continues with G1 GC as the default, while offering advanced options like ZGC and Shenandoah for ultra-low latency needs.**

---

## 📊 Default Garbage Collectors by Java Version

|Java Version|Default GC|Key Characteristics|
|---|---|---|
|**Java 8**|**Parallel GC (Throughput Collector)**|Multi-threaded young generation collection, Serial Old for tenured generation. Focused on maximizing throughput. [javaspring.net](https://www.javaspring.net/blog/default-garbage-collector-for-java-8/) [Delft Stack](https://www.delftstack.com/howto/java/default-garbage-collector-java-8/) [Stack Overflow](https://stackoverflow.com/questions/33206313/default-garbage-collector-for-java-8)|
|**Java 11**|**G1 GC (Garbage-First)**|Heap divided into regions, collects garbage incrementally. Balances throughput with predictable pause times. [docs.oracle.com](https://docs.oracle.com/en/java/javase/11/gctuning/available-collectors.html) [docs.oracle.com](https://docs.oracle.com/en/java/javase/11/gctuning/introduction-garbage-collection-tuning.html)|
|**Java 17**|**G1 GC**|Default collector, designed for large heaps and multiprocessor systems. Provides shorter, more predictable pauses. [docs.oracle.com](https://docs.oracle.com/en/java/javase/17/gctuning/available-collectors.html) [docs.oracle.com](https://docs.oracle.com/en/java/javase/17/gctuning/ergonomics.html) [LinkedIn](https://www.linkedin.com/posts/amitesh-kumar-ray_java17-performance-jvm-activity-7362358377106059264-8qtR)|
|**Java 21**|**G1 GC**|Still the default, but ZGC (Generational ZGC) and Shenandoah are available for ultra-low latency and massive heap sizes. [docs.oracle.com](https://docs.oracle.com/en/java/javase/21/gctuning/garbage-first-g1-garbage-collector1.html) [docs.oracle.com](https://docs.oracle.com/en/java/javase/21/gctuning/available-collectors.html) [docs.oracle.com](https://docs.oracle.com/en/java/javase/21/gctuning/z-garbage-collector.html)|

---

## 🔑 Why the Defaults Changed

- **Java 8 → Parallel GC**: At the time, throughput was prioritized over pause times. Parallel GC worked well for batch jobs and compute-heavy workloads.
- **Java 9 onward → G1 GC**: Applications demanded more predictable pause times (especially interactive systems). G1 became the default because it balances throughput with latency.
- **Java 11 & 17 → G1 GC**: Reinforced as the standard default, but ZGC introduced as an experimental option for huge heaps and ultra-low latency.
- **Java 21 → G1 GC (default)**: G1 remains the safe default, but ZGC and Shenandoah are now production-ready, giving developers flexibility for specialized workloads.

---

## ⚙️ Practical Implications for Real Projects

- **Java 8 apps**: If you’re running legacy systems, expect Parallel GC unless explicitly configured. Good for batch processing, but pause times can be long.
- **Java 11+ apps**: By default, you’ll get G1 GC, which is better for modern microservices, interactive apps, and cloud workloads.
- **Java 21 apps**: Stick with G1 GC unless you need ultra-low latency (e.g., trading systems, real-time analytics). In that case, enable **ZGC** (`-XX:+UseZGC`) or **Shenandoah** (`-XX:+UseShenandoahGC`).

---

## 🚨 Key Takeaway

- **Java 8 → Parallel GC**
- **Java 11, 17, 21 → G1 GC (default)**
- **ZGC/Shenandoah → optional for ultra-low latency, large heaps**

👉 Nav, since you’re exploring JVM internals and GC behavior, would you like me to show you **how to check which GC your JVM is actually using at runtime** (via command-line flags or JMX beans)? That way you can confirm it directly in your projects.