---
notion_page_id: 3f5db6aa-17a8-81ff-8205-f26ec8292b58
---
# Abstract Class vs Interface

## What is an abstract class?

An abstract class is a partially implemented base class.

- It can have abstract methods (without body).
- It can have concrete methods (with body).
- It can keep state using instance fields.
- It can define constructors.
- A class extends only one abstract class.

## What is an interface?

An interface is a contract for behavior.

- It defines method contracts.
- It can have default and static methods.
- It does not hold per-instance mutable state like a base entity class should.
- A class can implement multiple interfaces.

## Why choose abstract class in enterprise code?

Choose abstract class when you need shared state + reusable base behavior.

Common examples:
- `BaseEntity` with `id`, `createdAt`, `updatedAt`
- shared validation helpers in a template flow

## Why choose interface in enterprise code?

Choose interface when you need capability contracts and multiple inheritance of type.

Common examples:
- `Auditable`
- `Retryable`
- `PaymentProcessor`

## Why not interface in some cases?

If you need constructor logic, shared mutable state, or protected helper methods, interface is not the right primary abstraction.

## Object creation rule

You cannot directly instantiate abstract classes or interfaces.

Examples:

```java
abstract class Animal {
    abstract void sound();
}

class Dog extends Animal {
    @Override
    void sound() { System.out.println("bark"); }
}

Animal a = new Dog(); // valid
```

```java
interface Notifier {
    void send(String msg);
}

class EmailNotifier implements Notifier {
    public void send(String msg) { System.out.println(msg); }
}

Notifier n = new EmailNotifier(); // valid
```

## Decision checklist

- Need shared state? -> abstract class
- Need only contract? -> interface
- Need multiple types on one class? -> interface
- Need base constructor/setup? -> abstract class
