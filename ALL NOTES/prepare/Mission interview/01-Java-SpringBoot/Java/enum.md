---
notion_page_id: 3f5db6aa-17a8-8111-a60a-d52e90945e4b
---
In Java, an enum cannot extend another enum. This is because enums implicitly extend `java.lang.Enum`, and Java does not support multiple inheritance. This means an enum cannot extend any other class or enum, including other enums. This limitation is enforced by the compiler to ensure type safety and prevent ambiguities that could arise from multiple inheritance 
However, there are ways to extend the functionality of an enum or to associate additional behavior or data with enum constants without directly extending the enum itself. One common approach is to use interfaces or abstract classes that the enum implements. This allows you to define a common set of methods that each enum constant must implement, thus adding behavior to the enum 

For example, if you want to associate additional data or behavior with enum constants, you can define an interface and have the enum implement this interface. Here's a simple example:

```java
public interface Drawable {
    void draw();
}

public enum Color implements Drawable {
    RED, GREEN, BLUE;

    @Override
    public void draw() {
        // Implement drawing logic for each color
    }
}

```