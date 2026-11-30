In Java, method overloading allows you to define multiple methods with the same name but different parameters within the same class. Overloading is based on the number and type of parameters, as well as the return type (though the return type alone is not sufficient to overload a method). Here are the different ways you can overload methods in Java:

### 1. Number of Parameters

You can overload a method by varying the number of parameters.

```java
public class MyClass {
    // Method with no parameters
    public void myMethod() {
        // Method implementation
    }

    // Method with one parameter of type int
    public void myMethod(int num) {
        // Method implementation
    }

    // Method with two parameters of type int and String
    public void myMethod(int num, String str) {
        // Method implementation
    }
}
```

### 2. Order of Parameters

You can overload a method by changing the order of parameters.

```java
public class MyClass {
    // Method with parameters in one order
    public void myMethod(int num, String str) {
        // Method implementation
    }

    // Method with parameters in a different order
    public void myMethod(String str, int num) {
        // Method implementation
    }
}
```

### 3. Type of Parameters

You can overload a method by changing the type of parameters.

```java
public class MyClass {
    // Method with parameter of type int
    public void myMethod(int num) {
        // Method implementation
    }

    // Method with parameter of type double
    public void myMethod(double num) {
        // Method implementation
    }
}
```

### 4. Varargs (Variable Arguments)

You can overload a method by using varargs (variable arguments), but this is considered syntactic sugar for arrays in Java.

```java
public class MyClass {
    // Method with varargs parameter
    public void myMethod(int... nums) {
        // Method implementation
    }

    // Method with regular parameter (not varargs)
    public void myMethod(int num) {
        // Method implementation
    }
}
```

### 5. Return Type

Java does not allow overloading methods based solely on the return type. Methods that differ only by return type are considered ambiguous and will result in a compilation error.

```java
public class MyClass {
    // Method with int return type
    public int myMethod() {
        return 0;
    }

    // Method with String return type (this will cause compilation error)
    // public String myMethod() {
    //     return "Hello";
    // }
}
```

### Conclusion

Method overloading in Java is a powerful feature that allows you to define multiple methods with the same name but different parameters within the same class. By varying the number, order, or types of parameters, you can create more flexible and readable code that caters to different use cases without needing to invent different method names. Remember that overloading does not consider the method's return type alone; it must differ based on the parameters passed to the method.

If you add the method with the signature `public String display(double a, String b)` to your class, it will not conflict with the existing methods because the parameter list is different. This is a valid way to overload the `display` method in Java.

Here's your updated class with the new method:

```java
package src.main.java.test;

public class NoOverLoad {

    public void display(int a, String b) {
        System.out.println(a + " " + b);
    }

    public void display(String a, String b) {
        System.out.println(a + " " + b);
    }

    public void display(String b) {
        System.out.println(" " + b);
    }

    public String display(double a, String b) {
        System.out.println(a + " " + b);
        return b;
    }
}
```

### Explanation

1. **Overloaded Methods:** You now have four overloaded `display` methods with different parameter lists:
   - `display(int a, String b)` - Takes an `int` and a `String`.
   - `display(String a, String b)` - Takes two `String` parameters.
   - `display(String b)` - Takes one `String` parameter.
   - `display(double a, String b)` - Takes a `double` and a `String`.

2. **Different Parameter List:** The method `display(double a, String b)` has a unique parameter list (different types and/or number of parameters), so it does not conflict with the other `display` methods.

3. **Return Type:** The return type of the method `public String display(double a, String b)` does not affect method overloading, as the return type is not considered part of the method signature in Java.

### Example Usage

Here's an example of how you might use these overloaded methods in your class:

```java 
package src.main.java.test;  
  
public class NoverLoad {  
      
      
    public void display ( int a,  String b ) {  
       System.out.println (a+ " "+  b);  
    }  
      
    public void display ( String a,  String b ) {  
       System.out.println (a+ " "+  b);  
    }  
      
    public void display (   String b ) {  
       System.out.println ( " "+  b);  
    }  
      
    public String  display ( double  a,  String b ) {  
       System.out.println (a+ " "+  b);  
       return  b ;  
    }  
      
      
}
```


```java
public class TestOverload {
    public static void main(String[] args) {
        NoOverLoad noOverLoad = new NoOverLoad();

        // Calling the different overloaded methods
        noOverLoad.display(10, "Hello");
        noOverLoad.display("Hi", "There");
        noOverLoad.display("SingleString");
        String result = noOverLoad.display(10.5, "Overloaded");

        // Printing the result from the method with double and String parameters
        System.out.println("Result: " + result);
    }
}
```

### Output

```plaintext
10 Hello
Hi There
 SingleString
10.5 Overloaded
Result: Overloaded
```

In this example, each `display` method is called with different types and numbers of arguments, demonstrating how method overloading works in Java. The method `public String display(double a, String b)` is correctly overloaded and returns the `String` value as expected.