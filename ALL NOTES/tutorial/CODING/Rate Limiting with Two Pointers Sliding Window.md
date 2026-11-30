---
notion_page_id: 3f5db6aa-17a8-8164-b19c-d67d82d79f61
---
## Rate Limiting with Two Pointers (Sliding Window)

Rate limiting controls **how many requests a user can make in a time window**.

Example rule:

```text
Allow at most 3 requests in 10 seconds
```

If more than 3 requests arrive within those 10 seconds → **reject the request**.

Two pointers help us **track the current time window efficiently**.

---

# 1. Idea

We maintain a **window of request timestamps**.

```text
left  → oldest request in the window
right → newest request
```

If the time difference exceeds the window size → move `left`.

So the window always contains **valid requests inside the time range**.

---

# 2. Example

Requests arrive at these seconds:

```text
requests = [1,2,3,5,6,7,9]
limit = 3 requests
window = 5 seconds
```

---

# 3. Visualization

```text
Time:      1   2   3   5   6   7   9
Index:     0   1   2   3   4   5   6
```

---

# 4. Sliding Window Steps

### Step 1

```
left = 0
right = 0
window = [1]
count = 1
```

Allowed.

---

### Step 2

```
left = 0
right = 1
window = [1,2]
count = 2
```

Allowed.

---

### Step 3

```
left = 0
right = 2
window = [1,2,3]
count = 3
```

Still allowed.

---

### Step 4

Next request at **5**

Check window:

```
5 - 1 = 4 seconds
```

Still inside window.

```
window = [1,2,3,5]
count = 4
```

Now exceeds limit → **reject request**.

---

### Step 5

Next request **6**

Move left until window valid.

```
6 - 1 = 5 → move left
```

Now

```
window = [2,3,5,6]
```

Still 4 → reject.

Move again

```
window = [3,5,6]
```

Now valid.

---

# 5. Diagram

```
Time →

1   2   3   5   6   7   9
^
L
^
R
```

Window grows:

```
[1,2,3]
```

When exceeding:

```
[1,2,3,5]  ❌ limit exceeded
```

Shrink from left:

```
[2,3,5]
```

---

# 6. Algorithm

```
left = 0

for right from 0 → n
    while requests[right] - requests[left] > windowSize
        left++

    if window size > limit
        reject request
    else
        allow request
```

---

# 7. Java Implementation

```java
import java.util.*;

public class RateLimiter {

    public static void rateLimit(int[] requests, int limit, int window) {

        int left = 0;

        for(int right = 0; right < requests.length; right++) {

            while(requests[right] - requests[left] > window) {
                left++;
            }

            int count = right - left + 1;

            if(count > limit) {
                System.out.println("Request at " + requests[right] + " → Rejected");
            } else {
                System.out.println("Request at " + requests[right] + " → Allowed");
            }
        }
    }

    public static void main(String[] args) {

        int[] requests = {1,2,3,5,6,7,9};

        rateLimit(requests,3,5);
    }
}
```

---

# 8. Time Complexity

```
O(n)
```

Because each pointer moves **at most n times**.

---

# 9. Real System Example

APIs often use rules like:

```
100 requests / minute
10 login attempts / minute
```

Large systems like

- Google
    
- Amazon
    
- Cloudflare
    

use similar rate limiting strategies.

---

# 10. Why Two Pointers Works Well

Without sliding window:

```
Check every previous request
```

Complexity:

```
O(n²)
```

With two pointers:

```
O(n)
```

---

✅ If you'd like, I can also show you **how real production systems implement rate limiting** using:

- Token Bucket
    
- Leaky Bucket
    
- Fixed Window
    
- Sliding Window Log
    

These are **very common system design interview topics**.