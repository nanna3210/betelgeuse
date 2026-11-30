---
notion_page_id: 3f5db6aa-17a8-81bb-aa24-e9a76225559e
---
Perfect question again, Nanna — this shows deep understanding 💡

Let’s go step by step so you understand **why having both** `JdbcUserDetailsManager` and `JpaUserDetailsService` beans will **crash or cause ambiguity** 👇

---

## 🧠 First, what both of them do

|Bean|Purpose|Implements|
|---|---|---|
|`JdbcUserDetailsManager`|Reads/writes users directly from database using predefined SQL schema (`users`, `authorities` tables)|`UserDetailsManager` (which extends `UserDetailsService`)|
|`JpaUserDetailsService`|Custom service where _you define_ how to fetch user (e.g. `UserRepository.findByUsername()`)|`UserDetailsService`|

So both are responsible for **loading user details for authentication**.

---

## ⚡ The Problem — Multiple `UserDetailsService` Beans

When Spring Security initializes authentication, it **auto-detects** a single bean of type `UserDetailsService` or `UserDetailsManager`.

If **two beans** of this type exist (like below):

```java
@Bean
public JdbcUserDetailsManager jdbcUserDetailsManager(DataSource dataSource) {
    return new JdbcUserDetailsManager(dataSource);
}

@Bean
public JpaUserDetailsService jpaUserDetailsService(UserRepository repo) {
    return new JpaUserDetailsService(repo);
}
```

👉 Then Spring becomes **confused** which one to inject when something (like the `DaoAuthenticationProvider`) needs a `UserDetailsService`.

---

### 🔥 Result: Ambiguous Bean Definition Exception

You’ll see an error like this at startup:

```
Caused by: org.springframework.beans.factory.NoUniqueBeanDefinitionException: 
No qualifying bean of type 'org.springframework.security.core.userdetails.UserDetailsService' 
available: expected single matching bean but found 2: 
jpaUserDetailsService,jdbcUserDetailsManager
```

---

## 💡 Why it happens

Spring uses **type-based autowiring**.  
If two beans of the same type exist and **no qualifier or primary** is defined → **it crashes**.

---

## ✅ How to fix it

You have 3 options:

---

### 🅰 Option 1: Use only one

If your users are stored in a **custom table via JPA**, just use `JpaUserDetailsService`.  
Remove the `JdbcUserDetailsManager` bean completely.

---

### 🅱 Option 2: Mark one as `@Primary`

If you need both for some reason (e.g., migration from JDBC → JPA):

```java
@Bean
@Primary
public JpaUserDetailsService jpaUserDetailsService(UserRepository repo) {
    return new JpaUserDetailsService(repo);
}

@Bean
public JdbcUserDetailsManager jdbcUserDetailsManager(DataSource dataSource) {
    return new JdbcUserDetailsManager(dataSource);
}
```

✅ This makes Spring always prefer `JpaUserDetailsService`.

---

### 🅾 Option 3: Use `@Qualifier`

You can tell Spring **which one** to use manually:

```java
@Autowired
@Qualifier("jpaUserDetailsService")
private UserDetailsService userDetailsService;
```

---

## 🧩 Quick Summary

|Situation|Result|
|---|---|
|Only one bean of type `UserDetailsService`|✅ Works fine|
|Two beans of same type, no qualifier/primary|❌ Crashes (NoUniqueBeanDefinitionException)|
|One marked `@Primary`|✅ Works fine|
|One explicitly injected using `@Qualifier`|✅ Works fine|

---

Would you like me to add a **Mermaid diagram** to your Obsidian note that visually shows this “Bean Conflict → Resolution” flow (how Spring resolves which `UserDetailsService` to use)?