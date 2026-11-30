---
notion_page_id: 3f5db6aa-17a8-817a-a191-fba3700c77b5
---
Here’s a **clean, interview-ready Template-Driven Form in Angular** with explanation, structure, and real-world usage.

---

# 🧾 What is a Template-Driven Form?

A **Template-Driven Form** in Angular is:

- Defined mostly in the **HTML template**
    
- Uses directives like `ngModel`
    
- Easy for **simple forms**
    
- Relies on **FormsModule**
    

---

# 📦 Step 1: Import FormsModule

```ts
// app.module.ts
import { FormsModule } from '@angular/forms';

@NgModule({
  imports: [FormsModule]
})
export class AppModule {}
```

---

# 🧱 Step 2: Component (TS)

```ts
// app.component.ts
import { Component } from '@angular/core';

@Component({
  selector: 'app-root',
  templateUrl: './app.component.html'
})
export class AppComponent {

  user = {
    name: '',
    email: '',
    password: ''
  };

  onSubmit(form: any) {
    console.log('Form Submitted ✅', form.value);
  }
}
```

---

# 🖼️ Step 3: Template (HTML)

```html
<!-- app.component.html -->
<form #userForm="ngForm" (ngSubmit)="onSubmit(userForm)">

  <!-- Name -->
  <div>
    <label>Name:</label>
    <input 
      type="text" 
      name="name"
      [(ngModel)]="user.name"
      required
      #name="ngModel"
    />
    <small *ngIf="name.invalid && name.touched">
      Name is required
    </small>
  </div>

  <!-- Email -->
  <div>
    <label>Email:</label>
    <input 
      type="email" 
      name="email"
      [(ngModel)]="user.email"
      required
      email
      #email="ngModel"
    />
    <small *ngIf="email.invalid && email.touched">
      Valid email required
    </small>
  </div>

  <!-- Password -->
  <div>
    <label>Password:</label>
    <input 
      type="password" 
      name="password"
      [(ngModel)]="user.password"
      required
      minlength="6"
      #password="ngModel"
    />
    <small *ngIf="password.invalid && password.touched">
      Min 6 characters
    </small>
  </div>

  <button type="submit" [disabled]="userForm.invalid">
    Submit
  </button>

</form>
```

---

# 🔄 How It Works (Flow)

```
User Input → ngModel → Component Object → Form State → Submit
```

---

# 🧠 Key Concepts

|Concept|Meaning|
|---|---|
|`ngModel`|Two-way binding|
|`name`|Required for form control|
|`#var="ngModel"`|Access control state|
|`ngForm`|Entire form reference|
|`ngSubmit`|Form submit event|

---

# ⚡ Real-Time Example

👉 Login form / Registration form

- User types → auto updates model
    
- Validation shown instantly
    
- Submit only when valid
    

---

# 🏢 Real Use Case

- Small forms (contact form, login)
    
- Admin panels
    
- Quick CRUD apps
    

---

# 🎯 Why Use Template-Driven Forms?

✔ Simple  
✔ Less code  
✔ Easy for beginners  
❌ Not good for complex dynamic forms

---

# 🆚 Template vs Reactive (Quick View)

|Feature|Template|Reactive|
|---|---|---|
|Logic|HTML|TypeScript|
|Scalability|Low|High|
|Validation|Directive-based|Programmatic|

---

# 🎤 Interview-Ready Answer

> Template-driven forms in Angular are forms where most of the logic is handled in the template using directives like ngModel. They are easy to use for simple forms but not suitable for complex or dynamic scenarios, where reactive forms are preferred.

---

# ❓ Common & Tricky Interview Questions

### 1. Why is `name` required?

Because Angular uses it to **register the control inside the form**

---

### 2. Difference between `ngModel` and `formControlName`?

- `ngModel` → Template-driven
    
- `formControlName` → Reactive forms
    

---

### 3. Can we mix both forms?

❌ Not recommended (Angular throws warning)

---

### 4. How validation works internally?

Angular attaches validators via directives (`required`, `email`, etc.)

---

### 5. How to reset form?

```ts
form.reset();
```

---

# 🚀 Pro Tip (Important)

If you're building **enterprise apps (like your microservices frontend)** 👉  
👉 Prefer **Reactive Forms** for better control and scalability.

---

If you want next:

- 🔥 Template-driven + Bootstrap styling
    
- ⚡ Same form in Reactive approach (important for interviews)
    
- 🧠 Advanced validation (custom validators)
    

Just tell me 👍

Good question — this is where many people get confused 👍

Short answer:

👉 **Your input WILL work without template reference (`#name="ngModel"`)**  
👉 You only add it when you want to **access validation state in template**

---

# ✅ Your Code (Perfectly Valid)

```html
<input
  type="text"
  name="name"
  [(ngModel)]="user.name"
  required
/>
```

✔ This already:

- Binds value → `user.name`
    
- Registers control in form
    
- Applies validation (`required`)
    

👉 So YES — **this works completely fine**

---

# 🤔 Then why add `#name="ngModel"`?

```html
<input
  type="text"
  name="name"
  [(ngModel)]="user.name"
  required
  #name="ngModel"
/>
```

This gives you access to:

```html
name.valid
name.invalid
name.touched
name.dirty
name.errors
```

---

# 🔍 Without Template Reference ❌

You **CANNOT do this**:

```html
<small *ngIf="name.invalid">Invalid</small> ❌
```

Because Angular doesn’t know what `name` is.

---

# 🔍 With Template Reference ✅

```html
<input
  name="name"
  [(ngModel)]="user.name"
  required
  #name="ngModel"
/>

<small *ngIf="name.invalid && name.touched">
  Name is required
</small>
```

👉 Now Angular knows:

> “name = this input’s NgModel directive”

---

# 🧠 Think of it like this

|Without `#name`|With `#name="ngModel"`|
|---|---|
|Just binding|Binding + control access|
|No validation UI|Full validation control|
|Simple form|Interactive form|

---

# ⚡ Real-Time Example

### Case 1: No validation UI

```html
<input [(ngModel)]="user.name" name="name" required />
```

👉 Works, but user sees **no error message**

---

### Case 2: With validation UI

```html
<input [(ngModel)]="user.name" name="name" required #name="ngModel" />

<div *ngIf="name.invalid && name.touched">
  ❌ Name is required
</div>
```

👉 Better UX ✅

---

# 🎯 Interview-Ready Answer

> Template reference variables like `#name="ngModel"` are used to access the state of form controls (valid, invalid, touched, etc.) in template-driven forms. They are not required for binding but are essential for displaying validation and interacting with form state.

---

# 🔥 Pro Insight (Important)

You don’t _always_ need it:

### Use it when:

✔ Showing validation messages  
✔ Disabling buttons based on control  
✔ Debugging form state

### Skip it when:

✔ Simple forms  
✔ No validation UI needed

---

If you want next level:  
👉 I can show you how Angular internally creates `NgModel` object (very important for interviews)  
👉 Or compare this with Reactive Forms (where this problem doesn’t exist)****