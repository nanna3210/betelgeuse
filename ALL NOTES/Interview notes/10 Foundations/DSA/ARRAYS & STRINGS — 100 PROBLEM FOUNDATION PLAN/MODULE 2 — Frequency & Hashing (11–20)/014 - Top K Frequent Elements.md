---
notion_page_id: 3f5db6aa-17a8-8134-b87c-f0a901ea84bf
---
# 014. Top K Frequent Elements

## Summary
Return the k most frequent values in the array.

## Pattern
Frequency map + bucket sort.

## Approach
Count frequencies, then place numbers into buckets by frequency.

## Step-by-Step
1. Build a frequency map for all values.
2. Create buckets where index = frequency.
3. Place each value into bucket[freq].
4. Scan buckets from high to low until k elements collected.

## Example
Input: nums = [1,1,1,2,2,3], k = 2
Output: [1, 2]

## Code Skeleton (Java)
```java
int[] topKFrequent(int[] nums, int k) {
    Map<Integer, Integer> freq = new HashMap<>();
    for (int x : nums) freq.put(x, freq.getOrDefault(x, 0) + 1);

    List<Integer>[] buckets = new List[nums.length + 1];
    for (int key : freq.keySet()) {
        int f = freq.get(key);
        if (buckets[f] == null) buckets[f] = new ArrayList<>();
        buckets[f].add(key);
    }

    List<Integer> res = new ArrayList<>();
    for (int i = buckets.length - 1; i >= 0 && res.size() < k; i--) {
        if (buckets[i] != null) res.addAll(buckets[i]);
    }

    int[] out = new int[k];
    for (int i = 0; i < k; i++) out[i] = res.get(i);
    return out;
}
```

## Complexity
- Time: O(n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[Count frequencies] --> B[Place into buckets]
  B --> C[Scan buckets high->low]
  C --> D[Collect k elements]
  D --> E[Return result]
```

This is a **very common interview problem**.  
There are **three popular solutions**, but the **best one uses a Min Heap (Priority Queue)**.

---

# Problem

Given an integer array `nums`, return the **k most frequent elements**.

Example

```text
nums = [1,1,1,2,2,3]
k = 2
```

Output

```text
[1,2]
```

Because

```text
1 → 3 times
2 → 2 times
3 → 1 time
```

Top 2 frequent → **1 and 2**

---

# Approach 1 — HashMap + Sorting (Easy but slower)

### Idea

1. Count frequencies using **HashMap**
    
2. Sort by frequency
    
3. Take top `k`
    

### Code

```java
import java.util.*;

public class TopKFrequent {

    public static void main(String[] args) {

        int[] nums = {1,1,1,2,2,3};
        int k = 2;

        Map<Integer,Integer> map = new HashMap<>();

        for(int num : nums)
            map.put(num, map.getOrDefault(num,0)+1);

        List<Integer> list = new ArrayList<>(map.keySet());

        list.sort((a,b) -> map.get(b) - map.get(a));

        for(int i=0;i<k;i++)
            System.out.println(list.get(i));
    }
}
```

### Complexity

|Metric|Value|
|---|---|
|Time|**O(n log n)**|
|Space|**O(n)**|

---

# Approach 2 — HashMap + Min Heap (Optimal Interview Solution)

### Idea

1. Count frequency using **HashMap**
    
2. Maintain a **min heap of size k**
    
3. Remove smallest frequency when heap exceeds k
    

---

### Code

```java
import java.util.*;

public class TopKFrequent {

    public static void main(String[] args) {

        int nums[] = {1,1,1,2,2,3};
        int k = 2;

        Map<Integer,Integer> freq = new HashMap<>();

        for(int num : nums)
            freq.put(num, freq.getOrDefault(num,0)+1);

        PriorityQueue<Integer> heap =
            new PriorityQueue<>((a,b) -> freq.get(a) - freq.get(b));

        for(int num : freq.keySet()){

            heap.add(num);

            if(heap.size() > k)
                heap.poll();
        }

        System.out.println(heap);
    }
}
```

Output

```text
[1,2]
```

---

### Visualization

```
Array
1 1 1 2 2 3

Frequency Map
1 → 3
2 → 2
3 → 1
```

Heap operations

```
add 1 → heap=[1]
add 2 → heap=[2,1]
add 3 → heap=[3,1,2]

size > k → remove smallest → remove 3
```

Final heap

```
[1,2]
```

---

# Approach 3 — Bucket Sort (Most Efficient)

Because frequency range is **0 → n**, we can use buckets.

### Steps

1. Count frequency
    
2. Create buckets
    
3. Put numbers in bucket index = frequency
    

### Code

```java
import java.util.*;

public class TopKFrequent {

    public static void main(String[] args) {

        int[] nums = {1,1,1,2,2,3};
        int k = 2;

        Map<Integer,Integer> map = new HashMap<>();

        for(int num : nums)
            map.put(num,map.getOrDefault(num,0)+1);

        List<Integer>[] bucket = new List[nums.length+1];

        for(int key : map.keySet()){

            int freq = map.get(key);

            if(bucket[freq] == null)
                bucket[freq] = new ArrayList<>();

            bucket[freq].add(key);
        }

        List<Integer> result = new ArrayList<>();

        for(int i=bucket.length-1;i>=0 && result.size()<k;i--){

            if(bucket[i] != null)
                result.addAll(bucket[i]);
        }

        System.out.println(result.subList(0,k));
    }
}
```

---

### Complexity

|Metric|Value|
|---|---|
|Time|**O(n)**|
|Space|**O(n)**|

---

# Interview Tip

If interviewer asks **Top K frequent**, think in this order:

```
1️⃣ HashMap → frequency count
2️⃣ Min Heap → keep top k
```

This is the **most common interview solution**.

---

# Similar Problems

Very similar patterns appear in interviews:

1. **Top K Frequent Words**
    
2. **K Closest Points to Origin**
    
3. **Kth Largest Element**
    
4. **Sort Characters by Frequency**
    
5. **Find K Most Frequent Numbers**
    

All use **Heap + Frequency Map**.

---

✅ Since you are practicing **frequency map problems**, the next important ones are:

- **Group Anagrams**
    
- **First Unique Character**
    
- **Longest Consecutive Sequence**
    

These are **very common interview questions**.