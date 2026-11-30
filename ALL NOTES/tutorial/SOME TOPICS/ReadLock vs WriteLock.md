---
notion_page_id: 3f5db6aa-17a8-81b7-a2e2-cb7774a70e6f
---
Got it — let’s anchor **ReadLock vs WriteLock** in a **banking project domain**, where concurrency control is critical.

---

## 🔑 Scenario: Bank Account Service

Imagine a **BankAccount** object representing a customer’s balance.

- **Readers** → Many threads checking balances (e.g., mobile app users viewing account info).
- **Writer** → A thread performing a transaction (deposit/withdrawal) that modifies the balance.

---

## ⚙️ Example with `ReentrantReadWriteLock`

```java
import java.util.concurrent.locks.ReentrantReadWriteLock;

public class BankAccount {
    private final ReentrantReadWriteLock rwLock = new ReentrantReadWriteLock();
    private final ReentrantReadWriteLock.ReadLock readLock = rwLock.readLock();
    private final ReentrantReadWriteLock.WriteLock writeLock = rwLock.writeLock();

    private double balance;

    public BankAccount(double initialBalance) {
        this.balance = initialBalance;
    }

    // Reader: multiple users can check balance simultaneously
    public double getBalance(String customerId) {
        readLock.lock();
        try {
            System.out.println("Customer " + customerId + " is viewing balance: " + balance);
            return balance;
        } finally {
            readLock.unlock();
        }
    }

    // Writer: only one transaction can modify balance at a time
    public void deposit(double amount, String txnId) {
        writeLock.lock();
        try {
            System.out.println("Transaction " + txnId + " depositing: " + amount);
            balance += amount;
            System.out.println("New balance after deposit: " + balance);
        } finally {
            writeLock.unlock();
        }
    }

    public void withdraw(double amount, String txnId) {
        writeLock.lock();
        try {
            if (balance >= amount) {
                System.out.println("Transaction " + txnId + " withdrawing: " + amount);
                balance -= amount;
                System.out.println("New balance after withdrawal: " + balance);
            } else {
                System.out.println("Transaction " + txnId + " failed: insufficient funds");
            }
        } finally {
            writeLock.unlock();
        }
    }
}
```

---

## 📊 Real Banking Flow

- **ReadLock** → Multiple customers can check their balance at the same time without blocking each other.
- **WriteLock** → When a deposit or withdrawal happens, it locks the account so no one can read or write until the update is complete.
- This ensures **consistency**: no customer sees a half‑updated balance, and no two transactions overwrite each other.

---

## ⚖️ Analogy in Banking

- **ReadLock** → Like customers looking at their account statement online — many can view simultaneously.
- **WriteLock** → Like a teller updating the account ledger — only one update at a time, and customers must wait until it’s finished to see the new balance.

---

👉 Nav, would you like me to sketch a **timeline diagram showing multiple balance checks overlapping (read locks) vs a withdrawal blocking all readers until completion**? That would make the concurrency behavior in the banking domain visually clear.
# bus boooking app 
Perfect — let’s extend the **bus booking app** with a **5‑minute reservation window**. The idea is: when a customer selects a seat, it’s _temporarily locked_ for 5 minutes. During this time, no one else can book that seat. If the customer doesn’t confirm within the window, the seat is released back to availability.

---

## ⚙️ Implementation with `ReentrantReadWriteLock` + Timed Reservation

```java
import java.util.concurrent.*;
import java.util.concurrent.locks.ReentrantReadWriteLock;
import java.util.*;

public class BusBookingSystem {
    private final ReentrantReadWriteLock rwLock = new ReentrantReadWriteLock();
    private final ReentrantReadWriteLock.ReadLock readLock = rwLock.readLock();
    private final ReentrantReadWriteLock.WriteLock writeLock = rwLock.writeLock();

    private final Set<Integer> availableSeats = new HashSet<>();
    private final Map<Integer, ScheduledFuture<?>> reservations = new HashMap<>();
    private final ScheduledExecutorService scheduler = Executors.newScheduledThreadPool(1);

    public BusBookingSystem(int totalSeats) {
        for (int i = 1; i <= totalSeats; i++) {
            availableSeats.add(i);
        }
    }

    // Reader: multiple customers can check seat availability simultaneously
    public void viewAvailableSeats(String customerName) {
        readLock.lock();
        try {
            System.out.println(customerName + " is viewing seats: " + availableSeats);
        } finally {
            readLock.unlock();
        }
    }

    // Reserve seat for 5 minutes
    public boolean reserveSeat(int seatNumber, String customerName) {
        writeLock.lock();
        try {
            if (availableSeats.contains(seatNumber)) {
                availableSeats.remove(seatNumber);
                System.out.println(customerName + " reserved seat " + seatNumber + " for 5 minutes.");

                // Schedule release after 5 minutes if not confirmed
                ScheduledFuture<?> task = scheduler.schedule(() -> {
                    writeLock.lock();
                    try {
                        if (!reservations.containsKey(seatNumber)) return; // already confirmed
                        reservations.remove(seatNumber);
                        availableSeats.add(seatNumber);
                        System.out.println("Reservation expired for seat " + seatNumber);
                    } finally {
                        writeLock.unlock();
                    }
                }, 5, TimeUnit.MINUTES);

                reservations.put(seatNumber, task);
                return true;
            } else {
                System.out.println(customerName + " failed to reserve seat " + seatNumber + " (already taken)");
                return false;
            }
        } finally {
            writeLock.unlock();
        }
    }

    // Confirm booking before 5 minutes expires
    public boolean confirmBooking(int seatNumber, String customerName) {
        writeLock.lock();
        try {
            if (reservations.containsKey(seatNumber)) {
                reservations.get(seatNumber).cancel(false); // cancel expiration task
                reservations.remove(seatNumber);
                System.out.println(customerName + " confirmed booking for seat " + seatNumber);
                return true;
            } else {
                System.out.println("No active reservation for seat " + seatNumber);
                return false;
            }
        } finally {
            writeLock.unlock();
        }
    }
}
```

---

## 📊 Flow

1. **Reserve seat** → Removes seat from availability, starts a 5‑minute timer.
2. **Confirm booking** → Customer finalizes before timer expires.
3. **Timer expires** → Seat is released back to availability if not confirmed.
4. **ReadLock** → Multiple customers can view seats concurrently.
5. **WriteLock** → Only one reservation/confirmation can modify seat state at a time.

---

## ⚖️ Analogy

- **Reserve** → Like holding a ticket at the counter for 5 minutes.
- **Confirm** → Paying for the ticket before the hold expires.
- **Expire** → If you don’t pay in time, the ticket goes back for others to buy.

---

This design ensures **fairness** (no double booking) and **consistency** (only one writer modifies seat state at a time).

👉 Nav, do you want me to sketch a **timeline diagram showing Customer A reserving a seat (5‑minute lock), Customer B blocked from booking, and either confirmation or expiration flow**? That would make the concurrency + reservation window crystal clear visually.
