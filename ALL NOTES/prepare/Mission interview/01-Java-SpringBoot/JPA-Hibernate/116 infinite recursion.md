---
notion_page_id: 3f5db6aa-17a8-819d-88f3-f559ea200850
---
Great question! You're **confused about the terms**, but let me clear it up:

## Understanding Parent vs Owner

You're mixing up two different concepts:

### 1. **Relationship Owner** (Who has the foreign key?)

- **Comment is the OWNER** ✅
- Comment table has `post_id` column
- Comment has `@JoinColumn`

### 2. **Parent-Child Relationship** (Logical/Business perspective)

- **Post is the PARENT** ✅
- **Comment is the CHILD** ✅
- One Post → Many Comments
- Comments "belong to" a Post

## For JSON Serialization:

When we talk about `@JsonManagedReference` and `@JsonBackReference`, we think in terms of **Parent-Child**, not owner:

```java
// POST = PARENT (has many children)
@Entity
public class Post {
    @OneToMany(mappedBy = "post")
    @JsonManagedReference  // Parent: "I'll show my children"
    private List<Comment> comments;
}

// COMMENT = CHILD (belongs to parent)
@Entity
public class Comment {
    @ManyToOne
    @JoinColumn(name = "post_id")
    @JsonBackReference  // Child: "I won't show my parent" (breaks loop)
    private Post post;
}
```

## For `@JsonIgnore` - **Put it on the CHILD side (Comment)**

```java
@Entity
public class Comment {
    @ManyToOne
    @JoinColumn(name = "post_id")
    @JsonIgnore  // ✅ Put it HERE (on the child/many side)
    private Post post;
}
```

## Why `@JsonIgnore` on Child side?

Because when you return Posts:

```json
{
  "id": 1,
  "title": "Java Basics",
  "comments": [
    {
      "id": 1,
      "text": "Great!",
      // ❌ Don't need "post" here - we already know it's Post #1
    }
  ]
}
```

The comment doesn't need to reference back to the post - we already know which post it belongs to!

## Quick Summary:

|Term|Who?|Has What?|
|---|---|---|
|**Relationship Owner**|Comment|`@JoinColumn`, foreign key `post_id`|
|**Parent**|Post|Collection of children|
|**Child**|Comment|Reference to parent|
|**`@JsonIgnore` goes on**|**Comment**|The child/many side|

So yes, put `@JsonIgnore` on **Comment** (the child), even though Comment is the relationship owner! 🎯