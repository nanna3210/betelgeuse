---
notion_page_id: 3f5db6aa-17a8-81ab-9baf-f5e75ee6844a
---
# Coding Interview Templates + Essential 500 LeetCode Problems

> **How to use:** Each section = one **template (pattern)** in Java → *when to use it* → the **LeetCode problems** solved with it.
> Tick the checkbox as you finish. Total across all sections = **500 problems**.
> Legend: **E** Easy, **M** Medium, **H** Hard, 🔒 = LeetCode Premium (look for a free equivalent or skip).
> Numbers are from memory of the LeetCode catalogue; always confirm by searching the title.

---

## 0. Pattern Cheat-Sheet (recognise the template from the problem statement)

| If the problem says... | Think... | Section |
|---|---|---|
| in-place, remove/move/partition, keep only elements satisfying a condition | read/write pointers | 1 |
| sorted array, pair/triplet sum, palindrome, from both ends | opposite-end two pointers | 2 |
| linked list middle / cycle / k-th from end | fast & slow, reversal | 3 |
| subarray/substring of fixed length k | fixed sliding window | 4 |
| longest/shortest substring with a constraint | variable sliding window | 5 |
| subarray sum equals k, range sum queries | prefix sum + hashmap | 6 |
| count / group / duplicates / anagram | hashing | 7 |
| numbers in range [1..n], missing/duplicate | cyclic sort | 8 |
| sorted input, O(log n), "minimum max" / "maximum min" | binary search (on index or answer) | 9 |
| k-th element, ordering tricks | sorting / quickselect / merge sort | 10 |
| next greater/smaller, histogram, span | monotonic stack | 11 |
| parentheses, expression evaluation, nested decoding | stack parsing | 12 |
| sliding window max/min, DP optimisation with window | monotonic deque | 13 |
| overlapping ranges, meetings, calendars | intervals | 14 |
| top-k, streaming median, merge k sorted, scheduling | heap | 15 |
| tree traversal / path / depth | tree DFS/BFS | 16 |
| BST property, sorted order | BST inorder | 17 |
| grid islands, shortest steps, connected region | graph BFS/DFS | 18 |
| prerequisites, ordering, dependencies | topological sort | 19 |
| connected components, "are x and y connected", merging groups | union-find | 20 |
| weighted shortest path | Dijkstra / Bellman-Ford / Floyd | 21 |
| all combinations / permutations / subsets / board puzzles | backtracking | 22 |
| optimal count / min / max with overlapping subproblems | DP (23-31) | 23-31 |
| local choice is provably optimal, scheduling, jumping | greedy | 32 |
| prefix search, dictionary of words | trie | 33 |
| XOR, single number, powers of two, masks | bit manipulation | 34 |
| digits, primes, gcd, overflow | math | 35 |
| rotate/spiral/zero matrix | matrix | 36 |
| pattern matching, palindromes, formatting | strings | 37 |
| "Design a ..." data structure | design | 38 |
| range sum with updates, count smaller after | BIT / segment tree | 39 |

---

## 1. Two Pointers - Same Direction (Read/Write Pointer, Partition, In-Place Filter)

**Use when:** modify the array in place, keep elements satisfying a condition, move zeroes/values to one side, remove duplicates.
**Idea:** `i` scans every element, `j` marks the next write position (boundary of the "kept" region). **Time O(n), Space O(1).**

```java
// Template A: filter / partition (your template)
int j = 0;
for (int i = 0; i < nums.length; i++) {
    if (condition(nums[i])) {          // useful element
        swap(nums, i, j);              // or: nums[j] = nums[i];
        j++;
    }
}
// nums[0..j) holds the kept elements

// Template B: sorted dedupe, allow at most k copies (k=1 -> #26, k=2 -> #80)
int j = 0;
for (int x : nums)
    if (j < k || x != nums[j - k]) nums[j++] = x;

// Template C: Dutch National Flag (3-way partition) - #75
int lo = 0, mid = 0, hi = n - 1;
while (mid <= hi) {
    if (a[mid] == 0)      swap(a, lo++, mid++);
    else if (a[mid] == 2) swap(a, mid, hi--);
    else                  mid++;
}

// Template D: merge from the back (no extra space) - #88
int i = m - 1, j = n - 1, k = m + n - 1;
while (j >= 0) nums1[k--] = (i >= 0 && nums1[i] > nums2[j]) ? nums1[i--] : nums2[j--];

// Template E: rotate via triple reverse - #189
reverse(a, 0, n - 1); reverse(a, 0, k - 1); reverse(a, k, n - 1);   // k %= n first
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 283 | Move Zeroes | E | Template A (swap) |
| ☐ 26 | Remove Duplicates from Sorted Array | E | Template B, k=1 |
| ☐ 80 | Remove Duplicates from Sorted Array II | M | Template B, k=2 |
| ☐ 27 | Remove Element | E | Template A |
| ☐ 75 | Sort Colors | M | Template C |
| ☐ 905 | Sort Array By Parity | E | partition even/odd |
| ☐ 922 | Sort Array By Parity II | E | two write pointers (even/odd idx) |
| ☐ 2161 | Partition Array According to Given Pivot | M | stable 3-way partition |
| ☐ 1089 | Duplicate Zeros | E | read/write from back |
| ☐ 189 | Rotate Array | M | Template E |
| ☐ 977 | Squares of a Sorted Array | E | fill result from the back |
| ☐ 88 | Merge Sorted Array | E | Template D |
| ☐ 443 | String Compression | M | read/write on chars |
| ☐ 844 | Backspace String Compare | E | write pointer as stack |

---

## 2. Two Pointers - Opposite Ends

**Use when:** sorted array (or sortable), pair/triplet with target sum, palindromes, maximise area between two bars.
**Idea:** `l` at start, `r` at end; move the pointer that can improve the answer. **Time O(n) (+ sort), Space O(1).**

```java
int l = 0, r = n - 1;
while (l < r) {
    int sum = a[l] + a[r];
    if (sum == target) { /* record */ l++; r--; }
    else if (sum < target) l++;
    else r--;
}

// 3Sum skeleton: sort, fix i, two-pointer the rest, skip duplicates
Arrays.sort(a);
for (int i = 0; i < n - 2; i++) {
    if (i > 0 && a[i] == a[i - 1]) continue;
    int l = i + 1, r = n - 1;
    while (l < r) {
        int s = a[i] + a[l] + a[r];
        if (s == 0) { res.add(List.of(a[i], a[l], a[r]));
                      while (l < r && a[l] == a[l + 1]) l++;
                      while (l < r && a[r] == a[r - 1]) r--;
                      l++; r--; }
        else if (s < 0) l++; else r--;
    }
}
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 167 | Two Sum II - Input Array Is Sorted | M | base template |
| ☐ 15 | 3Sum | M | sort + skip dups |
| ☐ 16 | 3Sum Closest | M | track min diff |
| ☐ 18 | 4Sum | M | extra outer loop |
| ☐ 11 | Container With Most Water | M | move shorter side |
| ☐ 42 | Trapping Rain Water | H | leftMax/rightMax |
| ☐ 125 | Valid Palindrome | E | skip non-alnum |
| ☐ 680 | Valid Palindrome II | E | one skip allowed |
| ☐ 344 | Reverse String | E | swap ends |
| ☐ 392 | Is Subsequence | E | two pointers on s,t |
| ☐ 881 | Boats to Save People | M | sort, heaviest + lightest |
| ☐ 611 | Valid Triangle Number | M | fix largest, two-pointer |

---

## 3. Fast & Slow Pointers + Linked List Manipulation

**Use when:** cycle detection, middle of list, k-th from end, palindrome list; plus reversal/merge/dummy-node operations.
**Time O(n), Space O(1).**

```java
// Fast & slow (cycle / middle)
ListNode slow = head, fast = head;
while (fast != null && fast.next != null) {
    slow = slow.next;
    fast = fast.next.next;
    if (slow == fast) { /* cycle: reset slow=head, move both 1 step until meet = cycle start (#142) */ }
}
// when loop ends without cycle, slow = middle (second middle for even length)

// Reverse a list
ListNode prev = null, cur = head;
while (cur != null) { ListNode nxt = cur.next; cur.next = prev; prev = cur; cur = nxt; }
return prev;

// Dummy-node (delete / merge / partition)
ListNode dummy = new ListNode(0, head), tail = dummy;
// ... tail.next = chosenNode; tail = tail.next; ...
return dummy.next;

// Remove n-th from end: gap of n between two pointers
ListNode f = dummy, s = dummy;
for (int i = 0; i <= n; i++) f = f.next;
while (f != null) { f = f.next; s = s.next; }
s.next = s.next.next;
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 141 | Linked List Cycle | E | fast/slow |
| ☐ 142 | Linked List Cycle II | M | cycle start |
| ☐ 202 | Happy Number | E | cycle in number sequence |
| ☐ 876 | Middle of the Linked List | E | |
| ☐ 234 | Palindrome Linked List | E | middle + reverse half |
| ☐ 143 | Reorder List | M | middle + reverse + merge |
| ☐ 19 | Remove Nth Node From End of List | M | gap pointers |
| ☐ 160 | Intersection of Two Linked Lists | E | switch heads |
| ☐ 61 | Rotate List | M | make circular |
| ☐ 148 | Sort List | M | merge sort on list |
| ☐ 2095 | Delete the Middle Node of a Linked List | M | |
| ☐ 2130 | Maximum Twin Sum of a Linked List | M | reverse second half |
| ☐ 206 | Reverse Linked List | E | |
| ☐ 92 | Reverse Linked List II | M | reverse sub-range |
| ☐ 25 | Reverse Nodes in k-Group | H | |
| ☐ 24 | Swap Nodes in Pairs | M | |
| ☐ 21 | Merge Two Sorted Lists | E | dummy node |
| ☐ 23 | Merge k Sorted Lists | H | heap / divide & conquer |
| ☐ 2 | Add Two Numbers | M | carry |
| ☐ 445 | Add Two Numbers II | M | stack or reverse |
| ☐ 138 | Copy List with Random Pointer | M | interleave / map |
| ☐ 86 | Partition List | M | two dummy lists |
| ☐ 82 | Remove Duplicates from Sorted List II | M | |
| ☐ 328 | Odd Even Linked List | M | |

---

## 4. Sliding Window - Fixed Size

**Use when:** "subarray/substring of length k". **Idea:** add the entering element, remove the leaving one. **Time O(n).**

```java
int sum = 0, best = Integer.MIN_VALUE;
for (int i = 0; i < n; i++) {
    sum += a[i];                           // enter
    if (i >= k) sum -= a[i - k];           // leave
    if (i >= k - 1) best = Math.max(best, sum);
}
// For anagram/permutation windows keep int[26] counts + a "matches" counter.
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 643 | Maximum Average Subarray I | E | |
| ☐ 1456 | Maximum Number of Vowels in a Substring of Given Length | M | |
| ☐ 567 | Permutation in String | M | count array |
| ☐ 438 | Find All Anagrams in a String | M | |
| ☐ 1423 | Maximum Points You Can Obtain from Cards | M | window of n-k in middle |
| ☐ 1052 | Grumpy Bookstore Owner | M | |
| ☐ 2461 | Maximum Sum of Distinct Subarrays With Length K | M | set/map in window |
| ☐ 480 | Sliding Window Median | H | two heaps / multiset |

---

## 5. Sliding Window - Variable Size

**Use when:** longest/shortest/count of subarray or substring meeting a condition (positive numbers or character constraints).
**Idea:** expand `r`; while window invalid, shrink `l`. **Time O(n).**

```java
// Longest valid window
int l = 0, best = 0;
Map<Character,Integer> cnt = new HashMap<>();
for (int r = 0; r < s.length(); r++) {
    cnt.merge(s.charAt(r), 1, Integer::sum);          // add right
    while (invalid(cnt)) {                            // shrink
        cnt.merge(s.charAt(l), -1, Integer::sum);
        l++;
    }
    best = Math.max(best, r - l + 1);
}

// Shortest valid window: update answer INSIDE the while (valid) loop, then shrink.
// "Exactly K" = atMost(K) - atMost(K-1)   (#992, #930, #1248)
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 3 | Longest Substring Without Repeating Characters | M | |
| ☐ 76 | Minimum Window Substring | H | shortest valid |
| ☐ 209 | Minimum Size Subarray Sum | M | shortest valid |
| ☐ 424 | Longest Repeating Character Replacement | M | window - maxFreq <= k |
| ☐ 904 | Fruit Into Baskets | M | at most 2 distinct |
| ☐ 340 | Longest Substring with At Most K Distinct Characters 🔒 | M | |
| ☐ 713 | Subarray Product Less Than K | M | count windows |
| ☐ 930 | Binary Subarrays With Sum | M | atMost trick |
| ☐ 1004 | Max Consecutive Ones III | M | |
| ☐ 992 | Subarrays with K Different Integers | H | atMost(K)-atMost(K-1) |
| ☐ 1248 | Count Number of Nice Subarrays | M | atMost trick |
| ☐ 395 | Longest Substring with At Least K Repeating Characters | M | |
| ☐ 1493 | Longest Subarray of 1's After Deleting One Element | M | |
| ☐ 2024 | Maximize the Confusion of an Exam | M | |
| ☐ 1695 | Maximum Erasure Value | M | |
| ☐ 1358 | Number of Substrings Containing All Three Characters | M | |
| ☐ 1658 | Minimum Operations to Reduce X to Zero | M | longest middle window |
| ☐ 30 | Substring with Concatenation of All Words | H | word-level window |

---

## 6. Prefix Sum, Difference Array, Kadane

**Use when:** many range-sum queries, "subarray sum equals k", subarray divisible by k, product except self.
**Idea:** `sum(i..j) = pre[j+1] - pre[i]`; store seen prefix values in a HashMap. **Time O(n).**

```java
// Subarray sum equals k (works with negatives)
Map<Integer,Integer> seen = new HashMap<>();
seen.put(0, 1);
int pre = 0, ans = 0;
for (int x : nums) {
    pre += x;
    ans += seen.getOrDefault(pre - k, 0);
    seen.merge(pre, 1, Integer::sum);
}

// Prefix array
int[] pre = new int[n + 1];
for (int i = 0; i < n; i++) pre[i + 1] = pre[i] + a[i];

// 2D prefix: pre[i+1][j+1] = a[i][j] + pre[i][j+1] + pre[i+1][j] - pre[i][j]

// Difference array: diff[l] += v; diff[r+1] -= v; then prefix-sum diff.

// Kadane (max subarray)
int cur = nums[0], best = nums[0];
for (int i = 1; i < n; i++) { cur = Math.max(nums[i], cur + nums[i]); best = Math.max(best, cur); }

// Remainder trick (#523, #974): key = ((pre % k) + k) % k
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 560 | Subarray Sum Equals K | M | core template |
| ☐ 523 | Continuous Subarray Sum | M | remainder map |
| ☐ 525 | Contiguous Array | M | 0 -> -1, sum map |
| ☐ 974 | Subarray Sums Divisible by K | M | |
| ☐ 303 | Range Sum Query - Immutable | E | |
| ☐ 304 | Range Sum Query 2D - Immutable | M | 2D prefix |
| ☐ 238 | Product of Array Except Self | M | prefix/suffix product |
| ☐ 724 | Find Pivot Index | E | |
| ☐ 53 | Maximum Subarray | M | Kadane |
| ☐ 152 | Maximum Product Subarray | M | track max & min |
| ☐ 918 | Maximum Sum Circular Subarray | M | total - minSubarray |
| ☐ 325 | Maximum Size Subarray Sum Equals k 🔒 | M | first-index map |
| ☐ 1074 | Number of Submatrices That Sum to Target | H | 2D -> 1D + #560 |
| ☐ 1094 | Car Pooling | M | difference array |
| ☐ 1590 | Make Sum Divisible by P | M | |
| ☐ 1749 | Maximum Absolute Sum of Any Subarray | M | |

---

## 7. Hashing / Frequency Counting / Grouping

**Use when:** O(1) lookup, count occurrences, detect duplicates, group by canonical key. **Time O(n).**

```java
// Complement lookup (Two Sum)
Map<Integer,Integer> idx = new HashMap<>();
for (int i = 0; i < n; i++) {
    Integer j = idx.get(target - a[i]);
    if (j != null) return new int[]{j, i};
    idx.put(a[i], i);
}

// Group by canonical key (anagrams)
Map<String,List<String>> g = new HashMap<>();
for (String s : strs) { char[] c = s.toCharArray(); Arrays.sort(c); g.computeIfAbsent(new String(c), k -> new ArrayList<>()).add(s); }

// Frequency array for lowercase letters
int[] f = new int[26]; for (char ch : s.toCharArray()) f[ch - 'a']++;

// Longest consecutive sequence: only start counting at x where x-1 is NOT in set
for (int x : set) if (!set.contains(x - 1)) { int y = x; while (set.contains(y + 1)) y++; best = Math.max(best, y - x + 1); }
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 1 | Two Sum | E | |
| ☐ 49 | Group Anagrams | M | |
| ☐ 242 | Valid Anagram | E | |
| ☐ 217 | Contains Duplicate | E | |
| ☐ 128 | Longest Consecutive Sequence | M | set |
| ☐ 36 | Valid Sudoku | M | 3 sets of seen |
| ☐ 454 | 4Sum II | M | split into pairs |
| ☐ 347 | Top K Frequent Elements | M | map + bucket/heap |
| ☐ 387 | First Unique Character in a String | E | |
| ☐ 383 | Ransom Note | E | |
| ☐ 205 | Isomorphic Strings | E | two maps |
| ☐ 290 | Word Pattern | E | |
| ☐ 169 | Majority Element | E | map or Boyer-Moore |
| ☐ 229 | Majority Element II | M | Boyer-Moore, 2 candidates |
| ☐ 380 | Insert Delete GetRandom O(1) | M | map + list |
| ☐ 692 | Top K Frequent Words | M | |
| ☐ 451 | Sort Characters By Frequency | M | |
| ☐ 349 | Intersection of Two Arrays | E | |

---

## 8. Cyclic Sort (values in range 1..n / 0..n)

**Use when:** array contains numbers in `[1..n]`, find missing/duplicate in O(n) time and O(1) space. **Idea:** put value `v` at index `v-1`.

```java
int i = 0;
while (i < n) {
    int correct = nums[i] - 1;
    if (nums[i] > 0 && nums[i] <= n && nums[correct] != nums[i]) swap(nums, i, correct);
    else i++;
}
// second pass: first index where nums[i] != i+1 reveals missing / duplicate
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 268 | Missing Number | E | also XOR / sum |
| ☐ 287 | Find the Duplicate Number | M | also Floyd cycle |
| ☐ 41 | First Missing Positive | H | classic |
| ☐ 442 | Find All Duplicates in an Array | M | |
| ☐ 448 | Find All Numbers Disappeared in an Array | E | |

---

## 9. Binary Search (classic, lower-bound, search on answer)

**Use when:** sorted / rotated / monotonic data, or the answer lies in a range and feasibility is monotonic ("minimum largest", "maximum smallest", "minimum days/speed"). **Time O(log n)** (answer-search: O(n log range)).

```java
// A) Classic exact search
int lo = 0, hi = n - 1;
while (lo <= hi) {
    int mid = lo + (hi - lo) / 2;
    if (a[mid] == t) return mid;
    else if (a[mid] < t) lo = mid + 1;
    else hi = mid - 1;
}

// B) Lower bound: first index where ok(i) is true (insert position, first bad version, peak)
int lo = 0, hi = n;                       // hi = n means "not found"
while (lo < hi) {
    int mid = lo + (hi - lo) / 2;
    if (ok(mid)) hi = mid; else lo = mid + 1;
}
return lo;

// C) Binary search on the ANSWER (min value such that feasible)
int lo = minPossible, hi = maxPossible;
while (lo < hi) {
    int mid = lo + (hi - lo) / 2;
    if (feasible(mid)) hi = mid; else lo = mid + 1;
}
return lo;
// feasible() is usually a greedy O(n) check (days to ship, splitting array, bouquets...)

// D) Rotated array: decide which half is sorted, then check if target is inside it.
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 704 | Binary Search | E | A |
| ☐ 35 | Search Insert Position | E | B |
| ☐ 34 | Find First and Last Position of Element in Sorted Array | M | B twice |
| ☐ 33 | Search in Rotated Sorted Array | M | D |
| ☐ 81 | Search in Rotated Sorted Array II | M | duplicates |
| ☐ 153 | Find Minimum in Rotated Sorted Array | M | |
| ☐ 154 | Find Minimum in Rotated Sorted Array II | H | duplicates |
| ☐ 162 | Find Peak Element | M | |
| ☐ 74 | Search a 2D Matrix | M | flatten index |
| ☐ 240 | Search a 2D Matrix II | M | staircase |
| ☐ 278 | First Bad Version | E | B |
| ☐ 374 | Guess Number Higher or Lower | E | |
| ☐ 367 | Valid Perfect Square | E | |
| ☐ 69 | Sqrt(x) | E | |
| ☐ 50 | Pow(x, n) | M | fast power |
| ☐ 875 | Koko Eating Bananas | M | C |
| ☐ 1011 | Capacity To Ship Packages Within D Days | M | C |
| ☐ 410 | Split Array Largest Sum | H | C (or DP) |
| ☐ 1482 | Minimum Number of Days to Make m Bouquets | M | C |
| ☐ 1552 | Magnetic Force Between Two Balls | M | C (maximise min) |
| ☐ 4 | Median of Two Sorted Arrays | H | partition binary search |
| ☐ 719 | Find K-th Smallest Pair Distance | H | C + two pointers |
| ☐ 378 | Kth Smallest Element in a Sorted Matrix | M | C or heap |
| ☐ 981 | Time Based Key-Value Store | M | floor search |
| ☐ 852 | Peak Index in a Mountain Array | M | |
| ☐ 540 | Single Element in a Sorted Array | M | index parity |

---

## 10. Sorting, Quickselect, Merge-Sort Counting

**Use when:** k-th largest in O(n) average, custom ordering, counting inversions / smaller-after-self.

```java
// Custom comparator (avoid a-b overflow)
Arrays.sort(arr, (x, y) -> Integer.compare(x[0], y[0]));
Arrays.sort(strs, (a, b) -> (b + a).compareTo(a + b));        // #179 Largest Number

// Quickselect: k-th smallest (0-indexed k)  -- randomise pivot in real code
int select(int[] a, int l, int r, int k) {
    int p = a[r], i = l;
    for (int j = l; j < r; j++) if (a[j] < p) swap(a, i++, j);
    swap(a, i, r);
    if (i == k) return a[i];
    return i < k ? select(a, i + 1, r, k) : select(a, l, i - 1, k);
}

// Merge sort with counting of cross pairs (#315, #493, #327)
void sort(int[] a, int l, int r) {
    if (l >= r) return;
    int m = (l + r) >>> 1;
    sort(a, l, m); sort(a, m + 1, r);
    // count pairs (i in left, j in right) with two pointers BEFORE merging
    merge(a, l, m, r);
}

// Bucket sort for frequencies: List<Integer>[] bucket = new List[n + 1];
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 215 | Kth Largest Element in an Array | M | quickselect / heap |
| ☐ 912 | Sort an Array | M | implement merge/quick sort |
| ☐ 315 | Count of Smaller Numbers After Self | H | merge sort / BIT |
| ☐ 493 | Reverse Pairs | H | merge sort count |
| ☐ 179 | Largest Number | M | custom comparator |
| ☐ 1122 | Relative Sort Array | E | counting sort |
| ☐ 164 | Maximum Gap | M | bucket / radix |
| ☐ 274 | H-Index | M | counting |
| ☐ 973 | K Closest Points to Origin | M | quickselect / heap |

---

## 11. Monotonic Stack

**Use when:** next/previous greater or smaller element, spans, histogram rectangles, "remove k digits to get smallest". **Time O(n).**

```java
// Next greater element (indices on stack, values decreasing)
Deque<Integer> st = new ArrayDeque<>();
int[] res = new int[n]; Arrays.fill(res, -1);
for (int i = 0; i < n; i++) {
    while (!st.isEmpty() && a[st.peek()] < a[i]) res[st.pop()] = a[i];
    st.push(i);
}
// Circular array: loop i from 0..2n-1 and use i % n.

// Largest rectangle in histogram (increasing stack, sentinel 0 at the end)
for (int i = 0; i <= n; i++) {
    int h = (i == n) ? 0 : heights[i];
    while (!st.isEmpty() && heights[st.peek()] > h) {
        int height = heights[st.pop()];
        int left = st.isEmpty() ? -1 : st.peek();
        best = Math.max(best, height * (i - left - 1));
    }
    st.push(i);
}

// Lexicographically smallest after removals (#402, #316, #1673): pop while top > cur and removals/availability allow.
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 739 | Daily Temperatures | M | |
| ☐ 496 | Next Greater Element I | E | |
| ☐ 503 | Next Greater Element II | M | circular |
| ☐ 84 | Largest Rectangle in Histogram | H | |
| ☐ 85 | Maximal Rectangle | H | histogram per row |
| ☐ 901 | Online Stock Span | M | |
| ☐ 907 | Sum of Subarray Minimums | M | left/right boundaries |
| ☐ 2104 | Sum of Subarray Ranges | M | |
| ☐ 316 | Remove Duplicate Letters | M | |
| ☐ 402 | Remove K Digits | M | |
| ☐ 456 | 132 Pattern | M | |
| ☐ 1673 | Find the Most Competitive Subsequence | M | |
| ☐ 962 | Maximum Width Ramp | M | |
| ☐ 581 | Shortest Unsorted Continuous Subarray | M | |
| ☐ 769 | Max Chunks To Make Sorted | M | |
| ☐ 735 | Asteroid Collision | M | |

---

## 12. Stack - Matching, Parsing, Expression Evaluation

**Use when:** balanced brackets, nested structures, calculators, undo/backspace, simulating recursion.

```java
// Balanced parentheses
Deque<Character> st = new ArrayDeque<>();
for (char c : s.toCharArray()) {
    if (c == '(' || c == '[' || c == '{') st.push(c);
    else {
        if (st.isEmpty()) return false;
        char o = st.pop();
        if ((c == ')' && o != '(') || (c == ']' && o != '[') || (c == '}' && o != '{')) return false;
    }
}
return st.isEmpty();

// Basic Calculator II (+ - * /)
char op = '+'; int num = 0; Deque<Integer> st = new ArrayDeque<>();
for (int i = 0; i < s.length(); i++) {
    char c = s.charAt(i);
    if (Character.isDigit(c)) num = num * 10 + (c - '0');
    if ((!Character.isDigit(c) && c != ' ') || i == s.length() - 1) {
        if (op == '+') st.push(num);
        else if (op == '-') st.push(-num);
        else if (op == '*') st.push(st.pop() * num);
        else st.push(st.pop() / num);
        op = c; num = 0;
    }
}
// Calculator with parentheses (#224): push (result, sign) on '(' and restore on ')'.
// Decode String (#394): two stacks (counts, partial strings).
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 20 | Valid Parentheses | E | |
| ☐ 155 | Min Stack | M | |
| ☐ 150 | Evaluate Reverse Polish Notation | M | |
| ☐ 224 | Basic Calculator | H | |
| ☐ 227 | Basic Calculator II | M | |
| ☐ 772 | Basic Calculator III 🔒 | H | |
| ☐ 394 | Decode String | M | |
| ☐ 71 | Simplify Path | M | |
| ☐ 232 | Implement Queue using Stacks | E | |
| ☐ 225 | Implement Stack using Queues | E | |
| ☐ 946 | Validate Stack Sequences | M | |
| ☐ 921 | Minimum Add to Make Parentheses Valid | M | |
| ☐ 32 | Longest Valid Parentheses | H | |
| ☐ 678 | Valid Parenthesis String | M | greedy range |
| ☐ 1249 | Minimum Remove to Make Valid Parentheses | M | |
| ☐ 636 | Exclusive Time of Functions | M | |
| ☐ 895 | Maximum Frequency Stack | H | |
| ☐ 1190 | Reverse Substrings Between Each Pair of Parentheses | M | |

---

## 13. Monotonic Deque (Sliding Window Max/Min, DP Optimisation)

**Use when:** max/min of every window in O(n); DP where `dp[i]` depends on the best of `dp[i-k..i-1]`.

```java
Deque<Integer> dq = new ArrayDeque<>();            // indices, values decreasing
for (int i = 0; i < n; i++) {
    while (!dq.isEmpty() && dq.peekFirst() <= i - k) dq.pollFirst();      // out of window
    while (!dq.isEmpty() && a[dq.peekLast()] < a[i]) dq.pollLast();        // keep decreasing
    dq.offerLast(i);
    if (i >= k - 1) res[i - k + 1] = a[dq.peekFirst()];
}
// Variable window with two deques (max and min) -> #1438
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 239 | Sliding Window Maximum | H | |
| ☐ 862 | Shortest Subarray with Sum at Least K | H | deque on prefix sums |
| ☐ 1438 | Longest Continuous Subarray With Absolute Diff <= Limit | M | two deques |
| ☐ 1696 | Jump Game VI | M | DP + deque |
| ☐ 649 | Dota2 Senate | M | two queues |

---

## 14. Intervals / Sweep Line

**Use when:** merging, inserting, counting overlaps, scheduling. **Almost always: sort by start (or end), then one pass.**

```java
// Merge intervals
Arrays.sort(iv, (a, b) -> Integer.compare(a[0], b[0]));
List<int[]> res = new ArrayList<>();
int[] cur = iv[0];
for (int i = 1; i < iv.length; i++) {
    if (iv[i][0] <= cur[1]) cur[1] = Math.max(cur[1], iv[i][1]);
    else { res.add(cur); cur = iv[i]; }
}
res.add(cur);

// Min meeting rooms: sort by start + min-heap of end times
PriorityQueue<Integer> ends = new PriorityQueue<>();
for (int[] m : iv) { if (!ends.isEmpty() && ends.peek() <= m[0]) ends.poll(); ends.offer(m[1]); }
return ends.size();

// Max non-overlapping (greedy): sort by END, keep if start >= lastEnd (#435, #452)

// Sweep line: events (time, +1/-1) sorted; running count = overlap
// Calendar (#729/#731): TreeMap floorKey/ceilingKey or booking list overlap test: s < e2 && s2 < e
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 56 | Merge Intervals | M | |
| ☐ 57 | Insert Interval | M | |
| ☐ 252 | Meeting Rooms 🔒 | E | |
| ☐ 253 | Meeting Rooms II 🔒 | M | heap / sweep |
| ☐ 435 | Non-overlapping Intervals | M | sort by end |
| ☐ 452 | Minimum Number of Arrows to Burst Balloons | M | |
| ☐ 986 | Interval List Intersections | M | two pointers |
| ☐ 1288 | Remove Covered Intervals | M | |
| ☐ 759 | Employee Free Time 🔒 | H | |
| ☐ 729 | My Calendar I | M | |
| ☐ 731 | My Calendar II | M | |
| ☐ 218 | The Skyline Problem | H | sweep + heap |
| ☐ 715 | Range Module | H | TreeMap |
| ☐ 1353 | Maximum Number of Events That Can Be Attended | M | greedy + heap |
| ☐ 1235 | Maximum Profit in Job Scheduling | H | DP + binary search |

---

## 15. Heap / Priority Queue (Top-K, Two Heaps, Scheduling, k-way Merge)

**Use when:** top/bottom k, running median, repeatedly take min/max, merge k sorted streams, greedy with "best available".
**Time O(n log k).**

```java
// Top-k largest: min-heap of size k
PriorityQueue<Integer> pq = new PriorityQueue<>();
for (int x : a) { pq.offer(x); if (pq.size() > k) pq.poll(); }
return pq.peek();

// Top-k frequent: heap on entries
PriorityQueue<Map.Entry<Integer,Integer>> h = new PriorityQueue<>((x, y) -> x.getValue() - y.getValue());

// Two heaps: running median
PriorityQueue<Integer> lo = new PriorityQueue<>(Collections.reverseOrder()); // max-heap (small half)
PriorityQueue<Integer> hi = new PriorityQueue<>();                           // min-heap (large half)
void add(int x) { lo.offer(x); hi.offer(lo.poll()); if (hi.size() > lo.size()) lo.offer(hi.poll()); }
double median() { return lo.size() > hi.size() ? lo.peek() : (lo.peek() + hi.peek()) / 2.0; }

// k-way merge: heap of {value, listIndex, elemIndex}; pop min, push next from the same list.

// Greedy + heap pattern (#502 IPO, #871 Refuel): sort by one key, push eligible items into heap, take best.
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 703 | Kth Largest Element in a Stream | E | |
| ☐ 295 | Find Median from Data Stream | H | two heaps |
| ☐ 1834 | Single-Threaded CPU | M | sort by start + heap by duration |
| ☐ 373 | Find K Pairs with Smallest Sums | M | |
| ☐ 355 | Design Twitter | M | merge k feeds |
| ☐ 621 | Task Scheduler | M | |
| ☐ 767 | Reorganize String | M | |
| ☐ 1046 | Last Stone Weight | E | |
| ☐ 502 | IPO | H | |
| ☐ 264 | Ugly Number II | M | |
| ☐ 407 | Trapping Rain Water II | H | |
| ☐ 1642 | Furthest Building You Can Reach | M | |
| ☐ 1167 | Minimum Cost to Connect Sticks 🔒 | M | |
| ☐ 846 | Hand of Straights | M | |
| ☐ 871 | Minimum Number of Refueling Stops | H | |
| ☐ 857 | Minimum Cost to Hire K Workers | H | |
| ☐ 2542 | Maximum Subsequence Score | M | |
| ☐ 1405 | Longest Happy String | M | |

---

## 16. Binary Tree - DFS (Recursion) and BFS (Level Order)

**Use when:** any tree question. Decide: *top-down* (pass info down as parameters) or *bottom-up* (return info up, update a global answer).

```java
// Bottom-up DFS with global answer (diameter #543, max path sum #124)
int best = 0;
int dfs(TreeNode n) {
    if (n == null) return 0;
    int l = dfs(n.left), r = dfs(n.right);
    best = Math.max(best, l + r);             // answer passing THROUGH n
    return 1 + Math.max(l, r);                // value returned to parent
}

// Top-down: pass state down (path sum, max so far -> #1448, #112, #129)
void dfs(TreeNode n, int sumSoFar) { if (n == null) return; ...; dfs(n.left, ...); dfs(n.right, ...); }

// BFS level order
Queue<TreeNode> q = new ArrayDeque<>(); q.offer(root);
while (!q.isEmpty()) {
    int sz = q.size();
    for (int i = 0; i < sz; i++) {
        TreeNode n = q.poll();
        if (n.left != null) q.offer(n.left);
        if (n.right != null) q.offer(n.right);
    }
}

// LCA: if (root == p || root == q || root == null) return root;
//      l = lca(left), r = lca(right); return (l != null && r != null) ? root : (l != null ? l : r);

// Build from traversals: preorder[0] = root, find its index in inorder (HashMap), recurse on slices.

// Iterative inorder
Deque<TreeNode> st = new ArrayDeque<>(); TreeNode cur = root;
while (cur != null || !st.isEmpty()) {
    while (cur != null) { st.push(cur); cur = cur.left; }
    cur = st.pop(); /* visit */ cur = cur.right;
}
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 94 | Binary Tree Inorder Traversal | E | iterative too |
| ☐ 144 | Binary Tree Preorder Traversal | E | |
| ☐ 145 | Binary Tree Postorder Traversal | E | |
| ☐ 102 | Binary Tree Level Order Traversal | M | BFS |
| ☐ 107 | Binary Tree Level Order Traversal II | M | |
| ☐ 103 | Binary Tree Zigzag Level Order Traversal | M | |
| ☐ 199 | Binary Tree Right Side View | M | |
| ☐ 104 | Maximum Depth of Binary Tree | E | |
| ☐ 111 | Minimum Depth of Binary Tree | E | |
| ☐ 110 | Balanced Binary Tree | E | bottom-up |
| ☐ 100 | Same Tree | E | |
| ☐ 101 | Symmetric Tree | E | |
| ☐ 226 | Invert Binary Tree | E | |
| ☐ 543 | Diameter of Binary Tree | E | |
| ☐ 124 | Binary Tree Maximum Path Sum | H | |
| ☐ 112 | Path Sum | E | |
| ☐ 113 | Path Sum II | M | |
| ☐ 437 | Path Sum III | M | prefix-sum on tree |
| ☐ 257 | Binary Tree Paths | E | |
| ☐ 129 | Sum Root to Leaf Numbers | M | |
| ☐ 236 | Lowest Common Ancestor of a Binary Tree | M | |
| ☐ 105 | Construct Binary Tree from Preorder and Inorder Traversal | M | |
| ☐ 106 | Construct Binary Tree from Inorder and Postorder Traversal | M | |
| ☐ 114 | Flatten Binary Tree to Linked List | M | |
| ☐ 116 | Populating Next Right Pointers in Each Node | M | |
| ☐ 117 | Populating Next Right Pointers in Each Node II | M | |
| ☐ 297 | Serialize and Deserialize Binary Tree | H | |
| ☐ 572 | Subtree of Another Tree | E | |
| ☐ 863 | All Nodes Distance K in Binary Tree | M | parent map + BFS |
| ☐ 1448 | Count Good Nodes in Binary Tree | M | top-down |
| ☐ 987 | Vertical Order Traversal of a Binary Tree | H | |
| ☐ 662 | Maximum Width of Binary Tree | M | index numbering |
| ☐ 222 | Count Complete Tree Nodes | E | |
| ☐ 337 | House Robber III | M | tree DP (pair return) |
| ☐ 979 | Distribute Coins in Binary Tree | M | |
| ☐ 968 | Binary Tree Cameras | H | greedy states |
| ☐ 637 | Average of Levels in Binary Tree | E | |
| ☐ 1026 | Maximum Difference Between Node and Ancestor | M | |
| ☐ 2385 | Amount of Time for Binary Tree to Be Infected | M | |
| ☐ 889 | Construct Binary Tree from Preorder and Postorder Traversal | M | |

---

## 17. Binary Search Tree (Inorder = Sorted)

**Use when:** BST property: left < node < right. Inorder traversal gives sorted order; search/insert in O(h).

```java
// Validate with bounds
boolean valid(TreeNode n, long lo, long hi) {
    if (n == null) return true;
    if (n.val <= lo || n.val >= hi) return false;
    return valid(n.left, lo, n.val) && valid(n.right, n.val, hi);
}

// Search / insert
TreeNode insert(TreeNode r, int v) {
    if (r == null) return new TreeNode(v);
    if (v < r.val) r.left = insert(r.left, v); else r.right = insert(r.right, v);
    return r;
}

// Delete: leaf -> null; one child -> child; two children -> replace with inorder successor (min of right), delete it from right.

// k-th smallest / BST iterator: iterative inorder with a stack (see section 16).
// Sorted array -> balanced BST: mid is root, recurse on halves.
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 98 | Validate Binary Search Tree | M | |
| ☐ 230 | Kth Smallest Element in a BST | M | |
| ☐ 701 | Insert into a Binary Search Tree | M | |
| ☐ 700 | Search in a Binary Search Tree | E | |
| ☐ 669 | Trim a Binary Search Tree | M | |
| ☐ 538 | Convert BST to Greater Tree | M | reverse inorder |
| ☐ 235 | Lowest Common Ancestor of a Binary Search Tree | M | |
| ☐ 450 | Delete Node in a BST | M | |
| ☐ 99 | Recover Binary Search Tree | M | inorder anomalies |
| ☐ 96 | Unique Binary Search Trees | M | Catalan DP |
| ☐ 108 | Convert Sorted Array to Binary Search Tree | E | |
| ☐ 173 | Binary Search Tree Iterator | M | |

---

## 18. Graph - Grid & Graph BFS / DFS

**Use when:** connected regions, flood fill, shortest path in unweighted graph/grid, state-space search, multi-source spreading (rotting, distance to nearest).

```java
int[][] DIR = {{1,0},{-1,0},{0,1},{0,-1}};

// DFS flood fill (count islands)
void dfs(char[][] g, int r, int c) {
    if (r < 0 || c < 0 || r >= g.length || c >= g[0].length || g[r][c] != '1') return;
    g[r][c] = '0';                                  // mark visited
    for (int[] d : DIR) dfs(g, r + d[0], c + d[1]);
}

// BFS shortest path (unweighted) / multi-source BFS (push ALL sources first)
Queue<int[]> q = new ArrayDeque<>();
boolean[][] seen = new boolean[m][n];
q.offer(new int[]{sr, sc}); seen[sr][sc] = true;
int steps = 0;
while (!q.isEmpty()) {
    for (int sz = q.size(); sz > 0; sz--) {
        int[] cur = q.poll();
        if (isTarget(cur)) return steps;
        for (int[] d : DIR) {
            int nr = cur[0] + d[0], nc = cur[1] + d[1];
            if (inBounds(nr, nc) && !seen[nr][nc]) { seen[nr][nc] = true; q.offer(new int[]{nr, nc}); }
        }
    }
    steps++;
}

// Graph from edge list
List<List<Integer>> adj = new ArrayList<>();
for (int i = 0; i < n; i++) adj.add(new ArrayList<>());
for (int[] e : edges) { adj.get(e[0]).add(e[1]); adj.get(e[1]).add(e[0]); }

// Bipartite check: BFS/DFS 2-colouring. Clone graph: map old -> new node.
// State-space BFS (puzzles, locks): state = string/tuple, neighbours = one move.
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 200 | Number of Islands | M | |
| ☐ 695 | Max Area of Island | M | |
| ☐ 733 | Flood Fill | E | |
| ☐ 130 | Surrounded Regions | M | border DFS |
| ☐ 417 | Pacific Atlantic Water Flow | M | reverse DFS |
| ☐ 994 | Rotting Oranges | M | multi-source BFS |
| ☐ 286 | Walls and Gates 🔒 | M | multi-source BFS |
| ☐ 542 | 01 Matrix | M | multi-source BFS |
| ☐ 1091 | Shortest Path in Binary Matrix | M | |
| ☐ 127 | Word Ladder | H | |
| ☐ 752 | Open the Lock | M | |
| ☐ 133 | Clone Graph | M | |
| ☐ 785 | Is Graph Bipartite? | M | |
| ☐ 997 | Find the Town Judge | E | in/out degree |
| ☐ 1971 | Find if Path Exists in Graph | E | |
| ☐ 797 | All Paths From Source to Target | M | |
| ☐ 841 | Keys and Rooms | M | |
| ☐ 1466 | Reorder Routes to Make All Paths Lead to the City Zero | M | |
| ☐ 909 | Snakes and Ladders | M | |
| ☐ 773 | Sliding Puzzle | H | |
| ☐ 1293 | Shortest Path in a Grid with Obstacles Elimination | H | state (r,c,k) |
| ☐ 1926 | Nearest Exit from Entrance in Maze | M | |
| ☐ 934 | Shortest Bridge | M | DFS then BFS |
| ☐ 1020 | Number of Enclaves | M | |
| ☐ 827 | Making A Large Island | H | |
| ☐ 332 | Reconstruct Itinerary | H | Hierholzer (Eulerian path) |

---

## 19. Topological Sort (Kahn's BFS / DFS)

**Use when:** dependencies/prerequisites, build order, detect cycle in directed graph. **Time O(V+E).**

```java
int[] indeg = new int[n];
List<List<Integer>> g = new ArrayList<>();
for (int i = 0; i < n; i++) g.add(new ArrayList<>());
for (int[] e : prerequisites) { g.get(e[1]).add(e[0]); indeg[e[0]]++; }

Queue<Integer> q = new ArrayDeque<>();
for (int i = 0; i < n; i++) if (indeg[i] == 0) q.offer(i);
List<Integer> order = new ArrayList<>();
while (!q.isEmpty()) {
    int u = q.poll(); order.add(u);
    for (int v : g.get(u)) if (--indeg[v] == 0) q.offer(v);
}
return order.size() == n;        // false => cycle
// Layers of the BFS = number of semesters (#1136); DP over order for longest path (#1857).
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 207 | Course Schedule | M | |
| ☐ 210 | Course Schedule II | M | |
| ☐ 310 | Minimum Height Trees | M | peel leaves |
| ☐ 269 | Alien Dictionary 🔒 | H | |
| ☐ 802 | Find Eventual Safe States | M | |
| ☐ 1857 | Largest Color Value in a Directed Graph | H | topo + DP |
| ☐ 2115 | Find All Possible Recipes from Given Supplies | M | |
| ☐ 1462 | Course Schedule IV | M | |

---

## 20. Union-Find (Disjoint Set Union)

**Use when:** dynamic connectivity, grouping, cycle detection in undirected graph, Kruskal MST. **Time ~O(α(n)) per op.**

```java
int[] parent, rank;
UF(int n) { parent = new int[n]; rank = new int[n]; for (int i = 0; i < n; i++) parent[i] = i; }
int find(int x) { return parent[x] == x ? x : (parent[x] = find(parent[x])); }   // path compression
boolean union(int a, int b) {
    int ra = find(a), rb = find(b);
    if (ra == rb) return false;                       // already connected => cycle
    if (rank[ra] < rank[rb]) { int t = ra; ra = rb; rb = t; }
    parent[rb] = ra;
    if (rank[ra] == rank[rb]) rank[ra]++;
    return true;
}
// components = n - successful unions;  map 2D cell (r,c) -> r*cols + c;  strings/emails -> map to ids
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 547 | Number of Provinces | M | |
| ☐ 684 | Redundant Connection | M | |
| ☐ 685 | Redundant Connection II | H | |
| ☐ 721 | Accounts Merge | M | |
| ☐ 323 | Number of Connected Components in an Undirected Graph 🔒 | M | |
| ☐ 990 | Satisfiability of Equality Equations | M | |
| ☐ 1319 | Number of Operations to Make Network Connected | M | |
| ☐ 947 | Most Stones Removed with Same Row or Column | M | |
| ☐ 1202 | Smallest String With Swaps | M | |
| ☐ 399 | Evaluate Division | M | weighted DSU / graph DFS |
| ☐ 959 | Regions Cut By Slashes | M | |
| ☐ 952 | Largest Component Size by Common Factor | H | |

---

## 21. Shortest Path - Dijkstra / Bellman-Ford / Floyd-Warshall

**Use when:** weighted edges. Non-negative -> Dijkstra. "At most K edges" -> Bellman-Ford. All pairs, n <= ~400 -> Floyd.

```java
// Dijkstra
int[] dist = new int[n]; Arrays.fill(dist, Integer.MAX_VALUE); dist[src] = 0;
PriorityQueue<int[]> pq = new PriorityQueue<>((a, b) -> a[1] - b[1]);   // {node, dist}
pq.offer(new int[]{src, 0});
while (!pq.isEmpty()) {
    int[] cur = pq.poll(); int u = cur[0];
    if (cur[1] > dist[u]) continue;                         // stale entry
    for (int[] e : adj.get(u)) {                            // e = {v, w}
        int nd = dist[u] + e[1];
        if (nd < dist[e[0]]) { dist[e[0]] = nd; pq.offer(new int[]{e[0], nd}); }
    }
}

// Bellman-Ford with at most K stops (#787): repeat K+1 times using a COPY of dist
for (int i = 0; i <= k; i++) {
    int[] tmp = dist.clone();
    for (int[] f : flights) if (dist[f[0]] != INF) tmp[f[1]] = Math.min(tmp[f[1]], dist[f[0]] + f[2]);
    dist = tmp;
}

// Floyd-Warshall
for (int k = 0; k < n; k++) for (int i = 0; i < n; i++) for (int j = 0; j < n; j++)
    d[i][j] = Math.min(d[i][j], d[i][k] + d[k][j]);

// Minimise the MAX edge on a path (#778, #1631): Dijkstra with cost = max(cost, edge), or binary search + BFS.
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 743 | Network Delay Time | M | |
| ☐ 787 | Cheapest Flights Within K Stops | M | Bellman-Ford |
| ☐ 778 | Swim in Rising Water | H | minimax path |
| ☐ 1631 | Path With Minimum Effort | M | |
| ☐ 1514 | Path with Maximum Probability | M | max-heap |
| ☐ 1334 | Find the City With the Smallest Number of Neighbors at a Threshold Distance | M | Floyd |

---

## 22. Backtracking (Subsets, Permutations, Combinations, Board Puzzles)

**Use when:** enumerate all valid configurations. **Recipe:** choose -> explore -> un-choose. Prune early. Sort + skip equal neighbours to avoid duplicate results.

```java
// Subsets / combinations (start index prevents reuse and reordering)
void bt(int[] a, int start, List<Integer> path) {
    res.add(new ArrayList<>(path));                          // for combinations: add only when path.size()==k / sum==target
    for (int i = start; i < a.length; i++) {
        if (i > start && a[i] == a[i - 1]) continue;         // sorted input with duplicates (#90, #40)
        path.add(a[i]);
        bt(a, i + 1, path);                                  // i (not i+1) if reuse allowed (#39)
        path.remove(path.size() - 1);
    }
}

// Permutations (used[] array)
void perm(int[] a, boolean[] used, List<Integer> path) {
    if (path.size() == a.length) { res.add(new ArrayList<>(path)); return; }
    for (int i = 0; i < a.length; i++) {
        if (used[i] || (i > 0 && a[i] == a[i - 1] && !used[i - 1])) continue;   // dup skip (#47)
        used[i] = true; path.add(a[i]);
        perm(a, used, path);
        path.remove(path.size() - 1); used[i] = false;
    }
}

// Grid search (Word Search): mark cell, recurse 4 directions, restore cell
// N-Queens: sets/boolean arrays for cols, diag (r-c), anti-diag (r+c)
// Parentheses (#22): track open/close counts, add '(' if open<n, ')' if close<open
// Partitioning strings (#131, #93): try every prefix, recurse on suffix
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 78 | Subsets | M | |
| ☐ 90 | Subsets II | M | duplicates |
| ☐ 46 | Permutations | M | |
| ☐ 47 | Permutations II | M | |
| ☐ 39 | Combination Sum | M | reuse |
| ☐ 40 | Combination Sum II | M | |
| ☐ 216 | Combination Sum III | M | |
| ☐ 77 | Combinations | M | |
| ☐ 17 | Letter Combinations of a Phone Number | M | |
| ☐ 22 | Generate Parentheses | M | |
| ☐ 131 | Palindrome Partitioning | M | |
| ☐ 93 | Restore IP Addresses | M | |
| ☐ 79 | Word Search | M | |
| ☐ 51 | N-Queens | H | |
| ☐ 52 | N-Queens II | H | |
| ☐ 37 | Sudoku Solver | H | |
| ☐ 301 | Remove Invalid Parentheses | H | |
| ☐ 698 | Partition to K Equal Sum Subsets | M | |
| ☐ 473 | Matchsticks to Square | M | |
| ☐ 526 | Beautiful Arrangement | M | |
| ☐ 784 | Letter Case Permutation | M | |
| ☐ 1079 | Letter Tile Possibilities | M | |
| ☐ 60 | Permutation Sequence | H | factorial math |
| ☐ 31 | Next Permutation | M | in-place algorithm |

---

## 23. DP - 1D / Linear (Fibonacci-style, House Robber, Decode Ways)

**Use when:** `dp[i]` depends on a few previous states. Steps: define state -> recurrence -> base case -> order -> (optimise space).

```java
// Climbing stairs / Fibonacci
int a = 1, b = 1;
for (int i = 2; i <= n; i++) { int c = a + b; a = b; b = c; }

// House robber
int prev = 0, cur = 0;
for (int x : nums) { int nxt = Math.max(cur, prev + x); prev = cur; cur = nxt; }
// Circular (#213): max(rob(0..n-2), rob(1..n-1)).  Delete and Earn (#740): bucket sums then house robber.

// Word-break style: dp[i] = OR over j<i of dp[j] && valid(j,i)
boolean[] dp = new boolean[n + 1]; dp[0] = true;
for (int i = 1; i <= n; i++) for (int j = 0; j < i; j++) if (dp[j] && dict.contains(s.substring(j, i))) { dp[i] = true; break; }

// Decode ways: dp[i] = (one digit valid ? dp[i-1] : 0) + (two digits valid ? dp[i-2] : 0)

// Top-down memo skeleton:  int f(int i){ if(i<0) return 0; if(memo[i]!=-1) return memo[i]; return memo[i] = ...; }
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 70 | Climbing Stairs | E | |
| ☐ 746 | Min Cost Climbing Stairs | E | |
| ☐ 198 | House Robber | M | |
| ☐ 213 | House Robber II | M | |
| ☐ 740 | Delete and Earn | M | |
| ☐ 509 | Fibonacci Number | E | |
| ☐ 343 | Integer Break | M | |
| ☐ 91 | Decode Ways | M | |
| ☐ 139 | Word Break | M | |
| ☐ 983 | Minimum Cost For Tickets | M | |
| ☐ 790 | Domino and Tromino Tiling | M | |
| ☐ 413 | Arithmetic Slices | M | |

---

## 24. DP - Longest Increasing Subsequence (and variants)

**Use when:** longest chain/subsequence with an ordering relation. O(n^2) DP, or O(n log n) with patience-sorting "tails".

```java
// O(n^2)
int[] dp = new int[n]; Arrays.fill(dp, 1);
for (int i = 0; i < n; i++) for (int j = 0; j < i; j++) if (a[j] < a[i]) dp[i] = Math.max(dp[i], dp[j] + 1);

// O(n log n)
int[] tails = new int[n]; int len = 0;
for (int x : a) {
    int i = Arrays.binarySearch(tails, 0, len, x);
    if (i < 0) i = -(i + 1);                 // first index with tails[i] >= x
    tails[i] = x;
    if (i == len) len++;
}
// Russian Doll (#354): sort by width asc, height DESC, then LIS on height.
// Count of LIS (#673): keep dp length + count arrays.  Reconstruct (#368): store parent index.
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 300 | Longest Increasing Subsequence | M | |
| ☐ 673 | Number of Longest Increasing Subsequence | M | |
| ☐ 354 | Russian Doll Envelopes | H | |
| ☐ 368 | Largest Divisible Subset | M | |
| ☐ 1048 | Longest String Chain | M | |

---

## 25. DP - Knapsack Family (0/1, Unbounded, Counting)

**Use when:** pick items under a capacity/target. **Loop order matters.**

```java
// 0/1 knapsack (each item once): capacity loop BACKWARDS
for (int w : items) for (int c = W; c >= w; c--) dp[c] = Math.max(dp[c], dp[c - w] + value);

// Subset sum feasibility (#416): dp[0]=true; for x: for c=target..x: dp[c] |= dp[c-x]

// Unbounded (reuse): capacity loop FORWARD
for (int coin : coins) for (int c = coin; c <= amount; c++) dp[c] = Math.min(dp[c], dp[c - coin] + 1);   // #322 (init INF, dp[0]=0)

// Count COMBINATIONS (order ignored): items outer, capacity inner   -> #518
// Count PERMUTATIONS (order matters): capacity outer, items inner   -> #377
// Target Sum (#494): count subsets with sum (total+target)/2
// 2D knapsack (two budgets, #474): dp[i][j] iterate both backwards.
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 416 | Partition Equal Subset Sum | M | |
| ☐ 494 | Target Sum | M | |
| ☐ 474 | Ones and Zeroes | M | 2D budget |
| ☐ 1049 | Last Stone Weight II | M | |
| ☐ 322 | Coin Change | M | unbounded |
| ☐ 518 | Coin Change II | M | combinations |
| ☐ 377 | Combination Sum IV | M | permutations |
| ☐ 279 | Perfect Squares | M | |
| ☐ 879 | Profitable Schemes | H | |

---

## 26. DP - Grid / Matrix Paths

**Use when:** moving right/down in a grid, min/max/count path, largest square. `dp[i][j]` from top and left (compress to one row).

```java
// Min path sum
for (int i = 0; i < m; i++) for (int j = 0; j < n; j++) {
    if (i == 0 && j == 0) continue;
    int up = i > 0 ? g[i-1][j] : Integer.MAX_VALUE, left = j > 0 ? g[i][j-1] : Integer.MAX_VALUE;
    g[i][j] += Math.min(up, left);
}
// Unique paths: dp[j] += dp[j-1] (1D); obstacles set dp[j]=0.
// Maximal square: if (m[i][j]=='1') dp[i][j] = 1 + min(dp[i-1][j], dp[i][j-1], dp[i-1][j-1]);
// Dungeon game (#174): go BACKWARDS from bottom-right. Cherry pickup: two walkers moving together (state r1,r2,step).
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 62 | Unique Paths | M | |
| ☐ 63 | Unique Paths II | M | |
| ☐ 64 | Minimum Path Sum | M | |
| ☐ 120 | Triangle | M | |
| ☐ 931 | Minimum Falling Path Sum | M | |
| ☐ 221 | Maximal Square | M | |
| ☐ 174 | Dungeon Game | H | reverse DP |
| ☐ 741 | Cherry Pickup | H | |
| ☐ 1463 | Cherry Pickup II | H | |
| ☐ 576 | Out of Boundary Paths | M | |

---

## 27. DP - Two Strings (LCS, Edit Distance, Palindromes, Matching)

**Use when:** compare two strings/sequences, or one string against itself (palindromes). `dp[i][j]` over prefixes (or substring [i..j]).

```java
// LCS
for (int i = 1; i <= m; i++) for (int j = 1; j <= n; j++)
    dp[i][j] = s.charAt(i-1) == t.charAt(j-1) ? dp[i-1][j-1] + 1 : Math.max(dp[i-1][j], dp[i][j-1]);

// Edit distance (base: dp[i][0]=i, dp[0][j]=j)
dp[i][j] = s.charAt(i-1) == t.charAt(j-1) ? dp[i-1][j-1]
         : 1 + Math.min(dp[i-1][j-1] /*replace*/, Math.min(dp[i-1][j] /*delete*/, dp[i][j-1] /*insert*/));

// Palindromic substring/subsequence: dp[i][j] over substring, iterate i descending, j ascending
dp[i][j] = s.charAt(i) == s.charAt(j) && (j - i < 3 || dp[i+1][j-1]);          // #5, #647
dp[i][j] = s.charAt(i) == s.charAt(j) ? dp[i+1][j-1] + 2 : Math.max(dp[i+1][j], dp[i][j-1]);   // #516

// Regex / wildcard: '*' handled as (skip pattern) OR (consume one char and stay)
// Related: LCS ~ #583, #712, #1035, #1312 (n - LPS); substring variant #718 (reset to 0 on mismatch).
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 1143 | Longest Common Subsequence | M | |
| ☐ 72 | Edit Distance | M | |
| ☐ 583 | Delete Operation for Two Strings | M | |
| ☐ 712 | Minimum ASCII Delete Sum for Two Strings | M | |
| ☐ 5 | Longest Palindromic Substring | M | or expand-around-center |
| ☐ 516 | Longest Palindromic Subsequence | M | |
| ☐ 647 | Palindromic Substrings | M | |
| ☐ 132 | Palindrome Partitioning II | H | |
| ☐ 1312 | Minimum Insertion Steps to Make a String Palindrome | H | |
| ☐ 115 | Distinct Subsequences | H | |
| ☐ 97 | Interleaving String | M | |
| ☐ 44 | Wildcard Matching | H | |
| ☐ 10 | Regular Expression Matching | H | |
| ☐ 1035 | Uncrossed Lines | M | = LCS |

---

## 28. DP - State Machine (Stocks)

**Use when:** each step you are in one of a few states (hold / sold / cooldown, number of transactions used).

```java
// Unlimited transactions + fee (#714); remove fee for #122
int hold = -prices[0], free = 0;
for (int i = 1; i < n; i++) {
    hold = Math.max(hold, free - prices[i]);
    free = Math.max(free, hold + prices[i] - fee);
}
// Cooldown (#309): hold = max(hold, rest - p); sold = hold_prev + p; rest = max(rest, sold_prev)
// k transactions (#188, #123): dp[t][state], iterate t = 1..k. If k >= n/2 -> unlimited.
// Single transaction (#121): track minPrice so far, best = max(best, p - minPrice).
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 121 | Best Time to Buy and Sell Stock | E | |
| ☐ 122 | Best Time to Buy and Sell Stock II | M | |
| ☐ 123 | Best Time to Buy and Sell Stock III | H | |
| ☐ 188 | Best Time to Buy and Sell Stock IV | H | |
| ☐ 309 | Best Time to Buy and Sell Stock with Cooldown | M | |
| ☐ 714 | Best Time to Buy and Sell Stock with Transaction Fee | M | |

---

## 29. DP - Interval DP & Game Theory (Minimax)

**Use when:** answer for a range `[i..j]` is built from splitting it, or two players play optimally.

```java
// Interval DP: iterate by length
for (int len = 2; len <= n; len++)
    for (int i = 0; i + len - 1 < n; i++) {
        int j = i + len - 1;
        for (int k = i; k < j; k++)                       // split point (or last balloon k in #312)
            dp[i][j] = Math.min(dp[i][j], dp[i][k] + dp[k + 1][j] + cost(i, j));
    }
// Burst balloons (#312): dp[i][j] = max over k of nums[i-1]*nums[k]*nums[j+1] + dp[i][k-1] + dp[k+1][j] (k is LAST burst)

// Game DP: dp[i][j] = best score difference current player can force
dp[i][j] = Math.max(a[i] - dp[i+1][j], a[j] - dp[i][j-1]);      // #486, #877
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 312 | Burst Balloons | H | |
| ☐ 375 | Guess Number Higher or Lower II | M | |
| ☐ 486 | Predict the Winner | M | |
| ☐ 877 | Stone Game | M | |
| ☐ 1000 | Minimum Cost to Merge Stones | H | |
| ☐ 664 | Strange Printer | H | |
| ☐ 1130 | Minimum Cost Tree From Leaf Values | M | |
| ☐ 887 | Super Egg Drop | H | |

---

## 30. DP - Bitmask (Small n <= ~20, Subsets as State)

**Use when:** n is tiny and you must track which elements are used (TSP-like, covering, assignments).

```java
int N = 1 << n;
int[] dp = new int[N]; Arrays.fill(dp, INF); dp[0] = 0;
for (int mask = 0; mask < N; mask++) {
    if (dp[mask] == INF) continue;
    for (int i = 0; i < n; i++) {
        if ((mask & (1 << i)) != 0) continue;          // already used
        dp[mask | (1 << i)] = Math.min(dp[mask | (1 << i)], dp[mask] + cost(mask, i));
    }
}
// State with "last node": dp[mask][last]  (TSP, shortest superstring #943, visit all nodes #847 via BFS on (mask,node))
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 847 | Shortest Path Visiting All Nodes | H | BFS on (mask,node) |
| ☐ 943 | Find the Shortest Superstring | H | |
| ☐ 1125 | Smallest Sufficient Team | H | |
| ☐ 1434 | Number of Ways to Wear Different Hats to Each Other | H | |

---

## 31. DP - Partition / Digit / Misc

**Use when:** `dp[i] = best over j < i of dp[j] + cost(j, i)` (partition into groups), or counting numbers by digits.

```java
// Partition DP
for (int i = 1; i <= n; i++)
    for (int j = Math.max(0, i - k); j < i; j++)
        dp[i] = Math.max(dp[i], dp[j] + cost(j, i));       // #1043 (max of block * size)

// Digit DP: f(pos, tight, state) with memo on (pos, state) when not tight (#233)
// Bookshelf (#1105): dp[i] = min over j of dp[j] + max height of books j..i-1 (stop when width exceeds)
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 1043 | Partition Array for Maximum Sum | M | |
| ☐ 1105 | Filling Bookcase Shelves | M | |
| ☐ 233 | Number of Digit One | H | digit DP |
| ☐ 1335 | Minimum Difficulty of a Job Schedule | H | |


---

## 32. Greedy (Sorting + Local Optimum, Jump Game, Scheduling)

**Use when:** a locally best choice never hurts the global answer (prove by exchange argument). Typical: sort, then sweep; track "farthest reach".

```java
// Jump Game (#55): farthest reachable index
int far = 0;
for (int i = 0; i < n; i++) { if (i > far) return false; far = Math.max(far, i + a[i]); }

// Jump Game II (#45): BFS levels in disguise
int jumps = 0, curEnd = 0, far = 0;
for (int i = 0; i < n - 1; i++) { far = Math.max(far, i + a[i]); if (i == curEnd) { jumps++; curEnd = far; } }

// Gas station (#134): if total gas >= total cost a solution exists; reset start when tank < 0
int tank = 0, total = 0, start = 0;
for (int i = 0; i < n; i++) { int d = gas[i] - cost[i]; tank += d; total += d; if (tank < 0) { start = i + 1; tank = 0; } }
return total >= 0 ? start : -1;

// Assign / match: sort both arrays, two pointers (#455)
// Partition labels (#763): last occurrence of each char; extend end while scanning
// Queue reconstruction (#406): sort by height desc, k asc; insert at index k
// Two-pass greedy (#135 Candy): left-to-right then right-to-left
// Max swap / monotone digits (#670, #738): scan digits from the right / find first drop
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 55 | Jump Game | M | |
| ☐ 45 | Jump Game II | M | |
| ☐ 134 | Gas Station | M | |
| ☐ 135 | Candy | H | |
| ☐ 455 | Assign Cookies | E | |
| ☐ 860 | Lemonade Change | E | |
| ☐ 605 | Can Place Flowers | E | |
| ☐ 561 | Array Partition | E | |
| ☐ 763 | Partition Labels | M | |
| ☐ 406 | Queue Reconstruction by Height | M | |
| ☐ 670 | Maximum Swap | M | |
| ☐ 738 | Monotone Increasing Digits | M | |
| ☐ 1005 | Maximize Sum Of Array After K Negations | E | |
| ☐ 1029 | Two City Scheduling | M | |
| ☐ 376 | Wiggle Subsequence | M | |
| ☐ 945 | Minimum Increment to Make Array Unique | M | |
| ☐ 1306 | Jump Game III | M | BFS/DFS |
| ☐ 403 | Frog Jump | H | DP/hash of jump sizes |

---

## 33. Trie (Prefix Tree)

**Use when:** many prefix queries, autocomplete, word dictionaries, word search on a board, max XOR via bits.

```java
class Trie {
    Trie[] next = new Trie[26];
    boolean end;

    void insert(String w) {
        Trie t = this;
        for (char c : w.toCharArray()) {
            if (t.next[c - 'a'] == null) t.next[c - 'a'] = new Trie();
            t = t.next[c - 'a'];
        }
        t.end = true;
    }
    boolean search(String w) { Trie t = find(w); return t != null && t.end; }
    boolean startsWith(String p) { return find(p) != null; }
    private Trie find(String s) {
        Trie t = this;
        for (char c : s.toCharArray()) { t = t.next[c - 'a']; if (t == null) return null; }
        return t;
    }
}
// Wildcard '.' (#211): DFS over all children.  Word Search II (#212): trie + board DFS, prune found words.
// Max XOR (#421): binary trie of 31 bits, for each number greedily take the opposite bit.
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 208 | Implement Trie (Prefix Tree) | M | |
| ☐ 211 | Design Add and Search Words Data Structure | M | |
| ☐ 212 | Word Search II | H | |
| ☐ 648 | Replace Words | M | |
| ☐ 677 | Map Sum Pairs | M | |
| ☐ 421 | Maximum XOR of Two Numbers in an Array | M | binary trie |
| ☐ 1268 | Search Suggestions System | M | |
| ☐ 1032 | Stream of Characters | H | reversed trie |

---

## 34. Bit Manipulation

**Use when:** XOR tricks (pairs cancel), counting bits, powers of two, subsets via masks, no-arithmetic operations.

```java
x & (x - 1)        // clear lowest set bit  (count bits: while(x!=0){x&=x-1;c++;})
x & -x             // isolate lowest set bit
(x & (x - 1)) == 0 // power of two (x > 0)
x ^ x == 0, x ^ 0 == x   // single number: XOR everything
(x >> i) & 1       // read bit i;   x |= (1 << i) set;   x &= ~(1 << i) clear;   x ^= (1 << i) toggle
Integer.bitCount(x), Integer.highestOneBit(x), Integer.numberOfTrailingZeros(x)

// Two single numbers (#260): xor all -> diff = xor & -xor -> split into two groups by that bit
// Add without + (#371): while (b != 0) { int carry = (a & b) << 1; a ^= b; b = carry; }
// Counting bits DP (#338): bits[i] = bits[i >> 1] + (i & 1)
// Single number II (#137): count each bit position mod 3
// Reverse bits (#190): for 32 iterations: res = (res << 1) | (n & 1); n >>>= 1;
// Range AND (#201): shift both right until equal, shift back
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 136 | Single Number | E | |
| ☐ 137 | Single Number II | M | |
| ☐ 260 | Single Number III | M | |
| ☐ 191 | Number of 1 Bits | E | |
| ☐ 338 | Counting Bits | E | |
| ☐ 190 | Reverse Bits | E | |
| ☐ 231 | Power of Two | E | |
| ☐ 371 | Sum of Two Integers | M | |
| ☐ 201 | Bitwise AND of Numbers Range | M | |
| ☐ 461 | Hamming Distance | E | |
| ☐ 318 | Maximum Product of Word Lengths | M | bitmask per word |
| ☐ 1442 | Count Triplets That Can Form Two Arrays of Equal XOR | M | prefix XOR |

---

## 35. Math & Number Theory

**Use when:** digit manipulation, primes, gcd/lcm, modular arithmetic, overflow handling, geometry on a plane.

```java
// Digit loop
while (x > 0) { int d = x % 10; x /= 10; }

// Overflow-safe reverse integer (#7)
if (rev > Integer.MAX_VALUE / 10 || (rev == Integer.MAX_VALUE / 10 && d > 7)) return 0;

// GCD
int gcd(int a, int b) { return b == 0 ? a : gcd(b, a % b); }

// Sieve of Eratosthenes (#204)
boolean[] comp = new boolean[n];
for (int i = 2; (long) i * i < n; i++) if (!comp[i]) for (int j = i * i; j < n; j += i) comp[j] = true;

// Fast power (iterative)
long pow(long b, long e, long mod) { long r = 1; b %= mod; while (e > 0) { if ((e & 1) == 1) r = r * b % mod; b = b * b % mod; e >>= 1; } return r; }

// Trailing zeros of n! (#172): sum of n/5 + n/25 + ...
// Big number strings (#43, #415, #67): digit-by-digit with carry, index arithmetic i+j, i+j+1
// Points on a line (#149): normalise slope with gcd, hash map per anchor point
// Random with weights / reservoir / Fisher-Yates shuffle (#384): swap i with random j in [i, n)
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 9 | Palindrome Number | E | |
| ☐ 7 | Reverse Integer | M | |
| ☐ 8 | String to Integer (atoi) | M | |
| ☐ 13 | Roman to Integer | E | |
| ☐ 66 | Plus One | E | |
| ☐ 43 | Multiply Strings | M | |
| ☐ 204 | Count Primes | M | |
| ☐ 172 | Factorial Trailing Zeroes | M | |
| ☐ 149 | Max Points on a Line | H | |
| ☐ 384 | Shuffle an Array | M | |

---

## 36. Matrix Manipulation

**Use when:** rotate, spiral, transpose, in-place marking. Think in layers / use the matrix itself as storage.

```java
// Rotate 90 deg clockwise (#48): transpose, then reverse each row
for (int i = 0; i < n; i++) for (int j = i + 1; j < n; j++) { int t = m[i][j]; m[i][j] = m[j][i]; m[j][i] = t; }
for (int[] row : m) reverse(row);

// Spiral order (#54): four shrinking boundaries
int top = 0, bot = m - 1, left = 0, right = n - 1;
while (top <= bot && left <= right) {
    for (int j = left; j <= right; j++) res.add(a[top][j]); top++;
    for (int i = top; i <= bot; i++) res.add(a[i][right]); right--;
    if (top <= bot)  { for (int j = right; j >= left; j--) res.add(a[bot][j]); bot--; }
    if (left <= right) { for (int i = bot; i >= top; i--) res.add(a[i][left]); left++; }
}

// Set Matrix Zeroes (#73): use first row/col as markers (+ two flags)
// Game of Life (#289): encode next state in higher bit (state | next << 1), then >>= 1
// Diagonal traversal (#498): i + j is constant along an anti-diagonal; alternate direction
// Valid Sudoku (#36): box index = (r / 3) * 3 + c / 3
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 48 | Rotate Image | M | |
| ☐ 54 | Spiral Matrix | M | |
| ☐ 59 | Spiral Matrix II | M | |
| ☐ 73 | Set Matrix Zeroes | M | |
| ☐ 289 | Game of Life | M | |
| ☐ 661 | Image Smoother | E | neighbour averaging, encode in-place |
| ☐ 498 | Diagonal Traverse | M | |
| ☐ 566 | Reshape the Matrix | E | |
| ☐ 867 | Transpose Matrix | E | |

---

## 37. Strings - Pattern Matching, Parsing, Formatting

**Use when:** substring search, prefix/suffix structure, text formatting. Use `StringBuilder`; avoid `+=` in loops.

```java
// KMP failure function (lps)
int[] lps = new int[m];
for (int i = 1, len = 0; i < m; ) {
    if (p.charAt(i) == p.charAt(len)) lps[i++] = ++len;
    else if (len > 0) len = lps[len - 1];
    else lps[i++] = 0;
}
// Search: run the same logic of text vs pattern; match when j == m.
// Repeated substring (#459): lps[n-1] != 0 && n % (n - lps[n-1]) == 0.   Shortest palindrome (#214): lps of s + "#" + reverse(s).

// Expand around center (palindromes)
int expand(String s, int l, int r) { while (l >= 0 && r < s.length() && s.charAt(l) == s.charAt(r)) { l--; r++; } return r - l - 1; }

// Reverse words (#151): split on whitespace, reverse array, join.   Compare version (#165): split on '.', compare ints.
// Zigzag (#6): row index bounces 0..numRows-1..0, append to row builders.
// Text justification (#68): greedy line packing, distribute spaces (extra to the left gaps).
// Rolling hash (Rabin-Karp): hash = (hash*B + c) % MOD, remove leading char with B^(m-1).
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 28 | Find the Index of the First Occurrence in a String | E | KMP |
| ☐ 214 | Shortest Palindrome | H | |
| ☐ 459 | Repeated Substring Pattern | E | |
| ☐ 6 | Zigzag Conversion | M | |
| ☐ 151 | Reverse Words in a String | M | |
| ☐ 68 | Text Justification | H | |
| ☐ 165 | Compare Version Numbers | M | |
| ☐ 409 | Longest Palindrome | E | |

---

## 38. Design Problems (Data Structure Combos)

**Use when:** "Design a ..." with O(1)/O(log n) operations. Combine hash map + list/heap/deque/tree.

```java
// LRU Cache (#146): HashMap + doubly linked list (head=most recent, tail=least recent)
class LRUCache extends LinkedHashMap<Integer,Integer> {          // shortcut for interviews that allow it
    private final int cap;
    LRUCache(int cap) { super(cap, 0.75f, true); this.cap = cap; }
    public int get(int k) { return getOrDefault(k, -1); }
    public void put(int k, int v) { super.put(k, v); }
    protected boolean removeEldestEntry(Map.Entry<Integer,Integer> e) { return size() > cap; }
}

// LFU (#460): map key->node, map freq->LinkedHashSet of keys, track minFreq
// Time-based store (#981) / snapshot array (#1146): per-key list of (time, value), binary search
// Circular queue/deque (#622, #641): fixed array + head index + size (mod capacity)
// Underground system (#1396): map id->(station, time) and map route->(sum, count)
// Product of last K (#1352): prefix products, reset on 0
// All O(1) (#432): doubly linked list of buckets (count -> set of keys)
// Browser history (#1472): list + current pointer (truncate on visit)
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 146 | LRU Cache | M | |
| ☐ 460 | LFU Cache | H | |
| ☐ 622 | Design Circular Queue | M | |
| ☐ 641 | Design Circular Deque | M | |
| ☐ 1146 | Snapshot Array | M | |
| ☐ 1472 | Design Browser History | M | |
| ☐ 1396 | Design Underground System | M | |
| ☐ 2034 | Stock Price Fluctuations | M | map + two heaps / TreeMap |
| ☐ 1352 | Product of the Last K Numbers | M | |
| ☐ 432 | All O`one Data Structure | H | |

---

## 39. Fenwick Tree (BIT) / Segment Tree

**Use when:** point updates + range queries, counting inversions online, range max with updates.

```java
// Fenwick tree (prefix sums with updates)
class BIT {
    int[] t;
    BIT(int n) { t = new int[n + 1]; }
    void add(int i, int d) { for (i++; i < t.length; i += i & -i) t[i] += d; }
    int sum(int i) { int s = 0; for (i++; i > 0; i -= i & -i) s += t[i]; return s; }   // prefix [0..i]
    int range(int l, int r) { return sum(r) - sum(l - 1); }
}

// Iterative segment tree (sum), size n, leaves at [n, 2n)
void update(int i, int v) { for (t[i += n] = v; i > 1; i >>= 1) t[i >> 1] = t[i] + t[i ^ 1]; }
int query(int l, int r) { int s = 0; for (l += n, r += n + 1; l < r; l >>= 1, r >>= 1) { if ((l & 1) == 1) s += t[l++]; if ((r & 1) == 1) s += t[--r]; } return s; }
// Coordinate compression first when values are large (#1649, #699).
```

| # | Problem | Diff | Note |
|---|---|---|---|
| ☐ 307 | Range Sum Query - Mutable | M | |
| ☐ 699 | Falling Squares | H | |
| ☐ 1649 | Create Sorted Array through Instructions | H | BIT with compression |

---

## 40. Recommended Study Order

1. **Weeks 1-2 (arrays/strings):** sections 1, 2, 4, 5, 6, 7, 8, 36, 37
2. **Week 3 (search/sort):** sections 9, 10, 14
3. **Week 4 (stack/queue/heap):** sections 11, 12, 13, 15
4. **Week 5 (linked list & trees):** sections 3, 16, 17
5. **Week 6 (graphs):** sections 18, 19, 20, 21, 33
6. **Week 7 (recursion):** sections 22, 32, 34, 35
7. **Weeks 8-10 (DP):** sections 23 -> 24 -> 25 -> 26 -> 27 -> 28 -> 29 -> 30 -> 31
8. **Final week:** sections 38, 39, then timed mixed mock interviews (2 problems / 45 min).

**Rule of thumb for each problem:** (1) name the pattern before coding, (2) write brute force and its complexity, (3) apply the template, (4) test with an empty/one-element/duplicate input, (5) re-solve it from scratch 3 days later.
