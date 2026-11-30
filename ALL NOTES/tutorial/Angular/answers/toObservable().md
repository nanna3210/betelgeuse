---
notion_page_id: 3f5db6aa-17a8-81ad-8f02-e94b406cfcb7
---
## 🔥 `toObservable()` in Angular (Signals ↔ RxJS Bridge)

`toObservable()` is a utility that converts an **Angular Signal → RxJS Observable**.

👉 It’s part of:

- 📦 `@angular/core/rxjs-interop`
    

---

## 🧠 Why do we need `toObservable()`?

Angular now has **Signals (reactive state)**, but many APIs (like `HttpClient`, RxJS operators) still use **Observables**.

👉 So we need a bridge:

|Direction|Utility|
|---|---|
|Signal → Observable|✅ `toObservable()`|
|Observable → Signal|✅ `toSignal()`|

---

## 📦 Basic Example

```ts
import { Component, signal } from '@angular/core';
import { toObservable } from '@angular/core/rxjs-interop';

@Component({
  selector: 'app-demo',
  template: `Check console`
})
export class DemoComponent {

  count = signal(0);

  count$ = toObservable(this.count);

  constructor() {
    this.count$.subscribe(val => {
      console.log('Observable value:', val);
    });

    this.count.set(1);
    this.count.set(2);
  }
}
```

---

## 🔍 What happens here?

- `count` is a **Signal**
    
- `toObservable(count)` creates an **Observable stream**
    
- Whenever signal changes → Observable emits
    

---

## 📊 Flow Diagram

```mermaid
flowchart TD
    A[Signal value changes] --> B[toObservable]
    B --> C[Observable emits new value]
    C --> D[Subscriber receives value]
```

---

## 🚀 Real Angular Use Case

### 🔁 Combine Signals with RxJS operators

```ts
import { signal } from '@angular/core';
import { toObservable } from '@angular/core/rxjs-interop';
import { switchMap } from 'rxjs';

search = signal('');

results$ = toObservable(this.search).pipe(
  switchMap(query => this.http.get(`/api/search?q=${query}`))
);
```

👉 Now you can use:

- Signals for UI state
    
- RxJS for async handling
    

---

## ⚠️ Important Behavior

### 1. It emits **only when signal changes**

```ts
count.set(1); // emits
count.set(1); // ❌ may NOT emit (same value)
```

---

### 2. It is **cold Observable**

- Subscription needed to start receiving values
    

---

### 3. Runs inside Angular reactivity system

- Works seamlessly with change detection
    

---

## 🔥 With `DestroyRef` (Best Practice)

```ts
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';

toObservable(this.count)
  .pipe(takeUntilDestroyed(this.destroyRef))
  .subscribe(console.log);
```

👉 No memory leaks

---

## ⚖️ `toObservable()` vs `toSignal()`

|Feature|toObservable|toSignal|
|---|---|---|
|Input|Signal|Observable|
|Output|Observable|Signal|
|Use case|RxJS ops|UI binding|

---

## 🎯 Real-Time Scenario

### 🧑 User types in search box

- Signal → holds input value
    
- `toObservable()` → converts to stream
    
- `switchMap()` → calls API
    

👉 Perfect modern Angular pattern

---

## 🧠 Interview Ready Answer

> `toObservable()` is an Angular utility that converts a Signal into an RxJS Observable, allowing integration of Angular Signals with RxJS operators and asynchronous workflows.

---

## ⚠️ Common Mistakes

### ❌ Forgetting subscription

```ts
toObservable(this.count); // nothing happens
```

✔️ Must subscribe or use async pipe

---

### ❌ Overusing it

👉 Don’t convert unless needed  
👉 Signals alone are often enough

---

## 🧠 Common & Tricky Interview Questions

### ❓ Does `toObservable()` trigger immediately?

👉 It emits current value on subscription

---

### ❓ Does it replace RxJS?

👉 ❌ No — it complements RxJS

---

### ❓ Can it cause memory leaks?

👉 Yes, if not unsubscribed (use `takeUntilDestroyed`)

---

### ❓ When NOT to use it?

👉 Pure UI state → stick with Signals only

---

## 🧾 Final Note

👉 Think of it like:

- **Signals = state**
    
- **Observables = async streams**
    

🔥 `toObservable()` = bridge between both worlds

---

If you want next:

- 🔥 `toSignal()` deep dive (very important)
    
- ⚡ Signal + effect() + API call full example
    
- 🧠 Angular Signals interview questions
    

Just tell me 👍