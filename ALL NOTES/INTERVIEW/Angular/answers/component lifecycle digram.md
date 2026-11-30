---
notion_page_id: 3f5db6aa-17a8-81aa-bbbb-cbcca46b674f
---
Here’s a **clean Mermaid diagram** showing **exactly when each Angular lifecycle hook is triggered** 👇

---

```mermaid
sequenceDiagram
    participant Angular
    participant Component

    Angular->>Component: constructor()

    Angular->>Component: ngOnChanges() (if @Input present)
    Angular->>Component: ngOnInit()

    loop Change Detection Cycle
        Angular->>Component: ngDoCheck()
        Angular->>Component: ngAfterContentInit() (only once)
        Angular->>Component: ngAfterContentChecked()
        Angular->>Component: ngAfterViewInit() (only once)
        Angular->>Component: ngAfterViewChecked()
    end

    Note over Angular,Component: Subsequent Updates
    Angular->>Component: ngOnChanges() (if input changes)
    Angular->>Component: ngDoCheck()
    Angular->>Component: ngAfterContentChecked()
    Angular->>Component: ngAfterViewChecked()

    Angular->>Component: ngOnDestroy()
```

---

# 🧠 How to Read This

### 🚀 Initial Load

1. `constructor`
    
2. `ngOnChanges` (if inputs exist)
    
3. `ngOnInit`
    
4. First change detection cycle:
    
    - `ngDoCheck`
        
    - `ngAfterContentInit` (once)
        
    - `ngAfterContentChecked`
        
    - `ngAfterViewInit` (once)
        
    - `ngAfterViewChecked`
        

---

### 🔄 On Every Update (like button click / data change)

- `ngOnChanges` (if @Input changes)
    
- `ngDoCheck`
    
- `ngAfterContentChecked`
    
- `ngAfterViewChecked`
    

---

### ❌ On Destroy

- `ngOnDestroy`
    

---

# 🔥 Key Insight (Interview Gold)

👉 Hooks marked **“only once”**:

- `ngOnInit`
    
- `ngAfterContentInit`
    
- `ngAfterViewInit`
    

👉 Hooks called **frequently**:

- `ngDoCheck`
    
- `ngAfterContentChecked`
    
- `ngAfterViewChecked`
    

---

If you want, I can give you:

- 🔥 **visual DOM-level explanation**
    
- 🧠 **exact internal Angular change detection flow**
    
- ⚡ **real debugging example (why UI updates happen)**
    

Just say **“deep dive”** 🚀
Perfect—this is where most people finally _“get”_ Angular lifecycle 🔥  
Let’s see it at the **DOM (actual HTML rendering) level**.

---

# 🧠 Big Idea

In **Angular**:

👉 Angular doesn’t just “run hooks” randomly  
👉 It **builds → inserts → checks → updates → destroys the DOM**

---

# 🧱 Visual DOM Lifecycle (Step-by-step)

```mermaid
flowchart TD

A[Component Class Created] --> B[constructor()]
B --> C[Inputs Set from Parent]
C --> D[ngOnChanges()]
D --> E[ngOnInit()]

E --> F[Template Rendered to DOM]
F --> G[ngAfterContentInit()]
G --> H[ngAfterContentChecked()]
H --> I[ngAfterViewInit()]
I --> J[ngAfterViewChecked()]

J --> K[User Interaction / Data Change]

K --> L[Change Detection Runs]
L --> M[ngDoCheck()]
M --> N[DOM Updates]
N --> O[ngAfterContentChecked()]
O --> P[ngAfterViewChecked()]

P --> Q[Component Removed]
Q --> R[ngOnDestroy()]
```

---

# 🔍 Let’s Walk Through It Like Real UI

---

## 🟢 1. Component Created (No DOM yet)

```ts
constructor() {}
```

👉 At this point:

- ❌ No HTML rendered
    
- ❌ No DOM access
    

Think:

> “Component exists in memory only”

---

## 🔵 2. Inputs arrive from Parent

```html
<app-child [name]="userName"></app-child>
```

👉 Now:

- Angular sets input values
    
- Then triggers:
    

```ts
ngOnChanges()
```

---

## 🟡 3. Initialization Phase

```ts
ngOnInit()
```

👉 Now:

- Good time to call API
    
- Prepare data
    

---

## 🟣 4. DOM is CREATED 🧱

👉 Angular now:

- Takes your template:
    

```html
<h1>{{name}}</h1>
```

- Converts it into **real DOM**
    

---

## 🟠 5. Content Projection Phase

```html
<app-card>
  <p>Hello</p>
</app-card>
```

👉 `<ng-content>` is processed

Hooks:

```ts
ngAfterContentInit()
ngAfterContentChecked()
```

---

## 🔴 6. View Initialized (DOM READY) 🔥

```ts
ngAfterViewInit()
```

👉 NOW you can:

- Access DOM
    
- Use `@ViewChild`
    

```ts
@ViewChild('btn') button!: ElementRef;
```

---

## 🔁 7. Change Detection Cycle

Whenever:

- Button click
    
- API response
    
- State change
    

👉 Angular runs:

```ts
ngDoCheck()
```

Then:

👉 DOM is UPDATED

Example:

```html
<h1>{{count}}</h1>
```

count = 1 → 2 → DOM updates automatically

---

## 🔄 8. After Update Hooks

```ts
ngAfterContentChecked()
ngAfterViewChecked()
```

👉 These confirm:

- DOM is updated
    
- View is stable
    

---

## ❌ 9. Component Destroyed

Example:

```html
<app-child *ngIf="false"></app-child>
```

👉 Angular:

- Removes DOM
    
- Calls:
    

```ts
ngOnDestroy()
```

👉 Cleanup here:

- unsubscribe
    
- clear timers
    

---

# 🧠 Real DOM Timeline (SUPER IMPORTANT)

```mermaid
sequenceDiagram
    participant Angular
    participant DOM

    Angular->>DOM: Create elements (template render)
    Angular->>DOM: Insert into page
    Angular->>DOM: Update bindings {{data}}
    Angular->>DOM: Re-render on changes
    Angular->>DOM: Remove elements on destroy
```

---

# 🔥 Key Insight (This is GOLD)

👉 Angular lifecycle = **DOM lifecycle**

|Phase|What happens|
|---|---|
|Init|Data ready|
|Render|DOM created|
|Check|Changes tracked|
|Update|DOM updated|
|Destroy|DOM removed|

---

# ⚠️ Common Mistake (Very Important)

❌ Accessing DOM too early:

```ts
ngOnInit() {
  console.log(this.button); // ❌ undefined
}
```

✅ Correct:

```ts
ngAfterViewInit() {
  console.log(this.button); // ✅ works
}
```

---

# 🎯 Interview Ready Answer

> Angular lifecycle hooks are tightly coupled with DOM rendering. Initially, the component is created in memory, then inputs are set, followed by template rendering into the DOM. Hooks like ngAfterViewInit allow DOM access, while change detection updates the DOM dynamically. Finally, ngOnDestroy is used to clean up when the DOM is removed.

---

# 🧠 Final Mental Model

👉 Think like this:

```
Memory → Data → DOM Create → DOM Update → DOM Destroy
```

---

If you want next level 🚀  
I can show you:

- 🔥 Change Detection (Zone.js, Signals)
    
- 🧠 Why Angular checks multiple times
    
- ⚡ Debugging lifecycle in real app
    

Just say **“deep dive CD”** 👍