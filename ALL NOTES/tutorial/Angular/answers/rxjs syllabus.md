---
notion_page_id: 3f5db6aa-17a8-81db-beba-ead02c7eb5c7
---
Here’s a **clear, structured syllabus to master RxJS** (especially useful for your Angular work). I’ll take you from **zero → advanced → real-world usage**.

---

# 🚀 RxJS Complete Learning Roadmap

## 🟢 1. Foundations (Must Start Here)

### 📌 What is RxJS?

- Reactive programming
    
- Streams & async data
    
- Push vs Pull concept
    

### 📌 Core Concepts

- Observable
    
- Observer
    
- Subscription
    
- Execution flow
    

### 📌 Basic Example

```ts
import { Observable } from 'rxjs';

const obs$ = new Observable(subscriber => {
  subscriber.next(1);
  subscriber.next(2);
  subscriber.complete();
});

obs$.subscribe({
  next: val => console.log(val),
  complete: () => console.log('done')
});
```

---

## 🟡 2. Creating Observables

### 📌 Creation Operators

- `of()`
    
- `from()`
    
- `fromEvent()`
    
- `interval()`
    
- `timer()`
    

👉 Example:

```ts
import { of, from } from 'rxjs';

of(1,2,3).subscribe(console.log);

from([10,20,30]).subscribe(console.log);
```

---

## 🟠 3. Operators (🔥 MOST IMPORTANT)

Operators are the **heart of RxJS**.

### 🔹 Transformation Operators

- `map`
    
- `switchMap`
    
- `concatMap`
    
- `mergeMap`
    

### 🔹 Filtering Operators

- `filter`
    
- `debounceTime`
    
- `distinctUntilChanged`
    

### 🔹 Utility Operators

- `tap`
    
- `finalize`
    

👉 Example:

```ts
import { of } from 'rxjs';
import { map, filter } from 'rxjs/operators';

of(1,2,3,4,5)
  .pipe(
    filter(x => x % 2 === 0),
    map(x => x * 10)
  )
  .subscribe(console.log);
```

---

## 🔵 4. Subjects (Multicasting)

### 📌 Types of Subjects

- Subject
    
- BehaviorSubject
    
- ReplaySubject
    
- AsyncSubject
    

👉 Example:

```ts
import { BehaviorSubject } from 'rxjs';

const subject = new BehaviorSubject(0);

subject.subscribe(val => console.log('A:', val));
subject.next(1);
subject.subscribe(val => console.log('B:', val));
```

---

## 🟣 5. Handling Async & HTTP (Angular Use Case)

### 📌 HTTP with RxJS

- Angular HttpClient returns Observables
    

```ts
this.http.get('/api/data')
  .pipe(
    map(res => res),
    catchError(err => of([]))
  )
  .subscribe();
```

### 📌 Important Operators

- `switchMap` (API chaining 🔥)
    
- `forkJoin`
    
- `combineLatest`
    

---

## 🔴 6. Error Handling

- `catchError`
    
- `retry`
    
- `retryWhen`
    

```ts
.pipe(
  retry(2),
  catchError(err => of('Error handled'))
)
```

---

## ⚫ 7. Advanced Concepts

### 📌 Multicasting & Sharing

- `share`
    
- `shareReplay`
    

### 📌 Cold vs Hot Observables

- Cold → each subscriber gets fresh data
    
- Hot → shared data stream
    

### 📌 Scheduler (Advanced)

- Async scheduling
    
- Performance tuning
    

---

## ⚡ 8. RxJS in Angular (VERY IMPORTANT)

### 📌 Common Use Cases

- Form value changes
    
- HTTP calls
    
- State management
    
- Event handling
    

👉 Example:

```ts
this.searchControl.valueChanges
  .pipe(
    debounceTime(300),
    distinctUntilChanged(),
    switchMap(val => this.api.search(val))
  )
  .subscribe();
```

---

## 🧠 9. Real-World Patterns

### 📌 Auto Search (Debounce)

### 📌 API Polling

### 📌 Caching with `shareReplay`

### 📌 Cancel previous API calls (`switchMap`)

---

## 🏁 10. Master Level Topics

- Custom Operators
    
- Writing your own Observables
    
- RxJS with Signals (Angular modern)
    
- Performance optimization
    

---

# 📊 Learning Timeline (Practical)

|Week|Focus|
|---|---|
|Week 1|Basics + Observables|
|Week 2|Operators (map, filter, switchMap 🔥)|
|Week 3|Subjects + Angular HTTP|
|Week 4|Advanced + Real-world projects|

---

# 🧪 Practice Ideas (Must Do)

- Build search with debounce
    
- API chaining (user → orders → payments)
    
- Chat system using Subject
    
- Live data dashboard
    

---

# 🎯 Interview-Ready Summary

👉 **What is RxJS?**  
RxJS is a library for handling asynchronous data using Observables and functional operators.

👉 **Why use it?**

- Manage async easily
    
- Avoid callback hell
    
- Powerful data transformations
    

👉 **Most Important Operators**

- `map`, `filter`, `switchMap`, `mergeMap`, `debounceTime`
    

---

# ❗ Common Mistakes

- ❌ Nested subscriptions (avoid!)
    
- ❌ Not unsubscribing
    
- ❌ Using wrong operator (`mergeMap` vs `switchMap`)
    

---

# 💡 Pro Tip (Angular Dev Like You)

Since you're working with Angular:

👉 Focus heavily on:

- `switchMap`
    
- `debounceTime`
    
- `BehaviorSubject`
    
- `shareReplay`
    

These are used **daily in real projects**

---

If you want next level, I can give you:

✅ Mermaid diagrams (RxJS flow, switchMap vs mergeMap)  
✅ Real Angular project structure using RxJS  
✅ 50+ interview questions  
✅ Hands-on mini project

Just tell me 👍