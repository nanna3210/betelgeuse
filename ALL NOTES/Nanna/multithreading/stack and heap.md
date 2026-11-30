---
notion_page_id: 3f5db6aa-17a8-81f1-898d-db5d37390484
---
# Thread Stack vs Heap Memory - Deep Dive

This is a **crucial concept** for understanding multithreading! Let me explain the memory architecture in detail with banking examples.

---

## 🧠 Java Memory Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│                    JVM MEMORY                            │
├─────────────────────────────────────────────────────────┤
│                                                          │
│  ┌──────────────────────────────────────────────────┐  │
│  │              HEAP (Shared Memory)                 │  │
│  │  - Objects                                        │  │
│  │  - Instance variables                             │  │
│  │  - Arrays                                         │  │
│  │  - Shared across ALL threads                      │  │
│  └──────────────────────────────────────────────────┘  │
│                                                          │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐    │
│  │  Thread-1   │  │  Thread-2   │  │  Thread-3   │    │
│  │   STACK     │  │   STACK     │  │   STACK     │    │
│  │             │  │             │  │             │    │
│  │  - Local    │  │  - Local    │  │  - Local    │    │
│  │    vars     │  │    vars     │  │    vars     │    │
│  │  - Method   │  │  - Method   │  │  - Method   │    │
│  │    calls    │  │    calls    │  │    calls    │    │
│  │  - Private  │  │  - Private  │  │  - Private  │    │
│  │    to each  │  │    to each  │  │    to each  │    │
│  │    thread   │  │    thread   │  │    thread   │    │
│  └─────────────┘  └─────────────┘  └─────────────┘    │
│                                                          │
│  ┌──────────────────────────────────────────────────┐  │
│  │         Method Area (Shared)                      │  │
│  │  - Class metadata                                 │  │
│  │  - Static variables                               │  │
│  │  - Constant pool                                  │  │
│  └──────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────┘
```

---

## 1️⃣ HEAP Memory (Shared)

### Characteristics:

- **Shared by ALL threads**
- Stores **objects and instance variables**
- Larger in size
- Slower access
- Managed by **Garbage Collector**
- Exists as long as application runs

### What's Stored in Heap?

✅ Objects created with `new` keyword  
✅ Instance variables (non-static fields)  
✅ Arrays ---
```java
// HEAP MEMORY DEMONSTRATION

class BankAccount {
    // Instance variables - stored in HEAP (shared across threads)
    private String accountNumber;
    private String accountHolder;
    private double balance;  // ⚠️ This is in HEAP - multiple threads can access!
    
    public BankAccount(String accountNumber, String holder, double balance) {
        this.accountNumber = accountNumber;
        this.accountHolder = holder;
        this.balance = balance;
    }
    
    // This method will be called by multiple threads
    public void deposit(double amount) {
        System.out.println(Thread.currentThread().getName() + 
                         " - Depositing $" + amount);
        
        // DANGER: This is NOT thread-safe!
        // Multiple threads reading/writing same HEAP memory
        double currentBalance = this.balance;  // Read from HEAP
        
        try {
            Thread.sleep(100);  // Simulate processing time
        } catch (InterruptedException e) {
            e.printStackTrace();
        }
        
        this.balance = currentBalance + amount;  // Write to HEAP
        
        System.out.println(Thread.currentThread().getName() + 
                         " - New balance: $" + this.balance);
    }
    
    public double getBalance() {
        return balance;
    }
}

public class HeapMemoryDemo {
    public static void main(String[] args) throws InterruptedException {
        System.out.println("🏦 HEAP MEMORY DEMONSTRATION\n");
        
        // This object is created in HEAP - shared by all threads!
        BankAccount sharedAccount = new BankAccount("ACC-001", "John Doe", 1000);
        
        System.out.println("Initial Balance: $" + sharedAccount.getBalance());
        System.out.println("Starting 3 threads to deposit money...\n");
        
        // Three threads accessing THE SAME object in HEAP
        Thread teller1 = new Thread(() -> {
            sharedAccount.deposit(500);  // Accessing HEAP object
        }, "Teller-1");
        
        Thread teller2 = new Thread(() -> {
            sharedAccount.deposit(300);  // Accessing SAME HEAP object
        }, "Teller-2");
        
        Thread teller3 = new Thread(() -> {
            sharedAccount.deposit(200);  // Accessing SAME HEAP object
        }, "Teller-3");
        
        // Start all threads
        teller1.start();
        teller2.start();
        teller3.start();
        
        // Wait for all threads to complete
        teller1.join();
        teller2.join();
        teller3.join();
        
        System.out.println("\n" + "=".repeat(50));
        System.out.println("Expected Final Balance: $2000 (1000 + 500 + 300 + 200)");
        System.out.println("Actual Final Balance: $" + sharedAccount.getBalance());
        System.out.println("=".repeat(50));
        
        // ⚠️ Due to race condition, final balance might be WRONG!
        // This demonstrates why we need synchronization
    }
}

/* SAMPLE OUTPUT (Race Condition - Balance is WRONG!):
🏦 HEAP MEMORY DEMONSTRATION

Initial Balance: $1000.0
Starting 3 threads to deposit money...

Teller-1 - Depositing $500.0
Teller-2 - Depositing $300.0
Teller-3 - Depositing $200.0
Teller-1 - New balance: $1500.0
Teller-3 - New balance: $1200.0  ← WRONG! Should be $1700
Teller-2 - New balance: $1300.0  ← WRONG! Should be $2000

==================================================
Expected Final Balance: $2000 (1000 + 500 + 300 + 200)
Actual Final Balance: $1300.0  ← INCORRECT!
==================================================

WHY? All threads read the same balance from HEAP before updating!
This is called a RACE CONDITION - we'll fix this with synchronization!
*/
```

## 2️⃣ STACK Memory (Thread-Private)

### Characteristics:

- **Each thread has its OWN stack** (private)
- Stores **local variables and method call information**
- Smaller in size (typically 1MB per thread)
- Faster access (LIFO structure)
- Automatically cleaned when method completes
- **Thread-safe by default** (no sharing)

### What's Stored in Stack?

✅ Local variables (primitive types)  
✅ Method parameters  
✅ Method call frames  
✅ References to objects (actual object is in Heap) ---
```java
// STACK MEMORY DEMONSTRATION

public class StackMemoryDemo {
    
    // This method demonstrates stack memory usage
    public static void processTransaction(String transactionId, double amount) {
        // Local variables - stored in EACH THREAD'S STACK (private)
        int transactionCount = 1;           // Stack (primitive)
        String status = "Processing";        // Stack (reference), "Processing" in String pool
        double fee = amount * 0.01;         // Stack (primitive)
        boolean isVerified = false;         // Stack (primitive)
        
        System.out.println(Thread.currentThread().getName() + 
                         " - Local variables in its own STACK:");
        System.out.println("  Transaction ID: " + transactionId);
        System.out.println("  Amount: $" + amount);
        System.out.println("  Fee: $" + fee);
        System.out.println("  Status: " + status);
        System.out.println("  Stack Frame Active: Method executing\n");
        
        // Simulate processing
        try {
            Thread.sleep(500);
        } catch (InterruptedException e) {
            e.printStackTrace();
        }
        
        // When method completes, all local variables are removed from stack
        System.out.println(Thread.currentThread().getName() + 
                         " - Method completed, STACK frame destroyed\n");
    }
    
    public static void main(String[] args) throws InterruptedException {
        System.out.println("🏦 STACK MEMORY DEMONSTRATION\n");
        System.out.println("Each thread has its own STACK - no interference!\n");
        
        // Create 3 threads - each will have its OWN stack
        Thread thread1 = new Thread(() -> {
            processTransaction("TXN-001", 1000);
        }, "Thread-1");
        
        Thread thread2 = new Thread(() -> {
            processTransaction("TXN-002", 2000);
        }, "Thread-2");
        
        Thread thread3 = new Thread(() -> {
            processTransaction("TXN-003", 3000);
        }, "Thread-3");
        
        thread1.start();
        thread2.start();
        thread3.start();
        
        thread1.join();
        thread2.join();
        thread3.join();
        
        System.out.println("=".repeat(60));
        System.out.println("✅ All threads completed successfully!");
        System.out.println("Each thread had its own STACK - No conflicts!");
        System.out.println("=".repeat(60));
    }
}

/* OUTPUT:
🏦 STACK MEMORY DEMONSTRATION

Each thread has its own STACK - no interference!

Thread-1 - Local variables in its own STACK:
  Transaction ID: TXN-001
  Amount: $1000.0
  Fee: $10.0
  Status: Processing
  Stack Frame Active: Method executing

Thread-2 - Local variables in its own STACK:
  Transaction ID: TXN-002
  Amount: $2000.0
  Fee: $20.0
  Status: Processing
  Stack Frame Active: Method executing

Thread-3 - Local variables in its own STACK:
  Transaction ID: TXN-003
  Amount: $3000.0
  Fee: $30.0
  Status: Processing
  Stack Frame Active: Method executing

Thread-1 - Method completed, STACK frame destroyed
Thread-2 - Method completed, STACK frame destroyed
Thread-3 - Method completed, STACK frame destroyed

============================================================
✅ All threads completed successfully!
Each thread had its own STACK - No conflicts!
============================================================

KEY POINT: Each thread processed different amounts independently
because their local variables are in SEPARATE stacks!
*/
```

## 3️⃣ Complete Memory Model - Visual Example---
```java
// COMPLETE STACK VS HEAP DEMONSTRATION

class Customer {
    // Instance variables - HEAP (shared)
    private String name;
    private int customerId;
    
    // Static variable - Method Area (shared)
    private static int totalCustomers = 0;
    
    public Customer(String name) {
        this.name = name;
        this.customerId = ++totalCustomers;
    }
    
    public String getName() {
        return name;
    }
    
    public int getCustomerId() {
        return customerId;
    }
}

class BankTransaction {
    // Instance variables - HEAP (shared)
    private double amount;
    private String type;
    
    public BankTransaction(double amount, String type) {
        this.amount = amount;
        this.type = type;
    }
    
    public void process() {
        // Local variables - STACK (thread-private)
        String threadName = Thread.currentThread().getName();
        long startTime = System.currentTimeMillis();
        int retryCount = 0;
        
        System.out.println("\n" + threadName + " STACK Memory:");
        System.out.println("  └─ Local: threadName = " + threadName);
        System.out.println("  └─ Local: startTime = " + startTime);
        System.out.println("  └─ Local: retryCount = " + retryCount);
        
        System.out.println("\n" + threadName + " Accessing HEAP Memory:");
        System.out.println("  └─ Instance: amount = $" + this.amount);
        System.out.println("  └─ Instance: type = " + this.type);
        
        // Simulate processing
        try {
            Thread.sleep(100);
        } catch (InterruptedException e) {
            e.printStackTrace();
        }
    }
}

public class CompleteMemoryModel {
    // Static variable - Method Area (shared by all threads)
    private static int globalTransactionCounter = 0;
    
    public static void main(String[] args) throws InterruptedException {
        System.out.println("=" .repeat(70));
        System.out.println("  COMPLETE JAVA MEMORY MODEL: STACK vs HEAP vs METHOD AREA");
        System.out.println("=".repeat(70));
        
        // Objects created in HEAP (shared)
        Customer customer1 = new Customer("Alice");
        Customer customer2 = new Customer("Bob");
        
        BankTransaction txn1 = new BankTransaction(500, "Deposit");
        BankTransaction txn2 = new BankTransaction(300, "Withdrawal");
        
        System.out.println("\n📦 HEAP Memory (Shared by all threads):");
        System.out.println("  ├─ customer1 object (Alice, ID: " + customer1.getCustomerId() + ")");
        System.out.println("  ├─ customer2 object (Bob, ID: " + customer2.getCustomerId() + ")");
        System.out.println("  ├─ txn1 object ($500, Deposit)");
        System.out.println("  └─ txn2 object ($300, Withdrawal)");
        
        System.out.println("\n🏛️  METHOD AREA (Class-level, Shared):");
        System.out.println("  ├─ Static: Customer.totalCustomers = 2");
        System.out.println("  ├─ Static: CompleteMemoryModel.globalTransactionCounter = " + 
                         globalTransactionCounter);
        System.out.println("  └─ Class metadata for Customer, BankTransaction, etc.");
        
        System.out.println("\n" + "=".repeat(70));
        System.out.println("Starting 2 threads - each gets its own STACK");
        System.out.println("=".repeat(70));
        
        // Thread 1
        Thread thread1 = new Thread(() -> {
            // Local variable - STACK (thread1's private stack)
            int localCounter = 1;
            String operation = "Processing Transaction 1";
            
            System.out.println("\n🔵 Thread-1 STACK (Private):");
            System.out.println("  ├─ Local: localCounter = " + localCounter);
            System.out.println("  ├─ Local: operation = " + operation);
            System.out.println("  └─ Reference to txn1 (object is in HEAP)");
            
            txn1.process();  // Accessing HEAP object
        }, "Thread-1");
        
        // Thread 2
        Thread thread2 = new Thread(() -> {
            // Local variable - STACK (thread2's private stack)
            int localCounter = 1;  // Same name, but DIFFERENT memory location!
            String operation = "Processing Transaction 2";
            
            System.out.println("\n🟢 Thread-2 STACK (Private):");
            System.out.println("  ├─ Local: localCounter = " + localCounter);
            System.out.println("  ├─ Local: operation = " + operation);
            System.out.println("  └─ Reference to txn2 (object is in HEAP)");
            
            txn2.process();  // Accessing HEAP object
        }, "Thread-2");
        
        thread1.start();
        Thread.sleep(50);  // Small delay for clearer output
        thread2.start();
        
        thread1.join();
        thread2.join();
        
        System.out.println("\n" + "=".repeat(70));
        System.out.println("  MEMORY SUMMARY");
        System.out.println("=".repeat(70));
        System.out.println("✅ STACK: Each thread had its own private stack");
        System.out.println("   - Thread-1's localCounter is separate from Thread-2's");
        System.out.println("   - No interference between thread stacks");
        System.out.println();
        System.out.println("✅ HEAP: All threads shared the same objects");
        System.out.println("   - Both threads could access customer1, customer2, txn1, txn2");
        System.out.println("   - ⚠️  Without synchronization, this can cause race conditions!");
        System.out.println();
        System.out.println("✅ METHOD AREA: Static variables shared by all threads");
        System.out.println("   - totalCustomers, globalTransactionCounter accessible by all");
        System.out.println("=".repeat(70));
    }
}

/* OUTPUT:
======================================================================
  COMPLETE JAVA MEMORY MODEL: STACK vs HEAP vs METHOD AREA
======================================================================

📦 HEAP Memory (Shared by all threads):
  ├─ customer1 object (Alice, ID: 1)
  ├─ customer2 object (Bob, ID: 2)
  ├─ txn1 object ($500, Deposit)
  └─ txn2 object ($300, Withdrawal)

🏛️  METHOD AREA (Class-level, Shared):
  ├─ Static: Customer.totalCustomers = 2
  ├─ Static: CompleteMemoryModel.globalTransactionCounter = 0
  └─ Class metadata for Customer, BankTransaction, etc.

======================================================================
Starting 2 threads - each gets its own STACK
======================================================================

🔵 Thread-1 STACK (Private):
  ├─ Local: localCounter = 1
  ├─ Local: operation = Processing Transaction 1
  └─ Reference to txn1 (object is in HEAP)

Thread-1 STACK Memory:
  └─ Local: threadName = Thread-1
  └─ Local: startTime = 1736071234567
  └─ Local: retryCount = 0

Thread-1 Accessing HEAP Memory:
  └─ Instance: amount = $500.0
  └─ Instance: type = Deposit

🟢 Thread-2 STACK (Private):
  ├─ Local: localCounter = 1
  ├─ Local: operation = Processing Transaction 2
  └─ Reference to txn2 (object is in HEAP)

Thread-2 STACK Memory:
  └─ Local: threadName = Thread-2
  └─ Local: startTime = 1736071234670
  └─ Local: retryCount = 0

Thread-2 Accessing HEAP Memory:
  └─ Instance: amount = $300.0
  └─ Instance: type = Withdrawal

======================================================================
  MEMORY SUMMARY
======================================================================
✅ STACK: Each thread had its own private stack
   - Thread-1's localCounter is separate from Thread-2's
   - No interference between thread stacks

✅ HEAP: All threads shared the same objects
   - Both threads could access customer1, customer2, txn1, txn2
   - ⚠️  Without synchronization, this can cause race conditions!

✅ METHOD AREA: Static variables shared by all threads
   - totalCustomers, globalTransactionCounter accessible by all
======================================================================
*/
```

## 📊 Detailed Comparison Table

|Feature|**STACK**|**HEAP**|
|---|---|---|
|**Ownership**|Each thread has its own|Shared by all threads|
|**Stores**|Local variables, method calls, primitives|Objects, instance variables, arrays|
|**Access Speed**|Very fast (LIFO)|Slower (random access)|
|**Size**|Small (~1MB per thread)|Large (configurable, GBs)|
|**Lifecycle**|Method scope (auto-cleanup)|Until GC collects it|
|**Thread Safety**|✅ Thread-safe by default|⚠️ Needs synchronization|
|**Memory Errors**|StackOverflowError|OutOfMemoryError|
|**Allocation**|Compile-time|Runtime|

---

## 🎯 Key Concepts with Banking Example---

## 🧩 Where Variables Live - Quick Reference

```java
class BankExample {
    // CLASS-LEVEL (Method Area - Shared)
    static int totalBranches = 50;
    
    // INSTANCE-LEVEL (HEAP - Shared)
    private String branchName;
    private double revenue;
    
    public void processTransaction(double amount) {
        // LOCAL VARIABLES (STACK - Thread-Private)
        int transactionId = 123;
        String status = "pending";
        double fee = amount * 0.01;
        
        // Object reference in STACK, object in HEAP
        Customer customer = new Customer("John");
        
        // Array reference in STACK, array in HEAP
        int[] accountNumbers = new int[5];
    }
}
```

---

## ⚠️ Common Memory-Related Issues

### 1. **StackOverflowError**

```java
// Too many method calls (recursive)
public void transfer() {
    transfer(); // ❌ Stack gets filled up
}
```

### 2. **OutOfMemoryError: Heap space**

```java
// Creating too many objects
List<Customer> customers = new ArrayList<>();
while (true) {
    customers.add(new Customer()); // ❌ Heap fills up
}
```

### 3. **OutOfMemoryError: Unable to create new native thread**

```java
// Creating too many threads
while (true) {
    new Thread(() -> {
        while(true) {} // ❌ Each thread needs stack space
    }).start();
}
```

---

## 🎓 Summary

|Aspect|Stack|Heap|
|---|---|---|
|🔒 **Thread Safety**|✅ Safe (private)|⚠️ Unsafe (shared)|
|🎯 **Use Case**|Method execution|Object storage|
|⚡ **Speed**|Very fast|Slower|
|📏 **Size**|Small (1MB)|Large (GBs)|
|🗑️ **Cleanup**|Automatic|Garbage Collector|
|⚠️ **Error**|StackOverflowError|OutOfMemoryError|

---

## 🚀 What's Next?

This understanding of Stack vs Heap is **crucial** for the next topics:

**Topic 5: Java Memory Model (JMM) & Visibility**

- How threads see changes in shared memory
- Happens-before relationship
- `volatile` keyword
- Memory consistency errors

**Or would you prefer to:**

- Continue with Topic 3: Thread Lifecycle & States?
- Jump directly to Topic 5: Java Memory Model?
- See more examples of Stack vs Heap?

Let me know! 😊



