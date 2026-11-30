---
notion_page_id: 3f5db6aa-17a8-8180-b990-f8156b8f6305
---
Shallow copying and deep copying are concepts related to copying objects in programming languages, including Java. They refer to different ways of duplicating objects, each with its implications on how references and internal structures are handled. Let's explore each:

### Shallow Copying

**Shallow copying** involves creating a new object and copying all of the fields of the existing object to the new object. However, if the field is a reference to an object (e.g., another object or an array), only the reference is copied, not the referenced object itself. Therefore, both the original object and the shallow copy share references to the same internal objects. Changes made to the internal objects through one reference will affect all references pointing to them.

In Java, you can perform shallow copying using various techniques:

1. **Using `clone()` Method**: The `clone()` method in Java creates a shallow copy of an object. It copies all fields, including references to other objects. If you need a deep copy, you must ensure that all nested objects are also cloned.

   ```java
   public class MyClass implements Cloneable {
       private int number;
       private String text;
       private SomeObject obj;

       @Override
       public Object clone() throws CloneNotSupportedException {
           return super.clone(); // Shallow copy
       }
   }
   ```

2. **Copy Constructors**: By defining a copy constructor, you can explicitly control how objects are copied, including deciding whether to perform a shallow or deep copy.

   ```java
   public class MyClass {
       private int number;
       private String text;
       private SomeObject obj;

       // Copy constructor for shallow copy
       public MyClass(MyClass original) {
           this.number = original.number;
           this.text = original.text;
           this.obj = original.obj; // Shallow copy of obj
       }
   }
   ```

### Deep Copying

**Deep copying** involves creating a new object and recursively copying all fields and referenced objects of the original object to the new object. This results in a fully independent copy where changes to the internal objects in one copy do not affect the other copies.

In Java, achieving deep copying typically requires custom implementation because the default mechanisms like `clone()` provide only shallow copying. You need to manually copy all fields and any nested objects, ensuring that each object is duplicated.

Here’s a basic example of achieving deep copying using a copy constructor:

```java
public class MyClass {
    private int number;
    private String text;
    private SomeObject obj;

    // Deep copy constructor
    public MyClass(MyClass original) {
        this.number = original.number;
        this.text = original.text;
        this.obj = new SomeObject(original.obj); // Deep copy of obj
    }
}
```

In the above example:
- `MyClass` has fields `number`, `text`, and `obj` (an instance of `SomeObject`).
- The deep copy constructor ensures that a new `SomeObject` instance is created for `obj`, rather than just copying the reference.

### Key Differences:

- **Shallow Copy**: Copies all fields of an object, including references to nested objects. Changes to nested objects are reflected in all copies sharing those references.
  
- **Deep Copy**: Copies all fields and recursively copies all nested objects, resulting in fully independent copies where changes to nested objects are not reflected in other copies.

### Use Cases:

- **Shallow Copy**: Useful when you want to replicate an object quickly and efficiently but don’t need full independence for nested objects.
  
- **Deep Copy**: Necessary when you need independent copies of all nested objects to maintain separate states.

Understanding these concepts helps in designing and implementing effective copying mechanisms based on the requirements of your application, ensuring proper handling of object references and internal states.