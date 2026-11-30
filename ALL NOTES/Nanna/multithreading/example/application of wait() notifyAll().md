---
notion_page_id: 3f5db6aa-17a8-81a7-ac09-e2d5c03d6b57
---
Perfect 👍  
Now you are entering **REAL multithreading territory**: **`wait()` / `notify()` coordination**.

Your requirement is **exactly correct**:

> ❝ If withdraw amount is greater than balance, the thread should WAIT until some other thread DEPOSITS money ❞

This is **classic producer–consumer / bank account problem**.

Let’s build it **step by step**, fix your code, and explain **what actually happens in JVM**.

---

# 1️⃣ VERY IMPORTANT RULES (must know before coding)

### 🔴 Rule 1: `wait()` and `notify()`

- Can be called **ONLY inside synchronized context**
    
- They act on the **same object lock**
    

### 🔴 Rule 2: `wait()` does TWO things

1. Releases the **object lock**
    
2. Puts thread into **WAITING state**
    

### 🔴 Rule 3: `notify()`

- Wakes up **one waiting thread**
    
- The thread does **NOT run immediately**
    
- It must **re-acquire the lock first**
    

---

# 2️⃣ Correct BankAccount using `wait()` / `notify()`

### ✅ Fixed + Correct Code

```java
public class BankAccount {

    private int balance = 1000;

    public synchronized void withdraw(String channel, int amount) {
        System.out.println(channel + " wants to withdraw " + amount);

        while (amount > balance) {   // 🔥 while, NOT if
            System.out.println(channel + " waiting due to insufficient balance");
            try {
                wait(); // releases lock & goes to WAITING
            } catch (InterruptedException e) {
                e.printStackTrace();
            }
        }

        // Once sufficient balance is available
        balance -= amount;
        System.out.println(channel + " completed withdrawal. Balance = " + balance);
    }

    public synchronized void deposit(String channel, int amount) {
        System.out.println(channel + " depositing " + amount);

        balance += amount;
        System.out.println(channel + " completed deposit. Balance = " + balance);

        notifyAll(); // 🔔 wake up waiting threads
    }
}
```

---

# 3️⃣ WHY `while` and NOT `if` ❗ (VERY IMPORTANT)

### ❌ Wrong

```java
if (amount > balance) {
    wait();
}
```

### ✅ Correct

```java
while (amount > balance) {
    wait();
}
```

### Why?

Because:

- Thread may wake up **without sufficient balance**
    
- Multiple threads may wake up together
    
- This is called **spurious wakeup**
    

👉 **ALWAYS re-check the condition**

---

# 4️⃣ Thread classes (same as yours, no change)

```java
class AtmThread extends Thread {
    private BankAccount account;

    AtmThread(BankAccount account) {
        super("ATM-Thread");
        this.account = account;
    }

    public void run() {
        account.withdraw("ATM", 1000);
    }
}

class Netbanking extends Thread {
    private BankAccount account;

    Netbanking(BankAccount account) {
        super("NetBanking-Thread");
        this.account = account;
    }

    public void run() {
        account.withdraw("NetBanking", 500);
    }
}

class GooglePay extends Thread {
    private BankAccount account;

    GooglePay(BankAccount account) {
        super("GooglePay-Thread");
        this.account = account;
    }

    public void run() {
        account.deposit("GooglePay", 1000);
    }
}
```

---

# 5️⃣ Execution Timeline (THIS IS KEY)

Initial:

```
balance = 1000
```

---

## ⏱️ STEP 1 — ATM tries withdraw(1000)

```
ATM enters withdraw
amount <= balance ✔
withdraws
balance = 0
```

---

## ⏱️ STEP 2 — NetBanking tries withdraw(500)

```
500 > 0 ❌
NetBanking calls wait()
```

👉 NetBanking:

- Releases lock
    
- Enters **WAITING**
    
- Does NOT consume CPU
    

---

## ⏱️ STEP 3 — GooglePay deposits 1000

```
balance = 1000
notifyAll()
```

👉 JVM wakes NetBanking (moves to BLOCKED)

---

## ⏱️ STEP 4 — NetBanking resumes

```
re-check while condition
500 <= 1000 ✔
withdraw succeeds
balance = 500
```

---

# 6️⃣ THREAD STATES YOU WILL SEE IN INTELLIJ

|Thread|State|
|---|---|
|ATM|RUNNING → TERMINATED|
|NetBanking|WAITING → BLOCKED → RUNNING|
|GooglePay|RUNNING → TERMINATED|

📌 **WAITING ≠ BLOCKED**

- WAITING → called `wait()`
    
- BLOCKED → waiting to re-acquire lock
    

---

# 7️⃣ HOW TO SEE THIS IN INTELLIJ (Guaranteed)

1. Put breakpoint on:
    

```java
wait();
```

2. Debug mode
    
3. Open **Threads tab**
    

You will see:

```
NetBanking-Thread → WAITING (on object monitor)
```

After `notifyAll()`:

```
NetBanking-Thread → BLOCKED
```

Then:

```
NetBanking-Thread → RUNNING
```

---

# 8️⃣ Why `notifyAll()` instead of `notify()`?

Because:

- Multiple withdraw threads may be waiting
    
- `notify()` wakes only one (may be wrong one)
    
- `notifyAll()` is safer for banking systems
    

---

# 🔑 FINAL INTERVIEW ANSWER

> **When withdrawal amount exceeds balance, the thread should call `wait()` inside a synchronized block, releasing the lock and entering WAITING state. Once deposit happens, `notifyAll()` wakes waiting threads, which re-check the condition and proceed safely.**

---

# 🧠 FINAL MENTAL MODEL

```
Withdraw → insufficient → WAIT
Deposit  → notifyAll
Withdraw → re-check → PROCEED
```

---

If you want next:

- Replace this with `ReentrantLock + Condition`
    
- Show deadlock scenario
    
- Explain spurious wakeups deeply
    
- Convert to producer–consumer model
    

Just say 👍