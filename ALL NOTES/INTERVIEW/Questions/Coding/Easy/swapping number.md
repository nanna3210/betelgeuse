---
notion_page_id: 3f5db6aa-17a8-816d-994f-f999ff53fbad
---
Here are **several ways to swap two numbers in Java WITHOUT using a third variable**:

---

## ✅ Method 1: Using Addition & Subtraction

```java
int a = 10;
int b = 20;

a = a + b; // a = 30
b = a - b; // b = 10
a = a - b; // a = 20

System.out.println("a = " + a + ", b = " + b);
```

---

## ✅ Method 2: Using Multiplication & Division

> ⚠️ Avoid this if one of the numbers can be zero (division by zero).

```java
int a = 10;
int b = 20;

a = a * b; // a = 200
b = a / b; // b = 10
a = a / b; // a = 20

System.out.println("a = " + a + ", b = " + b);
```

---

## ✅ Method 3: Using XOR (Bitwise Operator)

> Best for performance and works even with large values.

```java
int a = 10;
int b = 20;

a = a ^ b;
b = a ^ b;
a = a ^ b;

System.out.println("a = " + a + ", b = " + b);
```

---

## ✅ Method 4: Using Single-Line Swap (Java trick with arithmetic)

```java
int a = 10;
int b = 20;

b = a + b - (a = b);

System.out.println("a = " + a + ", b = " + b);
```

---

### Output for all methods:

```
a = 20, b = 10
```

---

### ✅ Which is Best?

|Method|Pros|Cons|
|---|---|---|
|Addition/Subtraction|Simple, readable|Risk of overflow with large numbers|
|Multiplication/Division|Works, but rarely used|Can't use if a or b = 0|
|XOR|No overflow, no special condition|Less readable for beginners|
|One-liner|Shortest|Not readable; avoid in real projects|

---

If you want, I can also explain how XOR swap works step-by-step. 😊
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

