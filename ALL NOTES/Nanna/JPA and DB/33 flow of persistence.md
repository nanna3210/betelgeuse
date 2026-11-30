---
notion_page_id: 3f5db6aa-17a8-81a7-90f6-d1d06f836518
---
Perfect — let’s build a **minimal Spring Boot blog example** so you can see the whole flow in action:

---

## 📂 Project Structure

```
src/main/java/com/example/blog
    ├── BlogApplication.java
    ├── entity/Post.java
    ├── repository/PostRepository.java
    └── service/PostService.java
src/main/resources
    └── application.properties
```

---

## 📝 1. `application.properties`

This replaces the old `persistence.xml`:

```properties
spring.datasource.url=jdbc:postgresql://localhost:5432/blogdb
spring.datasource.username=postgres
spring.datasource.password=secret

spring.jpa.hibernate.ddl-auto=update
spring.jpa.show-sql=true
```

- `ddl-auto=update` → Hibernate will create/update tables automatically.
- `show-sql=true` → Logs SQL queries to the console.

---

## 🏛️ 2. Entity Class (`Post.java`)

```java
package com.example.blog.entity;

import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.Id;

@Entity
public class Post {
    @Id
    @GeneratedValue
    private Long id;
    private String title;

    // getters and setters
}
```

This maps the `Post` class to a `post` table in your database.

---

## 📦 3. Repository Interface (`PostRepository.java`)

```java
package com.example.blog.repository;

import com.example.blog.entity.Post;
import org.springframework.data.jpa.repository.JpaRepository;

public interface PostRepository extends JpaRepository<Post, Long> {
    // Spring Data JPA gives you CRUD methods automatically
}
```

With `JpaRepository`, you don’t need to write SQL — you get methods like `save()`, `findAll()`, `findById()`.

---

## ⚙️ 4. Service Layer (`PostService.java`)

```java
package com.example.blog.service;

import com.example.blog.entity.Post;
import com.example.blog.repository.PostRepository;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class PostService {

    private final PostRepository postRepository;

    public PostService(PostRepository postRepository) {
        this.postRepository = postRepository;
    }

    public Post savePost(Post post) {
        return postRepository.save(post);
    }

    public List<Post> getAllPosts() {
        return postRepository.findAll();
    }
}
```

---

## 🚀 5. Main Application (`BlogApplication.java`)

```java
package com.example.blog;

import com.example.blog.entity.Post;
import com.example.blog.service.PostService;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;

@SpringBootApplication
public class BlogApplication {

    public static void main(String[] args) {
        SpringApplication.run(BlogApplication.class, args);
    }

    @Bean
    CommandLineRunner run(PostService postService) {
        return args -> {
            Post post = new Post();
            post.setTitle("Hello JPA with Spring Boot!");
            postService.savePost(post);

            postService.getAllPosts().forEach(p -> 
                System.out.println("Post: " + p.getTitle()));
        };
    }
}
```

---

## 🔄 What Happens in the Flow

1. Spring Boot reads `application.properties` → configures `DataSource`, `EntityManagerFactory`, `TransactionManager`.
2. It scans for `@Entity` classes → maps `Post` to the `post` table.
3. It creates a `PostRepository` bean → gives you CRUD methods.
4. In `BlogApplication`, we save a new post and fetch all posts.
5. Hibernate generates SQL and talks to PostgreSQL behind the scenes.

---

✅ This is the **modern Spring Boot flow**: no `persistence.xml`, no manual `EntityManagerFactory`.  
You just define entities, repositories, and services — Spring wires everything.

---

Would you like me to now **extend this example** by adding a `Comment` entity with a foreign key to `Post`, so you can see how relationships (`@OneToMany`, `@ManyToOne`) work in JPA/Hibernate?