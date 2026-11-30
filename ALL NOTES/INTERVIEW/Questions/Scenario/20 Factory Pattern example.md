---
notion_page_id: 3f5db6aa-17a8-816b-ba94-d7a4e6a52011
---
Got it 👍 You want a **Factory Pattern example** in Java with an abstract class `Car`, multiple subclasses (`LuxuryCar`, `BudgetCar`, `SportsCar`), and a factory that creates these objects based on input. I’ll build it step by step:

---

### ✅ Code Example: Factory Pattern with Cars

```java
// Step 1: Abstract Class
abstract class Car {
    protected String engineId;
    protected String regNo;

    public Car(String engineId, String regNo) {
        this.engineId = engineId;
        this.regNo = regNo;
    }

    public abstract void assemble();
    public abstract void roadTest();
    public abstract void drive();
}

// Step 2: Concrete Subclasses
class LuxuryCar extends Car {
    private int bootSpace;
    private boolean airbagSecurity;

    public LuxuryCar(String engineId, String regNo, int bootSpace, boolean airbagSecurity) {
        super(engineId, regNo);
        this.bootSpace = bootSpace;
        this.airbagSecurity = airbagSecurity;
    }

    @Override
    public void assemble() {
        System.out.println("Assembling LuxuryCar with boot space: " + bootSpace + " liters");
    }

    @Override
    public void roadTest() {
        System.out.println("LuxuryCar road test with advanced features.");
    }

    @Override
    public void drive() {
        System.out.println("Smooth driving experience in LuxuryCar with Airbags: " + airbagSecurity);
    }
}

class BudgetCar extends Car {
    private double fuelEconomy;
    private double price;

    public BudgetCar(String engineId, String regNo, double fuelEconomy, double price) {
        super(engineId, regNo);
        this.fuelEconomy = fuelEconomy;
        this.price = price;
    }

    @Override
    public void assemble() {
        System.out.println("Assembling BudgetCar with fuel economy: " + fuelEconomy + " km/l");
    }

    @Override
    public void roadTest() {
        System.out.println("BudgetCar road test with focus on mileage.");
    }

    @Override
    public void drive() {
        System.out.println("BudgetCar driving with affordable price: " + price);
    }
}

class SportsCar extends Car {
    private int speed;
    private int pickup;

    public SportsCar(String engineId, String regNo, int speed, int pickup) {
        super(engineId, regNo);
        this.speed = speed;
        this.pickup = pickup;
    }

    @Override
    public void assemble() {
        System.out.println("Assembling SportsCar with top speed: " + speed + " km/h");
    }

    @Override
    public void roadTest() {
        System.out.println("SportsCar road test with pickup: " + pickup + " sec 0-100 km/h");
    }

    @Override
    public void drive() {
        System.out.println("Thrilling SportsCar driving experience!");
    }
}

// Step 3: Factory Class
class CarFactory {
    public static Car getCar(String type) {
        switch (type.toLowerCase()) {
            case "luxury":
                return new LuxuryCar("LX123", "OD-01-1234", 500, true);
            case "budget":
                return new BudgetCar("BG456", "OD-02-5678", 20.5, 500000);
            case "sports":
                return new SportsCar("SP789", "OD-03-9999", 320, 3);
            default:
                throw new IllegalArgumentException("Unknown car type: " + type);
        }
    }
}

// Step 4: Customer Class (Main)
public class CarCustomer {
    public static void main(String[] args) {
        Car luxury = CarFactory.getCar("luxury");
        luxury.assemble();
        luxury.roadTest();
        luxury.drive();

        System.out.println();

        Car budget = CarFactory.getCar("budget");
        budget.assemble();
        budget.roadTest();
        budget.drive();

        System.out.println();

        Car sports = CarFactory.getCar("sports");
        sports.assemble();
        sports.roadTest();
        sports.drive();
    }
}
```

---

### ✅ Explanation

1. **Abstract class `Car`** → Defines **common attributes** (`engineId`, `regNo`) and **abstract methods** (`assemble`, `roadTest`, `drive`).
    
2. **Subclasses (`LuxuryCar`, `BudgetCar`, `SportsCar`)** → Each adds its **own properties** and implements the methods differently.
    
3. **Factory class (`CarFactory`)** → Based on **input type**, it decides which car to create.
    
4. **Customer class (`CarCustomer`)** → Requests cars **without knowing their creation details** → _that’s the Factory Pattern_.
    

---

👉 Do you also want me to modify this so that instead of hardcoding (`engineId`, `regNo` etc.), the **customer passes data** to the factory while creating cars?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

