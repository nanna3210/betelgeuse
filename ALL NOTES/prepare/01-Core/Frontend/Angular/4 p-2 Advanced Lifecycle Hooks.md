---
notion_page_id: 3f5db6aa-17a8-81d1-be82-f68ca5c9aa82
---


This makes the complete data flow obvious.

```text
dashboard.component.ts
      │
      ▼
userName = "Nanna"
      │
      ▼
dashboard.component.html
      │
      ▼
[name]="userName"
      │
      ▼
user-card.component.ts
      │
      ▼
@Input() name
```

From now on I'll always show:

✅ Folder structure

✅ Exact file names

✅ Which file owns each variable

✅ Which file invokes which method

✅ Complete parent-child flow

✅ Real project structure

So you can directly visualize it in a real Angular project.

---

# Angular Interview Mastery - Chapter 5

# Advanced Lifecycle Hooks

Today we'll cover:

```text
ngDoCheck()

ngAfterContentInit()

ngAfterContentChecked()

ngAfterViewInit()

ngAfterViewChecked()

ngOnDestroy()
```

These hooks are where interviewers usually test experienced Angular developers.

---

# Project Structure Used Throughout This Chapter

```text
src/
└── app/

    ├── dashboard/
    │    ├── dashboard.component.ts
    │    └── dashboard.component.html
    │
    ├── user-card/
    │    ├── user-card.component.ts
    │    └── user-card.component.html
    │
    └── notification/
         ├── notification.component.ts
         └── notification.component.html
```

---

# 1. ngDoCheck()

---

## Purpose

Runs during every Angular Change Detection cycle.

---

# users.component.ts

```typescript
import {
 Component,
 DoCheck
}
from '@angular/core';

@Component({
 selector:'app-users',
 standalone:true
})
export class UsersComponent
implements DoCheck {

 ngDoCheck() {

   console.log('Checking Changes');

 }

}
```

---

# Execution Flow

```text
Button Click
      ↓
Change Detection
      ↓
ngDoCheck()
```

---

# Real Example

### users.component.ts

```typescript
export class UsersComponent
implements DoCheck {

 users = [];

 ngDoCheck() {

   console.log(
     'Current Users :',
      this.users.length
   );

 }

}
```

Every Angular check invokes this method.

---

# Interview Point

Avoid heavy logic here.

Bad:

```typescript
ngDoCheck() {

  for(let i=0;i<100000;i++) {

  }

}
```

This hurts performance.

---

# 2. ngAfterContentInit()

One of the most confusing hooks.

---

# What Is Content Projection?

### dashboard.component.html

```html
<app-user-card>

   <h2>Premium User</h2>

</app-user-card>
```

---

# user-card.component.html

```html
<div class="card">

   <ng-content></ng-content>

</div>
```

---

# Result

```html
<div class="card">

   <h2>Premium User</h2>

</div>
```

Angular inserts projected content into:

```html
<ng-content>
```

---

# user-card.component.ts

```typescript
import {
 AfterContentInit
}
from '@angular/core';

export class UserCardComponent
implements AfterContentInit {

 ngAfterContentInit() {

   console.log(
      'Projected Content Ready'
   );

 }

}
```

---

# Flow

```mermaid
flowchart TD

A[dashboard.component.html]

--> B[ng-content]

--> C[ngAfterContentInit]
```

---

# Interview Answer

### When is ngAfterContentInit called?

After Angular projects external content into the component through:

```html
<ng-content>
```

and only once.

---

# 3. ngAfterContentChecked()

Runs every time projected content is checked.

---

# user-card.component.ts

```typescript
import {
 AfterContentChecked
}
from '@angular/core';

export class UserCardComponent
implements AfterContentChecked {

 ngAfterContentChecked() {

   console.log(
      'Projected Content Checked'
   );

 }

}
```

---

# Flow

```text
Content Changed
      ↓
Check
      ↓
ngAfterContentChecked()
```

---

# Difference

|Hook|Called|
|---|---|
|ngAfterContentInit|Once|
|ngAfterContentChecked|Many Times|

---

# 4. ngAfterViewInit()

Very frequently asked.

---

# notification.component.html

```html
<h2 #titleElement>

 Notification Center

</h2>
```

---

# notification.component.ts

```typescript
import {
 Component,
 ViewChild,
 ElementRef,
 AfterViewInit
}
from '@angular/core';

@Component({
 selector:'app-notification',
 standalone:true,
 templateUrl:
 './notification.component.html'
})
export class NotificationComponent
implements AfterViewInit {

 @ViewChild('titleElement')
 titleElement!: ElementRef;

 ngAfterViewInit() {

   console.log(
      this.titleElement
   );

 }

}
```

---

# Why Not ngOnInit?

Because:

### ngOnInit()

```text
View Not Ready Yet
```

### ngAfterViewInit()

```text
View Fully Ready
```

---

# Flow

```mermaid
flowchart TD

A[Component Created]

--> B[Template Rendered]

--> C[ViewChild Ready]

--> D[ngAfterViewInit]
```

---

# Real Production Example

### notification.component.ts

```typescript
ngAfterViewInit() {

 this.titleElement
     .nativeElement
     .focus();

}
```

Used for:

```text
Focus Input

Charts

Google Maps

Third-party Libraries
```

---

# Interview Question

Why ViewChild is often accessed inside:

```typescript
ngAfterViewInit()
```

Answer:

Because Angular initializes view elements only after the component view has been rendered.

---

# 5. ngAfterViewChecked()

Runs whenever Angular checks the component view.

---

# notification.component.ts

```typescript
import {
 AfterViewChecked
}
from '@angular/core';

export class NotificationComponent
implements AfterViewChecked {

 ngAfterViewChecked() {

   console.log(
      'View Checked'
   );

 }

}
```

---

# Flow

```text
View Updated
      ↓
Angular Check
      ↓
ngAfterViewChecked()
```

---

# Difference

|Hook|Called|
|---|---|
|ngAfterViewInit|Once|
|ngAfterViewChecked|Multiple Times|

---

# 6. ngOnDestroy()

One of the most important hooks.

---

# Real Problem

### users.component.ts

```typescript
ngOnInit() {

 this.userService
     .getUsers()
     .subscribe();

}
```

Component removed.

Subscription still alive.

Memory leak.

---

# Fix

### users.component.ts

```typescript
import {
 OnDestroy
}
from '@angular/core';

import {
 Subscription
}
from 'rxjs';

export class UsersComponent
implements OnDestroy {

 private subscription!:
 Subscription;

 ngOnInit() {

   this.subscription =
   this.userService
       .getUsers()
       .subscribe();

 }

 ngOnDestroy() {

   this.subscription
       .unsubscribe();

 }

}
```

---

# Lifecycle Flow

```mermaid
flowchart TD

A[Component Created]

--> B[API Call]

--> C[User Navigates Away]

--> D[ngOnDestroy]

--> E[Cleanup]
```

---

# Real Production Uses

### users.component.ts

```typescript
ngOnDestroy() {

 clearInterval(this.timer);

}
```

---

```typescript
ngOnDestroy() {

 websocket.close();

}
```

---

```typescript
ngOnDestroy() {

 subscription.unsubscribe();

}
```

---

# Complete Lifecycle Sequence

```mermaid
flowchart TD

A[constructor]

--> B[ngOnChanges]

--> C[ngOnInit]

--> D[ngDoCheck]

--> E[ngAfterContentInit]

--> F[ngAfterContentChecked]

--> G[ngAfterViewInit]

--> H[ngAfterViewChecked]

--> I[ngOnDestroy]
```

---

# Interview Trap Question

### Which hook is best for API calls?

Answer:

```typescript
ngOnInit()
```

---

### Which hook is best for ViewChild?

Answer:

```typescript
ngAfterViewInit()
```

---

### Which hook is best for cleanup?

Answer:

```typescript
ngOnDestroy()
```

---

### Which hook executes most frequently?

Answer:

```typescript
ngDoCheck()

ngAfterContentChecked()

ngAfterViewChecked()
```

---

# Ultimate Lifecycle Memory Trick

```text
constructor
↓
ngOnChanges
↓
ngOnInit
↓
ngDoCheck
↓
ngAfterContentInit
↓
ngAfterContentChecked
↓
ngAfterViewInit
↓
ngAfterViewChecked
↓
ngOnDestroy
```

---

# Interview Revision

```text
constructor
→ Dependency Injection

ngOnChanges
→ Input Changes

ngOnInit
→ API Calls

ngDoCheck
→ Custom Change Detection

ngAfterContentInit
→ ng-content Ready

ngAfterContentChecked
→ Content Rechecked

ngAfterViewInit
→ ViewChild Ready

ngAfterViewChecked
→ View Rechecked

ngOnDestroy
→ Cleanup Resources
```

# Next Chapter

## Data Binding Deep Dive

We'll cover with complete file names:

```text
dashboard.component.ts
dashboard.component.html

user-form.component.ts
user-form.component.html
```

Topics:

- Interpolation
    
- Property Binding
    
- Event Binding
    
- Two-Way Binding
    
- One-Way vs Two-Way Binding
    
- Internal Working
    
- Change Detection Relation
    
- Interview Traps
    

This is another chapter that appears in almost every Angular interview.