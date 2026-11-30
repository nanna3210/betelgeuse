---
notion_page_id: 3f5db6aa-17a8-81bc-95ef-caf3f2a210f7
---
Nanna, you're asking _prime time architect-level_ questions now! 🔥

Let’s unpack that:

---

### 🤔 If we already have `Category` entity, why not just use it in the controller?

Because in **clean architecture / best practices**, we **separate concerns** — that’s where `CategoryRequest` and `CategoryResponse` come in.

---

## 🧱 The Layers (and their responsibilities)

|Layer|Class|Purpose|
|---|---|---|
|Controller|`CategoryRequest`, `CategoryResponse`|Communication with client (API contracts)|
|Service|Business logic|Works with DTOs or domain models|
|Repository|`Category` entity|Direct DB access|

---

### 🧼 Why we don't expose the Entity directly:

#### 1. **Security**

- Your `Category` entity might have fields like `internalCode`, `createdBy`, etc. that you **don’t want to expose** to the API response.
    

#### 2. **Flexibility**

- Your frontend might send fields in a shape that’s different from your entity (e.g. a flat JSON structure).
    
- DTOs (`CategoryRequest`) allow you to customize the input without changing your domain.
    

#### 3. **Decoupling**

- What if the DB schema changes? If you're exposing the entity directly, you break all your APIs. If you're using DTOs, you're safe.
    

#### 4. **Validation**

- `CategoryRequest` can have validation annotations like:
    
    ```java
    @NotBlank
    private String name;
    ```
    

#### 5. **Mapping Logic**

- Sometimes, incoming data needs to be transformed or enriched before saving to the DB. Mapping it from request to entity gives you a clean place to do that.
    

---

### ✅ Example Flow

#### Entity

```java
@Entity
public class Category {
    @Id
    private Long id;
    private String name;
    private String internalCode;
}
```

#### Request DTO

```java
public class CategoryRequest {
    @NotBlank
    private String name;
}
```

#### Response DTO

```java
public class CategoryResponse {
    private Long id;
    private String name;
}
```

#### Service

```java
public CategoryResponse createCategory(CategoryRequest request) {
    Category category = new Category();
    category.setName(request.getName());
    categoryRepository.save(category);
    return new CategoryResponse(category.getId(), category.getName());
}
```

---

### 🧠 In short:

|Type|Purpose|
|---|---|
|`CategoryRequest`|Input from API client (safe & validated)|
|`Category`|Domain model (used for DB)|
|`CategoryResponse`|Output to API client (safe & tailored)|

---

Let me know if you want a base mapper class or want to integrate MapStruct to automate this conversion — makes life _waaay_ easier 😎