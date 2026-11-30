---
notion_page_id: 3f5db6aa-17a8-8121-a589-e5758d3593b5
---
Perfect—that’s the **real-world way** 🔥  
Let’s replace the hardcoded list with an actual **`HttpClient` API call**.

---

# 🧠 Goal

👉 Validate email by calling backend:

```
GET /api/users/check-email?email=test@gmail.com
```

Response:

```json
true   // email exists
false  // email available
```

---

# ⚙️ 1. Service using `HttpClient`

### 📄 email.service.ts

```ts
import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';

@Injectable({ providedIn: 'root' })
export class EmailService {

  private baseUrl = 'http://localhost:8080/api/users';

  constructor(private http: HttpClient) {}

  checkEmail(email: string): Observable<boolean> {
    return this.http.get<boolean>(
      `${this.baseUrl}/check-email`,
      { params: { email } }
    );
  }
}
```

---

# ⚙️ 2. Async Validator (with HttpClient)

### 📄 custom-validators.ts

```ts
import { AbstractControl, ValidationErrors } from '@angular/forms';
import { EmailService } from './email.service';
import { timer } from 'rxjs';
import { switchMap, map, catchError } from 'rxjs/operators';
import { of } from 'rxjs';

export function emailTakenValidator(emailService: EmailService) {

  return (control: AbstractControl) => {

    if (!control.value) return of(null);

    return timer(400).pipe( // debounce
      switchMap(() => emailService.checkEmail(control.value)),
      map(exists => (exists ? { emailTaken: true } : null)),
      catchError(() => of(null)) // fail-safe (don’t block form)
    );

  };

}
```

---

# ⚙️ 3. Use in Form

### 📄 app.component.ts

```ts
import { FormControl, FormGroup, Validators } from '@angular/forms';
import { EmailService } from './email.service';
import { emailTakenValidator } from './custom-validators';

constructor(private emailService: EmailService) {}

form = new FormGroup({
  email: new FormControl(
    '',
    [Validators.required, Validators.email],
    [emailTakenValidator(this.emailService)]
  )
});
```

---

# 🎨 4. Template (UX Friendly)

```html
<input type="email" formControlName="email" />

@if (form.controls.email.pending) {
  <small>Checking email availability...</small>
}

@if (form.controls.email.touched && form.controls.email.errors) {

  @if (form.controls.email.errors['email']) {
    <small>Invalid email format</small>
  }

  @if (form.controls.email.errors['emailTaken']) {
    <small>Email already registered</small>
  }

}
```

---

# ⚡ Flow (Real Backend)

```mermaid
graph TD
A[User types email] --> B[Debounce 400ms]
B --> C[HttpClient GET API]
C --> D{Email exists?}
D -->|Yes| E[Return error]
D -->|No| F[Return null]
```

---

# 🔥 Important Production Tips

## ✅ 1. Import HttpClientModule

```ts
import { HttpClientModule } from '@angular/common/http';

imports: [HttpClientModule]
```

---

## ✅ 2. Avoid API spam (VERY IMPORTANT)

- Use `timer()` or `debounceTime`
    
- Use `switchMap` → cancels previous calls
    

---

## ✅ 3. Backend Response Best Practice

Instead of boolean, better:

```json
{ "exists": true }
```

Then:

```ts
map(res => (res.exists ? { emailTaken: true } : null))
```

---

## ✅ 4. Only call API when valid email

🔥 Optimization:

```ts
if (control.invalid) return of(null);
```

---

# 💼 Real-world Example

- Signup form → check email uniqueness
    
- Login form → validate user exists
    
- Forgot password → verify email
    

---

# 🎯 Interview Answer

👉

> In real applications, async validators use HttpClient to call backend APIs. We use switchMap to handle latest requests, debounce to reduce API calls, and return an Observable of ValidationErrors or null.

---

# ❓ Common & Tricky Interview Questions

### 1. Why `switchMap` instead of `map`?

👉 Cancels previous API calls

---

### 2. What happens if API fails?

👉 Use `catchError` → return `null` (don’t block user)

---

### 3. Why not call API on every keystroke?

👉 Performance issue → use debounce

---

# 🚀 Pro Upgrade (If You Want)

I can show you:

- Caching email checks (no repeated API calls)
    
- Global async validator factory
    
- Backend Spring Boot API for this (since you use Spring 🔥)
    

Just say 👍