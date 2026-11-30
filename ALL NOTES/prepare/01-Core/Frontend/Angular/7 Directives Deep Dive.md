---
notion_page_id: 3f5db6aa-17a8-8139-9a04-e6a19a0d2007
---
# Angular Interview Mastery - Chapter 7

# Directives Deep Dive

Directives are one of Angular's most important features.

Interviewers frequently ask:

> What is a directive?

> Difference between Component and Directive?

> What is the difference between ngIf and ngFor?

> What is the difference between Structural and Attribute Directives?

---

# What is a Directive?

A Directive is a class that changes the behavior or appearance of DOM elements.

Think of it like:

```text
Directive
   ↓
Controls HTML Elements
```

Examples:

```html
<div *ngIf="isLoggedIn"></div>

<li *ngFor="let user of users"></li>

<div [ngClass]="className"></div>
```

All of these are directives.

---

# Component vs Directive

Many interviewers ask this.

|Component|Directive|
|---|---|
|Has Template|No Template|
|Controls UI Section|Modifies Existing Elements|
|Uses @Component|Uses @Directive|

Example:

### user-card.component.ts

```typescript
@Component({
 selector:'app-user-card',
 templateUrl:'./user-card.component.html'
})
export class UserCardComponent {}
```

Component creates UI.

---

### highlight.directive.ts

```typescript
@Directive({
 selector:'[appHighlight]'
})
export class HighlightDirective {}
```

Directive modifies existing UI.

---

# Types of Directives

Angular provides 3 types.

```text
Directives
│
├── Component Directives
├── Structural Directives
└── Attribute Directives
```

---

# Project Structure

We'll use:

```text
src/
└── app/

    ├── employees/
    │    ├── employees.component.ts
    │    └── employees.component.html
    │
    ├── dashboard/
    │    ├── dashboard.component.ts
    │    └── dashboard.component.html
    │
    └── directives/
         └── highlight.directive.ts
```

---

# Structural Directives

Structural directives change the DOM structure.

They can:

```text
Add Elements

Remove Elements

Repeat Elements
```

Easy memory trick:

```text
Structural Directive
=
Changes Structure
```

---

# ngIf

Show or hide elements.

---

## employees.component.ts

```typescript
export class EmployeesComponent {

 isLoggedIn = true;

}
```

---

## employees.component.html

```html
<h2 *ngIf="isLoggedIn">

 Welcome Employee

</h2>
```

---

# Output

When:

```typescript
isLoggedIn = true;
```

Output:

```html
<h2>Welcome Employee</h2>
```

---

When:

```typescript
isLoggedIn = false;
```

Output:

```html
Nothing Rendered
```

Angular removes the element from DOM.

---

# Important Interview Point

Many developers answer incorrectly.

ngIf does NOT:

```text
Hide Element
```

ngIf actually:

```text
Removes Element From DOM
```

---

# Internal Working

Angular converts:

```html
<h2 *ngIf="isLoggedIn">
 Welcome
</h2>
```

to:

```html
<ng-template [ngIf]="isLoggedIn">

  <h2>Welcome</h2>

</ng-template>
```

---

# ngIf Else

---

## employees.component.ts

```typescript
export class EmployeesComponent {

 isLoggedIn = false;

}
```

---

## employees.component.html

```html
<h2 *ngIf="isLoggedIn; else loginTemplate">

 Welcome Employee

</h2>

<ng-template #loginTemplate>

 Please Login

</ng-template>
```

---

# Output

```text
Please Login
```

---

# ngFor

Used for loops.

---

## employees.component.ts

```typescript
export class EmployeesComponent {

 employees = [

   'Rahul',

   'Nanna',

   'John'

 ];

}
```

---

## employees.component.html

```html
<ul>

 <li
  *ngFor="
  let employee of employees">

   {{ employee }}

 </li>

</ul>
```

---

# Output

```text
Rahul

Nanna

John
```

---

# Internal Working

Angular converts:

```html
<li *ngFor="let employee of employees">
```

into:

```html
<ng-template
 ngFor
 let-employee
 [ngForOf]="employees">

</ng-template>
```

---

# TrackBy (Very Important)

Senior-level interview question.

Without TrackBy:

```text
List Updates
      ↓
Angular Recreates DOM
```

---

With TrackBy:

```text
List Updates
      ↓
Angular Reuses Existing DOM
```

---

## employees.component.ts

```typescript
export class EmployeesComponent {

 employees = [

   {
     id:1,
     name:'Rahul'
   },

   {
     id:2,
     name:'Nanna'
   }

 ];

 trackByEmployeeId(
   index:number,
   employee:any
 ){

   return employee.id;

 }

}
```

---

## employees.component.html

```html
<li

 *ngFor="
 let employee of employees;
 trackBy: trackByEmployeeId">

 {{ employee.name }}

</li>
```

---

# Interview Answer

TrackBy improves performance by preventing unnecessary DOM recreation.

---

# ngSwitch

Used for multiple conditions.

---

## dashboard.component.ts

```typescript
export class DashboardComponent {

 role = 'admin';

}
```

---

## dashboard.component.html

```html
<div [ngSwitch]="role">

  <p *ngSwitchCase="'admin'">

     Admin Dashboard

  </p>

  <p *ngSwitchCase="'manager'">

     Manager Dashboard

  </p>

  <p *ngSwitchDefault>

     Guest Dashboard

  </p>

</div>
```

---

# Output

```text
Admin Dashboard
```

---

# Structural Directive Summary

|Directive|Purpose|
|---|---|
|ngIf|Add/Remove DOM|
|ngFor|Repeat Elements|
|ngSwitch|Multiple Conditions|

---

# Attribute Directives

Attribute directives change appearance or behavior.

They do NOT create or remove elements.

---

# ngClass

Adds or removes CSS classes.

---

## dashboard.component.ts

```typescript
export class DashboardComponent {

 isActive = true;

}
```

---

## dashboard.component.html

```html
<button

 [ngClass]="{

  active:isActive,

  inactive:!isActive

 }">

 Save

</button>
```

---

## dashboard.component.css

```css
.active{
 color:green;
}

.inactive{
 color:red;
}
```

---

# Output

```text
Green Button
```

when:

```typescript
isActive=true;
```

---

# ngStyle

Applies inline styles.

---

## dashboard.component.ts

```typescript
export class DashboardComponent {

 textColor = 'blue';

}
```

---

## dashboard.component.html

```html
<h2

 [ngStyle]="{

 color:textColor

 }">

 Employee Dashboard

</h2>
```

---

# Output

```text
Blue Text
```

---

# Attribute Directive Summary

|Directive|Purpose|
|---|---|
|ngClass|Add CSS Classes|
|ngStyle|Add Inline Styles|

---

# Custom Directive

Interview favorite.

---

# Goal

Highlight background when mouse enters.

---

# Generate Directive

```bash
ng g d directives/highlight
```

---

# Folder

```text
src/
└── app/
     └── directives/
          └── highlight.directive.ts
```

---

# highlight.directive.ts

```typescript
import {
 Directive,
 ElementRef,
 HostListener
}
from '@angular/core';

@Directive({
 selector:'[appHighlight]',
 standalone:true
})
export class HighlightDirective {

 constructor(
  private element:ElementRef
 ){}

 @HostListener('mouseenter')
 onMouseEnter(){

   this.element
       .nativeElement
       .style
       .backgroundColor
       = 'yellow';

 }

 @HostListener('mouseleave')
 onMouseLeave(){

   this.element
       .nativeElement
       .style
       .backgroundColor
       = '';

 }

}
```

---

# employees.component.html

```html
<h2 appHighlight>

 Employee Details

</h2>
```

---

# Result

```text
Mouse Enter
     ↓
Yellow Background

Mouse Leave
     ↓
Normal Background
```

---

# Structural vs Attribute Directive

Most asked directive question.

|Structural|Attribute|
|---|---|
|Changes DOM Structure|Changes Appearance|
|Uses *|No *|
|ngIf|ngClass|
|ngFor|ngStyle|

---

# Angular 17+ Control Flow

Modern Angular introduced:

```text
@if

@for

@switch
```

Many companies are now migrating.

---

# Traditional

### employees.component.html

```html
<div *ngIf="isLoggedIn">

 Welcome

</div>
```

---

# Modern

### employees.component.html

```html
@if(isLoggedIn){

  <div>

    Welcome

  </div>

}
```

---

# Traditional Loop

```html
<li

 *ngFor="
 let employee of employees">

 {{ employee }}

</li>
```

---

# Modern Loop

```html
@for(
 employee of employees;
 track employee.id
){

 <li>

   {{ employee.name }}

 </li>

}
```

---

# Why Angular Introduced @if and @for

Benefits:

```text
Cleaner Syntax

Better Performance

Better Type Checking

No Hidden ng-template
```

---

# Interview Questions

### Q1

What are directives?

**Answer:**

Directives are classes that modify the structure, behavior, or appearance of DOM elements.

---

### Q2

Difference between Component and Directive?

**Answer:**

A component has its own template, while a directive modifies existing elements.

---

### Q3

Difference between ngIf and hidden?

**ngIf**

```text
Removes DOM
```

**hidden**

```text
Keeps DOM
Only Hides
```

---

### Q4

Difference between ngClass and ngStyle?

**ngClass**

```text
Adds CSS Classes
```

**ngStyle**

```text
Adds Inline Styles
```

---

### Q5

Why TrackBy?

**Answer:**

TrackBy helps Angular identify list items uniquely and avoid unnecessary DOM recreation.

---

### Q6

Can we use two structural directives on the same element?

Wrong:

```html
<div
 *ngIf="isLoggedIn"
 *ngFor="let employee of employees">
</div>
```

Angular error.

---

Correct:

```html
<ng-container
 *ngIf="isLoggedIn">

 <div
  *ngFor="
  let employee of employees">

 </div>

</ng-container>
```

---

# Revision Notes

```text
Structural Directives

*ngIf
*ngFor
*ngSwitch

Change DOM Structure

-------------------------

Attribute Directives

ngClass
ngStyle

Change Appearance

-------------------------

Custom Directive

@Directive()

ElementRef

HostListener

-------------------------

Performance

Use TrackBy

-------------------------

Modern Angular

@if

@for

@switch
```

# Next Chapter

## Dependency Injection (DI) Deep Dive

Using complete real project files:

```text
src/app/users/

users.component.ts
users.component.html
users.service.ts

src/app/products/

products.component.ts
products.component.html
products.service.ts
```

We'll cover:

- What is Dependency Injection?
    
- Service Creation
    
- Injector
    
- Provider
    
- Hierarchical Injector
    
- providedIn:'root'
    
- Singleton Services
    
- Component Providers vs Root Providers
    
- Real Interview Questions
    
- Internal Angular DI Flow
    

This is one of the most important Angular interview topics for 2–8 years experience developers.