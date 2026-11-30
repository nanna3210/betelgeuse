---
notion_page_id: 3f5db6aa-17a8-81ba-acce-c3c4e1b0d0b5
---
# Prefix sum

## Summary
Precompute cumulative sums to answer range queries fast.

## Key Ideas
- prefix[i] = sum(0..i)
- range sum = prefix[r] - prefix[l-1]

## Practice
-# Prefix Sum — Complete Problem Pattern List

Prefix Sum is one of the highest-frequency interview concepts.

Core idea:

If:

```text
prefix[i] = sum of elements from 0 → i
```

then:

```text
sum(l → r) = prefix[r] - prefix[l-1]
```



# Basic Formula

prefix[i] = \sum_{k=0}^{i} arr[k]

Range sum:

sum(l,r)=prefix[r]-prefix[l-1]

---

# MASTER CATEGORY LIST

|Category|Difficulty|
|---|---|
|Basic Prefix Sum|Easy|
|Range Query Problems|Easy|
|Subarray Sum Problems|Medium|
|HashMap + Prefix Sum|Medium|
|Prefix Sum + Modulo|Medium|
|2D Prefix Sum|Medium|
|Prefix XOR|Medium|
|Difference Array|Medium|
|Prefix Min/Max|Medium|
|Sliding Window + Prefix|Medium|
|Monotonic + Prefix|Hard|
|DP + Prefix Sum|Hard|
|Tree Prefix Sum|Hard|
|Matrix Prefix|Hard|
|Prefix + Binary Search|Hard|

---

# 1. Simple Prefix Sum Construction

## Problem

Build prefix array.

```text
arr = [1,2,3,4]

prefix = [1,3,6,10]
```


## Code

```java
int[] prefix = new int[arr.length];

prefix[0] = arr[0];

for(int i=1;i<arr.length;i++){
    prefix[i] = prefix[i-1] + arr[i];
}
```

---

# 2. Range Sum Query

Got it, Nav — let’s make **Range Sum Query with prefix arrays** super simple and visual so it clicks right away.



## 🟢 Step 1: What’s the problem?

You have an array, say:

```
arr = [2, 4, 6, 8, 10]
```

You want to quickly answer:  
👉 “What’s the sum from index L to R?”  
Example: sum from index 1 to 3 → `4 + 6 + 8 = 18`.


## 🟡 Step 2: The slow way

Normally, you’d loop through `arr[L..R]` and add them.

- For query (1,3): add 4 + 6 + 8 → 18.
- Works, but if you have **many queries**, it’s slow.



## 🔴 Step 3: The fast trick → Prefix Array

We build a helper array where each position stores the sum up to that index.

```
prefix[0] = arr[0] = 2
prefix[1] = arr[0] + arr[1] = 2+4 = 6
prefix[2] = 2+4+6 = 12
prefix[3] = 2+4+6+8 = 20
prefix[4] = 2+4+6+8+10 = 30
```

So:

```
prefix = [2, 6, 12, 20, 30]
```



## 🟣 Step 4: Answer queries in O(1)

Formula: [ sum(L,R) = prefix[R] - prefix[L-1] ]

- If L = 0, just take `prefix[R]`.

### Example

- Query (1,3):  
    `prefix[3] - prefix[0] = 20 - 2 = 18` ✅
- Query (0,4):  
    `prefix[4] = 30` ✅
- Query (2,2):  
    `prefix[2] - prefix[1] = 12 - 6 = 6` ✅



## 📊 Why this is powerful

- Build prefix once → O(n).
- Each query → O(1).
- Total → O(n + q). Much faster than looping every time.



## 🎯 Takeaway

Prefix arrays are like a **cheat sheet**: you pre‑compute sums once, then answer any range query instantly.


![bco.dae9d4fe-30f0-4a94-909c-38be205526a5.png](.assets/obsidian-1796022676920/Interview-notes-10-Foundations-DSA-PART-1---6-Month-DSA-Master-Plan-MONTH-1---Arrays---Strings-Foundation-Week-2-ass.png)

---

# 3. Subarray Sum Equals K

VERY famous.

---

## Problem

Count subarrays whose sum = k.

---

## Key Idea

If:

prefix[j]-prefix[i]=k

Then:

prefix[i]=prefix[j]-k

Use:

- HashMap
    
- frequency map
    

---

## Code

```java
Map<Integer,Integer> map = new HashMap<>();

map.put(0,1);

int prefix = 0;
int count = 0;

for(int num : arr){

    prefix += num;

    count += map.getOrDefault(prefix-k,0);

    map.put(prefix,
        map.getOrDefault(prefix,0)+1);
}
```

---

# 4. Longest Subarray With Sum K

---

## Problem

Find longest subarray whose sum = k.

---

## Trick

Store FIRST occurrence of prefix sum.

---

## Formula

prefix[j]-prefix[i]=k

---

# 5. Count Subarrays Divisible by K

VERY important modulo variant.

---

## Formula

If:

(prefix[j]-prefix[i])\bmod k = 0

Then:

prefix[j]\bmod k = prefix[i]\bmod k

---

## Trick

Same remainder means divisible.

---

# 6. Continuous Subarray Sum

Leetcode famous.

---

## Problem

Subarray sum multiple of k.

Uses:

- modulo
    
- hashmap
    

---

# 7. Equal 0s and 1s

---

## Trick

Convert:

```text
0 → -1
1 → +1
```

Then problem becomes:

```text
subarray sum = 0
```

---

# 8. Pivot Index

---

## Problem

Find index where:

```text
left sum == right sum
```

---

## Formula

leftSum = totalSum - leftSum - arr[i]

---

# 9. Running Sum

Easy version.

---

## Example

```text
[1,2,3]

→ [1,3,6]
```

---

# 10. Product Except Self

Prefix + suffix pattern.

---

## Idea

```text
left products
right products
```

---

## Formula

ans[i]=prefix[i-1]\times suffix[i+1]

---

# 11. Prefix XOR Problems

Replace SUM with XOR.

---

# Key Property

a\oplus a = 0

---

## Formula

xor(l,r)=prefixXor[r]\oplus prefixXor[l-1]

---

# Problems

- subarray xor = k
    
- unique number
    
- maximum xor
    

---

# 12. 2D Prefix Sum

VERY important.

---

# Formula

prefix[i][j]=matrix[i][j]+top+left-diagonal

---

## Expanded Formula

P(i,j)=A(i,j)+P(i-1,j)+P(i,j-1)-P(i-1,j-1)

---

# Applications

- image processing
    
- heatmaps
    
- matrix queries
    
- game engines
    

---

# 13. Range Sum Query 2D

---

## Formula

sum = P(r2,c2)-P(r1-1,c2)-P(r2,c1-1)+P(r1-1,c1-1)

---

# 14. Difference Array

Reverse prefix sum.

---

# Trick

Instead of updating full range:

```text
[l,r] += val
```

Do:

```text
diff[l] += val
diff[r+1] -= val
```

Then take prefix.

---

# Applications

- railway bookings
    
- range updates
    
- batch processing
    

---

# 15. Car Pooling Problem

Classic difference array.

---

# Idea

Passengers enter:

- +x
    

Passengers leave:

- -x
    

Take prefix sum.

---

# 16. Maximum Size Subarray Sum Equals K

HashMap + prefix.

---

# 17. Binary Array Problems

Common trick:

```text
0 → -1
```

Used in:

- equal 0/1
    
- longest balanced subarray
    

---

# 18. Prefix Minimum

---

## Idea

```text
prefixMin[i]
```

stores smallest till i.

---

# Applications

- stock buy/sell
    
- max profit
    
- monotonic optimization
    

---

# 19. Prefix Maximum

Stores max till i.

---

# 20. Prefix Frequency

Used in:

- character frequency
    
- substring problems
    

---

# Example

```text
freq[i][26]
```

for strings.

---

# 21. Prefix Sum on Strings

---

# Example

Count vowels in range.

```text
prefix[i] = vowel count till i
```

---

# 22. Prefix GCD

---

## Formula

prefixGCD[i]=gcd(prefixGCD[i-1],arr[i])

---

# 23. Prefix AND / OR

Bit manipulation optimization.

---

# 24. Circular Prefix Sum

For circular arrays.

---

# Trick

Duplicate array.

---

# 25. Prefix Sum + Sliding Window

Hybrid optimization.

---

# Example

Maximum average subarray.

---

# 26. Prefix Sum + Binary Search

---

# Example

Find smallest subarray length.

---

# 27. Prefix Sum + Monotonic Queue

Advanced optimization.

---

# Applications

- shortest subarray ≥ k
    
- constrained subarrays
    

---

# 28. Prefix Sum + DP

VERY advanced.

---

# Applications

- partition DP
    
- knapsack optimizations
    
- interval DP
    

---

# 29. Tree Prefix Sum

Prefix concept on trees.

---

# Example

Path sum.

---

# Formula

pathSum = prefix(current)-target

---

# 30. Prefix Sum + Trie

Used in:

- XOR maximization
    
- bitwise problems
    

---

# 31. Coordinate Compression + Prefix

Used when values huge.

---

# 32. Sweep Line + Prefix

Used in:

- interval overlap
    
- skyline problems
    

---

# 33. Imos Method

Japanese competitive programming technique.

Essentially:

- difference array
    
- prefix restoration
    

---

# 34. Fenwick Tree (BIT)

Dynamic prefix sums.

---

# Operations

| Operation    | Complexity |
| ------------ | ---------- |
| Update       | O(log n)   |
| Prefix Query | O(log n)   |

---


# Most Important Prefix Problems To Master

| Problem                | Must Know |
| ---------------------- | --------- |
| Subarray Sum Equals K  | YES       |
| Longest Subarray Sum K | YES       |
| Count Divisible by K   | YES       |
| 2D Prefix Sum          | YES       |
| Difference Array       | YES       |
| Product Except Self    | YES       |
| Prefix XOR             | YES       |
| Equal 0 and 1          | YES       |
| Car Pooling            | YES       |
| Range Query            | YES       |



## 🟢 Easy Level (Foundations)

- **Prefix Sum Construction** → Build prefix array for a given list.
- **Suffix Sum Construction** → Build suffix array for a given list.
- **Range Sum Query** → Answer sum queries between L and R using prefix.
- **Sum of Suffix Subarray** → Compute sum from index i to end using suffix.
- **Equilibrium Index** → Find index where prefix sum = suffix sum.

---

## 🟡 Medium Level (Applications)

- **Maximum Subarray Sum (Kadane + Prefix)** → Use prefix sums to compute max subarray sum.
- **Range Update Queries** → Apply multiple updates efficiently with prefix difference array.
- **Subarray Sum Equals K** → Count subarrays with sum = K using prefix + hashmap.
- **Minimum Difference Partition** → Split array into two parts with minimal sum difference.
- **Longest Subarray with Equal Prefix and Suffix Sum** → Use both arrays to check balance.

---

## 🔴 Hard Level (Advanced Patterns)

- **Maximum Sum Circular Subarray** → Combine prefix + suffix to handle wrap‑around.
- **Subarray Sum Queries with Updates** → Dynamic queries with prefix/suffix + Fenwick/Segment tree.
- **Maximum Product Subarray with Prefix/Suffix** → Track prefix/suffix products for tricky negatives.
- **Partition Array into K Equal Sum Subsets** → Use prefix/suffix sums for pruning in backtracking.
- **Balance Point in 2D Matrix** → Extend prefix/suffix to 2D arrays for matrix queries.

---

## 🎯 Roadmap

1. Start with **easy construction + range queries**.
2. Move to **medium applications** (equilibrium, partition, subarray sums).
3. Finally tackle **hard problems** (circular arrays, dynamic queries, 2D extensions).

This progression ensures you **first master the mechanics**, then **apply them to real problems**, and finally **extend them to advanced scenarios**.

---

Would you like me to **pick one medium‑level problem (like equilibrium index or subarray sum = K)** and walk you through the **step‑by‑step solution with code**, so you see how prefix/suffix arrays are applied in practice?