---
notion_page_id: 3f5db6aa-17a8-8158-b1f0-ec17b594680a
---
# Angular Interview Mastery - Chapter 6

# Data Binding Deep Dive

Data Binding is one of the most fundamental Angular concepts.

Interviewers often start with:

> "How does Angular bind data between the component and template?"

If you answer this chapter well, you'll immediately look stronger.

---

# What is Data Binding?

Data Binding is the mechanism that connects:

```text
dashboard.component.ts
        ↓
dashboard.component.html
```

In simple words:

```text
TypeScript ↔ HTML
```

---

# Project Structure

We'll use this project throughout the chapter:

```text
src/
└── app/

    └── dashboard/
         ├── dashboard.component.ts
         ├── dashboard.component.html
         └── dashboard.component.css
```

---

# Angular Supports 4 Types of Data Binding

|Type|Syntax|Direction|
|---|---|---|
|Interpolation|{{ }}|TS → HTML|
|Property Binding|[ ]|TS → HTML|
|Event Binding|( )|HTML → TS|
|Two-Way Binding|[( )]|Both Directions|

---

# Big Picture

```mermaid
flowchart LR

A[dashboard.component.ts]

--> B[Interpolation]

--> C[Property Binding]

D[User Action]

--> E[Event Binding]

B --> F[dashboard.component.html]

C --> F

F --> E
```

---

# 1. Interpolation

Most basic binding.

---

## dashboard.component.ts

```typescript
import { Component } from '@angular/core';

@Component({
  selector:'app-dashboard',
  standalone:true,
  templateUrl:'./dashboard.component.html'
})
export class DashboardComponent {

  userName = 'Nanna';

}
```

---

## dashboard.component.html

```html
<h2>{{ userName }}</h2>
```

---

# Output

```html
<h2>Nanna</h2>
```

---

# Flow

```text
dashboard.component.ts
       │
       ▼
userName = "Nanna"
       │
       ▼
{{ userName }}
       │
       ▼
dashboard.component.html
```

---

# Multiple Expressions

## dashboard.component.ts

```typescript
export class DashboardComponent {

 firstName = 'Nanna';

 lastName = 'Reddy';

}
```

---

## dashboard.component.html

```html
<h2>

{{ firstName }} {{ lastName }}

</h2>
```

Output:

```text
Nanna Reddy
```

---

# Expression Example

## dashboard.component.html

```html
<p>{{ 10 + 20 }}</p>
```

Output:

```text
30
```

---

# Interview Question

### Can we write complex logic inside interpolation?

Bad:

```html
{{ calculateSalary() }}
```

Reason:

Angular may call it many times during change detection.

Prefer:

```typescript
salary = 50000;
```

```html
{{ salary }}
```

---

# 2. Property Binding

Used to bind values to DOM properties.

Syntax:

```html
[property]="value"
```

---

# dashboard.component.ts

```typescript
export class DashboardComponent {

 imageUrl =
 'assets/profile.png';

}
```

---

# dashboard.component.html

```html
<img [src]="imageUrl">
```

---

# Flow

```text
dashboard.component.ts
       │
       ▼
imageUrl
       │
       ▼
[src]
       │
       ▼
<img>
```

---

# Another Example

## dashboard.component.ts

```typescript
export class DashboardComponent {

 isDisabled = true;

}
```

---

## dashboard.component.html

```html
<button
 [disabled]="isDisabled">

 Save

</button>
```

Output:

```text
Disabled Button
```

---

# Why Not Interpolation?

Wrong:

```html
<button disabled="{{isDisabled}}">
```

Correct:

```html
<button [disabled]="isDisabled">
```

Because:

```text
disabled
src
value
checked
hidden
```

are DOM properties.

---

# Interview Question

## Attribute vs Property Binding

Many developers get this wrong.

---

### HTML Attribute

```html
<input value="Angular">
```

Initial value only.

---

### DOM Property

```html
<input [value]="userName">
```

Updates dynamically.

---

# 3. Event Binding

Used when UI sends information to TypeScript.

Direction:

```text
HTML → TypeScript
```

---

# dashboard.component.ts

```typescript
export class DashboardComponent {

 saveUser() {

   console.log('Saved');

 }

}
```

---

# dashboard.component.html

```html
<button
 (click)="saveUser()">

 Save

</button>
```

---

# Flow

```text
User Clicks Button
        │
        ▼
dashboard.component.html
        │
        ▼
(click)
        │
        ▼
saveUser()
        │
        ▼
dashboard.component.ts
```

---

# Passing Data

## dashboard.component.ts

```typescript
export class DashboardComponent {

 showUser(id:number){

   console.log(id);

 }

}
```

---

## dashboard.component.html

```html
<button
 (click)="showUser(101)">

 View User

</button>
```

Output:

```text
101
```

---

# Event Object Example

## dashboard.component.ts

```typescript
export class DashboardComponent {

 logEvent(event: Event){

   console.log(event);

 }

}
```

---

## dashboard.component.html

```html
<input

 (input)="logEvent($event)">

```

---

# Common Events

```html
(click)

(input)

(change)

(keyup)

(keydown)

(mouseenter)

(mouseleave)

(submit)
```

---

# 4. Two-Way Binding

Most asked beginner-to-mid-level interview topic.

---

# Problem

Without Two-Way Binding:

---

## dashboard.component.ts

```typescript
export class DashboardComponent {

 userName = '';

}
```

---

## dashboard.component.html

```html
<input

 [value]="userName"

 (input)="
 userName =
 $any($event.target).value">

```

Works but ugly.

---

# Angular Solution

```html
[(ngModel)]
```

---

# dashboard.component.ts

```typescript
export class DashboardComponent {

 userName = '';

}
```

---

## dashboard.component.html

```html
<input

 [(ngModel)]="userName">

<p>

{{ userName }}

</p>
```

---

# What Happens?

User types:

```text
Angular
```

Input updates:

```typescript
userName
```

Interpolation updates:

```html
{{ userName }}
```

Automatically.

---

# Flow

```mermaid
flowchart LR

A[Input Field]

--> B[userName]

B --> A
```

---

# Internal Working

Interviewers love this question.

---

## Angular Converts

```html
[(ngModel)]="userName"
```

Into:

```html
[value]="userName"

(input)="
userName=
$event.target.value"
```

---

# Therefore

Two-Way Binding is actually:

```text
Property Binding
+
Event Binding
```

---

# Important Requirement

For Template-Driven Forms:

## app.config.ts

or

## app.module.ts

Must import:

```typescript
import { FormsModule }
from '@angular/forms';
```

---

# One-Way vs Two-Way Binding

|Feature|One-Way|Two-Way|
|---|---|---|
|Direction|Single|Both|
|Performance|Better|Slightly More Work|
|Example|[value]|[(ngModel)]|

---

# Real Project Example

---

## user-form.component.ts

```typescript
export class UserFormComponent {

 firstName = '';

}
```

---

## user-form.component.html

```html
<input

 [(ngModel)]="firstName">

<h3>

{{ firstName }}

</h3>
```

User types:

```text
Rahul
```

Output instantly becomes:

```text
Rahul
```

---

# How Change Detection Helps

When:

```typescript
firstName = 'Rahul';
```

changes,

Angular:

```text
Runs Change Detection
       ↓
Updates DOM
```

automatically.

---

# Interview Questions

## Q1

How many types of Data Binding are there?

Answer:

```text
Interpolation

Property Binding

Event Binding

Two-Way Binding
```

---

## Q2

What is the difference between Property Binding and Event Binding?

Property:

```text
TS → HTML
```

Event:

```text
HTML → TS
```

---

## Q3

How does ngModel work internally?

Answer:

```text
[(ngModel)]

=

[value]

+

(input)
```

---

## Q4

Can interpolation be used inside input value?

Possible:

```html
<input value="{{userName}}">
```

Recommended:

```html
<input [value]="userName">
```

---

## Q5

Which binding is fastest?

Generally:

```text
Interpolation
```

and

```text
Property Binding
```

because they are one-way.

---

# Real Interview Trap

Interviewer:

> What happens when I click a button?

Good Answer:

```text
User Click
      ↓
(click) Event Binding
      ↓
Method Executes
      ↓
Property Changes
      ↓
Change Detection Runs
      ↓
DOM Updates
```

This answer shows you understand Angular internally.

---

# Revision Notes

```text
Interpolation
{{ }}

TS → HTML

--------------------------------

Property Binding
[property]

TS → HTML

--------------------------------

Event Binding
(event)

HTML → TS

--------------------------------

Two-Way Binding
[(ngModel)]

TS ↔ HTML

--------------------------------

ngModel Internally

[value]

+

(input)
```

# Next Chapter (Very Important)

## Directives Deep Dive

Using real files:

```text
employees.component.ts
employees.component.html

user-card.component.ts
user-card.component.html
```

Topics:

- What are Directives?
    
- ngIf
    
- ngFor
    
- ngSwitch
    
- ngClass
    
- ngStyle
    
- Custom Directives
    
- Structural vs Attribute Directives
    
- New Angular Control Flow (`@if`, `@for`, `@switch`)
    
- Interview Questions & Traps
    

This chapter is asked in almost every Angular interview because directives are everywhere in Angular templates.