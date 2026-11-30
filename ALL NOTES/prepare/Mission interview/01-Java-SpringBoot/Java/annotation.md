---
notion_page_id: 3f5db6aa-17a8-81e6-a162-d64d249f812b
---
### 🧩 What are **Meta-Annotations** in Java?

**Meta-annotations** are **annotations that apply to other annotations**.  
They define how an annotation behaves — for example, where it can be used, whether it’s inherited, and whether it's available at runtime.

---

### 🧠 Why are meta-annotations useful?

They let you **control the behavior** of custom annotations — like:

- Where it can be placed (class, method, field, etc.)
    
- If it’s available at runtime via reflection
    
- Whether it can be inherited by subclasses
    
- Whether it can be repeated
    

---

### ✅ Common Meta-Annotations:

|Meta-Annotation|Description|
|---|---|
|`@Target`|Specifies **where** the annotation can be used (e.g., methods, fields, classes)|
|`@Retention`|Specifies **how long** the annotation is retained (e.g., only in source code or also at runtime)|
|`@Documented`|Indicates that the annotation should appear in the Javadoc|
|`@Inherited`|Allows the annotation to be **inherited** by subclasses|
|`@Repeatable`|Allows the annotation to be applied **multiple times** to the same element|

---

### 🔧 Example of a custom annotation using meta-annotations:

```java
import java.lang.annotation.*;

@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
@Documented
@Inherited
public @interface MyCustomAnnotation {
    String value();
}
```

---

### ✅ Breakdown of this example:

|Meta-Annotation|Effect|
|---|---|
|`@Target(ElementType.METHOD)`|Can be used only on methods|
|`@Retention(RetentionPolicy.RUNTIME)`|Available at runtime (for reflection)|
|`@Documented`|Will show up in Javadoc|
|`@Inherited`|If a class has this annotation, its subclass inherits it|

---

### 📌 Example usage:

```java
public class Parent {
    @MyCustomAnnotation("Hello")
    public void greet() {}
}

public class Child extends Parent {
    // Inherits the annotation on greet() if using @Inherited
}
```

---

### ✅ Summary

|Meta-Annotation|Purpose|
|---|---|
|`@Target`|Where it can be applied|
|`@Retention`|How long it lasts (SOURCE, CLASS, RUNTIME)|
|`@Documented`|Include in Javadoc|
|`@Inherited`|Inherit by subclasses|
|`@Repeatable`|Apply same annotation multiple times|

Let me know if you want to create a fully working custom annotation using all of these!