---
notion_page_id: 3f5db6aa-17a8-81f0-85ba-dc0e010bbc49
---
Yes 👍 — **signals CAN propagate across components**, but **not automatically like magic**.  
👉 You need a **shared place (usually a Service)** to hold the signal.

Let’s do a **real project-style example with file names** 👇

---

# 🧠 Big Idea

```text
Signal inside component ❌ (local only)

Signal inside service ✅ (shared across components)
```

---

# 🏗️ Example: Cart System

👉 Goal:

- Add item in one component
    
- Show updated cart in another component
    

---

# 📁 Project Structure

```text
src/
 ├── app/
 │   ├── cart.service.ts
 │   ├── add-item/
 │   │     ├── add-item.component.ts
 │   │     ├── add-item.component.html
 │   ├── cart/
 │   │     ├── cart.component.ts
 │   │     ├── cart.component.html
```

---

# 🧩 1. cart.service.ts (Shared Signal)

```ts
// cart.service.ts

import { Injectable, signal } from '@angular/core';

@Injectable({
  providedIn: 'root'
})
export class CartService {

  cart = signal<string[]>([]);

  addItem(item: string) {
    this.cart.update(items => [...items, item]);
  }
}
```

👉 This is the **single source of truth**

---

# ➕ 2. add-item.component.ts

```ts
// add-item.component.ts

import { Component } from '@angular/core';
import { CartService } from '../cart.service';

@Component({
  selector: 'app-add-item',
  templateUrl: './add-item.component.html'
})
export class AddItemComponent {

  constructor(private cartService: CartService) {}

  add() {
    this.cartService.addItem('Apple');
  }
}
```

---

# ➕ add-item.component.html

```html
<button (click)="add()">Add Apple</button>
```

---

# 🛒 3. cart.component.ts

```ts
// cart.component.ts

import { Component } from '@angular/core';
import { CartService } from '../cart.service';

@Component({
  selector: 'app-cart',
  templateUrl: './cart.component.html'
})
export class CartComponent {

  cart;

  constructor(private cartService: CartService) {
    this.cart = this.cartService.cart;
  }
}
```

---

# 🛒 cart.component.html

```html
<h3>Cart Items</h3>

<ul>
  <li *ngFor="let item of cart()">
    {{ item }}
  </li>
</ul>
```

---

# 🔥 What Happens Internally

```text
User clicks button
      ↓
Service signal updates
      ↓
Angular tracks dependency
      ↓
Cart component auto re-renders
```

---

# 🔄 Visual Flow

```text
AddItemComponent → CartService (signal update) → CartComponent auto updates
```

---

# ⚡ KEY POINT (Very Important)

👉 No need for:

- ❌ RxJS subscribe
    
- ❌ EventEmitter
    
- ❌ Manual refresh
    

👉 Angular automatically tracks signal usage

---

# 🧠 Why This Works

👉 Because both components use the **same signal instance from service**

---

# ❌ Wrong Approach (Common Mistake)

```ts
// inside component
cart = signal([]);
```

👉 This creates **separate copies per component**  
👉 No sharing ❌

---

# 🎯 Interview Ready Answer

> Signals can propagate across components when they are stored in a shared service. Multiple components can read the same signal, and Angular automatically updates all dependent components when the signal changes, without the need for subscriptions.

---

# 🔥 Pro Insight

👉 Signals + Service = **Angular's modern state management**

👉 This replaces:

```text
RxJS Subject + subscribe ❌
```

with:

```text
signal + direct usage ✅
```

---

# 🚀 If you want next level

I can show you:

- 🔥 Signal vs BehaviorSubject (side-by-side)
    
- 🧠 effect() + API call example
    
- ⚡ Full Angular architecture (frontend + Spring Boot flow)
    

Just say **“compare with RxJS”** 👍