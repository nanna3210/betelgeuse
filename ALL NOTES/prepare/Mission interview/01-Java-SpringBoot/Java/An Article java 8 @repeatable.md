---
notion_page_id: 3f5db6aa-17a8-814b-b403-c2d9d026a866
---
Alright, Nanna, let’s break down this article about Java’s @Repeatable annotation in the simplest way possible, step by step, like we’re chatting over a cup of tea. No stress, just clear and easy explanations!

---

What’s the Big Idea?In Java, annotations are like little tags or labels you can put on your code (like on a class or method) to give extra info or instructions. For example, you might tag a class with something like @Role("ADMIN") to say it has an "ADMIN" role.Problem: Before Java 8, you couldn’t use the same annotation more than once on the same thing. So, this would fail:
```java
@Role("ADMIN")
@Role("USER")
class Person {}
```

You’d get an error because Java didn’t allow repeating the same annotation.Solution: Java 8 introduced @Repeatable, which lets you use the same annotation multiple times on the same class, method, or whatever. It’s like saying, “Hey, Java, it’s okay to have multiple @Role tags!”


How Does @Repeatable Work?To make an annotation repeatable, you need two annotations:

1. The main annotation (like @Role) that you want to repeat.
2. A container annotation (like @Roles) that Java uses to group all the repeated annotations together behind the scenes.

Let’s walk through the steps to make this happen, super simple.

Step 1: Create the Main Annotation (@Role)You start by creating the annotation you want to repeat. Let’s call it @Role. Here’s how it looks:


```java
import java.lang.annotation.*;

@Repeatable(Roles.class)  // This says: "I can be repeated, and @Roles will hold the repeats"
@Retention(RetentionPolicy.RUNTIME)  // Keeps the annotation available at runtime
@Target(ElementType.TYPE)  // Says this can be used on classes
public @interface Role {
    String value();  // The value, like "ADMIN" or "USER"
}
```


- @Repeatable(Roles.class): This is the magic line! It tells Java that @Role can be used multiple times, and all the repeated @Role annotations will be stored in a container called @Roles.
- @Retention(RetentionPolicy.RUNTIME): This means the annotation sticks around when the program runs, so you can read it later (e.g., using reflection).
- @Target(ElementType.TYPE): This says @Role can be used on classes (you could change this to methods or other things if needed).
- String value(): This is the data the annotation holds, like "ADMIN" or "USER".
Step 2: Create the Container Annotation (@Roles)Java needs a way to bundle up all the repeated @Role annotations. That’s where the container annotation, @Roles, comes in. It’s like a box that holds all the @Role annotations in an array.Here’s how you make it:

```java
import java.lang.annotation.*;

@Retention(RetentionPolicy.RUNTIME)  // Same as @Role, so it’s available at runtime
@Target(ElementType.TYPE)  // Same as @Role, used on classes
public @interface Roles {
    Role[] value();  // This holds an array of @Role annotations
}
```

- Role[] value(): This is the key part. It says @Roles can store multiple @Role annotations in an array.
- The rest (@Retention and @Target) is just to make sure it behaves the same as @Role.

---

Step 3: Use the AnnotationNow you can use @Role multiple times on a class, like this:

```java
@Role("ADMIN")
@Role("USER")
class Person {}
```

Before Java 8, this would’ve caused an error. But with @Repeatable, Java is cool with it! Behind the scenes, Java groups those @Role annotations into the @Roles container, like this:

```java
@Roles({@Role("ADMIN"), @Role("USER")})
class Person {}
```

You don’t write the @Roles part yourself—Java does it automatically.

Step 4: Read the Annotations (Using Reflection)If you want to check what roles a class has, you can use Java’s reflection to read the annotations. Here’s a simple program to do that:
```java
public class Main {
    public static void main(String[] args) {
        Role[] roles = Person.class.getAnnotationsByType(Role.class);
        for (Role role : roles) {
            System.out.println(role.value());
        }
    }
}
```

What’s happening here?

- Person.class.getAnnotationsByType(Role.class): This grabs all the @Role annotations on the Person class.
- It returns an array of @Role annotations.
- We loop through the array and print each role’s value.

Output:
```*
ADMIN
USER
```

This shows that the Person class has both the "ADMIN" and "USER" roles.

---

Why Do We Need Two Annotations?You might be wondering, “Why the extra @Roles annotation? Why not just repeat @Role and call it a day?”Here’s the deal: Java’s annotation system wasn’t originally designed to handle repeats. To make repeating possible without breaking older Java code, they came up with the container idea. The @Roles annotation acts like a bucket that holds all the repeated @Role annotations in an array. Java uses this bucket behind the scenes to keep things organized.So, when you write:

```java
@Role("ADMIN")
@Role("USER")
class Person {}
```

Java secretly treats it like:

```java
@Roles({@Role("ADMIN"), @Role("USER")})
class Person {}
```

But you don’t have to worry about writing @Roles—Java handles that for you.

---

Summary in Super Simple TermsHere’s the whole thing boiled down:

1. Make your annotation (e.g., @Role) that you want to repeat.
2. Make a container annotation (e.g., @Roles) to hold multiple @Role annotations.
3. Add @Repeatable(Roles.class) to @Role to tell Java it’s repeatable.
4. Use @Role as many times as you want on a class or method.
5. Read the annotations using reflection to see what values they have.

It’s like sticking multiple Post-it notes (the @Role annotations) on a class, and Java puts them in a folder (the @Roles container) to keep them tidy.

---

Why Is This Useful?Imagine you’re building a system where a user can have multiple roles, like “ADMIN” and “USER”. With @Repeatable, you can tag a class or method with multiple roles in a clean way, and your program can read those roles later to decide what the user can do. It’s super handy for things like security, configuration, or organizing your code.3
