---
notion_page_id: 3f5db6aa-17a8-81c9-86a8-da521123e0fd
---
Builder Design Pattern ek creational design pattern hai jo object-oriented programming mein use hota hai. Yeh pattern complex objects ko step by step banane mein madad karta hai, aur construction process ko object ki representation se alag rakhta hai. Isse hum flexible aur readable code likh sakte hain, jahaan object ke banne ke tarike ko badla ja sake bina final object ko affect kiye.

### Builder Design Pattern Kyun Aya?
Builder pattern ki zaroorat tab mehsoos hui jab programmers ko complex objects banane mein dikkat aane lagi. Traditional tarike se, hum constructors use karte hain objects banane ke liye. Lekin jab object ke bahut saare parameters hote hain (jaise optional fields), toh constructors bahut lambi ho jaati hain. Isse "telescoping constructor" problem hota hai, jahaan multiple overloaded constructors banane padte hain, jo code ko messy aur hard-to-maintain bana deta hai.

Yeh pattern Gang of Four (GoF) ke book "Design Patterns: Elements of Reusable Object-Oriented Software" mein introduce hua tha, jo 1994 mein publish hui. GoF ke designers (Erich Gamma, Richard Helm, Ralph Johnson, aur John Vlissides) ne real-world programming problems ko dekhkar yeh pattern suggest kiya. Unka maqsad tha ki complex objects ko banane ka process simple aur scalable banaya jaaye, taaki code extensible rahe.

### Builder Design Pattern Kaise Aya?
Yeh pattern software engineering ke evolution ka hissa hai. 1980s aur 1990s mein, object-oriented languages jaise C++ aur Smalltalk popular hue, aur programmers ko large-scale applications banane mein challenges face karne pade. Complex objects (jaise GUI elements ya configuration objects) banane ke liye, direct constructor calls se problems aate the, jaise parameter order bhool jaana ya unnecessary fields set karna.

GoF ne yeh pattern architecture se inspire hokar banaya, jahaan ek building ko banane ke liye architect (director) aur builders kaam karte hain. Isse idea aaya ki object construction ko alag steps mein divide kiya jaaye, taaki har step independent ho.

### Kis Problem Ko Solve Karne Ke Liye Aya?
Builder pattern mainly in problems ko solve karta hai:
- **Telescoping Constructors:** Jab object ke 10-15 parameters hote hain, toh constructors overload karna mushkil hota hai. Har combination ke liye alag constructor banana padta hai, jo code duplication badhata hai.
- **Immutable Objects Banane Mein Dikkat:** Java jaise languages mein, immutable objects (jo ek baar banne ke baad change na ho) ke liye setters nahi use kar sakte. Builder yeh allow karta hai ki hum step by step build karein aur final object immutable rahe.
- **Flexibility:** Agar object ke construction process mein variations chahiye (jaise different types ke houses: wooden ya brick), toh builder subclasses bana kar easily handle kar sakte hain.
- **Readability:** Code ko readable banata hai, jaise ek chain of method calls (fluent interface) se object banayein.
- **Error-Prone Construction:** Required fields ko enforce kar sakta hai, aur optional fields ko skip karne deta hai bina default values ke confusion ke.

Yeh pattern specially useful hai jab object ke parts ko alag-alag assemble karna ho, jaise car manufacturing mein engine, wheels, etc. step by step add karna.

### Isko Implement Karne Ke Liye Kya Rules Follow Karna Padta Hai? (Step by Step)
Builder pattern implement karne ke liye ye basic rules aur steps follow karte hain. Yeh generally Java ya C# jaise languages mein use hota hai, lekin concept sab jagah same hai.

1. **Product Class Banayein:** Yeh woh final class hai jo hum build karna chahte hain. Isme private fields honge, aur constructor private hoga (taaki directly na bana sakein). Getters honge values access karne ke liye. Agar immutable chahiye, toh setters mat rakhein.

2. **Builder Interface ya Abstract Class Banayein:** Yeh define karega construction steps. Har step ke liye methods honge, jaise setField1(), setField2(), etc. Yeh methods builder object ko hi return karenge (fluent interface ke liye, taaki chaining ho sake). Ek build() method hoga jo final Product return karega.

3. **Concrete Builder Class Banayein:** Yeh Builder interface ko implement karegi. Isme actual construction logic hoga. Har set method mein values store karein (jaise ek internal Product object mein), aur build() mein final Product return karein.

4. **Director Class (Optional):** Yeh high-level construction control karega. Director builder ko use karke predefined steps follow karega. Yeh useful hai jab multiple similar objects banane ho with fixed sequences.

5. **Client Code Mein Use Karein:** Client builder ka object banayega, steps call karega, aur build() se final product le lega.

Rules:
- Builder methods fluent hone chahiye (return this;).
- Required fields ko constructor mein enforce karein, optional ko methods se.
- Thread-safety ya cloning jaise advanced cheezein add kar sakte hain agar zaroorat ho.
- Avoid cyclic dependencies.

### Ek Banking Application Ka Example Mein Explain
Chaliye ek banking application ka example lete hain. Maan lo hum ek BankAccount class banate hain, jisme fields hain jaise accountNumber (required), ownerName (required), balance (optional, default 0), accountType (savings/current, optional), interestRate (optional, sirf savings ke liye), aur overdraftLimit (optional, sirf current ke liye).

Yeh complex hai, kyuki sab fields mandatory nahi. Direct constructor se bahut saare combinations banane padenge.

**Step 1: Product Class (BankAccount.java)**
```java
public class BankAccount {
    private final String accountNumber; // Immutable
    private final String ownerName;
    private final double balance;
    private final String accountType;
    private final double interestRate;
    private final double overdraftLimit;

    // Private constructor, builder se hi access
    private BankAccount(Builder builder) {
        this.accountNumber = builder.accountNumber;
        this.ownerName = builder.ownerName;
        this.balance = builder.balance;
        this.accountType = builder.accountType;
        this.interestRate = builder.interestRate;
        this.overdraftLimit = builder.overdraftLimit;
    }

    // Getters
    public String getAccountNumber() { return accountNumber; }
    public String getOwnerName() { return ownerName; }
    public double getBalance() { return balance; }
    public String getAccountType() { return accountType; }
    public double getInterestRate() { return interestRate; }
    public double getOverdraftLimit() { return overdraftLimit; }

    // Static Builder class inside Product
    public static class Builder {
        private final String accountNumber; // Required
        private final String ownerName; // Required
        private double balance = 0.0; // Optional
        private String accountType = "savings"; // Optional
        private double interestRate = 0.0; // Optional
        private double overdraftLimit = 0.0; // Optional

        // Constructor for required fields
        public Builder(String accountNumber, String ownerName) {
            this.accountNumber = accountNumber;
            this.ownerName = ownerName;
        }

        // Setter methods for optional fields (return Builder for chaining)
        public Builder balance(double balance) {
            this.balance = balance;
            return this;
        }

        public Builder accountType(String accountType) {
            this.accountType = accountType;
            return this;
        }

        public Builder interestRate(double interestRate) {
            this.interestRate = interestRate;
            return this;
        }

        public Builder overdraftLimit(double overdraftLimit) {
            this.overdraftLimit = overdraftLimit;
            return this;
        }

        // Build method to create final object
        public BankAccount build() {
            // Validation agar chahiye, yahaan add karein (e.g., if accountType savings hai to interestRate >0 ho)
            return new BankAccount(this);
        }
    }
}
```

**Step 2: Client Code Mein Use (Main.java)**
```java
public class Main {
    public static void main(String[] args) {
        // Savings account banayein
        BankAccount savingsAccount = new BankAccount.Builder("123456", "Rahul Sharma")
                .balance(1000.0)
                .accountType("savings")
                .interestRate(4.5)
                .build();

        // Current account banayein
        BankAccount currentAccount = new BankAccount.Builder("789012", "Priya Singh")
                .balance(5000.0)
                .accountType("current")
                .overdraftLimit(2000.0)
                .build();

        // Print
        System.out.println("Savings Account: " + savingsAccount.getAccountNumber() + ", Balance: " + savingsAccount.getBalance() + ", Interest: " + savingsAccount.getInterestRate());
        System.out.println("Current Account: " + currentAccount.getAccountNumber() + ", Overdraft: " + currentAccount.getOverdraftLimit());
    }
}
```

Is example mein, humne director skip kiya kyuki simple tha. Agar banking app mein multiple account types ke liye fixed templates chahiye, toh director add kar sakte hain. Yeh code readable hai, errors kam hote hain, aur easily extend kar sakte hain (jaise naya field add karein bina existing code badle).
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

