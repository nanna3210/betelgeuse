---
notion_page_id: 3f5db6aa-17a8-818c-a715-ef87b8df85ec
---
// Complete Banking System Demonstrating All 4 Thread Creation Methods

// Method 1: Extend Thread
```java
class ATMWithdrawalThread extends Thread {
    private String cardNumber;
    private double amount;
    
    public ATMWithdrawalThread(String cardNumber, double amount) {
        this.cardNumber = cardNumber;
        this.amount = amount;
    }
    
    @Override
    public void run() {
        System.out.println("[Method 1] " + getName() + " - ATM Withdrawal: $" + amount);
        try {
            Thread.sleep(1000);
            System.out.println("✅ ATM dispensed $" + amount + " to card " + cardNumber);
        } catch (InterruptedException e) {
            e.printStackTrace();
        }
    }
}

// Method 2: Implement Runnable
class OnlineBankingTask implements Runnable {
    private String username;
    private String operation;
    
    public OnlineBankingTask(String username, String operation) {
        this.username = username;
        this.operation = operation;
    }
    
    @Override
    public void run() {
        System.out.println("[Method 2] " + Thread.currentThread().getName() + 
                         " - Online: " + username + " -> " + operation);
        try {
            Thread.sleep(1200);
            System.out.println("✅ " + operation + " completed for " + username);
        } catch (InterruptedException e) {
            e.printStackTrace();
        }
    }
}
```

```java
public class CompleteBankingSystem {
    public static void main(String[] args) {
        System.out.println("🏦 COMPLETE BANKING SYSTEM - ALL THREAD CREATION METHODS");
        System.out.println("=" .repeat(60) + "\n");
        
        // METHOD 1: Extend Thread Class
        System.out.println("Starting Method 1: Extend Thread");
        ATMWithdrawalThread atm1 = new ATMWithdrawalThread("CARD-1234", 200);
        atm1.setName("ATM-Terminal-1");
        atm1.start();
        
        // METHOD 2: Implement Runnable Interface
        System.out.println("Starting Method 2: Implement Runnable");
        OnlineBankingTask onlineTask = new OnlineBankingTask("john_doe", "Bill Payment");
        Thread onlineThread = new Thread(onlineTask, "Online-Banking-Thread");
        onlineThread.start();
        
        // METHOD 3: Anonymous Inner Class
        System.out.println("Starting Method 3: Anonymous Class");
        Thread branchThread = new Thread(new Runnable() {
            @Override
            public void run() {
                System.out.println("[Method 3] " + Thread.currentThread().getName() + 
                                 " - Branch: Processing cheque");
                try {
                    Thread.sleep(1500);
                    System.out.println("✅ Cheque cleared successfully");
                } catch (InterruptedException e) {
                    e.printStackTrace();
                }
            }
        }, "Branch-Counter");
        branchThread.start();
        
        // METHOD 4: Lambda Expression
        System.out.println("Starting Method 4: Lambda Expression");
        Thread mobileThread = new Thread(() -> {
            System.out.println("[Method 4] " + Thread.currentThread().getName() + 
                             " - Mobile: UPI Payment");
            try {
                Thread.sleep(800);
                System.out.println("✅ UPI payment successful - ₹500 sent");
            } catch (InterruptedException e) {
                e.printStackTrace();
            }
        }, "Mobile-Banking");
        mobileThread.start();
        
        // METHOD 4 (Bonus): Method Reference
        System.out.println("Starting Method 4 (Bonus): Method Reference");
        Thread smsThread = new Thread(CompleteBankingSystem::sendSMSAlert, "SMS-Service");
        smsThread.start();
        
        System.out.println("\n" + "=".repeat(60));
        System.out.println("MAIN THREAD: All banking channels are now active!");
        System.out.println("Total Active Threads: " + Thread.activeCount());
        System.out.println("=".repeat(60) + "\n");
    }
    
    // Static method for method reference example
    public static void sendSMSAlert() {
        System.out.println("[Method 4-Ref] " + Thread.currentThread().getName() + 
                         " - Sending alerts");
        try {
            Thread.sleep(600);
            System.out.println("✅ SMS alert sent: Account credited with $1000");
        } catch (InterruptedException e) {
            e.printStackTrace();
        }
    }
}
```

/* SAMPLE OUTPUT (order may vary due to thread scheduling):
🏦 COMPLETE BANKING SYSTEM - ALL THREAD CREATION METHODS
============================================================

Starting Method 1: Extend Thread
Starting Method 2: Implement Runnable
Starting Method 3: Anonymous Class
Starting Method 4: Lambda Expression
Starting Method 4 (Bonus): Method Reference

============================================================
MAIN THREAD: All banking channels are now active!
Total Active Threads: 6
============================================================

[Method 1] ATM-Terminal-1 - ATM Withdrawal: $200.0
[Method 2] Online-Banking-Thread - Online: john_doe -> Bill Payment
[Method 3] Branch-Counter - Branch: Processing cheque
[Method 4] Mobile-Banking - Mobile: UPI Payment
[Method 4-Ref] SMS-Service - Sending alerts
✅ SMS alert sent: Account credited with $1000
✅ UPI payment successful - ₹500 sent
✅ ATM dispensed $200.0 to card CARD-1234
✅ Bill Payment completed for john_doe
✅ Cheque cleared successfully
*/