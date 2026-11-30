---
notion_page_id: 3f5db6aa-17a8-8191-8a01-f264a0c699fb
---
In Java, **atomic operations** are those that happen **completely or not at all** — there’s no intermediate state visible to other threads.  
They cannot be interrupted or observed in the middle of execution.

Here’s the breakdown:

---

## **1. Reading and Writing Variables**

- **Guaranteed atomic for:**
    
    - Reads and writes to all **primitive types** except `long` and `double`
        
        - `byte`, `short`, `int`, `char`, `boolean`, `float` are **atomic** for both read and write
            
    - **References** (object references) are also atomic to read and write
        

```java
int x = 10;   // atomic write
int y = x;    // atomic read
Object obj = someRef; // atomic read/write for references
```

---

## **2. Special case: `long` and `double`**

- On **32-bit JVMs**, reads/writes to `long` and `double` **may not be atomic** (split into two 32-bit operations)
    
- On **64-bit JVMs** (modern JVMs with `-XX:+UseCompressedOops` and above), they are atomic in practice, but **Java specification only guarantees atomicity if they are declared `volatile`**.
    

```java
volatile long counter; // guaranteed atomic read/write
```

---

## **3. Atomic for `volatile` variables**

- Reading or writing a `volatile` variable is **always atomic**, even for `long` and `double`
    
- Also provides **visibility guarantees** — changes are immediately visible to other threads.
    

```java
volatile boolean flag = true; // atomic + visible
```

---

## **4. Operations that are NOT atomic**

Even though individual reads/writes might be atomic, **compound actions are not**:

```java
x = x + 1;    // NOT atomic (read → add → write)
if (flag) {   // NOT atomic across read and condition check
    ...
}
```

For such cases, you must use:

- **Synchronization (`synchronized`)**
    
- **`java.util.concurrent.atomic` classes** (`AtomicInteger`, `AtomicLong`, etc.)
    
- **Locks** (`ReentrantLock`)
    

---

## **5. Atomic Classes in Java**

From `java.util.concurrent.atomic`:

- `AtomicInteger`
    
- `AtomicLong`
    
- `AtomicReference`
    
- `AtomicBoolean`
    
- …and more
    

They provide **atomic compound operations** like increment, compare-and-set (CAS), etc.

Example:

```java
AtomicInteger count = new AtomicInteger(0);
count.incrementAndGet(); // atomic increment
```

---

✅ **Summary Table**

|Operation Type|Atomic?|Notes|
|---|---|---|
|Read/write `byte`, `short`, `int`, `char`, `boolean`, `float`|✅ Yes|Always atomic|
|Read/write `reference`|✅ Yes|Always atomic|
|Read/write `long` & `double`|⚠️ Maybe|Only guaranteed atomic if `volatile`|
|`volatile` read/write (any type)|✅ Yes|Plus visibility guarantee|
|Compound ops (`++`, `+=`, etc.)|❌ No|Use atomic classes or synchronization|
|`AtomicInteger.incrementAndGet()`|✅ Yes|Atomic and thread-safe|

---

If you want, I can give you **a visual diagram** showing which operations are atomic and which need locks/CAS — it makes remembering them much easier.