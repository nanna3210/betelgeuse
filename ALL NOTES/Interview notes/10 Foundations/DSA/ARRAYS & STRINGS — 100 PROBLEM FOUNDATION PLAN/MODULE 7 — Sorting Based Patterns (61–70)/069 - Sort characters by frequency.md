---
notion_page_id: 3f5db6aa-17a8-8119-a9e4-c429db232a6f
---
# 069. Sort characters by frequency

## Summary
Sort characters in a string by descending frequency.

## Pattern
Frequency map + bucket sort.

## Approach
Count frequencies, then output from highest frequency bucket.

## Step-by-Step
1. Count character frequencies.
2. Create buckets by frequency.
3. Build result from high to low.

## Example
Input: "tree"
Output: "eetr" or "eert"

## Code Skeleton (Java)
```java
String frequencySort(String s) {
    Map<Character, Integer> freq = new HashMap<>();
    for (char c : s.toCharArray()) freq.put(c, freq.getOrDefault(c, 0) + 1);
    List<Character>[] buckets = new List[s.length() + 1];
    for (char c : freq.keySet()) {
        int f = freq.get(c);
        if (buckets[f] == null) buckets[f] = new ArrayList<>();
        buckets[f].add(c);
    }
    StringBuilder sb = new StringBuilder();
    for (int i = buckets.length - 1; i >= 0; i--) {
        if (buckets[i] != null) {
            for (char c : buckets[i]) for (int j = 0; j < i; j++) sb.append(c);
        }
    }
    return sb.toString();
}
```

## Complexity
- Time: O(n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[Count frequencies] --> B[Bucket by freq]
  B --> C[Build string high->low]
```
