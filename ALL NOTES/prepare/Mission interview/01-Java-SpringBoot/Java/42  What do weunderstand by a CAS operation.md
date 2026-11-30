---
notion_page_id: 3f5db6aa-17a8-8121-a4b8-ffb2a464e988
---
Alright, let’s slow this down and break **CAS (Compare-And-Swap)** into a very simple story.

---

## **1. What is CAS?**

CAS is like saying:

> "Change this value **only if** it’s still what I think it is."

It’s a **lock-free** way for multiple threads to safely update the same variable **without blocking** each other.

---

## **2. Why is it needed?**

Imagine 2 people trying to update a shared bank balance at the same time.  
If you simply say _balance = balance + 10_, they might both read the same old balance and overwrite each other’s changes.

CAS ensures:

- Before updating, check if the value hasn’t been changed by someone else.
    
- If it’s changed, try again with the new value.
    

---

## **3. How it works (step-by-step)**

CAS takes **three arguments**:

```
CAS(memory_location, expected_value, new_value)
```

Steps:

1. **Read** the current value from `memory_location`.
    
2. **Compare** it with `expected_value`.
    
3. If they are **equal** → update to `new_value` and return _true_ (success).
    
4. If they are **not equal** → do **not** update and return _false_ (failure).  
    This means someone else changed it — you retry.
    

---

## **4. Example**

Let’s say a variable `count = 5`.

Thread A wants to change `count` to 6, but only if it’s still 5:

```
CAS(count, 5, 6)  // success → count becomes 6
```

Thread B, at the same time, wants to change `count` to 7 but assumes it’s still 5:

```
CAS(count, 5, 7)  // fails → because count is now 6
```

---

## **5. In Java**

You don’t call CAS directly — Java provides **`AtomicInteger`, `AtomicLong`, `AtomicReference`** etc., which internally use CAS via `Unsafe.compareAndSwapXXX()`.

Example:

```java
import java.util.concurrent.atomic.AtomicInteger;

public class CasExample {
    public static void main(String[] args) {
        AtomicInteger atomicCount = new AtomicInteger(5);

        boolean updated = atomicCount.compareAndSet(5, 6); // true
        System.out.println(updated + " " + atomicCount.get()); // true 6

        boolean failed = atomicCount.compareAndSet(5, 7); // false
        System.out.println(failed + " " + atomicCount.get()); // false 6
    }
}
```

---

✅ **Summary**:  
CAS is a way to safely update a variable in a multi-threaded environment **without locking**, by checking if the variable’s value hasn’t changed before setting a new one.

---

If you want, I can now **draw a visual timeline of two threads using CAS vs not using CAS** so you can see why it prevents race conditions.  
Do you want me to make that?