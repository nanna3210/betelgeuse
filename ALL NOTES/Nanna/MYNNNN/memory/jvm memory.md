---
notion_page_id: 3f5db6aa-17a8-8180-94ab-c1096c4fa61e
---
The **JVM (Java Virtual Machine) memory** is classified into several key areas to manage **class loading, object creation, method execution, etc.** Understanding this classification is important for performance tuning, debugging memory issues (like `OutOfMemoryError`), and efficient application design.

---

### 🧠 JVM Memory Areas (Classified)

#### 🔹 1. **Heap Memory**

- **Stores:** Objects, instance variables.
    
- **Divided into:**
    
    - **Young Generation** (short-lived objects)
        
        - **Eden Space**
            
        - **Survivor Space (S0 & S1)**
            
    - **Old (Tenured) Generation** (long-lived objects)
        
- **GC:** Most affected by Garbage Collection (GC).
    
- **Example:** `new Object()` goes here.
    

#### 🔹 2. **Non-Heap Memory (aka Metaspace in Java 8+)**

- **Stores:** Class metadata, interned strings, static variables.
    
- **Before Java 8:** Called **PermGen (Permanent Generation)**
    
- **After Java 8:** Replaced by **Metaspace**, which grows dynamically.
    

#### 🔹 3. **Stack Memory**

- **Stores:** Method call stack, local variables, method arguments, references to objects in the heap.
    
- **Each thread has its own stack.**
    
- **Fixed size** (can cause `StackOverflowError` if exceeded).
    
- **Not shared** among threads.
    

#### 🔹 4. **Program Counter (PC) Register**

- **Stores:** The address of the **current instruction** being executed.
    
- **Each thread has its own PC register.**
    
- Very small and fast.
    

#### 🔹 5. **Native Method Stack**

- **Stores:** Native (non-Java) method calls (like C/C++).
    
- Used when JVM interacts with native OS libraries.
    

---

### 🔸 JVM Memory Overview Diagram

```
+---------------------------------------------------------+
|                    JVM Memory                          |
| +----------------------+  +--------------------------+ |
| |      Heap            |  |       Non-Heap (Metaspace)| |
| |  - Young Gen         |  |   - Class Metadata        | |
| |    - Eden            |  |   - Static variables      | |
| |    - Survivor (S0/S1)|  +--------------------------+ |
| |  - Old Gen           |                               |
| +----------------------+                               |
| +----------------------+                               |
| |      Stack (per thread)                               |
| |  - Local variables                                    |
| |  - Method calls                                       |
| +----------------------+                               |
| +----------------------+                               |
| |  PC Register (per thread)                            |
| +----------------------+                               |
| +----------------------+                               |
| |  Native Method Stack (per thread)                    |
| +----------------------+                               |
+---------------------------------------------------------+
```

---

### 🧪 Example Breakdown

```java
public class Test {
    public static void main(String[] args) {
        int x = 10;              // Stack
        String s = "hello";      // "hello" in String Pool (Metaspace), reference in Stack
        Test t = new Test();     // Object in Heap, reference in Stack
    }
}
```

---

### 📌 JVM Memory Tuning (Common flags)

|Flag|Purpose|
|---|---|
|`-Xms`|Initial heap size|
|`-Xmx`|Maximum heap size|
|`-XX:MetaspaceSize`|Initial metaspace size|
|`-XX:MaxMetaspaceSize`|Maximum metaspace size|
|`-Xss`|Stack size per thread|

---

Would you like to see real-time JVM memory analysis using tools like `jvisualvm` or `jconsole` as well?