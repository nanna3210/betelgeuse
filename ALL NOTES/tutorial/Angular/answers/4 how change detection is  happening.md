---
notion_page_id: 3f5db6aa-17a8-817a-a362-d50e131b869c
---
Got it — let’s make this **clean, simple, and structured** 👇

---

# 🧠 Angular Change Detection (Simple)

👉 **Definition:**  
Change Detection = **how Angular updates the UI when your data changes**

---

# ⚙️ Role of Zone.js (Core Idea)

👉 Angular uses **Zone.js**

### In one line:

👉 **Zone.js tells Angular → “Something changed, update UI”**

---

# 🔄 Simple Flow (Very Important)

```
User/Event/API call happens
        ↓
Zone.js detects it
        ↓
Angular runs change detection
        ↓
DOM updates automatically
```

---

# 💡 Example

```ts
setTimeout(() => {
  this.name = "Nanna";
}, 1000);
```

👉 What happens:

- `setTimeout` runs (async)
    
- Zone.js detects it
    
- Angular updates UI → `{{name}}`
    

---

# 🌳 What Angular Actually Does

- Starts from root component
    
- Checks all bindings like:
    

```html
{{name}}
```

- If value changed → update DOM
    

---

# ⚡ Default Behavior

👉 Angular checks **everything (all components)**  
✔ Safe  
❌ Can be slow in big apps

---

# 🚀 Optimization: OnPush (IMPORTANT)

```ts
@Component({
  changeDetection: ChangeDetectionStrategy.OnPush
})
```

### Now Angular updates ONLY when:

- Input reference changes
    
- Event happens
    
- Observable emits
    

---

# 🔥 Key Concept (Most Important)

👉 Angular checks **reference, not deep object**

❌ Won’t work:

```ts
user.name = "Nanna";
```

✅ Works:

```ts
user = { ...user, name: "Nanna" };
```

---

# 🧠 Real Example (Your Project)

```ts
this.http.get("/bookings").subscribe(data => {
  this.bookings = data;
});
```

👉 Flow:

- API call finishes
    
- Zone.js detects it
    
- Angular updates UI
    

---

# 🎯 Interview Answer (Short & Perfect)

👉

- Angular uses Zone.js to track async events
    
- When something changes, Angular runs change detection
    
- It checks component tree and updates DOM
    
- Default checks everything
    
- OnPush improves performance by checking only when needed
    

---

# ❓ 3 Common Questions

### 1. Does Angular use Virtual DOM?

👉 ❌ No

### 2. What triggers change detection?

👉 Async events (click, HTTP, timers)

### 3. Why OnPush?

👉 Better performance

---

# 🧩 One-Line Summary

👉 **Zone.js detects changes → Angular updates UI**

---

If you want, next I can make it even clearer with:

✅ One real debugging example (why UI not updating)  
✅ Signals vs Zone.js (new Angular way — super important)