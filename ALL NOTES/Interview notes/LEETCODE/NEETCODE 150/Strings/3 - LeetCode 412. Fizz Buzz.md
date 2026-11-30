---
notion_page_id: 3f5db6aa-17a8-8100-b2e1-e3285b482881
---
LeetCode **412. Fizz Buzz** is one of the simplest but most popular problems — it’s often used as a warm‑up in interviews.

---

## 🔑 Problem Statement

Given an integer `n`, return a string array `answer` (1‑indexed) where:

- `answer[i] == "FizzBuzz"` if `i` is divisible by **3 and 5**.
- `answer[i] == "Fizz"` if `i` is divisible by **3**.
- `answer[i] == "Buzz"` if `i` is divisible by **5**.
- `answer[i] == i` (as a string) if none of the above conditions are true.

---

## ✅ Java Implementation

```java
import java.util.*;

public class FizzBuzz {
    public List<String> fizzBuzz(int n) {
        List<String> result = new ArrayList<>();

        for (int i = 1; i <= n; i++) {
            if (i % 3 == 0 && i % 5 == 0) {
                result.add("FizzBuzz");
            } else if (i % 3 == 0) {
                result.add("Fizz");
            } else if (i % 5 == 0) {
                result.add("Buzz");
            } else {
                result.add(String.valueOf(i));
            }
        }
        return result;
    }

    public static void main(String[] args) {
        FizzBuzz fb = new FizzBuzz();
        System.out.println(fb.fizzBuzz(15));
    }
}
```

---

## 🧩 Dry Run Example

For `n = 15`:

```
1 → "1"
2 → "2"
3 → "Fizz"
4 → "4"
5 → "Buzz"
6 → "Fizz"
7 → "7"
8 → "8"
9 → "Fizz"
10 → "Buzz"
11 → "11"
12 → "Fizz"
13 → "13"
14 → "14"
15 → "FizzBuzz"
```

**Output:**  
`["1","2","Fizz","4","Buzz","Fizz","7","8","Fizz","Buzz","11","Fizz","13","14","FizzBuzz"]`

---

## 📊 Variations

- **StringBuilder optimization** → build strings dynamically instead of multiple if‑else.
- **HashMap approach** → store divisors and words, loop through keys.
- **Functional style** → use Java Streams for concise code.

---

Nav, since you enjoy **visual dry runs**, would you like me to prepare a **Mermaid diagram showing the loop iteration, value of `i`, and what gets added to the result list at each step**? That way you’ll see the FizzBuzz flow clearly.