---
notion_page_id: 3f5db6aa-17a8-8127-ba7a-e5d4c14a6b41
---
Perfect 👍 You want a **big-picture diagram** that ties everything together:

- SQL vs NoSQL
    
- ACID vs BASE
    
- Properties, scalability, nature
    
- 4 types of NoSQL
    

Here’s a **Mermaid diagram** that captures it all 👇

```mermaid
graph TD
    A[Databases] --> B1[SQL Databases]
    A --> B2[NoSQL Databases]

    %% SQL Side
    B1 --> C1[Relational Model<br/>Structured Data]
    B1 --> C2[ACID Properties]
    B1 --> C3[Vertical Scaling]
    C2 --> D1[Atomicity]
    C2 --> D2[Consistency]
    C2 --> D3[Isolation]
    C2 --> D4[Durability]
    C1 --> E1[MySQL]
    C1 --> E2[PostgreSQL]
    C1 --> E3[Oracle DB]
    C1 --> E4[SQL Server]

    %% NoSQL Side
    B2 --> F1[Non-Relational Model<br/>Unstructured/Semi-structured Data]
    B2 --> F2[BASE Properties]
    B2 --> F3[Horizontal Scaling]
    F2 --> G1[Basically Available]
    F2 --> G2[Soft State]
    F2 --> G3[Eventual Consistency]

    %% 4 NoSQL Types
    B2 --> H1[Document DBs<br/>JSON-like]
    B2 --> H2[Key-Value Stores]
    B2 --> H3[Column DBs]
    B2 --> H4[Graph DBs]

    H1 --> I1[MongoDB]
    H1 --> I2[CouchDB]

    H2 --> J1[Redis]
    H2 --> J2[DynamoDB]

    H3 --> K1[Cassandra]
    H3 --> K2[HBase]

    H4 --> L1[Neo4j]
    H4 --> L2[Amazon Neptune]
```

---

## 📝 How to Read This Diagram

- **Databases split into → SQL vs NoSQL**
    
- **SQL** → Structured data, ACID, vertical scaling, examples (MySQL, PostgreSQL, Oracle, SQL Server).
    
- **NoSQL** → Non-relational, BASE, horizontal scaling, 4 categories:
    
    - **Document DBs** (MongoDB, CouchDB)
        
    - **Key-Value Stores** (Redis, DynamoDB)
        
    - **Column DBs** (Cassandra, HBase)
        
    - **Graph DBs** (Neo4j, Amazon Neptune)
        

---

✅ This is a **full map** of:

- SQL vs NoSQL
    
- ACID vs BASE
    
- Scalability differences
    
- Types of NoSQL
    

---

Do you want me to also add a **comparison table (SQL vs NoSQL)** along with this diagram, so you have a text reference + visual reference?