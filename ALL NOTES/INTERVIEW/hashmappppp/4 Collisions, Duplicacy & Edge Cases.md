---
notion_page_id: 3f5db6aa-17a8-814d-ad0b-f3ccdc105d4a
---
Great—now we zoom into the part where most interview answers become hand-wavy. Let’s make it precise.

---

# 🧠 PHASE 3 – Collisions, Duplicacy & Edge Cases (🔥🔥)

---

## 🎯 The Core Problem

Different keys can land in the **same bucket**:

```text
hashCode(k1) == hashCode(k2)  →  collision
```

HashMap must still:

- **store both**
    
- **retrieve the correct one**
    

---

# 🔥 How HashMap Handles Collisions

### 🧩 Bucket Structure (Java 8+)

- **Single node** (no collision)
    
- **Linked list** (few collisions)
    
- **Red-Black tree** (many collisions)
    

---

## 🧠 Visual

```
Index 5:

(k1, v1)
   ↓
(k2, v2)
   ↓
(k3, v3)
```

---

## 🔍 Retrieval Flow in Collision

```text
1. Compute hash → index
2. Go to bucket
3. Traverse nodes
4. Use equals() to find exact key
```

👉 **equals() is the final judge**

---

# 💣 Duplicacy: Keys vs Values

---

## 🔹 Duplicate Keys ❌

```java
Map<String, String> map = new HashMap<>();

map.put("A", "one");
map.put("A", "two");
```

👉 Result:

```text
"A" → "two"   (overwritten)
```

---

## 🔹 Duplicate Values ✅

```java
map.put("A", "one");
map.put("B", "one");
```

👉 Allowed:

```text
"A" → "one"
"B" → "one"
```

---

# 🔥 What Actually Defines “Duplicate Key”?

👉 NOT hashCode  
👉 ONLY equals()

---

## 🧠 Example

```java
class User {
    int id;

    User(int id) { this.id = id; }

    @Override
    public int hashCode() { return 10; } // same for all

    @Override
    public boolean equals(Object o) {
        return ((User)o).id == this.id;
    }
}
```

---

### Insert:

```java
map.put(new User(1), "A");
map.put(new User(2), "B");
```

👉 Both stored (different equals)

---

### Insert duplicate:

```java
map.put(new User(1), "C");
```

👉 Overwrites value of User(1)

---

# 🔥 Key Insight (VERY IMPORTANT)

```text
Same hashCode → collision  
equals() true → overwrite  
equals() false → new entry
```

---

# 💣 Edge Case 1: Bad hashCode()

---

## ❌ Worst Implementation

```java
public int hashCode() {
    return 1;
}
```

---

## 🔥 Impact

- All keys → same bucket
    
- LinkedList grows
    
- Performance:
    

|Operation|Time|
|---|---|
|get()|O(n) ❌|

---

👉 This is a **real production bug** pattern

---

# 💣 Edge Case 2: Mutable Keys (VERY DANGEROUS)

---

## ❌ Example

```java
class User {
    int id;

    public int hashCode() {
        return id;
    }
}
```

```java
User u = new User(1);
map.put(u, "data");

u.id = 2; // 🔥 changed after insertion

map.get(u); // ❌ null
```

---

## ❓ Why?

- Insert → bucket index based on id=1
    
- After change → id=2 → different bucket
    

👉 Key is “lost”

---

## ✅ Rule

> Keys in HashMap must be **immutable**

---

# 💣 Edge Case 3: equals() but no hashCode()

You already saw this, but now connect it:

👉 Leads to:

- Same logical key
    
- Different buckets
    
- Retrieval fails
    

---

# 🔥 Collision → Tree Conversion

---

## When?

- Bucket size ≥ **8**
    
- AND table size ≥ **64**
    

👉 Then → LinkedList → Red-Black Tree

---

## Why both conditions?

👉 Avoid tree overhead for small maps

---

# 🧠 Tree vs LinkedList

|Structure|Search|
|---|---|
|LinkedList|O(n)|
|Tree|O(log n)|

---

# 🔥 Interview Trap Questions

---

## ❓ Can HashMap have 2 keys with same hashCode?

👉 YES ✅ (collision)

---

## ❓ Can HashMap have 2 equal keys?

👉 NO ❌ (value overwritten)

---

## ❓ What happens if equals always returns true?

👉 Only **one entry survives**

---

## ❓ What happens if equals always returns false?

👉 All keys stored (even duplicates logically)

---

# 🎯 Real-World Failures (IMPORTANT)

---

## 🔥 Case 1: Payment System Bug

Bad key equality:

```text
Duplicate transaction IDs not detected
→ Double payment 💣
```

---

## 🔥 Case 2: Cache Miss

Mutable key:

```text
cache.put(userObj, data)
userObj modified
→ cache miss → DB hit
```

---

## 🔥 Case 3: Performance Issue

Bad hashCode:

```text
All keys in one bucket
→ API latency spikes
```

---

# ⚠️ Common Mistakes

- Using mutable fields in key ❌
    
- Ignoring equals contract ❌
    
- Poor hashCode ❌
    
- Assuming no collisions ❌
    

---

# 🧪 Your Turn (Think Deeply)

---

## Q1:

If `equals()` always returns **false**, what happens?

---

## Q2:

If all keys have same hashCode, but equals works correctly:

- Will data be correct?
    
- What about performance?
    

---

## Q3:

Why does Java wait for size ≥ 64 before treeifying?

---

# 🚀 Next Step

Now we go into the **real pain point**:

## 🔥 PHASE 4: Why HashMap is NOT Thread-Safe (Race Conditions 💣)

This is where microservices bugs happen.

---

Say **“phase 4”** 👇