---
notion_page_id: 3f5db6aa-17a8-81f9-8f7f-c0723970cf52
notionPageId: 3f6db6aa-17a8-8136-a427-cd324cb59a4b
notionPageUrl: https://app.notion.com/p/syllabus-3f6db6aa17a88136a427cd324cb59a4b
notionLastEditedTime: 2026-10-12T18:51:00.000Z
obsidianLastSyncedAt: 2026-10-12T18:51:10.905Z
---
Nanna, since you already work with **Spring Boot, microservices, Docker, Kafka, and Java**, the best way to master **GraalVM** is **not theory-first**, but a **layered syllabus from JVM → GraalVM internals → Native Images → Microservices usage**.

Below is a **complete industry-level roadmap** you can follow.

---

# GraalVM Mastery Roadmap (Industry Level)

## Level 1 — Foundations (JVM Knowledge)

Before GraalVM, you must understand the JVM basics it extends.

### Topics

1. **JVM Architecture**
    
2. **Bytecode**
    
3. **Class Loading**
    
4. **JIT Compilation**
    
5. **HotSpot Compiler (C1 / C2)**
    

### Tools to Learn

- `javap`
    
- JVM flags
    
- JIT compilation logs
    

### Example Exercise

Compile Java → inspect bytecode.

```bash
javac Hello.java
javap -c Hello
```

---

# Level 2 — Introduction to GraalVM

Understand what GraalVM adds to the JVM.

### Topics

1. What is **GraalVM**
    
2. GraalVM Architecture
    
3. Components
    
    - **Graal Compiler**
        
    - **Truffle Framework**
        
    - **Polyglot Engine**
        
4. GraalVM vs **OpenJDK**
    

### Hands-on

Install GraalVM and run Java.

```bash
gu install native-image
java -version
```

---

# Level 3 — Graal Compiler (Very Important)

This is the **core engine**.

### Topics

1. JIT vs Graal Compiler
    
2. Intermediate Representation (IR)
    
3. Graph-based compiler
    
4. Compiler optimizations
    
5. Partial evaluation
    

### Why Important

Many **senior interviews** ask:

> How Graal Compiler differs from HotSpot C2.

---

# Level 4 — Truffle Framework

Truffle enables **polyglot languages**.

### Topics

1. What is Truffle
    
2. AST interpreters
    
3. Self-optimizing AST
    
4. Language implementation
    
5. Truffle DSL
    

### Example

Running JavaScript inside Java.

```java
Context context = Context.create();
context.eval("js", "print('Hello from JS')");
```

---

# Level 5 — Polyglot Programming

Run multiple languages in one runtime.

### Languages Supported

- Java
    
- JavaScript
    
- Python
    
- Ruby
    
- R
    
- WebAssembly
    

### Example

Java calling JavaScript.

```java
Context context = Context.create();
Value result = context.eval("js", "10 + 20");
```

---

# Level 6 — Native Image (MOST IMPORTANT)

This is **the main reason companies use GraalVM**.

### Topics

1. **AOT Compilation**
    
2. Native Image generation
    
3. Build-time initialization
    
4. Reflection limitations
    
5. Configuration files
    
6. Memory model
    
7. Startup optimization
    

### Command

```bash
native-image -jar app.jar
```

Output:

```
./app
```

No JVM required.

---

# Level 7 — GraalVM + Frameworks

This is where **real projects happen**.

### Frameworks

- **Spring Boot**
    
- **Quarkus**
    
- **Micronaut**
    

### Learn

1. Spring Boot Native
    
2. Native build tools
    
3. Reflection configuration
    
4. Resource configuration
    

---

# Level 8 — GraalVM in Microservices

Since you already build microservices, this is **very important for you**.

### Topics

1. Native containers
    
2. Kubernetes startup
    
3. Memory optimization
    
4. Cold start reduction
    
5. Serverless environments
    

### Example

Typical JVM container

```
Startup: 5–10 seconds
Memory: 300MB
```

Native image

```
Startup: 40–80ms
Memory: 30–50MB
```

---

# Level 9 — Debugging Native Images

Advanced topic.

### Topics

1. Tracing agent
    
2. Reflection config generation
    
3. Build reports
    
4. Debugging native executables
    

Tools:

```
native-image-agent
```

---

# Level 10 — Performance Tuning

Advanced GraalVM skills.

### Topics

1. Memory tuning
    
2. Startup tuning
    
3. Profile-guided optimization
    
4. Benchmarking
    

Tools

- **Java Microbenchmark Harness**
    

---

# Level 11 — GraalVM Internals (Expert Level)

Only needed if you want **deep mastery**.

### Topics

1. Graal IR graphs
    
2. Compiler phases
    
3. Truffle interpreter design
    
4. Native image build pipeline
    

---

# Complete GraalVM Learning Flow

```
JVM Fundamentals
      ↓
GraalVM Basics
      ↓
Graal Compiler
      ↓
Truffle Framework
      ↓
Polyglot Programming
      ↓
Native Image (Core Skill)
      ↓
Spring Boot Native
      ↓
Microservices Optimization
      ↓
Debugging Native Images
      ↓
Performance Tuning
      ↓
GraalVM Internals
```

---

# Real Industry Skill Set

If you master these **4 things**, you are already ahead of most developers:

1️⃣ Native Image  
2️⃣ Spring Boot Native  
3️⃣ Container optimization  
4️⃣ Microservice startup optimization

---

# Interview Questions Companies Ask

1. What problem does GraalVM solve?
    
2. Difference between **JIT vs AOT**?
    
3. What is **Native Image**?
    
4. Why does GraalVM reduce startup time?
    
5. What limitations exist in native images?
    
6. What is **Truffle framework**?
    
7. How does GraalVM support polyglot languages?
    

---

# My Recommended Study Order (Very Important)

For you specifically:

```
1. JVM + JIT
2. GraalVM basics
3. Native Image
4. Spring Boot Native
5. Docker containers with GraalVM
6. Polyglot programming
7. Truffle framework
8. Performance tuning
```

---

💡 **Important Advice for You (Nanna)**

Since you build **Spring Boot microservices**, your **real value skill** is:

> **Spring Boot + GraalVM Native + Docker + Kubernetes**

This combo is **very high demand in backend engineering**.

---

If you want, I can also give you something **much more powerful**:

### **The 30-Day GraalVM Mastery Plan**

It will include:

- daily topics
    
- coding exercises
    
- 3 real projects
    
- interview preparation
    

This will make you **better than 95% Java developers in GraalVM**.