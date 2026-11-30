---
notion_page_id: 3f5db6aa-17a8-814f-b6dc-d88e9edbb7df
---
Yes — you **can solve “most frequent element in each window of size k” using `gather()`** 🔥  
This is actually a **very strong use case for sliding windows + stateful logic**.

---

# 🧠 Problem

> For each window of size `k`, find the **most frequent element**

### Example

```text
Input:  [1,2,2,3,3,3,2], k = 3

Windows:
[1,2,2] → 2
[2,2,3] → 2
[2,3,3] → 3
[3,3,3] → 3
[3,3,2] → 3
```

---

# ✅ Solution using `gather()`

```java
import java.util.*;
import java.util.stream.*;

public class MostFrequentInWindow {
    public static void main(String[] args) {

        int[] arr = {1,2,2,3,3,3,2};
        int k = 3;

        List<Integer> result =
            Arrays.stream(arr)
                .boxed()
                .gather(Gatherers.windowSliding(k))   // 🔥 windows
                .map(window -> {
                    Map<Integer, Integer> freq = new HashMap<>();

                    // count frequency
                    for (int num : window) {
                        freq.put(num, freq.getOrDefault(num, 0) + 1);
                    }

                    // find most frequent
                    return freq.entrySet().stream()
                        .max(Map.Entry.comparingByValue())
                        .get()
                        .getKey();
                })
                .toList();

        System.out.println(result);
    }
}
```

---

# 📌 Output

```text
[2, 2, 3, 3, 3]
```

---

# ⚙️ Flow

```mermaid
flowchart LR
A[int[]] --> B[boxed()]
B --> C[gather(windowSliding(k))]
C --> D[Stream<List<Integer>>]
D --> E[build frequency map]
E --> F[get max frequency]
F --> G[result list]
```

---

# 🔍 Step-by-step

### 1. Sliding windows

```text
[1,2,2], [2,2,3], [2,3,3], [3,3,3], [3,3,2]
```

---

### 2. Frequency map per window

Example:

```text
[1,2,2] → {1:1, 2:2}
```

---

### 3. Extract most frequent

```text
2 ✅
```

---

# ⚠️ Important Note

👉 This solution is:

- ✅ Clean
    
- ❌ Not optimal (rebuilds map every window → O(n * k))
    

---

# 🚀 Optimized Thought (VERY IMPORTANT)

👉 Ideal solution (without gather):

- Use **sliding window + HashMap**
    
- Add new element
    
- Remove old element
    
- Track max efficiently
    

👉 Complexity becomes:

```text
O(n) instead of O(n * k)
```

---

# 🔥 Can we optimize using Gatherer?

👉 YES — but with **custom gatherer (advanced)**

- Maintain frequency map as **state**
    
- Update incrementally
    
- Avoid rebuilding map
    

👉 This is **next-level Java (senior-level)**

---

# 🎯 Interview-Ready Answer

> Yes, we can solve the most frequent element in each window using `Gatherers.windowSliding(k)` and computing a frequency map for each window. However, this approach is less efficient compared to maintaining a sliding frequency map, which avoids recomputation.

---

# 🧾 Final Takeaway

- ✔ `gather(windowSliding(k))` → generates windows
    
- ✔ Use map to compute frequency
    
- ❌ Recomputes each time (not optimal)
    
- 🔥 Best for readability, not performance
    

---

If you want 🔥  
👉 I can show **custom gatherer with O(n) optimization** (very rare knowledge, strong interview impact)