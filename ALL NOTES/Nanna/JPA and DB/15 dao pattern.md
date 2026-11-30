# DAO Pattern in Spring Boot

## 1. Introduction

- **Definition of the concept**  
  The **Data Access Object (DAO)** pattern is a structural design pattern that provides an abstract interface to some type of database or other persistence mechanism. It encapsulates all the logic for accessing and manipulating data in a separate layer, hiding the underlying persistence details (like SQL queries, JDBC, Hibernate/JPA specifics) from the business logic.

- **Short one-liner purpose**  
  To separate data persistence logic from business logic, enabling cleaner code, easier testing, and flexibility to change data sources without affecting the rest of the application.

## 2. Historical Context

- **Why it was introduced**  
  Introduced in the late 1990s / early 2000s (popularized in J2EE patterns around 2001–2003), DAO was created to solve the problem of tight coupling between business code and low-level data access code in enterprise Java applications.

- **What developers used before it**  
  Direct JDBC code inside servlets, EJBs, or business classes — raw `Connection`, `Statement`, `ResultSet` handling mixed with business rules.

- **Limitations of older approaches**  
  - Code duplication (same connection handling everywhere)  
  - Hard to maintain and test (business logic tangled with SQL/JDBC exceptions)  
  - Difficult to switch databases or persistence technologies  
  - Poor separation of concerns → violates SOLID principles

## 3. Problem Statement

- **What problem it solves**  
  It solves the mixing of persistence code (how to save/find/update data) with domain/business logic (what to do with the data).

- **Key pain points addressed**  
  - Tight coupling to a specific database technology  
  - Exception handling boilerplate (SQLException vs HibernateException vs JPA)  
  - Difficulty in unit testing business logic (need real DB or complex mocks)  
  - Hard to change persistence strategy (e.g., from JDBC → JPA → NoSQL)

## 4. Core Explanation

- **Deep dive into how it works internally**  
  DAO defines an interface with domain-centric methods (e.g., `findById`, `save`, `delete`, `findByEmail`).  
  Concrete implementation classes handle the actual persistence (JDBC, JdbcTemplate, Hibernate, JPA/EntityManager, etc.).  
  In Spring, DAOs are usually Spring beans (`@Repository` annotation), benefit from exception translation (to Spring's `DataAccessException`), transaction management, and dependency injection.

- **Lifecycle or execution flow**  
  1. Service layer calls DAO interface method (e.g., `userDao.findById(10L)`)  
  2. Spring injects concrete DAO implementation  
  3. DAO uses persistence technology (EntityManager / JdbcTemplate / etc.)  
  4. Executes query / operation  
  5. Maps result to domain object / entity  
  6. Returns result to service (or throws translated exception)  
  7. Transaction (if `@Transactional`) commits/rolls back

## 5. Syntax & Code Example

**DAO Interface** (domain-focused)

```java
public interface UserDao {
    User findById(Long id);
    User findByEmail(String email);
    void save(User user);
    void update(User user);
    void delete(Long id);
    List<User> findAll();
}
```

**Concrete DAO Implementation** (using Spring Data JPA style but manual – classic DAO)

```java
@Repository
public class UserDaoImpl implements UserDao {

    @PersistenceContext
    private EntityManager entityManager;

    @Override
    public User findById(Long id) {
        return entityManager.find(User.class, id);
    }

    @Override
    public User findByEmail(String email) {
        TypedQuery<User> query = entityManager.createQuery(
            "SELECT u FROM User u WHERE u.email = :email", User.class);
        query.setParameter("email", email);
        try {
            return query.getSingleResult();
        } catch (NoResultException e) {
            return null;
        }
    }

    @Override
    @Transactional
    public void save(User user) {
        entityManager.persist(user);
    }

    // ... other methods
}
```

**Explanation of each line (in impl)**  
- `@Repository` → Spring stereotype + exception translation  
- `@PersistenceContext` → Injects JPA EntityManager  
- `findById` → Simple primary key lookup  
- `findByEmail` → Custom JPQL query with named parameter  
- `save` → Uses `persist` for new entities (`@Transactional` ensures tx)  

**Input/output behavior**  
Input: domain object `User` or primitive params  
Output: `User` object, `List<User>`, or void (for mutations)

## 6. Real-Life Example

**Simple project scenario**: Building a REST API for user management

- Controller → Service → DAO → Database

**Request JSON** (POST /api/users)

```json
{
  "name": "Alice",
  "email": "alice@example.com",
  "age": 28
}
```

**Response JSON** (GET /api/users/1)

```json
{
  "id": 1,
  "name": "Alice",
  "email": "alice@example.com",
  "age": 28,
  "createdAt": "2026-02-04T02:07:00"
}
```

Service calls `userDao.save(user)` → DAO persists → returns saved entity with generated ID.

## 7. Industry Use Case

- **How companies use it in production**  
  Many legacy Spring Boot applications (pre-Spring Data JPA dominance) or teams wanting full control over queries use classic DAO.  
  Common in banking/finance apps where complex joins, stored procedures, or multiple data sources exist.  
  Microservices exposing APIs for mobile/web frontends — DAO layer ensures clean separation when mixing JPA with JDBC or multiple DBs.

- **Scalability, integration**  
  - Easy to swap persistence (JPA → Mongo → JDBC)  
  - Supports read replicas / multiple datasources  
  - Integrates well with frontend via REST/GraphQL (DTO → Service → DAO)

## 8. Mermaid Diagram (Flow/Architecture)

```mermaid
graph TD
    A[REST Controller] --> B[Service Layer]
    B --> C[DAO Interface]
    C --> D[DAO Implementation]
    D --> E[Database / JPA / JDBC]
    D -->|Exception Translation| F[Spring DataAccessException]
    B -->|Business Logic| G[Domain Objects / DTOs]
    style C fill:#f9f,stroke:#333,stroke-width:2px
```

## 9. Advantages

- Clear separation of concerns (persistence vs business)  
- Easier unit testing of service layer (mock DAO)  
- Centralized exception handling (via Spring)  
- Flexibility to change persistence technology  
- Better maintainability in large/complex applications  
- Supports multiple data sources easily

## 10. Limitations

- Boilerplate code (interface + implementation per entity)  
- More classes/files compared to Spring Data JPA repositories  
- Can lead to code duplication if not careful (similar CRUD everywhere)  
- Overkill for simple CRUD applications  
- Manual query writing → potential for SQL injection if not using prepared statements / JPQL properly

## 11. Comparison

| Aspect                  | Classic DAO                          | Spring Data JPA Repository            |
|-------------------------|--------------------------------------|---------------------------------------|
| Code volume             | High (interface + impl)              | Very low (just interface)             |
| Custom queries          | Full control (JPQL, native SQL)      | @Query + method name derivation       |
| Boilerplate             | More                                 | Almost none                           |
| Best for                | Complex logic, multiple DS, legacy   | Standard CRUD, rapid development      |
| Exception translation   | Yes (with @Repository)               | Yes                                   |
| Learning curve          | Moderate                             | Low                                   |

**Interview possible questions on the topic**

1. What is the DAO pattern and why do we use it in Spring applications?  
2. Explain the difference between DAO and Repository patterns.  
3. When would you choose to implement a classic DAO instead of using Spring Data JPA Repository?  
4. How does Spring help with DAO exception handling?  
5. Can you write a simple DAO interface and implementation using JPA?  
6. What annotation makes a class a DAO in Spring and what benefit does it provide?  
7. How would you test a Service class that depends on a DAO?  
8. What are the disadvantages of using DAO pattern in a small Spring Boot project?  
9. How can DAO pattern help when migrating from one database to another?  
10. Explain how `@Repository` differs from `@Component` in the context of data access.

Next topic whenever you're ready! 🚀