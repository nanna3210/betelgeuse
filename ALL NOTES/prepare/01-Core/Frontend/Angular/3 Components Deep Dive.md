---
notion_page_id: 3f5db6aa-17a8-81bd-941a-ffc59f4c4fe7
---
# Angular Interview Mastery - Chapter 3

# Components Deep Dive

---

# What is a Component?

A Component is the **basic building block** of an Angular application.

Think of a component as:

```text
HTML + CSS + TypeScript
```

combined into a reusable UI unit.

---

# Real-Time Example

Consider an E-Commerce Application:

```text
Home Page

├── Navbar Component
├── Search Component
├── Product List Component
├── Cart Component
└── Footer Component
```

Each part is a separate component.

---

# Why Components?

Without Components:

```html
1000 lines of HTML
500 lines of JavaScript
200 lines of CSS
```

Everything is mixed together.

With Components:

```text
Navbar Component

Product Component

Cart Component

Footer Component
```

Each has its own responsibility.

---

# Component Architecture

```mermaid
flowchart TD

A[E-Commerce App]

A --> B[Navbar Component]

A --> C[Product Component]

A --> D[Cart Component]

A --> E[Footer Component]
```

---

# Creating a Component

```bash
ng g c user
```

Creates:

```text
user/

├── user.component.ts
├── user.component.html
├── user.component.css
└── user.component.spec.ts
```

---

# Anatomy of a Component

```typescript
import { Component } from '@angular/core';

@Component({
  selector: 'app-user',
  templateUrl: './user.component.html',
  styleUrls: ['./user.component.css']
})
export class UserComponent {

}
```

---

# Understanding @Component

```typescript
@Component({...})
```

This is a **Decorator**.

It tells Angular:

> "This TypeScript class is an Angular Component."

---

# Component Internals

```mermaid
flowchart LR

A[Component Class]

--> B[@Component]

--> C[Angular Metadata]

--> D[Angular Runtime]
```

---

# Selector

```typescript
selector:'app-user'
```

Used as:

```html
<app-user></app-user>
```

Angular replaces this tag with the component UI.

---

# Real-Time Example

```typescript
@Component({
 selector:'app-navbar'
})
```

Usage:

```html
<app-navbar></app-navbar>
```

---

# Template

Defines what users see.

```typescript
@Component({
 template:'<h1>Hello Nanna</h1>'
})
```

---

# Better Approach

```typescript
@Component({
 templateUrl:'./user.component.html'
})
```

```html
<h1>Hello Nanna</h1>
```

Separates UI from logic.

---

# Styles

```typescript
@Component({
 styleUrls:['./user.component.css']
})
```

```css
h1{
 color:red;
}
```

---

# Component Class

Business logic lives here.

```typescript
export class UserComponent{

  name="Nanna";

}
```

Template:

```html
{{name}}
```

Output:

```text
Nanna
```

---

# Data Flow

```mermaid
flowchart LR

A[Component Class]

--> B[Template]

--> C[Browser]
```

---

# Standalone Components

Modern Angular prefers:

```typescript
@Component({
 standalone:true
})
export class UserComponent{}
```

---

# Traditional Angular

```typescript
@NgModule({
 declarations:[
   UserComponent
 ]
})
```

Required module registration.

---

# Standalone Angular

```typescript
@Component({
 standalone:true
})
```

No module required.

---

# Why Standalone Components?

Angular Team noticed:

```text
Many Modules

Little Value

Extra Boilerplate
```

So Standalone Components simplify development.

---

# Smart vs Dumb Components

Very popular interview question.

---

# Smart Component

Contains:

```text
API Calls
Business Logic
State Management
```

Example:

```typescript
export class ProductPage{

  products=[];

  constructor(private service:ProductService){}

  ngOnInit(){
    this.service.getProducts()
      .subscribe(data=>{
          this.products=data;
      });
  }

}
```

---

# Dumb Component

Contains:

```text
Only UI
No API Calls
No Business Logic
```

Example:

```typescript
@Component({...})
export class ProductCard{

 @Input()
 product:any;

}
```

---

# Architecture

```mermaid
flowchart TD

A[Smart Component]

--> B[API]

A --> C[Dumb Component]

C --> D[Display Data]
```

---

# Interview Answer

### Smart Component

Responsible for:

```text
Fetching Data
Managing State
Business Logic
```

---

### Dumb Component

Responsible for:

```text
Displaying Data
Raising Events
Reusable UI
```

---

# Component Communication

Very Important.

---

# Scenario

Parent Component:

```text
Dashboard
```

Child Component:

```text
UserCard
```

Need to send data.

---

# Parent → Child Communication

Using:

```typescript
@Input()
```

---

## Child Component

```typescript
import { Input } from '@angular/core';

export class UserCard{

 @Input()
 name!:string;

}
```

---

## Child Template

```html
<h1>{{name}}</h1>
```

---

## Parent Component

```html
<app-user-card
   [name]="'Nanna'">
</app-user-card>
```

---

# Flow

```mermaid
flowchart LR

Parent

--> Input

--> Child
```

---

# Child → Parent Communication

Using:

```typescript
@Output()
```

and

```typescript
EventEmitter
```

---

# Child Component

```typescript
@Output()
saveClicked =
new EventEmitter<void>();

save(){

 this.saveClicked.emit();

}
```

---

# Child Template

```html
<button
 (click)="save()">

 Save

</button>
```

---

# Parent Component

```html
<app-user-card

 (saveClicked)="saveUser()">

</app-user-card>
```

---

# Flow

```mermaid
flowchart LR

Child

--> EventEmitter

--> Parent
```

---

# Parent & Child Communication Together

```mermaid
flowchart TD

Parent

--> Input

--> Child

Child

--> Output

--> Parent
```

---

# Real-Time Example

Amazon Product Page

```text
Product Component
      ↓
Product Card
```

Parent sends:

```typescript
Product Data
```

using:

```typescript
@Input()
```

User clicks:

```text
Add To Cart
```

Child notifies Parent:

```typescript
@Output()
```

---

# Component Lifecycle

Angular creates and destroys components automatically.

During this journey Angular calls lifecycle methods.

```text
Create Component
      ↓
Initialize Data
      ↓
Render UI
      ↓
Update UI
      ↓
Destroy Component
```

---

# Lifecycle Overview

```mermaid
flowchart TD

A[Constructor]

--> B[ngOnChanges]

--> C[ngOnInit]

--> D[ngDoCheck]

--> E[ngAfterContentInit]

--> F[ngAfterContentChecked]

--> G[ngAfterViewInit]

--> H[ngAfterViewChecked]

--> I[ngOnDestroy]
```

We'll dedicate the next chapter entirely to lifecycle hooks because it's a huge interview topic.

---

# Common Component Interview Questions

### What is a Component?

> A Component is the fundamental building block of Angular that controls a portion of the user interface using a TypeScript class, HTML template, and CSS styles.

---

### Why Components?

- Reusability
    
- Maintainability
    
- Separation of Concerns
    
- Testability
    

---

### What is @Component?

A decorator that marks a TypeScript class as an Angular component and provides metadata.

---

### What is a Selector?

The custom HTML tag used to render a component.

Example:

```html
<app-user></app-user>
```

---

### Smart vs Dumb Components?

|Smart|Dumb|
|---|---|
|API Calls|No API Calls|
|Business Logic|UI Only|
|State Management|Display Data|
|Container Component|Presentational Component|

---

### Parent to Child Communication?

```typescript
@Input()
```

---

### Child to Parent Communication?

```typescript
@Output()
EventEmitter
```

---

# Common & Tricky Interview Questions

### 1. Can a component have multiple selectors?

No.

One component → One selector.

---

### 2. Can a component exist without a template?

Technically yes, but it's uncommon.

---

### 3. Can we use a component inside another component?

Yes.

That's the foundation of Angular UI composition.

---

### 4. Why is EventEmitter used only with @Output?

Because its purpose is to emit events from child components to parent components.

---

### 5. What is the biggest advantage of Smart/Dumb architecture?

Reusable UI and better separation of concerns.

---

# Revision Notes

```text
Component = UI Building Block

@Component
  ↓
Metadata

Main Parts:

Selector
Template
Styles
Class

Communication:

Parent → Child
@Input()

Child → Parent
@Output()
EventEmitter

Types:

Smart Component
Dumb Component

Modern Angular:

Standalone Components
```

# Next Chapter (Very Important)

## Component Lifecycle Hooks Deep Dive

We'll cover:

- Constructor
    
- ngOnChanges
    
- ngOnInit
    
- ngDoCheck
    
- ngAfterContentInit
    
- ngAfterContentChecked
    
- ngAfterViewInit
    
- ngAfterViewChecked
    
- ngOnDestroy
    

Plus:

- Execution order
    
- Internal Angular flow
    
- Real production examples
    
- Memory leak prevention
    
- Most asked lifecycle interview questions
    

This chapter is one of the highest-frequency Angular interview topics.