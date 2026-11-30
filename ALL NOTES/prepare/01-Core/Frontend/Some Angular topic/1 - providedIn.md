---
notion_page_id: 3f5db6aa-17a8-814e-a6e3-c1e443d67ae8
---
Good one, Nav — let’s clear up exactly what the `providedIn` parameter is and what values you can give it.

---

## 🔹 `providedIn` Parameter

When you decorate a class with `@Injectable()`, you can tell Angular **where to register the service** in the dependency injection system. That’s what the `providedIn` parameter does.

### Common values you’ll see:

1. **providedIn: 'root'**
    
    - Registers the service in the **application root injector**.
    - One global singleton instance shared everywhere in the app.
    - Most common and recommended.
2. **providedIn: 'platform'**
    
    - Registers the service at the **platform injector**.
    - Useful if you have multiple Angular apps running on the same page and want them to share one service instance.
3. **providedIn: 'any'**
    
    - Creates a **new instance per lazy‑loaded module**.
    - Each lazy module gets its own copy of the service.
    - Good for isolating state between modules.
4. **providedIn: MyModule** (actual NgModule class reference, not a string)
    
    - Registers the service in the injector of that specific NgModule.
    - Only components declared in that module can inject it.
    - Each module instance gets its own service instance.

---

## 🔹 Important Note

- You **cannot** give a component here.
- `providedIn` only accepts:
    - `'root'`, `'platform'`, `'any'` (special keywords), or
    - a **NgModule class reference** (like `MyModule`).

So if you write `providedIn: 'myModule'` as a string, that’s actually **invalid**. The correct usage would be:

```ts
@Injectable({ providedIn: MyModule })
export class MyService {}
```

---

## 📊 Quick Summary

- **root** → global singleton.
- **platform** → shared across multiple Angular apps.
- **any** → new instance per lazy module.
- **NgModule class** → scoped to that module’s injector.
- ❌ You cannot use a component here.

---

Would you like me to show you a **code comparison** of all four cases (`root`, `platform`, `any`, and `NgModule`) so you can see how the service behaves differently in practice?