---
notion_page_id: 3f5db6aa-17a8-8157-b3ec-ccb4d9efe2e9
---


Great question 👍 This is one of the most important lines in a Spring Boot project’s `pom.xml`.

Here’s your snippet:

```xml
<parent>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-parent</artifactId>
    <version>3.4.1</version>
    <relativePath/> <!-- lookup parent from repository -->
</parent>
```

---

### 🔍 In simple English

This tells Maven:  
👉 **“My project inherits from the official Spring Boot parent POM, version 3.4.1.”**

---

### What does that give you?

1. **Default dependency versions**
    
    - You don’t need to write versions for common Spring Boot dependencies (`spring-boot-starter-web`, `spring-boot-starter-data-jpa`, etc.).
        
    - The parent POM (Spring Boot) already defines them.
        
2. **Plugin management**
    
    - Build plugins like `maven-compiler-plugin`, `spring-boot-maven-plugin`, etc. are preconfigured.
        
    - Saves you from writing long plugin configs.
        
3. **Default project settings**
    
    - Java version compatibility.
        
    - Encoding (`UTF-8`).
        
    - Resource filtering.
        
    - Test configurations.
        
4. **Convention over configuration**
    
    - Spring Boot parent provides sensible defaults → you just override what you need.
        

---

### About `<relativePath/>`

- Normally, Maven looks for a parent POM in your **local filesystem** first.
    
- Setting `<relativePath/>` (empty) means:  
    👉 _“Don’t look in the filesystem, always download from Maven Central (or your repo).”_
    

---

### ✅ Example benefit

Without Spring Boot parent:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
    <version>3.4.1</version>
</dependency>
```

With Spring Boot parent:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

The version is already managed by the parent POM, so you don’t repeat it.

---

⚡ **In short:**  
Your project says: _“Hey Maven, use Spring Boot 3.4.1’s defaults for dependencies, plugins, and settings so I don’t have to configure everything manually.”_

---

👉 Do you want me to also compare this **Spring Boot parent POM** with the **Spring Boot BOM (`spring-boot-dependencies`)** so you see how they differ?
_____________________________________________________________
Excellent point 👌 You’re basically asking:  
👉 _“Instead of using `<parent>spring-boot-starter-parent</parent>`, can we manage Spring Boot versions via `<dependencyManagement>` just like we do with Spring Cloud BOM?”_

---

### ✅ Yes, that’s possible.

Spring Boot also provides a **BOM (Bill of Materials)** called `spring-boot-dependencies`.  
You can import it inside `<dependencyManagement>` just like Spring Cloud:

```xml
<dependencyManagement>
    <dependencies>
        <!-- Spring Boot BOM -->
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-dependencies</artifactId>
            <version>3.4.1</version>
            <type>pom</type>
            <scope>import</scope>
        </dependency>

        <!-- Spring Cloud BOM -->
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-dependencies</artifactId>
            <version>${spring-cloud.version}</version>
            <type>pom</type>
            <scope>import</scope>
        </dependency>
    </dependencies>
</dependencyManagement>
```

---

### 🔍 Difference between the two approaches

#### 1. **Using `<parent>` (common way in most projects)**

- Inherits defaults from `spring-boot-starter-parent`.
    
- Manages:
    
    - Dependency versions (via `spring-boot-dependencies` internally).
        
    - Plugin configurations (`maven-compiler-plugin`, `spring-boot-maven-plugin` etc.).
        
    - Common build settings (UTF-8 encoding, test plugin defaults, etc.).
        
- **Easy for single-module projects**.
    

#### 2. **Using BOM in `<dependencyManagement>`**

- Only imports dependency versions → you still need to configure plugins manually.
    
- Useful when:
    
    - You already have a **different corporate/organization parent POM** and can’t use Spring Boot’s parent.
        
    - You want **more fine-grained control** over plugin versions.
        
- Very common in **multi-module projects**.
    

---

### ⚡ Summary

- **Yes**, you can import **Spring Boot BOM** (`spring-boot-dependencies`) under `<dependencyManagement>`.
    
- The difference is:
    
    - `<parent>` → gives you versions **and** plugin/build defaults.
        
    - BOM → gives you only versions, plugins must be managed by you.
        

---

👉 Do you want me to show you a **side-by-side example** of a multi-module project: one using `parent` and one using only BOM (`dependencyManagement`), so you can clearly see when each is better?

