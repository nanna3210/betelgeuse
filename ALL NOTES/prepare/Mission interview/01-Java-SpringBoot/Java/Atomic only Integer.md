---
notion_page_id: 3f5db6aa-17a8-8156-8a4c-f917eb0b4f50
---
Great follow-up! ✅ No — `Atomic` types are **not limited to just integers**. There are **atomic classes for objects, booleans, arrays**, etc.

---

## ✅ Atomic for Integers, Longs, Booleans

Java provides atomic types for primitives:

|Type|Class|
|---|---|
|`int`|`AtomicInteger`|
|`long`|`AtomicLong`|
|`boolean`|`AtomicBoolean`|

---

## ✅ Atomic for Objects

To handle arbitrary **object references**, you use:

### 🔹 `AtomicReference<T>`

```java
AtomicReference<MyObject> ref = new AtomicReference<>(new MyObject());

ref.set(new MyObject());       // set new object
MyObject obj = ref.get();      // get current object
ref.compareAndSet(old, updated); // atomic conditional update
```

It allows you to **atomically update an object** reference — useful in lock-free algorithms.

---

### 🔹 `AtomicStampedReference<T>`

Use this if you're dealing with **concurrent updates and need a version stamp** (e.g., to prevent the **ABA problem**):

```java
AtomicStampedReference<MyObject> stamped = new AtomicStampedReference<>(new MyObject(), 1);
int[] stamp = new int[1];
MyObject current = stamped.get(stamp);
boolean updated = stamped.compareAndSet(current, newObj, stamp[0], stamp[0] + 1);
```

---

### 🔹 `AtomicMarkableReference<T>`

Similar to `Stamped`, but uses a boolean marker instead of a stamp.

---

## ✅ Atomic for Arrays

Java also has atomic arrays:

|Type|Class|
|---|---|
|`int[]`|`AtomicIntegerArray`|
|`long[]`|`AtomicLongArray`|
|`Object[]`|`AtomicReferenceArray<T>`|

Example:

```java
AtomicReferenceArray<String> array = new AtomicReferenceArray<>(10);
array.set(0, "Hello");
System.out.println(array.get(0)); // Hello
```

---

## 🧠 Summary

|Atomic Class|Purpose|
|---|---|
|`AtomicInteger`, `AtomicLong`|Primitive thread-safe counters|
|`AtomicReference<T>`|Atomic object reference handling|
|`AtomicReferenceArray<T>`|Atomic object arrays|
|`AtomicStampedReference<T>`|Object + version (for ABA-safe updates)|
|`AtomicMarkableReference<T>`|Object + boolean marker|

So yes, you can use **atomic operations on objects** too — not just `int`.

Let me know if you want an example using `AtomicReference` with a custom object.