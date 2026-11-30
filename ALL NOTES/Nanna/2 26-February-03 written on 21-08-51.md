---
notion_page_id: 3f5db6aa-17a8-81d2-a1c1-ce42f15f443d
---
Ahh, you’re talking about **Java’s `"""` triple quotes** 👀
That feature is officially called **Text Blocks**.

---

## 🔹 What is `"""` in Java?

In **Java 15+**, `"""` is used to create **multi-line string literals** called **Text Blocks**.

They make long strings (JSON, SQL, HTML, XML, etc.) **clean, readable, and sane**.

---

## ✅ Basic Example

```java
String message = """
    Hello Nanna 👋
    Welcome to Java Text Blocks.
    No more ugly + and \\n !
    """;

System.out.println(message);
```

📌 Output:

```
Hello Nanna 👋
Welcome to Java Text Blocks.
No more ugly + and \n !
```

---

## ❌ Before (Old Way – painful)

```java
String json = "{\n" +
              "  \"id\": 1,\n" +
              "  \"name\": \"Book\"\n" +
              "}";
```

## ✅ After (Text Block – clean)

```java
String json = """
    {
      "id": 1,
      "name": "Book"
    }
    """;
```

---

## 🔹 Key Rules of Java Text Blocks

### 1️⃣ Starts & ends with `"""`

```java
String s = """
    multi-line text
    """;
```

### 2️⃣ Newline after opening `"""`

This is **mandatory**:

```java
String s = """Hello"""; ❌
```

```java
String s = """
Hello
"""; ✅
```

---

### 3️⃣ Indentation is auto-managed

Java removes **common leading whitespace**.

```java
String text = """
        line1
        line2
        line3
        """;
```

➡ Output:

```
line1
line2
line3
```

---

## 🔹 Escape Sequences (Important!)

| Escape                  | Meaning         |
| ----------------------- | --------------- |
| `\"`                    | double quote    |
| `\n`                    | newline         |
| `\t`                    | tab             |
| `\\`                    | backslash       |
| `\s`                    | space           |
| `\` (line continuation) | removes newline |

### Example – Line Continuation

```java
String sql = """
    SELECT *
    FROM books \
    WHERE author = 'Nanna';
    """;
```

➡ Output is **one line SQL**

---

## 🔹 Real-Time Use Cases (🔥 Interview Favorite)

### ✅ SQL in JPA / JDBC

```java
String query = """
    SELECT b.id, b.title, a.name
    FROM book b
    JOIN author a ON b.author_id = a.id
    WHERE a.name = ?
    """;
```

### ✅ JSON Response

```java
String response = """
    {
      "status": "SUCCESS",
      "message": "Book created"
    }
    """;
```

### ✅ HTML / Email Templates

```java
String html = """
    <html>
      <body>
        <h1>Hello Nanna</h1>
      </body>
    </html>
    """;
```

---

## 🔹 Java Version Support

| Java Version | Status   |
| ------------ | -------- |
| Java 13      | Preview  |
| Java 14      | Preview  |
| **Java 15+** | ✅ Stable |

Since you’re already on **Java 17 / 21**, you’re golden 💎

---

## 🔹 Interview-Ready Answer 🧠

> **Java Text Blocks (`"""`)** were introduced to simplify multi-line string literals.
> They improve readability, reduce escape characters, preserve formatting, and are commonly used for SQL, JSON, XML, and HTML content.

---

## ⚠️ Things to Remember

* Still returns a **String**
* Not mutable (same as normal String)
* Whitespace matters at the end of lines
* Cannot start content on the same line as opening `"""`

---

If you want next:

* 🔥 **Text Blocks vs StringBuilder**
* 🔥 **Text Blocks + JPA native queries**
* 🔥 **How JVM stores text blocks**
* 🔥 **Edge cases in indentation**

Just say the word 😄
