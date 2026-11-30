---
notion_page_id: 3f5db6aa-17a8-8105-b48c-fc4c3b59f961
---
You're absolutely right! Let me simplify.

---

## First-Level Cache - Simple Example

**What is it?** First-level cache is like a **temporary notebook** that Hibernate keeps during one transaction. If you ask for the same thing twice, Hibernate checks its notebook first instead of going to the database again.

---

### Simple Test:

```java
@RestController
@RequestMapping("/api/cache")
public class CacheTestController {

    @Autowired
    private PostRepository postRepository;

    @GetMapping("/test")
    @Transactional
    public String testCache() {
        
        // Get any post from database
        Post firstPost = postRepository.findAll().get(0);
        Long postId = firstPost.getId();
        
        System.out.println("\n=== First-Level Cache Demo ===");
        
        // Fetch same post 3 times
        System.out.println("Fetching post 1st time...");
        Post post1 = postRepository.findById(postId).orElse(null);
        
        System.out.println("Fetching post 2nd time...");
        Post post2 = postRepository.findById(postId).orElse(null);
        
        System.out.println("Fetching post 3rd time...");
        Post post3 = postRepository.findById(postId).orElse(null);
        
        System.out.println("=== End Demo ===\n");
        
        return "Check console! You'll see only 1 SQL query even though we fetched 3 times. " +
               "That's first-level cache working!";
    }
}
```

---

### What You'll See in Console:

```
=== First-Level Cache Demo ===
Fetching post 1st time...
Hibernate: 
    select
        p1_0.id,
        p1_0.content,
        p1_0.title 
    from
        post p1_0 
    where
        p1_0.id=?

Fetching post 2nd time...
(No SQL query - used cache!)

Fetching post 3rd time...
(No SQL query - used cache!)

=== End Demo ===
```

**That's it!** Only 1 database query for 3 fetches. The 2nd and 3rd time, Hibernate used the cache. ✅

---

### Key Points:

1. **First-level cache is automatic** - you don't need to configure anything
2. **Works within one `@Transactional` method** - cache is cleared when transaction ends
3. **Saves database trips** - if you fetch the same entity multiple times in one transaction

---

**There are other interesting things about first-level cache like:**

- How it tracks changes to entities (dirty checking)
- Identity map behavior
- Cache scope across different transactions

**Would you like to explore these other aspects?** 🤔