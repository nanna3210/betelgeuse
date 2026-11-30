---
notion_page_id: 3f5db6aa-17a8-81e1-b7ae-d7bc88de743c
---
Great—this is where **Reactive Forms really shine** 🔥  
Let’s build a **custom validator using `AbstractControl`** step by step.

---

# 🧠 What is `AbstractControl`?

In Angular:

👉 `AbstractControl` is the **base class** for:

- `FormControl`
    
- `FormGroup`
    
- `FormArray`
    

So your custom validator can work with **any type of control**.

---

# ⚙️ Custom Validator (Your “cof” requirement)

👉 Rule: Name must contain `"cof"`

---

## 🧩 Step 1: Create Validator Function

```ts
import { AbstractControl, ValidationErrors } from '@angular/forms';

export function containsCof(control: AbstractControl): ValidationErrors | null {
  const value = control.value;

  if (!value) return null; // let required handle empty case

  if (!value.toLowerCase().includes('cof')) {
    return { noCof: true }; // custom error key
  }

  return null;
}
```

---

## 🧩 Step 2: Use in Form

```ts
form = new FormGroup({
  name: new FormControl('', [
    Validators.required,
    Validators.minLength(5),
    containsCof   // 👈 custom validator
  ])
});
```

---

## 🎨 Step 3: Show Specific Errors

```html
<input type="text" formControlName="name" />

@if (form.controls.name.touched && form.controls.name.errors) {

  @if (form.controls.name.errors['required']) {
    <small>Name is required</small>
  }

  @if (form.controls.name.errors['minlength']) {
    <small>Minimum 5 characters required</small>
  }

  @if (form.controls.name.errors['noCof']) {
    <small>Name must contain "cof"</small>
  }

}
```

---

# ⚡ How It Works (Flow)

```mermaid
graph TD
A[User Input] --> B[AbstractControl]
B --> C[Custom Validator Function]
C --> D{Valid?}
D -->|Yes| E[Return null]
D -->|No| F[Return {errorKey:true}]
F --> G[Angular sets errors]
```

---

# 💼 Real-world Use Cases

- Username must contain company prefix
    
- Password must include special characters
    
- Email domain restriction (e.g., `@company.com`)
    
- Cross-field validation (password = confirm password)
    

---

# 🔥 Advanced: Validator with Parameter

👉 Example: dynamic keyword validator

```ts
export function containsWord(word: string) {
  return (control: AbstractControl): ValidationErrors | null => {
    if (!control.value) return null;

    return control.value.includes(word)
      ? null
      : { missingWord: word };
  };
}
```

### Use it:

```ts
name: new FormControl('', [containsWord('cof')])
```

---

# 🎯 Interview Answer

👉

> `AbstractControl` is the base class for all form controls in Angular.  
> It is used in custom validators to access control value, state, and return validation errors.

---

# ❓ Common & Tricky Interview Questions

### 1. Why return `null`?

👉 Means **valid**

---

### 2. Why return object?

👉 Angular uses it to store errors:

```ts
{ noCof: true }
```

---

### 3. Can we validate multiple fields?

👉 Yes → use **FormGroup validator**

---

### 4. Sync vs Async validator?

- Sync → returns `ValidationErrors | null`
    
- Async → returns `Observable`
    

---

If you want next level 🔥  
I can show you:

- Cross-field validation (password match)
    
- Async validator (API call)
    
- Reusable validator library (enterprise-level)
    

Just say 👍