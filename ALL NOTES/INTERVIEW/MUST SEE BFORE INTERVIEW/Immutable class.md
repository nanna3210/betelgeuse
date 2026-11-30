---
notion_page_id: 3f5db6aa-17a8-811c-b3c2-caf19853737b
---
# Immutable Class with Mutable Reference Object (Address)

# Step 1: Base Classes

## Mutable Address Class

```java
public class Address {

    private String state;
    private String city;

    public Address(String state, String city) {
        this.state = state;
        this.city = city;
    }

    public String getState() {
        return state;
    }

    public String getCity() {
        return city;
    }

    public void setState(String state) {
        this.state = state;
    }

    public void setCity(String city) {
        this.city = city;
    }

    @Override
    public String toString() {
        return "Address{" +
                "state='" + state + '\'' +
                ", city='" + city + '\'' +
                '}';
    }
}
```

---

## Employee Version 1 (No Protection)

```java
public final class Employee {

    private final int id;
    private final String name;
    private final Address address;

    public Employee(
            int id,
            String name,
            Address address) {

        this.id = id;
        this.name = name;
        this.address = address;
    }

    public Address getAddress() {
        return address;
    }
}
```

This looks immutable.

Actually it is NOT.

---

# Step 2: Possible Attacks

There are only TWO attack paths.

```text
Attack #1

Outside Object
      |
      v
Constructor
      |
      v
Employee
```

```text
Attack #2

Employee
    |
 Getter
    |
    v
Outside World
```

---

# Attack #1 : Constructor Attack

## Code

```java
Address address1 =
        new Address("ODISHA","BBSR");

Employee nanna =
        new Employee(
                1,
                "Nanna",
                address1
        );
```

---

## Memory

```text
address1 ----------------+
                         |
                         |
                         v
                   +----------------+
                   | ODISHA | BBSR  |
                   +----------------+
                         ^
                         |
Employee.address --------+
```

One Address object.

Two references.

---

## Attack

```java
address1.setCity("DELHI");
```

---

## Memory After Attack

```text
address1 ----------------+
                         |
                         |
                         v
                   +----------------+
                   | DELHI | BBSR   |
                   +----------------+
                         ^
                         |
Employee.address --------+
```

Employee changed.

Immutable class broken.

---

# Attack #2 : Getter Attack

## Code

```java
Address address =
        nanna.getAddress();

address.setCity("MUMBAI");
```

---

## Memory

```text
address -----------------+
                         |
                         |
                         v
                   +----------------+
                   | ODISHA | BBSR  |
                   +----------------+
                         ^
                         |
Employee.address --------+
```

Again one Address object.

Two references.

---

## After Attack

```text
address -----------------+
                         |
                         |
                         v
                   +----------------+
                   | MUMBAI | BBSR  |
                   +----------------+
                         ^
                         |
Employee.address --------+
```

Employee changed.

Immutable class broken.

---

# Step 3: Constructor Protection Only

Constructor creates defensive copy.

Getter is still unsafe.

```java
public Employee(
        int id,
        String name,
        Address address) {

    this.id = id;
    this.name = name;

    this.address =
            new Address(
                    address.getState(),
                    address.getCity()
            );
}

public Address getAddress() {
    return address;
}
```

---

# What Does Constructor Protection Solve?

## Memory

```text
address1
   |
   v
+----------------+
| ODISHA | BBSR  |
+----------------+

Employee.address
   |
   v
+----------------+
| ODISHA | BBSR  |
+----------------+
```

Two different objects.

---

## Attack Using Original Object

```java
address1.setCity("DELHI");
```

Result:

```text
address1
   |
   v
+----------------+
| DELHI | BBSR   |
+----------------+

Employee.address
   |
   v
+----------------+
| ODISHA | BBSR  |
+----------------+
```

Employee is SAFE.

---

## Can Getter Attack Still Break It?

YES.

```java
Address a =
        nanna.getAddress();

a.setCity("MUMBAI");
```

Memory:

```text
a ----------------------+
                        |
                        |
                        v
                  +----------------+
                  | MUMBAI | BBSR  |
                  +----------------+
                        ^
                        |
Employee.address -------+
```

Employee changed.

Still vulnerable.

---

# Constructor Protection Summary

Protects:

```text
Outside ---> Employee
```

Does NOT protect:

```text
Employee ---> Outside
```

---

# Step 4: Getter Protection Only

Constructor is unsafe.

Getter returns copy.

```java
public Employee(
        int id,
        String name,
        Address address) {

    this.address = address;
}

public Address getAddress() {

    return new Address(
            address.getState(),
            address.getCity()
    );
}
```

---

# What Does Getter Protection Solve?

## Getter Attack

```java
Address a =
        nanna.getAddress();

a.setCity("DELHI");
```

Memory:

```text
Employee.address
      |
      v
+----------------+
| ODISHA | BBSR  |
+----------------+

a
 |
 v
+----------------+
| DELHI | BBSR   |
+----------------+
```

Employee safe.

---

## Can Constructor Attack Still Break It?

YES.

```java
Address address1 =
        new Address("ODISHA","BBSR");

Employee nanna =
        new Employee(
                1,
                "Nanna",
                address1
        );

address1.setCity("DELHI");
```

Memory:

```text
address1 ----------------+
                         |
                         |
                         v
                   +----------------+
                   | DELHI | BBSR   |
                   +----------------+
                         ^
                         |
Employee.address --------+
```

Employee changed.

Still vulnerable.

---

# Getter Protection Summary

Protects:

```text
Employee ---> Outside
```

Does NOT protect:

```text
Outside ---> Employee
```

---

# Step 5: Ultimate Protection

Constructor Copy + Getter Copy

```java
public final class Employee {

    private final int id;
    private final String name;
    private final Address address;

    public Employee(
            int id,
            String name,
            Address address) {

        this.id = id;
        this.name = name;

        this.address =
                new Address(
                        address.getState(),
                        address.getCity()
                );
    }

    public Address getAddress() {

        return new Address(
                address.getState(),
                address.getCity()
        );
    }
}
```

---

# Memory Diagram

```text
Original Address
       |
       v
+----------------+
| ODISHA | BBSR  |
+----------------+


Employee.address
       |
       v
+----------------+
| ODISHA | BBSR  |
+----------------+
```

Different objects.

---

Getter:

```java
Address a =
        nanna.getAddress();
```

creates:

```text
Employee.address
       |
       v
+----------------+
| ODISHA | BBSR  |
+----------------+


Returned Copy
       |
       v
+----------------+
| ODISHA | BBSR  |
+----------------+
```

Different objects.

---

Now BOTH attacks fail.

```java
address1.setCity("DELHI");
```

No effect.

```java
a.setCity("MUMBAI");
```

No effect.

Employee remains unchanged.

---

# Golden Rule (Interview)

Constructor Defensive Copy

```text
Protects data coming IN
```

Getter Defensive Copy

```text
Protects data going OUT
```

True immutability requires BOTH.