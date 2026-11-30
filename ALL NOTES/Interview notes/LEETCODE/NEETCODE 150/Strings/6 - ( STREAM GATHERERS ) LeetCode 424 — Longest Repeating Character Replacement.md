---
notion_page_id: 3f5db6aa-17a8-81da-8ede-e1d1ab676a20
---


```java
String s = "ABCABCBB";
int k = 1;

int maxLen = IntStream.rangeClosed(1, s.length()) // window sizes
    .map(size -> 
        s.chars()
         .mapToObj(x -> (char) x)
         .gather(Gatherers.windowSliding(size))
         .mapToInt(window -> {
             int[] freq = new int[26];
             int maxFreq = 0;
             for (char c : window) {
                 freq[c - 'A']++;
                 maxFreq = Math.max(maxFreq, freq[c - 'A']);
             }
             int len = window.size();
             int replacementsNeeded = len - maxFreq;
             return (replacementsNeeded <= k) ? len : 0;
         })
         .max()
         .orElse(0)
    )
    .max()
    .orElse(0);

System.out.println(maxLen); // Correct answer
```

---

## 🧩 Dry Run with `"ABCABCBB"`, `k=1`

- Window size 2 → `"AB"`, `"BC"`, `"CA"`, `"BB"` → valid max = 2
- Window size 3 → `"ABC"`, `"BCA"`, `"CAB"`, `"ABB"` → invalid (needs >1 replacement)
- Larger windows → invalid with `k=1`
- **Final Answer = 2**

---

## 📊 Key Takeaway

- `windowSliding(n)` → only windows of size `n`
- To solve 424, you must iterate over **all window sizes** and check validity.
- Your current code only checks the full string, so it misses shorter valid substrings.

---

Would you like me to now sketch a **Mermaid diagram dry run** of `"ABCABCBB"` with `k=1`, showing how Gatherers generate windows of size 2 and how `freq`, `maxFreq`, `len`, and `replacementsNeeded` evolve? That would make the Gatherer‑based solution crystal clear.