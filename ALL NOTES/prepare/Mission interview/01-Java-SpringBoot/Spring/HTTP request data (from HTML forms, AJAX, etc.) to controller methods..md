---
notion_page_id: 3f5db6aa-17a8-8193-b425-d1488f0d40f3
---

Great question! In **Spring MVC / Spring Boot**, there are multiple annotations that map **HTTP request data (from HTML forms, AJAX, etc.) to controller methods**.

Here’s a **complete list** categorized by use case:

---

## ✅ **1. Handling Request Data (Query Params, Form Fields, Path Variables)**

|Annotation|Where Data Comes From|Example|
|---|---|---|
|**`@RequestParam`**|Query parameters (`?id=123`), form fields (`POST` form data `application/x-www-form-urlencoded`)|`@RequestParam("id") Long id`|
|**`@PathVariable`**|URL path segments (`/users/{id}`)|`@PathVariable Long id`|
|**`@ModelAttribute`**|Binds form fields directly to a **Java object (POJO/DTO)**; works with GET or POST|`@ModelAttribute UserForm user`|
|**`@RequestBody`**|JSON / XML / raw body (application/json, application/xml, text/plain)|`@RequestBody UserDto user`|

---

## ✅ **2. Handling File Uploads (Multipart)**

|Annotation|Where Data Comes From|Example|
|---|---|---|
|**`@RequestPart`**|For **multipart/form-data**, binds a specific part (useful for mixed JSON + file uploads)|`@RequestPart("metaData") UserDto dto, @RequestPart("file") MultipartFile file`|
|**`MultipartFile` (no annotation)**|Directly receives a file uploaded via HTML `<input type="file">`|`public String upload(@RequestParam MultipartFile file)`|

---

## ✅ **3. Handling Headers, Cookies, and Attributes**

|Annotation|Where Data Comes From|Example|
|---|---|---|
|**`@RequestHeader`**|HTTP request headers (`Authorization`, `User-Agent`, etc.)|`@RequestHeader("User-Agent") String agent`|
|**`@CookieValue`**|Cookies sent with the request|`@CookieValue("SESSION") String sessionId`|
|**`@SessionAttribute`**|Existing session attributes (already stored in `HttpSession`)|`@SessionAttribute("user") User user`|
|**`@RequestAttribute`**|Attributes set in `ServletRequest` (forwarded internally)|`@RequestAttribute("attr") String attr`|

---

## ✅ **4. Other Useful Annotations**

|Annotation|Purpose|Example|
|---|---|---|
|**`@MatrixVariable`**|For matrix-style URL params (`/cars;color=red;year=2020`)|`@MatrixVariable String color`|
|**`@RequestPart`**|(Already above) but also supports binding JSON parts||
|**`@SessionAttributes` (class-level)**|Keeps model attributes in session between requests|`@SessionAttributes("cart")`|

---

## ✅ **5. Full Example Combining All**

```java
@PostMapping("/users/{id}/upload")
public ResponseEntity<?> handleUpload(
        @PathVariable Long id,
        @RequestParam String name,
        @RequestHeader("User-Agent") String userAgent,
        @CookieValue("SESSION") String sessionId,
        @RequestPart("metaData") UserDto meta,
        @RequestPart("file") MultipartFile file,
        @RequestAttribute("trackingId") String trackingId
) {
    // handle request
    return ResponseEntity.ok("Uploaded");
}
```

---

## ✅ **6. When to Use What?**

|Data Type|Best Annotation|
|---|---|
|**Query Params (GET)**|`@RequestParam`|
|**Form Submission (POST x-www-form-urlencoded)**|`@ModelAttribute` or `@RequestParam`|
|**JSON/XML Request Body**|`@RequestBody`|
|**Path Variables**|`@PathVariable`|
|**Multipart Files**|`MultipartFile` or `@RequestPart` (if mixed JSON + file)|
|**Cookies**|`@CookieValue`|
|**Headers**|`@RequestHeader`|

---

### 🔹 **Do you want me to give you:**

✅ **A table showing “HTML form element → correct Spring annotation”?**  
✅ **A full HTML + Spring controller example for all cases (form, file, JSON, cookies, headers)?**  
✅ **Or an explanation of how these work together in a single form submission?**