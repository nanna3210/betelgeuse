---
notion_page_id: 3f5db6aa-17a8-81d8-a990-e4fbe554f5af
---
Excellent — let’s untangle this clearly, starting from the basics and then moving into how **Spring Boot** handles it.

---

## 🏗️ In Plain JPA (without Spring)

- You create an **EntityManagerFactory** manually:
    
    ```java
    EntityManagerFactory emf = Persistence.createEntityManagerFactory("blogdbPU");
    ```
    
- From that factory, you create an **EntityManager**:
    
    ```java
    EntityManager em = emf.createEntityManager();
    ```
    
- Here, `em` is **not a Spring bean** — it’s just a plain object you manage yourself.
- You must also manage transactions manually:
    
    ```java
    em.getTransaction().begin();
    em.persist(post);
    em.getTransaction().commit();
    ```
    

So in plain JPA, **EntityManagerFactory** and **EntityManager** are objects you create and close yourself.

---

## 🌱 In Spring / Spring Boot

Spring Boot changes the picture completely:

1. **EntityManagerFactory Bean**
    
    - Spring Boot auto‑creates a bean of type `EntityManagerFactory` (actually a `LocalContainerEntityManagerFactoryBean`).
    - It uses your `application.properties` to configure it (datasource, dialect, etc.).
    - You don’t call `Persistence.createEntityManagerFactory()` yourself.
2. **EntityManager Bean**
    
    - Spring Boot also creates a bean of type `EntityManager` (technically a proxy called `SharedEntityManager`).
    - You can inject it directly:
        
        ```java
        @PersistenceContext
        private EntityManager entityManager;
        ```
        
    - This `entityManager` is managed by Spring — you don’t need to close it or handle transactions manually.
3. **Transaction Manager Bean**
    
    - Spring Boot wires up a `PlatformTransactionManager` (usually `JpaTransactionManager`).
    - When you annotate a method with `@Transactional`, Spring opens/closes transactions around your code automatically.

---

## 📊 Flow in Spring Boot

|Step|Who Creates It|How You Use It|
|---|---|---|
|`EntityManagerFactory`|Spring Boot auto‑configures|You rarely touch it directly|
|`EntityManager`|Spring Boot injects a proxy|You inject with `@PersistenceContext` or use Spring Data JPA|
|Transactions|Spring Boot wires a TransactionManager|You use `@Transactional`|

---

## ✅ Key Takeaway

- In **plain JPA**, you create both `EntityManagerFactory` and `EntityManager` manually.
- In **Spring Boot**, both are **Spring beans**:
    - `EntityManagerFactory` bean is auto‑configured.
    - `EntityManager` bean is injected via `@PersistenceContext`.
- That’s why you don’t see `Persistence.createEntityManagerFactory()` in modern Spring Boot projects — Spring does it for you.

---

👉 Would you like me to show you a **minimal Spring Boot example** with:

- `Post` entity,
- `PostRepository` (Spring Data JPA),
- and how `EntityManager` bean fits in if you want to run custom queries?

That way you’ll see the beans in action end‑to‑end.