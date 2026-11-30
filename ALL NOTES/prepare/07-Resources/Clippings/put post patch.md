---
notion_page_id: 3f5db6aa-17a8-8193-9eba-e334df568b79
---

## **Difference Between `POST`, `PUT`, and `PATCH` in REST API**

|**Method**|**Purpose**|**Use Case**|**Idempotent?**|
|---|---|---|---|
|**POST**|Create a new resource|Creating a new user, movie, or order|❌ No|
|**PUT**|Update or replace an entire resource|Updating all fields of a movie or user|✅ Yes|
|**PATCH**|Partially update a resource|Updating only the title of a movie|❌ No|

---

## **1. `POST` (Create a New Resource)**

- **Creates a new resource**.
- **Not idempotent** (sending the same request multiple times creates multiple resources).
- **Returns `201 Created` on success**.

### **Example: Creating a New Movie**

#### **Request (`POST /movies`)**

```http
POST http://localhost:8080/movies
Content-Type: application/json

{
  "title": "Inception",
  "director": "Christopher Nolan"
}
```

#### **Response (`201 Created`)**

```json
{
  "id": 1,
  "title": "Inception",
  "director": "Christopher Nolan"
}
```

---

## **2. `PUT` (Update/Replace Entire Resource)**

- **Fully replaces the resource**.
- **Idempotent** (same request = same result).
- **Returns `200 OK` or `204 No Content`**.

### **Example: Updating a Movie**

#### **Request (`PUT /movies/1`)**

```http
PUT http://localhost:8080/movies/1
Content-Type: application/json

{
  "title": "Interstellar",
  "director": "Christopher Nolan"
}
```

#### **Response (`200 OK`)**

```json
{
  "id": 1,
  "title": "Interstellar",
  "director": "Christopher Nolan"
}
```

#### **Important Note:**

If a field is **missing in `PUT`**, it is replaced with `null`.  
For example, if `director` is removed in the request, it will become `null`.

---

## **3. `PATCH` (Partial Update)**

- **Updates only specific fields**.
- **Not idempotent** (sending twice may have different results).
- **Returns `200 OK` or `204 No Content`**.

### **Example: Updating Only the Title**

#### **Request (`PATCH /movies/1`)**

```http
PATCH http://localhost:8080/movies/1
Content-Type: application/json

{
  "title": "Tenet"
}
```

#### **Response (`200 OK`)**

```json
{
  "id": 1,
  "title": "Tenet",
  "director": "Christopher Nolan"
}
```

---

## **4. Summary Table**

|**Feature**|**POST**|**PUT**|**PATCH**|
|---|---|---|---|
|**Purpose**|Create a new resource|Replace entire resource|Update only some fields|
|**Idempotent?**|❌ No|✅ Yes|❌ No|
|**Request Body**|Full object|Full object|Only updated fields|
|**If Field Is Missing?**|No effect|Set to `null`|No change|
|**Best For**|Creating new items|Full updates|Partial updates|

---

### **🚀 When to Use Each?**

- **Use `POST`** to create a **new** resource.
- **Use `PUT`** when **replacing all fields** of an existing resource.
- **Use `PATCH`** when **updating only specific fields**.

Would you like a Spring Boot example for all three? 😊


Yes, you **can** use `@PostMapping` to update a resource **similar to `@PutMapping`**, but it's **not recommended** for updates because of the following reasons:

### **Key Differences Between `POST` and `PUT`**

|Feature|`POST`|`PUT`|
|---|---|---|
|**Purpose**|Create a new resource|Update or replace an existing resource|
|**Idempotent?**|❌ No (Multiple calls create multiple resources)|✅ Yes (Multiple calls result in the same resource)|
|**Resource Location**|Server assigns ID (`/movies`)|Client provides ID (`/movies/1`)|
|**Use Case**|Creating a new movie|Updating an existing movie|

---

## **Can `@PostMapping` Be Used for Updates?**

Yes, but it goes **against RESTful principles**.

### **Example: Using `POST` for Updates (Not Recommended)**

```java
@PostMapping("/movies/{id}")
public ResponseEntity<Movie> updateMovie(@PathVariable Long id, @RequestBody Movie updatedMovie) {
    return movieRepository.findById(id)
        .map(movie -> {
            movie.setTitle(updatedMovie.getTitle());
            movie.setDirector(updatedMovie.getDirector());
            return ResponseEntity.ok(movieRepository.save(movie));
        })
        .orElseGet(() -> ResponseEntity.notFound().build());
}
```

💡 **Problem?**  
`POST` is **meant for creation**, and using it for updates makes your API **confusing**.

---

## **Why Use `PUT` Instead?**

- It ensures **idempotency** (same request = same result).
- It clearly **indicates updating** a resource.
- It follows **RESTful principles**.

### **Example: Correct `PUT` Implementation**

```java
@PutMapping("/movies/{id}")
public ResponseEntity<Movie> updateMovie(@PathVariable Long id, @RequestBody Movie updatedMovie) {
    return movieRepository.findById(id)
        .map(movie -> {
            movie.setTitle(updatedMovie.getTitle());
            movie.setDirector(updatedMovie.getDirector());
            return ResponseEntity.ok(movieRepository.save(movie));
        })
        .orElseGet(() -> ResponseEntity.notFound().build());
}
```

---

## **Final Answer:**

🚀 **You can use `@PostMapping` for updates, but you shouldn't!**  
✅ Use `@PutMapping` for **full updates**.  
✅ Use `@PatchMapping` for **partial updates**.

Would you like an example where both `PUT` and `PATCH` are used correctly? 😊