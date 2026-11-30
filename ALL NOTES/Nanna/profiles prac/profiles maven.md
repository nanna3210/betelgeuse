---
notion_page_id: 3f5db6aa-17a8-8144-a2a5-c7c8ac70c57e
---
Ahh nice — now we’re talking about **Maven `<profiles>`**, not Spring profiles. Good distinction 👌

You use Maven profiles to change **build-time configuration**, while Spring profiles change **runtime configuration**.

Let’s connect them together properly.

---

# 🧠 Goal

You want Maven profiles to:

- Use **H2** when running tests
    
- Use **MySQL** when running locally
    
- Automatically activate the correct **Spring profile**
    

---

# 📦 Step 1 — Define Maven Profiles in `pom.xml`

```xml
<profiles>

    <!-- 🧪 TEST PROFILE (H2) -->
    <profile>
        <id>test</id>
        <properties>
            <spring.profiles.active>test</spring.profiles.active>
        </properties>
    </profile>

    <!-- 💻 LOCAL PROFILE (MySQL) -->
    <profile>
        <id>local</id>
        <properties>
            <spring.profiles.active>local</spring.profiles.active>
        </properties>
    </profile>

</profiles>
```

---

# ⚙️ Step 2 — Pass Spring Profile from Maven to Spring Boot

Inside `<build>` section:

```xml
<build>
    <plugins>
        <plugin>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-maven-plugin</artifactId>
            <configuration>
                <profiles>
                    <profile>${spring.profiles.active}</profile>
                </profiles>
            </configuration>
        </plugin>
    </plugins>
</build>
```

Now Maven controls which Spring profile runs.

---

# ▶ How To Run With Maven Profiles

### 🧪 Run Tests with H2

```bash
mvn clean test -Ptest
```

Maven activates profile `test` → Spring uses:

```
application-test.properties
```

---

### 💻 Run App with MySQL

```bash
mvn spring-boot:run -Plocal
```

Spring uses:

```
application-local.properties
```

---

# 🔁 Flow Summary

|Maven Command|Maven Profile|Spring Profile|DB Used|
|---|---|---|---|
|`mvn test -Ptest`|test|test|H2|
|`mvn spring-boot:run -Plocal`|local|local|MySQL|

---

# 🎯 Why This Is Powerful

✔ Build and runtime are connected  
✔ CI/CD can run with `-Ptest`  
✔ Developers run locally with `-Plocal`  
✔ No hardcoded profile in code

---

# 🧠 Interview-Ready Answer

> “We use Maven profiles to set the `spring.profiles.active` property at build time. This allows different environments like test and local to automatically use their corresponding Spring Boot configuration files.”

---

If you want next, I can show:

👉 How to auto-activate a Maven profile based on OS  
👉 How this works in Docker builds