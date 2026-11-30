---
notion_page_id: 3f5db6aa-17a8-81cc-b0b9-e00cc6fcd5f7
---
They’re related but **not exactly the same** — let’s break it down clearly:

## 🔑 `requestMatchers` vs `antMatchers`

### **requestMatchers**

- Introduced in **Spring Security 5.5+** (and emphasized in Spring Security 6).
    
- More **general**: lets you match requests using different strategies (path, HTTP method, custom matchers).
    
- Works with `MvcRequestMatcher`, `RegexRequestMatcher`, etc.
    
- Example:
    
    java
    
    ```
    http.authorizeHttpRequests()
        .requestMatchers("/admin/**").hasRole("ADMIN")
        .requestMatchers(HttpMethod.POST, "/api/**").authenticated();
    ```
    

### **antMatchers**

- Older style (pre‑Spring Security 6).
    
- Specifically uses **Ant‑style path patterns** (`*`, `**`, `?`).
    
- Example:
    
    java
    
    ```
    http.authorizeRequests()
        .antMatchers("/admin/**").hasRole("ADMIN")
        .antMatchers("/public/**").permitAll();
    ```
    

## ⚖️ Key Differences

|Feature|**requestMatchers**|**antMatchers**|
|---|---|---|
|Scope|General matcher API|Ant path matcher only|
|Flexibility|Can use regex, MVC matchers, HTTP methods|Limited to Ant path syntax|
|Version|Recommended in Spring Security 6|Deprecated in Spring Security 6|
|Example|`.requestMatchers(HttpMethod.GET, "/api/**")`|`.antMatchers("/api/**")`|

## 📌 Migration Note

- In **Spring Security 6**, `antMatchers()` is **removed**.
    
- You should use `requestMatchers()` instead, which covers all use cases (including Ant‑style paths).
    
- So: `requestMatchers("/path/**")` is effectively the modern replacement for `antMatchers("/path/**")`.
    

## 🧠 Analogy

Think of `antMatchers` as a **specialized tool** (like a screwdriver just for flat‑head screws). `requestMatchers` is a **multi‑tool** — it can handle Ant paths, regex, MVC paths, and more.

Would you like me to show you a **side‑by‑side code diagram** of how the same security rule looks in Spring Security 5 (`antMatchers`) vs Spring Security 6 (`requestMatchers`)? That visual makes the transition crystal clear.