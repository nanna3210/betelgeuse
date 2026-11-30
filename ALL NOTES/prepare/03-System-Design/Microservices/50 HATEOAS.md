---
notion_page_id: 3f5db6aa-17a8-81e4-b595-cb63e15d3bc4
---
Excellent question, Nanna 🌸 — understanding **HATEOAS** (pronounced _“HAY-tee-ohs”_) is super important for working with **Spring Data REST**.  
Let’s break it down in the simplest and most visual way possible 👇

---

## 🌐 What is HATEOAS?

**HATEOAS** stands for

> **Hypermedia As The Engine Of Application State**

It’s a concept in REST API design that says:

> A client (like your frontend or Postman) should be able to **navigate the API using links provided in responses**, _without needing to hardcode URLs._

---

### 🧠 Imagine this:

When you visit a website, you don’t memorize all URLs —  
you just click links like **“Next Page”**, **“Profile”**, **“Home”** —  
the browser _discovers_ what’s available through **links**.

HATEOAS does the same thing — but for **APIs**.

---

## 💡 Example Without HATEOAS

If your API is **not HATEOAS-enabled**,  
a GET request might look like this:

```
GET /products/1
```

Response:

```json
{
  "id": 1,
  "name": "Laptop",
  "price": 75000,
  "category": "Electronics"
}
```

This is okay — but your client app needs to _know_ what other endpoints exist (like `/products`, `/categories`, `/orders`) manually.

---

## 💫 Example With HATEOAS

When using **Spring Data REST**, you’ll get something like this:

```
GET /products/1
```

Response:

```json
{
  "id": 1,
  "name": "Laptop",
  "price": 75000,
  "category": "Electronics",
  "_links": {
    "self": {
      "href": "http://localhost:8080/products/1"
    },
    "product": {
      "href": "http://localhost:8080/products/1"
    },
    "category": {
      "href": "http://localhost:8080/products/1/category"
    }
  }
}
```

---

## 🧭 Explanation of Each Section

|Section|Description|
|---|---|
|`"id"`, `"name"`, `"price"`|The **data** (resource details)|
|`"_links"`|The **HATEOAS hypermedia controls**|
|`"self"`|The URL for this resource (so clients can fetch, update, or delete it)|
|`"product"`|A semantic name for this resource|
|`"category"`|A related link (hypermedia relationship)|

---

## 🧩 Another Example: Collection Response

When you hit `/products`, Spring Data REST returns something like:

```json
{
  "_embedded": {
    "products": [
      {
        "name": "Laptop",
        "price": 75000,
        "_links": {
          "self": {
            "href": "http://localhost:8080/products/1"
          }
        }
      },
      {
        "name": "Phone",
        "price": 25000,
        "_links": {
          "self": {
            "href": "http://localhost:8080/products/2"
          }
        }
      }
    ]
  },
  "_links": {
    "self": {
      "href": "http://localhost:8080/products"
    },
    "profile": {
      "href": "http://localhost:8080/profile/products"
    }
  },
  "page": {
    "size": 20,
    "totalElements": 2,
    "totalPages": 1,
    "number": 0
  }
}
```

---

## 🔍 HATEOAS Format Keywords

|Keyword|Meaning|
|---|---|
|`_links`|Describes related resources and navigation|
|`_embedded`|Contains nested (embedded) resources|
|`self`|The current resource|
|`profile`|Metadata about this resource type|
|`page`|Pagination info (optional)|

---

## 🧰 Why Spring Data REST Uses HATEOAS

✅ Helps clients navigate dynamically  
✅ Avoids hardcoding URLs in frontend code  
✅ Provides discoverability (clients can find new endpoints automatically)  
✅ Makes APIs more self-descriptive and standard-compliant

---

## ⚙️ How to Use It in Code (Optional Advanced)

If you’re not using Spring Data REST but want HATEOAS manually:

```java
import org.springframework.hateoas.EntityModel;
import org.springframework.hateoas.server.mvc.WebMvcLinkBuilder;
import static org.springframework.hateoas.server.mvc.WebMvcLinkBuilder.*;

@RestController
public class ProductController {

    @GetMapping("/products/{id}")
    public EntityModel<Product> getProduct(@PathVariable Long id) {
        Product product = new Product(id, "Laptop", 75000.0, "Electronics");

        return EntityModel.of(product,
            linkTo(methodOn(ProductController.class).getProduct(id)).withSelfRel(),
            linkTo(methodOn(ProductController.class).getAllProducts()).withRel("all-products")
        );
    }

    @GetMapping("/products")
    public List<Product> getAllProducts() {
        // ...return all products
    }
}
```

---

## 📦 Summary

|Concept|Explanation|
|---|---|
|HATEOAS|Hypermedia As The Engine Of Application State|
|Purpose|Makes APIs self-discoverable using links|
|In Spring Data REST|Automatically added via `_links` and `_embedded`|
|Format|HAL (Hypertext Application Language) JSON|
|Benefit|Clients don’t need to hardcode URLs — they “navigate” the API|

---

Would you like me to show you how to **customize** HATEOAS links in your Spring Boot REST API (e.g., adding custom links like `/related-products` or `/discounts`)?