---
notion_page_id: 3f5db6aa-17a8-81c1-a077-c5abc0a8f5a0
---
Let’s visualize how this stream flows step by step 👇

---

# 🔍 Code

```java
IntStream.iterate(1, i -> i * 3)
         .limit(5)
         .toArray();
```

---

# 🧠 What happens internally

- Start with **1**
    
- Each next value = `previous * 3`
    

So sequence becomes:

```text
1 → 3 → 9 → 27 → 81 → ...
```

Then `limit(5)` stops after 5 elements.

---

# ✅ Obsidian-Safe Mermaid Diagram

```mermaid
flowchart LR
    A[Start 1] --> B[Multiply by 3]
    B --> C[3]
    C --> D[Multiply by 3]
    D --> E[9]
    E --> F[Multiply by 3]
    F --> G[27]
    G --> H[Multiply by 3]
    H --> I[81]

    I --> J[Limit 5 elements]
    J --> K[Convert to Array]

    K --> L[1 3 9 27 81]
```

---

# 📦 Final Output

```java
[1, 3, 9, 27, 81]
```

---

# 🔥 Cleaner Mental Model

```text
Seed: 1
Rule: i * 3

Step 1: 1
Step 2: 1*3 = 3
Step 3: 3*3 = 9
Step 4: 9*3 = 27
Step 5: 27*3 = 81
```

---

# 🎯 Interview Insight

- `iterate(seed, fn)` → **infinite stream generator**
    
- `limit(n)` → makes it **finite**
    
- Without `limit()` → ⚠️ infinite stream (danger in real apps)
    

---

If you want, I can also show:  
👉 how `iterate(seed, hasNext, next)` (Java 9+) works  
👉 OR tricky stream questions based on `iterate` (very common in interviews)