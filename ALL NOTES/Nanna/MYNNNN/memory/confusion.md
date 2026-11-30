---
notion_page_id: 3f5db6aa-17a8-8139-92c0-ea9535376ddd
---
Here is a detailed **tabular classification** of **JVM memory segments**, their **responsibilities**, and **categories**, including **modern and legacy JVM terms**:

|**Memory Segment / Term**|**Category / Type**|**Responsibility / Description**|
|---|---|---|
|**Code Segment**|Code Segment|Stores compiled bytecode and native machine code (e.g., JIT compiled code).|
|**Method Area**|Method Area / Metaspace|Stores class metadata, static variables, method info, and runtime constant pool.|
|**Heap Area**|Heap|Stores all Java objects (non-primitive), shared across threads.|
|**Eden Space**|Heap → Young Generation|New objects are first allocated here; frequent GC.|
|**Survivor Space S0**|Heap → Young Generation|Surviving objects from Eden are moved here (minor GC cycle).|
|**Survivor Space S1**|Heap → Young Generation|Alternate survivor space with S0, used in copying GC algorithms.|
|**Old Generation**|Heap → Tenured Generation|Long-living objects that survived several minor GCs.|
|**PermGen** (Deprecated)|Legacy → Method Area|(Before Java 8) Stored class metadata, method info; replaced by **Metaspace**.|
|**Metaspace**|Method Area (Java 8+)|Native memory region where class metadata is stored (grows automatically).|
|**Data Segment**|JVM Native Memory|Stores static data from the JVM process (not specific to Java code).|
|**Stack Area**|Thread Memory|Each thread gets its own stack; stores method frames, local variables, operand stacks.|
|**Program Counter (PC)**|Program Counter Register|Stores address of currently executing instruction for each thread.|
|**Thread Cache**|CPU / Thread Memory|Caches frequently accessed variables for a thread; can affect visibility (Java Memory Model).|
|**Thread Memory**|OS-Level / JVM View|Each thread has its own isolated memory areas (Stack, PC Register, Native Stack).|
|**Native Method Stack**|Native Area / Thread Mem|Holds stack frames for native (non-Java) methods invoked using JNI.|

---

### Notes:

- **PermGen** was replaced by **Metaspace** in Java 8.
    
- **Code segment**, **data segment**, and **stack segment** are **native OS-level** concepts (from C/C++ world), but loosely map to JVM segments.
    
- **Thread cache** isn't part of the JVM memory model directly but is important for understanding visibility issues (i.e., `volatile` keyword, memory consistency errors).
    
- **Eden, S0, S1, Old Gen** are managed by JVM garbage collectors and together form the **heap memory**.
    

Let me know if you'd like a visual or how these relate during **GC operations**.