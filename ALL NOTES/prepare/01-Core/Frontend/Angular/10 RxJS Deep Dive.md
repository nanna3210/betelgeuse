---
notion_page_id: 3f5db6aa-17a8-81af-96da-f1a799f5004f
---
# Angular Interview Mastery - Chapter 10

# RxJS Deep Dive

This is one of the most important Angular interview topics.

Many Angular developers can write:

```typescript
this.http.get(...)
```

but struggle to explain:

```text
Observable
Subscription
Subject
BehaviorSubject
switchMap
mergeMap
```

Senior-level interviews often spend 20–30 minutes on RxJS alone.

---

# What is RxJS?

RxJS = Reactive Extensions for JavaScript.

Angular uses RxJS for:

```text
HTTP Calls

Form Changes

Route Changes

State Management

WebSocket Events

User Events
```

---

# Why Do We Need RxJS?

Imagine:

## users.service.ts

```typescript
getUsers() {

  return this.http.get(
    '/api/users'
  );

}
```

Response may come:

```text
Immediately

After 1 second

After 10 seconds

Never
```

RxJS helps manage asynchronous data streams.

---

# Real Project Structure

We'll use:

```text
src/
└── app/

    ├── users/
    │    ├── users.component.ts
    │    ├── users.component.html
    │    └── users.service.ts
    │
    └── search/
         ├── search.component.ts
         └── search.component.html
```

---

# Observable

Most important concept.

---

## users.service.ts

```typescript
import { Observable }
from 'rxjs';

getUsers(): Observable<any>{

  return this.http.get(
    '/api/users'
  );

}
```

---

# Definition

Observable = Data Producer

Think:

```text
Netflix
```

produces movies.

You subscribe to watch.

Similarly:

```text
Observable
```

produces values.

---

# Visual Flow

```text
Observable
     ↓
Value
     ↓
Value
     ↓
Value
```

---

# Creating Observable

## users.service.ts

```typescript
import {
 Observable
}
from 'rxjs';

getNumbers(){

 return new Observable(

   observer => {

      observer.next(1);

      observer.next(2);

      observer.next(3);

      observer.complete();

   }

 );

}
```

---

# Observer

Observer consumes values.

---

## users.component.ts

```typescript
ngOnInit(){

 this.usersService
     .getNumbers()

     .subscribe({

       next:value => {

         console.log(value);

       },

       complete:()=>{

         console.log(
          'Completed'
         );

       }

     });

}
```

---

# Output

```text
1

2

3

Completed
```

---

# Flow

```text
Observable
     ↓
Observer
     ↓
next()
```

---

# Subscription

When you call:

## users.component.ts

```typescript
.subscribe(...)
```

Angular creates:

```typescript
Subscription
```

---

# Example

## users.component.ts

```typescript
import {
 Subscription
}
from 'rxjs';

export class UsersComponent {

 subscription!: Subscription;

}
```

---

```typescript
ngOnInit(){

 this.subscription =

 this.usersService
     .getNumbers()
     .subscribe();

}
```

---

```typescript
ngOnDestroy(){

 this.subscription
     .unsubscribe();

}
```

---

# Why unsubscribe()?

Prevents:

```text
Memory Leaks
```

---

# Subject

Most asked RxJS interview topic.

---

# Observable

```text
One Producer
```

---

# Subject

```text
Producer + Consumer
```

Can both:

```text
Emit Values

Receive Values
```

---

# users.service.ts

```typescript
import {
 Subject
}
from 'rxjs';

export class UsersService {

 userSubject =
 new Subject<string>();

}
```

---

# users.component.ts

```typescript
ngOnInit(){

 this.usersService
     .userSubject

     .subscribe(user => {

       console.log(user);

     });

}
```

---

# dashboard.component.ts

```typescript
sendUser(){

 this.usersService
     .userSubject

     .next('Nanna');

}
```

---

# Flow

```text
dashboard.component.ts
       │
       ▼
userSubject.next()
       │
       ▼
users.component.ts
       │
       ▼
subscribe()
```

---

# Real Use Case

Sibling Communication.

```text
Navbar Component

       ↓

Shared Service

       ↓

Dashboard Component
```

---

# BehaviorSubject

Interview favorite.

---

# Problem with Subject

Late subscribers miss old values.

---

## users.service.ts

```typescript
userSubject.next(
 'Nanna'
);
```

New subscriber joins later.

Receives:

```text
Nothing
```

---

# Solution

BehaviorSubject.

---

## users.service.ts

```typescript
import {
 BehaviorSubject
}
from 'rxjs';

export class UsersService {

 userSubject =

 new BehaviorSubject(
   'Guest'
 );

}
```

---

# users.component.ts

```typescript
ngOnInit(){

 this.usersService
     .userSubject

     .subscribe(user => {

       console.log(user);

     });

}
```

---

# Output

Immediately:

```text
Guest
```

Even if nothing emitted yet.

---

# Then

## dashboard.component.ts

```typescript
updateUser(){

 this.usersService
     .userSubject

     .next('Nanna');

}
```

Output:

```text
Guest

Nanna
```

---

# Interview Answer

BehaviorSubject always stores and emits the latest value to new subscribers.

---

# Subject vs BehaviorSubject

|Subject|BehaviorSubject|
|---|---|
|No Initial Value|Requires Initial Value|
|No Current Value|Stores Current Value|
|Late Subscribers Miss Data|Late Subscribers Get Latest Value|

---

# ReplaySubject

Stores multiple previous values.

---

## users.service.ts

```typescript
import {
 ReplaySubject
}
from 'rxjs';

userSubject =

new ReplaySubject(3);
```

---

```typescript
userSubject.next('A');

userSubject.next('B');

userSubject.next('C');

userSubject.next('D');
```

---

New subscriber receives:

```text
B

C

D
```

because buffer size:

```typescript
3
```

---

# AsyncSubject

Emits only last value.

---

## users.service.ts

```typescript
import {
 AsyncSubject
}
from 'rxjs';

const subject =

new AsyncSubject();
```

---

```typescript
subject.next('A');

subject.next('B');

subject.next('C');

subject.complete();
```

Output:

```text
C
```

Only final value.

---

# RxJS Operators

Most interview questions come from here.

---

# map()

Transforms data.

---

## users.service.ts

```typescript
getUsers(){

 return this.http
            .get<any[]>(
             '/api/users'
            )

            .pipe(

              map(users => {

                return users.map(

                  user => user.name

                );

              })

            );

}
```

---

Input:

```json
[
 {
  "id":1,
  "name":"Rahul"
 }
]
```

Output:

```json
[
 "Rahul"
]
```

---

# filter()

Filters values.

---

## users.component.ts

```typescript
import {
 from
}
from 'rxjs';
```

---

```typescript
from([1,2,3,4,5])

.pipe(

 filter(
  value => value > 3
 )

)

.subscribe(console.log);
```

Output:

```text
4

5
```

---

# Search Feature Example

Very common interview topic.

---

# search.component.html

```html
<input

 #searchBox

 type="text">
```

---

# search.component.ts

```typescript
import {

 fromEvent

}
from 'rxjs';
```

---

# debounceTime()

Wait before firing.

---

## search.component.ts

```typescript
fromEvent(
 searchBox,
 'input'
)

.pipe(

 debounceTime(500)

)
```

---

# Example

User types:

```text
A

An

Ang

Angu

Angular
```

Angular waits:

```text
500ms
```

before API call.

---

# distinctUntilChanged()

Avoid duplicate calls.

---

## search.component.ts

```typescript
.pipe(

 debounceTime(500),

 distinctUntilChanged()

)
```

---

Typing:

```text
Angular

Angular
```

Second call skipped.

---

# switchMap()

Most important operator.

---

# Problem

User types:

```text
A
Angular
Angular 20
```

Three API calls.

Older response may arrive later.

Wrong data displayed.

---

# Solution

## search.component.ts

```typescript
fromEvent(
 searchBox,
 'input'
)

.pipe(

 debounceTime(500),

 switchMap(() => {

   return this.userService
              .searchUsers();

 })

)
```

---

# Behavior

```text
New Request
      ↓
Cancel Previous Request
```

---

# Interview Answer

switchMap cancels previous inner subscriptions when a new value arrives.

---

# mergeMap()

Allows all requests.

---

```text
Request 1

Request 2

Request 3
```

All execute simultaneously.

---

# concatMap()

Queue requests.

---

```text
Request 1

↓

Complete

↓

Request 2

↓

Complete

↓

Request 3
```

---

# exhaustMap()

Ignore new requests until current finishes.

---

Example:

Login button.

User clicks:

```text
Login

Login

Login

Login
```

Only first request executes.

---

# Operator Comparison

|Operator|Behavior|
|---|---|
|switchMap|Cancel Previous|
|mergeMap|Parallel|
|concatMap|Sequential|
|exhaustMap|Ignore New|

---

# Interview Favorite Question

### Search Box?

Answer:

```typescript
switchMap
```

---

### File Upload Queue?

Answer:

```typescript
concatMap
```

---

### Login Button?

Answer:

```typescript
exhaustMap
```

---

### Parallel API Calls?

Answer:

```typescript
mergeMap
```

---

# combineLatest()

Combines latest values.

---

## users.component.ts

```typescript
combineLatest([

 userObservable,

 roleObservable

])
```

---

Whenever either changes:

```text
Latest User

+

Latest Role
```

emitted.

---

# forkJoin()

Waits for all APIs.

---

## dashboard.component.ts

```typescript
forkJoin({

 users:

 this.usersService
     .getUsers(),

 products:

 this.productsService
     .getProducts()

})
```

---

Output only after:

```text
Users Loaded

AND

Products Loaded
```

---

# Async Pipe

Very important.

---

# users.component.ts

```typescript
users$ =

this.usersService
    .getUsers();
```

---

# users.component.html

```html
@for(
 user of users$ | async;
 track user.id
){

 <li>

  {{ user.name }}

 </li>

}
```

---

# Benefits

No manual:

```typescript
subscribe()

unsubscribe()
```

Angular handles it.

---

# Interview Question

Why Async Pipe?

Answer:

```text
Auto Subscribe

Auto Unsubscribe

Cleaner Code
```

---

# Memory Leak Example

Bad:

## users.component.ts

```typescript
ngOnInit(){

 this.usersService
     .getUsers()

     .subscribe();

}
```

---

Component destroyed.

Subscription remains.

Memory leak.

---

# Fix 1

```typescript
unsubscribe()
```

inside:

```typescript
ngOnDestroy()
```

---

# Fix 2 (Modern Angular)

```typescript
Async Pipe
```

---

# RxJS Interview Questions

### Observable vs Promise?

Observable:

```text
Multiple Values

Cancelable

Lazy
```

Promise:

```text
Single Value

Not Cancelable

Eager
```

---

### Subject vs BehaviorSubject?

BehaviorSubject stores latest value and requires an initial value.

---

### Why switchMap for Search?

Cancels old requests and keeps only the latest request active.

---

### Why Async Pipe?

Automatically manages subscription lifecycle.

---

# Revision Notes

```text
Observable
=
Data Producer

Observer
=
Data Consumer

Subscription
=
Connection

Subject
=
Producer + Consumer

BehaviorSubject
=
Stores Latest Value

ReplaySubject
=
Stores Previous Values

AsyncSubject
=
Emits Last Value

--------------------------------

map()
Transform

filter()
Filter

debounceTime()
Delay

distinctUntilChanged()
Skip Duplicates

--------------------------------

switchMap()
Cancel Previous

mergeMap()
Parallel

concatMap()
Queue

exhaustMap()
Ignore New

--------------------------------

combineLatest()
Latest Values

forkJoin()
Wait For All

--------------------------------

Async Pipe

Auto Subscribe

Auto Unsubscribe
```

# Next Chapter (Very Frequently Asked)

## Routing & Navigation Deep Dive

Real files:

```text
src/app/

home/
home.component.ts
home.component.html

users/
users.component.ts
users.component.html

user-details/
user-details.component.ts
user-details.component.html
```

We'll cover:

- Router
    
- RouterOutlet
    
- routerLink
    
- Route Parameters
    
- Query Parameters
    
- Nested Routes
    
- Lazy Loading
    
- Route Guards
    
- Resolver
    
- Navigation Extras
    
- Router Events
    
- Interview Questions
    

This is one of the most commonly asked Angular interview topics for 2–10 years experience levels.