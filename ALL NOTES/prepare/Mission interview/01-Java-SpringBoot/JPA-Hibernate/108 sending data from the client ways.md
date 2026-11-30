---
notion_page_id: 3f5db6aa-17a8-81c7-8bd5-e342b73342f0
---
Yes — besides `@RequestParam` and `@PathVariable`, you can also pass data from the client using **`@RequestHeader`** (and a few other mechanisms). Let’s break them down:

---

### 1. `@RequestHeader`

- **Source**: HTTP headers in the request.
    
- **Usage**: Extracts metadata or custom values from headers.
    
- **Example**:
    
    ```java
    @GetMapping("/posts")
    public List<Post> getPosts(@RequestHeader("X-Auth-Token") String token) {
        // use token for authentication/authorization
        return postRepository.findAll();
    }
    ```
    
    Request:
    
    ```
    GET /posts
    X-Auth-Token: abc123
    ```
    
    → `token = "abc123"`
    
- **Typical use cases**: authentication tokens, API keys, locale, content type, custom metadata.
    

---

### 2. `@RequestBody`

- **Source**: The body of the HTTP request (JSON, XML, form data).
- **Usage**: Maps the request body to a Java object.
- **Example**:
    
    ```java
    @PostMapping("/users")
    public User createUser(@RequestBody User user) {
        return userService.createUser(user);
    }
    ```
    
    Request:
    
    ```json
    { "name": "Nav" }
    ```
    
    → bound to `User.name`.

---

### 3. `@CookieValue`

- **Source**: Cookies sent with the request.
- **Usage**: Extracts a cookie value.
- **Example**:
    
    ```java
    @GetMapping("/profile")
    public User getProfile(@CookieValue("sessionId") String sessionId) {
        // use sessionId to look up user
        return userService.findBySession(sessionId);
    }
    ```
    

---

### 4. `@RequestAttribute`

- **Source**: Attributes set on the request (often by filters/interceptors).
- **Usage**: Access server-side request attributes.
- **Example**:
    
    ```java
    @GetMapping("/dashboard")
    public String dashboard(@RequestAttribute("user") User user) {
        return "Welcome " + user.getName();
    }
    ```
    

---

### Side-by-side comparison

|Annotation|Source in HTTP request|Typical use case|
|---|---|---|
|`@PathVariable`|URI path (`/users/{id}`)|Resource identifiers|
|`@RequestParam`|Query string (`?page=2`)|Filters, search, pagination|
|`@RequestHeader`|HTTP headers (`X-Auth-Token`)|Metadata, tokens, API keys|
|`@RequestBody`|Request body (JSON/XML)|Entity creation/update|
|`@CookieValue`|Cookies|Session management, preferences|
|`@RequestAttribute`|Server-side attributes|Data injected by filters/interceptors|

---

### Key takeaway

Yes, you can use `@RequestHeader` to pass data from the client — but it’s typically used for **metadata (like tokens or API keys)**, not for resource identifiers or filters. For resource IDs, stick to `@PathVariable`; for filters, use `@RequestParam`; for payloads, use `@RequestBody`.

---

Would you like me to show you a **real-world example combining all of these in one controller method** (e.g., `/users/{id}?active=true` with a JSON body and an `Authorization` header), so you can see how they work together in practice?