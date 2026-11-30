---
notion_page_id: 3f5db6aa-17a8-81da-a787-df9632527a6f
---
A **persistence unit** is basically a _configuration group_ in JPA (Java Persistence API) that tells Hibernate (or any JPA provider) **how and where to connect to a database, and which entities it manages**.

Think of it as a **named setup profile** for your database access.

---

### **Where it’s defined**

It’s declared inside the `persistence.xml` file, which usually lives in:

```
src/main/resources/META-INF/persistence.xml
```

---

### **Example**

```xml
<persistence xmlns="http://xmlns.jcp.org/xml/ns/persistence"
             xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
             xsi:schemaLocation="http://xmlns.jcp.org/xml/ns/persistence
                                 http://xmlns.jcp.org/xml/ns/persistence/persistence_2_1.xsd"
             version="2.1">

    <persistence-unit name="myPersistenceUnit" transaction-type="RESOURCE_LOCAL">
        <class>com.example.User</class>
        <class>com.example.Order</class>

        <properties>
            <property name="javax.persistence.jdbc.driver" value="com.mysql.cj.jdbc.Driver"/>
            <property name="javax.persistence.jdbc.url" value="jdbc:mysql://localhost:3306/mydb"/>
            <property name="javax.persistence.jdbc.user" value="root"/>
            <property name="javax.persistence.jdbc.password" value="password"/>

            <property name="hibernate.dialect" value="org.hibernate.dialect.MySQLDialect"/>
            <property name="hibernate.hbm2ddl.auto" value="update"/>
        </properties>
    </persistence-unit>

</persistence>
```

---

### **Key points about a persistence unit**

- **`name` attribute** → `"myPersistenceUnit"` is how you identify it in code.
    
    ```java
    EntityManagerFactory emf = Persistence.createEntityManagerFactory("myPersistenceUnit");
    ```
    
- **Holds DB connection details** → driver, URL, username, password.
    
- **Lists all managed entity classes** → `<class>com.example.User</class>` etc.
    
- **Holds Hibernate/JPA properties** → dialect, schema creation rules, caching.
    
- **Can have multiple** → For example:
    
    - One persistence unit for MySQL (production)
        
    - One for H2 (testing)
        

---

📌 **In short:**  
A _persistence unit_ is a **named database configuration** + **list of JPA-managed entities** that Hibernate uses to know how to persist and retrieve objects.

---

If you want, I can explain **how persistence units relate to Hibernate SessionFactory** — because under the hood, JPA’s persistence unit is basically Hibernate’s SessionFactory with extra metadata.
________________________________________________________________________________

Not exactly — but they are **two ways to provide the same kind of configuration** for Hibernate/JPA.

---

### **1️⃣ In Classic JPA**

- A **persistence unit** is usually defined in `persistence.xml` (XML file inside `META-INF` folder).
    
- This is where you list your **persistence-unit name**, **entities**, and **database properties**.
    

Example:

```xml
<persistence-unit name="myPersistenceUnit">
    <class>com.example.User</class>
    <properties>
        <property name="javax.persistence.jdbc.url" value="jdbc:mysql://localhost:3306/mydb"/>
        <property name="javax.persistence.jdbc.user" value="root"/>
        <property name="javax.persistence.jdbc.password" value="pass"/>
        <property name="hibernate.dialect" value="org.hibernate.dialect.MySQLDialect"/>
    </properties>
</persistence-unit>
```

---

### **2️⃣ In Spring Boot (no `persistence.xml`)**

- You **don’t** need to create `persistence.xml`.
    
- Instead, you put database config in **`application.properties`** or **`application.yml`**, and Spring Boot automatically builds the **persistence unit** behind the scenes.
    

Example (`application.properties`):

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/mydb
spring.datasource.username=root
spring.datasource.password=pass
spring.jpa.hibernate.ddl-auto=update
spring.jpa.show-sql=true
```

Spring Boot:

- Reads these properties
    
- Creates a **default persistence unit** (usually called `"default"`)
    
- Uses Hibernate as the JPA provider
    

---

### **Key Difference**

|**persistence.xml** (Manual JPA)|**application.properties** (Spring Boot)|
|---|---|
|You explicitly define persistence unit name, entities, and DB config.|Spring Boot auto-creates a persistence unit from properties.|
|Required if you’re using plain JPA without Spring Boot.|No XML needed — just write properties.|
|You must manually call `Persistence.createEntityManagerFactory("unitName")`.|Spring Boot injects `EntityManager` or `JpaRepository` automatically.|

---

✅ **In short:**  
What you write in `.properties` in Spring Boot **is how you feed config into the persistence unit**. In plain JPA, you’d put it in `persistence.xml` instead.

---

If you want, I can **show you what Spring Boot’s auto-generated persistence unit looks like internally**, so you see the link between `.properties` and the actual persistence unit Hibernate uses.