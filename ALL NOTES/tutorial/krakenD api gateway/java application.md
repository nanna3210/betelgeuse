---
notion_page_id: 3f5db6aa-17a8-8149-82f3-deca094c941f
---
```java
package com.example.userservice;

  

import org.springframework.boot.SpringApplication;

import org.springframework.boot.autoconfigure.SpringBootApplication;

import org.springframework.web.bind.annotation.*;

import org.springframework.http.ResponseEntity;

import lombok.Data;

import lombok.AllArgsConstructor;

  

import java.util.HashMap;

import java.util.Map;

  

@SpringBootApplication

public class UserServiceApplication {

    public static void main(String[] args) {

        SpringApplication.run(UserServiceApplication.class, args);

    }

}

  

@RestController

@RequestMapping("/users")

class UserController {

    private Map<Long, User> userDatabase = new HashMap<>();

    public UserController() {

        // Initialize with sample data

        userDatabase.put(1L, new User(1L, "John Doe", "john@example.com", "user"));

        userDatabase.put(2L, new User(2L, "Jane Smith", "jane@example.com", "admin"));

        userDatabase.put(3L, new User(3L, "Bob Johnson", "bob@example.com", "user"));

    }

    @GetMapping("/{id}")

    public ResponseEntity<User> getUserById(@PathVariable Long id) {

        User user = userDatabase.get(id);

        if (user != null) {

            return ResponseEntity.ok(user);

        }

        return ResponseEntity.notFound().build();

    }

    @GetMapping

    public ResponseEntity<Map<Long, User>> getAllUsers() {

        return ResponseEntity.ok(userDatabase);

    }

    @PostMapping

    public ResponseEntity<User> createUser(@RequestBody User user) {

        userDatabase.put(user.getId(), user);

        return ResponseEntity.ok(user);

    }

    @PutMapping("/{id}")

    public ResponseEntity<User> updateUser(@PathVariable Long id, @RequestBody User user) {

        if (userDatabase.containsKey(id)) {

            user.setId(id);

            userDatabase.put(id, user);

            return ResponseEntity.ok(user);

        }

        return ResponseEntity.notFound().build();

    }

    @DeleteMapping("/{id}")

    public ResponseEntity<Void> deleteUser(@PathVariable Long id) {

        if (userDatabase.containsKey(id)) {

            userDatabase.remove(id);

            return ResponseEntity.noContent().build();

        }

        return ResponseEntity.notFound().build();

    }

}

  

@Data

@AllArgsConstructor

class User {

    private Long id;

    private String name;

    private String email;

    private String role;

}
```