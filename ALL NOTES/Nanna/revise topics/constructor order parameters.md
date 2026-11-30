---
notion_page_id: 3f5db6aa-17a8-81cf-ae09-c649c3297138
---
Got it — **only about constructor parameter order**, nothing to do with equals/hashCode 👍

---

## 🧠 How Java Assigns Constructor Parameters

Your constructor:

```java
public Book(Long id, String title, String isbn, String publisher)
```

Java matches **by position**, not by variable name.

So this:

```java
new Book(1L, "Spring", "111", "PubA");
```

means:

```
id        = 1L
title     = "Spring"
isbn      = "111"
publisher = "PubA"
```

---

## ❌ If You Change the Order While Calling

```java
new Book(1L, "111", "Spring", "PubA");
```

Java does NOT complain because types still match:

```
id        = 1L
title     = "111"      ❌ wrong meaning
isbn      = "Spring"   ❌ wrong meaning
publisher = "PubA"
```

This is called a **semantic bug** — program runs, but data is wrong.

---

## ⚠️ Why This Is Dangerous

Because:

- Compiler only checks **types**, not meaning
    
- `"Spring"` and `"111"` are both Strings → no error
    
- You may not notice until much later (DB, UI, reports)
    

This is a **very common real-world bug**.

---

## 🧩 How Developers Avoid This Problem

### ✅ 1. Builder Pattern (Best Readability)

```java
Book b = Book.builder()
        .id(1L)
        .title("Spring")
        .isbn("111")
        .publisher("PubA")
        .build();
```

Now order doesn’t matter and code is self-explanatory.

---

### ✅ 2. Setters (Less safe but readable)

```java
Book b = new Book();
b.setId(1L);
b.setTitle("Spring");
b.setIsbn("111");
b.setPublisher("PubA");
```

Clear but object is mutable.

---

### ✅ 3. Static Factory Method (Named Creation)

```java
public static Book createBook(Long id, String title, String isbn, String publisher) {
    return new Book(id, title, isbn, publisher);
}
```

Call:

```java
Book.createBook(1L, "Spring", "111", "PubA");
```

Better than raw constructor but still positional.

---

### ✅ 4. Use Different Types (Advanced Safety)

If ISBN had its own type:

```java
class Isbn { String value; }
```

Then swapping title and isbn would cause a **compile error**.

---

## 🧠 Key Takeaway

> Constructors use positional arguments, so swapping same-typed parameters causes silent data bugs. Use builders or named creation patterns to prevent this.

---

If you want, next I can show how **Lombok @Builder** solves this cleanly in real projects.