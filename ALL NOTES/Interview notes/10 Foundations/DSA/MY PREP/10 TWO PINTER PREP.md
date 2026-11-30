---
notion_page_id: 3f5db6aa-17a8-810b-bfb1-ff23dede9c41
---
# Two-Pointer DSA — Complete Pattern Map

This is the way I recommend you learn Two Pointers:

> **Don't memorize 30–40 solutions. Memorize the 5–6 pointer patterns and recognize which problem belongs to which pattern.**

---

# 1. COMPLETE TWO-POINTER TREE

```
ARRAY / STRING
│
└── TWO POINTERS
     │
     ├── 1. SLOW / FAST
     │    │
     │    ├── Move Zeroes
     │    ├── Remove Duplicates from Sorted Array
     │    ├── Remove Element
     │    ├── Remove Duplicates from Sorted Array II
     │    ├── Move Even/Odd elements
     │    └── Linked List Fast/Slow
     │         ├── Middle of Linked List
     │         ├── Linked List Cycle
     │         └── Happy Number
     │
     ├── 2. LEFT / RIGHT — OPPOSITE DIRECTION
     │    │
     │    ├── Two Sum II
     │    ├── Valid Palindrome
     │    ├── Reverse String
     │    ├── Container With Most Water
     │    ├── 3Sum
     │    ├── 4Sum
     │    ├── 3Sum Closest
     │    ├── Squares of a Sorted Array
     │    ├── Boats to Save People
     │    └── Valid Palindrome II
     │
     ├── 3. PARTITIONING
     │    │
     │    ├── TWO REGIONS
     │    │    ├── Sort Array By Parity
     │    │    ├── Sort Array By Parity II
     │    │    └── Partition Array According to Given Pivot
     │    │
     │    └── THREE REGIONS
     │         ├── Sort Colors
     │         └── Dutch National Flag
     │
     ├── 4. MERGING TWO SORTED ARRAYS / LISTS
     │    │
     │    ├── Merge Sorted Array
     │    ├── Merge Two Sorted Lists
     │    ├── Intersection of Two Arrays II
     │    ├── Intersection of Two Arrays
     │    └── Squares of a Sorted Array
     │
     ├── 5. TWO POINTERS + SORTING
     │    │
     │    ├── 3Sum
     │    ├── 4Sum
     │    ├── 3Sum Closest
     │    ├── 4Sum II
     │    ├── Boats to Save People
     │    ├── Assign Cookies
     │    └── Minimum Difference Between Largest
     │         and Smallest Value in Three Moves
     │
     └── 6. FAST / SLOW LINKED LIST
          │
          ├── Middle of Linked List
          ├── Linked List Cycle
          ├── Linked List Cycle II
          ├── Happy Number
          ├── Palindrome Linked List
          └── Reorder List
```

---

# 2. MERMAID — COMPLETE TWO-POINTER MAP

You can copy this directly into a Mermaid editor:

```mermaid
flowchart TD

A["TWO POINTERS"] --> B["Same Direction"]
A --> C["Opposite Direction"]
A --> D["Partition"]
A --> E["Merge"]
A --> F["Sort + Two Pointers"]
A --> G["Fast / Slow Linked List"]

B --> B1["Slow + Fast"]
B1 --> B2["Move Zeroes"]
B1 --> B3["Remove Duplicates"]
B1 --> B4["Remove Element"]
B1 --> B5["Remove Duplicates II"]

C --> C1["Left + Right"]
C1 --> C2["Two Sum II"]
C1 --> C3["Valid Palindrome"]
C1 --> C4["Reverse String"]
C1 --> C5["Container With Most Water"]
C1 --> C6["Squares of Sorted Array"]

D --> D1["Two Regions"]
D1 --> D2["Sort Array By Parity"]
D1 --> D3["Sort Array By Parity II"]

D --> D4["Three Regions"]
D4 --> D5["Sort Colors"]
D4 --> D6["Dutch National Flag"]
D4 --> D7["Partition Around Pivot"]

E --> E1["Two Sorted Inputs"]
E1 --> E2["Merge Sorted Array"]
E1 --> E3["Merge Two Sorted Lists"]
E1 --> E4["Intersection II"]

F --> F1["Sort First"]
F1 --> F2["3Sum"]
F1 --> F3["4Sum"]
F1 --> F4["3Sum Closest"]
F1 --> F5["Boats to Save People"]
F1 --> F6["Assign Cookies"]

G --> G1["1x / 2x Speed"]
G1 --> G2["Middle of Linked List"]
G1 --> G3["Linked List Cycle"]
G1 --> G4["Linked List Cycle II"]
G1 --> G5["Happy Number"]
G1 --> G6["Palindrome Linked List"]
G1 --> G7["Reorder List"]
```




# 3. PATTERN 1 — SLOW / FAST

This is the pattern you've already been studying.

### Diagram

```
[ processed ][ processed ][ unknown ][ unknown ]
      ↑                         ↑
     slow                      fast
```

`slow` tells us:

> "Where should I put the next valid element?"

`fast` tells us:

> "Which element am I currently examining?"

---

## Problems

### 1. Move Zeroes

```
[ non-zero ][ non-zero ][ unknown ]
      ↑                    ↑
     slow                 fast
```

LeetCode **283**

---

### 2. Remove Duplicates from Sorted Array

```
[ unique ][ unique ][ unknown ]
     ↑                   ↑
     i                   j
```

LeetCode **26**

---

### 3. Remove Element

```
[ valid ][ valid ][ unknown ]
    ↑                  ↑
    k                  i
```

LeetCode **27**

---

### 4. Remove Duplicates from Sorted Array II

Same concept, but now allow each number **at most twice**.

LeetCode **80**

---

## Core template

```
int slow = 0;

for (int fast = 0; fast < nums.length; fast++) {

    if (condition(nums[fast])) {
        nums[slow] = nums[fast];
        slow++;
    }
}
```

### Remember:

```
FAST → SEARCH
SLOW → PLACE
```

This is one of the most important templates in DSA.

---

# 4. PATTERN 2 — LEFT / RIGHT

Here the pointers start at opposite ends.

```
[ 1  2  3  4  5  6  7 ]
  ↑                   ↑
 left                right
```

Then they move toward each other.

```
       left →     ← right
```

This pattern is extremely important.

---

# 5. Two Sum II

Example:

```
[2, 7, 11, 15]
 ↑          ↑
left       right
```

Target = `9`

```
2 + 15 = 17
```

Too large → move right.

```
2 + 11 = 13
```

Still large.

```
2 + 7 = 9
```

Found.

### Template

```
int left = 0;
int right = nums.length - 1;

while (left < right) {

    int sum = nums[left] + nums[right];

    if (sum == target) {
        return ...;
    }
    else if (sum < target) {
        left++;
    }
    else {
        right--;
    }
}
```

LeetCode **167**

---

# 6. Valid Palindrome

```
"racecar"

 ↑           ↑
left        right
```

Compare:

```
r == r
a == a
c == c
e
```

Move:

```
left++
right--
```

LeetCode **125**

### Template

```
while (left < right) {

    if (s.charAt(left) != s.charAt(right)) {
        return false;
    }

    left++;
    right--;
}
```

---

# 7. Reverse String

```
[ h e l l o ]
  ↑       ↑
left    right
```

Swap:

```
[ o e l l h ]
```

Then:

```
   ↑   ↑
 left right
```

LeetCode **344**

### Template

```
while (left < right) {

    swap(left, right);

    left++;
    right--;
}
```

---

# 8. Container With Most Water

```
height = [1,8,6,2,5,4,8,3,7]

          ↑             ↑
         left          right
```

Calculate:

```
width × min(height[left], height[right])
```

Then move the pointer with the **smaller height**.

LeetCode **11**

This is a very important interview pattern.

---

# 9. 3Sum

This is where Two Pointers become extremely powerful.

First sort:

```
[-4,-1,-1,0,1,2]
```

Fix one number:

```
       i
       ↓
[-4,-1,-1,0,1,2]
       ↑       ↑
      left    right
```

Then solve:

```
nums[left] + nums[right] = -nums[i]
```

LeetCode **15**

### Pattern

```
SORT
  ↓
FIX ONE ELEMENT
  ↓
TWO POINTERS
```

This pattern is extremely important.

---

# 10. 4Sum

Same idea:

```
SORT
 ↓
FIX i
 ↓
FIX j
 ↓
LEFT + RIGHT
```

Diagram:

```
       i    j             left       right
       ↓    ↓               ↓          ↓
[ 1, 2, 3, 4, 5, 6, 7, 8, 9 ]
```

LeetCode **18**

---

# 11. 3Sum Closest

Same 3Sum structure:

```
SORT
 ↓
FIX i
 ↓
left/right
 ↓
find closest sum
```

LeetCode **16**

---

# 12. Squares of a Sorted Array

Interesting variation.

Input:

```
[-4,-1,0,3,10]
```

Squares:

```
[16,1,0,9,100]
```

The largest square must come from either:

```
left             right
 ↓                 ↓
-4                10
```

Compare absolute values.

```
|left| > |right|
```

Put square at the **end**.

Diagram:

```
[-4,-1,0,3,10]
 ↑           ↑
left       right

                ↓
       [ _, _, _, _, 100 ]
                    ↑
                   pos
```

LeetCode **977**

---

# 13. PATTERN 3 — PARTITIONING

This is the pattern from **Dutch National Flag**.

The idea:

> Divide the array into regions based on a condition.

---

## A. Two regions

Example:

```
[ EVEN ][ ODD ][ UNKNOWN ]
   ↑                 ↑
  left              right
```

---

# 14. Sort Array By Parity

Input:

```
[3,1,2,4]
```

Output:

```
[2,4,1,3]
```

Concept:

```
EVEN | ODD
```

LeetCode **905**

---

# 15. Sort Array By Parity II

Now we need:

```
even index → even number
odd index  → odd number
```

Example:

```
[4,2,5,7]

index:
 0 1 2 3

4 → even index ✓
2 → even index ✓
5 → odd index
7 → odd index
```

LeetCode **922**

---

# 16. Three regions — Dutch National Flag

This is your current problem.

```
[ 0 ][ 1 ][ UNKNOWN ][ 2 ]
  ↑    ↑       ↑       ↑
 low  mid     mid     high
```

Rules:

```
0 → left
1 → middle
2 → right
```

Template:

```
while (mid <= high) {

    if (nums[mid] == 0) {
        swap(low, mid);
        low++;
        mid++;
    }

    else if (nums[mid] == 1) {
        mid++;
    }

    else {
        swap(mid, high);
        high--;
    }
}
```

LeetCode **75**

---

# 17. Partition Array According to Given Pivot

Example:

```
[9,12,5,10,14,3,10]

pivot = 10
```

Want:

```
< 10 | = 10 | > 10
```

This is **literally the same conceptual structure as Sort Colors**.

```
[ < pivot ][ = pivot ][ UNKNOWN ][ > pivot ]
     ↑          ↑          ↑          ↑
    low        mid        mid        high
```

---

# 18. PATTERN 4 — MERGING

Another major Two-Pointer family.

You have **two sorted collections**.

```
A = [1,3,5,7]
      ↑

B = [2,4,6,8]
      ↑
```

Compare:

```
A[i] vs B[j]
```

Take the smaller one.

---

# 19. Merge Sorted Array

LeetCode **88**

Very important trick:

Instead of merging from the beginning, merge from the **end**.

```
A = [1,2,3,0,0,0]
     ↑     ↑
    i      k

B = [2,5,6]
        ↑
        j
```

Start:

```
i = m-1
j = n-1
k = m+n-1
```

Diagram:

```
        i              k
        ↓              ↓
[1,2,3,0,0,0]
     ↑
     j
[2,5,6]
```

Compare from right.

This avoids overwriting values.

---

# 20. Merge Two Sorted Lists

Linked lists:

```
A: 1 → 3 → 5
     ↑

B: 2 → 4 → 6
     ↑
```

Compare:

```
1 < 2
```

Take `1`.

Then:

```
3 > 2
```

Take `2`.

Result:

```
1 → 2 → 3 → 4 → 5 → 6
```

LeetCode **21**

---

# 21. Intersection of Two Arrays II

```
A = [1,2,2,3]
B = [2,2,4]
```

After sorting:

```
A = [1,2,2,3]
       ↑

B = [2,2,4]
       ↑
```

Compare:

```
A[i] == B[j]
```

Take it.

LeetCode **350**

---

# 22. PATTERN 5 — SORT + TWO POINTERS

This is one of the **highest-value interview patterns**.

The general recipe is:

```
UNSORTED ARRAY
      ↓
    SORT
      ↓
FIX ONE/TWO ELEMENTS
      ↓
LEFT + RIGHT POINTERS
```

Used by:

```
3Sum
4Sum
3Sum Closest
Boats to Save People
Assign Cookies
```

---

# 23. Boats to Save People

Example:

```
people = [3,2,2,1]
limit = 3
```

Sort:

```
[1,2,2,3]
 ↑     ↑
left  right
```

If:

```
people[left] + people[right] <= limit
```

Both can go into one boat.

Otherwise:

```
right--
```

LeetCode **881**

---

# 24. Assign Cookies

```
children greed:
[1,2,3]

cookies:
[1,1]
```

Sort both.

```
greed:  [1,2,3]
          ↑

cookie: [1,1]
          ↑
```

Try to satisfy the smallest requirement first.

LeetCode **455**

---

# 25. PATTERN 6 — FAST / SLOW LINKED LIST

This is a completely different-looking problem, but the same pointer philosophy.

```
slow → one step
fast → two steps
```

---

# 26. Middle of Linked List

```
1 → 2 → 3 → 4 → 5 → 6
    ↑         ↑
   slow      fast
```

Move:

```
slow = slow.next
fast = fast.next.next
```

When:

```
fast == null
```

slow is at the middle.

LeetCode **876**

For 12 nodes:

```
1 → 2 → 3 → 4 → 5 → 6 → 7 → 8 → 9 → 10 → 11 → 12
                ↑                         ↑
              slow                      fast
```

Eventually slow reaches the middle.

---

# 27. Linked List Cycle

LeetCode **141**

```
1 → 2 → 3 → 4
        ↑     ↓
        └─────┘
```

Use:

```
slow → 1 step
fast → 2 steps
```

If they meet:

```
slow == fast
```

there is a cycle.

---

# 28. Linked List Cycle II

LeetCode **142**

Same:

```
slow → 1
fast → 2
```

But after they meet, reset one pointer to head.

Then move both one step.

Their meeting point is the cycle start.

This is a very important **advanced slow/fast template**.

---

# 29. Happy Number

LeetCode **202**

This is a sneaky Fast/Slow Pointer problem.

Example:

```
19
 ↓
82
 ↓
68
 ↓
100
 ↓
1
```

If numbers enter a cycle, slow and fast eventually meet.

Conceptually:

```
slow → f(n)
fast → f(f(n))
```

So Fast/Slow isn't limited to linked lists.

---

# 30. Palindrome Linked List

LeetCode **234**

Combination of multiple patterns:

```
Find middle
     ↓
Reverse second half
     ↓
Compare two halves
```

Diagram:

```
1 → 2 → 3 → 2 → 1
        ↑
      middle
        ↓
1 → 2 → 3 ← 2 ← 1
    ↑       ↑
   left    right
```

This is a **pattern-combination problem**.

---

# 31. Reorder List

LeetCode **143**

Another combination:

```
Find middle
     ↓
Reverse second half
     ↓
Merge two halves
```

Example:

```
1 → 2 → 3 → 4 → 5
```

becomes:

```
1 → 5 → 2 → 4 → 3
```

This is an excellent advanced Two-Pointer problem.

---

# 32. The Most Important Templates

Now reduce everything to these templates.

---

## TEMPLATE A — Slow / Fast

```
int slow = 0;

for (int fast = 0; fast < n; fast++) {

    if (condition) {
        // put valid element at slow
        slow++;
    }
}
```

Use for:

```
Move Zeroes
Remove Duplicates
Remove Element
Remove Duplicates II
```

Mental model:

```
[ CORRECT ][ CORRECT ][ UNKNOWN ]
     ↑                    ↑
    slow                 fast
```

---

# TEMPLATE B — Left / Right

```
int left = 0;
int right = n - 1;

while (left < right) {

    if (condition) {
        left++;
    }
    else {
        right--;
    }
}
```

Use for:

```
Two Sum II
Valid Palindrome
Container With Most Water
Reverse String
3Sum
4Sum
```

Mental model:

```
[ ← ← ←       → → → ]
  left          right
```

---

# TEMPLATE C — Swap Left / Right

```
while (left < right) {

    swap(nums, left, right);

    left++;
    right--;
}
```

Use for:

```
Reverse String
Reverse Array
Palindrome-style problems
```

---

# TEMPLATE D — Partition Two Regions

```
int left = 0;
int right = n - 1;

while (left <= right) {

    if (belongsLeft(nums[left])) {
        left++;
    }

    else if (belongsRight(nums[right])) {
        right--;
    }

    else {
        swap(nums, left, right);
        left++;
        right--;
    }
}
```

Mental model:

```
[ LEFT ][ UNKNOWN ][ RIGHT ]
   ↑                  ↑
 left               right
```

Examples:

```
Sort Array By Parity
Partition problems
```

---

# TEMPLATE E — Dutch National Flag

```
int low = 0;
int mid = 0;
int high = n - 1;

while (mid <= high) {

    if (belongsLeft(nums[mid])) {
        swap(nums, low, mid);
        low++;
        mid++;
    }

    else if (belongsMiddle(nums[mid])) {
        mid++;
    }

    else {
        swap(nums, mid, high);
        high--;
    }
}
```

Mental model:

```
[ LEFT ][ MIDDLE ][ UNKNOWN ][ RIGHT ]
   ↑        ↑         ↑          ↑
  low      mid       mid        high
```

Examples:

```
Sort Colors
Dutch National Flag
3-way partition
Partition around pivot
```

---

# TEMPLATE F — Merge Two Sorted Arrays

```
int i = 0;
int j = 0;

while (i < a.length && j < b.length) {

    if (a[i] < b[j]) {
        // take a[i]
        i++;
    } else {
        // take b[j]
        j++;
    }
}
```

Mental model:

```
A: [1,3,5,7]
     ↑
     i

B: [2,4,6,8]
     ↑
     j
```

Examples:

```
Merge Sorted Array
Merge Two Sorted Lists
Intersection of Two Arrays II
```

---

# TEMPLATE G — Sort + Two Pointer

```
Arrays.sort(nums);

for (int i = 0; i < nums.length; i++) {

    int left = i + 1;
    int right = nums.length - 1;

    while (left < right) {

        // evaluate nums[i], nums[left], nums[right]

        if (condition) {
            left++;
        }
        else {
            right--;
        }
    }
}
```

Examples:

```
3Sum
4Sum
3Sum Closest
```

This one is **extremely important for product-company interviews**.

---

# 33. FINAL MERMAID — WHAT YOU SHOULD MEMORIZE

#chatgpt-mermaid-_r_2vf_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(237, 237, 237);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-_r_2vf_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-_r_2vf_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-_r_2vf_ .error-icon{fill:rgb(48, 48, 48);}#chatgpt-mermaid-_r_2vf_ .error-text{fill:rgb(237, 237, 237);stroke:rgb(237, 237, 237);}#chatgpt-mermaid-_r_2vf_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-_r_2vf_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-_r_2vf_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-_r_2vf_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-_r_2vf_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-_r_2vf_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-_r_2vf_ .marker{fill:rgb(175, 175, 175);stroke:rgb(175, 175, 175);}#chatgpt-mermaid-_r_2vf_ .marker.cross{stroke:rgb(175, 175, 175);}#chatgpt-mermaid-_r_2vf_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-_r_2vf_ p{margin:0;}#chatgpt-mermaid-_r_2vf_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(237, 237, 237);}#chatgpt-mermaid-_r_2vf_ .cluster-label text{fill:rgb(237, 237, 237);}#chatgpt-mermaid-_r_2vf_ .cluster-label span{color:rgb(237, 237, 237);}#chatgpt-mermaid-_r_2vf_ .cluster-label span p{background-color:transparent;}#chatgpt-mermaid-_r_2vf_ .label text,#chatgpt-mermaid-_r_2vf_ span{fill:rgb(237, 237, 237);color:rgb(237, 237, 237);}#chatgpt-mermaid-_r_2vf_ .node rect,#chatgpt-mermaid-_r_2vf_ .node circle,#chatgpt-mermaid-_r_2vf_ .node ellipse,#chatgpt-mermaid-_r_2vf_ .node polygon,#chatgpt-mermaid-_r_2vf_ .node path{fill:rgb(65, 49, 17);stroke:rgb(217, 163, 55);stroke-width:1px;}#chatgpt-mermaid-_r_2vf_ .rough-node .label text,#chatgpt-mermaid-_r_2vf_ .node .label text,#chatgpt-mermaid-_r_2vf_ .image-shape .label,#chatgpt-mermaid-_r_2vf_ .icon-shape .label{text-anchor:middle;}#chatgpt-mermaid-_r_2vf_ .node .katex path{fill:#000;stroke:#000;stroke-width:1px;}#chatgpt-mermaid-_r_2vf_ .rough-node .label,#chatgpt-mermaid-_r_2vf_ .node .label,#chatgpt-mermaid-_r_2vf_ .image-shape .label,#chatgpt-mermaid-_r_2vf_ .icon-shape .label{text-align:center;}#chatgpt-mermaid-_r_2vf_ .node.clickable{cursor:pointer;}#chatgpt-mermaid-_r_2vf_ .root .anchor path{fill:rgb(175, 175, 175)!important;stroke-width:0;stroke:rgb(175, 175, 175);}#chatgpt-mermaid-_r_2vf_ .arrowheadPath{fill:rgb(175, 175, 175);}#chatgpt-mermaid-_r_2vf_ .edgePath .path{stroke:rgb(175, 175, 175);stroke-width:1px;}#chatgpt-mermaid-_r_2vf_ .flowchart-link{stroke:rgb(175, 175, 175);fill:none;}#chatgpt-mermaid-_r_2vf_ .edgeLabel{background-color:rgb(0, 0, 0);text-align:center;}#chatgpt-mermaid-_r_2vf_ .edgeLabel p{background-color:rgb(0, 0, 0);}#chatgpt-mermaid-_r_2vf_ .edgeLabel rect{opacity:0.5;background-color:rgb(0, 0, 0);fill:rgb(0, 0, 0);}#chatgpt-mermaid-_r_2vf_ .labelBkg{background-color:rgba(0, 0, 0, 0.5);}#chatgpt-mermaid-_r_2vf_ .cluster rect{fill:rgb(48, 48, 48);stroke:rgba(255, 255, 255, 0.15);stroke-width:1px;}#chatgpt-mermaid-_r_2vf_ .cluster text{fill:rgb(237, 237, 237);}#chatgpt-mermaid-_r_2vf_ .cluster span{color:rgb(237, 237, 237);}#chatgpt-mermaid-_r_2vf_ div.mermaidTooltip{position:absolute;text-align:center;max-width:200px;padding:2px;font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:12px;background:rgb(48, 48, 48);border:1px solid rgba(255, 255, 255, 0.15);border-radius:2px;pointer-events:none;z-index:100;}#chatgpt-mermaid-_r_2vf_ .flowchartTitleText{text-anchor:middle;font-size:18px;fill:rgb(237, 237, 237);}#chatgpt-mermaid-_r_2vf_ rect.text{fill:none;stroke-width:0;}#chatgpt-mermaid-_r_2vf_ .icon-shape,#chatgpt-mermaid-_r_2vf_ .image-shape{background-color:rgb(0, 0, 0);text-align:center;}#chatgpt-mermaid-_r_2vf_ .icon-shape p,#chatgpt-mermaid-_r_2vf_ .image-shape p{background-color:rgb(0, 0, 0);padding:2px;}#chatgpt-mermaid-_r_2vf_ .icon-shape .label rect,#chatgpt-mermaid-_r_2vf_ .image-shape .label rect{opacity:0.5;background-color:rgb(0, 0, 0);fill:rgb(0, 0, 0);}#chatgpt-mermaid-_r_2vf_ .label-icon{display:inline-block;height:1em;overflow:visible;vertical-align:-0.125em;}#chatgpt-mermaid-_r_2vf_ .node .label-icon path{fill:currentColor;stroke:revert;stroke-width:revert;}#chatgpt-mermaid-_r_2vf_ .node .neo-node{stroke:rgb(217, 163, 55);}#chatgpt-mermaid-_r_2vf_ [data-look="neo"].node rect,#chatgpt-mermaid-_r_2vf_ [data-look="neo"].cluster rect,#chatgpt-mermaid-_r_2vf_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-_r_2vf_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_2vf_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-_r_2vf_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-_r_2vf_-gradient);stroke-width:1px;}#chatgpt-mermaid-_r_2vf_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_2vf_ [data-look="neo"].node .neo-line path{stroke:rgb(217, 163, 55);filter:none;}#chatgpt-mermaid-_r_2vf_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-_r_2vf_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_2vf_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-_r_2vf_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-_r_2vf_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_2vf_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-_r_2vf_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_2vf_ .node text{font-size:14px;font-weight:600;letter-spacing:normal;fill:rgb(255, 228, 140);}#chatgpt-mermaid-_r_2vf_ .edgeLabels text{font-size:13px;font-weight:600;letter-spacing:-0.08px;fill:rgb(255, 228, 140);}#chatgpt-mermaid-_r_2vf_ .node tspan[font-weight="normal"],#chatgpt-mermaid-_r_2vf_ .edgeLabels tspan[font-weight="normal"]{font-weight:600;}#chatgpt-mermaid-_r_2vf_ .edgeLabel .label rect{opacity:1;rx:13px;ry:13px;fill:rgb(39, 29, 0);stroke:rgb(95, 79, 26);stroke-width:1px;}#chatgpt-mermaid-_r_2vf_ .node rect,#chatgpt-mermaid-_r_2vf_ .node circle,#chatgpt-mermaid-_r_2vf_ .node ellipse,#chatgpt-mermaid-_r_2vf_ .node polygon,#chatgpt-mermaid-_r_2vf_ .node path{fill:rgb(77, 59, 0);stroke:rgba(255, 255, 255, 0.1);stroke-width:1px;}#chatgpt-mermaid-_r_2vf_ .node rect{rx:16px;ry:16px;}#chatgpt-mermaid-_r_2vf_ .node.mermaid-decision .label-container{fill:rgb(39, 29, 0);stroke:rgb(95, 79, 26);stroke-dasharray:2,2;}#chatgpt-mermaid-_r_2vf_ .edgePaths .flowchart-link{stroke:rgb(175, 175, 175);stroke-width:1px;stroke-linecap:round;stroke-linejoin:round;}#chatgpt-mermaid-_r_2vf_ .marker{fill:rgb(175, 175, 175);stroke:rgb(175, 175, 175);}#chatgpt-mermaid-_r_2vf_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}TWO POINTERSSame DirectionOpposite DirectionPartitionMergeSort + Two PointersFast / Slow Linked ListSlow + FastMove ZeroesRemove DuplicatesRemove ElementRemove Duplicates IILeft + RightTwo Sum IIValid PalindromeReverse StringContainer With Most WaterSquares of Sorted ArrayTwo RegionsSort Array By ParitySort Array By Parity IIThree RegionsSort ColorsDutch National FlagPartition Around PivotTwo Sorted InputsMerge Sorted ArrayMerge Two Sorted ListsIntersection IISort First3Sum4Sum3Sum ClosestBoats to Save PeopleAssign Cookies1x / 2x SpeedMiddle of Linked ListLinked List CycleLinked List Cycle IIHappy NumberPalindrome Linked ListReorder List

---

# 34. ⭐ Your Two-Pointer Study Order

Don't solve these randomly. I recommend this order:

### Level 1 — Learn the basic pointer movement

```
1. Reverse String — LC 344
2. Valid Palindrome — LC 125
3. Two Sum II — LC 167
```

### Level 2 — Slow/Fast array

```
4. Remove Element — LC 27
5. Remove Duplicates — LC 26
6. Move Zeroes — LC 283
7. Remove Duplicates II — LC 80
```

### Level 3 — Partition

```
8. Sort Array By Parity — LC 905
9. Sort Array By Parity II — LC 922
10. Sort Colors — LC 75
```

### Level 4 — Two Pointer + Sorting

```
11. 3Sum — LC 15
12. 3Sum Closest — LC 16
13. 4Sum — LC 18
14. Boats to Save People — LC 881
```

### Level 5 — More advanced

```
15. Container With Most Water — LC 11
16. Squares of a Sorted Array — LC 977
17. Merge Sorted Array — LC 88
18. Merge Two Sorted Lists — LC 21
19. Palindrome Linked List — LC 234
20. Reorder List — LC 143
21. Linked List Cycle — LC 141
22. Linked List Cycle II — LC 142
```

---

# 🧠 The One Thing I Want You to Remember

When you see an array problem, **don't immediately think about the code**.

Ask these questions:

```
                    ARRAY PROBLEM
                         │
                         ▼
             Can I maintain a region?
                         │
              ┌──────────┴──────────┐
              │                     │
             YES                    NO
              │
              ▼
       What type of region?
              │
      ┌───────┼────────┐
      │       │        │
      ▼       ▼        ▼
   VALID   LEFT/RIGHT  3 REGIONS
   +       FROM ENDS      │
   UNKNOWN     │          │
      │        │          │
      ▼        ▼          ▼
 slow/fast  left/right  low/mid/high
```

So when you see:

```
Move Zeroes
```

think:

> **Slow/Fast**

When you see:

```
Two Sum II
```

think:

> **Left/Right**

When you see:

```
3Sum
```

think:

> **Sort → Fix one → Left/Right**

When you see:

```
Sort Colors
```

think:

> **Low/Mid/High → Three regions**

When you see:

```
Middle of Linked List
```

think:

> **Slow 1 step / Fast 2 steps**

That is the **real Two-Pointer pattern recognition skill** you're trying to build.