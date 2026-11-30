---
notion_page_id: 3f5db6aa-17a8-816d-a6be-ef79a7bdc217
---
# Angular Interview Mastery - Chapter 1

# What is Angular?

Angular is a **TypeScript-based frontend framework** developed by Google for building **Single Page Applications (SPAs)** and large-scale enterprise web applications.

Think of Angular as a complete toolkit that provides:

- Components
    
- Routing
    
- Forms
    
- HTTP Client
    
- Dependency Injection
    
- State Management Support
    
- Testing Support
    

all in one framework.

---

# Real-World Example

Imagine you're building an E-Commerce Application.

Without Angular:

```text
HTML
CSS
JavaScript
Routing Logic
API Calls
DOM Manipulation
Validation
State Management
```

You manually manage everything.

With Angular:

```text
Angular
   │
   ├── Components
   ├── Routing
   ├── Forms
   ├── HttpClient
   ├── Dependency Injection
   └── RxJS
```

Most things are already provided.

---

# What Problem Does Angular Solve?

Before frameworks existed:

```javascript
document.getElementById("name").innerHTML = "Nanna";
```

Developers manually manipulated the DOM.

As applications grew:

```text
100 pages
500 buttons
200 forms
100 API calls
```

Managing everything became difficult.

Angular solves this by:

```text
Data → Component → Template → UI
```

instead of

```text
JavaScript → DOM → HTML
```

---

# What is a Single Page Application (SPA)?

Traditional Website:

```text
Browser
   │
Request New Page
   │
Server
   │
Returns Entire HTML
```

Every click reloads the whole page.

Example:

```text
Home
 ↓
Page Refresh

Products
 ↓
Page Refresh

Cart
 ↓
Page Refresh
```

---

## SPA Flow

```mermaid
flowchart LR

A[Browser]
--> B[Angular App]

B --> C[Home Component]

B --> D[Products Component]

B --> E[Cart Component]
```

Only the required component changes.

No full page refresh.

---

# Real-Time Example

Open:

- Gmail
    
- Facebook
    
- LinkedIn
    
- Twitter/X
    

When you click menus:

```text
Inbox → Sent → Drafts
```

the browser does NOT reload.

Only content changes.

That's SPA behavior.

---

# Angular Architecture Overview

```mermaid
flowchart TD

A[main.ts]

A --> B[App Component]

B --> C[Component]

B --> D[Service]

B --> E[Template]

D --> F[Backend API]
```

---

# Core Building Blocks of Angular

## 1. Component

A Component controls a part of the UI.

Example:

```text
Navbar Component

Product Component

Cart Component

Footer Component
```

---

## 2. Template

Defines what users see.

```html
<h1>Hello Nanna</h1>
```

---

## 3. Service

Contains business logic.

```typescript
getUsers() {
   return this.http.get(...);
}
```

---

## 4. Dependency Injection

Angular automatically provides objects.

Instead of:

```typescript
const service = new UserService();
```

Angular does:

```typescript
constructor(private userService: UserService){}
```

---

## 5. Module (Traditional Angular)

Groups related functionality.

```typescript
@NgModule({
 declarations:[]
})
export class AppModule{}
```

---

## 6. Standalone Components (Modern Angular)

No need for modules.

```typescript
@Component({
 standalone:true
})
```

---

# Angular Application Startup Flow

```mermaid
flowchart TD

A[index.html]

A --> B[main.ts]

B --> C[bootstrapApplication]

C --> D[AppComponent]

D --> E[Render UI]
```

---

# Folder Structure

```text
src
│
├── app
│   ├── app.component.ts
│   ├── app.component.html
│   ├── app.component.css
│
├── assets
│
├── main.ts
│
└── styles.css
```

---

# Interview Answer

## What is Angular?

> Angular is a TypeScript-based frontend framework developed by Google for building scalable Single Page Applications. It provides built-in support for components, routing, dependency injection, forms, HTTP communication, state management integration, and testing, making it suitable for enterprise-level applications.

---

# Why Angular?

|Feature|Benefit|
|---|---|
|TypeScript|Type Safety|
|Dependency Injection|Loose Coupling|
|RxJS|Reactive Programming|
|Routing|SPA Navigation|
|Forms|Easy Validation|
|Interceptors|Global Request Handling|
|Signals|Better Performance|
|Standalone Components|Less Boilerplate|

---

# Common & Tricky Interview Questions

### 1. Why Angular instead of JavaScript?

Angular provides structure, scalability, routing, DI, forms, and reactive programming support that are difficult to manage manually in large applications.

---

### 2. Why Angular instead of React?

Angular is a complete framework, while React is primarily a UI library and usually requires additional libraries for routing, state management, and forms.

---

### 3. What is SPA?

A Single Page Application loads once and dynamically updates content without reloading the entire page.

---

### 4. Why Angular uses TypeScript?

- Static typing
    
- Better IDE support
    
- Compile-time error checking
    
- Easier maintenance of large codebases
    

---

### 5. What happens when Angular application starts?

```text
index.html
   ↓
main.ts
   ↓
bootstrapApplication()
   ↓
AppComponent
   ↓
UI Rendered
```

---

# Revision Notes

```text
Angular = Framework

Developed By = Google

Language = TypeScript

Purpose = Build SPA

Core Concepts:
✔ Components
✔ Templates
✔ Services
✔ DI
✔ Routing
✔ Forms
✔ RxJS
✔ Signals

Application Startup:

index.html
↓
main.ts
↓
bootstrapApplication()
↓
AppComponent
↓
UI
```

## Next Chapter

**Chapter 2: Angular CLI & Project Structure**

We'll cover:

- `ng new`
    
- `ng generate`
    
- `ng serve`
    
- `angular.json`
    
- `package.json`
    
- `tsconfig.json`
    
- Build process
    
- AOT vs JIT
    
- Development vs Production build
    
- How Angular compiles TypeScript internally
    

This chapter is frequently asked in interviews because many developers use Angular CLI daily but don't know what happens behind the scenes.