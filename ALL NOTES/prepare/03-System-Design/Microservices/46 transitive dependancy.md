---
notion_page_id: 3f5db6aa-17a8-81b7-91ad-c8a512a52271
---
Excellent question, Nanna 👏

Let’s break down **transitive dependency** in **simple terms** — especially in the context of **Maven or Gradle** (since you’re using Spring Boot and Java).

---

## 🧩 **Definition**

A **transitive dependency** is a **dependency of your dependency** — something your project uses **indirectly** because one of your direct dependencies needs it.

✅ Maven and Gradle automatically include those dependencies for you.

---

### 🔹 Example

Let’s say your project’s `pom.xml` includes:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

You didn’t explicitly add Jackson, Tomcat, or Spring MVC in your POM…  
but you still get them. Why? Because they are **transitive dependencies** of `spring-boot-starter-web`.

---

### 🔹 Visualization

```mermaid
flowchart TD
    A[Your Project] --> B[spring-boot-starter-web]
    B --> C[spring-web]
    B --> D[spring-webmvc]
    B --> E[tomcat-embed-core]
    B --> F[jackson-databind]
    C --> G[spring-core]
    C --> H[spring-beans]
```

💡 Your project → `spring-boot-starter-web` → `spring-web`, `spring-webmvc`, `jackson`, etc.  
Everything under B, C, D, etc., are **transitive dependencies**.

---

## 🧠 **In Short**

|Type|Meaning|Example|
|---|---|---|
|**Direct Dependency**|You explicitly declare it in your `pom.xml`.|`spring-boot-starter-web`|
|**Transitive Dependency**|It’s included automatically because your direct dependency depends on it.|`spring-core`, `jackson-databind`, etc.|

---

### ⚙️ **Why It Matters**

- You might face **version conflicts** (called _dependency hell_) if two libraries bring different versions of the same transitive dependency.
    
- You can **exclude** transitive dependencies when necessary using `<exclusions>` in Maven.
    

Example:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
    <exclusions>
        <exclusion>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-tomcat</artifactId>
        </exclusion>
    </exclusions>
</dependency>
```

---

Would you like me to show a **real Maven dependency tree command (`mvn dependency:tree`)** example that lists direct and transitive dependencies for better clarity?