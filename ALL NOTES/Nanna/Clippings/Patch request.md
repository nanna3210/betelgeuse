---
notion_page_id: 3f5db6aa-17a8-8183-a93a-ffc901eb9205
---
### **Understanding PATCH Requests in Spring Boot**

A **PATCH** request is used to partially update a resource, unlike **PUT**, which updates the entire resource.

---

## **1. When to Use PATCH?**

- When updating **only specific fields** instead of replacing the entire entity.
- Useful in **REST APIs** where clients may update only part of a resource.

---

## **2. Implementing a PATCH Request in Spring Boot**

Let's say we have a `Movie` entity with `id`, `title`, and `director`. We want to allow updates to **only the title or director**.

### **Step 1: Create the Movie Entity**

```java
import jakarta.persistence.*;
import lombok.*;

@Entity
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Table(name = "movies")
public class Movie {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    private String title;
    private String director;
}
```

---

### **Step 2: Create a Repository**

```java
import org.springframework.data.jpa.repository.JpaRepository;

public interface MovieRepository extends JpaRepository<Movie, Long> {
}
```

---

### **Step 3: Implement PATCH API in Controller**

```java
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/movies")
public class MovieController {
    private final MovieRepository movieRepository;

    public MovieController(MovieRepository movieRepository) {
        this.movieRepository = movieRepository;
    }

    @PatchMapping("/{id}")
    public ResponseEntity<Movie> updateMovie(@PathVariable Long id, @RequestBody Map<String, Object> updates) {
        return movieRepository.findById(id)
                .map(movie -> {
                    updates.forEach((key, value) -> {
                        switch (key) {
                            case "title" -> movie.setTitle(value.toString());
                            case "director" -> movie.setDirector(value.toString());
                        }
                    });
                    return ResponseEntity.ok(movieRepository.save(movie));
                })
                .orElseGet(() -> ResponseEntity.notFound().build());
    }
}
```

✅ This method:

- Fetches the `Movie` by `id`
- Loops through the fields in the request body
- Updates only the provided fields
- Saves and returns the updated movie

---

## **3. Testing the PATCH API**

### **Request: Updating Only the Title**

```http
PATCH http://localhost:8080/movies/1
Content-Type: application/json

{
  "title": "The Dark Knight"
}
```

### **Response:**

```json
{
  "id": 1,
  "title": "The Dark Knight",
  "director": "Christopher Nolan"
}
```

---

### **4. Alternative: Using `@JsonMerge` for Merging Updates**

Instead of using `Map<String, Object>`, we can use **DTOs with `@JsonMerge`**.

#### **Step 1: Create DTO**

```java
import com.fasterxml.jackson.annotation.JsonMerge;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class MoviePatchDto {
    @JsonMerge
    private String title;

    @JsonMerge
    private String director;
}
```

#### **Step 2: Update Controller**

```java
@PatchMapping("/{id}")
public ResponseEntity<Movie> updateMovie(@PathVariable Long id, @RequestBody MoviePatchDto movieDto) {
    return movieRepository.findById(id)
            .map(movie -> {
                if (movieDto.getTitle() != null) movie.setTitle(movieDto.getTitle());
                if (movieDto.getDirector() != null) movie.setDirector(movieDto.getDirector());
                return ResponseEntity.ok(movieRepository.save(movie));
            })
            .orElseGet(() -> ResponseEntity.notFound().build());
}
```

---

## **5. Key Takeaways**

- ✅ **PATCH is used for partial updates** (use **PUT** for full updates).
- ✅ You can use **Map<String, Object>** or **DTOs with `@JsonMerge`**.
- ✅ Keep validation in mind if some fields should not be null.

---

### **Would you like an example with validation or exception handling?** 🚀