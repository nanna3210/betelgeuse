---
notion_page_id: 3f5db6aa-17a8-81c3-bb7c-c6f87e2a8102
---
`Files.lines()` is used to **read a file line-by-line as a Stream** in Java.

Instead of loading the **entire file into memory**, it **streams the lines lazily**.

This is very important for **large files**.

---

# 1️⃣ What is `Files.lines()`

`Files.lines()` converts a **text file → Stream**

Each **line in the file becomes one element in the stream**.

---

## Method Signature

```java
static Stream<String> lines(Path path) throws IOException
```

### Parameters

|Parameter|Meaning|
|---|---|
|`Path path`|Path of the file|

### Return

```
Stream<String>
```

Each element = **one line of the file**

---

# 2️⃣ Example File

Suppose we have a file:

```
data.txt
```

Content:

```
apple
banana
mango
orange
```

---

# 3️⃣ Basic Example

```java
Path path = Path.of("data.txt");

Files.lines(path)
     .forEach(System.out::println);
```

Output

```
apple
banana
mango
orange
```

---

# 4️⃣ How It Works Internally

Think of the file like this:

```
File
 │
 ▼
apple
banana
mango
orange
```

`Files.lines()` converts it to:

```
Stream
 │
 ▼
["apple","banana","mango","orange"]
```

---

# 5️⃣ Lazy Loading (Important Concept)

Unlike:

```java
Files.readAllLines()
```

which loads **everything into memory**.

`Files.lines()` reads **line by line**.

```
File
 │
 ▼
Read line → process → discard
Read line → process → discard
Read line → process → discard
```

So it is **memory efficient**.

---

# 6️⃣ Example — Filter Lines

Suppose file:

```
apple
banana
mango
orange
avocado
```

Find words starting with **a**.

```java
Files.lines(Path.of("data.txt"))
     .filter(line -> line.startsWith("a"))
     .forEach(System.out::println);
```

Output

```
apple
avocado
```

---

# 7️⃣ Example — Count Lines

```java
long count =
Files.lines(Path.of("data.txt"))
     .count();

System.out.println(count);
```

---

# 8️⃣ Example — Word Count

File:

```
Java Stream API
Stream is powerful
Java is functional
```

```java
long words =
Files.lines(Path.of("data.txt"))
     .flatMap(line -> Arrays.stream(line.split(" ")))
     .count();

System.out.println(words);
```

---

# 9️⃣ Important: Close the Stream

`Files.lines()` opens a **file resource**.

Best practice:

```java
try(Stream<String> lines = Files.lines(Path.of("data.txt"))) {

    lines.forEach(System.out::println);

}
```

Because internally it uses **BufferedReader**.

---

# 🔟 Comparison

|Method|Memory|Return|
|---|---|---|
|`Files.lines()`|Lazy|`Stream<String>`|
|`Files.readAllLines()`|Loads whole file|`List<String>`|

---

# 1️⃣1️⃣ Real World Use Cases

### Log processing

```
server.log
```

```java
Files.lines(Path.of("server.log"))
     .filter(line -> line.contains("ERROR"))
     .forEach(System.out::println);
```

---

### CSV Processing

```
id,name,age
1,nanna,25
2,ravi,30
```

```java
Files.lines(Path.of("data.csv"))
     .skip(1)
     .map(line -> line.split(","))
     .forEach(arr -> System.out.println(arr[1]));
```

---

# 1️⃣2️⃣ Interview Ready Answer

`Files.lines()` is a method in `java.nio.file.Files` that **returns a lazy Stream of lines from a file**.

- Each element of the stream represents **one line in the file**
    
- It is **memory efficient**
    
- It allows **stream operations like filter, map, reduce**
    

---

# 1️⃣3️⃣ Common & Tricky Interview Questions

### ❓ Why is `Files.lines()` better than `readAllLines()`?

Because it **does not load the entire file into memory**.

---

### ❓ What does it return?

```
Stream<String>
```

---

### ❓ Why should we use try-with-resources?

Because it **opens a file stream that must be closed**.

---

# 🚀 Important Stream Creation APIs (You Should Know)

You have now covered:

```
Stream.of()
Stream.generate()
Stream.iterate()
Files.lines()
```

Next important ones:

```
Arrays.stream()
Collection.stream()
IntStream.range()
Pattern.splitAsStream()
```

---

If you want, I can also show you **8 powerful ways to create streams in Java (with real interview problems)** — this will complete your **Stream Creation mastery**.