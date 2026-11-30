---
notion_page_id: 3f5db6aa-17a8-81a1-be69-d23ce63a128a
---
Let’s build a **simple example** so you can see exactly what `@AttributeOverride(name = "shippingAddress.address", …)` is doing.

---

### Step 1: Define an embeddable class

```java
@Embeddable
public class Address {
    private String address;
    private String city;
    private String state;
    private String zipCode;

    // getters and setters
}
```

By default, if you embed this in an entity, JPA will map the fields to columns named `address`, `city`, `state`, `zipCode`.

---

### Step 2: Use it in an entity twice

```java
@Entity
public class OrderHeader {

    @Embedded
    private Address shippingAddress;

    @Embedded
    private Address billToAddress;
}
```

Problem: Both `shippingAddress.address` and `billToAddress.address` would try to map to the same column name `address`. Collision!

---

### Step 3: Override the column names

```java
@Entity
@AttributeOverrides({
    @AttributeOverride(
        name = "shippingAddress.address",
        column = @Column(name = "shipping_address")
    ),
    @AttributeOverride(
        name = "billToAddress.address",
        column = @Column(name = "bill_to_address")
    )
})
public class OrderHeader {
    @Embedded
    private Address shippingAddress;

    @Embedded
    private Address billToAddress;
}
```

---

### Step 4: Database result

Now your `order_header` table will look like:

|id|shipping_address|shipping_city|shipping_state|shipping_zipCode|bill_to_address|bill_to_city|bill_to_state|bill_to_zipCode|
|---|---|---|---|---|---|---|---|---|

Instead of both embedded objects fighting over the same column names.

---

### Plain explanation

`name = "shippingAddress.address"` means:

> “Inside the embedded field `shippingAddress`, override the mapping of its property `address` so that it maps to the column named `shipping_address`.”

---

Would you like me to expand this into a **visual diagram of the entity → embedded object → table columns** so you can literally see how the override changes the mapping?