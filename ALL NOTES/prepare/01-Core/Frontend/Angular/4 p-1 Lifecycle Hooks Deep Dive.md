---
notion_page_id: 3f5db6aa-17a8-814e-a1b4-db9f043e156e
---
Perfect. Going forward I'll use **actual Angular file names and project structure** so it feels like you're working on a real project.

Instead of:

```text
Parent Component
Child Component
```

I'll write:

```text
dashboard.component.ts
dashboard.component.html

user-card.component.ts
user-card.component.html
```

and show complete folder structures like:

```text
src/
 └── app/
      ├── dashboard/
      │    ├── dashboard.component.ts
      │    ├── dashboard.component.html
      │
      └── user-card/
           ├── user-card.component.ts
           ├── user-card.component.html
```

This is much closer to what interviewers expect from an experienced Angular developer.

---

# Angular Interview Mastery - Chapter 4

# Lifecycle Hooks Deep Dive

One of the most frequently asked Angular interview topics.

---

# Why Lifecycle Hooks Exist?

Angular creates, updates, and destroys components automatically.

During this journey Angular gives us opportunities to execute our code.

Example:

```text
Create Component
↓
Load Data
↓
Render UI
↓
User Interaction
↓
Destroy Component
```

Lifecycle Hooks allow us to run code at each stage.

---

# Real Project Example

Suppose we have:

```text
src/
 └── app/
      └── users/
           ├── users.component.ts
           ├── users.component.html
           └── users.service.ts
```

When user navigates to:

```text
http://localhost:4200/users
```

Angular creates:

```text
UsersComponent
```

and starts executing lifecycle hooks.

---

# Complete Lifecycle Order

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

# Lifecycle Cheat Sheet

|Hook|Called|
|---|---|
|constructor|Object creation|
|ngOnChanges|Input changes|
|ngOnInit|Component initialization|
|ngDoCheck|Every change detection|
|ngAfterContentInit|Projected content initialized|
|ngAfterContentChecked|Projected content checked|
|ngAfterViewInit|View initialized|
|ngAfterViewChecked|View checked|
|ngOnDestroy|Before destruction|

---

# 1. constructor()

File:

```text
users/users.component.ts
```

```typescript
export class UsersComponent {

  constructor() {
    console.log('Constructor Called');
  }

}
```

---
- Angular components are classes, so when Angular creates a component instance, it calls the constructor first.
    
- The constructor is mainly used for **dependency injection** (injecting services) or very light setup logic.
## Default vs Explicit Constructor

1. **Default Constructor**
    
    - If you don’t write a constructor, TypeScript automatically provides an empty one.
        
    - Example:
```ts
export class UsersComponent {}

```

Behind the scenes, it’s like:
```ts
export class UsersComponent {
  constructor() {}
}

```
**Constructor**:

- Called **once** when Angular creates the component instance.
    
- Good for injecting services.
    
- Avoid heavy logic here (like DOM access or HTTP calls).
## What Happens?

Angular creates an object.

Equivalent to:

```typescript
new UsersComponent();
```

## What Happens Internally

1. **Angular’s DI system** (Dependency Injection) looks at the constructor of your component.
    
    - If you have services listed there (e.g., `constructor(private userService: UserService)`), Angular resolves them and passes them in.
        
    - If you have no parameters, Angular just calls the constructor with no arguments.
        
2. **Component instance is created**
    
    - Equivalent to `new UsersComponent()`.
        
    - That’s why your `console.log('Constructor Called')` runs immediately when the component is instantiated.
        
3. **Lifecycle hooks run after construction**
    
    - After the constructor, Angular calls lifecycle methods like `ngOnInit()`, `ngAfterViewInit()`, etc.
        
    - These are where you should put initialization logic, not inside the constructor.

## Purpose

Only for:

```text
Dependency Injection
Simple Initialization
```

Example:

```typescript
constructor(
  private userService: UserService
) {}
```

---

# Interview Question

## Constructor vs ngOnInit

### Constructor

```text
JavaScript Feature
Object Creation
Dependency Injection
```

After the constructor, Angular calls lifecycle methods like `ngOnInit()`, `ngAfterViewInit()`, etc.
Angular is creating an object of your component class, just like `new UsersComponent()`. The difference is that Angular manages the lifecycle, dependency injection, and rendering automatically.
## Do you need to implement `OnInit` interface?

- **No, you don’t have to.**
    
- If you write a method called `ngOnInit()` inside your component, Angular will call it automatically during the component lifecycle, even if you don’t explicitly implement the `OnInit` interface.


### ngOnInit

```text
Angular Feature
Component Ready
Safe Place For API Calls
```

---

# Real Production Example

```typescript
// users.component.ts

constructor(
 private userService: UserService
){}
```

Inject service here.

Do NOT call APIs here.

---

# 2. ngOnChanges()

Triggered whenever an `@Input()` value changes.

---

Project Structure:

```text
src/
 └── app/
      ├── dashboard/
      │    ├── dashboard.component.ts
      │    └── dashboard.component.html
      │
      └── user-card/
           ├── user-card.component.ts
           └── user-card.component.html
```

---

# user-card.component.ts

```typescript
import {
 Component,
 Input,
 OnChanges,
 SimpleChanges
}
from '@angular/core';

@Component({
 selector:'app-user-card',
 standalone:true
})
export class UserCardComponent
implements OnChanges {

 @Input()
 name!: string;

 ngOnChanges(
   changes: SimpleChanges
 ) {

   console.log(changes);

 }

}
```

---

# dashboard.component.html

```html
<app-user-card
 [name]="userName">
</app-user-card>
```

---
e inside `user-card.component.ts`
```ts
@Component({
  selector: 'app-user-card',
  templateUrl: './user-card.component.html'
})
export class UserCardComponent {
  @Input() name!: string;   // receives value from parent
  
 ngOnChanges(changes: SimpleChanges) {
 console.log(changes);
}
}
```
in dashboard.component.ts 



```ts
@Component({
  selector: 'app-dashboard',
  templateUrl: './dashboard.component.html'
})
export class DashboardComponent {
  userName = "Nav";   // parent property
}

```
### Rendering Flow

1. **Parent (**`DashboardComponent`**)** defines `userName`.
    
2. **Template (**`dashboard.component.html`**)** binds that property to `<app-user-card>`.
    
3. **Child (**`UserCardComponent`**)** gets the value via `@Input() name`.
    
4. **Child template (**`user-card.component.html`**)** can display it:### Rendering Flow

5. **Parent (**`DashboardComponent`**)** defines `userName`.
    
6. **Template (**`dashboard.component.html`**)** binds that property to `<app-user-card>`.
    
7. **Child (**`UserCardComponent`**)** gets the value via `@Input() name`.
    
8. **Child template (**`user-card.component.html`**)** can display it:

Angular calls:

```typescript
ngOnChanges()
```

---

# Output

```text
Previous Value : Nanna

Current Value : Rahul
```

---

# Real-Time Use Case

Price updates.

```text
Stock Dashboard
```

Whenever stock price changes:

```typescript
ngOnChanges()
```

can recalculate values.

---

# 3. ngOnInit()

Most used lifecycle hook.

---

# users.component.ts

```typescript
import {
 Component,
 OnInit
}
from '@angular/core';

@Component({
 selector:'app-users',
 standalone:true
})
export class UsersComponent
implements OnInit {

 users:any[]=[];

 ngOnInit() {

   console.log('Component Ready');

 }

}
```

---

# When Is It Called?

```text
Constructor
     ↓
Inputs Ready
     ↓
ngOnInit
```

Only once.

---

# Most Common Usage

API Calls.

```typescript
// users.component.ts

ngOnInit() {

 this.userService
     .getUsers()
     .subscribe(users => {

        this.users = users;

     });

}
```

---

# Interview Answer

### Why API calls inside ngOnInit?

Because:

```text
Component Created
Inputs Available
View Initialization Started
```

Angular lifecycle is ready.

---

# Lifecycle Flow So Far

```mermaid
flowchart TD

A[Constructor]

--> B[ngOnChanges]

--> C[ngOnInit]
```

---

# Real Production Example

```text
Employee Management System
```

File:

```text
employees/employees.component.ts
```

```typescript
ngOnInit() {

 this.loadEmployees();

}
```

```typescript
private loadEmployees() {

 this.employeeService
     .getAllEmployees()
     .subscribe(response => {

        this.employees = response;

     });

}
```

---

# Common & Tricky Interview Questions

## Q1

Which executes first?

```text
constructor
or
ngOnInit
```

Answer:

```text
constructor
```

---

## Q2

Can we call API inside constructor?

Technically:

```text
YES
```

Recommended:

```text
NO
```

Use:

```typescript
ngOnInit()
```

---

## Q3

When does ngOnChanges execute?

Whenever an:

```typescript
@Input()
```

property changes.

- `ngOnChanges` **only triggers for** `@Input()` **properties**, because Angular is watching for changes coming **from the parent into the child**.
    
- `@Output()` **properties do not trigger** `ngOnChanges`.
    
    - Why? Because `@Output()` is not about receiving data — it’s about **emitting events from the child to the parent** using an `EventEmitter`.
        
    - Angular doesn’t track changes on outputs, since they’re not inputs.

---

## Q4

Can ngOnInit execute multiple times?

```text
NO
```

Only once per component instance.

---

# Interview Revision

```text
constructor()
 ↓
Object Creation
DI Injection

ngOnChanges()
 ↓
Input Change Detection

ngOnInit()
 ↓
Initialization Logic
API Calls
Data Loading
```

---

# Next Part

We'll cover the hooks that confuse even experienced Angular developers:

```text
ngDoCheck()
ngAfterContentInit()
ngAfterContentChecked()
ngAfterViewInit()
ngAfterViewChecked()
ngOnDestroy()
```

Including:

- ViewChild examples
    
- Content Projection examples
    
- Memory Leak examples
    
- RxJS unsubscribe patterns
    
- Real interview traps around `ngAfterViewInit()` and `ngOnDestroy()`.
    

These are the hooks where most interviewers try to differentiate beginners from experienced Angular developers.