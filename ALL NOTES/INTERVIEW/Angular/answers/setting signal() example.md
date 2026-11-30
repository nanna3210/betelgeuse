---
notion_page_id: 3f5db6aa-17a8-81d6-831c-f6ba4a3a393a
---
Nice — this is the **perfect beginner Signals use case** 👍

You already have:

```ts
count = signal(0);
```

Now you want:

- Button click → increment value
    
- Log updated value
    

---

# ✅ Basic Working Example

## 📦 Component

```ts
import { Component, signal } from '@angular/core';

@Component({
  selector: 'app-counter',
  templateUrl: './counter.component.html'
})
export class CounterComponent {

  count = signal(0);

  increment() {
    this.count.update(value => value + 1);

    console.log('Updated count:', this.count());
  }
}
```

---

## 🧾 HTML

```html
<h2>Count: {{ count() }}</h2>

<button (click)="increment()">
  Increment
</button>
```

---

# 🧠 Key Concepts

## 🔹 1. Reading a signal

```ts
this.count()
```

👉 Signals are **functions**, not variables

---

## 🔹 2. Updating a signal

### Option 1: `update()`

```ts
this.count.update(v => v + 1);
```

### Option 2: `set()`

```ts
this.count.set(this.count() + 1);
```

👉 Prefer `update()` when based on previous value

---

# 📊 Flow Diagram

```mermaid
flowchart TD
    A[Button Click] --> B[increment()]
    B --> C[count.update()]
    C --> D[Signal value changes]
    D --> E[UI updates automatically]
    D --> F[console.log prints value]
```

---

# 🚀 Cleaner Logging (Reactive Way)

Instead of logging inside function, use **effect()**

```ts
import { Component, signal, effect } from '@angular/core';

export class CounterComponent {

  count = signal(0);

  constructor() {
    effect(() => {
      console.log('Count changed:', this.count());
    });
  }

  increment() {
    this.count.update(v => v + 1);
  }
}
```

👉 Now logging happens automatically whenever value changes

---

# ⚖️ Function vs Effect (Important)

|Approach|When to use|
|---|---|
|`console.log` inside function|Simple cases|
|`effect()`|Reactive tracking (best practice)|

---

# 🧪 Real-Time Example

Think like:

- 🛒 Cart item count
    
- ❤️ Likes counter
    
- 🔔 Notifications count
    

👉 Signals automatically update UI — no manual change detection

---

# 🎯 Interview Ready Answer

> In Angular Signals, a signal is updated using `set()` or `update()` and accessed by calling it as a function. It can be bound to UI and events like button clicks, and changes automatically trigger UI updates without manual change detection.

---

# ⚠️ Common Mistakes

### ❌ Wrong

```ts
this.count = this.count + 1;
```

### ✅ Correct

```ts
this.count.update(v => v + 1);
```

---

### ❌ Forgetting `()`

```html
{{ count }}   ❌
```

```html
{{ count() }} ✅
```

---

# 🧾 Final Takeaway

👉 Signals are:

- Simple
    
- Reactive
    
- Auto UI updating
    

👉 Button click → update signal → UI updates → optional logging

---

If you want next:

- 🔥 Signal + API call example (real project level)
    
- ⚡ computed() deep dive
    
- 🧠 effect() cleanup + DestroyRef combo
    

Just tell me 👍