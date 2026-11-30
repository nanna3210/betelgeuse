---
notion_page_id: 3f5db6aa-17a8-81f1-8603-f6ff41a03f57
---
Ah, you're referring to the **Bill Pugh Singleton Pattern** — a clever and efficient way to implement a **thread-safe, lazy-initialized singleton** in Java **without using `synchronized` or `volatile` explicitly**.

---

## ✅ Bill Pugh Singleton Pattern — Explained

This pattern uses a **static inner class** to hold the singleton instance.  
The instance is **only created when the getInstance() method is first called**, thanks to Java's **class loading mechanism**.

---

### 🔧 Code Example

```java
public class DbConnection {

    private String url;

    private DbConnection(String url) {
        this.url = url;
    }

    // Static inner class
    private static class Holder {
        private static final DbConnection INSTANCE = new DbConnection("localhost://3306");
    }

    public static DbConnection getInstance() {
        return Holder.INSTANCE;
    }
}
```

---

## 🔍 How It Works Internally

- The **inner static class (`Holder`)** is **not loaded** until `getInstance()` is called.
    
- When the class is loaded, **Java guarantees thread-safe static initialization**.
    
- So the object is **lazily initialized** and **thread-safe without locks or volatile**.
    

---

## 🧠 Why It’s Awesome

|Feature|Bill Pugh Pattern ✅|
|---|---|
|Lazy Initialization|✅ Yes|
|Thread-Safe|✅ Yes|
|Fast (no `synchronized`)|✅ Yes|
|Easy to Read & Maintain|✅ Yes|
|Uses Java’s Class Loader|✅ Yes|

---

## 🔁 Under the Hood (JVM Class Loading)

- The `Holder` class is loaded **only when first accessed** (`getInstance()` is called).
    
- At that moment, the **JVM creates `INSTANCE` safely and exactly once**.
    
- Other threads accessing `getInstance()` just return the already-created instance.
    

---

## 🔚 Summary

|Pattern|Thread-Safe|Lazy|Uses Locking|Needs `volatile`|
|---|---|---|---|---|
|Double-Checked Locking|✅|✅|✅ (synchronized)|✅|
|`synchronized` Method|✅|✅|✅ (always)|❌|
|**Bill Pugh**|✅|✅|❌ (none)|❌|

---

✅ **Recommendation**:  
Use **Bill Pugh Singleton** in most cases unless you have extreme performance or custom init needs.

Would you like me to add a usage demo or diagram of this flow too?