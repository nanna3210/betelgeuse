---
notion_page_id: 3f5db6aa-17a8-81b4-86fa-f72c97ec276b
---
Great question, Nanna! You're thinking deeply about Java I/O, and that's awesome. Let's break it down:

---

## ❓ Your question:

> What is wrong with using try-with-resources like this:

```java
try (FileWriter fileWriter = new FileWriter("nanna.txt")) {
    BufferedWriter writer = new BufferedWriter(fileWriter);
    writer.write("Hello Nanna");
}
```

---

## ✅ Technically: It **compiles and runs**, and the file will contain the text.

But there's **one problem**: `BufferedWriter` is **not closed** because it's **not in the try-with-resources** block.

---

### ❗ Why is this a problem?

- `BufferedWriter` **buffers data in memory**.
    
- If you don’t call `.close()` or `.flush()`, the **buffered data may not be written to the file**.
    
- In your example, **Java may flush it automatically at program end**, but this is **not guaranteed**, especially in more complex apps or web servers.
    

---

## ✅ Correct Way (Put both in try-with-resources):

```java
try (
    FileWriter fileWriter = new FileWriter("nanna.txt");
    BufferedWriter writer = new BufferedWriter(fileWriter)
) {
    writer.write("Hello Nanna");
}
```

Now:

- Both `fileWriter` and `writer` are **auto-closed**.
    
- Data is guaranteed to be written.
    
- Cleaner and safer.
    

---

## 🧠 Bonus Tip: Even simpler

```java
try (BufferedWriter writer = new BufferedWriter(new FileWriter("nanna.txt"))) {
    writer.write("Hello Nanna");
}
```

- This is the most common way: **one resource**, automatically closes both.
    
- Since `BufferedWriter` wraps `FileWriter`, closing the outer `BufferedWriter` also closes the inner `FileWriter`.
    

---

## ✅ TL;DR Summary

|Pattern|Safe?|Why|
|---|---|---|
|`try (FileWriter)` and manual `BufferedWriter`|❌|`BufferedWriter` not closed|
|`try (FileWriter; BufferedWriter)`|✅|Both closed correctly|
|`try (BufferedWriter(new FileWriter))`|✅✅|Simplest, cleanest, safe|

---

Let me know if you’d like to explore `PrintWriter`, file appending, or `Files.write()` too!