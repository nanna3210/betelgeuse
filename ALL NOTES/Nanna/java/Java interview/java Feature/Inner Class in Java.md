---
notion_page_id: 3f5db6aa-17a8-8175-8fcf-d6234892a89e
---
In Java, inner class refers to the class that is declared inside class or interface
### **Types of Inner Classes**

There are basically four types of inner classes in java.

1. Nested Inner Class
2. Method Local Inner Classes
3. Static Nested Classes
4. Anonymous Inner Classes

#### Nested Inner Class

	A nested inner class in Java is a class that is declared inside another class. It is also known as an inner class. The purpose of nested inner classes is to group classes that belong together, which makes the code more readable and maintainable. A nested inner class can access all the members of the outer class, including private data members and methods. For example:
```java
class OuterClass {
  int x = 10;
  class InnerClass {
    int y = 5;
    public int getSum() {
      return x + y; // can access x from outer class
    }
  }
}

public class Main {
  public static void main(String[] args) {
    OuterClass myOuter = new OuterClass();
    OuterClass.InnerClass myInner = myOuter.new InnerClass();
    System.out.println(myInner.getSum());
  }
}
// Outputs 15

```


#### Method Local Inner Classes

A method local inner class in Java is a class that is defined inside a method

	 It is a type of local inner class that belongs to the block it is defined within. A method local inner class can access the members of the outer class and the final or effectively final variables of the method. A method local inner class cannot be accessed outside the method it is defined in
		 
```java
class OuterClass {
  int x = 10;
  void display() {
    int y = 20; // effectively final variable
    class InnerClass {
      int z = 5;
      public void show() {
        System.out.println(x + y + z); // can access x and y
      }
    }
    InnerClass myInner = new InnerClass();
    myInner.show();
  }
}

public class Main {
  public static void main(String[] args) {
    OuterClass myOuter = new OuterClass();
    myOuter.display();
  }
}
// Outputs 35

```
#### Static Nested Classes
	A static nested class is a class that is defined inside another class with the static keyword. It can access the static members of the outer class directly, but not the non-static ones. It can be accessed by using the outer class name followed by a dot and the inner class name. A static nested class is useful when you want to create a logical grouping of classes that are only used in one place.
```java
class Calculator {
  static int x = 10;
  int y = 20;
  static class Adder {
    int z = 5;
    public void add() {
      System.out.println(x + z); // can access x directly
      // System.out.println(y + z); // cannot access y directly
      Calculator calc = new Calculator();
      System.out.println(calc.y + z); // can access y through an object reference
    }
  }
}

public class Main {
  public static void main(String[] args) {
    Calculator.Adder adder = new Calculator.Adder();
    adder.add();
  }
}
// Outputs 15
// Outputs 25

```
#### Anonymous Inner Classes

	In simple words, a class that has no name is known as an anonymous inner class in Java.
	Since they have no name, we can't use them in order to create instances of anonymous classes. So we have to declare and instantiate anonymous classes in a single expression at the point of use.

	  It should be used if you have to override a method of class or interface. Java Anonymous inner class can be created in two ways:

1. Class (may be abstract or concrete).
2. Interface


#### Java anonymous inner class example using class
	
```java
abstract class Animal {
  abstract void makeSound();
}

class Main {
  public static void main(String[] args) {
    // create an anonymous inner class that extends Animal
    Animal dog = new Animal() {
      @Override
      void makeSound() {
        System.out.println("Woof");
      }
    };
    // call the method of the anonymous inner class
    dog.makeSound();
  }
}
// Outputs Woof

```
#### Here is an example of an anonymous inner class using an interface:
```java
interface Greeting {
  void sayHello();
}

class Main {
  public static void main(String[] args) {
    // create an anonymous inner class that implements Greeting
    Greeting hello = new Greeting() {
      @Override
      public void sayHello() {
        System.out.println("Hello");
      }
    };
    // call the method of the anonymous inner class
    hello.sayHello();
  }
}
// Outputs Hello

```