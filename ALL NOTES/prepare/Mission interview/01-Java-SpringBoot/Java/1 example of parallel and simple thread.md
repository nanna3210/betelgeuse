---
notion_page_id: 3f5db6aa-17a8-8177-9d89-e758087ebf56
---
```java
public class ThreDExampeTwo {  
    public static void main ( String[] args ) {  
       IntStream.range ( 1 , 10 ).forEach ( (n) -> {  
          try {  
             Thread.sleep ( 1000 );  
             System.out.println (n + " - "+  Thread.currentThread ().getName () + " started");  
          }  
          catch ( InterruptedException e ) {  
             throw new RuntimeException ( e );  
          }  
          } );  
                
}  
    }
```

exaplanation 

Let’s walk through what this program does step by step.

---

### 📜 **Your code**

```java
public class ThreDExampeTwo {
    public static void main ( String[] args ) {
        IntStream.range ( 1 , 10 ).forEach ( (n) -> {
            try {
                Thread.sleep ( 1000 );
                System.out.println (n + " - "+  Thread.currentThread ().getName () + " started");
            }
            catch ( InterruptedException e ) {
                throw new RuntimeException ( e );
            }
        });
    }
}
```

---

### 🔍 **Step-by-step explanation**

1️⃣ `IntStream.range(1, 10)`

- Creates a stream of integers from **1 to 9** (10 is **exclusive**).
    

👉 So the values are: **1, 2, 3, 4, 5, 6, 7, 8, 9**

---

2️⃣ `.forEach((n) -> { ... })`

- Runs the given lambda **for each number** in the stream.
    

---

3️⃣ Inside the lambda:

```java
Thread.sleep(1000);
System.out.println(n + " - " + Thread.currentThread().getName() + " started");
```

- `Thread.sleep(1000);` → **pauses the current thread** (the **main** thread) for 1 second.
    
- Then prints the number and the current thread name.
    

---

4️⃣ **Which thread is running this code?**

- This is a **sequential stream** (you didn’t call `.parallel()`), so all work is done by the **main thread**.
    
- That’s why `Thread.currentThread().getName()` will always print:
    
    ```
    main
    ```
    

---

### ✅ **What output will look like**

Every second you’ll see one line printed, like:

```
1 - main started
2 - main started
3 - main started
4 - main started
5 - main started
6 - main started
7 - main started
8 - main started
9 - main started
```

- Total time: **~9 seconds** (1 second per number).
    

---

### ⚠️ **Important Points**

- ✅ This program **does NOT create any new threads** — it only uses the **main thread**.
    
- ✅ The `Thread.sleep(1000)` makes the main thread “pause” between each print, so you get a 1‑second gap between numbers.
    
- ✅ If you wanted **multiple threads**, you’d need to do something like `IntStream.range(1,10).parallel()` or explicitly start new threads inside the loop.
    

---

👉 Would you like me to **rewrite this program** so **each number runs in its own thread** (and prints in parallel)?
