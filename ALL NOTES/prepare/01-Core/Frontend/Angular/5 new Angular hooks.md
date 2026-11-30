---
notion_page_id: 3f5db6aa-17a8-81e0-94e8-f4d5685f4cd7
---
**Modern Angular (v17+) lifecycle hooks define the sequence of events from component creation to destruction. The most important ones are `constructor`, `ngOnInit`, `ngOnChanges`, `ngAfterViewInit`, and `ngOnDestroy`, with newer additions like `afterNextRender` and `afterEveryRender` for DOM rendering events.** [angular.dev](https://angular.dev/guide/components/lifecycle) [Angular](https://angular.io/guide/lifecycle-hooks)

---

## 🔄 Full Lifecycle Flow

### 1. **Creation**

- **constructor** → Standard TypeScript constructor, runs when Angular instantiates the component.
    - Used for dependency injection, not heavy logic.

---

### 2. **Initialization**

- **ngOnInit** → Runs once after inputs are set. Best place for initialization logic (fetch data, start timers).
- **ngOnChanges** → Runs whenever input properties change. Receives a `SimpleChanges` object with old/new values.

---

### 3. **Change Detection**

- **ngDoCheck** → Called during every change detection cycle. Lets you implement custom change detection logic.
- **ngAfterContentInit** → Runs once after external content (like `<ng-content>`) is projected into the component.
- **ngAfterContentChecked** → Runs after every check of projected content.

---

### 4. **View Initialization**

- **ngAfterViewInit** → Runs once after the component’s view and child views are initialized. Best place to access `@ViewChild` DOM elements.
- **ngAfterViewChecked** → Runs after every check of the component’s view.

---

### 5. **Rendering Hooks (New in Angular 17+)**

- **afterNextRender** → Runs once after the next full DOM render cycle. Useful for one‑time DOM operations.
- **afterEveryRender** → Runs after every DOM render cycle. Useful for repeated DOM updates or analytics.

---

### 6. **Destruction**

- **ngOnDestroy** → Runs once before the component is destroyed.
    - Best place to clean up subscriptions, event listeners, or timers to prevent memory leaks.

---

## 📊 Lifecycle Hook Summary Table

|**Hook**|**When it Runs**|**Best Use Case**|
|---|---|---|
|**constructor**|On component instantiation|Inject services|
|**ngOnInit**|After inputs set (once)|Initialization logic|
|**ngOnChanges**|On input property changes|React to input updates|
|**ngDoCheck**|Every change detection cycle|Custom change detection|
|**ngAfterContentInit**|After content projection (once)|Setup projected content|
|**ngAfterContentChecked**|After every content check|Respond to content changes|
|**ngAfterViewInit**|After view init (once)|Access `@ViewChild` DOM refs|
|**ngAfterViewChecked**|After every view check|Respond to view changes|
|**afterNextRender**|After next DOM render (once)|One‑time DOM work|
|**afterEveryRender**|After every DOM render|Analytics, repeated DOM ops|
|**ngOnDestroy**|Before component destruction|Cleanup resources|

---

## ⚠️ Key Best Practices

- **Constructor** → only for DI, avoid logic.
- **ngOnInit** → main setup logic.
- **ngOnDestroy** → always clean up subscriptions/timers.
- **Signals + async pipe** → reduce need for manual cleanup.
- Avoid heavy work in **ngOnChanges** or **ngDoCheck** (performance impact). [W3School](https://www.w3schools.com/angular/angular_lifecycle.asp)

---

Would you like me to create a **visual timeline diagram** showing the exact order these hooks fire, so you can see the flow from `constructor` → `ngOnInit` → render → destroy?