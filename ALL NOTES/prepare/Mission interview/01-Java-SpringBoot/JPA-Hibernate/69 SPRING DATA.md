---
notion_page_id: 3f5db6aa-17a8-81d1-82d2-f60d2502d122
---
Yes — **Spring Data JPA** is just one module under the larger **Spring Data umbrella project**. Spring Data’s mission is to provide a consistent programming model for accessing different kinds of data stores (SQL, NoSQL, cloud services, etc.) while still exposing the unique features of each.

---

## 🔎 Major Modules in Spring Data

|Module|Purpose|
|---|---|
|**Spring Data JPA**|Simplifies working with relational databases via JPA/Hibernate.|
|**Spring Data JDBC**|Lightweight alternative to JPA, direct JDBC mapping without persistence context.|
|**Spring Data MongoDB**|Integration with MongoDB (NoSQL document database).|
|**Spring Data Redis**|Access to Redis key‑value store, caching, pub/sub.|
|**Spring Data Cassandra**|Integration with Apache Cassandra (NoSQL column store).|
|**Spring Data Neo4j**|Graph database support for Neo4j.|
|**Spring Data Elasticsearch**|Full‑text search and analytics with Elasticsearch.|
|**Spring Data R2DBC**|Reactive relational database connectivity (non‑blocking).|
|**Spring Data LDAP**|Access to LDAP directories.|
|**Spring Data REST**|Exposes Spring Data repositories directly as RESTful endpoints.|
|**Spring Data Envers**|Auditing/versioning of entities using Hibernate Envers.|
|**Spring Data KeyValue**|Generic key‑value store abstraction.|
|**Spring Data GemFire / Geode**|Integration with distributed in‑memory data grids.|

---

## ✅ Key Takeaways

- **Spring Data JPA** is the most commonly used module for relational databases.
- But Spring Data is much broader — it covers **NoSQL (MongoDB, Cassandra, Neo4j, Redis)**, **search engines (Elasticsearch)**, **reactive drivers (R2DBC)**, and even **REST exposure**.
- The idea is: you get the same **repository abstraction** (`CrudRepository`, `JpaRepository`, etc.) across all these technologies, so developers can switch data stores with minimal code changes.

---

👉 So: **Spring Data JPA is one piece of the puzzle.** The Spring Data family includes many other modules for different databases and data access patterns.

Would you like me to create a **visual diagram mapping Spring Data modules to their target data stores** (SQL, NoSQL, Search, Cloud) so you can see the ecosystem at a glance?