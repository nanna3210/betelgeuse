---
tags:
  - java
  - spring-data-jpa
  - hibernate
  - persistence
---

# JPA Fetching — LAZY vs EAGER

> [!blue] 📋
> **Core idea**
> `@ManyToOne` defines the relationship; `fetch` controls when the related entity is fetched.

## Interactive lab

[Open the LAZY vs EAGER interactive visualization](./LAZY-vs-EAGER.html)

The HTML lab lets you:
- Switch between **LAZY** and **EAGER**
- Simulate loading Employee `101`
- Simulate accessing `employee.getDepartment().getName()`
- See illustrative SQL and when an additional query may happen

## Example mapping

```java
@ManyToOne(fetch = FetchType.LAZY)
@JoinColumn(name = "department_id")
private Department department;
```

## Key points

- `@ManyToOne` defaults to `FetchType.EAGER` in Jakarta Persistence.
- `LAZY` defers association loading where supported; accessing an uninitialized proxy can trigger SQL.
- `EAGER` means the association must be available when the entity is loaded; it does **not** guarantee Hibernate will use a SQL `JOIN`.
- LAZY access after the persistence context closes may cause `LazyInitializationException`.
- LAZY can contribute to N+1 queries if many associations are accessed individually. Use a fetch join or `@EntityGraph` for specific queries when appropriate.

> [!yellow] ⚠️
> **Simulation note**
> The HTML lab illustrates common behavior. It is not connected to a real database, and exact SQL depends on your query, mappings, Hibernate version, and configuration.

## Example: fetch the department for one use case

```java
@EntityGraph(attributePaths = "department")
Optional<Employee> findWithDepartmentById(Long id);
```

This is a way to request the association for a specific repository operation rather than making every operation eagerly fetch it.
