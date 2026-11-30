---
notion_page_id: 3f5db6aa-17a8-8197-972b-cad11bbb9f10
---
**Basic concepts of OOPs are:** 

1. [Object](https://www.geeksforgeeks.org/classes-objects-java/)
2. [Class](https://www.geeksforgeeks.org/classes-objects-java/)
3. [Encapsulation](https://www.geeksforgeeks.org/encapsulation-in-java/)
4. [Inheritance](https://www.geeksforgeeks.org/inheritance-in-java/)
5. Polymorphism
6. [Abstraction](https://www.geeksforgeeks.org/abstraction-in-java-2/)




	### Different ways to create Objects
	
	- _**Using new keyword:**_ It is the simplest way to create object. By using this method, the desired constructor can be called.  
    **Syntax:**
	
		ClassName ReferenceVariable = new ClassName();
	_**Using Class.newInstance() method:**_
	 It is used to create new class dynamically  It can invoke any no-argument constructor. This method return class **Class** object on which **newInstance()** method is called, which will return the object of that class which is being passed as command line argument.

	_ClassNotFoundException_ will occur if the passed class doesn’t exist.

	_**Using clone() method:**_ It is used to make clone of an object.It is the easiest and most efficient way to copy an object. In code, **java.lang.Cloneable** interface must be implemented by the class whose object clone is to be created. If Cloneable interface is not implemented, clone() method generates **CloneNotSupportedException**.

### Using Object Class Methods

	The Object class provides multiple methods which are as follows:
	
	- tostring() method
	- hashCode() method
	- equals(Object obj) method
	- finalize() method
	- getClass() method
	- clone() method
	- wait(), notify() notifyAll() methods


	2. hashCode() method
	- For every object, JVM generates a unique number which is a hashcode. It returns distinct integers for distinct objects. A common misconception about this method is that the hashCode() method returns the address of the object, which is not correct. It converts the internal address of the object to an integer by using an algorithm. The hashCode() method is native because in Java it is impossible to find the address of an object, so it uses native languages like C/C++ to find the address of the object
	3.3. equals(Object obj) method**

	It compares the given object to “this” object (the object on which the method is called). It gives a generic way to compare objects for equality. It is recommended to override the equals(Object obj) method to get our own equality condition on Objects. For more on the override of equals(Object obj) method refer – Overriding equals method in Java
	3. finalize() method
	
	This method is called just before an object is garbage collected. It is called the  on an object when the garbage collector determines that there are no more references to the object. We should override finalize() method to dispose of system resources, perform clean-up activities and minimize memory leaks

### Java Singleton Class

	In object-oriented programming, a java singleton class is a class that can have only one object (an instance of the class) at a time.
	 After the first time, if we try to instantiate the Java Singleton classes, the new variable also points to the first instance created.
	 So whatever modifications we do to any variable inside the class through any instance, affects the variable of the single instance created

**purpose **

	is to restrict the limit of the number of object creations to only one
	Memory space wastage does not occur with the use of the singleton class because it restricts instance creation
	The Singleton pattern is useful for creating objects that are expensive or resource-intensive to create, such as database connections, logging, caching, etc.
<mark style="background: #ABF7F7A6;">For example, if we have a logging class that implements the Singleton pattern, we can use the same logging object throughout the application to write logs to a file or console. We don’t need to create a new logging object for each class or method that needs logging.</mark>

### how to design a singleton class

#### Implementing a Singleton Class in Java

1. Declare a private static variable to hold the single instance of the class.
2. Make the constructor of the class private, so that no other instances can be created.
3. Provide a public static method to return the single instance of the class, creating it if necessary.


example :
```java
public class SingletonClass {
  private static SingletonClass instance = null;
  public String str;
  private SingletonClass () {
    // private constructor
  }
  public static SingletonClass getInstance () {
    // static method that returns the instance
    if (instance == null) {
      // lazy initialization
      instance = new SingletonClass ();
    }
    return instance;
  }
}

```



There are two forms of singleton design patterns, which are:

- **Early Instantiation:** The object creation takes place at the load time.
- **Lazy Instantiation:** The object creation is done according to the requirement

		
		Early instantiation in singleton class means that the object of the class is created at the time of class loading, regardless of whether it is used or not. This can be done by declaring the singleton object as static and assigning it a new instance directly13. For example:
```java
public class SingletonClass {
  private static SingletonClass object = new SingletonClass(); // early instantiation
  private SingletonClass() {
    // private constructor
  }
  public static SingletonClass getInstance() {
    // static method that returns the instance
    return object;
  }
}

```
