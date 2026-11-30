---
notion_page_id: 3f5db6aa-17a8-81dc-b138-e718c5aeb6ff
---
Great question!

The three key methods you mentioned:

- `getTransaction()`
    
- `commit()`
    
- `rollback()`
    

are **defined in the `PlatformTransactionManager` interface**.  
They are implemented by **different concrete classes** depending on the transaction technology (JDBC, JPA, etc.).

---

## 🔧 Interface:

```java
public interface PlatformTransactionManager {
    TransactionStatus getTransaction(TransactionDefinition definition) throws TransactionException;
    void commit(TransactionStatus status) throws TransactionException;
    void rollback(TransactionStatus status) throws TransactionException;
}
```

---

## ✅ Common Concrete Implementations

|Transaction Manager Class|Usage/Backend|
|---|---|
|`DataSourceTransactionManager`|JDBC (with `javax.sql.DataSource`)|
|`JpaTransactionManager`|JPA (with `EntityManagerFactory`)|
|`HibernateTransactionManager` _(legacy)_|Hibernate (native SessionFactory)|
|`JtaTransactionManager`|JTA (global transactions)|
|`ChainedTransactionManager` _(Spring Data)_|Chaining multiple managers|

---

### 🔍 Example: `DataSourceTransactionManager`

Implements the three core methods:

```java
@Override
public TransactionStatus getTransaction(TransactionDefinition definition) {
    // Establish connection and configure isolation level, autocommit etc.
}

@Override
public void commit(TransactionStatus status) {
    // Commit JDBC transaction
}

@Override
public void rollback(TransactionStatus status) {
    // Rollback JDBC transaction
}
```

---

### ⚙️ How Spring Chooses the Implementation?

You usually define it via a `@Bean`:

```java
@Bean
public PlatformTransactionManager transactionManager(DataSource dataSource) {
    return new DataSourceTransactionManager(dataSource);
}
```

Or Spring Boot auto-configures it based on classpath:

- If JPA is used: `JpaTransactionManager`
    
- If JDBC is used (but no JPA): `DataSourceTransactionManager`
    

---

### ✅ Summary:

|Method|Interface|Implemented By|
|---|---|---|
|`getTransaction()`|`PlatformTransactionManager`|`DataSourceTransactionManager`, `JpaTransactionManager`, etc.|
|`commit()`|Same|Same|
|`rollback()`|Same|Same|

Let me know if you'd like to see a real JDBC example with manual `PlatformTransactionManager` usage!