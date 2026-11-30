---
notion_page_id: 3f5db6aa-17a8-816b-8df5-e1beab294dce
---
# RxJS Mastery Roadmap — Angular Real-World Learning Path

Since you're building a fresh Angular app, we’ll learn RxJS exactly how senior Angular developers use it in production systems.

Goal:

- Understand RxJS deeply
    
- Build real Angular features
    
- Think reactively
    
- Crack interviews confidently
    
- Avoid common enterprise mistakes
    

---

# What We Will Build During Learning

Inside one Angular app we’ll gradually build:

|Feature|RxJS Concepts|
|---|---|
|Counter|Observable basics|
|Search autocomplete|debounceTime + switchMap|
|Live dashboard|interval + combineLatest|
|Authentication state|BehaviorSubject|
|Notifications|Subject|
|File upload|mergeMap|
|Payment queue|concatMap|
|Login spam prevention|exhaustMap|
|API caching|shareReplay|
|Auto cleanup|takeUntil|
|Real-time cart|state streams|
|Infinite scrolling|higher-order operators|
|Reactive forms|valueChanges|
|Route data streams|ActivatedRoute observables|

---

# Complete RxJS Syllabus (Enterprise + Interview Focused)

# PHASE 1 — Reactive Programming Foundations

## Goal

Understand WHAT RxJS is and HOW streams work.

---

## Topics

### 1. What is Reactive Programming?

- Push vs Pull
    
- Sync vs Async
    
- Streams
    
- Event-driven systems
    

### 2. Observable Fundamentals

- Observable creation
    
- subscribe()
    
- next/error/complete
    
- teardown logic
    

### 3. Subscription Lifecycle

- unsubscribe()
    
- memory leaks
    
- cleanup
    

### 4. Cold vs Hot Observables

- Angular HttpClient behavior
    
- event streams
    
- multicast
    

---

## Practical Projects

- Counter app
    
- Timer app
    
- Click tracker
    
- Live mouse coordinates
    

---

## Interview Questions

### Q: Difference between Promise and Observable?

### Q: Why are Observables lazy?

### Q: What is teardown logic?

### Q: Difference between hot and cold observable?

---

# PHASE 2 — Core Operators

## Goal

Learn how streams transform.

---

## Topics

### Transformation Operators

- map
    
- pluck
    
- scan
    

### Filtering Operators

- filter
    
- take
    
- first
    
- skip
    
- distinctUntilChanged
    
- debounceTime
    
- throttleTime
    

### Side Effect Operators

- tap
    
- finalize
    

---

## Practical Projects

- Search filter
    
- Debounced search input
    
- Infinite counter
    
- Typing detector
    

---

## Interview Questions

### Q: map vs tap?

### Q: debounceTime vs throttleTime?

### Q: scan vs reduce?

### Q: Why distinctUntilChanged in search?

---

# PHASE 3 — Subjects Deep Dive

## Goal

Master shared streams and state management.

---

## Topics

### Subject

### BehaviorSubject

### ReplaySubject

### AsyncSubject

### Multicasting

### Shared state

---

## Practical Projects

- Auth state
    
- Dark/light theme state
    
- Notification system
    
- Shared cart service
    

---

## Interview Questions

### Q: Subject vs BehaviorSubject?

### Q: Why BehaviorSubject for auth?

### Q: ReplaySubject use cases?

### Q: Can Subject cause memory leaks?

---

# PHASE 4 — Angular + RxJS Integration

## Goal

Use RxJS properly inside Angular.

---

## Topics

### HttpClient Observables

### Reactive Forms valueChanges

### Route params Observables

### Async Pipe

### Component communication

### Smart vs dumb components

---

## Practical Projects

- Product search
    
- Reactive form validation
    
- Dynamic routing
    
- User dashboard
    

---

## Interview Questions

### Q: Why async pipe?

### Q: Why avoid manual subscribe?

### Q: Why HttpClient observables are cold?

### Q: Best practices for Angular RxJS?

---

# PHASE 5 — Higher Order Mapping Operators (MOST IMPORTANT)

## Goal

Master enterprise-level async control.

---

# Operators

## switchMap

Cancel previous request

### Real Usage

- search autocomplete
    
- live suggestions
    

---

## mergeMap

Parallel execution

### Real Usage

- file uploads
    
- notifications
    

---

## concatMap

Sequential processing

### Real Usage

- payment processing
    
- ordered API calls
    

---

## exhaustMap

Ignore duplicate triggers

### Real Usage

- login button
    
- checkout button
    

---

# Practical Projects

|Feature|Operator|
|---|---|
|Search|switchMap|
|Multi upload|mergeMap|
|Payment queue|concatMap|
|Login spam prevention|exhaustMap|

---

# Interview Questions

### Q: switchMap vs mergeMap?

### Q: Why exhaustMap for login?

### Q: concatMap vs mergeMap?

### Q: What causes race conditions?

---

# PHASE 6 — Combination Operators

## Goal

Handle multiple streams together.

---

## Topics

### combineLatest

### forkJoin

### zip

### withLatestFrom

---

## Practical Projects

- Dashboard aggregation
    
- Multi API requests
    
- User + settings loader
    
- Real-time analytics
    

---

## Interview Questions

### Q: combineLatest vs forkJoin?

### Q: forkJoin vs Promise.all?

### Q: zip use cases?

---

# PHASE 7 — Error Handling & Cleanup

## Goal

Build production-safe applications.

---

## Topics

### catchError

### retry

### retryWhen

### finalize

### takeUntil

---

## Practical Projects

- Retry failed APIs
    
- Global error handling
    
- Loading spinners
    
- Auto cleanup
    

---

## Interview Questions

### Q: catchError placement importance?

### Q: finalize use case?

### Q: Why takeUntil?

---

# PHASE 8 — Performance & Optimization

## Goal

Think like a senior Angular engineer.

---

## Topics

### shareReplay

### caching

### duplicate API prevention

### memory optimization

### avoiding nested subscriptions

---

## Practical Projects

- Cached user service
    
- Shared API state
    
- Optimized dashboard
    

---

## Interview Questions

### Q: Why shareReplay?

### Q: Nested subscribe problem?

### Q: How memory leaks happen?

---

# PHASE 9 — Advanced RxJS

## Goal

Senior-level reactive architecture.

---

## Topics

### Custom operators

### Scheduler concepts

### Higher-order observables

### Marble thinking

### Reactive state architecture

---

## Practical Projects

- Mini RxJS store
    
- Real-time websocket app
    
- Event bus
    
- Chat app
    

---

## Interview Questions

### Q: What are schedulers?

### Q: What is marble testing?

### Q: Higher-order observable meaning?

---

# PHASE 10 — Enterprise Angular Architecture

## Goal

Use RxJS like enterprise teams.

---

## Topics

### Facade pattern

### State streams

### Reactive data services

### ComponentStore concepts

### Signal interoperability

### RxJS with OnPush

---

## Practical Projects

- Enterprise dashboard
    
- Cart architecture
    
- Notification center
    
- Auth refresh flow
    

---

## Interview Questions

### Q: RxJS vs Signals?

### Q: OnPush + RxJS best practices?

### Q: Facade pattern benefits?

---

# How We Will Learn

Every topic will follow this structure:

---

# 1. Theory (Minimal)

Only important concepts.

---

# 2. Internal Working

How RxJS behaves internally.

---

# 3. Angular Practical Example

Real enterprise use case.

---

# 4. Common Mistakes

What juniors do wrong.

---

# 5. Interview Questions

Real interview patterns.

---

# 6. Architecture Thinking

Why senior developers use it.

---

# 7. Performance Implications

Memory leaks, subscriptions, optimization.

---

# Our Learning Order (Very Important)

```txt
Observable
→ Subscription
→ pipe
→ map/filter/tap
→ Subject
→ BehaviorSubject
→ debounceTime
→ distinctUntilChanged
→ switchMap
→ mergeMap
→ concatMap
→ exhaustMap
→ combineLatest
→ forkJoin
→ catchError
→ shareReplay
→ takeUntil
→ Advanced Architecture
```

---

# App We Should Create

We should create this Angular app structure:

```txt
rxjs-mastery-app/
 ├── auth/
 ├── dashboard/
 ├── search/
 ├── uploads/
 ├── payments/
 ├── notifications/
 ├── shared/
 └── core/
```

Each module will teach specific RxJS patterns.

---

# Recommended Angular Setup

Use:

- Standalone Components
    
- Angular latest version
    
- Reactive Forms
    
- OnPush
    
- Signals later
    
- RxJS 7+
    

---

# Most Important RxJS Skills for Interviews

If you master these deeply, you're already above most Angular developers:

|Skill|Importance|
|---|---|
|switchMap|EXTREMELY HIGH|
|BehaviorSubject|EXTREMELY HIGH|
|Async Pipe|EXTREMELY HIGH|
|takeUntil|VERY HIGH|
|shareReplay|VERY HIGH|
|combineLatest|HIGH|
|exhaustMap|HIGH|
|mergeMap vs concatMap|VERY HIGH|

---

# Senior Developer Mentality

Junior developers:

- use subscribe everywhere
    

Senior developers:

- compose streams
    
- avoid imperative code
    
- think in data flows
    

---

# Example

Junior:

```ts
this.http.get().subscribe(res => {
  this.data = res;
});
```

Senior:

```ts
data$ = this.http.get().pipe(
  shareReplay(1)
);
```

Template:

```html
<div *ngFor="let item of data$ | async">
```

Reactive architecture.

---

# Our Next Step

We should now start with:

# PHASE 1 — Observable Fundamentals

Specifically:

1. Reactive Programming Mindset
    
2. What exactly is Observable internally
    
3. Observable execution flow
    
4. Subscription lifecycle
    
5. Cold vs Hot Observables
    
6. Building first Angular reactive component
    

That foundation is critical before operators.