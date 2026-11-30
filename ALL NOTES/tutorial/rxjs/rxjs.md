---
notion_page_id: 3f5db6aa-17a8-81a0-b3a2-e903e58ca757
---
Alright — let’s **remove the confusion completely** by showing you the **actual architecture of RxJS core pieces** in a clean, layered way.

I’ll keep it **close to real RxJS design**, but simplified so it’s crystal clear.

---

# 🧠 1. High-Level Architecture

```text
Observable
   │
   ▼
Subscriber (extends Subscription, implements Observer)
   │
   ▼
Observer (your object passed to subscribe)
```

---

# 🧩 2. Core Interfaces & Classes

---

## 🔹 1. Observer Interface (Pure Contract)

```ts
interface Observer<T> {
  next(value: T): void;
  error(err: any): void;
  complete(): void;
}
```

👉 This is just a **contract (no implementation)**

---

## 🔹 2. Subscription Class (Lifecycle Manager)

```ts
class Subscription {
  closed: boolean = false;

  unsubscribe(): void {
    this.closed = true;
    // cleanup logic
  }

  add(teardown: () => void): void {
    // manage child subscriptions
  }
}
```

👉 Handles **cleanup & lifecycle**

---

## 🔹 3. Subscriber Class (🔥 Core Piece)

```ts
class Subscriber<T> extends Subscription implements Observer<T> {

  constructor(private destination?: Observer<T>) {
    super();
  }

  next(value: T): void {
    if (!this.closed) {
      this.destination?.next(value);
    }
  }

  error(err: any): void {
    if (!this.closed) {
      this.closed = true;
      this.destination?.error(err);
      this.unsubscribe();
    }
  }

  complete(): void {
    if (!this.closed) {
      this.closed = true;
      this.destination?.complete();
      this.unsubscribe();
    }
  }
}
```

---

## 🔥 Key Understanding

👉 `Subscriber` is:

- ✅ **Observer implementation**
    
- ✅ **Subscription extension**
    
- ✅ **Bridge between Observable and Observer**
    

---

# 🔹 4. Observable Class

```ts
class Observable<T> {

  constructor(
    private _subscribe: (subscriber: Subscriber<T>) => void
  ) {}

  subscribe(observer: Observer<T>): Subscription {

    const subscriber = new Subscriber(observer);

    this._subscribe(subscriber);

    return subscriber;
  }
}
```

---

# 🔁 3. Full Flow (Step-by-Step)

### 🧪 Your Code

```ts
const obs$ = new Observable<number>((subscriber) => {
  subscriber.next(1);
  subscriber.complete();
});

obs$.subscribe({
  next: v => console.log(v),
  complete: () => console.log('done')
});
```

---

## ⚡ What Happens Internally

```text
1. You call subscribe()
2. RxJS creates Subscriber
3. Subscriber wraps your Observer
4. Observable calls your function with Subscriber
5. subscriber.next() → forwards to your observer.next()
6. subscriber.complete() → forwards + unsubscribe()
```

---

# 📊 Relationship Table (VERY IMPORTANT)

|Type|Kind|Responsibility|
|---|---|---|
|Observer|Interface|Defines next/error/complete|
|Subscription|Class|Handles unsubscribe|
|Subscriber|Class|Combines Observer + Subscription|
|Observable|Class|Produces data|

---

# 🧠 Mental Model (No More Confusion)

```text
Observer → what to do
Subscriber → how to deliver + control lifecycle
Observable → where data comes from
```

---

# 🔥 Real-World Analogy

|Concept|Real Life|
|---|---|
|Observable|YouTube Live Stream|
|Observer|Viewer|
|Subscriber|YouTube App (handles stream + controls)|
|Subscription|"Unsubscribe" button|

---

# ⚠️ Common Confusion Cleared

### ❌ "Subscriber is just Observer"

👉 WRONG

### ✅ Correct:

👉 Subscriber = Observer + Subscription

---

# 🧪 Bonus: Teardown Logic

```ts
const obs$ = new Observable((subscriber) => {

  const id = setInterval(() => {
    subscriber.next('tick');
  }, 1000);

  return () => {
    clearInterval(id);
    console.log('cleanup');
  };
});
```

👉 That return function is added to:

```ts
subscriber.add(teardown);
```

---

# 🎯 Interview-Ready Answer

👉 **Explain RxJS architecture**

RxJS consists of Observables that produce data, Observers that consume data, and Subscribers that act as a bridge by implementing the Observer interface and extending Subscription to manage lifecycle and unsubscription.

---

# 💡 Pro Insight (Senior Level)

👉 Every operator (`map`, `switchMap`) internally:

- Creates a **new Observable**
    
- Creates a **new Subscriber**
    
- Chains them together
    

---

# 🚀 If You Want Next Level

I can show you:

✅ Operator internal implementation (map, switchMap 🔥)  
✅ How Angular HttpClient uses Observable internally  
✅ Signals vs RxJS architecture comparison  
✅ Mermaid diagram of full RxJS pipeline

Just tell me 👍