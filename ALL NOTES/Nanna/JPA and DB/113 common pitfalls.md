Yes, got it! Since you said "yes", I'll assume you're okay with continuing the Hibernate/JPA learning path and would like more practical, concrete examples of @JoinColumn and mappedBy — including code + real generated SQL + what happens if you get it wrong.Here are 5 common real-world patterns with exact SQL output (what Hibernate actually produces when spring.jpa.show-sql=true is enabled), so you can clearly see the difference.Pattern 1 – Correct bidirectional (recommended 95% of cases)

java

```java
// Post.java – owning side
@ManyToOne(fetch = FetchType.LAZY)
@JoinColumn(name = "author_id", nullable = false)
private User author;

// User.java – inverse side
@OneToMany(mappedBy = "author", cascade = CascadeType.ALL, orphanRemoval = true)
private List<Post> posts = new ArrayList<>();
```

Generated SQL when saving a new user + post:

sql

```sql
-- 1. Insert user
insert into users (username, email) values (?, ?)

-- 2. Insert post → author_id is filled immediately (no extra update!)
insert into post (title, content, author_id) values (?, ?, ?)
```

→ Clean, efficient, no surprises.Pattern 2 – Classic mistake:

@OneToMany

with

@JoinColumn

(unidirectional style on parent)

java

```java
// User.java – WRONG / anti-pattern
@OneToMany(cascade = CascadeType.ALL)
@JoinColumn(name = "author_id")           // ← foreign key still in post table
private List<Post> posts = new ArrayList<>();

// Post.java – NO @ManyToOne back reference
```

Generated SQL when adding posts to user and saving:

sql

```sql
insert into users (...) values (...)

-- Posts inserted with author_id = null first
insert into post (title, content) values (?, ?)
insert into post (title, content) values (?, ?)

-- Then Hibernate runs extra UPDATEs to fix the FK
update post set author_id=? where id=?
update post set author_id=? where id=?
```

→ Extra UPDATE queries = performance killer (especially with 50+ posts).Pattern 3 – Bidirectional but forget to use helper method (inconsistent state)

java

```java
User user = new User("bob");
Post post = new Post("Title");

user.getPosts().add(post);          // ← only this line (inverse side)
entityManager.persist(user);
```

What happens in database:

sql

```sql
insert into users (...) values (?)

insert into post (title, content) values (?, ?)   -- author_id = NULL !
```

→ Relationship not saved — author_id stays null even though you added the post to the collection.  
Reason: Only changes on the owning side (@ManyToOne) are written to DB.Fix: Always use synchronization helper:

java

```java
public void addPost(Post post) {
    this.posts.add(post);
    post.setAuthor(this);   // ← this line makes it work
}
```

Pattern 4 – Unidirectional

@ManyToOne

(acceptable when reverse navigation not needed)

java

```java
// Post.java
@ManyToOne(fetch = FetchType.LAZY)
@JoinColumn(name = "reviewer_id")
private User reviewer;

// User.java – NO collection of reviewed posts
```

Generated SQL:

sql

```sql
insert into post (..., reviewer_id) values (..., 15)
```

→ Very clean.  
Use this when:

- You almost never do user.getReviewedPosts()
- You want to save memory (no collection proxy)
- You don't need cascading from User

Pattern 5 – Bidirectional with

@ManyToMany

example (for comparison)

java

```java
// Post.java – owning side
@ManyToMany
@JoinTable(
    name = "post_category",
    joinColumns = @JoinColumn(name = "post_id"),
    inverseJoinColumns = @JoinColumn(name = "category_id")
)
private Set<Category> categories = new HashSet<>();

// Category.java – inverse side
@ManyToMany(mappedBy = "categories")
private Set<Post> posts = new HashSet<>();
```

Generated SQL when adding categories:

sql

```sql
insert into post (...) values (...)

insert into category (name) values ('Java')

-- Only link table insert – no extra updates
insert into post_category (post_id, category_id) values (?, ?)
```

→ mappedBy prevents Hibernate from creating another join table or column.Quick Cheat Sheet – Decision Tree

```text
Do I need to navigate both directions?  
├── Yes → make it bidirectional + mappedBy on @OneToMany / @ManyToMany side
│
└── No → use unidirectional @ManyToOne with @JoinColumn (clean & efficient)
```

```text
Am I putting @JoinColumn on @OneToMany side?  
├── Yes → you will get extra UPDATE queries → usually wrong choice
└── No → good
```

Want to go deeper into one of these patterns (e.g. show full service + controller code for creating User + Post + Comment correctly)?Or move to the next topic (e.g. cascade types, orphanRemoval, N+1 fixes in practice,

@EntityGraph

, auditing, etc.)?Just tell me what you'd like next ![😄](https://abs-0.twimg.com/emoji/v2/svg/1f604.svg "Smiling face with open mouth and smiling eyes")