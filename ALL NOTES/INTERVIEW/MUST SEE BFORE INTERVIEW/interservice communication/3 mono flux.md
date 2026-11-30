---
notion_page_id: 3f5db6aa-17a8-8187-97aa-e284acd9af3f
---
**In Spring WebFlux, `Mono` represents a stream of **0 or 1 element**, while `Flux` represents a stream of **0 to N elements**. Both are part of Project Reactor and implement the `Publisher` interface, enabling asynchronous, non-blocking programming in Spring.** [Baeldung](https://www.baeldung.com/java-reactor-flux-vs-mono) [GeeksForGeeks](https://www.geeksforgeeks.org/advance-java/difference-between-mono-and-flux-in-spring-webflux/)

---

## 🔑 Core Concepts

- **Mono**
    
    - Emits **at most one value** (or none).
    - Terminates with either `onComplete` or `onError`.
    - Ideal for single-response operations like fetching one record, saving an entity, or returning a status.
    - Comparable to **Java Optional** (0 or 1 value).
- **Flux**
    
    - Emits **0 to many values**, possibly infinite.
    - Supports backpressure to handle fast producers and slow consumers.
    - Useful for streaming data, lists of records, or continuous event streams.
    - Comparable to **Java List** (multiple values).

---

## 📖 Code Examples

### Mono Example

```java
Mono<String> mono = Mono.just("Hello World");
mono.subscribe(System.out::println); 
// Output: Hello World
```

### Flux Example

```java
Flux<String> flux = Flux.just("A", "B", "C");
flux.subscribe(System.out::println); 
// Output: A B C
```

---

## 📊 Comparison Table

|Feature|**Mono**|**Flux**|
|---|---|---|
|Values emitted|0 or 1|0 to N|
|Analogy|Optional|List|
|Use case|Single DB record, API response|Multiple records, streams|
|Termination|`onComplete` or `onError`|`onComplete` or `onError`|
|Backpressure|Not needed|Supported|

---

## ⚠️ Risks & Trade-offs

- **Mono misuse**: Using Mono when multiple results are expected leads to data loss.
- **Flux misuse**: Using Flux for single-value responses adds unnecessary complexity.
- **Lazy execution**: Both only start emitting after subscription; forgetting to subscribe means no execution.
- **Error handling**: Must explicitly handle `onErrorResume` or `onErrorReturn` to avoid silent failures. [docs.spring.io](https://docs.spring.io/projectreactor/reactor-core/docs/current-SNAPSHOT/reference/html/coreFeatures/simple-ways-to-create-a-flux-or-mono-and-subscribe-to-it.html)

---

## 📌 Real-world Scenarios

- **Mono**: Fetching a user by ID, saving a record, returning a status code.
- **Flux**: Streaming chat messages, retrieving all users, consuming Kafka topics.

---

Nav, since you’re already exploring **RxJS Observables** and **Spring Boot transactions**, think of **Mono as RxJS `Observable<T>` with a single emission** and **Flux as `Observable<T>` with multiple emissions**. Would you like me to create a **visual diagram comparing Mono vs Flux vs RxJS Observable** for easier mapping across your studies?