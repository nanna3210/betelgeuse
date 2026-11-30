---
notion_page_id: 3f5db6aa-17a8-81df-b81b-eb5dc7042d87
---
Alright Nanna — let’s go **deep and crystal clear** on Angular Component Lifecycle 🚀  
This is **VERY important for interviews + real projects**.

---

# 🧠 What is Component Lifecycle?

In **Angular**:

> **Component Lifecycle = different stages a component goes through from creation → update → destruction**

---

## 🔄 Full Lifecycle Flow (Big Picture)

```mermaid
flowchart TD
A[Constructor] --> B[ngOnChanges]
B --> C[ngOnInit]
C --> D[ngDoCheck]
D --> E[ngAfterContentInit]
E --> F[ngAfterContentChecked]
F --> G[ngAfterViewInit]
G --> H[ngAfterViewChecked]
H --> I[ngOnDestroy]
```

---

# ⚙️ Lifecycle Hooks (One by One)

---

## 1️⃣ Constructor

```ts
constructor() {
  console.log("Constructor called");
}
```

### 💡 Purpose:

- Dependency Injection
    
- Basic initialization
    

### ⚠️ Important:

❌ Don’t put business logic here

---

## 2️⃣ ngOnChanges()

```ts
ngOnChanges(changes: SimpleChanges) {
  console.log(changes);
}
```

### 💡 When it runs:

- When **@Input() values change**
    

### ✅ Use:

- React to input changes from parent
    

---

## 3️⃣ ngOnInit() ⭐ (Most Important)

```ts
ngOnInit() {
  console.log("Component initialized");
}
```

### 💡 When:

- After first render
    

### ✅ Use:

- API calls
    
- Initial data load
    

---

## 4️⃣ ngDoCheck()

```ts
ngDoCheck() {
  console.log("Change detection running");
}
```

### 💡 When:

- Every change detection cycle
    

### ⚠️ Warning:

- Runs VERY frequently → performance impact
    

---

## 5️⃣ ngAfterContentInit()

```ts
ngAfterContentInit() {
  console.log("Content initialized");
}
```

### 💡 Content = `<ng-content>`

- When projected content is initialized
    

---

## 6️⃣ ngAfterContentChecked()

```ts
ngAfterContentChecked() {
  console.log("Content checked");
}
```

- Runs after every content check
    

---

## 7️⃣ ngAfterViewInit() ⭐

```ts
ngAfterViewInit() {
  console.log("View initialized");
}
```

### 💡 View = component template

### ✅ Use:

- Access DOM elements
    
- `@ViewChild`
    

---

## 8️⃣ ngAfterViewChecked()

```ts
ngAfterViewChecked() {
  console.log("View checked");
}
```

- Runs after every view check
    

---

## 9️⃣ ngOnDestroy() ⭐ (Very Important)

```ts
ngOnDestroy() {
  console.log("Component destroyed");
}
```

### ✅ Use:

- Cleanup:
    
    - Unsubscribe Observables
        
    - Remove timers
        

---

# 🔥 Real Example (Interview Level)

```ts
@Component({...})
export class DemoComponent implements OnInit, OnDestroy {

  constructor(private service: UserService) {
    console.log("Constructor");
  }

  ngOnInit() {
    console.log("ngOnInit");
  }

  ngOnDestroy() {
    console.log("Cleanup done");
  }
}
```

---

# 🧠 Real-Time Use Cases

|Hook|Real Use|
|---|---|
|ngOnInit|API call|
|ngOnChanges|React to input|
|ngAfterViewInit|Access DOM|
|ngOnDestroy|Cleanup|

---

# ⚡ Execution Order (IMPORTANT)

### First Load:

```
Constructor
→ ngOnChanges
→ ngOnInit
→ ngDoCheck
→ ngAfterContentInit
→ ngAfterContentChecked
→ ngAfterViewInit
→ ngAfterViewChecked
```

### On Updates:

```
ngOnChanges
→ ngDoCheck
→ ngAfterContentChecked
→ ngAfterViewChecked
```

### On Destroy:

```
ngOnDestroy
```

---

# 🎯 Interview Ready Answer

> Angular component lifecycle consists of a series of hooks that are executed from the creation to destruction of a component. These include ngOnInit for initialization, ngOnChanges for input changes, ngAfterViewInit for DOM access, and ngOnDestroy for cleanup. These hooks help manage component behavior efficiently.

---

# ⚠️ Common Mistakes

❌ Doing API calls in constructor  
❌ Forgetting unsubscribe → memory leak  
❌ Using ngDoCheck unnecessarily

---

# 🔥 Pro Insight (VERY IMPORTANT)

👉 Most used hooks in real projects:

- **ngOnInit**
    
- **ngOnChanges**
    
- **ngAfterViewInit**
    
- **ngOnDestroy**
    

👉 Others are rarely used unless needed

---

# 🧠 Easy Memory Trick

👉 Think like this:

- **Init phase** → ngOnInit
    
- **Change phase** → ngOnChanges
    
- **View ready** → ngAfterViewInit
    
- **Destroy phase** → ngOnDestroy
    

---

If you want next level 🚀  
I can teach:

- 🔥 Change Detection (VERY important)
    
- 🧠 Signals + Lifecycle connection
    
- ⚡ Real project example with API + lifecycle
    

Just say **“next”** 👍