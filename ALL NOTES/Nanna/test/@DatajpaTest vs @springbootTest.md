---
notion_page_id: 3f5db6aa-17a8-810b-afed-fb8aaddd862f
---
Great question — this is exactly the kind of thing interviewers dig into 👌

You’re writing a **database integration test** using MySQL. So the right choice depends on **what you want to test**.

---

# 🧪 Your Current Test

```java
@SpringBootTest
@ActiveProfiles("local")
class MySqlIntegrationTest {

    @Autowired
    BookRepository bookRepository;

    @Test
    void testMySqlIntegration() {
        long count = bookRepository.count();
        assertThat(count).isGreaterThanOrEqualTo(2);
    }
}
```

This loads the **entire Spring Boot application context**.

---

## 🔍 Option 1 — `@SpringBootTest`

### ✅ What it loads

✔ Controllers  
✔ Services  
✔ Repositories  
✔ Full configuration  
✔ Real database (because of `local` profile → **MySQL**)

### 🟢 When to use it

Use this when you want a **full integration test**, like:

- Service → Repository → DB flow
    
- Transactions across layers
    
- Real app wiring test
    

### 🔴 Downsides

- Slower (loads full app)
    
- More setup than needed for simple repository tests
    

---

## 🔍 Option 2 — `@DataJpaTest`

### ✅ What it loads

✔ Entities  
✔ JPA Repositories  
✔ Hibernate config  
❌ No Controllers  
❌ No Services

By default it uses **H2**, BUT you can override to use MySQL.

### 🟢 Best for

- Testing **repository queries**
    
- Verifying mappings
    
- Faster DB layer tests
    

### To make it use MySQL instead of H2:

```java
@DataJpaTest
@ActiveProfiles("local")
@AutoConfigureTestDatabase(replace = AutoConfigureTestDatabase.Replace.NONE)
class MySqlRepositoryTest {
}
```

That tells Spring:

> “Do NOT replace my datasource with H2. Use MySQL from my profile.”

---

# 🏆 Which One Is Recommended?

|Goal|Recommended Annotation|
|---|---|
|Test only repository + DB|✅ `@DataJpaTest`|
|Test service + repo + DB|✅ `@SpringBootTest`|
|Full app integration|✅ `@SpringBootTest`|

---

## 🎯 For YOUR Test

You are only doing:

```java
bookRepository.count();
```

👉 You are testing **only the repository layer**

### ✅ Best Practice Version

```java
@DataJpaTest
@ActiveProfiles("local")
@AutoConfigureTestDatabase(replace = AutoConfigureTestDatabase.Replace.NONE)
class MySqlIntegrationTest {

    @Autowired
    BookRepository bookRepository;

    @Test
    void testMySqlIntegration() {
        long count = bookRepository.count();
        assertThat(count).isGreaterThanOrEqualTo(2);
    }
}
```

This:  
✔ Uses MySQL  
✔ Loads only JPA layer  
✔ Runs faster  
✔ Cleaner design

---

# 🧠 Interview Answer

> “If we are testing only repository behavior and database integration, `@DataJpaTest` is recommended because it loads only the JPA slice and runs faster. `@SpringBootTest` should be used when we need to test the full application context, including services and controllers.”

---

If you want next, I can explain:

👉 Why `@DataJpaTest` rolls back by default  
👉 How to preload test data using `data.sql` or `@Sql`