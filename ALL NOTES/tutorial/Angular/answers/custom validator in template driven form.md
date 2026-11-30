---
notion_page_id: 3f5db6aa-17a8-81b3-89b1-ff3b8eac1908
---
Ahhh now we’re getting spicy 🌶️ — **custom validation time!**

You want:

> ✅ Name must contain `"cof"`  
> ❌ Otherwise → invalid

Let’s do this cleanly in **Template-Driven Forms** 👇

---

# 🧠 Option 1: Quick & Dirty (Pattern Validator)

If `"cof"` can appear **anywhere**:

```html
<input
  type="text"
  name="name"
  [(ngModel)]="user.name"
  required
  pattern=".*cof.*"
  #name="ngModel"
/>

<small *ngIf="name.errors?.['pattern']">
  Name must contain "cof"
</small>
```

---

## 🔍 How it works

- `.*` → anything before
    
- `cof` → required substring
    
- `.*` → anything after
    

👉 So:

- `coffee` ✅
    
- `mycofuser` ✅
    
- `hello` ❌
    

---

# ⚠️ Limitation

- Case-sensitive (`COF` ❌)
    
- Not flexible logic
    

---

# 🚀 Option 2: Proper Angular Custom Validator (BEST PRACTICE)

Now we go pro-level 😎

---

## 🧱 Step 1: Create Directive

```ts
import { Directive } from '@angular/core';
import { NG_VALIDATORS, Validator, AbstractControl } from '@angular/forms';

@Directive({
  selector: '[containsCof]',
  providers: [
    {
      provide: NG_VALIDATORS,
      useExisting: ContainsCofValidator,
      multi: true
    }
  ]
})
export class ContainsCofValidator implements Validator {

  validate(control: AbstractControl) {
    const value = control.value || '';

    if (!value.includes('cof')) {
      return { containsCof: true };
    }

    return null;
  }
}
```

---

## 🧱 Step 2: Use in HTML

```html
<input
  type="text"
  name="name"
  [(ngModel)]="user.name"
  required
  containsCof
  #name="ngModel"
/>

<small *ngIf="name.errors?.['containsCof']">
  Name must contain "cof"
</small>
```

---

# 🔥 Bonus (Case Insensitive)

Upgrade validator:

```ts
if (!value.toLowerCase().includes('cof')) {
```

👉 Now:

- `COFEE` ✅
    
- `Coffee` ✅
    

---

# ⚡ Real-Time Example

|Input|Result|
|---|---|
|coffee|✅|
|Cofee|✅ (case-insensitive)|
|tea|❌|
|code|❌|

---

# 🎯 Interview-Ready Answer

> We can enforce custom validation in template-driven forms either using the `pattern` attribute for simple cases or by creating a custom directive that implements the `Validator` interface and registers itself using `NG_VALIDATORS`.

---

# 🧠 Pro Insight (Important)

|Approach|Use When|
|---|---|
|`pattern`|Simple string rules|
|Custom directive|Complex logic|
|Reactive Forms|Enterprise apps|

---

# 😏 Little Trap Interviewers Ask

👉 _“Can we pass dynamic values to validator?”_

✔ Yes — using `@Input()` inside directive

---

If you want next:  
🔥 Dynamic validator → `"must contain user role name"`  
🔥 Combine multiple custom validators  
🔥 Same thing in Reactive Forms (cleaner + powerful)