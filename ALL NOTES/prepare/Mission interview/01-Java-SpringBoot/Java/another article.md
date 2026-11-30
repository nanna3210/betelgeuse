---
notion_page_id: 3f5db6aa-17a8-8115-b8c7-ebf84686f0ed
---
You're right to think in terms of **code segment** and **data segment**—those are traditional memory classifications in low-level programming (like C/C++). In Java, however, the **JVM memory model** abstracts things differently. Let’s look at how the JVM divides memory:

---

### ✅ JVM Memory Areas (Java 8+)

#### 1. **Method Area (a.k.a. Metaspace in Java 8+)**

- Stores:
    
    - Class metadata (info about class structure, methods, fields)
        
    - Static variables
        
    - Constant pool
        
- **Code Segment equivalent**: Holds bytecode of classes.
    

#### 2. **Heap**

- Stores:
    
    - Objects
        
    - Instance variables
        
- Garbage collected.
    
- **Data Segment equivalent** in C/C++.
    

#### 3. **Stack**

- Each thread has its **own stack**.
    
- Stores:
    
    - Method call frames
        
    - Local variables
        
    - Return values
        
- Memory allocated is **short-lived** and cleaned when method call ends.
    

#### 4. **Program Counter (PC) Register**

- Each thread has a PC register.
    
- Holds the address of the current instruction being executed (for the current method).
    

#### 5. **Native Method Stack**

- Used for **native code** (e.g., C code via JNI).
    
- Similar to Java Stack, but for native calls.
    

---

### 🧠 Summary Table

|JVM Area|Stores|Comparable to|
|---|---|---|
|Metaspace|Class metadata, static data|Code segment|
|Heap|Objects and instance fields|Data segment|
|Stack|Method calls, local vars|Stack|
|PC Register|Current instruction address|—|
|Native Method Stack|Native code execution details|—|

---

### 🔎 Extra Notes

- **Metaspace (Java 8+)** replaced **PermGen (Java 7 and earlier)**.
    
- **Synchronized blocks/methods** may rely on object headers (stored in Heap) for locking.
    
- **JIT Compiler** may optimize code into native code and cache it in memory.
    

Would you like a memory diagram or example of object allocation in this structure?