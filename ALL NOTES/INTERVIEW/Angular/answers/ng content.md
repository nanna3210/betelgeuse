---
notion_page_id: 3f5db6aa-17a8-8112-9790-c88cb5f68b53
---
That line:

```html
<ng-content />
```

is one of the **most important concepts in Angular** — it’s called **Content Projection**.

---

# 🧠 What `<ng-content />` means

👉 It acts like a **placeholder** inside your component where **external content will be inserted**.

Think of it like:

> "Hey Angular, whatever is written _inside my component tag_, put it here."

---

# 📦 Real Example

## 1️⃣ Your `card-component.html`

```html
<div class="card">
  <ng-content></ng-content>
</div>
```

---

## 2️⃣ Using the component somewhere

```html
<app-card>
  <h2>Hello Nanna</h2>
  <p>This is inside the card</p>
</app-card>
```

---

## 🔥 Final Render in Browser

```html
<div class="card">
  <h2>Hello Nanna</h2>
  <p>This is inside the card</p>
</div>
```

---

# 💡 Simple Analogy

Imagine `<ng-content>` like a **USB port 🔌**

- Your component = device
    
- `<ng-content>` = slot
    
- Parent HTML = data you plug in
    

---

# 🧩 Why we use it

- Reusable UI components (cards, modals, layouts)
    
- Flexible design
    
- Avoid hardcoding content inside components
    

---

# ⚡ Advanced (Interview Favorite)

You can have **multiple slots** using `select`

```html
<ng-content select="h1"></ng-content>
<ng-content select="p"></ng-content>
```

Usage:

```html
<app-card>
  <h1>Title</h1>
  <p>Description</p>
</app-card>
```

---

# 🧠 Interview Answer (Perfect)

> `<ng-content>` is used for content projection in Angular.  
> It allows a component to display content provided by its parent component, making components more reusable and flexible.

---

# ⚠️ Important Notes

- It is processed at compile time (not runtime like `*ngIf`)
    
- You **cannot dynamically add/remove `<ng-content>`**
    
- Works only with Angular components (not plain HTML templates)
    

---

# 🚀 Real-world Use Case

- Card UI
    
- Dialog / Modal
    
- Layout components
    
- Wrapper components
    

---

If you want, I can show:  
✅ Multi-slot projection (header/body/footer)  
✅ Difference between `ng-content` vs `ng-template` (VERY important)  
✅ Real Angular project example with styling

Just tell me 👍