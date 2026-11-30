---
notion_page_id: 3f5db6aa-17a8-812f-b15f-e669df68b257
---
Object-Oriented Programming (OOP)

four main principles of OOP with a real-time example in Java:

1. **Encapsulation**
2. **Inheritance**
3. **Polymorphism**
4. **Abstraction**

#### Encapsulation

Encapsulation is the bundling of data with the methods that operate on that data. It restricts direct access to some of an object's components, which can prevent the accidental modification of data.
```java 
public class Product {
    private String name;
    private double price;

    // Constructor
    public Product(String name, double price) {
        this.name = name;
        this.price = price;
    }

    // Getter for name
    public String getName() {
        return name;
    }

    // Setter for name
    public void setName(String name) {
        this.name = name;
    }

    // Getter for price
    public double getPrice() {
        return price;
    }

    // Setter for price
    public void setPrice(double price) {
        this.price = price;
    }
}

```

#### Inheritance

Inheritance is a mechanism wherein a new class inherits the properties and behavior of an existing class. This allows for code reuse and the creation of a hierarchical relationship between classes.
```java
public class Electronics extends Product {
    private int warrantyPeriod;

    // Constructor
    public Electronics(String name, double price, int warrantyPeriod) {
        super(name, price);
        this.warrantyPeriod = warrantyPeriod;
    }

    // Getter for warrantyPeriod
    public int getWarrantyPeriod() {
        return warrantyPeriod;
    }

    // Setter for warrantyPeriod
    public void setWarrantyPeriod(int warrantyPeriod) {
        this.warrantyPeriod = warrantyPeriod;
    }
}

```

#### Polymorphism

Polymorphism allows methods to do different things based on the object it is acting upon, even though they share the same name

```java
public class ShoppingCart {
    public void addProduct(Product product) {
        System.out.println("Product added to cart: " + product.getName());
    }

    public void addProduct(Electronics electronics) {
        System.out.println("Electronics added to cart: " + electronics.getName() + " with warranty: " + electronics.getWarrantyPeriod() + " months");
    }
}

```

#### Abstraction

Abstraction is the concept of hiding the complex implementation details and showing only the necessary features of an object.

```java 
public abstract class Payment {
    public abstract void pay(double amount);
}

public class CreditCardPayment extends Payment {
    @Override
    public void pay(double amount) {
        System.out.println("Paid " + amount + " using Credit Card.");
    }
}

public class PayPalPayment extends Payment {
    @Override
    public void pay(double amount) {
        System.out.println("Paid " + amount + " using PayPal.");
    }
}

```


Abstract classes and interfaces are both used in Java to achieve abstraction, but they have different purposes, use cases, and functionalities. Here are the key differences between them:

### Abstract Class

1. **Definition**: An abstract class is a class that cannot be instantiated on its own and must be extended by other classes.
2. **Use Case**: Use abstract classes when you have a base class that should provide some default behavior or state.
3. **Methods**: Can have both abstract methods (without a body) and concrete methods (with an implementation).
4. **Fields**: Can have instance variables and can define state.
5. **Constructors**: Can have constructors to initialize the fields.
6. **Inheritance**: A class can extend only one abstract class (single inheritance).
7. **Access Modifiers**: Can have different access modifiers (public, protected, private) for methods and fields.
8. **Static Methods**: Can have static methods.
9. **Multiple Inheritance**: Does not support multiple inheritance directly but can implement multiple interfaces.

### Interface

1. **Definition**: An interface is a reference type in Java that can contain only constants, method signatures, default methods, static methods, and nested types. Interfaces cannot contain instance fields or constructors.
2. **Use Case**: Use interfaces to define a contract that multiple classes can implement.
3. **Methods**: Methods are abstract by default (Java 8 introduced default and static methods).
4. **Fields**: Can only have public, static, final fields (essentially constants).
5. **Constructors**: Cannot have constructors.
6. **Inheritance**: A class can implement multiple interfaces (multiple inheritance of type).
7. **Access Modifiers**: Methods are implicitly public (and abstract if not default or static). Fields are implicitly public, static, and final.
8. **Static Methods**: Can have static methods (introduced in Java 8).
9. **Multiple Inheritance**: Supports multiple inheritance of type through implementation of multiple interfaces.