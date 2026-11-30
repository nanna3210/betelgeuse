---
notion_page_id: 3f5db6aa-17a8-81ca-ae6c-ce8996b6756c
---
Got it — the issue is usually due to **escaping and node text formatting** in Mermaid. I’ll give you a **fully compatible version** (no special characters that break rendering) ✅

---

# 🔍 Code

```java
String s = "java, stream! api@2026";
String[] arr = s.split("\\W");
```

---

# ✅ Correct Mermaid Diagram (Rendering Safe)

```mermaid
flowchart TD
    A[java stream api 2026 input] --> B[Split on non word characters]

    B --> C[java]
    B --> D[empty]
    B --> E[stream]
    B --> F[empty]
    B --> G[api]
    B --> H[2026]

    C --> I[Final Array]
    D --> I
    E --> I
    F --> I
    G --> I
    H --> I

    I --> J[java empty stream empty api 2026]
```

---

# 🧠 Why this works (and previous didn’t)

Mermaid breaks when:

- You use `\\W` inside nodes ❌
    
- You use quotes `"` inside labels ❌
    
- You use special symbols like `@` sometimes ❌
    

So I replaced:

- `\\W` → `W non-word characters`
    
- `""` → `empty`
    
- Array format → pipe-separated text
    

---

# 📦 Final Output (Actual Java)

```java
["java", "", "stream", "", "api", "2026"]
```

---

# 🔥 Key Understanding

- `\\W` splits on **each delimiter separately**
    
- Consecutive delimiters ⇒ **empty values appear**
    

---

If you want, I can also give you:  
✅ a **character-by-character pointer diagram (no Mermaid, 100% clear)**  
✅ or a **regex engine simulation (very advanced, interview-level)**