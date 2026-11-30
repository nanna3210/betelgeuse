### **Different Two-Pointer Strategies**  

Two-pointer techniques are used to solve array/string problems efficiently (often in **O(n)** time with **O(1)** space). Here are the **main strategies**, categorized by their movement patterns:

---

## **1. Opposite Direction (Converging Pointers)**
- **Pointers Start At**: **Beginning (`left`)** and **End (`right`)**.
- **Movement**: Move towards each other (`left++`, `right--`).
- **Use Cases**:
  - **Binary Search** (find a target in a sorted array).
  - **Two Sum (sorted array)** (find pairs that sum to a target).
  - **Palindrome Check** (check if a string reads the same backward).
  - **Rainwater Trapping** (calculate trapped water between bars).

### **Example: Two Sum in Sorted Array**
```java
public int[] twoSum(int[] nums, int target) {
    int left = 0, right = nums.length - 1;
    while (left < right) {
        int sum = nums[left] + nums[right];
        if (sum == target) return new int[]{left, right};
        else if (sum < target) left++;
        else right--;
    }
    return new int[]{-1, -1};
}
```

---

## **2. Same Direction (Sliding Window / Fast-Slow Pointers)**
- **Pointers Start At**: **Same side (`slow`, `fast`)**.
- **Movement**:  
  - `fast` explores ahead.  
  - `slow` stays behind until a condition is met.
- **Use Cases**:
  - **Remove Duplicates** (in-place in a sorted array).
  - **Move Zeros** (to left/right while keeping order).
  - **Longest Substring Without Repeating Characters** (sliding window).
  - **Linked List Cycle Detection** (slow-fast pointers).

### **Example: Remove Duplicates from Sorted Array**
```java
public int removeDuplicates(int[] nums) {
    int slow = 0;
    for (int fast = 1; fast < nums.length; fast++) {
        if (nums[fast] != nums[slow]) {
            slow++;
            nums[slow] = nums[fast];
        }
    }
    return slow + 1;
}
```
# USING HASHSET
```java
public int removeDuplicates(int[] nums) {
    Set<Integer> seen = new HashSet<>();
    for (int num : nums) {
        seen.add(num);
    }

    List<Integer> unique = new ArrayList<>(seen);
    Collections.sort(unique);

    for (int i = 0; i < unique.size(); i++) {
        nums[i] = unique.get(i);
    }

    return unique.size();
}
```
visualize it 
[DSA Animation | AlgoMaster.io | AlgoMaster.io](https://algomaster.io/animations/dsa/remove-duplicates-from-sorted-array)
---

## **3. Parallel Traversal (Multiple Arrays/Strings)**
- **Pointers Start At**: **Different arrays/strings** but move in sync.
- **Movement**: Increment pointers based on comparisons.
- **Use Cases**:
  - **Merge Two Sorted Arrays** (like in Merge Sort).
  - **String Matching** (check if one string is a subsequence of another).

### **Example: Check if a String is Subsequence of Another**
```java
public boolean isSubsequence(String s, String t) {
    int i = 0, j = 0;
    while (i < s.length() && j < t.length()) {
        if (s.charAt(i) == t.charAt(j)) i++;
        j++;
    }
    return i == s.length();
}
```

---

## **4. Fixed-Distance Pointers (Gap Method)**
- **Pointers Start At**: **Fixed distance apart (`slow` and `fast = slow + k`)**.
- **Movement**: Move both at the same pace.
- **Use Cases**:
  - **Find the Middle of a Linked List** (`fast` moves 2x speed).
  - **Nth Node from End of Linked List** (`fast` starts `n` steps ahead).

### **Example: Find Middle of Linked List**
```java
public ListNode middleNode(ListNode head) {
    ListNode slow = head, fast = head;
    while (fast != null && fast.next != null) {
        slow = slow.next;
        fast = fast.next.next;
    }
    return slow;
}
```

---

## **5. Prefix/Postfix Sum (Two-Pointer for Subarrays)**
- **Pointers Start At**: **Different positions** to track cumulative sums.
- **Movement**: Adjust based on sum comparisons.
- **Use Cases**:
  - **Subarray Sum Equals K** (sliding window for positive numbers).
  - **Minimum Size Subarray Sum** (smallest subarray ≥ target).

### **Example: Minimum Size Subarray Sum**
```java
public int minSubArrayLen(int target, int[] nums) {
    int left = 0, sum = 0, minLen = Integer.MAX_VALUE;
    for (int right = 0; right < nums.length; right++) {
        sum += nums[right];
        while (sum >= target) {
            minLen = Math.min(minLen, right - left + 1);
            sum -= nums[left++];
        }
    }
    return minLen == Integer.MAX_VALUE ? 0 : minLen;
}
```

---

## **Comparison of Strategies**
| Strategy               | Pointer Movement        | Best For                          | Example Problems                  |
|------------------------|-------------------------|-----------------------------------|-----------------------------------|
| **Opposite Direction** | `left++`, `right--`     | Sorted array problems             | Two Sum, Binary Search           |
| **Same Direction**     | `slow`, `fast`          | In-place deletions/insertions     | Remove Duplicates, Move Zeros    |
| **Parallel Traversal** | Sync across arrays      | Merging/Comparing arrays/strings  | Merge Sorted Arrays, Subsequence |
| **Fixed-Distance**     | `fast = slow + k`       | Linked lists, sliding windows     | Middle of Linked List            |
| **Prefix/Postfix Sum** | Adjust based on sums    | Subarray sums                     | Subarray Sum Equals K            |

---

### **When to Use Which?**
- **Opposite Direction**: When the input is **sorted** and you need to **find pairs**.
- **Same Direction**: When you need to **filter elements in-place** (e.g., removing duplicates).
- **Parallel Traversal**: When working with **multiple arrays/strings**.
- **Fixed-Distance**: For **linked lists or sliding windows**.
- **Prefix/Postfix Sum**: For **subarray sum optimizations**.

Each strategy optimizes different types of problems while maintaining **O(n)** time and **O(1)** space. Choose based on the problem constraints! 🚀