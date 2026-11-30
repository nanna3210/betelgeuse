---
notion_page_id: 3f5db6aa-17a8-8112-8b46-ff2f9c9a9f11
---
Great question! Here are **all the ways to avoid N+1 problem** in Spring Boot JPA:

---

## 1. **JOIN FETCH in JPQL** ✅ (Most Common)

```java
@Query("SELECT DISTINCT p FROM Post p LEFT JOIN FETCH p.comments")
List<Post> findAllWithComments();
```

---

## 2. **@EntityGraph** ✅ (Spring Data JPA Feature)

```java
public interface PostRepository extends JpaRepository<Post, Long> {
    
    @EntityGraph(attributePaths = {"comments"})
    List<Post> findAll();
    
    // Or with custom query
    @EntityGraph(attributePaths = {"comments"})
    @Query("SELECT p FROM Post p")
    List<Post> findAllPosts();
}
```

**For multiple relationships:**

```java
@EntityGraph(attributePaths = {"comments", "author", "tags"})
List<Post> findAll();
```

---

## 3. **Named Entity Graph** ✅

Define in Entity:

```java
@Entity
@NamedEntityGraph(
    name = "Post.comments",
    attributeNodes = @NamedAttributeNode("comments")
)
public class Post {
    @OneToMany(mappedBy = "post")
    private List<Comment> comments;
}
```

Use in Repository:

```java
@EntityGraph(value = "Post.comments")
List<Post> findAll();
```

---

## 4. **FetchType.EAGER** ⚠️ (Use Carefully!)

```java
@Entity
public class Post {
    @OneToMany(mappedBy = "post", fetch = FetchType.EAGER)
    private List<Comment> comments;
}
```

**Warning:** This **ALWAYS** loads comments, even when you don't need them!

---

## 5. **Batch Fetching** 📦

Reduce N+1 to smaller batches:

```java
@Entity
public class Post {
    @OneToMany(mappedBy = "post")
    @BatchSize(size = 10) // Fetch 10 at a time
    private List<Comment> comments;
}
```

**Result:** Instead of 100 queries, you get ~10 queries (batches of 10).

In `application.properties`:

```properties
spring.jpa.properties.hibernate.default_batch_fetch_size=10
```

---

## 6. **Subselect Fetching** 🎯

```java
@Entity
public class Post {
    @OneToMany(mappedBy = "post")
    @Fetch(FetchMode.SUBSELECT)
    private List<Comment> comments;
}
```

**What happens:**

```sql
-- Query 1: Get posts
SELECT * FROM post;

-- Query 2: Get ALL comments in one subselect
SELECT * FROM comment WHERE post_id IN (
    SELECT id FROM post
);
```

**Total: 2 queries instead of N+1**

---

## 7. **Hibernate @Fetch(FetchMode.JOIN)** 🔗

```java
@Entity
public class Post {
    @OneToMany(mappedBy = "post")
    @Fetch(FetchMode.JOIN)
    private List<Comment> comments;
}
```

Automatically uses JOIN to fetch.

---

## 8. **Projection with DTO** 📋

Using Spring Data JPA Projections:

```java
public interface PostWithCommentCount {
    Long getId();
    String getTitle();
    Long getCommentCount();
}

@Query("SELECT p.id as id, p.title as title, COUNT(c) as commentCount " +
       "FROM Post p LEFT JOIN p.comments c GROUP BY p.id, p.title")
List<PostWithCommentCount> findAllWithCommentCount();
```

**Only fetches what you need** - most efficient!

---

## 9. **Native Query with JOIN** 🗄️

```java
@Query(value = "SELECT p.*, c.* FROM post p " +
               "LEFT JOIN comment c ON p.id = c.post_id", 
       nativeQuery = true)
List<Post> findAllWithCommentsNative();
```

---

## 10. **Hibernate Statistics** 📊 (For Detection)

Enable in `application.properties`:

```properties
spring.jpa.properties.hibernate.generate_statistics=true
logging.level.org.hibernate.stat=DEBUG
```

You'll see:

```
Query execution count: 11  ⚠️ N+1 detected!
```

---

## Comparison Table:

|Method|Queries|Pros|Cons|
|---|---|---|---|
|**JOIN FETCH**|1|Clean, explicit|Manual for each query|
|**@EntityGraph**|1|Declarative, reusable|Can fetch too much|
|**FetchType.EAGER**|1|Automatic|ALWAYS fetches (bad!)|
|**@BatchSize**|N/batch_size|Reduces queries|Still multiple queries|
|**SUBSELECT**|2|Good for collections|2 queries minimum|
|**Projections**|1|Most efficient|Need DTOs/interfaces|

---

## Best Practices:

1. **Default:** Use `FetchType.LAZY` (default for `@OneToMany`)
2. **When needed:** Use `JOIN FETCH` or `@EntityGraph`
3. **Avoid:** Global `FetchType.EAGER`
4. **Monitor:** Enable Hibernate statistics in development

---

## Quick Example Combining Multiple Approaches:

```java
@Entity
public class Post {
    @OneToMany(mappedBy = "post", fetch = FetchType.LAZY)
    @BatchSize(size = 10) // Fallback batch fetching
    private List<Comment> comments;
    
    @ManyToOne(fetch = FetchType.LAZY)
    private Author author;
}

public interface PostRepository extends JpaRepository<Post, Long> {
    
    // Eager load specific relationships when needed
    @EntityGraph(attributePaths = {"comments", "author"})
    List<Post> findAllWithDetails();
    
    // Or use JOIN FETCH
    @Query("SELECT DISTINCT p FROM Post p " +
           "LEFT JOIN FETCH p.comments " +
           "LEFT JOIN FETCH p.author")
    List<Post> findAllOptimized();
}
```

Now you have **10+ ways** to solve N+1! Choose based on your use case! 🚀