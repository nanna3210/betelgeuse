---
notion_page_id: 3f5db6aa-17a8-8145-b7c4-f998b01e0810
---
Short answer: **❌ No — change detection is NOT only triggered by async calls.**

---

# 🧠 What Actually Triggers Change Detection?

Angular runs change detection whenever it thinks **“something might have changed”**.

## ✅ 1. User Events (Most Common)

```html
<button (click)="updateName()">Click</button>
```

```ts
updateName() {
  this.name = "Nanna";
}
```

👉 Click → Angular runs change detection  
👉 **No async needed**

---

## ✅ 2. Async Operations (Zone.js handles these)

- `setTimeout`
    
- HTTP calls
    
- Promises / Observables
    

```ts
setTimeout(() => {
  this.name = "Nanna";
}, 1000);
```

👉 Here **Zone.js** helps Angular detect it

---

## ✅ 3. Input Changes (Parent → Child)

```ts
@Input() user: User;
```

👉 When parent sends new data → child updates  
👉 Change detection runs

---

## ✅ 4. Manual Trigger (Rare but important)

```ts
constructor(private cd: ChangeDetectorRef) {}

this.cd.detectChanges();
```

---

## ✅ 5. Observable with async pipe

```html
<div *ngIf="user$ | async as user">
  {{ user.name }}
</div>
```

👉 When observable emits → Angular updates UI

---

# ⚠️ Important Insight

👉 Angular does **NOT wait for async only**

It runs change detection on:

- Events ✅
    
- Sync code (inside Angular context) ✅
    
- Async code (via Zone.js) ✅
    

---

# 🚨 When Change Detection DOES NOT Run

This is where people get confused 👇

## ❌ Outside Angular Zone

```ts
setTimeout(() => {
  this.name = "Nanna";
}, 1000);
```

👉 Normally works  
BUT if run **outside Angular zone**, UI won’t update

---

## ❌ OnPush + No Reference Change

```ts
user.name = "Nanna"; // ❌ no update
```

👉 Because reference didn’t change

---

# 🎯 Clean Mental Model

👉 Angular triggers change detection when:

> “Something happened that _might_ change UI”

That includes:

- Clicks
    
- Inputs
    
- API calls
    
- Timers
    
- Observables
    

---

# 🧠 Interview Answer (Perfect)

👉  
“No, change detection is not only triggered by async calls. It is triggered by user events, input changes, async operations (tracked by Zone.js), and manual triggers. Async is just one of the triggers.”

---

# 🧩 One-Line Summary

👉 **Async is one trigger, not the only trigger**

---

If you want next (this is where people struggle most):

👉 I can show **why sometimes UI doesn’t update (real bug scenario)**  
👉 Or explain **NgZone (inside vs outside Angular)** — very important for senior interviews