---
notion_page_id: 3f5db6aa-17a8-811f-ad81-d77be30c242e
---
Great question 👍 — let’s look at how a **`persistence.xml`** file is structured. This file is used in **classic JPA setups** (without Spring Boot) to configure your persistence unit. It lives in the folder `src/main/resources/META-INF/persistence.xml`.

Here’s a **minimal example**:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<persistence xmlns="http://xmlns.jcp.org/xml/ns/persistence"
             xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
             xsi:schemaLocation="http://xmlns.jcp.org/xml/ns/persistence
             http://xmlns.jcp.org/xml/ns/persistence/persistence_2_1.xsd"
             version="2.1">

    <!-- Define a persistence unit -->
    <persistence-unit name="blogdbPU" transaction-type="RESOURCE_LOCAL">
        
        <!-- JPA provider (Hibernate here) -->
        <provider>org.hibernate.jpa.HibernatePersistenceProvider</provider>
        
        <!-- List of entity classes -->
        <class>com.example.Post</class>
        <class>com.example.User</class>

        <!-- Database connection properties -->
        <properties>
            <property name="javax.persistence.jdbc.driver" value="org.postgresql.Driver"/>
            <property name="javax.persistence.jdbc.url" value="jdbc:postgresql://localhost:5432/blogdb"/>
            <property name="javax.persistence.jdbc.user" value="postgres"/>
            <property name="javax.persistence.jdbc.password" value="secret"/>

            <!-- Hibernate-specific options -->
            <property name="hibernate.dialect" value="org.hibernate.dialect.PostgreSQLDialect"/>
            <property name="hibernate.hbm2ddl.auto" value="update"/>
            <property name="hibernate.show_sql" value="true"/>
        </properties>
    </persistence-unit>
</persistence>
```

---

## 🔎 Breaking It Down

- **`<persistence-unit name="blogdbPU">`** → A named unit of persistence. You’ll use this name in your Java code:
    
    ```java
    EntityManagerFactory emf = Persistence.createEntityManagerFactory("blogdbPU");
    ```
    
- **`<provider>`** → Which JPA implementation you’re using (Hibernate here).
- **`<class>`** → Your entity classes (mapped to tables).
- **`<properties>`** → Database connection + Hibernate options.

---

## ⚡ Why You Don’t See This in Spring Boot

- In **Spring Boot**, you don’t need `persistence.xml`.
- Instead, you put DB settings in `application.properties`, and Spring Boot auto‑creates the persistence unit for you.
- Example:
    
    ```properties
    spring.datasource.url=jdbc:postgresql://localhost:5432/blogdb
    spring.datasource.username=postgres
    spring.datasource.password=secret
    spring.jpa.hibernate.ddl-auto=update
    spring.jpa.show-sql=true
    ```
    

---

👉 So:

- **Classic JPA** → you configure everything in `persistence.xml`.
- **Spring Boot** → you configure everything in `application.properties` and let Spring auto‑wire it.

Would you like me to now show you a **tiny plain Java program** that uses this `persistence.xml` to save and fetch a `Post` entity, so you can see how it all connects?