---
notion_page_id: 3f5db6aa-17a8-819a-a6ce-f6c1ff6352f3
---
Perfect — paging and sorting is one of the **most common real‑world requirements** (think: showing posts on a blog, products in an e‑commerce site, or transactions in a banking app). Spring Data JPA makes this very easy because it already provides built‑in support.

---

## 🏗️ Step 1: Repository Setup

Your repository should extend `JpaRepository` (or `PagingAndSortingRepository`):

```java
public interface PostRepository extends JpaRepository<Post, Long> {
    // You can also declare custom methods here
}
```

---

## 📦 Step 2: Paging and Sorting in Service Layer

Spring Data JPA provides two key classes:

- **`Pageable`** → defines page number, size, and sort order.
- **`Page<T>`** → represents a single page of results.

Example:

```java
@Service
public class PostService {

    private final PostRepository postRepository;

    public PostService(PostRepository postRepository) {
        this.postRepository = postRepository;
    }

    public Page<Post> getPosts(int page, int size, String sortBy) {
        Pageable pageable = PageRequest.of(page, size, Sort.by(sortBy).ascending());
        return postRepository.findAll(pageable);
    }
}
```

---

## 📝 Step 3: Using It in Controller

```java
@RestController
@RequestMapping("/posts")
public class PostController {

    private final PostService postService;

    public PostController(PostService postService) {
        this.postService = postService;
    }

    @GetMapping
    public Page<Post> getPosts(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "5") int size,
            @RequestParam(defaultValue = "title") String sortBy) {
        return postService.getPosts(page, size, sortBy);
    }
}
```

👉 Example request:

```
GET /posts?page=0&size=5&sortBy=title
```

---

## 🔎 Step 4: Sorting Variations

You can sort ascending or descending:

```java
Pageable pageable = PageRequest.of(page, size, Sort.by(sortBy).descending());
```

You can sort by multiple fields:

```java
Sort sort = Sort.by("title").ascending().and(Sort.by("id").descending());
Pageable pageable = PageRequest.of(page, size, sort);
```

---

## 📊 Example Output

If you have 20 posts in DB:

- `page=0&size=5` → first 5 posts
- `page=1&size=5` → next 5 posts
- `sortBy=title` → sorted alphabetically by title

The `Page<Post>` object also gives you:

- `getContent()` → list of posts
- `getTotalPages()` → total number of pages
- `getTotalElements()` → total number of records
- `isFirst()`, `isLast()` → flags for navigation

---

## ✅ Key Takeaway

- **Spring Data JPA** makes paging and sorting trivial — just use `Pageable` and `Page<T>`.
- You don’t need to write SQL with `LIMIT` or `ORDER BY` manually.
- This is the **industry standard way** to implement pagination in Spring Boot apps.

---

👉 Would you like me to extend this example to show **custom queries with paging and sorting** (e.g., “find posts by user with pagination”), so you see how it works beyond just `findAll()`?