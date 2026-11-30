---
notion_page_id: 3f5db6aa-17a8-81b9-bbea-e340fe5e22c3
---
Absolutely! Here’s a list of the **most common `RuntimeException` types** (unchecked exceptions) that Java developers frequently encounter in day-to-day coding.

---

## ✅ Common `RuntimeException`s in Java

|Exception Name|When It Happens|
|---|---|
|**`NullPointerException`**|Accessing methods or fields on a `null` object|
|**`ArrayIndexOutOfBoundsException`**|Accessing an invalid index in an array|
|**`StringIndexOutOfBoundsException`**|Invalid index when operating on a `String`|
|**`ArithmeticException`**|Arithmetic errors (e.g., division by zero)|
|**`ClassCastException`**|Invalid type casting at runtime|
|**`IllegalArgumentException`**|Method receives an argument that is inappropriate|
|**`NumberFormatException`**|Trying to convert a string to a number but the format is invalid|
|**`IllegalStateException`**|Method is called at an inappropriate time or state|
|**`UnsupportedOperationException`**|When an unsupported operation is performed (often in unmodifiable collections)|
|**`ConcurrentModificationException`**|Modifying a collection while iterating through it (e.g., in `for-each`)|
|**`IndexOutOfBoundsException`**|Superclass of both `ArrayIndexOutOfBoundsException` and `StringIndexOutOfBoundsException`|

---

## 🧪 Examples:

### 🔹 `NullPointerException`

```java
String s = null;
System.out.println(s.length());  // ❌ NPE
```

### 🔹 `ArrayIndexOutOfBoundsException`

```java
int[] arr = {1, 2, 3};
System.out.println(arr[5]);  // ❌ Invalid index
```

### 🔹 `NumberFormatException`

```java
int x = Integer.parseInt("abc");  // ❌ Cannot convert to number
```

### 🔹 `ClassCastException`

```java
Object obj = "Hello";
Integer num = (Integer) obj;  // ❌ Invalid cast
```

### 🔹 `IllegalArgumentException`

```java
Thread.sleep(-100);  // ❌ Negative delay not allowed
```

---

## 🧠 Reminder:

All of these are **unchecked exceptions**, meaning:

- You are **not required** to catch or declare them
    
- But you **should handle them** properly to write robust code
    

---

Let me know if you want code examples for all of these or a comparison chart with checked exceptions!