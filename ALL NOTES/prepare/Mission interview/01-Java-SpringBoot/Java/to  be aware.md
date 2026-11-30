1 - The Java Native Interface (JNI) is a programming interface that allows Java programs to interact with native code, which is code written in a lower-level language like C or C++. JNI is often used to improve the performance of Java programs by offloading computationally intensive tasks to native code, or to access hardware resources that are not directly accessible from Java.

**2 - Java has five significant types of memory allocations. **

<label class="ob-comment" title="" style="margin-left :300px; padding:10px"> Class Memory<input type="checkbox"> <span style=""> </span></label> 

<label class="ob-comment" title="" style="margin-left :300px;padding:10px"> Heap Memory <input type="checkbox"> <span style=""> objects are stored in heap memory</span></label> 

<label class="ob-comment" title=" stackmemory Def" style="margin-left :300px;padding:10px" > Stack Memory <input type="checkbox"> <span style="font-size:21 ; color :black;"> methods and variables are stored in this memory  jvm involes and destroy them  </span></label>

<label class="ob-comment" title="" style="margin-left :300px;padding:10px"> Program Counter-Memory <input type="checkbox"> <span style="margin-left :200px;"> 1. **Program Counter (PC) Memory:** Program counter (PC) memory, also known as the instruction pointer, holds the address of the next instruction to be executed in the current thread. It is managed by the JVM and is used to control the execution flow of the program.</span></label> 

<label class="ob-comment" title="" style="margin-left :300px; padding:10px"> Native Method Stack Memory<input type="checkbox"> <span style=""> </span></label> 


Stack memory is amount of memory allocated to each individual programme. It is a fixed memory space. Heap memory, in contrast, is the portion that was not assigned to the Java code but will be available for use by the Java code when it is required, which is generally during the program's runtime.

#### singleton class in Java
A class that can possess only one object at a time is called a singleton class. To implement a singleton class given steps are to be followed:

1. Make sure that the class has only one object
2. Give global access to that object
### java String Pool.

A collection of strings in Java's Heap memory is referred to as Java String Pool. In case you try to create a new string object, JVM first checks for the presence of the object in the pool. If available, the same object reference is shared with the variable, else a new object is created.



> [!yellow] ❓
> **Overloaded add() and addAll() method of List Interface**
> The `List` interface in Java provides two overloaded versions of the `add()` method and two overloaded versions of the `addAll()` method. These overloaded methods allow you to add one or more elements to a `List` in different ways.
> 
> 
> **Overloaded `add()` Methods**
> 
> The first overloaded version of the `add()` method takes a single argument of type `E`, which represents the element to be added to the list. This method adds the specified element to the end of the list.
> ```java
> public boolean add(E e);
> ```
> The second overloaded version of the `add()` method takes a single argument of type `int`, which represents the index at which the element should be inserted. This method inserts the specified element at the specified index in the list.
> ```java
> public void add(int index, E element);
> 
> ```
> addAll()
> **Collection Addition Function**
> ```java 
> public boolean addAll(Collection<? extends E> c)
> public boolean addAll(E... elements);
> ```

### new operator and newInstance()
new operator is to create new object 
The `newInstance()` method is a method provided by the `Class` class in Java's reflection API. It is used to create a new instance of a class at runtime, based on the default (no-argument) constructor of the class. It is used at the time of the program's execution.
``` java 
Class<?> myClass = MyClass.class;
Object obj = myClass.newInstance();

usecase of newInstance method
The `newInstance()` method from the reflection API in Java is useful in scenarios where you need to create an instance of a class dynamically at runtime, and the specific class to instantiate is not known until runtime.
```java
// Configuration file content: className=com.example.MyClass
public class ConfigurableApp {
    public static void main(String[] args) throws ClassNotFoundException, IllegalAccessException, InstantiationException {
        // Read the class name from the configuration file (this could come from external configuration)
        String className = getConfiguredClassName();

        // Use reflection to dynamically load and instantiate the class
        Class<?> clazz = Class.forName(className);
        Object instance = clazz.newInstance();

        // Do something with the dynamically created instance
        if (instance instanceof Configurable) {
            ((Configurable) instance).configure();
        }
    }

    private static String getConfiguredClassName() {
        // In a real application, you might read this from a configuration file or external source.
        return "com.example.MyClass";
    }
}

// Interface for configurable classes
interface Configurable {
    void configure();
}

// Example class that implements Configurable
class MyClass implements Configurable {
    public void configure() {
        System.out.println("Configuring MyClass...");
    }
}

```
### what is  synchronization

The synchronized keyword in Java is used to identify synchronized blocks. In Java, a synchronized block is one that is tied to an object. Only one thread can be running at a time inside synchronized blocks since they are all synchronized on the same object. Until the thread inside the synchronized block exits the block, all other threads trying to enter the block are blocked. 
In Java, you can use the `synchronized` keyword to declare a method as synchronized. When a thread enters a synchronized method, it acquires a lock, and other threads attempting to enter the same synchronized method will be blocked until the lock is released.
```java
public synchronized void synchronizedMethod() {
    // Code that requires synchronization
}

//    or in block scope   
public void someMethod() {
    // Non-critical section

    synchronized (lockObject) {
        // Code that requires synchronization
    }

    // Non-critical section
}


```

**Locks (java.util.concurrent.locks):**

- Java provides a more flexible approach to synchronization using locks from the `java.util.concurrent.locks` package. The `ReentrantLock` is a common implementation.
```java
import java.util.concurrent.locks.Lock;
import java.util.concurrent.locks.ReentrantLock;

public class SynchronizedExample {
    private final Lock lock = new ReentrantLock();

    public void someMethod() {
        // Non-critical section

        lock.lock();
        try {
            // Code that requires synchronization
        } finally {
            lock.unlock();
        }

        // Non-critical section
    }
}

```

**Volatile Keyword:**

- The `volatile` keyword is used to indicate that a variable's value may be changed by multiple threads simultaneously. It ensures that reads and writes to the variable are atomic, but it doesn't provide the same level of synchronization as locks.
```java
	public class SharedResource {
    private volatile int sharedValue;
    
    // Methods accessing sharedValue
}

```

**Deadlocks:**

- Improper synchronization can lead to deadlocks, where threads are blocked indefinitely.


## unordered array and an ordered array?***
![screenshot 2023-11-24 121907 1.png](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-Screenshot-2023-11-24-121907-1.png)

- **`System.exit(0)`**:
    
    - **`System`**: This is a class in the `java.lang` package.
    - **`exit(0)`**: This is a static method of the `System` class that terminates the currently running JVM. The argument `0` is the exit status code.
- **Exit Status Code**:
    
    - The exit status code is a convention used by programs to indicate the result of their execution. A status code of `0` usually means successful execution, and non-zero values may indicate errors or specific conditions.


**Exception Handling
**Design Patterns:**

- While exception handling itself is not a design pattern, certain design patterns contribute to more effective exception handling. For example:
    
- **Chain of Responsibility:**
    
    - This pattern allows multiple objects to handle a request without the sender needing to know which object will ultimately process it. In terms of exception handling, it can be used to propagate an exception through a series of handlers until one of them deals with it.

**ModelMapper

`ModelMapper` is a Java library that simplifies the process of mapping one object to another. It is commonly used in scenarios where you need to convert objects of one type to objects of another type, especially in the context of data transfer between layers of an application or when working with DTOs (Data Transfer Objects).

Here's a basic example of using `ModelMapper`:

1. **Include the ModelMapper Dependency:** If you're using Maven, add the following dependency to your `pom.xml`:
    
    
    
    ```java
    <dependency>    
     <groupId>org.modelmapper</groupId>     <artifactId>modelmapper</artifactId>     <version>2.4.2</version> 
      </dependency>`
```