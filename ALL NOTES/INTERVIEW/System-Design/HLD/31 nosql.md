---
notion_page_id: 3f5db6aa-17a8-8159-bc54-e3eac0534b09
---
```mermaid
graph TD
    A[NoSQL Databases] --> B1[Document-oriented]
    A --> B2[Key-Value Stores]
    A --> B3[Column-oriented]
    A --> B4[Graph Databases]

    B1 --> C1[MongoDB]
    B1 --> C2[CouchDB]
    B1 --> C3[Amazon DocumentDB]

    B2 --> D1[Redis]
    B2 --> D2[DynamoDB]
    B2 --> D3[Riak]

    B3 --> E1[Cassandra]
    B3 --> E2[HBase]
    B3 --> E3[ScyllaDB]

    B4 --> F1[Neo4j]
    B4 --> F2[Amazon Neptune]
    B4 --> F3[ArangoDB]

```