---
notion_page_id: 3f5db6aa-17a8-811a-bc26-c15bd40beb57
---
If the path variable name in your URL template doesn’t match the method parameter name, Spring will fail to bind it unless you explicitly tell it the correct mapping.

---

### **What you have now**

```java
@GetMapping("/find/{id}")
public ResponseEntity<User> findUserById(@PathVariable Integer id) {
    User userById = userService.findUserById(id);
    return new ResponseEntity<>(userById, HttpStatus.OK);
}
```

This works because:

- Your URI is `/find/{id}`
    
- Your method parameter is `@PathVariable Integer id`
    
- Parameter name matches `{id}` exactly.
    

---

### **If names don’t match**

Example:

```java
@GetMapping("/find/{id}")
public ResponseEntity<User> findUserById(@PathVariable Integer userId) {
    // ERROR: Spring doesn't know userId corresponds to {id}
}
```

Here, Spring will throw:

```
java.lang.IllegalStateException: Could not resolve parameter [0]...
```

or

```
org.springframework.web.bind.MissingPathVariableException
```

---

### **How to fix mismatched names**

Specify the path variable name explicitly:

```java
@GetMapping("/find/{id}")
public ResponseEntity<User> findUserById(@PathVariable("id") Integer userId) {
    User userById = userService.findUserById(userId);
    return new ResponseEntity<>(userById, HttpStatus.OK);
}
```

---

### **What happens if the variable is missing in the request?**

- If the request URL doesn’t have `/find/123` (e.g., `/find/`), Spring will return HTTP **400 Bad Request** automatically because the path variable is required by default.
    
- You can make it optional by:
    

```java
@GetMapping("/find/{id}")
public ResponseEntity<User> findUserById(@PathVariable(required = false) Integer id) { ... }
```

…but optional path variables are rarely used; query parameters are more common for optional data.

---

If you want, I can also explain **what happens if the value cannot be converted to `Integer`** (e.g., `/find/abc`) and how to handle that gracefully with `@ControllerAdvice`. That’s a common real-world issue.