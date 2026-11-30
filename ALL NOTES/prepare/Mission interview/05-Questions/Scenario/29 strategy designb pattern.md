---
notion_page_id: 3f5db6aa-17a8-8189-b0b7-ee0ade53cee9
---
Strategy Design Pattern ek behavioral design pattern hai jo object-oriented programming mein use hota hai. Yeh pattern family of algorithms ko define karta hai, har algorithm ko encapsulate karta hai, aur unhe interchangeable banata hai. Matlab, aap runtime pe behavior ya algorithm ko change kar sakte hain bina client code ko modify kiye. Yeh "composition over inheritance" principle ko follow karta hai, jahaan hum interfaces ya abstract classes ke through strategies ko plug-in karte hain.

### Strategy Design Pattern Kyun Aya aur Kya Problem Solve Karta Hai?
Strategy pattern ki zaroorat tab mehsoos hui jab programmers ko applications mein flexible behaviors implement karne mein dikkat aati thi. Traditional tarike se, hum if-else statements ya inheritance use karte hain behaviors ko handle karne ke liye, lekin yeh problems create karte hain:

- **Tight Coupling:** Agar aap inheritance use karte hain (jaise ek base class aur subclasses for different behaviors), toh code tightly coupled ho jata hai. Naya behavior add karne ke liye existing classes ko change karna padta hai, jo Open-Closed Principle (OCP) violate karta hai (classes extension ke liye open honi chahiye, modification ke liye closed).
- **Code Duplication:** Multiple classes mein similar logic repeat hota hai, jaise har subclass mein same method override karna.
- **Runtime Flexibility Kam:** Static behaviors (jaise compile-time decisions) se runtime pe change karna mushkil hota hai.
- **Scalability Issues:** Large applications mein (jaise e-commerce ya games), bahut saare behaviors (sorting algorithms, payment methods, etc.) ko manage karna hard ho jata hai, leading to "class explosion" (bahut saari subclasses).

Strategy pattern in problems ko solve karta hai by:
- Behaviors ko alag classes mein encapsulate kar ke, jisse unhe independently develop aur test kar sakein.
- Runtime pe strategy switch karne ki flexibility deta hai.
- Code ko reusable aur maintainable banata hai, bina unnecessary inheritance ke.
- Yeh Gang of Four (GoF) book mein introduce hua tha, inspired by real-world scenarios jaise military strategies ko change karna bina entire plan badle.

### Strategy Design Pattern Implement Karne Ke Liye Kya Rules Follow Karna Padta Hai? (Step by Step)
Strategy pattern implement karne ke liye ye basic rules aur steps follow karte hain. Yeh Java, C#, etc. mein common hai.

1. **Strategy Interface ya Abstract Class Banayein:** Yeh define karega common method jo sab strategies implement karengi. Yeh ek contract hai jisme actual algorithm ka signature hota hai (jaise execute() ya performOperation()).

2. **Concrete Strategy Classes Banayein:** Har possible algorithm ya behavior ke liye ek class banayein jo Strategy interface ko implement kare. Yeh classes actual logic hold karengi, aur interchangeable hongi.

3. **Context Class Banayein:** Yeh woh class hai jo strategy ko use karegi. Isme ek reference hoga Strategy interface ka. Context constructor ya setter method ke through strategy ko set kar sakta hai, aur ek method hoga jo strategy ke method ko call karega (delegation).

4. **Client Code Mein Use Karein:** Client context object banayega, appropriate strategy pass karega, aur context ke method ko call karega. Runtime pe strategy change kar sakte hain by new strategy set kar ke.

Rules:
- Strategy interface simple aur focused hona chahiye (single responsibility).
- Context strategy ko nahi jaanta; sirf interface ke through interact karta hai (loose coupling).
- Avoid state in strategies agar possible; agar state chahiye, toh context se pass karein.
- Thread-safety consider karein agar multiple threads use kar rahe hain.
- Follow OCP: Nayi strategy add karne se existing code nahi badalta.

### Ek Banking Application Ka Example Mein Explain
Chaliye ek banking application ka example lete hain. Maan lo hum ek PaymentProcessor class banate hain, jisme different payment strategies hain jaise CreditCardPayment, DebitCardPayment, aur UPIPayment. Har strategy ka apna processing logic hoga (jaise fees calculate karna ya validation). Yeh complex hai kyuki payment methods runtime pe change ho sakte hain bina entire processor ko badle.

**Step 1: Strategy Interface (PaymentStrategy.java)**
```java
public interface PaymentStrategy {
    void processPayment(double amount); // Common method for all strategies
}
```

**Step 2: Concrete Strategy Classes**
```java
public class CreditCardPayment implements PaymentStrategy {
    private String cardNumber;
    private String expiryDate;

    public CreditCardPayment(String cardNumber, String expiryDate) {
        this.cardNumber = cardNumber;
        this.expiryDate = expiryDate;
    }

    @Override
    public void processPayment(double amount) {
        // Logic for credit card payment
        System.out.println("Processing credit card payment of " + amount + " using card: " + cardNumber);
        // Add fees or validation here
        double fees = amount * 0.02; // 2% fees
        System.out.println("Added fees: " + fees + ". Total: " + (amount + fees));
    }
}

public class DebitCardPayment implements PaymentStrategy {
    private String cardNumber;
    private String pin;

    public DebitCardPayment(String cardNumber, String pin) {
        this.cardNumber = cardNumber;
        this.pin = pin;
    }

    @Override
    public void processPayment(double amount) {
        // Logic for debit card payment
        System.out.println("Processing debit card payment of " + amount + " using card: " + cardNumber);
        // No fees, but check balance
        System.out.println("Debit successful. No extra fees.");
    }
}

public class UPIPayment implements PaymentStrategy {
    private String upiId;

    public UPIPayment(String upiId) {
        this.upiId = upiId;
    }

    @Override
    public void processPayment(double amount) {
        // Logic for UPI payment
        System.out.println("Processing UPI payment of " + amount + " to: " + upiId);
        // Instant transfer, minimal fees
        double fees = 0.0; // Usually free
        System.out.println("UPI transfer complete. Fees: " + fees);
    }
}
```

**Step 3: Context Class (PaymentProcessor.java)**
```java
public class PaymentProcessor {
    private PaymentStrategy strategy;

    // Constructor to set initial strategy
    public PaymentProcessor(PaymentStrategy strategy) {
        this.strategy = strategy;
    }

    // Setter to change strategy at runtime
    public void setStrategy(PaymentStrategy strategy) {
        this.strategy = strategy;
    }

    // Method that delegates to strategy
    public void executePayment(double amount) {
        strategy.processPayment(amount);
    }
}
```

**Step 4: Client Code (Main.java)**
```java
public class Main {
    public static void main(String[] args) {
        // Create context with initial strategy
        PaymentProcessor processor = new PaymentProcessor(new CreditCardPayment("1234-5678-9012-3456", "12/25"));

        // Process payment with credit card
        processor.executePayment(1000.0);

        // Change strategy to debit card at runtime
        processor.setStrategy(new DebitCardPayment("9876-5432-1098-7654", "1234"));
        processor.executePayment(500.0);

        // Change to UPI
        processor.setStrategy(new UPIPayment("rahul@upi"));
        processor.executePayment(200.0);
    }
}
```

**Output (Example Run):**
```
Processing credit card payment of 1000.0 using card: 1234-5678-9012-3456
Added fees: 20.0. Total: 1020.0
Processing debit card payment of 500.0 using card: 9876-5432-1098-7654
Debit successful. No extra fees.
Processing UPI payment of 200.0 to: rahul@upi
UPI transfer complete. Fees: 0.0
```

Is example mein, `PaymentProcessor` (context) payment strategies ko use karta hai bina unke internal details jaane. Aap easily naya strategy (jaise NetBanking) add kar sakte hain bina `PaymentProcessor` ko change kiye. Yeh banking apps ke liye perfect hai, jahaan payment methods frequently change ya customize hote hain, aur code maintainable rehta hai. Strategy pattern se hum flexible, scalable, aur testable code paate hain.
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

