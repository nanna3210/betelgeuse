---
notion_page_id: 3f5db6aa-17a8-81db-8867-c2494e6abe10
---
Yes ✅ — you can absolutely send headers with Angular’s **`HttpClient`**. This is very common (for auth tokens, content type, etc.).

Let’s go step by step 👇

---

# 🔥 1. Using `HttpHeaders`

Angular provides a class:

👉 `HttpHeaders` from `@angular/common/http`

---

## ✅ Example: Sending Headers with POST

```ts
import { HttpHeaders } from '@angular/common/http';

const headers = new HttpHeaders({
  'Content-Type': 'application/json',
  'Authorization': 'Bearer my-token-123'
});

this.http.post<Post>(
  'https://jsonplaceholder.typicode.com/posts',
  {
    userId: 1,
    title: 'Header Example',
    body: 'Sending headers'
  },
  { headers }   // 👈 third argument
).subscribe(res => console.log(res));
```

---

# ⚡ 2. Clean Way (Service Level)

```ts
createPost(post: Post) {
  const headers = new HttpHeaders()
    .set('Authorization', 'Bearer my-token')
    .set('Custom-Header', 'Nanna-App');

  return this.http.post<Post>(
    'https://jsonplaceholder.typicode.com/posts',
    post,
    { headers }
  );
}
```

---

# 🔄 3. Dynamic Headers (Real-world)

```ts
const token = localStorage.getItem('token');

const headers = new HttpHeaders({
  Authorization: `Bearer ${token}`
});
```

---

# 🧠 4. Important Notes

### 🔹 Headers are immutable ❗

```ts
let headers = new HttpHeaders();
headers.set('Authorization', 'token'); // ❌ WON'T WORK
```

✔ Correct way:

```ts
headers = headers.set('Authorization', 'token');
```

---

# 🚀 5. Best Practice (Interceptor 🔥🔥🔥)

Instead of adding headers everywhere, use an interceptor:

```ts
import { HttpInterceptorFn } from '@angular/common/http';

export const authInterceptor: HttpInterceptorFn = (req, next) => {
  const token = localStorage.getItem('token');

  const cloned = req.clone({
    setHeaders: {
      Authorization: `Bearer ${token}`
    }
  });

  return next(cloned);
};
```

👉 Now every request automatically has headers 🚀

---

# ⚖️ When to Use What

|Approach|Use Case|
|---|---|
|HttpHeaders|One request|
|Interceptor|Global headers (auth, logging)|

---

# 🎯 Interview Answer

> Yes, in Angular we can send headers using `HttpHeaders` as part of the request options.  
> Headers are passed as the third argument in `HttpClient` methods like `post()` or `get()`.  
> For global use cases like authentication tokens, we use HTTP interceptors.

---

# 💡 Real-World Headers Examples

- `Authorization: Bearer <token>`
    
- `Content-Type: application/json`
    
- `X-API-KEY: abc123`
    
- `Accept-Language: en-US`
    

---

If you want next level 🔥  
I can show:

- Full interceptor flow (with diagram)
    
- Retry + error handling with headers
    
- How headers work in backend (Spring Boot side — useful for your stack)