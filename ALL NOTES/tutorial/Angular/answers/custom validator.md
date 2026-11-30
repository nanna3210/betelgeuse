---
notion_page_id: 3f5db6aa-17a8-81d4-a154-c3eb86f821d0
---
Great question—this is **interview gold + real-world architecture** 🔥

The “best” way depends on **reusability, scalability, and clarity**. I’ll show you the **industry-standard approach** (not just basic functions).

---

# 🧠 Best Practice (Short Answer)

👉

> The best way to create custom validators in Angular is to use **pure reusable validator functions (factory pattern)** and organize them in a **separate validators file**, optionally wrapped in a **class for grouping**.

---

# 🏆 Recommended Approach (Production Style)

## 📁 Structure

```id="7yqf1v"
app/
 ├── validators/
 │    ├── custom-validators.ts
```

---

# ⚙️ 1. Use Validator Factory (BEST)

👉 This allows **dynamic + reusable validation**

### 📄 custom-validators.ts

```ts
import { AbstractControl, ValidationErrors } from '@angular/forms';

export class CustomValidators {

  static containsWord(word: string) {
    return (control: AbstractControl): ValidationErrors | null => {
      if (!control.value) return null;

      return control.value.toLowerCase().includes(word.toLowerCase())
        ? null
        : { missingWord: { requiredWord: word } };
    };
  }

}
```

---

# 🧩 2. Use in Component

```ts
form = new FormGroup({
  name: new FormControl('', [
    Validators.required,
    CustomValidators.containsWord('cof')
  ])
});
```

---

# 🎨 3. Show Error (Clean Way)

```html
@if (form.controls.name.touched && form.controls.name.errors) {

  @if (form.controls.name.errors['missingWord']) {
    <small>
      Must contain "{{ form.controls.name.errors['missingWord'].requiredWord }}"
    </small>
  }

}
```

---

# 🔥 Why This is BEST

|Feature|Benefit|
|---|---|
|Factory function|Dynamic validation|
|Static class method|Clean grouping|
|Separate file|Reusable across app|
|Pure function|Easy testing|

---

# ⚡ Alternative Approaches (and why NOT best)

## ❌ 1. Inline validator in component

```ts
name: ['', [this.myValidator]]
```

👉 Problem:

- Not reusable ❌
    
- Hard to test ❌
    

---

## ❌ 2. Directive-based validator

👉 Used mainly in **template-driven forms**, not reactive.

---

# 🚀 Advanced (Real Enterprise Pattern)

## 🧩 Cross-field Validator (FormGroup)

```ts
export function passwordMatch(group: AbstractControl): ValidationErrors | null {
  const password = group.get('password')?.value;
  const confirm = group.get('confirmPassword')?.value;

  return password === confirm ? null : { passwordMismatch: true };
}
```

---

## 🧩 Async Validator (API call)

```ts
export function usernameExists(service: any) {
  return (control: AbstractControl) => {
    return service.checkUsername(control.value).pipe(
      map(exists => (exists ? { usernameTaken: true } : null))
    );
  };
}
```

---

# ⚡ Validation Flow

```mermaid
graph TD
A[User Input] --> B[FormControl]
B --> C[Validator Function]
C --> D{Valid?}
D -->|Yes| E[Return null]
D -->|No| F[Return error object]
F --> G[Errors shown in UI]
```

---

# 💼 Real-world Example

👉 Signup form:

- Username must contain company code
    
- Password match
    
- Email unique (API)
    

---

# 🎯 Interview Answer (Perfect)

👉

> The best way is to create reusable validator functions using the factory pattern, place them in a separate file, and optionally organize them in a class. This makes them scalable, testable, and reusable across the application.

---

# ❓ Common & Tricky Interview Questions

### 1. Why factory function?

👉 To pass parameters dynamically

---

### 2. Why return object instead of boolean?

👉 Angular expects `ValidationErrors`

---

### 3. Can we reuse validators?

👉 Yes → across forms & modules

---

### 4. Where to store validators?

👉 `validators/` folder (best practice)

---

# 🚀 Pro Tip

👉 Always design validators like this:

```ts
(control: AbstractControl): ValidationErrors | null
```

✔ Pure  
✔ Stateless  
✔ Reusable

---

If you want next level 🔥  
I can show you:

- Build your own **validation library (like Angular team style)**
    
- Error message mapping system (no repeated HTML)
    
- Dynamic forms with validators
    

Just say 👍