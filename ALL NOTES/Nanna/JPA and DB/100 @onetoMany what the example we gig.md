---
notion_page_id: 3f5db6aa-17a8-812c-9303-f49f3990d6bd
---
Here’s a clear overview of what we have built so far in our Blog application, including:

- The current entities
- Their relationships
- The database table structure
- How the relationships are mapped in Hibernate/JPA
- Why we chose certain options (unidirectional vs bidirectional)

Current State of the Application (Step ~6)We have three entities so far:

1. User
2. Post
3. Comment

And the relationships:

- User → Post : OneToMany (bidirectional)
- Post → Comment : OneToMany (bidirectional)

1. Entity Relationship Overview (Conceptual Diagram)

```text
User                  Post                     Comment
───────           ─────────────           ──────────────
| id (PK) |       | id (PK)      |       | id (PK)       |
| username| 1───N | title        | 1───N | content       |
| email   |       | content      |       | createdAt     |
| posts   |◄──────| author (FK)  |◄──────| post (FK)     |
─────────           ─────────────           ──────────────
   ↑                       ↑                      ↑
   │                       │                      │
   └──── owns ─────────────┘                      │
           (bidirectional)                         │
                                                   │
                                           owns (bidirectional)
```

- User has many Posts (author)
- Post has many Comments
- Both relationships are bidirectional (both sides know each other)

2. Database Table Structure (Relational Diagram)

mermaid

```mermaid
erDiagram
    USER ||--o{ POST : "writes"
    POST ||--o{ COMMENT : "has"

    USER {
        bigint id PK
        varchar username
        varchar email
    }

    POST {
        bigint id PK
        varchar title
        text content
        bigint author_id FK
    }

    COMMENT {
        bigint id PK
        text content
        timestamp created_at
        bigint post_id FK
    }
```

Tables created:

- users
    - id BIGINT PRIMARY KEY AUTO_INCREMENT
    - username VARCHAR
    - email VARCHAR
- post
    - id BIGINT PRIMARY KEY AUTO_INCREMENT
    - title VARCHAR
    - content TEXT
    - author_id BIGINT → FOREIGN KEY → users(id)
- comment
    - id BIGINT PRIMARY KEY AUTO_INCREMENT
    - content TEXT
    - created_at TIMESTAMP
    - post_id BIGINT → FOREIGN KEY → post(id)

3. Entity Classes – Current Recommended Mapping

java

```java
@Entity
@Table(name = "users")
public class User {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String username;
    private String email;

    @OneToMany(mappedBy = "author", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Post> posts = new ArrayList<>();

    // Helper methods – very important for bidirectional sync
    public void addPost(Post post) {
        this.posts.add(post);
        post.setAuthor(this);
    }

    public void removePost(Post post) {
        this.posts.remove(post);
        post.setAuthor(null);
    }

    // getters, setters, constructors...
}
```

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

    @OneToMany(mappedBy = "post", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Comment> comments = new ArrayList<>();

    // Helper methods
    public void addComment(Comment comment) {
        this.comments.add(comment);
        comment.setPost(this);
    }

    public void removeComment(Comment comment) {
        this.comments.remove(comment);
        comment.setPost(null);
    }

    // getters, setters...
}
```

java

```java
@Entity
public class Comment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String content;
    private LocalDateTime createdAt;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "post_id")
    private Post post;

    // getters, setters...
}
```

4. Why this structure is correct (best practice)

|Aspect|Choice we made|Why it's good / avoids problems|
|---|---|---|
|Direction|Bidirectional|Allows natural navigation both ways, no extra UPDATE queries|
|Owning side|@ManyToOne side (Post.author, Comment.post)|Foreign key is written during INSERT – no extra UPDATE needed|
|mappedBy|Used on @OneToMany side|Tells Hibernate: "this is inverse side, look at the other side"|
|@JoinColumn|On @ManyToOne side|Explicit foreign key name, no join table created|
|cascade = CascadeType.ALL|On parent side|When saving User/Post → children are also persisted/removed|
|orphanRemoval = true|On parent side|When child is removed from collection → deleted from DB|
|fetch = FetchType.LAZY|On @ManyToOne side|Prevents loading entire object graph → avoids performance issues|

5. What we AVOIDED (common bad patterns)We did NOT do:

- Unidirectional @OneToMany with @JoinColumn → causes extra UPDATE queries
- Unidirectional @OneToMany without @JoinColumn → creates unnecessary join table
- Bidirectional without helper methods → leads to inconsistent state (only one side updated)
- EAGER fetching on collections → causes huge performance problems (N+1, memory explosion)

6. Summary – Current Schema & Relationships

```text
Table: users
  PK: id
  Fields: username, email

Table: post
  PK: id
  FK: author_id → users.id
  Fields: title, content

Table: comment
  PK: id
  FK: post_id → post.id
  Fields: content, created_at
```

Relationships:

- One User → Many Posts (bidirectional)
- One Post → Many Comments (bidirectional)

No join tables are used → clean foreign key designNext Step SuggestionNow that you have a clear picture of the current structure, we can move forward.Possible next topics:

1. Add repositories and basic CRUD services for all entities
2. Implement
    
    @Transactional
    
    behavior + explain flush/commit
3. Show how to properly create User + Post + Comment together
4. Introduce FetchType.LAZY vs EAGER in practice (with LazyInitializationException demo)
5. Talk about cascade types in detail (ALL, PERSIST, MERGE, REMOVE…)
6. Discuss orphanRemoval vs cascade REMOVE

What would you like to do next?Just say e.g. "next – show repositories and create example" or pick one of the topics above.  
Or ask any question about the current structure if something is still unclear!