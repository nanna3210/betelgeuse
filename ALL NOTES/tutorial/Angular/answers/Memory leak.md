---
notion_page_id: 3f5db6aa-17a8-81a8-8784-d2073a3b6b4b
---
Great question — this is **super important for Angular + RxJS** and comes up a lot in interviews 🔥

---

# 🧠 What is a Memory Leak in Angular?

👉 A memory leak happens when:

```text
Subscriptions stay alive even after component is destroyed
```

➡️ Result:

- Unwanted API calls
    
- Performance issues
    
- App slows down
    

---

# ⚠️ Where It Happens Most

- `interval()`
    
- `fromEvent()`
    
- `Subject / BehaviorSubject`
    
- Long-lived streams
    

---

# 🚀 Ways to Avoid Memory Leaks (Must Know)

---

## 🔹 1. Use `async` pipe (BEST ✅)

👉 Angular automatically handles subscribe + unsubscribe

```ts
users$ = this.http.get<User[]>('url');
```

```html
<div *ngFor="let user of users$ | async">
  {{ user.name }}
</div>
```

---

### ✅ Why it’s best

- No manual subscribe
    
- No memory leaks
    
- Clean code
    

---

## 🔹 2. Use `takeUntil()` (🔥 Most Used in Real Apps)

```ts
import { Subject, takeUntil } from 'rxjs';

destroy$ = new Subject<void>();

ngOnInit() {
  this.http.get('url')
    .pipe(takeUntil(this.destroy$))
    .subscribe();
}

ngOnDestroy() {
  this.destroy$.next();
  this.destroy$.complete();
}
```

---

### 🧠 Flow

```text
Component destroyed → destroy$ emits → subscription stops
```

---

## 🔹 3. Use `take(1)` (For One-Time Calls)

```ts
this.http.get('url')
  .pipe(take(1))
  .subscribe();
```

---

### ✅ Use for:

- HTTP calls (auto complete anyway)
    
- Single emission
    

---

## 🔹 4. Manual Unsubscribe (Old Way)

```ts
sub!: Subscription;

ngOnInit() {
  this.sub = this.http.get('url').subscribe();
}

ngOnDestroy() {
  this.sub.unsubscribe();
}
```

---

### ❌ Not preferred

- Hard to manage multiple subscriptions
    

---

## 🔹 5. Use `switchMap()` (Auto Cancels Previous)

```ts
this.search$
  .pipe(
    switchMap(val => this.http.get(`api?q=${val}`))
  )
  .subscribe();
```

---

### ✅ Benefit

- Cancels previous API calls automatically
    

---

## 🔹 6. Use `takeUntilDestroyed()` (Modern Angular 🔥)

```ts
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';

this.http.get('url')
  .pipe(takeUntilDestroyed())
  .subscribe();
```

---

### ✅ Best for Angular 16+

- No Subject needed
    
- Cleanest approach
    

---

# 📊 Summary Table

|Method|Use Case|Best?|
|---|---|---|
|`async pipe`|Template binding|⭐⭐⭐⭐⭐|
|`takeUntil`|Multiple streams|⭐⭐⭐⭐|
|`take(1)`|One-time calls|⭐⭐⭐|
|`switchMap`|API chaining|⭐⭐⭐⭐|
|manual unsubscribe|legacy|⭐|

---

# 🧠 Important Insight

👉 HTTP calls:

```ts
this.http.get(...)
```

✔ Auto-complete  
✔ No leak

👉 BUT:

```ts
interval(), fromEvent()
```

❌ Need unsubscribe

---

# 🔥 Real Example (Leak Scenario)

```ts
interval(1000).subscribe(console.log); // ❌ keeps running forever
```

---

# ✅ Fixed

```ts
interval(1000)
  .pipe(takeUntilDestroyed())
  .subscribe(console.log);
```

---

# 🎯 Interview Answer

👉 **How do you prevent memory leaks in Angular?**

Use the async pipe, `takeUntil`, or `takeUntilDestroyed` to ensure subscriptions are properly cleaned up when components are destroyed.

---

# 💡 Pro Tip (Senior Level)

👉 Prefer:

```text
async pipe > takeUntilDestroyed > takeUntil > manual unsubscribe
```

---

# 🧠 Final Mental Model

```text
Subscription created → Component destroyed → MUST cleanup
```

---

# 🚀 If You Want Next Level

I can show:

✅ Real memory leak debugging (Chrome DevTools 🔥)  
✅ Angular lifecycle + RxJS interaction diagram  
✅ Zone.js + change detection impact

Just tell me 👍

## 🔥 `DestroyRef` in Angular (Modern Angular Way)

`DestroyRef` is a **new Angular API** (introduced around Angular 16) that gives you a clean, modern way to handle **cleanup logic when a component, directive, or injectable is destroyed**.

---

## 🧠 What exactly is `DestroyRef`?

👉 `DestroyRef` is a **lifecycle hook alternative** to `ngOnDestroy()`.

Instead of implementing `OnDestroy`, you can **register cleanup callbacks directly**.

---

## ❓ Why Angular introduced `DestroyRef`?

### Problems with old approach (`ngOnDestroy`)

- You had to:
    
    - implement `OnDestroy`
        
    - manually track subscriptions
        
    - remember to unsubscribe
        
- Easy to forget → ❌ **memory leaks**
    

---

## ✅ What `DestroyRef` solves

- No need for lifecycle interface
    
- No need to store subscriptions
    
- Works great with **Signals + RxJS**
    
- Cleaner, more functional style
    

---

## 📦 Basic Example

```ts
import { Component, DestroyRef, inject } from '@angular/core';

@Component({
  selector: 'app-demo',
  template: `Demo`
})
export class DemoComponent {

  destroyRef = inject(DestroyRef);

  constructor() {
    this.destroyRef.onDestroy(() => {
      console.log('Component destroyed!');
    });
  }
}
```

---

## 🔁 Real-Time Example (RxJS Subscription)

### ❌ Old Way

```ts
subscription!: Subscription;

ngOnInit() {
  this.subscription = this.http.get(...).subscribe();
}

ngOnDestroy() {
  this.subscription.unsubscribe();
}
```

---

### ✅ New Way using `DestroyRef`

```ts
import { Component, DestroyRef, inject } from '@angular/core';
import { interval } from 'rxjs';

@Component({
  selector: 'app-demo',
  template: `Demo`
})
export class DemoComponent {

  destroyRef = inject(DestroyRef);

  constructor() {
    const sub = interval(1000).subscribe(val => console.log(val));

    this.destroyRef.onDestroy(() => {
      sub.unsubscribe();
    });
  }
}
```

---

## 🚀 Even Better (Angular Built-in Helper)

Angular provides `takeUntilDestroyed()` from:  
👉 `@angular/core/rxjs-interop`

```ts
import { Component, inject } from '@angular/core';
import { interval } from 'rxjs';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';

@Component({
  selector: 'app-demo',
  template: `Demo`
})
export class DemoComponent {

  destroyRef = inject(DestroyRef);

  constructor() {
    interval(1000)
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe(console.log);
  }
}
```

🔥 Now no manual unsubscribe needed at all!

---

## ⚙️ Where can you use `DestroyRef`?

- Components ✅
    
- Directives ✅
    
- Services (provided in component scope) ✅
    
- Effects / Signals cleanup ✅
    

---

## 🧩 How it works internally (simple idea)

Angular internally:

- Tracks component lifecycle
    
- When component is destroyed:  
    👉 It triggers all registered `onDestroy()` callbacks
    

---

## 📊 Flow Diagram (Lifecycle with DestroyRef)

```mermaid
flowchart TD
    A[Component Created] --> B[Inject DestroyRef]
    B --> C[Register onDestroy callback]
    C --> D[Component Running]
    D --> E[Component Destroyed]
    E --> F[DestroyRef triggers callbacks]
    F --> G[Cleanup done]
```

---

## 🎯 Interview Ready Answer

> `DestroyRef` in Angular is a lifecycle utility that allows developers to register cleanup logic without implementing `ngOnDestroy`. It is mainly used for unsubscribing observables, cleaning resources, and works seamlessly with modern Angular features like Signals and `takeUntilDestroyed()`.

---

## 💡 Real Use Case

Imagine:

- API polling
    
- WebSocket connection
    
- Timer (`setInterval`)
    

👉 When user navigates away:

- `DestroyRef` ensures cleanup happens automatically
    
- Prevents **memory leaks & unwanted background work**
    

---

## ⚠️ Common Mistake

```ts
takeUntilDestroyed()
```

❌ Without passing `DestroyRef` (in some contexts)

✔️ Correct:

```ts
takeUntilDestroyed(this.destroyRef)
```

---

## 🧠 Common & Tricky Interview Questions

### 1. Is `DestroyRef` replacement of `ngOnDestroy`?

👉 Yes (modern alternative), but both can coexist.

---

### 2. Does it work in services?

👉 Only if service is tied to component lifecycle (not root singleton).

---

### 3. Difference: `DestroyRef` vs `OnDestroy`

|Feature|DestroyRef|OnDestroy|
|---|---|---|
|Boilerplate|❌ Less|✅ More|
|Functional style|✅ Yes|❌ No|
|RxJS integration|✅ Excellent|⚠️ Manual|
|Signals support|✅ Yes|❌ No|

---

### 4. When should you prefer it?

👉 Always in **modern Angular (v16+)**, especially with:

- Signals
    
- RxJS streams
    
- Effects
    

---

## 🧾 Final Note

👉 If you're learning **modern Angular**, treat `DestroyRef` as:

> 🔥 _The clean, reactive replacement for `ngOnDestroy`_

---

If you want, I can show you:

- 🔄 `DestroyRef + Signals (effect cleanup)`
    
- 🧠 Real Angular project example using HTTP + auto cleanup
    
- ⚡ Comparison with `takeUntil` Subject pattern (very important for interviews)
    

Just tell me 👍

Good question — this is exactly where many people misunderstand `DestroyRef`.

---

## ❗ Short Answer

👉 **NO**, `DestroyRef.onDestroy()` is **NOT triggered on button click**.

It only runs when Angular **destroys the component**, not when a method like `getTheData()` is called.

---

## 🧠 What actually happens in your code

```ts
getTheData() {
  let subscription = this.http.get(...)
    .subscribe(...);

  this.destroyRef.onDestroy(() => {
    subscription.unsubscribe();
  });
}
```

### 🔍 Step-by-step:

1. You click button → `getTheData()` runs ✅
    
2. API call happens → subscription created ✅
    
3. You register a cleanup callback ✅
    
4. **Nothing is destroyed yet ❌**
    

👉 So **unsubscribe does NOT run here**

---

## 📌 When WILL `onDestroy()` run?

Only when Angular destroys the component, like:

- Navigating to another route
    
- Component removed via `*ngIf`
    
- Page unload
    

---

## 📊 Flow Diagram

```mermaid
flowchart TD
    A[Button Click] --> B[getTheData() called]
    B --> C[HTTP request + subscribe]
    C --> D[Register onDestroy callback]
    D --> E[Component still alive ❌]
    E --> F[User navigates away]
    F --> G[Component destroyed]
    G --> H[unsubscribe() runs ✅]
```

---

## ⚠️ Important Problem in Your Code

Every time you click the button:

👉 You create a **new subscription**  
👉 You register **another onDestroy callback**

So if user clicks 5 times:

- 5 subscriptions ❗
    
- 5 cleanup callbacks ❗
    

---

## 🚨 This can lead to:

- Multiple API calls
    
- Memory issues (if long-lived streams)
    
- Hard-to-debug behavior
    

---

## ✅ Better Approach (Recommended)

### 🔥 Use `takeUntilDestroyed()`

```ts
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';

getTheData() {
  this.http.get<any[]>('https://jsonplaceholder.typicode.com/users')
    .pipe(
      map(users => users.map(user => ({
        name: user.name,
        email: user.email
      }))),
      takeUntilDestroyed(this.destroyRef)
    )
    .subscribe(names => {
      console.log(names);
    });
}
```

---

## 💡 Even Better (No multiple calls)

If button can be clicked multiple times, consider:

### Option 1: Disable button after click

### Option 2: Use `switchMap`

### Option 3: Store subscription and cancel previous

---

## 🎯 Interview-Level Insight

> `DestroyRef.onDestroy()` does not execute immediately after registration. It only executes when Angular destroys the associated context (component/directive). Registering it inside frequently-called methods can lead to multiple cleanup handlers being attached.

---

## 🧪 Real-world Example

Think of it like:

- `getTheData()` = placing orders 🍔
    
- `DestroyRef` = cleaning kitchen when restaurant closes
    

👉 Kitchen cleanup does NOT happen after each order  
👉 It happens when the restaurant shuts down

---

## ✅ Final Takeaway

✔ Button click → just creates subscription  
❌ Does NOT trigger destroy  
✔ Destroy happens only when component is removed  
⚠ Avoid registering `onDestroy` repeatedly inside methods

---

If you want, I can show:

- 🔁 How to cancel previous API calls on multiple clicks (very important)
    
- 🧠 `switchMap` vs `mergeMap` vs `exhaustMap` (interview favorite)
    
- ⚡ Best pattern for button-triggered HTTP calls in Angular
    

Just tell me 👍