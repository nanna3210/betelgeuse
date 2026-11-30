# LeetCode 76: Minimum Window Substring

## Problem Statement

Given two strings `s` and `t`, return the **minimum window substring** of `s` such that every character in `t` (including duplicates) is included in the window. If no such substring exists, return an empty string `""`.

**Example:**
```
Input: s = "ADOBECODEBANC", t = "ABC"
Output: "BANC"

Explanation: "BANC" is the smallest substring containing 'A', 'B', and 'C'
```

**Key Points:**
- The window must contain **all characters** from `t` (including duplicates)
- If `t = "AAB"`, the window must contain **at least 2 'A's** and 1 'B'
- Order doesn't matter
- Return the **first occurrence** if multiple windows have the same minimum length

## What the Problem is Asking

Imagine you have:
- A long string `s` (like a paragraph)
- A short string `t` (like a search query)

You need to find the **shortest contiguous segment** in `s` that contains **every character** from `t`.

**Real-world analogy:** Finding the shortest sentence in a paragraph that contains all the letters of a given word.

## Approach for Brute Force Solution

### Thought Process:

1. **Generate all possible substrings** of `s`
   - Starting at each index `i` (0 to n-1)
   - Ending at each index `j` (i to n-1)

2. **For each substring**, check if it contains all characters of `t`
   - Count frequency of characters in `t`
   - Check if substring has at least those many of each character

3. **Track the minimum** valid substring

### Step-by-Step Plan:

```
Step 1: Create frequency map of characters in t
Step 2: Initialize minLength = infinity, minWindow = ""
Step 3: For i = 0 to s.length()-1:
          For j = i to s.length()-1:
            substring = s[i:j+1]
            if substring contains all chars from t:
              if substring.length < minLength:
                update minLength and minWindow
Step 4: Return minWindow
```

## Brute Force Solution in Java

```java
import java.util.*;

public class MinimumWindowSubstring {
    
    /**
     * Brute Force Solution
     * Time Complexity: O(n³) where n = length of s
     * Space Complexity: O(m) where m = length of t
     */
    public static String minWindow(String s, String t) {
        // Edge cases
        if (s == null || t == null || s.length() == 0 || t.length() == 0) {
            return "";
        }
        
        // Step 1: Create frequency map for string t
        Map<Character, Integer> targetFreq = new HashMap<>();
        for (char c : t.toCharArray()) {
            targetFreq.put(c, targetFreq.getOrDefault(c, 0) + 1);
        }
        
        int minLength = Integer.MAX_VALUE;
        String minWindow = "";
        
        // Step 2: Generate all substrings
        for (int i = 0; i < s.length(); i++) {
            for (int j = i; j < s.length(); j++) {
                // Extract substring s[i..j]
                String sub = s.substring(i, j + 1);
                
                // Step 3: Check if substring contains all characters from t
                if (containsAllChars(sub, targetFreq)) {
                    if (sub.length() < minLength) {
                        minLength = sub.length();
                        minWindow = sub;
                    }
                }
            }
        }
        
        return minWindow;
    }
    
    /**
     * Helper method to check if substring contains all required characters
     */
    private static boolean containsAllChars(String sub, Map<Character, Integer> targetFreq) {
        // Create a copy of target frequencies
        Map<Character, Integer> remaining = new HashMap<>(targetFreq);
        
        // Count characters in substring
        for (char c : sub.toCharArray()) {
            if (remaining.containsKey(c)) {
                remaining.put(c, remaining.get(c) - 1);
                // Remove if count becomes 0
                if (remaining.get(c) == 0) {
                    remaining.remove(c);
                }
            }
        }
        
        // If all characters were matched, map will be empty
        return remaining.isEmpty();
    }
    
    // Main method for testing with dry run
    public static void main(String[] args) {
        String s = "ADOBECODEBANC";
        String t = "ABC";
        
        System.out.println("String s: " + s);
        System.out.println("String t: " + t);
        System.out.println("Minimum Window: " + minWindow(s, t));
    }
}
```

## Detailed Dry Run

Let's perform a dry run with:
- **s = "ADOBECODEBANC"** (length = 13)
- **t = "ABC"**

### Initial Setup:
```
targetFreq = {'A': 1, 'B': 1, 'C': 1}
minLength = ∞
minWindow = ""
```

### Iteration Process:

#### **i = 0** (Starting at index 0, character 'A')

| j | Substring | Contains A,B,C? | Valid? | Window Length | Best Found |
|---|-----------|-----------------|--------|---------------|------------|
| 0 | "A" | A✓ B✗ C✗ | No | - | - |
| 1 | "AD" | A✓ B✗ C✗ | No | - | - |
| 2 | "ADO" | A✓ B✗ C✗ | No | - | - |
| 3 | "ADOB" | A✓ B✓ C✗ | No | - | - |
| 4 | "ADOBE" | A✓ B✓ C✗ | No | - | - |
| 5 | "ADOBEC" | A✓ B✓ C✓ | **Yes** | 6 | "ADOBEC" |
| 6 | "ADOBECO" | A✓ B✓ C✓ | Yes | 7 | "ADOBEC" |
| 7 | "ADOBECOD" | A✓ B✓ C✓ | Yes | 8 | "ADOBEC" |
| 8 | "ADOBECODE" | A✓ B✓ C✓ | Yes | 9 | "ADOBEC" |
| 9 | "ADOBECODEB" | A✓ B✓ C✓ | Yes | 10 | "ADOBEC" |
| 10 | "ADOBECODEBA" | A✓ B✓ C✓ | Yes | 11 | "ADOBEC" |
| 11 | "ADOBECODEBAN" | A✓ B✓ C✓ | Yes | 12 | "ADOBEC" |
| 12 | "ADOBECODEBANC" | A✓ B✓ C✓ | Yes | 13 | "ADOBEC" |

**After i=0:** Best window = "ADOBEC" (length 6)

#### **i = 1** (Starting at index 1, character 'D')

| j | Substring | Contains A,B,C? | Valid? | Window Length | Best Found |
|---|-----------|-----------------|--------|---------------|------------|
| 1 | "D" | A✗ B✗ C✗ | No | - | "ADOBEC" |
| 2 | "DO" | A✗ B✗ C✗ | No | - | "ADOBEC" |
| 3 | "DOB" | A✗ B✓ C✗ | No | - | "ADOBEC" |
| 4 | "DOBE" | A✗ B✓ C✗ | No | - | "ADOBEC" |
| 5 | "DOBEC" | A✗ B✓ C✓ | No | - | "ADOBEC" |
| 6 | "DOBECO" | A✗ B✓ C✓ | No | - | "ADOBEC" |
| 7 | "DOBECOD" | A✗ B✓ C✓ | No | - | "ADOBEC" |
| 8 | "DOBECODE" | A✗ B✓ C✓ | No | - | "ADOBEC" |
| 9 | "DOBECODEB" | A✗ B✓ C✓ | No | - | "ADOBEC" |
| 10 | "DOBECODEBA" | A✓ B✓ C✓ | **Yes** | 10 | "ADOBEC" |
| 11 | "DOBECODEBAN" | A✓ B✓ C✓ | Yes | 11 | "ADOBEC" |
| 12 | "DOBECODEBANC" | A✓ B✓ C✓ | Yes | 12 | "ADOBEC" |

**After i=1:** Best window still "ADOBEC" (length 6)

#### **i = 2** (Starting at index 2, character 'O')
Similar pattern, first valid found at j=12 → length 11, not better

#### **i = 3** (Starting at index 3, character 'B')

| j | Substring | Valid? | Length | Best Found |
|---|-----------|--------|--------|------------|
| 3 | "B" | No | - | "ADOBEC" |
| 4 | "BE" | No | - | "ADOBEC" |
| 5 | "BEC" | No (missing A) | - | "ADOBEC" |
| 6 | "BECO" | No | - | "ADOBEC" |
| 7 | "BECOD" | No | - | "ADOBEC" |
| 8 | "BECODE" | No | - | "ADOBEC" |
| 9 | "BECODEB" | No | - | "ADOBEC" |
| 10 | "BECODEBA" | Yes | 8 | "ADOBEC" |

Not better than length 6

#### **i = 4** (Starting at index 4, character 'E')
First valid at j=12 → length 9, not better

#### **i = 5** (Starting at index 5, character 'C')
First valid at j=12 → length 8, not better

#### **i = 6** (Starting at index 6, character 'O')
First valid at j=12 → length 7, not better

#### **i = 7** (Starting at index 7, character 'D')
First valid at j=12 → length 6, equal to best

#### **i = 8** (Starting at index 8, character 'E')

| j | Substring | Contains A,B,C? | Valid? | Length | Best Found |
|---|-----------|-----------------|--------|--------|------------|
| 8 | "E" | No | - | - | "ADOBEC" |
| 9 | "EB" | No (missing A,C) | - | - | "ADOBEC" |
| 10 | "EBA" | A✓ B✓ C✗ | No | - | "ADOBEC" |
| 11 | "EBAN" | A✓ B✓ C✗ | No | - | "ADOBEC" |
| 12 | "EBANC" | A✓ B✓ C✓ | **Yes** | **5** | **"EBANC"** ✨ |

**New best found:** "EBANC" (length 5) - better than "ADOBEC"

#### **i = 9** (Starting at index 9, character 'B')

| j | Substring | Contains A,B,C? | Valid? | Length | Best Found |
|---|-----------|-----------------|--------|--------|------------|
| 9 | "B" | No | - | - | "EBANC" |
| 10 | "BA" | A✓ B✓ C✗ | No | - | "EBANC" |
| 11 | "BAN" | A✓ B✓ C✗ | No | - | "EBANC" |
| 12 | "BANC" | A✓ B✓ C✓ | **Yes** | **4** | **"BANC"** 🎯 |

**New best found:** "BANC" (length 4) - BEST SO FAR!

#### **i = 10** (Starting at index 10, character 'A')

| j | Substring | Contains A,B,C? | Valid? | Length |
|---|-----------|-----------------|--------|--------|
| 10 | "A" | No | - | - |
| 11 | "AN" | No (missing B,C) | - | - |
| 12 | "ANC" | A✓ B✗ C✓ | No | - |

No valid substring found

#### **i = 11** (Starting at index 11, character 'N')
- "N" (j=11) → No
- "NC" (j=12) → No

#### **i = 12** (Starting at index 12, character 'C')
- "C" (j=12) → No

### Final Result:
```
Minimum Window Substring: "BANC"
Length: 4
```

## Visual Representation of All Valid Substrings Found

```
String: A  D  O  B  E  C  O  D  E  B  A  N  C
Index:  0  1  2  3  4  5  6  7  8  9 10 11 12

Valid windows found:
┌────────────────────────────────────────────────────┐
│ "ADOBEC"       (0-5)   length 6                    │
│ "EBANC"        (8-12)  length 5  ✓ BETTER          │
│ "BANC"         (9-12)  length 4  ✓✓ BEST!          │
└────────────────────────────────────────────────────┘
```

## Complexity Analysis

| Complexity | Value | Explanation |
|------------|-------|-------------|
| **Time** | O(n³) | n² substrings × O(n) for checking each |
| **Space** | O(m) | where m = length of t (frequency maps) |

### Why O(n³)?
- Outer loop: n iterations (starting index)
- Inner loop: n iterations (ending index)
- Check function: O(n) in worst case to verify all characters
- Total: n × n × n = n³

### For our example:
- n = 13
- Substrings = 13×14/2 = 91
- Each check scans up to 13 characters
- ~1183 operations

### Why This is Inefficient for Large Inputs:
- For n = 100,000 (typical LeetCode constraint)
- 10¹⁵ operations → impossible!
- We need the O(n) sliding window solution

## Optimization Insight

The brute force approach is **correct but impractical**. The main inefficiencies are:
1. **Rechecking the same characters** repeatedly
2. **Not using information** from previous iterations
3. **No early termination** when window can't get smaller

The optimal solution uses **sliding window with two pointers** to achieve O(n) time complexity by maintaining a dynamic window and expanding/shrinking it intelligently.