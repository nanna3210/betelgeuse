---
notion_page_id: 3f5db6aa-17a8-817c-8538-c2d67ee16a5b
---
Great question! **Why not use `LinkedHashSet<String>` instead of `List<String>`?**  
Let's break it down:

---

## **1️⃣ Why Not Use `LinkedHashSet<>` in JPA?**

JPA **does not support `@OrderColumn` on `Set<>`**, because:

- **`Set<>` has no index in the database** (JPA needs an index for `@OrderColumn`).
    
- **JPA does not guarantee order in a `Set<>`** (even if `LinkedHashSet<>` maintains order in Java).
    

So if you try:

```java
@ElementCollection
@CollectionTable(name = "image", joinColumns = @JoinColumn(name = "student_id"))
@OrderColumn(name = "order_index") // ❌ ERROR: Not supported on Set<>
@Column(name = "file_name")
private Set<String> images = new LinkedHashSet<>();
```

🚨 **This will fail!**

- **Error:** JPA cannot store a `Set<>` with an `@OrderColumn`.
    
- **Solution:** Use `List<>` instead.
    

---

## **2️⃣ Alternative: Store as `List<String>` but Use `LinkedHashSet<>` in Java**

To **get the best of both worlds** (order + uniqueness), we store as a `List<>` but enforce uniqueness using `LinkedHashSet<>` in Java.

### **Updated Code**

```java
@Entity
public class Student {

    @Id
    @GeneratedValue(strategy = GenerationType.AUTO)
    private int id;
    
    private String firstname;
    private String lastname;
    private String email;

    @ElementCollection
    @CollectionTable(name = "image", joinColumns = @JoinColumn(name = "student_id"))
    @OrderColumn(name = "order_index") // ✅ Maintains order
    @Column(name = "file_name")
    private List<String> images = new ArrayList<>();

    // Transient field (not stored in DB) for Java-side uniqueness
    @Transient
    private Set<String> imageSet = new LinkedHashSet<>();

    // Custom method to add unique images while maintaining order
    public void addImage(String image) {
        if (imageSet.add(image)) { // Ensures uniqueness
            images.add(image); // Maintains order
        }
    }

    public List<String> getImages() {
        return images;
    }
}
```

---

## **3️⃣ Why This Works**

✅ **List is persisted** → Works with `@OrderColumn`.  
✅ **LinkedHashSet<> ensures uniqueness at runtime**.  
✅ **No duplicate images saved, but order is maintained**.

Now, when inserting:

```java
Student student = new Student();
student.addImage("image1.jpg");
student.addImage("image2.jpg");
student.addImage("image1.jpg"); // Not added (duplicate)

studentRepository.save(student);
```

The database will store:

```
+----+------------+------------+-------------+
| id | file_name  | student_id | order_index |
+----+------------+------------+-------------+
| 1  | image1.jpg | 1          | 0           |
| 2  | image2.jpg | 1          | 1           |
+----+------------+------------+-------------+
```

🚀 **Ordered & duplicate-free images stored successfully!**

---

## **Final Answer**

🔹 **We cannot use `LinkedHashSet<>` directly** in JPA because `Set<>` doesn't work with `@OrderColumn`.  
🔹 **Instead, we store as `List<>` and enforce uniqueness in Java** with a transient `LinkedHashSet<>`.  
🔹 **This ensures both order & uniqueness.**

🔥 **Best of both worlds!** Let me know if you need further clarification. 🚀