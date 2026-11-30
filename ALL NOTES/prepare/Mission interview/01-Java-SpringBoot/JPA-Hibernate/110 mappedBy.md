---
notion_page_id: 3f5db6aa-17a8-81de-b0e9-dc9ffabe4000
---
Exactly — you’ve got the right intuition. Let’s break down what that `@OneToMany(mappedBy = "author")` is really saying:

---

### What `mappedBy = "author"` means

- It tells JPA/Hibernate:  
    _“This `posts` collection in `User` is mapped by the `author` field in the `Post` entity.”_
- In other words, the **owning side** of the relationship is in `Post`.
- The `User` entity just reflects that relationship; it doesn’t own the foreign key.

---

### How it works in practice

Your `User` entity:

```java
@OneToMany(mappedBy = "author")
private List<Post> posts = new ArrayList<>();
```

Your `Post` entity:

```java
@ManyToOne
@JoinColumn(name = "author_id")
private User author;
```

- The `Post` table will have a column `author_id` (the foreign key).
- That column points to the `User.id`.
- Hibernate knows: `User.posts` is the inverse side, and it’s “mapped by” the `author` field in `Post`.

---

### Why this matters

- **Owning side** (`Post.author`) → controls the foreign key in the database.
- **Inverse side** (`User.posts`) → just mirrors the relationship; you don’t put `@JoinColumn` here.
- If you try to set only `User.posts` without setting `Post.author`, Hibernate won’t persist the relationship correctly. The owning side must be updated.

---

### Example usage

```java
User user = new User();
user.setName("Nav");

Post post = new Post();
post.setTitle("Hello World");
post.setAuthor(user);   // owning side set

user.getPosts().add(post); // inverse side updated

userRepository.save(user);
```

This way:

- `Post.author_id` gets filled in the database.
- `User.posts` is consistent in memory.

---

✅ **Key takeaway**:  
`mappedBy = "author"` means: _“Look at the `author` field in `Post` — that’s the owning side. This `posts` list is just the inverse reflection of that relationship.”_

---

Would you like me to sketch a **diagram of the relationship** (User ↔ Post, showing which side owns the foreign key) so you can visualize how JPA maps it?