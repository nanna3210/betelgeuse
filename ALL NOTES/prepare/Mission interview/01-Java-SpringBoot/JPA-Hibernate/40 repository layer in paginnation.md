---
notion_page_id: 3f5db6aa-17a8-81fd-b81a-d71908b298a3
---
Great follow‑up 👍 — let’s zoom in on the **repository layer** when you’re implementing paging and sorting with **Spring Data JPA**.

---

## 🏛️ Repository Layer in Spring Data JPA

When you extend `JpaRepository`, you automatically inherit methods that support **paging and sorting**. You don’t need to write them yourself — Spring generates them.

### Example Repository

```java
import com.example.blog.entity.Post;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.repository.PagingAndSortingRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

public interface PostRepository extends JpaRepository<Post, Long> {

    // Custom query with paging
    @Query("SELECT p FROM Post p WHERE p.title LIKE %:keyword%")
    Page<Post> findByTitleContaining(String keyword, Pageable pageable);
}
```

---

## 📦 What You Get Out of the Box

From `JpaRepository` (which extends `PagingAndSortingRepository`), you already have:

- `Page<T> findAll(Pageable pageable)` → fetch all entities with paging/sorting.
- `Iterable<T> findAll(Sort sort)` → fetch all entities with sorting only.
- `Optional<T> findById(ID id)` → fetch single entity.
- `List<T> findAll()` → fetch all entities (no paging).

---

## 📝 How It’s Used

In the **service layer** or **controller**, you pass a `Pageable` object:

```java
Pageable pageable = PageRequest.of(page, size, Sort.by("title").ascending());
Page<Post> posts = postRepository.findAll(pageable);
```

Or with a custom query:

```java
Page<Post> posts = postRepository.findByTitleContaining("Spring", pageable);
```

---

## 📊 Flow Recap

1. **Repository layer** → defines methods (inherited or custom with `@Query`).
2. **Service layer** → builds `Pageable` and calls repository.
3. **Controller layer** → exposes API endpoint, returns `Page<Post>` or DTOs.

---

## ✅ Key Takeaway

- In the **repository layer**, you don’t implement paging/sorting logic yourself.
- You just extend `JpaRepository` and optionally add custom methods with `Page<T>` return type and `Pageable` parameter.
- Spring Data JPA does the heavy lifting — generating SQL with `LIMIT`, `OFFSET`, and `ORDER BY` under the hood.

---

👉 Would you like me to show you a **full working example** (entity + repository + service + controller) where we expose a REST API `/posts?page=0&size=5&sort=title` and return paginated JSON results? That’s the typical industry pattern.