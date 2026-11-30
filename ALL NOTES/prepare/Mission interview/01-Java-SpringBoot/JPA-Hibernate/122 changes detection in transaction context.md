---
notion_page_id: 3f5db6aa-17a8-81c3-988b-ee770500b054
---
## How First-Level Cache Tracks Changes (Dirty Checking)

**Simple explanation:** When you fetch an entity, Hibernate takes a **"snapshot"** of its values. When the transaction ends, Hibernate compares the current entity with the snapshot. If anything changed, Hibernate automatically runs an UPDATE query.

---

### Simple Example:

```java
@RestController
@RequestMapping("/api/cache")
public class CacheTestController {

    @Autowired
    private PostRepository postRepository;

    @GetMapping("/dirty-checking")
    @Transactional
    public String testDirtyChecking() {
        
        // 1. Fetch a post from database
        Post post = postRepository.findAll().get(0);
        System.out.println("Original title: " + post.getTitle());
        
        // 2. Modify the entity (just change in memory)
        post.setTitle("Modified Title - No save() called!");
        System.out.println("Modified title: " + post.getTitle());
        
        // 3. No need to call postRepository.save(post)!
        // Hibernate will automatically detect the change and UPDATE the database
        // when this method ends (transaction commit)
        
        return "Changed the title WITHOUT calling save()! " +
               "Check console - Hibernate will run UPDATE automatically!";
    }
}
```

---

### What You'll See in Console:

```
Hibernate: 
    select
        p1_0.id,
        p1_0.content,
        p1_0.title 
    from
        post p1_0

Original title: Java Basics
Modified title: Modified Title - No save() called!

Hibernate: 
    update
        post 
    set
        content=?,
        title=? 
    where
        id=?
```

**Magic!** 🎩✨

- You **didn't call `save()`**
- But Hibernate **automatically ran UPDATE**
- This is called **"Dirty Checking"**

---

### How It Works Behind the Scenes:

```
1. Fetch Post
   ┌──────────────────┐
   │ Post (id=1)      │
   │ title="Java..."  │ ← Hibernate takes SNAPSHOT
   └──────────────────┘

2. You modify in code
   ┌──────────────────┐
   │ Post (id=1)      │
   │ title="Modified" │ ← Changed in memory
   └──────────────────┘

3. Transaction ends
   Hibernate compares:
   - Snapshot: "Java..."
   - Current:  "Modified"
   - Different! → Run UPDATE query
```

---

### Another Example - Multiple Changes:

```java
@GetMapping("/multiple-changes")
@Transactional
public String testMultipleChanges() {
    
    Post post = postRepository.findAll().get(0);
    
    System.out.println("Original: " + post.getTitle() + " | " + post.getContent());
    
    // Change multiple fields
    post.setTitle("New Title");
    post.setContent("New Content");
    
    // Still no save() call!
    
    System.out.println("Modified: " + post.getTitle() + " | " + post.getContent());
    
    return "Modified title AND content without save()! Check console for UPDATE.";
}
```

**Console:**

```
Hibernate: select ...

Original: Java Basics | Java is a popular...
Modified: New Title | New Content

Hibernate: 
    update
        post 
    set
        content=?,
        title=? 
    where
        id=?
```

---

### Key Points:

1. **No need to call `save()`** when updating entities fetched in the same transaction
2. **Hibernate tracks changes automatically** (dirty checking)
3. **UPDATE happens at transaction commit** (when method ends)
4. **Only changed fields are updated** (Hibernate is smart!)

---

**There are more interesting behaviors like:**

- What happens if you fetch in one transaction and modify in another?
- Can you disable dirty checking?
- What if multiple fields change but you only want to update some?

**Would you like to explore these scenarios?** 🤔