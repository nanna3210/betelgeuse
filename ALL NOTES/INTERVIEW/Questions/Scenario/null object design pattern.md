---
notion_page_id: 3f5db6aa-17a8-811e-836b-c31a79183e03
---
Great choice, Nanna 🙌 — the **Null Object Pattern** is one of those underrated design patterns that helps reduce `null` checks and make code cleaner.

Let’s go step by step:

---

## 🔹 1. The Cause (Why this pattern exists?)

In object-oriented systems, it’s very common to encounter `null` references when an object is missing.

For example:

```java
User user = userService.findUserById("123");
if (user != null) {
    System.out.println(user.getName());
} else {
    System.out.println("No user found!");
}
```

Problems here:

1. **Lots of null checks** → clutters code (`if (obj != null)` everywhere).
    
2. **Risk of NullPointerException (NPE)** → if you forget to check.
    
3. **Mixed responsibilities** → client code handles both "real work" and "null handling".
    

---

## 🔹 2. The Problem

Without the Null Object Pattern:

- The client must always remember to check for `null`.
    
- Missing objects become a source of bugs.
    
- Code readability goes down.
    

---

## 🔹 3. The Solution

Introduce a **special object** (a "Null Object") that represents the "absence" of a real object.

Instead of returning `null`, return this Null Object.

- It implements the same interface or extends the same class.
    
- Provides **do-nothing** or **default behavior**.
    
- The client can safely call methods without worrying about NPE.
    

---

## 🔹 4. Implementation Steps

### Step 1: Define an interface

```java
public interface User {
    String getName();
    boolean isNull();
}
```

---

### Step 2: Create the Real Object

```java
public class RealUser implements User {
    private final String name;

    public RealUser(String name) {
        this.name = name;
    }

    @Override
    public String getName() {
        return name;
    }

    @Override
    public boolean isNull() {
        return false;
    }
}
```

---

### Step 3: Create the Null Object

```java
public class NullUser implements User {
    @Override
    public String getName() {
        return "Guest User"; // default behavior
    }

    @Override
    public boolean isNull() {
        return true;
    }
}
```

---

### Step 4: Use a Factory or Service to return objects

```java
import java.util.HashMap;
import java.util.Map;

public class UserFactory {
    private static final Map<String, User> users = new HashMap<>();

    static {
        users.put("101", new RealUser("Alice"));
        users.put("102", new RealUser("Bob"));
    }

    public static User getUser(String id) {
        return users.getOrDefault(id, new NullUser());
    }
}
```

---

### Step 5: Client code (no `null` checks!)

```java
public class NullObjectDemo {
    public static void main(String[] args) {
        User user1 = UserFactory.getUser("101");
        User user2 = UserFactory.getUser("999"); // not found → returns NullUser

        System.out.println("User 1: " + user1.getName());
        System.out.println("User 2: " + user2.getName());
    }
}
```

✅ Output:

```
User 1: Alice
User 2: Guest User
```

---

## 🔹 5. Benefits

- **No NPEs**: Client never sees `null`.
    
- **Cleaner code**: No repetitive `if (obj != null)`.
    
- **Polymorphic behavior**: Null object still behaves like the real object.
    
- **Centralized handling**: All "null cases" logic is in one class (`NullUser`).
    

---

## 🔹 6. When to Use

- When you want to avoid repeated null checks.
    
- When "do nothing" or "default" behavior makes sense.
    
- When you want to follow the **Open/Closed Principle** (add new behavior without modifying existing client code).
    

---

👉 Would you like me to also show you how the **Null Object Pattern combines with Java’s `Optional`** (modern alternative), so you see where each fits?


Got it ✅ — let’s take the **same `Null Object Pattern` example** and adapt it to a **Spring Boot + JPA** application.  
This is a very practical scenario because JPA repositories often return `null` or `Optional.empty()` when entities aren’t found.

---

# 🔹 1. The Cause in Spring Boot

Normally, in a service layer, you’d do something like:

```java
User user = userRepository.findById(id).orElse(null);
if (user != null) {
    return user.getName();
} else {
    return "Guest User";
}
```

Problems:

- You still need `null` checks.
    
- Or you must deal with `Optional` everywhere.
    

---

# 🔹 2. Solution with Null Object Pattern

Instead of returning `null`, we’ll return a **`NullUser` entity**.

---

## Step 1: Define the `User` entity

```java
import jakarta.persistence.Entity;
import jakarta.persistence.Id;

@Entity
public class UserEntity {
    @Id
    private String id;
    private String name;

    public UserEntity() {}

    public UserEntity(String id, String name) {
        this.id = id;
        this.name = name;
    }

    public String getId() {
        return id;
    }

    public String getName() {
        return name;
    }
}
```

---

## Step 2: Define a `User` abstraction

We’ll use an **interface** so both `RealUser` and `NullUser` can share behavior.

```java
public interface User {
    String getId();
    String getName();
    boolean isNull();
}
```

---

## Step 3: Adapt Entity into a `RealUser`

```java
public class RealUser implements User {
    private final UserEntity entity;

    public RealUser(UserEntity entity) {
        this.entity = entity;
    }

    @Override
    public String getId() {
        return entity.getId();
    }

    @Override
    public String getName() {
        return entity.getName();
    }

    @Override
    public boolean isNull() {
        return false;
    }
}
```

---

## Step 4: Create a `NullUser`

```java
public class NullUser implements User {
    @Override
    public String getId() {
        return "N/A";
    }

    @Override
    public String getName() {
        return "Guest User";
    }

    @Override
    public boolean isNull() {
        return true;
    }
}
```

---

## Step 5: Create Repository

```java
import org.springframework.data.jpa.repository.JpaRepository;

public interface UserRepository extends JpaRepository<UserEntity, String> {
}
```

---

## Step 6: Service Layer Using Null Object

```java
import org.springframework.stereotype.Service;

@Service
public class UserService {

    private final UserRepository repository;

    public UserService(UserRepository repository) {
        this.repository = repository;
    }

    public User getUserById(String id) {
        return repository.findById(id)
                .map(RealUser::new)   // wrap entity in RealUser
                .orElse(new NullUser()); // return NullUser if not found
    }
}
```

---

## Step 7: Controller

```java
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class UserController {

    private final UserService service;

    public UserController(UserService service) {
        this.service = service;
    }

    @GetMapping("/users/{id}")
    public String getUserName(@PathVariable String id) {
        User user = service.getUserById(id);
        return user.getName();
    }
}
```

---

# ✅ Example Run

### Database data:

```
UserEntity(id="101", name="Alice")
UserEntity(id="102", name="Bob")
```

### Requests:

- `GET /users/101` → `"Alice"`
    
- `GET /users/999` → `"Guest User"`
    

---

# 🔹 3. Benefits in Spring Boot

- No `null` or `Optional` leaking into controller.
    
- Client (controller) **doesn’t care** whether the user exists or not — it always gets a valid `User`.
    
- Centralized missing-user behavior in `NullUser`.
    

---

👉 Nanna, do you also want me to show you how this **Null Object Pattern compares with just using `Optional` in the service layer** (since Spring Boot + JPA naturally gives you `Optional`)? That way you’ll know when to prefer each.


**** optional vs null object design pattern ****
That’s a really sharp question, Nanna 👍

The short answer is: **`Optional` doesn’t remove the need for the Null Object Pattern — they solve different problems**. Sometimes they overlap, but they are not interchangeable.

Let’s go deeper 👇

---

## 🔹 1. What `Optional` solves

- `Optional<T>` is a **wrapper** that represents the presence or absence of a value.
    
- It makes the contract explicit: “This method may not return a value.”
    

Example in Spring Data JPA:

```java
Optional<UserEntity> findById(String id);
```

Usage:

```java
UserEntity user = repository.findById(id)
                            .orElse(new UserEntity("0", "Guest User"));
```

👉 So `Optional` makes it **clear to the caller** that they need to deal with missing data.

---

## 🔹 2. What the Null Object Pattern solves

- Provides a **default behavior object** that acts like a real object but represents "nothing".
    
- Removes the need for client-side null checks.
    

Example:

```java
User user = repository.findById(id)
                      .map(RealUser::new)
                      .orElse(new NullUser());

System.out.println(user.getName()); // Always safe
```

👉 Here, the **client code doesn’t even know** a “null” case existed. It just works.

---

## 🔹 3. Key Differences

|Feature|`Optional`|Null Object Pattern|
|---|---|---|
|**Purpose**|Signals “maybe there’s no value”|Provides a safe default object|
|**Responsibility**|Caller must handle missing case|Missing case handled inside the object|
|**Nature**|Container / wrapper|Concrete polymorphic object|
|**Style**|Declarative, forces handling|OOP, hides handling|
|**Best Use**|At **boundaries** (e.g., Repository layer)|In **business logic / service layer** where you want polymorphic behavior|

---

## 🔹 4. Do they replace each other?

Not really.

- If you only use `Optional`, **your controller/service must decide what to do when the value is missing**.
    
- If you use Null Object Pattern, you **push that decision into the object itself** → cleaner client code.
    

In fact, they can **work together**:

```java
User user = repository.findById(id)
                      .map(RealUser::new)   // turn into RealUser
                      .orElse(new NullUser()); // use Null Object
```

Here, `Optional` communicates _maybe empty_ at the repo boundary, and the Null Object Pattern gives a safe polymorphic object for the rest of the system.

---

## 🔹 5. Rule of Thumb

- Use **`Optional` in repository/DAO methods** → it’s a clear contract.
    
- Use **Null Object Pattern in service/business logic** → it makes code safer, cleaner, and polymorphic.
    

---

👉 So Optional doesn’t remove the Null Object Pattern — instead, it complements it.  
Think of it like this:

- `Optional` is **informing you of absence**.
    
- Null Object Pattern is **handling absence automatically**.
    

---

Want me to show you a **hybrid example** in Spring Boot where the repository returns `Optional<UserEntity>`, and the service layer converts that into either `RealUser` or `NullUser` for the controller?

---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

