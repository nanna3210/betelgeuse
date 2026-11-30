## 🔥 RxJS Flattening Operators: `switchMap` vs `mergeMap` vs `exhaustMap`

These three operators are **must-know for Angular interviews**—especially for HTTP calls, user events, and async flows.

---

## 🧠 First, what problem do they solve?

When you have something like:

```ts
click$ → httpCall()
```

👉 Each click triggers a new Observable  
👉 These operators decide **how to handle multiple emissions**

---

# ⚔️ Core Difference (1-line intuition)

|Operator|Behavior|
|---|---|
|**switchMap**|Cancel previous, keep latest|
|**mergeMap**|Run all in parallel|
|**exhaustMap**|Ignore new until current finishes|

---

# 🔄 Visual Understanding

## 🟢 switchMap (Latest Wins)

![Image](https://rxjs.dev/assets/images/marble-diagrams/switchMap.png)

![Image](https://s3-us-west-1.amazonaws.com/angular-university/blog-images/rxjs-map-operators/06-switchMap-2.png)

### 💡 Behavior

- New emission → **cancels previous request**
    
- Only latest result matters
    

### ✅ Use Cases

- Search autocomplete
    
- API calls on input change
    
- Route param changes
    

### ❌ Example Problem Solved

User types fast → only last API call should be active

---

## 🔵 mergeMap (Everything Runs)

![Image](https://s3-us-west-1.amazonaws.com/angular-university/blog-images/rxjs-map-operators/04-rxjs-mergeMap-2.png)

![Image](https://i.sstatic.net/iwr1H.png)

![Image](https://miro.medium.com/v2/resize%3Afit%3A1400/1%2AhAKrxNPeEvCv_w7AW-HTBw.png)

### 💡 Behavior

- All emissions → run **in parallel**
    
- No cancellation
    

### ✅ Use Cases

- Multiple independent API calls
    
- Upload multiple files
    
- Fire-and-forget operations
    

### ⚠️ Risk

- Too many parallel calls → performance issues
    

---

## 🔴 exhaustMap (Ignore New Until Done)

![Image](https://miro.medium.com/v2/resize%3Afit%3A1200/0%2AcSI4O-xTsh4OzL2Z.png)

![Image](https://rxjs.dev/assets/images/marble-diagrams/exhaustMap.png)

![Image](https://miro.medium.com/v2/0%2AyG7XtAa4TAlP4iuY.png)

### 💡 Behavior

- While one request is running → ignore new emissions
    
- Accept next only after completion
    

### ✅ Use Cases

- Prevent double-click (submit button)
    
- Login requests
    
- Payment processing
    

---

# 📦 Real Angular Examples

## 🔍 1. switchMap (Search Input)

```ts
searchInput.valueChanges.pipe(
  debounceTime(300),
  switchMap(term => this.http.get(`/api/search?q=${term}`))
).subscribe();
```

👉 Cancels previous API calls automatically

---

## 📤 2. mergeMap (Multiple Uploads)

```ts
from(files).pipe(
  mergeMap(file => this.upload(file))
).subscribe();
```

👉 All uploads happen simultaneously

---

## 🚫 3. exhaustMap (Prevent Double Submit)

```ts
fromEvent(button, 'click').pipe(
  exhaustMap(() => this.http.post('/api/order', data))
).subscribe();
```

👉 Ignores repeated clicks until request finishes

---

# 📊 Side-by-Side Comparison

|Feature|switchMap|mergeMap|exhaustMap|
|---|---|---|---|
|Cancels previous|✅ Yes|❌ No|❌ No|
|Parallel execution|❌ No|✅ Yes|❌ No|
|Ignores new emissions|❌ No|❌ No|✅ Yes|
|Best for|Search|Bulk ops|Button submit|

---

# 🧪 Real-Time Scenario (VERY IMPORTANT)

### 🧑 User clicks button 3 times quickly:

|Operator|Result|
|---|---|
|switchMap|Only last API call runs|
|mergeMap|All 3 API calls run|
|exhaustMap|Only first runs, rest ignored|

---

# 🧠 Interview Ready Answer

> `switchMap`, `mergeMap`, and `exhaustMap` are RxJS higher-order mapping operators used to handle multiple inner observables. `switchMap` cancels previous subscriptions and keeps the latest, `mergeMap` runs all observables concurrently, and `exhaustMap` ignores new emissions while one is active.

---

# 💡 When to use what (Shortcut)

- 🔍 **Search / typeahead → `switchMap`**
    
- 📦 **Parallel tasks → `mergeMap`**
    
- 🚫 **Prevent double click → `exhaustMap`**
    

---

# ⚠️ Common Tricky Interview Questions

### ❓ Why not always use `mergeMap`?

👉 Because it can flood server with parallel requests

---

### ❓ Why is `switchMap` preferred for HTTP?

👉 It avoids stale responses (race conditions)

---

### ❓ When is `exhaustMap` dangerous?

👉 When user actions should NOT be ignored (e.g., chat messages)

---

### ❓ What about `concatMap`?

👉 Queues requests → runs one after another (FIFO)

---

# 🧾 Final Note

👉 These operators are **about control over concurrency and cancellation**

If you master this, you’ve mastered **RxJS core thinking**

---

If you want next level:

- 🔥 `concatMap vs mergeMap` deep dive
    
- ⚡ Real Angular project with all 4 operators
    
- 🧠 Tricky MCQs (Deloitte / product companies)
    

Just tell me 👍