---
notion_page_id: 3f5db6aa-17a8-8156-b980-f47478f01ff9
---
Excellent question! Let's be precise:

### ✅ In **method overriding**, most things **must** be the same — but a **few things can be different**.

---

## 🔍 What MUST be the same in overriding?

|Feature|Rule|
|---|---|
|Method name|✅ Must be the **same**|
|Parameter list|✅ Must be **exactly the same** (same number, order, and types)|
|Return type|✅ Must be the **same** OR **covariant** (a subclass of original)|
|Throws clause|✅ Can be same or subclass of exception thrown|

---

## 🟢 What CAN be different in overriding?

|Feature|Allowed in overriding?|Notes|
|---|---|---|
|**Return type**|✅ If covariant|e.g., `Animal` → `Dog`|
|**Access modifier**|✅ Can increase|e.g., `protected` → `public`|
|**Method body**|✅ YES|This is the main purpose! New behavior.|
|**Annotations**|✅ You can add `@Override` (recommended)||
|**Exception types**|✅ Can throw fewer or narrower checked exceptions||

---

## ❌ What CANNOT be different?

|Feature|Not allowed because...|
|---|---|
|Method name|Must match exactly — otherwise it’s a new method|
|Parameter list|If different, it’s **overloading**, not overriding|
|Return type|Cannot be unrelated (e.g., `String` vs `int`)|
|Access modifier|Cannot be **more restrictive** (e.g., `public` → `private`)|
|Static|Static methods **cannot be overridden** (they are hidden)|
|Final method|Cannot override a `final` method|

---

### 🧪 Example with allowed differences:

```java
class Animal {
    protected Animal getAnimal() throws Exception {
        return new Animal();
    }
}

class Dog extends Animal {
    @Override
    public Dog getAnimal() throws RuntimeException {  // ✅ Covariant return type
        return new Dog();
    }
}
```

---

## ✅ Summary:

|Category|Overriding Rule|
|---|---|
|Same method name|✅ Required|
|Same parameters|✅ Required|
|Same return type|✅ Or covariant allowed|
|Access modifier|✅ Can increase (not reduce)|
|Static/final|❌ Not allowed for overriding|
|Exceptions|✅ Can reduce/narrow the thrown type|
|Method body|✅ Can (and should) be different|

---

Let me know if you'd like a visual chart or a code example that mixes multiple rules (e.g., access + exceptions + covariant types).