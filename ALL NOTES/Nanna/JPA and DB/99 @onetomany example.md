Great question! Let's dive deep into

@OneToMany

relationships in Hibernate/JPA — both unidirectional and bidirectional — and especially the annoying extra UPDATE query problem you mentioned (the foreign key being updated separately).We'll add this to our Blog application step by step, show the SQL that Hibernate generates, explain why the extra UPDATE happens, and show the best practice solution.1. What is

@OneToMany

?@OneToMany maps a one-to-many relationship:

- One parent entity → many child entities  
    Examples in our blog:
- One User → many Posts (author)
- One Post → many Comments

Two main styles:

- Unidirectional → only parent knows about children (no back-reference in child)
- Bidirectional → both sides know about each other (parent ![↔](https://abs-0.twimg.com/emoji/v2/svg/2194.svg) child)

2. Unidirectional

@OneToMany

(the problematic one)Let's first implement User → Posts as unidirectional.Code – Unidirectional User → Posts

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

    @OneToMany(cascade = CascadeType.ALL, orphanRemoval = true)
    @JoinColumn(name = "author_id")           // ← foreign key in post table
    private List<Post> posts = new ArrayList<>();

    // constructors, getters, setters...
}
```

java

```java
// Post remains almost the same (no back-reference)
@Entity
public class Post {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String title;
    private String content;

    // NO @ManyToOne here → unidirectional
}
```

What SQL does Hibernate generate? (the surprise)When you do:

java

```java
User user = new User("alice", "alice@example.com");
Post post1 = new Post("Hello", "First post");
Post post2 = new Post("World", "Second post");

user.getPosts().add(post1);
user.getPosts().add(post2);

userRepository.save(user);
```

Hibernate generates something like this (show-sql = true):

sql

```sql
-- 1. Insert User
insert into users (username, email) values (?, ?)

-- 2. Insert Posts (but author_id is NULL at this point!)
insert into post (title, content) values (?, ?)
insert into post (title, content) values (?, ?)

-- 3. Extra UPDATEs to set the foreign key !!!
update post set author_id=? where id=?
update post set author_id=? where id=?
```

Why the extra UPDATEs?Because in unidirectional

@OneToMany

with @JoinColumn:

- The child table (post) owns the foreign key (author_id)
- But the child entity (Post) has no mapping for that column
- Hibernate must:
    1. Insert children first (with author_id = NULL)
    2. Then issue UPDATE statements to set the foreign key

This is inefficient — especially bad for large collections.Important note: If you don't use @JoinColumn, Hibernate creates a join table (even worse — many-to-many style table).3. Bidirectional

@OneToMany

+

@ManyToOne

(the recommended way)Now let's fix it by making it bidirectional.Code – Bidirectional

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

    // Helper methods – very important!
    public void addPost(Post post) {
        posts.add(post);
        post.setAuthor(this);           // ← synchronize both sides
    }

    public void removePost(Post post) {
        posts.remove(post);
        post.setAuthor(null);
    }

    // getters...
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

    @ManyToOne(fetch = FetchType.LAZY)      // LAZY is almost always better
    @JoinColumn(name = "author_id")
    private User author;

    // getters, setters...
}
```

What SQL do we get now?

sql

```sql
-- 1. Insert User
insert into users (...) values (...)

-- 2. Insert Posts with author_id already set!
insert into post (title, content, author_id) values (?, ?, ?)
insert into post (title, content, author_id) values (?, ?, ?)

-- No extra UPDATEs !!!
```

Why is it better?

- The
    
    @ManyToOne
    
    side (Post.author) owns the foreign key
- Hibernate writes the FK during the INSERT itself
- No separate UPDATE needed

4. The "Extra UPDATE" Problem – Summary Table

|Mapping Style|Foreign Key Location|SQL for adding children|Extra UPDATE?|Recommended?|
|---|---|---|---|---|
|Unidirectional<br><br>@OneToMany|Child table|INSERT → UPDATE|Yes|Avoid|
|Unidirectional<br><br>@OneToMany<br><br>+<br><br>@JoinColumn|Child table|INSERT → UPDATE|Yes|Avoid|
|Bidirectional<br><br>@OneToMany<br><br>+<br><br>@ManyToOne|Child table|INSERT with FK|No|Yes (best)|
|Unidirectional<br><br>@OneToMany<br><br>without<br><br>@JoinColumn|Join table|INSERT join table|—|Worse|

Rule of thumb (Vlad Mihalcea / Thorben Janssen / best practice 2025):

Always prefer bidirectional

@OneToMany

— make the

@ManyToOne

side own the relationship.

5. Owning Side vs Inverse Side

- Owning side = the side that controls the foreign key (has @JoinColumn or mapped column)
- Inverse side = the side with mappedBy (tells Hibernate "this is not owning – look at the other side")
- Important: Only changes on the owning side are persisted!

If you only do:

java

```java
post.setAuthor(user);   // owning side — OK
```

→ FK updated.If you only do:

java

```java
user.getPosts().add(post);   // inverse side — ignored by Hibernate!
```

→ FK not updated → broken relationship!→ That's why we need synchronization helper methods (addPost, removePost).6. Execution Flow Comparison

mermaid

```mermaid
sequenceDiagram
    participant App
    participant Hibernate
    participant DB

    %% Unidirectional
    App->>Hibernate: user.getPosts().add(post); save(user)
    Hibernate->>DB: INSERT post (author_id = NULL)
    Hibernate->>DB: UPDATE post SET author_id = ? WHERE id = ?
    Note over Hibernate,DB: Extra UPDATE!

    %% Bidirectional – best way
    App->>Hibernate: user.addPost(post); save(user)
    Note over App,Hibernate: Synchronizes both sides
    Hibernate->>DB: INSERT post (author_id = user.id already set)
    Note over Hibernate,DB: Clean – no extra UPDATE
```

7. Next Steps in Our Blog AppWe should now:

8. Add the User entity
9. Make User ![↔](https://abs-0.twimg.com/emoji/v2/svg/2194.svg) Post bidirectional
10. Add Post ![↔](https://abs-0.twimg.com/emoji/v2/svg/2194.svg) Comment bidirectional (similar pattern)
11. Add repository: UserRepository, CommentRepository
12. Update service & controller to create users + posts together

Would you like to:

- See the full updated code for User + Post (with helpers)?
- Add Comment entity next?
- Discuss cascade types, orphanRemoval, FetchType.LAZY vs EAGER?
- Talk about
    
    @Transactional
    
    behavior with collections?

Just say "next" or tell me which part to focus on!