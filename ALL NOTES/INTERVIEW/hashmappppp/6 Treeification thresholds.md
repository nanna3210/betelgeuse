---
notion_page_id: 3f5db6aa-17a8-81b5-9e3a-e305d7da0503
---
Perfect, Nav — let’s walk through your scenario step by step with the **resize vs treeify thresholds** in `HashMap`.

---

## 🧩 Scenario Setup

- Initial table size = **16** (default capacity).
- All **13 objects** hash into **bucket 15**.
- Other buckets are empty.
- Chain length in bucket 15 = **13 ≥ 8**.

---

## ⚙️ What Happens Next

1. **Check treeify condition**
    
    - Chain length ≥ 8 ✅
    - Table size ≥ 64 ❌ (currently 16)  
        → So instead of treeifying, HashMap **resizes (rehash)**.
2. **Resize step**
    
    - Capacity doubles: 16 → 32.
    - Each entry’s bucket index is recalculated:  
        [ \text{index} = \text{hash} ; & ; (\text{newCapacity} - 1) ]
    - Because of the hash distribution, all 13 objects still land in **bucket 20** (new table).
3. **Now bucket 20 has 13 nodes again**
    
    - Chain length ≥ 8 ✅
    - Table size = 32 (< 64) ❌  
        → Still **no treeification**, another resize will happen when load factor threshold is exceeded.
4. **Next resize**
    
    - Capacity doubles again: 32 → 64.
    - Rehashing occurs.
    - If all 13 objects still collide into the same bucket (say bucket 20 again), now:
        - Chain length ≥ 8 ✅
        - Table size ≥ 64 ✅  
            → **Treeification finally happens** → bucket becomes a red–black tree.

---

## 📊 Flow Summary

- Table size 16, bucket 15 has 13 nodes → **resize to 32**.
- Table size 32, bucket 20 has 13 nodes → **resize to 64**.
- Table size 64, bucket 20 has 13 nodes → **treeify into red–black tree**.

---

## 🧠 Key Insight

- **Treeification only happens when both thresholds are met**: chain ≥ 8 **and** table ≥ 64.
- Until then, HashMap prefers to **resize** to spread entries.
- In your case, because the hash codes force all entries into the same bucket, resizing doesn’t help → eventually at size 64, treeification kicks in.

---

✅ In short: With initial size 16 and 13 colliding entries, HashMap will **resize to 32, then to 64**, and only at capacity 64 will bucket 20 treeify into a red–black tree.

---

Would you like me to **draw a memory model diagram** showing bucket 15 at size 16, then bucket 20 at size 32, and finally bucket 20 treeified at size 64? That way you can visually track the evolution.