---
notion_page_id: 3f5db6aa-17a8-8178-b948-d99ecca6b11e
---
# N+1 Problem in Spring Boot JPA - Blog Application

Let me explain with a complete Spring Boot example using a blog application.

## Entity Setup

```java
@Entity
public class Post {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    private String title;
    private String content;
    
    @OneToMany(mappedBy = "post")
    private List<Comment> comments = new ArrayList<>();
    
    // getters and setters
}

@Entity
public class Comment {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    private String text;
    
    @ManyToOne
    @JoinColumn(name = "post_id")
    private Post post;
    
    // getters and setters
}
```

## The N+1 Problem (BAD ❌)

```java
@Service
public class BlogService {
    
    @Autowired
    private PostRepository postRepository;
    
    public void displayPostsWithComments() {
        // Query 1: Get all posts
        List<Post> posts = postRepository.findAll();
        
        // For each post, accessing comments triggers a new query!
        for (Post post : posts) {
            // Query 2, 3, 4, 5... N+1
            // This line triggers a separate SELECT for each post's comments
            System.out.println(post.getTitle() + " has " + 
                             post.getComments().size() + " comments");
        }
    }
}
```

### What Happens in Database:

```sql
-- Query 1: Get all posts
SELECT * FROM post;

-- Query 2: Get comments for post 1
SELECT * FROM comment WHERE post_id = 1;

-- Query 3: Get comments for post 2
SELECT * FROM comment WHERE post_id = 2;

-- Query 4: Get comments for post 3
SELECT * FROM comment WHERE post_id = 3;

-- ... and so on for EACH post!
```

**If you have 100 posts = 1 + 100 = 101 queries!** 🐌

## Solution 1: Using JOIN FETCH (GOOD ✅)

```java
public interface PostRepository extends JpaRepository<Post, Long> {
    
    // Fetch posts and their comments in ONE query
    @Query("SELECT p FROM Post p LEFT JOIN FETCH p.comments")
    List<Post> findAllWithComments();
}

@Service
public class BlogService {
    
    @Autowired
    private PostRepository postRepository;
    
    public void displayPostsWithComments() {
        // Only 1 query fetches posts AND comments together!
        List<Post> posts = postRepository.findAllWithComments();
        
        for (Post post : posts) {
            // No extra query! Comments already loaded
            System.out.println(post.getTitle() + " has " + 
                             post.getComments().size() + " comments");
        }
    }
}
```

### What Happens in Database:

```sql
-- Only ONE query with a JOIN!
SELECT p.*, c.* 
FROM post p 
LEFT JOIN comment c ON p.id = c.post_id;
```

**100 posts = 1 query total!** ⚡

## Solution 2: Using @EntityGraph (GOOD ✅)

```java
public interface PostRepository extends JpaRepository<Post, Long> {
    
    @EntityGraph(attributePaths = {"comments"})
    List<Post> findAll();
}
```

This also loads comments eagerly in one query.

## Solution 3: Using FetchType.EAGER (Use Carefully ⚠️)

```java
@Entity
public class Post {
    
    @OneToMany(mappedBy = "post", fetch = FetchType.EAGER)
    private List<Comment> comments = new ArrayList<>();
}
```

**Warning:** This always loads comments, even when you don't need them. Better to use JOIN FETCH when needed.

## Complete Working Example

```java
// Repository
public interface PostRepository extends JpaRepository<Post, Long> {
    
    @Query("SELECT DISTINCT p FROM Post p LEFT JOIN FETCH p.comments")
    List<Post> findAllWithComments();
    
    // For a single post
    @Query("SELECT p FROM Post p LEFT JOIN FETCH p.comments WHERE p.id = :id")
    Optional<Post> findByIdWithComments(@Param("id") Long id);
}

// Service
@Service
public class BlogService {
    
    @Autowired
    private PostRepository postRepository;
    
    // Good: Optimized
    public List<PostDTO> getAllPostsWithCommentCount() {
        List<Post> posts = postRepository.findAllWithComments();
        
        return posts.stream()
            .map(post -> new PostDTO(
                post.getTitle(),
                post.getComments().size()
            ))
            .collect(Collectors.toList());
    }
}

// Controller
@RestController
@RequestMapping("/api/posts")
public class BlogController {
    
    @Autowired
    private BlogService blogService;
    
    @GetMapping
    public List<PostDTO> getPosts() {
        return blogService.getAllPostsWithCommentCount();
    }
}
```

## How to Detect N+1 Problem

### Enable SQL Logging in `application.properties`:

```properties
# Show all SQL queries
spring.jpa.show-sql=true
spring.jpa.properties.hibernate.format_sql=true

# Show query statistics (very useful!)
spring.jpa.properties.hibernate.generate_statistics=true
logging.level.org.hibernate.stat=DEBUG
```

Look for multiple SELECT statements in your logs!

## Key Takeaways

1. **N+1 Problem happens when**: You load a collection (posts) then access a relationship (comments) inside a loop
2. **Fix with JOIN FETCH**: Load everything you need in one query
3. **Use @EntityGraph**: Alternative to JOIN FETCH
4. **Avoid FetchType.EAGER globally**: Only fetch what you need, when you need it
5. **Always check your logs**: Look for repeated queries with different IDs

The golden rule: **If you're going to use related data, fetch it upfront with a JOIN!**