---
notion_page_id: 3f5db6aa-17a8-8108-91fc-c91fe1b3f7b4
---



> [!yellow] ❓
> **Can i cast daouble to int**
> Yes, you can cast a `double` to an `int` in Java. However, it's important to note that when you perform such a cast, the fractional part of the `double` value will be truncated, meaning it will be discarded, and only the integer part will be retained.

> [!yellow] ❓
> **what is a literal**
> In programming, a literal refers to a notation for representing a fixed value in source code. It's a way of expressing a constant value directly in code, rather than through a variable or an expression. Literals are used to represent values of various data types, such as integers, floating-point numbers, characters, and strings.
> String Literals:
> 
> Represent sequences of characters enclosed in double quotes. Example: "Hello, World!", "123".

> [!yellow] ❓
> **Transient keyword and transient annotation**
> The @transient annotation is used to mark a field or property in an entity class as transient, which means that it should not be persisted in the database. It is different from the transient keyword in Java, which is used to exclude a field from serialization. You might want to use the @transient annotation if you have some fields that are derived from other persistent fields, or if you have some fields that are only relevant for the current session and not for the database.
> 
> There are some scenarios where you might want to exclude a field from serialization, such as:
> 
> The field contains sensitive or confidential information that you don’t want to store in a file or transmit over a network, such as passwords, credit card numbers, etc
> The field is derived from other fields or can be calculated on demand, so there is no need to store its value. For example, you could use the transient keyword to mark an age field in a Person class, if you already have a dateOfBirth field that can be used to compute the age. This way, you can save some space and avoid inconsistency issues.
> 
> The field is not part of the state of the object, but only relevant for the current session or context. For example, you could use the transient keyword to mark a loginTime field in a User class, if you only want to keep track of the last login time for the current session, but not for the database or file.

> [!yellow] ❓
> **The hashcode () and .equals() Method**
> By default, the Object class defines both the .equals() and .hashCode() methods. As a result, every Java class implicitly has these two methods.: 
> class Money {
>     int amount;
>     String currencyCode;
> }
> Money income = new Money(55, "USD");
> Money expenses = new Money(55, "USD");
> boolean balanced = income.equals(expenses)
> 
> We would expect income.equals(expenses) to return true, but with the current implementation of the Money class, it won’t.
> 
> The default implementation of equals() in the Object class compares the identity of the object. In our example, the income and expenses instances of the Money class have two different identities. Therefore, comparing them with the .equals() method returns false.
> 
> To change this behavior we must override this method.
> 
> The .hashCode() method returns an integer representing the current instance of the class. We should calculate this value consistently with the class definition of equality.
> 
> n Java, you generally override the .equals() and .hashCode() methods in the following scenarios:
> 
> When Using Classes as Keys in Hash-Based Collections:
> 
> Hash-based collections like HashMap, HashSet, and Hashtable rely on these methods for efficient operations.
> If you don't override them, objects that should be considered equal might not be recognized as such, leading to unexpected behavior.

> [!yellow] ❓
> **CLoning**
> Cloning, in object-oriented programming, aims to create a new object that's an exact replica of an existing object. However, there are two crucial ways to create a clone:
> 
> Shallow Copy vs. Deep Copy:
> 
> Shallow Copy:
> 
> Only copies the top-level fields of the object.
> If any of those fields contain references to other objects (mutable objects), the clone will simply share those references with the original object.
> This can lead to unintended side effects and inconsistent behavior, as changes to the mutable objects in one object will affect the other.
> Deep Copy:
> 
> Creates a fully independent copy.
> It not only copies the top-level fields but also recursively copies all the nested objects and their fields, ensuring that the clone has its own unique copies of all mutable objects.
> This isolates the clone from the original object, preventing unintended modifications.
> Why Deep Copies are Essential for Correct Cloning:
> 
> Independence:
> 
> A primary goal of cloning is to create a new object that can be modified without affecting the original object.
> Deep copying guarantees this independence by ensuring that the clone has its own distinct copies of all mutable data.
> Preventing Side Effects:
> 
> Shallow copies can lead to unexpected behavior if changes are made to the shared mutable objects.
> This can cause bugs and inconsistencies in your program's logic.
> 
> Cloneable is a marker interface, meaning it doesn't declare any methods.
> Its sole purpose is to mark a class as eligible for being cloned using the clone() method inherited from the Object class.
> Implementing Cloneable doesn't automatically grant successful cloning; it simply indicates the class's willingness to participate in the process.
> How Does Cloning Work?
> 
> Object.clone(): When you call clone() on an object that implements Cloneable, the JVM invokes the protected clone() method inherited from Object.
> Shallow Copy by Default: By default, Object.clone() performs a shallow copy, meaning it creates a new object with the same field values as the original but keeps references to the same mutable objects.
> Customizing Clone Behavior: To achieve a true deep copy where all nested objects are also copied, the class implementing Cloneable needs to override the clone() method and implement the desired copying logic.
> Deep Copy Implementation:
> 
> The overridden clone() method should typically follow these steps:
> Call super.clone() to create a shallow copy.
> Iterate through all the fields of the object, checking for references to other objects.
> If a reference is found, call clone() on that object recursively to create a deep copy of the nested object.
> Assign the deep copy of the nested object to the corresponding field in the newly created shallow copy.
> Visualization of Shallow vs. Deep Copy:
> 
> Imagine an object like a tree, with the root representing the main object and branches representing its fields and nested objects.
> A shallow copy is like taking a cutting from the original tree, creating a new tree with the same structure but sharing the same branches (mutable objects).
> A deep copy is like carefully replicating the entire tree, creating a new tree with new branches for every mutable object, ensuring complete independence.

> [!yellow] ❓
> **OWN annotation**
> Creating your own custom annotation in Java is relatively straightforward! Here's a step-by-step guide:
> 
> **1. Define the Annotation Interface:**
> 
> * Use the `@interface` keyword followed by your desired annotation name, like `@MyAwesomeAnnotation`.
> * Within the interface body, define elements (similar to method declarations) to hold your annotation's metadata:
>     * Element names should be descriptive and start with lowercase letters.
>     * Specify data types like String, int, boolean, enum, or even other annotations based on your needs.
>     * Define default values for optional elements using the "=" operator.
> 
> **2. Example:**
> 
> ```java
> @interface MyAwesomeAnnotation {
>     String description() default "";
>     boolean isActive() default true;
>     Class<?> targetClass(); // Required element
> }
> ```
> 
> **3. Use Your Annotation:**
> 
> * Annotate code elements (classes, methods, fields) with your annotation by placing `@` followed by your annotation name and its parameters:
> 
> ```java
> @MyAwesomeAnnotation(description = "Important processing method", targetClass = MyProcessor.class)
> public void processData() {
>     // Implementation
> }
> ```
> 
> **4. Accessing Annotation Values:**
> 
> * Inside your code, you can access the annotation's elements from the annotated element using reflection techniques:
> 
> ```java
> Method method = MyAnnotatedClass.class.getMethod("processData");
> MyAwesomeAnnotation annotation = method.getAnnotation(MyAwesomeAnnotation.class);
> String description = annotation.description();
> boolean isActive = annotation.isActive();
> Class<?> targetClass = annotation.targetClass();
> ```
> 
> **5. Runtime Processing (Optional):**
> 
> * If your annotation needs functionality at runtime, you can create your own annotation processor to access and process annotation information during compilation.
> 
> **Tips:**
> 
> * Use meaningful annotation names and element names for clarity.
> * Provide comprehensive javadoc comments for your annotation interface.
> * Consider providing default values for optional elements to make usage more convenient.
> * Only create custom annotations when truly necessary, as excessive annotations can clutter your code.
> 
> By following these steps and considering the tips, you can effectively create and utilize custom annotations in your Java projects, increasing code flexibility and clarity.
> 
> I hope this explanation helps! Feel free to ask if you have any further questions or need more specific examples for your use case.
> 