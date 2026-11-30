---
notion_page_id: 3f5db6aa-17a8-81a5-8553-d0e8b4e8fa32
---
```java
Netbanking is trying to withdraw the amount 500 Netbanking is processing .... Netbanking completed , teh balance is 500 Atm is trying to withdraw the amount 1000 insufficient funds Google Pay is trying to deposit the amount 1000 Processing the deposition Google Pay completed , teh balance is 2000
```

explanation
Excellent — this output is **100% correct**, and your question “**how**” is exactly what you should be asking.  
Let’s **replay the execution like a movie**, step by step, with **locks, thread states, and timing**.

---

# 🔑 First, ONE crucial fact (anchor this)

```java
public synchronized void withdraw(...)
public synchronized void deposit(...)
```

👉 **Both methods use the SAME OBJECT LOCK**  
👉 Lock = **the `BankAccount` object**

So:

- Only **ONE thread** can be inside **withdraw OR deposit**
    
- Others must **WAIT (BLOCKED)**
    

---

# 🧵 Threads involved (with names)

|Thread|Method|
|---|---|
|NetBanking-Thread|withdraw(500)|
|ATM-Thread|withdraw(1000)|
|GooglePay-Thread|deposit(1000)|

All share **the same `BankAccount` instance**.

---

# 🎬 Timeline: WHAT ACTUALLY HAPPENED

Initial state:

```
balance = 1000
```

---

## ⏱️ STEP 1 — NetBanking gets the lock FIRST

Scheduler decides (this is important):

```
NetBanking-Thread → acquires BankAccount lock
ATM-Thread        → BLOCKED
GooglePay-Thread → BLOCKED
```

### Output:

```
Netbanking is trying to withdraw the amount 500
Netbanking is processing ....
```

Then:

```java
Thread.sleep(5000);
```

🔒 Lock is HELD during sleep  
Other threads are **BLOCKED**, not running

---

## ⏱️ STEP 2 — NetBanking finishes

```java
balance = 1000 - 500 = 500
```

Output:

```
Netbanking completed , the balance is 500
```

Now:

```
NetBanking exits synchronized method
LOCK RELEASED
```

---

## ⏱️ STEP 3 — ATM gets the lock next

Scheduler choice again (not guaranteed order, but this run chose ATM).

```
ATM-Thread → acquires lock
GooglePay-Thread → BLOCKED
```

ATM logic:

```java
if (amount <= balance)
if (1000 <= 500) ❌ false
```

So:

```
Atm is trying to withdraw the amount 1000
insufficient funds
```

ATM exits → lock released immediately

---

## ⏱️ STEP 4 — GooglePay finally gets the lock

```
GooglePay-Thread → acquires lock
```

Deposit logic:

```java
balance += balance + amount;
```

⚠️ IMPORTANT — this line is a BUG (we’ll come back)

Calculation:

```
balance = 500 + 500 + 1000 = 2000
```

Output:

```
Google Pay is trying to deposit the amount 1000
Processing the deposition
Google Pay completed , the balance is 2000
```

Lock released → thread ends

---

# ✅ FINAL RESULT (matches your output)

```
Netbanking  withdraw → balance = 500
ATM withdraw fails
GooglePay deposit → balance = 2000
```

✔ Exactly what you saw

---

# 🧠 WHY THIS ORDER?

### Important truth:

> **Thread execution order is NOT based on start order**

This line:

```java
new Netbanking(account).start();
new AtmThread(account).start();
new GooglePay(account).start();
```

❌ does NOT mean NetBanking always runs first  
✅ Scheduler decides at runtime

In THIS run:

1. NetBanking got the lock
    
2. ATM second
    
3. GooglePay last
    

---

# 🔒 Why deposit waited even though it’s a different method?

Because:

```java
withdraw() → synchronized
deposit()  → synchronized
```

Both lock on:

```
this (same BankAccount object)
```

So:

```
withdraw 🔒
deposit  🔒   ← same lock
```

---

# ⚠️ VERY IMPORTANT BUG IN YOUR CODE

This line is **wrong**:

```java
balance += balance + amount;
```

It doubles balance every time 😄

### ✅ Correct version should be:

```java
balance += amount;
```

Otherwise:

- Deposit of 1000 on 500 becomes 2000
    
- Next deposit explodes exponentially
    

---

# 🧪 Want to SEE BLOCKED in IntelliJ?

Put a breakpoint on:

```java
Thread.sleep(5000);
```

Then:

1. Debug mode
    
2. Open **Threads tab**
    
3. You’ll see:
    

```
ATM-Thread        → BLOCKED
GooglePay-Thread → BLOCKED
```

Hover → shows:

```
BLOCKED (on object monitor)
```

---

# 🧠 FINAL MENTAL MODEL (lock visualization)

```
[ BankAccount LOCK ]
        |
        |-- NetBanking (inside)
        |-- ATM        (waiting)
        |-- GooglePay  (waiting)
```

---

# 🎯 ONE-LINE INTERVIEW ANSWER

> **Even though withdraw and deposit are different methods, they are synchronized on the same BankAccount object, so only one thread can execute either method at a time. Thread scheduling decides the execution order.**

---

If you want next:

- Convert this to **class lock**
    
- Show **deadlock**
    
- Show **WAITING vs BLOCKED**
    
- Rewrite using **ReentrantLock**
    
- Visualize with **thread dump**
    

Just say 👍