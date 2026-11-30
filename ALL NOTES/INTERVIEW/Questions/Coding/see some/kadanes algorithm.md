---
notion_page_id: 3f5db6aa-17a8-8138-bb9f-ca9e175fa23f
---
Absolutely. Let's forget the code for a moment and understand **Kadane's Algorithm from the philosophy first**. Once the idea is clear, the code becomes almost obvious.

## 1. What is Kadane's Algorithm?

**Kadane's Algorithm** is an algorithm for solving this problem:

> **Given an array containing positive and negative numbers, find the contiguous subarray having the maximum sum.**

For example:

```
[42, 15, -12, 8, -6, -32]
```

Possible contiguous subarrays include:

```
[42]
[42, 15]
[42, 15, -12]
[15, -12, 8]
[-12, 8, -6]
[8, -6]
...
```

We want the one with the **largest sum**.

Here:

```
42 + 15 = 57
```

So the answer is:

```
57
```

and the maximum-sum subarray is:

```
[42, 15]
```

---

# 2. Why do we need Kadane's Algorithm?

The obvious approach is:

> "Let's generate every possible contiguous subarray and calculate its sum."

For example:

```
[42]
[42,15]
[42,15,-12]
[42,15,-12,8]
...
```

There are a lot of possible subarrays.

For an array of `n` elements, there can be approximately:

```
n × (n + 1) / 2
```

subarrays.

So the brute-force approach can become **O(n²)** or worse depending on how you calculate the sums.

Kadane asks:

> **Can I make one decision at every element instead of examining every possible subarray?**

Yes.

That's the important idea.

---

# 3. The philosophy of Kadane's Algorithm

This is the most important part.

Imagine you're walking through the array.

You have a "current team" of numbers.

For every new number, you ask:

> **Should I continue with my previous group, or should I throw the previous group away and start a new group from here?**

That's it.

There are only two choices:

```
           Current number
                |
        ┌───────┴────────┐
        ↓                ↓
 Continue old group   Start new group
```

How do we decide?

### If the previous sum is positive

Keep it.

```
previous sum = +20
current number = 5

20 + 5 = 25
```

The previous numbers are helping us.

### If the previous sum is negative

Throw it away.

```
previous sum = -20
current number = 5

-20 + 5 = -15
```

Why carry that negative baggage?

Instead:

```
5
```

So:

> **A negative sum is baggage. Drop it.**

This is the core philosophy of Kadane's Algorithm.

---

# 4. Your array

Let's use better variable names:

```
int[] numbers = {42, 15, -12, 8, -6, -32};
```

And:

```
int currentSum = numbers[0];
int maxSum = numbers[0];
```

Meaning:

### `currentSum`

> "What is the best subarray sum that ends RIGHT HERE?"

### `maxSum`

> "What is the best sum I have seen anywhere so far?"

These two variables are the entire algorithm.

---

# 5. Correct code

```
int[] numbers = {42, 15, -12, 8, -6, -32};

int currentSum = numbers[0];
int maxSum = numbers[0];

for (int i = 1; i < numbers.length; i++) {

    if (currentSum > 0) {
        currentSum = currentSum + numbers[i];
    } else {
        currentSum = numbers[i];
    }

    if (currentSum > maxSum) {
        maxSum = currentSum;
    }
}

System.out.println(maxSum);
```

Output:

```
57
```

Now let's **completely dry-run it**.

---

# 6. Dry run — Step 1

Array:

```
index:    0    1     2    3    4     5
          ↓    ↓     ↓    ↓    ↓     ↓
numbers: [42, 15, -12,  8,  -6,  -32]
```

Initially:

```
currentSum = numbers[0];
maxSum = numbers[0];
```

Therefore:

```
currentSum = 42
maxSum     = 42
```

Visualize:

```
Current subarray:
[42]

currentSum = 42

Best subarray so far:
[42]

maxSum = 42
```

---

# 7. Step 2 — encounter 15

Now:

```
currentSum = 42
numbers[i] = 15
```

Ask:

> Is `currentSum` positive?

```
42 > 0
```

YES.

Therefore:

```
currentSum = currentSum + numbers[i];
```

So:

```
currentSum = 42 + 15
           = 57
```

Our current subarray is:

```
[42, 15]
```

Its sum:

```
42 + 15 = 57
```

Now compare:

```
currentSum = 57
maxSum     = 42
```

Since:

```
57 > 42
```

update:

```
maxSum = 57
```

Current situation:

```
Array:
[42, 15, -12, 8, -6, -32]
 ↑────↑
 current subarray

currentSum = 57
maxSum     = 57
```

---

# 8. Step 3 — encounter -12

Now:

```
currentSum = 57
numbers[i] = -12
```

Ask:

```
Is currentSum positive?
```

Yes:

```
57 > 0
```

So keep the previous subarray and add `-12`.

```
currentSum = 57 + (-12)
           = 45
```

Current subarray:

```
[42, 15, -12]
```

Sum:

```
42 + 15 - 12 = 45
```

Now:

```
currentSum = 45
maxSum     = 57
```

Is:

```
45 > 57 ?
```

No.

So:

```
maxSum remains 57
```

Visual:

```
[42, 15, -12, 8, -6, -32]
 ↑──────────↑
 current subarray

currentSum = 45
maxSum = 57
```

Notice something important:

**`-12` reduced our current sum, but it didn't make the entire subarray useless.**

We still have:

```
45
```

which is positive.

So we keep going.

---

# 9. Step 4 — encounter 8

Current state:

```
currentSum = 45
maxSum = 57
```

New number:

```
8
```

Ask:

```
45 > 0?
```

YES.

So:

```
currentSum = 45 + 8
           = 53
```

Current subarray:

```
[42, 15, -12, 8]
```

Sum:

```
42 + 15 - 12 + 8
= 53
```

Compare:

```
currentSum = 53
maxSum     = 57
```

`53` is not greater than `57`.

So:

```
maxSum = 57
```

---

# 10. Step 5 — encounter -6

Current:

```
currentSum = 53
maxSum = 57
```

New number:

```
-6
```

Again:

```
53 > 0
```

YES.

So keep going:

```
currentSum = 53 + (-6)
           = 47
```

Current subarray:

```
[42, 15, -12, 8, -6]
```

Sum:

```
47
```

Compare:

```
47 > 57 ?
```

No.

So:

```
maxSum = 57
```

---

# 11. Step 6 — encounter -32

Current:

```
currentSum = 47
maxSum = 57
```

New number:

```
-32
```

Since:

```
47 > 0
```

continue:

```
currentSum = 47 + (-32)
           = 15
```

Current subarray:

```
[42, 15, -12, 8, -6, -32]
```

Sum:

```
15
```

Compare:

```
15 > 57?
```

No.

So final:

```
maxSum = 57
```

---

# 12. Complete dry-run table

Now look at everything together:

|Index|Number|Previous `currentSum`|Decision|New `currentSum`|`maxSum`|
|---|---|---|---|---|---|
|0|42|—|Start|42|42|
|1|15|42|Continue|57|**57**|
|2|-12|57|Continue|45|57|
|3|8|45|Continue|53|57|
|4|-6|53|Continue|47|57|
|5|-32|47|Continue|15|57|

Final:

```
maxSum = 57
```

---

# 13. But where is the "magic"?

You might be thinking:

> "Okay, but why does checking whether `currentSum > 0` actually work?"

This is the most important question.

Suppose you have:

```
[-10, 5]
```

Would you want:

```
-10 + 5 = -5
```

or:

```
5
```

Obviously:

```
5
```

So we throw away `-10`.

Now suppose:

```
[10, -5, 8]
```

Should we throw away `10` just because `-5` appeared?

No.

Because:

```
10 + (-5) + 8 = 13
```

The previous group is still helping.

So the rule becomes:

```
currentSum > 0
       ↓
 previous numbers are helping
       ↓
      KEEP
```

and:

```
currentSum < 0
       ↓
 previous numbers are hurting
       ↓
      DROP
```

That's the **mathematical intuition** behind Kadane.

---

# 14. A very simple analogy

Imagine you're carrying money.

### Situation A

You currently have:

```
+$100
```

Someone gives you:

```
+$20
```

You obviously keep your $100.

```
100 + 20 = 120
```

### Situation B

You currently have:

```
-$100 debt
```

Someone gives you:

```
+$20
```

Would you carry the debt?

```
-100 + 20 = -80
```

No.

You'd rather start fresh with:

```
+20
```

That's essentially Kadane.

---

# 15. Another example where restarting actually happens

Your original array never gets `currentSum` below zero, so you haven't seen the most important part yet.

Let's use:

```
[-5, 4, -2, 10, -20, 7, 3]
```

Start:

```
currentSum = -5
maxSum = -5
```

### `4`

Previous:

```
currentSum = -5
```

It's negative.

So:

```
DROP -5
START WITH 4
```

```
currentSum = 4
maxSum = 4
```

Visual:

```
[-5, 4, -2, 10, -20, 7, 3]
     ↑
   START
```

---

### `-2`

Current sum is positive:

```
4 > 0
```

So continue:

```
4 + (-2) = 2
```

```
currentSum = 2
maxSum = 4
```

---

### `10`

```
2 + 10 = 12
```

Now:

```
currentSum = 12
maxSum = 12
```

---

### `-20`

```
12 + (-20) = -8
```

Now our current sum becomes negative.

This is important.

We have:

```
currentSum = -8
```

That means:

> "The subarray I'm currently carrying is now baggage."

---

### Next number = 7

We could do:

```
-8 + 7 = -1
```

or:

```
7
```

Obviously:

```
7
```

is better.

So Kadane says:

```
DROP EVERYTHING BEFORE 7
START NEW SUBARRAY
```

Visual:

```
[-5, 4, -2, 10, -20, 7, 3]
 ↑────────────────↑  ✗ DROP

                         ↑
                       START
```

Then:

```
currentSum = 7
```

Next:

```
7 + 3 = 10
```

Final answer:

```
12
```

from:

```
[4, -2, 10]
```

---

# 16. What problem does Kadane actually solve?

The classic problem is:

> **Maximum Subarray**

For example, LeetCode:

**Maximum Subarray — LeetCode 53**

Given:

```
[-2,1,-3,4,-1,2,1,-5,4]
```

Kadane finds:

```
[4,-1,2,1]
```

because:

```
4 + (-1) + 2 + 1 = 6
```

Answer:

```
6
```

---

# 17. What other problems can use Kadane's idea?

Kadane is more than one piece of code. It's a **pattern**.

You can use variations of the same idea for:

### 1. Maximum subarray sum

```
[-2,1,-3,4,-1,2,1,-5,4]
```

Answer:

```
6
```

### 2. Maximum subarray with indices

Not only find the sum, but also find:

```
start index
end index
```

### 3. Maximum circular subarray

Example:

```
[5,-3,5]
```

You can use Kadane's idea to handle the circular case.

### 4. Maximum subarray after transformations

Variations where you can modify/remove/flip an element often use a **Kadane-style DP**.

### 5. Maximum profit / gain sequences

When the problem can be transformed into:

```
positive contribution
negative contribution
```

Kadane's thinking can sometimes apply.

### 6. 2D maximum subarray

For matrices, Kadane can be combined with prefix sums/compression to find the maximum-sum rectangle.

---

# 18. The deeper connection: Dynamic Programming

This is actually a **Dynamic Programming** algorithm.

Why?

Because at every position we're asking:

> "What is the best answer ending at this position?"

Define:

```
currentSum[i]
```

as:

> Maximum subarray sum that **must end at index i**.

Then:

```
currentSum[i]
=
max(
    numbers[i],
    currentSum[i-1] + numbers[i]
)
```

That's the mathematical form of Kadane.

For example:

```
numbers = [-2, 1, -3, 4]
```

We calculate:

```
i = 0
current = -2

i = 1
max(1, -2 + 1)
= max(1, -1)
= 1

i = 2
max(-3, 1 + -3)
= max(-3, -2)
= -2

i = 3
max(4, -2 + 4)
= max(4, 2)
= 4
```

So:

```
[-2, 1, -3, 4]
          ↑
       best ending here = 4
```

And we keep the overall maximum separately.

---

# 19. The whole algorithm in one picture

```
                    New number
                        │
                        ▼
               ┌─────────────────┐
               │ currentSum > 0? │
               └────────┬────────┘
                        │
              ┌─────────┴─────────┐
              │                   │
             YES                  NO
              │                   │
              ▼                   ▼
       Continue old group    Throw it away
              │                   │
              ▼                   ▼
   currentSum += number     currentSum = number
              │                   │
              └─────────┬─────────┘
                        ▼
                Is currentSum
                  > maxSum?
                        │
                        ▼
                  Update maxSum
```

---

# 20. The philosophy in one sentence

If you remember **only one thing**, remember this:

> **"If the sum I've accumulated so far is helping me, carry it forward. If it's hurting me, abandon it and start fresh."**

Or even shorter:

> **Positive baggage → keep it.  
> Negative baggage → drop it.**

And:

```
currentSum → best subarray ending HERE
maxSum     → best subarray found ANYWHERE
```

That's Kadane's Algorithm.