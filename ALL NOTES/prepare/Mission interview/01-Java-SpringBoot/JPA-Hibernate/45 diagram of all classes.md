---
notion_page_id: 3f5db6aa-17a8-81bf-8c9d-eb14a460c963
---
Here’s a **conceptual mermaid diagram** that shows the full architecture and relationships between `Session`, `SessionFactory`, `EntityManager`, `EntityManagerFactory`, and their related classes in Hibernate/JPA:

```mermaid
classDiagram
    class Application {
        +main()
    }

    class SessionFactory {
        +openSession() : Session
        +getCurrentSession() : Session
        +close()
    }

    class Session {
        +beginTransaction()
        +save(Object)
        +update(Object)
        +delete(Object)
        +get(Class, id)
        +createQuery(String)
        +close()
    }

    class EntityManagerFactory {
        +createEntityManager() : EntityManager
        +close()
    }

    class EntityManager {
        +getTransaction()
        +persist(Object)
        +merge(Object)
        +remove(Object)
        +find(Class, id)
        +createQuery(String)
        +close()
    }

    class Transaction {
        +begin()
        +commit()
        +rollback()
    }

    class Query {
        +setParameter()
        +getResultList()
        +getSingleResult()
    }

    %% Relationships
    Application --> SessionFactory : uses
    Application --> EntityManagerFactory : uses

    SessionFactory --> Session : creates
    EntityManagerFactory --> EntityManager : creates

    Session --> Transaction : manages
    EntityManager --> Transaction : manages

    Session --> Query : creates
    EntityManager --> Query : creates

    %% Implementation note
    EntityManagerFactory <|-- SessionFactory : Hibernate implements
    EntityManager <|-- Session : Hibernate implements
```

---

## 🔎 Explanation of the Diagram

- **Application**: Your code starts here. It bootstraps either `SessionFactory` (Hibernate native) or `EntityManagerFactory` (JPA).
- **SessionFactory**: Heavyweight, thread-safe factory that creates `Session` objects.
- **Session**: Represents a single unit of work with the database. Manages transactions and queries.
- **EntityManagerFactory**: JPA-standard factory that creates `EntityManager` objects.
- **EntityManager**: JPA-standard interface for persistence operations. Internally, Hibernate maps this to its `Session`.
- **Transaction**: Both `Session` and `EntityManager` manage transactions.
- **Query**: Both APIs allow creating queries (HQL in Hibernate, JPQL in JPA).
- **Inheritance arrows**: Show that Hibernate’s `SessionFactory` implements `EntityManagerFactory`, and `Session` implements `EntityManager` when Hibernate is used as a JPA provider.

---

This diagram captures the **whole architecture**:

- At the **factory level** (`SessionFactory` vs `EntityManagerFactory`).
- At the **unit of work level** (`Session` vs `EntityManager`).
- At the **supporting classes level** (`Transaction`, `Query`).
- And shows how Hibernate adapts its native API to JPA.

Would you like me to also expand this into a **sequence diagram** showing the lifecycle (Application → Factory → Session/EntityManager → Transaction → Query → Database)? That would illustrate the runtime flow step by step.