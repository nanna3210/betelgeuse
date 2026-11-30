---
notion_page_id: 3f5db6aa-17a8-81e9-b00f-f30e6181688d
---
Great question – and it gets to the **core** of how `Future.get()` works.

---

### ✅ **What does `Future.get()` actually do?**

- `Future.get()` is a **blocking** call.
    
- When you call it, the **current thread** (here, the **main thread**) **stops** and **waits** until the task running in the executor (your `Callable`) **finishes** and produces a result.
    

---

### ⚠️ **Does that make it sequential or synchronous?**

👉 **Both in a sense, but here’s the nuance:**

- The **task itself** (the `Callable`) **still runs asynchronously** on another thread. ✅
    
- But the **moment you call `get()`**, the main thread becomes **synchronous** with that task, because it **pauses** and waits for the result.
    

📌 In other words:

- Until you call `get()`, your code is **asynchronous** — the worker and main thread can run in parallel.
    
- The moment you call `get()`, your code becomes **sequential** at that line — the main thread **can’t move forward** until the worker finishes.
    

---

### 🔍 **Think of it like this**

- `submit()` → “Here’s your work, run it in the background.”
    
- `get()` → “Okay, I’m going to sit here and do **nothing** until you bring me the answer.”
    

---

### ✅ **Quick Demo**

```java
Future<String> future = executor.submit(() -> {
    Thread.sleep(2000);
    return "Done";
});

System.out.println("Main thread is free!");

// 🚨 This line blocks main thread for ~2 seconds
String result = future.get();

System.out.println("Main thread resumes: " + result);
```

**Output timeline:**

```
Main thread is free!
(wait 2 seconds)
Main thread resumes: Done
```

➡️ The `Callable` **did** run in a separate thread, but **main thread was frozen** for 2 seconds once `get()` was called.

---

### ✅ **Summary**

- `Future.get()` = **blocking** (makes main thread wait).
    
- Blocking = **synchronous** behavior from that point onward.
    
- The task **still runs asynchronously** on another thread, but `get()` ties your main thread to its result.
    

---

👉 Do you want me to show you a **completely non-blocking way** (with **no `get()`** at all) — where the **result is handled automatically** when it’s ready (using callbacks)?