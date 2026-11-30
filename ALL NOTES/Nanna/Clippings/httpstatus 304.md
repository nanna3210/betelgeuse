---
title: ChatGPT
source: https://chatgpt.com/c/67c5a73e-50e0-8010-b275-0b201a3772a7
author:
published:
created: 2025-03-03
description: ChatGPT helps you get answers, find inspiration and be more productive. It is free to use and easy to try. Just ask and ChatGPT can help with writing, learning, brainstorming and more.
tags:
  - clippings
notion_page_id: 3f5db6aa-17a8-8113-a8c4-f84ce418cd24
---
HATEOAS (Hypermedia As The Engine Of Application State) in a Spring Boot application can be implemented using **Spring HATEOAS**. It helps in adding hypermedia-driven links to REST API responses, making the API more self-descriptive and discoverable.

---

## **Steps to Implement HATEOAS in a Spring Boot Application**

### **1\. Add Spring HATEOAS Dependency**

If you are using **Maven**, add the following dependency to your `pom.xml`:

```xml
xml<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-hateoas</artifactId>
</dependency>
```

For **Gradle**, add this to `build.gradle`:

```gradle
gradleimplementation 'org.springframework.boot:spring-boot-starter-hateoas'
```

---

### **2\. Create an Entity Class**

For example, let's create a `Movie` entity:

```java
javapublic class Movie {
    private Long id;
    private String title;
    private String genre;

    // Constructors, Getters, and Setters
}
```

---

### **3\. Create a ModelAssembler for HATEOAS Links**

A **ModelAssembler** helps in adding links to the response.

```java
javaimport static org.springframework.hateoas.server.mvc.WebMvcLinkBuilder.*;

import org.springframework.hateoas.*;
import org.springframework.hateoas.server.RepresentationModelAssembler;
import org.springframework.stereotype.Component;

@Component
public class MovieModelAssembler implements RepresentationModelAssembler<Movie, EntityModel<Movie>> {

    @Override
    public EntityModel<Movie> toModel(Movie movie) {
        return EntityModel.of(movie,
                linkTo(methodOn(MovieController.class).getMovieById(movie.getId())).withSelfRel(),
                linkTo(methodOn(MovieController.class).getAllMovies()).withRel("movies"));
    }
}
```

---

### **4\. Create a REST Controller with HATEOAS**

Now, we create a **Spring REST Controller** that returns HATEOAS-enabled responses.

```java
javaimport org.springframework.hateoas.*;
import org.springframework.web.bind.annotation.*;
import java.util.*;
import static org.springframework.hateoas.server.mvc.WebMvcLinkBuilder.*;

@RestController
@RequestMapping("/movies")
public class MovieController {

    private final MovieModelAssembler assembler;

    public MovieController(MovieModelAssembler assembler) {
        this.assembler = assembler;
    }

    private final List<Movie> movies = new ArrayList<>(List.of(
        new Movie(1L, "Inception", "Sci-Fi"),
        new Movie(2L, "Titanic", "Romance"),
        new Movie(3L, "Avengers", "Action")
    ));

    @GetMapping("/{id}")
    public EntityModel<Movie> getMovieById(@PathVariable Long id) {
        Movie movie = movies.stream()
                            .filter(m -> m.getId().equals(id))
                            .findFirst()
                            .orElseThrow(() -> new RuntimeException("Movie not found"));
        
        return assembler.toModel(movie);
    }

    @GetMapping
    public CollectionModel<EntityModel<Movie>> getAllMovies() {
        List<EntityModel<Movie>> movieResources = movies.stream()
                .map(assembler::toModel)
                .toList();

        return CollectionModel.of(movieResources,
                linkTo(methodOn(MovieController.class).getAllMovies()).withSelfRel());
    }
}
```

---

## **5\. Test the API**

Start your Spring Boot application and test the API using **Postman** or `curl`.

### **a) Get Movie by ID**

**Request:**

```http
httpGET http://localhost:8080/movies/1
```

**Response:**

```json
json{
    "id": 1,
    "title": "Inception",
    "genre": "Sci-Fi",
    "_links": {
        "self": {
            "href": "http://localhost:8080/movies/1"
        },
        "movies": {
            "href": "http://localhost:8080/movies"
        }
    }
}
```

### **b) Get All Movies**

**Request:**

```http
httpGET http://localhost:8080/movies
```

**Response:**

```json
json{
    "_embedded": {
        "movieList": [
            {
                "id": 1,
                "title": "Inception",
                "genre": "Sci-Fi",
                "_links": {
                    "self": {
                        "href": "http://localhost:8080/movies/1"
                    },
                    "movies": {
                        "href": "http://localhost:8080/movies"
                    }
                }
            },
            {
                "id": 2,
                "title": "Titanic",
                "genre": "Romance",
                "_links": {
                    "self": {
                        "href": "http://localhost:8080/movies/2"
                    },
                    "movies": {
                        "href": "http://localhost:8080/movies"
                    }
                }
            }
        ]
    },
    "_links": {
        "self": {
            "href": "http://localhost:8080/movies"
        }
    }
}
```

---

## **Conclusion**

- ✅ Spring HATEOAS allows adding links dynamically to API responses.
- ✅ The `RepresentationModelAssembler` makes it easy to structure hypermedia responses.
- ✅ The API becomes more discoverable by clients.

Would you like to add pagination or customize link formats? 🚀