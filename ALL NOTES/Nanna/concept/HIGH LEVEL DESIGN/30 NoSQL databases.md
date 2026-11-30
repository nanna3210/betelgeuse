---
notion_page_id: 3f5db6aa-17a8-81c5-aa68-d35c5c2fa824
---
Yes 👍 NoSQL databases are generally categorized into **4 main types** based on their data model and use cases:

---

## 1. **Document-oriented Databases**

- **What it is:** Store data as JSON, BSON, or XML documents.
    
- **Structure:** Each record is a document containing key-value pairs, nested fields, and arrays.
    
- **Use case:** Flexible schema, hierarchical data, content management, user profiles.
    
- **Examples:**
    
    - MongoDB
        
    - CouchDB
        
    - Amazon DocumentDB
        

---

## 2. **Key–Value Stores**

- **What it is:** Store data as key–value pairs (like a hash map/dictionary).
    
- **Structure:** Key = unique identifier, Value = blob of data (string, JSON, binary).
    
- **Use case:** Caching, session management, real-time recommendations.
    
- **Examples:**
    
    - Redis
        
    - Amazon DynamoDB
        
    - Riak
        

---

## 3. **Column-oriented Databases**

- **What it is:** Store data in columns instead of rows (like in relational DBs).
    
- **Structure:** Columns grouped into column families → efficient for aggregation queries.
    
- **Use case:** Analytics, time-series data, big data workloads.
    
- **Examples:**
    
    - Apache Cassandra
        
    - HBase
        
    - ScyllaDB
        

---

## 4. **Graph Databases**

- **What it is:** Store data as **nodes** (entities) and **edges** (relationships).
    
- **Structure:** Each edge can also have properties (metadata about the relationship).
    
- **Use case:** Social networks, fraud detection, recommendation engines.
    
- **Examples:**
    
    - Neo4j
        
    - Amazon Neptune
        
    - ArangoDB
        

---

### 🔑 Summary

- **Document DBs** → JSON-like, flexible schema.
    
- **Key–Value Stores** → fastest lookups, caching.
    
- **Column Stores** → big data, analytical queries.
    
- **Graph DBs** → relationships & connections.
    

---

👉 Do you want me to also make a **comparison table (SQL vs 4 NoSQL types)** so you can quickly remember when to use which?