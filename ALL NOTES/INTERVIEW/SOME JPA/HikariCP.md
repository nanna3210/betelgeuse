---
notion_page_id: 3f5db6aa-17a8-8119-b17f-e7d14877f38f
---
Alright — let’s break this into parts so it’s crystal clear.

---

## **1️⃣ What is HikariCP?**

- **HikariCP** is a **high-performance JDBC connection pool**.
    
- "Connection pool" = a cache of database connections that can be reused instead of opening/closing a new connection every time.
    
- HikariCP is the **default `DataSource`** in Spring Boot since **2.0** because it’s:
    
    - Fast
        
    - Lightweight
        
    - Low-latency
        
    - Less GC overhead compared to others like DBCP or C3P0.
        

---

## **2️⃣ What is “Connection Pool Size”?**

- The **maximum number of database connections** that can be open at the same time in the pool.
    
- If all connections are in use and a new request comes in, it **waits** until a connection becomes free (or times out).
    

**Example**:  
If `maxPoolSize = 10` and 10 queries are running at once, the 11th query waits.

---

## **3️⃣ HikariCP Default Pool Size in Spring Boot**

If you don’t set it yourself:

- **Spring Boot default**: **10** connections (`maximumPoolSize = 10`).
    
- If your DB allows more and your workload needs more, you can increase it.
    

---

## **4️⃣ How to Configure Pool Size in Spring Boot**

**`application.properties`**

```properties
# Basic DB config
spring.datasource.url=jdbc:postgresql://localhost:5432/mydb
spring.datasource.username=dbuser
spring.datasource.password=dbpass

# HikariCP specific
spring.datasource.hikari.maximum-pool-size=20
spring.datasource.hikari.minimum-idle=5
spring.datasource.hikari.idle-timeout=30000
spring.datasource.hikari.max-lifetime=1800000
spring.datasource.hikari.connection-timeout=30000
```

---

## **5️⃣ Key HikariCP Parameters**

|Parameter|Meaning|Default|
|---|---|---|
|`maximumPoolSize`|Max number of connections in the pool|10|
|`minimumIdle`|Min number of idle connections to keep|Same as `maximumPoolSize`|
|`idleTimeout`|Time before idle connection is removed|600,000 ms (10 min)|
|`maxLifetime`|Max lifetime of a connection before it’s closed|30 min|
|`connectionTimeout`|Max time to wait for a connection|30 sec|

---

✅ **Summary**

- **HikariCP** = fast, default connection pool in Spring Boot.
    
- **Default pool size** = **10 connections**.
    
- You can tune it via `spring.datasource.hikari.*` properties.
    

---

If you want, I can show you **how to calculate the ideal HikariCP pool size** based on CPU cores and DB latency — that’s how real production systems get maximum performance. Would you like me to do that next?