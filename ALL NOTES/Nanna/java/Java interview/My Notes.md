### 1.Difference between Heap and Stack Memory in java. And how java utilizes this
Stack memory is the portion of memory that was assigned to every individual program. And it was fixed. On the other hand, Heap memory is the portion that was not allocated to the java program but it will be available for use by the java program when it is required, mostly during the runtime of the program.
**Java Utilizes this memory as -** 

- When we write a java program then all the variables, methods, etc are stored in the stack memory.
- And when we create any object in the java program then that object was created in the heap memory. And it was referenced from the stack memory.

```java
class Main { 
	public void printArray(int[] array){
		for(int i : array) System.out.println(i);
} 
public static void main(String args[]) {
	int[] array = new int[10]; printArray(array); 
	}
 }
```
![stack_and_heap_memory.png](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-stack_and_heap_memory.png)
### 2.What do you understand by an instance variable and a local variable
![instance_vs_local_variable 1.png](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-instance_vs_local_variable-1.png)
###  3.Tell us something about JIT compiler.
- First, the Java source code (.java) conversion to byte code (.class) occurs with the help of the javac compiler.
- Then, the .class files are loaded at run time by JVM and with the help of an interpreter, these are converted to machine understandable code.
- JIT compiler is a part of JVM. When the JIT compiler is enabled, the JVM analyzes the method calls in the .class files and compiles them to get more efficient and native code. It also ensures that the prioritized method calls are optimized.
- Once the above step is done, the JVM executes the optimized code directly instead of interpreting the code again. This increases the performance and speed of the execution.
- ![jit_compiler.jpg](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-JIT_Compiler.jpg)

### 4.Constructor Overloading !
![constructor_overloading_java.png](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-constructor_overloading_java.png)
### 5. Define Copy constructor in java.

Copy Constructor is the constructor used when we want to initialize the value to the new object from the old object of the same class.
```java
class InterviewBit{
	String department;
	String service;
			InterviewBit(InterviewBit ib){
			this.departments = ib.departments;
			this.services = ib.services; 
		  }
	 }
```
### 6.Method overloading and overriding 
![method_overloading.png](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-method_overloading.png)

![method_overriding.png](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-method_overriding.png)
### 7.  final, finally and finalize keywords
**Final:** If any restriction is required for classes, variables, or methods, the final keyword comes in handy. Inheritance of a final class and overriding of a final method is restricted by the use of the final keyword. The variable value becomes fixed after incorporating the final keyword
**Finally:** It is the block present in a program where all the codes written inside it get executed irrespective of handling of exceptions.
**Finalize:** Prior to the garbage collection of an object, the finalize method is called so that the clean-up activity is implemented.
### 8 .When can you use super keyword?

- The super keyword is used to access hidden fields and overridden methods or attributes of the parent class.
- Following are the cases when this keyword can be used:
    - Accessing data members of parent class when the member names of the class and its child subclasses are same.
    - To call the default and parameterized constructor of the parent class inside the child class.
    - Accessing the parent class methods when the child classes have overridden them.
    -  super();  ---> Either call default super() to call default parent constructor     
    - super("Call Parent");   ---> call parameterised super to call parameterised parent constructor.
    - super.foo();  -->Calls foo method of Parent class inside the Overriden foo method of Child class.

### 9 .deep copy shallow copy cloneable interface 
	Cloning is a technique to create an exact copy of the objects in the java. By copy, it means that all the data are replicated in the newly copied object.
	A Cloneable interface in java is used to clone an object in the java class. The object class has a clone() method which is used to create an exact copy of the object. The cloned object has its separate space in the memory where the copy of the original object is stored. If a class doesn't implement the clonable interface and if we try to clone the object then it results in an exception called CloneNotSupportedException.
Cloneable interface in Java is a marker interface that is used to indicate that a class can be cloned. It is an empty interface that does not contain any methods to implement
	The default implementation of the clone method creates a **shallow copy of the source object**, it means a new instance of type Object is created, it copies all the fields to a new instance and returns a new object of type 'Object'
	![deep-copy-using-clone-method.webp](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-deep-copy-using-clone-method.webp)

### 10 .What is a singleton class in Java? And How to implement a singleton class?
		Singleton classes are those classes, whose objects are created only once. And with only that object the class members can be accessed. 

**Understand this with the help of an example-:**

Consider the water jug in the office and if every employee wants that water then they will not create a new water jug for drinking water. They will use the existing one with their own reference as a glass. So programmatically it should be implemented as -
```java
class WaterJug{ 
	private int waterQuantity = 500;
	private WaterJug(){
	}
	private WaterJug object = null;
	 // Method to provide the service of Giving Water.
	public int getWater(int quantity){
	waterQuantity -= quantity;
	return quantity;
	} // Method to return the object to the user.
	public static Waterjug getInstance(){
	 // Will Create a new object if the object is not already created and return the object. 
	 if(object == null){
		  object = new WaterJug(); 
		  }
	return object;
	    }
	}
```

In the above class, the Constructor is private so we cannot create the object of the class. But we can get the object by calling the method **getInstance()**. And the getInstance is static so it can be called without creating the object. And it returns the object. Now with that object, we can call **getWater()** to get the water.

	We can get the single object using this getInstance(). And it is static, so it is a thread-safe singleton class. Although there are many ways to create a thread-safe singleton class. So thread-safe classes can also be:

- When singletons are written with double-checked locking, they can be thread-safe.
- We can use static singletons that are initialized during class loading. Like we did in the above example.
- But the most straightforward way to create a thread-safe singleton is to use Java enums
### 11.String, StringBuffer, and a StringBuilder?
	Since String is immutable in Java, whenever we do String manipulation like concatenation, substring, etc. it generates a new String and discards the older String for garbage collection. These are heavy operations and generate a lot of garbage in heap. So Java has provided StringBuffer and StringBuilder classes that should be used for String manipulation. StringBuffer and StringBuilder are mutable objects in Java. They provide append(), insert(), delete(), and substring() methods for String manipulation.
	
	StringBuffer was the only choice for String manipulation until Java 1.4. But, it has one disadvantage that all of its public methods are synchronized. StringBuffer provides Thread safety but at a performance cost. In most of the scenarios, we don’t use String in a multithreaded environment. So Java 1.5 introduced a new class StringBuilder, which is similar to StringBuffer except for thread-safety and synchronization. StringBuffer has some extra methods such as substring, length, capacity, trimToSize, etc. However, these are not required since you have all these present in String too. That’s why these methods were never implemented in the StringBuilder class. StringBuffer was introduced in Java 1.0 whereas StringBuilder class was introduced in Java 1.5 after looking at shortcomings of StringBuffer. If you are in a single-threaded environment or don’t care about thread safety, you should use StringBuilder. Otherwise, use StringBuffer for thread-safe operations.


- **Storage area:** In string, the String pool serves as the storage area. For StringBuilder and StringBuffer, heap memory is the storage area.
- **Mutability:** A String is immutable, whereas both the StringBuilder and StringBuffer are mutable.
- **Efficiency:** It is quite slow to work with a String. However, StringBuilder is the fastest in performing operations. The speed of a StringBuffer is more than a String and less than a StringBuilder. (For example appending a character is fastest in StringBuilder and very slow in String because a new memory is required for the new String with appended character.)
- **Thread-safe:** In the case of a threaded environment, StringBuilder and StringBuffer are used whereas a String is not used. However, StringBuilder is suitable for an environment with a single thread, and a StringBuffer is suitable for multiple threads.
##### String vs StringBuffer vs StringBuilder
1. String is immutable whereas StringBuffer and StringBuilder are mutable classes.
2. StringBuffer is thread-safe and synchronized whereas StringBuilder is not. That’s why StringBuilder is faster than StringBuffer.
3. String concatenation operator (+) internally uses StringBuffer or StringBuilder class.
4. For String manipulations in a non-multi threaded environment, we should use StringBuilder else use StringBuffer class. 

### 12.What is a Comparator in java?

Consider the example where we have an ArrayList of employees like( EId, Ename, Salary), etc. Now if we want to sort this list of employees based on the names of employees. Then that is not possible to sort using the Collections.sort() method. We need to provide something to the sort() function depending on what values we have to perform sorting. Then in that case a comparator is used.

Comparator is the interface in java that contains the compare method. And by overloading the compare method, we can define that on what basis we need to compare the values.
### 13 .Why is the character array preferred over string for storing confidential information?

In Java, a string is basically immutable i.e. it cannot be modified. After its declaration, it continues to stay in the string pool as long as it is not removed in the form of garbage. In other words, a string resides in the heap section of the memory for an unregulated and unspecified time interval after string value processing is executed.

As a result, vital information can be stolen for pursuing harmful activities by hackers if a memory dump is illegally accessed by them. Such risks can be eliminated by using mutable objects or structures like character arrays for storing any variable. After the work of the character array variable is done, the variable can be configured to blank at the same instant. Consequently, it helps in saving heap memory and also gives no chance to the hackers to extract vital data.

### pass by value or reference
	The terms "pass-by-value" and "pass-by-reference" are talking about _variables._ Pass-by-value means that the _value_ of a variable is passed to a function/method. Pass-by-reference means that a _reference_ to that variable is passed to the function. The latter gives the function a way to change the contents of the variable.

By those definitions, Java is always **pass-by-value**. Unfortunately, when we deal with variables holding objects we are really dealing with object-handles called _references_ which are passed-by-value as well. This terminology and semantics easily confuse many beginners. 
***java is pass by value ***
