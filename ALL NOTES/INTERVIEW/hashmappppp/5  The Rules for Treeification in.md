---
notion_page_id: 3f5db6aa-17a8-8186-8961-c7aa12bd28f4
---
Excellent scenario, Nav — let’s carefully unpack it.

---

## 🧩 The Rules for Treeification in `HashMap`

In Java 8+:

- A bucket (chain) will **treeify** (convert from linked list → red–black tree) **only if:**
    1. **Bucket size ≥ 8** (chain length threshold).
    2. **Table size ≥ 64** (capacity threshold).

If the table size is smaller than 64, instead of treeifying, the map **rehashes (resizes)** to spread entries across more buckets.

---

## ⚙️ Your Case

- You have **13 objects**, all landing in **bucket 15**.
- Buckets 1–14 are empty.
- So bucket 15’s chain length = 13 (≥ 8).
- If the **table size ≥ 64**, then the condition is satisfied → **treeification happens**.
- If the **table size < 64**, then instead of treeifying, the map will **resize (rehash)** to try to distribute those 13 entries across more buckets.

---

### 📊 Flow

1. **Before treeification**
    
    - Bucket 15: linked list of 13 nodes.
    - Other buckets: empty.
2. **Check thresholds**
    
    - Chain length ≥ 8 → condition met.
    - Table size ≥ 64 → if true → treeify.
    - If false → resize (rehash).
3. **Outcome**
    
    - With table size ≥ 64 → bucket 15 becomes a **red–black tree**.
    - With table size < 64 → HashMap resizes, recomputes bucket indices, and redistributes entries.

---

## 🧠 Key Insight

- **Treeification is a last resort**: HashMap prefers to resize first, because spreading entries is better than building a tree in one bucket.
- Only when the table is already “big enough” (≥ 64) does it treeify, to avoid wasting memory on repeated resizes.

---

✅ In short:

- With 13 objects in bucket 15, if table size ≥ 64 → **treeify**.
- If table size < 64 → **rehash (resize)** instead.

---

Would you like me to **draw a diagram showing bucket 15 before and after treeification vs rehashing**, so you can visually compare how the entries are handled in both scenarios?