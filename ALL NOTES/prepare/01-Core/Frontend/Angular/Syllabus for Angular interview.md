---
notion_page_id: 3f5db6aa-17a8-8124-8ff8-d781f9b36083
---
# Angular Interview Mastery Roadmap (2026)

Since you're already a frontend developer working with Angular, don't learn Angular like a beginner. Learn it interview-first and real-project-first.

---

# Phase 1: Angular Fundamentals

## 1. Introduction to Angular

### Learn

- What is Angular?
    
- SPA (Single Page Application)
    
- Angular Architecture
    
- Angular CLI
    
- Angular Workspace Structure
    

### Understand

```text
src/
 ├── app/
 ├── assets/
 ├── environments/
 ├── main.ts
 └── styles.css
```

### Interview Questions

- Why Angular instead of React?
    
- What is SPA?
    
- What is Angular CLI?
    

---

## 2. TypeScript for Angular

### Learn

- Interfaces
    
- Types
    
- Generics
    
- Enums
    
- Access Modifiers
    
- Decorators
    
- Optional Chaining
    
- Nullish Coalescing
    

### Interview Questions

- Interface vs Type
    
- any vs unknown
    
- var vs let vs const
    
- Generics use cases
    

---

# Phase 2: Components

## 3. Components

### Learn

- Component Creation
    
- Component Lifecycle
    
- Component Communication
    

### Lifecycle Hooks

```text
constructor()

ngOnChanges()

ngOnInit()

ngDoCheck()

ngAfterContentInit()

ngAfterContentChecked()

ngAfterViewInit()

ngAfterViewChecked()

ngOnDestroy()
```

### Mermaid

```mermaid
flowchart TD

A[Constructor]
--> B[ngOnChanges]

B --> C[ngOnInit]

C --> D[ngDoCheck]

D --> E[ngAfterContentInit]

E --> F[ngAfterContentChecked]

F --> G[ngAfterViewInit]

G --> H[ngAfterViewChecked]

H --> I[ngOnDestroy]
```

### Interview Questions

- Constructor vs ngOnInit
    
- ngOnChanges vs ngDoCheck
    
- ngAfterViewInit use case
    
- ngOnDestroy importance
    

---

## 4. Component Communication

### Learn

Parent → Child

```typescript
@Input()
```

Child → Parent

```typescript
@Output()
EventEmitter
```

Sibling Communication

```typescript
Service + Subject
```

### Interview Questions

- How do components communicate?
    
- Why use EventEmitter?
    

---

# Phase 3: Templates & Data Binding

## 5. Data Binding

### Learn

#### Interpolation

```html
{{name}}
```

#### Property Binding

```html
<img [src]="imageUrl">
```

#### Event Binding

```html
<button (click)="save()">
```

#### Two-Way Binding

```html
[(ngModel)]
```

### Interview Questions

- Explain all data binding types.
    
- How does two-way binding work internally?
    

---

## 6. Directives

### Structural Directives

```typescript
*ngIf
*ngFor
*ngSwitch
```

### Attribute Directives

```typescript
ngClass
ngStyle
```

### Custom Directives

### Interview Questions

- Difference between structural and attribute directives.
    
- How does *ngIf work internally?
    

---

# Phase 4: Dependency Injection

## 7. Dependency Injection (Very Important)

### Learn

- Injector
    
- Provider
    
- Service
    
- Hierarchical DI
    

### Providers

```typescript
providedIn: 'root'
```

```typescript
providers:[]
```

### Mermaid

```mermaid
flowchart TD

A[Root Injector]

A --> B[Module Injector]

B --> C[Component Injector]
```

### Interview Questions

- What is Dependency Injection?
    
- What is Injector?
    
- What is providedIn root?
    
- Hierarchical Injector?
    

---

# Phase 5: Routing

## 8. Angular Routing

### Learn

- Route Configuration
    
- RouterLink
    
- Router Outlet
    
- Route Parameters
    
- Query Parameters
    
- Lazy Loading
    

### Example

```typescript
{
 path:'users/:id',
 component:UserComponent
}
```

### Interview Questions

- Route Params vs Query Params
    
- What is Lazy Loading?
    
- Why use Router Outlet?
    

---

## 9. Route Guards

### Learn

```typescript
CanActivate
CanDeactivate
CanLoad
Resolve
```

### Real Example

```text
Login Page

↓

CanActivate

↓

Dashboard
```

### Interview Questions

- CanActivate vs CanLoad
    
- Resolve Guard use case
    

---

# Phase 6: Forms

## 10. Template Driven Forms

### Learn

```html
ngModel
```

Validation

```html
required
minlength
```

---

## 11. Reactive Forms (Must Master)

### Learn

```typescript
FormControl

FormGroup

FormArray

Validators
```

### Interview Questions

- Reactive vs Template Forms
    
- FormGroup vs FormArray
    
- Custom Validators
    

---

# Phase 7: RxJS

## 12. RxJS (Most Asked)

### Learn

### Core Concepts

```text
Observable
Observer
Subscription
Subject
BehaviorSubject
ReplaySubject
AsyncSubject
```

### Operators

#### Transformation

```text
map
switchMap
concatMap
mergeMap
exhaustMap
```

#### Filtering

```text
filter
take
debounceTime
distinctUntilChanged
```

#### Combination

```text
combineLatest
forkJoin
zip
merge
```

### Mermaid

```mermaid
flowchart LR

Observable --> Pipe

Pipe --> map

map --> filter

filter --> subscribe
```

### Interview Questions

- Subject vs BehaviorSubject
    
- switchMap vs mergeMap
    
- concatMap vs exhaustMap
    
- forkJoin vs combineLatest
    

---

# Phase 8: HTTP & APIs

## 13. HttpClient

### Learn

```typescript
GET
POST
PUT
DELETE
PATCH
```

### Learn

- Headers
    
- Params
    
- Error Handling
    

### Interview Questions

- How does HttpClient work?
    
- Global Error Handling?
    

---

## 14. Interceptors

### Learn

```typescript
HttpInterceptor
```

### Real Example

JWT Token Injection

```text
Request

↓

Interceptor

↓

Add JWT

↓

Backend
```

### Interview Questions

- Why use Interceptor?
    
- Multiple Interceptors order?
    

---

# Phase 9: State Management

## 15. Service-Based State Management

### Learn

```typescript
BehaviorSubject
```

### Real Example

Cart Management

---

## 16. NgRx

### Learn

```text
Store
Action
Reducer
Selector
Effect
```

### Mermaid

```mermaid
flowchart LR

Component

--> Action

--> Reducer

--> Store

--> Selector

--> Component
```

### Interview Questions

- Why NgRx?
    
- Reducer vs Effect?
    

---

# Phase 10: Change Detection

## 17. Change Detection

### Learn

Default Strategy

```typescript
Default
```

Optimized

```typescript
OnPush
```

### Learn

- Zone.js
    
- ChangeDetectorRef
    

### Interview Questions

- How Angular Change Detection works?
    
- OnPush benefits?
    

---

# Phase 11: Angular Signals (Angular 16+)

## 18. Signals

### Learn

```typescript
signal()
computed()
effect()
```

### Interview Questions

- Signals vs RxJS
    
- Why Signals introduced?
    

---

# Phase 12: Standalone Components

## 19. Standalone Components

### Learn

```typescript
standalone:true
```

### Learn

- bootstrapApplication()
    
- imports array
    

### Interview Questions

- Standalone vs NgModule
    
- Why Angular moving toward standalone?
    

---

# Phase 13: Advanced Angular

## 20. Content Projection

```html
<ng-content>
```

---

## 21. Dynamic Components

```typescript
ViewContainerRef
```

---

## 22. Custom Pipes

```typescript
@Pipe()
```

---

## 23. ViewChild & ContentChild

```typescript
@ViewChild
@ContentChild
```

---

## 24. Angular Elements

Convert Angular Components to Web Components.

---

# Phase 14: Performance Optimization

## Learn

- Lazy Loading
    
- OnPush
    
- TrackBy
    
- Signals
    
- Pure Pipes
    
- Virtual Scrolling
    

### Interview Questions

- How to improve Angular performance?
    
- TrackBy importance?
    

---

# Phase 15: Testing

## Learn

### Unit Testing

```text
Jasmine
Karma
```

### TestBed

### Mock Services

### Component Testing

### Interview Questions

- Why TestBed?
    
- SpyOn usage?
    

---

# Phase 16: Angular Security

## Learn

### XSS

### CSRF

### Sanitization

### DomSanitizer

### JWT

### OAuth2

### Interview Questions

- How Angular prevents XSS?
    
- What is Sanitization?
    

---

# Phase 17: Angular Architecture (Senior-Level)

## Learn

### Folder Structure

```text
core/
shared/
features/
```

### Design Patterns

- Singleton
    
- Factory
    
- Facade
    
- Strategy
    

### Micro Frontends

### Module Federation

### Monorepo

### Nx

---

# Ultimate Interview Topics (Must Master)

If you master these, you'll clear most Angular interviews:

1. Components
    
2. Lifecycle Hooks
    
3. Change Detection
    
4. RxJS
    
5. Dependency Injection
    
6. Routing
    
7. Reactive Forms
    
8. Interceptors
    
9. Guards
    
10. Signals
    
11. Standalone Components
    
12. NgRx
    
13. Performance Optimization
    
14. Angular Architecture
    
15. Testing
    

---

# Common & Tricky Interview Questions

1. Explain Angular Change Detection internally.
    
2. Zone.js role in Angular?
    
3. OnPush vs Default Strategy?
    
4. Subject vs BehaviorSubject vs ReplaySubject?
    
5. switchMap vs mergeMap vs concatMap vs exhaustMap?
    
6. Constructor vs ngOnInit?
    
7. ViewChild vs ContentChild?
    
8. Pure Pipe vs Impure Pipe?
    
9. Standalone Components vs NgModules?
    
10. Signals vs RxJS?
    
11. How Angular DI works internally?
    
12. Lazy Loading vs Preloading?
    
13. CanActivate vs CanLoad?
    
14. FormGroup vs FormArray?
    
15. TrackBy function importance?
    
16. How Angular prevents XSS?
    
17. How HttpInterceptor chain works?
    
18. What happens when a component is destroyed?
    
19. How does Async Pipe work internally?
    
20. Explain Angular application bootstrap process.
    

## Recommended Learning Order

```text
Angular Fundamentals
        ↓
Components
        ↓
Data Binding
        ↓
Directives
        ↓
Dependency Injection
        ↓
Routing
        ↓
Forms
        ↓
RxJS
        ↓
HttpClient
        ↓
Interceptors
        ↓
Change Detection
        ↓
Signals
        ↓
State Management
        ↓
Performance
        ↓
Testing
        ↓
Security
        ↓
Architecture
```

For interview preparation, spend **40% of your time on RxJS + Change Detection + DI + Routing + Reactive Forms**, because these areas are where most 3–8 years Angular interview questions come from.