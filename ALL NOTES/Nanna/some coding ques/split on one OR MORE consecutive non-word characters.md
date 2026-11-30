---
notion_page_id: 3f5db6aa-17a8-819c-b887-cb3b33906885
---
Great follow-up — this is where regex gets **really interesting** 👇

---

# 🧠 What changes with `\\W+` ?

- `\\W` → split on **one non-word character**
    
- `\\W+` → split on **one OR MORE consecutive non-word characters**
    

👉 So now **multiple delimiters are treated as ONE**

---

## 🔍 Same Input

```java
String s = "java, stream! api@2026";
String[] arr = s.split("\\W+");
```

---

# 📊 Visual Understanding

## Before (with `\\W`)

```
, + space  → two splits → creates ""
! + space  → two splits → creates ""
```

## Now (with `\\W+`)

```
, + space  → treated as ONE delimiter
! + space  → treated as ONE delimiter
```

---

# ✅ Correct Mermaid Diagram

```mermaid
flowchart TD
    A["java, stream! api@2026"] --> B["Split on \\W+ (one or more non-word chars)"]

    B --> C["java"]
    B --> D["stream"]
    B --> E["api"]
    B --> F["2026"]

    C --> G["Final Array"]
    D --> G
    E --> G
    F --> G

    G --> H["[java, stream, api, 2026]"]
```

---

# 📦 Final Output

```java
["java", "stream", "api", "2026"]
```

Length:

```
4
```

---

# ⚠️ Key Difference (Interview 🔥)

|Regex|Behavior|
|---|---|
|`\\W`|Splits on **each delimiter separately** → may create `""`|
|`\\W+`|Splits on **group of delimiters together** → no empty strings|

---

# 🎯 Real-world Analogy

Think of:

```
\\W   → cut at EVERY knife hit 🔪🔪
\\W+  → cut once even if multiple hits 🔪🔪🔪 → ONE cut
```

---

# 💡 Interview-Ready Answer

> Using `\\W+` prevents empty strings because consecutive non-word characters are treated as a single delimiter.

---

If you want, I can give you a **tricky question combining `split`, `limit`, and regex** — very common in interviews.