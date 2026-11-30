---
notion_page_id: 3f5db6aa-17a8-818e-ba4b-c01a2f468b5b
---
**Perfect!** 🎉 You're seeing the **N+1 problem in action!**

## What You're Seeing:

```
1 query:  SELECT all posts
+
10 queries: SELECT comments for post_id=1
            SELECT comments for post_id=2
            SELECT comments for post_id=3
            ...
            SELECT comments for post_id=10
─────────────────────────────────────────
= 11 queries total (1 + 10 = N+1 Problem!)
```

This means you're calling the **BAD endpoint** that doesn't use JOIN FETCH.

## Now Let's Fix It!

### Step 1: Make sure you have this in your Repository:

```java
public interface PostRepository extends JpaRepository<Post, Long> {
    
    @Query("SELECT DISTINCT p FROM Post p LEFT JOIN FETCH p.comments")
    List<Post> findAllWithComments();
}
```

### Step 2: Create the GOOD endpoint:

```java
@RestController
@RequestMapping("/api")
public class BlogController {

    @Autowired
    private PostRepository postRepository;

    // BAD: N+1 Problem (what you just saw) ❌
    @GetMapping("/posts-bad")
    public List<Post> getPostsBad() {
        return postRepository.findAll(); // 11 queries!
    }

    // GOOD: Optimized with JOIN FETCH ✅
    @GetMapping("/posts-good")
    public List<Post> getPostsGood() {
        return postRepository.findAllWithComments(); // Only 1 query!
    }
}
```

### Step 3: Now test the GOOD endpoint:

```
http://localhost:8080/api/posts-good
```

### You should see ONLY 1 query:

```sql
Hibernate: 
    select
        DISTINCT p1_0.id,
        c1_0.post_id,
        c1_0.id,
        c1_0.text,
        p1_0.content,
        p1_0.title 
    from
        post p1_0 
    left join
        comment c1_0 
            on p1_0.id=c1_0.post_id
```

## Side-by-Side Comparison:

|Endpoint|Queries|Performance|
|---|---|---|
|`/posts-bad`|**11 queries** (1 + 10)|❌ Slow (N+1 Problem)|
|`/posts-good`|**1 query** (with JOIN)|✅ Fast (Optimized)|

## The Magic is in the Query:

```java
// Without JOIN FETCH (BAD)
List<Post> posts = postRepository.findAll();
// Hibernate loads posts first, then lazily loads comments one by one

// With JOIN FETCH (GOOD)
@Query("SELECT DISTINCT p FROM Post p LEFT JOIN FETCH p.comments")
List<Post> findAllWithComments();
// Hibernate loads posts AND comments together in ONE query
```

Now call both endpoints and **compare the console logs**! You'll see the huge difference! 🚀