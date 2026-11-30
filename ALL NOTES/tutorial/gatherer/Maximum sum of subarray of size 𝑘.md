---
notion_page_id: 3f5db6aa-17a8-8115-8156-fb4b5938f48f
---
Nice 🔥 this is a **perfect use case for `gather()` (sliding window)**.

Let’s solve:

> **Maximum sum of subarray of size K**

---

# 🧠 Problem

```text
Input:  [1, 2, 3, 4, 5, 6]
K = 3

Subarrays:
[1,2,3] → 6
[2,3,4] → 9
[3,4,5] → 12
[4,5,6] → 15

Output: 15 ✅
```

---

# 🚀 Approach using `gather()`

We’ll use:

👉 `Gatherers.windowSliding(k)`  
(not `windowFixed` — because we need overlapping windows)

---

# ✅ Code Solution

```java
import java.util.*;
import java.util.stream.*;

public class MaxSubarraySum {
    public static void main(String[] args) {

        int[] arr = {1, 2, 3, 4, 5, 6};
        int k = 3;

        int maxSum =
            Arrays.stream(arr)
                .boxed()
                .gather(Gatherers.windowSliding(k))   // 🔥 sliding window
                .mapToInt(window ->
                    window.stream().mapToInt(Integer::intValue).sum()
                )
                .max()
                .orElse(0);

        System.out.println(maxSum); // 15
    }
}
```

---

# ⚙️ Flow Breakdown

```mermaid
flowchart LR
A[int[]] --> B[boxed()]
B --> C[Stream<Integer>]
C --> D[gather(windowSliding(k))]
D --> E[Stream<List<Integer>>]
E --> F[sum each window]
F --> G[get max]
```

---

# 🔍 Step-by-step

### 1. Convert to object stream

```java
Arrays.stream(arr).boxed()
```

---

### 2. Create sliding windows

```java
.gather(Gatherers.windowSliding(k))
```

👉 Produces:

```text
[1,2,3], [2,3,4], [3,4,5], [4,5,6]
```

---

### 3. Sum each window

```java
.mapToInt(window -> window.stream().mapToInt(Integer::intValue).sum())
```

👉 Produces:

```text
6, 9, 12, 15
```

---

### 4. Get max

```java
.max().orElse(0)
```

---

# 🧠 Real-world Use Case

In backend systems (like your Spring Boot apps):

- Batch processing logs
    
- Sliding window analytics (metrics, rate limits)
    
- Kafka stream processing
    

---

# ⚠️ Important Notes

- Must enable preview:
    

```bash
--enable-preview
```

- `windowSliding(k)` ≠ `windowFixed(k)`
    
    - sliding → overlapping ✅
        
    - fixed → non-overlapping ❌
        

---

# 🆚 Traditional Approach (for comparison)

```java
int maxSum = 0;
int windowSum = 0;

for (int i = 0; i < arr.length; i++) {
    windowSum += arr[i];

    if (i >= k - 1) {
        maxSum = Math.max(maxSum, windowSum);
        windowSum -= arr[i - k + 1];
    }
}
```

👉 More efficient (O(n), no boxing)

---

# 🎯 Interview-Ready Answer

> Using Java 21 Gatherers, we can solve the maximum sum subarray problem by applying `windowSliding(k)` to generate overlapping windows, then summing each window and taking the maximum.

---

# 💡 Pro Insight (Senior-level)

👉 This solution is:

- Declarative ✅
    
- Readable ✅
    
- Functional style ✅
    

But:

- ❌ Not optimal for performance (boxing + lists)
    

---

# 🧾 Final Takeaway

- Use `windowSliding(k)` for sliding window problems
    
- Convert each window → sum → take max
    
- Clean but slightly less performant than traditional approach
    

---

If you want next level 🔥  
I can show:

👉 **Custom Gatherer for O(n) solution (no list creation)**  
👉 That’s **interview gold + production-level optimization**

Perfect — let’s print the **actual subarrays (windows)** using `gather()` 👇

---

# ✅ Print All Subarrays of Size K

```java
import java.util.*;
import java.util.stream.*;

public class PrintSubarrays {
    public static void main(String[] args) {

        int[] arr = {1, 2, 3, 4, 5, 6};
        int k = 3;

        Arrays.stream(arr)
            .boxed()
            .gather(Gatherers.windowSliding(k))   // 🔥 sliding window
            .forEach(window -> System.out.println(window));
    }
}
```

---

# 📌 Output

```text
[1, 2, 3]
[2, 3, 4]
[3, 4, 5]
[4, 5, 6]
```

---

# 🧠 What’s happening?

```mermaid
flowchart LR
A[int[]] --> B[boxed()]
B --> C[Stream<Integer>]
C --> D[gather(windowSliding(k))]
D --> E[Stream<List<Integer>>]
E --> F[print each window]
```

---

# 🔥 If you want as `int[]` instead of List

```java
Arrays.stream(arr)
    .boxed()
    .gather(Gatherers.windowSliding(k))
    .map(window -> window.stream().mapToInt(Integer::intValue).toArray())
    .forEach(subArr -> System.out.println(Arrays.toString(subArr)));
```

---

# 📌 Output

```text
[1, 2, 3]
[2, 3, 4]
[3, 4, 5]
[4, 5, 6]
```

---

# ⚡ Pro Version (Print + Max Sum Together)

```java
Arrays.stream(arr)
    .boxed()
    .gather(Gatherers.windowSliding(k))
    .forEach(window -> {
        int sum = window.stream().mapToInt(Integer::intValue).sum();
        System.out.println(window + " -> sum: " + sum);
    });
```

---

# 📌 Output

```text
[1, 2, 3] -> sum: 6
[2, 3, 4] -> sum: 9
[3, 4, 5] -> sum: 12
[4, 5, 6] -> sum: 15
```

---

# 🎯 Interview Tip

If asked:

> “Print all subarrays of size K using modern Java”

You can say:

> Use `Gatherers.windowSliding(k)` to generate subarrays and then print them directly using `forEach`.

---

# 🧾 Final Takeaway

- `windowSliding(k)` → gives subarrays
    
- Output type → `List<Integer>`
    
- Convert to `int[]` if needed
    
- Easy printing using `forEach()`
    

---

If you want next level 🔥  
👉 I can show how to print **only max-sum subarray (not all)** using gatherer (clean + tricky)

Nice 🔥 — now this is a **real interview-level problem with `gather()`**.

> ✅ Goal: **Print the subarray (window) whose sum is maximum**

---

# 🧠 Key Idea

- Use `windowSliding(k)` → generate subarrays
    
- Compare each window based on **sum**
    
- Return the **window itself**, not the sum
    

---

# ✅ Solution using `gather()`

```java
import java.util.*;
import java.util.stream.*;

public class MaxSubarrayPrint {
    public static void main(String[] args) {

        int[] array = {1, 2, 3, 4, 5, 6};
        int k = 3;

        List<Integer> maxWindow =
            Arrays.stream(array)
                .boxed()
                .gather(Gatherers.windowSliding(k))   // 🔥 sliding window
                .max(Comparator.comparingInt(
                    window -> window.stream().mapToInt(Integer::intValue).sum()
                ))
                .orElse(List.of());

        System.out.println(maxWindow);
    }
}
```

---

# 📌 Output

```text
[4, 5, 6] ✅
```

---

# 🔍 What’s happening?

### 1. Generate windows

```text
[1,2,3], [2,3,4], [3,4,5], [4,5,6]
```

---

### 2. Compare each window by sum

|Window|Sum|
|---|---|
|[1,2,3]|6|
|[2,3,4]|9|
|[3,4,5]|12|
|[4,5,6]|15 ✅|

---

### 3. Return the **window itself**

👉 Not the sum — the actual subarray

---

# ⚙️ Flow

```mermaid
flowchart LR
A[int[]] --> B[boxed()]
B --> C[gather(windowSliding(k))]
C --> D[Stream<List<Integer>>]
D --> E[max(comparingInt(sum))]
E --> F[Best window]
```

---

# 🔥 If you want `int[]` instead of `List<Integer>`

```java
int[] result =
    Arrays.stream(array)
        .boxed()
        .gather(Gatherers.windowSliding(k))
        .max(Comparator.comparingInt(
            w -> w.stream().mapToInt(Integer::intValue).sum()
        ))
        .map(w -> w.stream().mapToInt(Integer::intValue).toArray())
        .orElse(new int[0]);

System.out.println(Arrays.toString(result));
```

---

# 📌 Output

```text
[4, 5, 6]
```

---

# 🧠 Why we used `Comparator.comparingInt()`

👉 Because we are comparing:

```text
List<Integer> ❌ (not directly comparable)
```

So we extract:

```text
sum → int ✅
```

---

# 🎯 Interview-Ready Answer

> To find the subarray with maximum sum using Java Gatherers, we generate sliding windows using `windowSliding(k)` and then use `max(Comparator.comparingInt(...))` to compare windows based on their sum, returning the window itself.

---

# 💡 Pro Insight (Senior-level)

👉 This approach is:

- Declarative ✅
    
- Clean ✅
    
- Expressive ✅
    

But:

- ❌ Not optimal (recomputes sum every time)
    

---

# 🚀 If you want next level

I can show you:

👉 **Custom gatherer that tracks max window in O(n)**  
👉 No repeated summing  
👉 Production-grade solution

Just say: **“optimize it”** 🔥