---
notion_page_id: 3f5db6aa-17a8-81bc-8443-c411590d893d
---
Yesss this is the kind of example that makes interviewers nod silently 😌  
Let’s **break a HashSet on purpose** so you _feel_ the problem.

---

# 💣 Broken HashSet Example (Mutable Field in hashCode)

### ❌ Bad Book Class (Mutable `id`)

```java
import java.util.*;

class Book {
    private Long id;
    private String title;

    public Book(Long id, String title) {
        this.id = id;
        this.title = title;
    }

    public void setId(Long id) {   // ⚠️ MUTABLE
        this.id = id;
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Book)) return false;
        Book book = (Book) o;
        return Objects.equals(id, book.id);
    }

    @Override
    public int hashCode() {
        return Objects.hash(id);   // depends on MUTABLE field
    }

    @Override
    public String toString() {
        return "Book{id=" + id + ", title='" + title + "'}";
    }
}
```

---

## 🧪 Test Program

```java
public class Main {
    public static void main(String[] args) {
        Set<Book> books = new HashSet<>();

        Book b1 = new Book(5L, "Spring");
        books.add(b1);

        System.out.println("Set contains b1 before change: " + books.contains(b1));

        // 💥 Change the ID after adding to HashSet
        b1.setId(10L);

        System.out.println("Set contains b1 after change: " + books.contains(b1));
        System.out.println("Trying to remove b1: " + books.remove(b1));
        System.out.println("Set size: " + books.size());
        System.out.println("Set content: " + books);
    }
}
```

---

## 🧨 Output (SHOCKING PART)

```
Set contains b1 before change: true
Set contains b1 after change: false
Trying to remove b1: false
Set size: 1
Set content: [Book{id=10, title='Spring'}]
```

### 🤯 WHAT JUST HAPPENED?

The object is **inside the Set**  
But Java **can’t find it** anymore.

Your HashSet is now logically corrupted.

---

# 🧠 Why This Happens

### Step 1 — Add book with id = 5

```
hashCode = 5
bucket = 5
```

Stored in bucket 5.

---

### Step 2 — Change id to 10

Now:

```
hashCode = 10
```

BUT the object is still sitting in **bucket 5** physically.

---

### Step 3 — HashSet tries to find it

`contains(b1)` does:

```
new hashCode = 10 → look in bucket 10 ❌
```

It never checks bucket 5 again.

So Java says **“not found”** even though it’s there.

---

# 🚨 This Is Why Interviewers Say:

> ❗ Never use mutable fields in equals() and hashCode()

Because:

|If field changes|Result|
|---|---|
|hashCode changes|Object moves logically but not physically|
|bucket mismatch|Collections can't find object|
|Set/Map breaks|Data corruption bug|

---

# 🧊 Why Immutability Fixes This

If `id` is final:

```java
private final Long id;
```

Then:  
✔ hashCode never changes  
✔ bucket never changes  
✔ HashSet stays correct

That’s why **String**, **Integer**, **UUID**, etc., are immutable — they are safe as Map keys.

---

# 🎯 Interview Gold Answer

> Hash-based collections depend on hashCode for storage location.  
> If a field used in equals/hashCode changes after insertion, the object becomes unreachable inside the collection.  
> Therefore, fields used in equality should be immutable.

---

If you want, next I can show the **correct immutable version of Book** that avoids this problem completely.