![types-of-relationship-900x643.png](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-types-of-relationship-900x643.png)
![association-in-java.png](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-Association-in-Java.png)


Inheritance shows **Is-A** relationship and Association shows **Has-A** relationship.


[[OOP]]
**Example:** A car has a music player. Here, car can exist without music player or vice versa. So here is weak bonding relationship.

**Composition:** It also defines HAS-A relationship in Java. It is also known as strong association because one entity cannot exist without others.

**Example:**  A car has a engine. Here, car cannot exist without engine or vice versa. So here is strong bonding relationship.


##### IS-A Relationship Example

```java
class Car {
 int avgSpeed;
 int currentSpeed;

 public int getCurrentSpeed() {
  return currentSpeed;
 }

 public void setCurrentSpeed(int currentSpeed) {
  this.currentSpeed = currentSpeed;
 }

 public int getAvgSpeed() {
  return avgSpeed;
 }

 public void setAvgSpeed(int maxSpeed) {
  this.avgSpeed = maxSpeed;
 }

 public int getNoOfGears() {
  return 6;
 }

 public String getDefaultColor() {
  return "White";
 }

}

// |||||||||HONDA SPECIFIC IMPLEMENTATION __||||||||||||||


```java
// Honda specific implementation class
class Honda extends Car {

 public void startHondaCar() {
  setAvgSpeed(70);
  System.out.println("Started Honda Car with average speed : " + getAvgSpeed());
 }

 public int getMaxSpeed() {
  return 120;
 }

 public void stopHondaCar() {
  System.out.println("Honda Car has stopped");
 }
}
```





##### HAS-A Relationship Example

```java
// Engine specific implementation class
class Engine {
 public void startWithDieselEngine() {
  System.out.println("Diesel engine has added and it's started");
 }

 public void startWithPetrolEngine() {
  System.out.println("Petrol engine has added and it's started");
 }

 public void startWithAutomaticEngine() {
  System.out.println("Automatic engine has added and it's started");
 }
}
```

```java
class ToyotaDiesel {

 public Engine engine;

 public Engine getEngine() {
  return engine;
 }

 public void setEngine(Engine engine) {
  this.engine = engine;
 }

 public ToyotaDiesel() {
  System.out.println("Toyota Diesel  car has constructed");
 }

 public void startEngine() {
  engine.startWithDieselEngine();
 }
}
```

## Summary

  

Java IS-A and HAS-A Relationship play a significant role in all applications.  
**IS-A relationship is declared with the "extends" keyword** and helpful when all functionalities are needed in sub-classes. This is handled by the java compiler with intelligence.  
Whereas **HAS-A Relationship is not declared with any keyword but it comes into reality when using an instance variable to another class** that has some common functionalities. You can see that only one method is used in IS-A relationship examples.

# Runtime polymorphism 
**Method overriding** in Java occurs when a subclass provides a specific implementation of a method that is already defined in its superclass. This allows the subclass to provide its own behavior while maintaining the same method signature. Here’s how you can implement method overriding:

### Steps to Implement Method Overriding

1. **Create a Superclass**: Define a superclass with a method that you want to override.

2. **Create a Subclass**: Define a subclass that extends the superclass.

3. **Override the Method**: In the subclass, provide the implementation for the method with the same name, return type, and parameters as in the superclass.

4. **Use the `@Override` Annotation**: It is a good practice (though not mandatory) to use the `@Override` annotation before the overriding method in the subclass. This helps to indicate that you are overriding a method and helps catch errors at compile time.

### Example of Method Overriding

Here’s a simple example to illustrate method overriding:

```java
// Superclass
class Animal {
    // Method to be overridden
    public void makeSound() {
        System.out.println("Animal makes a sound");
    }
}

// Subclass
class Dog extends Animal {
    // Overriding the makeSound method
    @Override
    public void makeSound() {
        System.out.println("Dog barks");
    }
}

class Cat extends Animal {
    // Overriding the makeSound method
    @Override
    public void makeSound() {
        System.out.println("Cat meows");
    }
}

// Main class to test method overriding
public class MethodOverridingTest {
    public static void main(String[] args) {
        Animal myDog = new Dog(); // Upcasting
        Animal myCat = new Cat(); // Upcasting

        myDog.makeSound(); // Output: Dog barks
        myCat.makeSound(); // Output: Cat meows
    }
}
```

### Explanation:

1. **Superclass (`Animal`)**: Contains a method `makeSound()`, which provides a default behavior for animals.

2. **Subclass (`Dog` and `Cat`)**: Each subclass overrides the `makeSound()` method to provide its specific implementation.

3. **Using `@Override`**: The `@Override` annotation indicates that the method in the subclass is intended to override a method in the superclass.

4. **Polymorphism**: In the `main` method, objects of type `Dog` and `Cat` are referred to by a variable of type `Animal`. This demonstrates polymorphism. When `makeSound()` is called on `myDog` and `myCat`, the overridden methods in the respective subclasses are invoked, not the method in the superclass.

### Important Points to Remember:
- **Method Signature**: The method in the subclass must have the same name, return type, and parameters as the method in the superclass.
- **Access Modifiers**: The overriding method cannot have a more restrictive access modifier than the overridden method. For example, if the superclass method is `public`, the subclass method must also be `public` or more permissive (like `protected` or package-private).
- **Final Methods**: If a method is declared as `final` in the superclass, it cannot be overridden in any subclass.
- **Static Methods**: Static methods cannot be overridden; they can only be hidden. If you define a static method in the subclass with the same name and parameters, it will not override the superclass method.

### Conclusion
Method overriding allows a subclass to provide a specific implementation for a method that is already defined in its superclass, facilitating polymorphism and dynamic method dispatch in Java.



