---
notion_page_id: 3f5db6aa-17a8-81df-bf1b-dea343d444ed
---
```java
package com.food.ordering.system.domain.entity;  
  
import java.util.Objects;  
  
public abstract class BaseEntity<ID> {  
    private ID id;  
    public ID getId ( ) {  
       return id;  
    }  
    public void setId ( ID id ) {  
       this.id = id;  
    }  
    @Override  
    public boolean equals ( Object o ) {  
       if ( o == null || getClass () != o.getClass () )  
          return false;  
       BaseEntity < ? > that = ( BaseEntity < ? > ) o;  
       return Objects.equals ( id , that.id );  
    }  
    @Override  
    public int hashCode ( ) {  
       return Objects.hashCode ( id );  
    }  
}
```

Great point — let’s demystify the **generics** used in your `BaseEntity<ID>` class.

## 🔑 What Generics Mean Here

- `public abstract class BaseEntity<ID>`
    
    - The `<ID>` is a **type parameter**.
        
    - It means: _this class works with any type of identifier you choose_.
        
    - When you extend it, you specify what `ID` actually is (e.g., `Long`, `UUID`, `String`).
        

## 🧩 Example Expansions

### Case 1: Restaurant with `Long` ID

java

```
public class Restaurant extends BaseEntity<Long> {
    private String name;
    private boolean active;
}
```

- Here, `ID` = `Long`.
    
- So `Restaurant` has a `Long id`.
    
- `getId()` returns a `Long`.
    

### Case 2: Payment with `UUID` ID

java

```
public class Payment extends BaseEntity<UUID> {
    private BigDecimal amount;
}
```

- Here, `ID` = `UUID`.
    
- So `Payment` has a `UUID id`.
    
- `getId()` returns a `UUID`.
    

### Case 3: Product with `String` ID

java

```
public class Product extends BaseEntity<String> {
    private String name;
    private Money price;
}
```

- Here, `ID` = `String`.
    
- So `Product` has a `String id`.
    
- `getId()` returns a `String`.
    

## 📊 Why Use Generics?

|Benefit|Explanation|
|---|---|
|**Flexibility**|Different entities can use different ID types without duplicating code.|
|**Type Safety**|Compiler enforces correct ID type (no mixing `Long` vs `UUID`).|
|**Reusability**|One base class works for all entities.|

Exactly — you’ve got it. When you write:

java

```
public class Payment extends BaseEntity<UUID> {
    private BigDecimal amount;
}
```

what happens is:

- `Payment` **inherits** the field `private ID id;` from `BaseEntity<ID>`.
    
- Since you specified `<UUID>` as the type parameter, the compiler replaces `ID` with `UUID`.
    
- So inside `Payment`, there is effectively an **inherited field**:
    

java

```
// inherited from BaseEntity
private UUID id;
```

It’s not “invisible” — it’s just **declared in the parent class** instead of the child. That means `Payment` objects have both:

- `private UUID id;` (from `BaseEntity<UUID>`)
    
- `private BigDecimal amount;` (declared in `Payment`)
    

## 🧩 How It Works in Practice

java

```
Payment p = new Payment();
p.setId(UUID.randomUUID());   // inherited setter from BaseEntity
p.setAmount(new BigDecimal("100.00"));

System.out.println(p.getId()); // returns UUID
System.out.println(p.getAmount()); // returns BigDecimal
```

So yes — the `id` field exists in `Payment`, but it’s **inherited** rather than explicitly declared.

## ✅ Why Generics Help Here

- **Flexibility**: Different entities can choose different ID types (`Long`, `UUID`, `String`).
    
- **Type Safety**: Compiler enforces correct type (you can’t accidentally assign a `String` to a `UUID id`).
    
- **Reusability**: One `BaseEntity` class works for all entities.
    

So in short: 👉 `Payment` has an `id` field of type `UUID` because it inherits it from `BaseEntity<UUID>`. 👉 You don’t see it in the child class, but it’s there thanks to inheritance.

Would you like me to show a **Mermaid class diagram** (Payment inheritance diagram) that expands `BaseEntity<UUID>` into `Payment` so you can visually see the inherited `id` field alongside `amount`?





## 🧠 Equality Clarification

Your `equals()` method checks:

1. **Class type** → `Restaurant` vs `Payment` → must match.
    
2. **ID value** → must be equal.
    

👉 So even if both have `id = 12389`, they are **not equal** because they are different classes.

## ✅ Summary

- `<ID>` is a **placeholder type** that gets replaced when you extend the class.
    
- It makes `BaseEntity` reusable across entities with different ID types.
    
- Equality is scoped to **same class + same ID**, so no cross‑entity confusion.
    

Would you like me to create a **Mermaid diagram showing** `BaseEntity<ID>` **at the top and Restaurant(Long), Payment(UUID), Product(String) extending it** (BaseEntity generics diagram) so you can visually see how generics expand?

Excellent observation — let’s unpack both points:

## 🧩 1. Identity Across Different Entities

In your `BaseEntity<ID>` implementation, equality is based **only on the** `id` **field**. That means:

- If a `Restaurant` has `id = 12389` and a `Payment` has `id = 12389`, then `restaurant.equals(payment)` **would return false**.
    
    - Why? Because your `equals()` method checks both `id` **and** `getClass()`.
        
    - Since `Restaurant.class != Payment.class`, they are not equal.
        

👉 So even if IDs match, entities of different types are **never considered equal**. This is correct in DDD: identity is scoped to the **aggregate root type**. A `Restaurant(12389)` and a `Payment(12389)` are distinct entities in different aggregates.

## 🧩 2. Extending `BaseEntity` and Coupling

You’re right to question whether **inheritance** introduces coupling. Let’s weigh it:

### Pros of Extending `BaseEntity`

- **Consistency**: All entities share the same identity/equality logic.
    
- **Less boilerplate**: No need to re‑implement `equals()` and `hashCode()` everywhere.
    
- **Generic handling**: You can work with `BaseEntity<ID>` collections generically.
    

### Cons / Risks

- **Inheritance coupling**: Every entity is tied to `BaseEntity`. If you change its contract, all subclasses are affected.
    
- **Rigid hierarchy**: Inheritance is less flexible than composition.
    
- **ORM quirks**: Some ORMs (like JPA/Hibernate) may require careful mapping of base classes.
    

## 🧠 Alternative: Composition Instead of Inheritance

Instead of extending `BaseEntity`, you could use a **Value Object for Identity**:

java

```
public record EntityId<T>(UUID value) {}

public class Restaurant {
    private final EntityId<Restaurant> id;
    private String name;
    private boolean active;
}
```

- Here, equality is defined by the `EntityId` value object.
    
- No inheritance needed — entities are independent.
    
- This reduces coupling but requires more boilerplate per entity.
    

## 📊 Trade‑off Summary

|Approach|Pros|Cons|
|---|---|---|
|**Inheritance (**`BaseEntity`**)**|Consistent, less boilerplate|Tight coupling, rigid hierarchy|
|**Composition (Identity VO)**|Flexible, decoupled|More boilerplate, less generic reuse|

✅ In practice:

- For **interview prep and small projects**, `BaseEntity` inheritance is fine.
    
- For **large DDD systems**, many teams prefer **composition with Identity value objects** to avoid tight coupling.
    

Would you like me to sketch a **Mermaid diagram comparing inheritance vs composition for entity identity** (Entity identity diagram) so you can visually see the trade‑off?

