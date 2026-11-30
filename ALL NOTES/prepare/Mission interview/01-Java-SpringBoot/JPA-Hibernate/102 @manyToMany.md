Let's move to

@ManyToMany

— one of the most common (and sometimes most confusing) relationships in JPA/Hibernate.We'll implement it in our blog application with a realistic example:  
Post ! Tag (many posts can have many tags, and many tags can be attached to many posts)1. What is

@ManyToMany

?A many-to-many relationship means:

- Each entity instance on one side can be associated with multiple instances on the other side (and vice versa)
- In the database → implemented with a join/link table (junction table) that holds pairs of foreign keys

Common examples:

- Post --- Tag
- Student --- Course
- User --- Role
- Book --- Author

2. Database Structure (Join Table)Hibernate creates a link table automatically unless you customize it.Default name pattern: entityA_entityB (alphabetical order)Example for Post !---) Tag:

sql

```sql
post_tag                  -- join table
  post_id     BIGINT      FK → post.id
  tag_id      BIGINT      FK → tag.id

-- Composite primary key: (post_id, tag_id)
```

3. Unidirectional

@ManyToMany

Only one side owns the relationship.Code – Unidirectional (Post owns the relationship)

java

```java
@Entity
public class Post {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String title;
    private String content;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "author_id")
    private User author;

    @ManyToMany(cascade = {CascadeType.PERSIST, CascadeType.MERGE})
    @JoinTable(
        name = "post_tag",
        joinColumns = @JoinColumn(name = "post_id"),
        inverseJoinColumns = @JoinColumn(name = "tag_id")
    )
    private Set<Tag> tags = new HashSet<>();

    // Helper method
    public void addTag(Tag tag) {
        tags.add(tag);
    }

    public void removeTag(Tag tag) {
        tags.remove(tag);
    }

    // getters, setters...
}
```

java

```java
@Entity
public class Tag {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(unique = true)
    private String name;

    // NO collection back to Post → unidirectional

    // getters, setters...
}
```

Generated SQL (when adding tags to a post)

sql

```sql
INSERT INTO post (...) VALUES (...)

INSERT INTO tag (name) VALUES ('Java')
INSERT INTO tag (name) VALUES ('Spring')

INSERT INTO post_tag (post_id, tag_id) VALUES (?, ?)
INSERT INTO post_tag (post_id, tag_id) VALUES (?, ?)
```

→ Clean: only INSERTs into join table — no extra UPDATEs.4. Bidirectional

@ManyToMany

Both sides have collections.Code – Bidirectional

java

```java
@Entity
public class Post {
    // ... same fields as above ...

    @ManyToMany(cascade = {CascadeType.PERSIST, CascadeType.MERGE})
    @JoinTable(
        name = "post_tag",
        joinColumns = @JoinColumn(name = "post_id"),
        inverseJoinColumns = @JoinColumn(name = "tag_id")
    )
    private Set<Tag> tags = new HashSet<>();

    // Helper methods (recommended)
    public void addTag(Tag tag) {
        this.tags.add(tag);
        tag.getPosts().add(this);
    }

    public void removeTag(Tag tag) {
        this.tags.remove(tag);
        tag.getPosts().remove(this);
    }
}
```

java

```java
@Entity
public class Tag {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(unique = true)
    private String name;

    @ManyToMany(mappedBy = "tags")
    private Set<Post> posts = new HashSet<>();

    // Helper method
    public void addPost(Post post) {
        this.posts.add(post);
        post.getTags().add(this);
    }

    // getters, setters...
}
```

Generated SQL – same as unidirectional (when using owning side)

sql

```sql
-- If you add via owning side (Post.addTag())
INSERT INTO post_tag (post_id, tag_id) VALUES (?, ?)
```

Important:

- The side with @JoinTable is the owning side
- The side with mappedBy is the inverse side
- Only changes on the owning side are persisted to the database
- You must synchronize both sides manually (via helper methods)

5. Unidirectional vs Bidirectional – Comparison (ManyToMany)

|Aspect|Unidirectional<br><br>@ManyToMany|Bidirectional<br><br>@ManyToMany|
|---|---|---|
|Join table|Yes|Yes|
|Extra UPDATE queries?|No|No|
|Can navigate both ways?|No (only one direction)|Yes|
|Cascading easier?|From owning side only|From owning side (but you can cascade both)|
|Memory usage|Lower (one side has no collection)|Higher if you load both collections|
|Best practice (2024–2025)|Acceptable if you rarely need reverse nav|Preferred when you need both directions|
|Recommended owning side|Usually the side you update more often|Usually Post (more natural to add tags to post)|
|Helper methods needed?|Recommended on owning side|Strongly recommended on both sides|

Current consensus (Vlad Mihalcea, Thorben Janssen, etc.):

- Bidirectional is usually better if you ever need to navigate from Tag → Posts
- But unidirectional is perfectly fine and often cleaner if you only add tags from the Post side

6. Common Pitfalls & Best Practices (2025)

- Use Set, not List — avoids duplicate entries and order issues (unless you need order → use
    
    @OrderColumn
    
    )
- Always use helper methods in bidirectional — prevents inconsistent state
- Cascade carefully — usually PERSIST + MERGE (not ALL — can delete tags accidentally)
- No orphanRemoval — doesn't make sense in pure
    
    @ManyToMany
    
    (orphanRemoval removes the entity, not just the link)
- Avoid loading both collections at once — can cause huge performance issues
- Unique constraint on tag name — very useful in practice
- If you need extra columns in the join table (e.g. createdAt, weight) → do NOT use
    
    @ManyToMany
    
    → create a link entity with
    
    @ManyToOne
    
    both ways

7. Execution Flow – Adding Tag to Post

mermaid

```mermaid
sequenceDiagram
    participant App
    participant Hibernate
    participant DB

    App->>Post: post.addTag(tag)
    Note over App,Hibernate: If bidirectional: also tag.getPosts().add(post)

    alt New tag
        Hibernate->>DB: INSERT INTO tag (name) VALUES (?)
    end

    Hibernate->>DB: INSERT INTO post_tag (post_id, tag_id) VALUES (?, ?)
    Note over Hibernate,DB: Only one INSERT into join table – clean
```

Next Step in our Blog AppWould you like to:

1. Add Tag entity + bidirectional relationship to Post (full code)?
2. See how to query posts by tag (JPQL /
    
    @Query
    
    / Spring Data method)?
3. Discuss performance when fetching posts with tags (N+1 problem)?
4. Show the link entity pattern for many-to-many with extra attributes?
5. Move to cascade types, orphanRemoval, FetchType in practice?

Let me know what you'd like to do next! ![😄](https://abs-0.twimg.com/emoji/v2/svg/1f604.svg "Smiling face with open mouth and smiling eyes")