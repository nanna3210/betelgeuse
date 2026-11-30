---
notion_page_id: 3f5db6aa-17a8-8161-aac2-e1761d3859a4
---
# Angular Interview Mastery - Chapter 8

# Dependency Injection (DI) Deep Dive

This is one of the most asked Angular interview topics.

Many interviewers don't stop at:

> What is Dependency Injection?

They continue with:

> What is an Injector?

> What is a Provider?

> What is providedIn:'root'?

> Explain Hierarchical Injectors.

> Why is a service singleton?

So let's learn it properly.

---

# Problem Before Dependency Injection

Imagine this file:

## users/users.component.ts

```typescript
export class UsersComponent {

  private userService =
    new UserService();

}
```

Problems:

```text
Tight Coupling

Hard To Test

Hard To Replace

Manual Object Creation
```

---

# Example

Today:

```typescript
new UserService()
```

Tomorrow:

```typescript
new MockUserService()
```

You must modify component code.

Not good.

---

# Angular Solution

Dependency Injection.

---

## users/users.component.ts

```typescript
constructor(
 private userService: UserService
){}
```

Angular creates the object for us.

---

# Simple Definition

Dependency Injection means:

> Instead of a class creating its dependencies, Angular provides them.

---

# Real Project Structure

```text
src/
└── app/

    ├── users/
    │    ├── users.component.ts
    │    ├── users.component.html
    │    └── users.service.ts
    │
    └── products/
         ├── products.component.ts
         ├── products.component.html
         └── products.service.ts
```

---

# Step 1: Create Service

Generate:

```bash
ng g s users/users
```

---

# Folder

```text
users/

├── users.component.ts
├── users.component.html
└── users.service.ts
```

---

# users.service.ts

```typescript
import { Injectable }
from '@angular/core';

@Injectable({
 providedIn:'root'
})
export class UsersService {

 getUsers(){

   return [

     'Rahul',

     'Nanna',

     'John'

   ];

 }

}
```

---

# Why @Injectable()?

This tells Angular:

> This class can participate in Dependency Injection.

---

# Step 2: Inject Service

## users.component.ts

```typescript
import {
 Component,
 OnInit
}
from '@angular/core';

import {
 UsersService
}
from './users.service';

@Component({
 selector:'app-users',
 standalone:true,
 templateUrl:
 './users.component.html'
})
export class UsersComponent
implements OnInit {

 users:string[] = [];

 constructor(
  private usersService:
  UsersService
 ){}

 ngOnInit(){

   this.users =
   this.usersService
       .getUsers();

 }

}
```

---

# Flow

```text
UsersComponent
      │
      ▼
Needs UsersService
      │
      ▼
Angular Injector
      │
      ▼
Creates UsersService
      │
      ▼
Provides Instance
```

---

# What Actually Happens?

When Angular sees:

## users.component.ts

```typescript
constructor(
 private usersService:
 UsersService
){}
```

Angular internally does:

```typescript
const service =
 new UsersService();

const component =
 new UsersComponent(
   service
 );
```

You never write this manually.

---

# Important Terms

---

# Dependency

A dependency is something a class needs.

Example:

## users.component.ts

```typescript
constructor(
 private usersService:
 UsersService
){}
```

Dependency:

```text
UsersService
```

---

# Injector

The Injector is Angular's object factory.

Its job:

```text
Create Objects

Store Objects

Provide Objects
```

---

# Visual Flow

```mermaid
flowchart TD

A[UsersComponent]

--> B[Injector]

B --> C[UsersService]
```

---

# Provider

Provider tells Angular:

```text
How To Create Service
```

Example:

## users.service.ts

```typescript
@Injectable({
 providedIn:'root'
})
```

This registers a provider.

---

# Most Asked Interview Question

# What is providedIn:'root'?

---

## users.service.ts

```typescript
@Injectable({
 providedIn:'root'
})
export class UsersService {}
```

Meaning:

```text
Register Service
Inside Root Injector
```

---

# Result

Entire application shares:

```text
One UsersService Instance
```

---

# Singleton Service

Interview Favorite.

---

# users.component.ts

```typescript
constructor(
 private usersService:
 UsersService
){}
```

---

# dashboard.component.ts

```typescript
constructor(
 private usersService:
 UsersService
){}
```

---

Both receive:

```text
Same Service Instance
```

because:

```typescript
providedIn:'root'
```

creates singleton behavior.

---

# Flow

```mermaid
flowchart TD

RootInjector

--> UsersService

UsersComponent

--> UsersService

DashboardComponent

--> UsersService
```

---

# Proof Example

## users.service.ts

```typescript
@Injectable({
 providedIn:'root'
})
export class UsersService {

 id = Math.random();

}
```

---

## users.component.ts

```typescript
console.log(
 this.usersService.id
);
```

---

## dashboard.component.ts

```typescript
console.log(
 this.usersService.id
);
```

Output:

```text
0.8123

0.8123
```

Same object.

---

# Hierarchical Dependency Injection

This is where interviews become difficult.

Angular has multiple injectors.

```text
Root Injector
      │
      ├── Users Component Injector
      │
      └── Products Component Injector
```

---

# Root Provider

## users.service.ts

```typescript
@Injectable({
 providedIn:'root'
})
```

Single instance everywhere.

---

# Component Provider

Now watch carefully.

---

## users.component.ts

```typescript
@Component({
 selector:'app-users',
 standalone:true,

 providers:[
   UsersService
 ]
})
export class UsersComponent {}
```

---

Now Angular creates:

```text
New Service Instance
For UsersComponent
```

---

# Result

### users.component.ts

Gets:

```text
Instance A
```

---

### dashboard.component.ts

Gets:

```text
Instance B
```

Different instances.

---

# Interview Question

What happens if a service is provided in:

```typescript
providers:[]
```

inside component?

Answer:

A new instance is created for that component and its children.

---

# Hierarchical Search Process

Suppose:

## user-card.component.ts

```typescript
constructor(
 private usersService:
 UsersService
){}
```

Angular searches:

```text
Current Injector
      ↓
Parent Injector
      ↓
Root Injector
```

until service is found.

---

# Flow

```mermaid
flowchart TD

UserCardComponent

--> UserCardInjector

UserCardInjector

--> UsersComponentInjector

UsersComponentInjector

--> RootInjector
```

---

# Real Example

Project:

```text
users/

├── users.component.ts
└── user-card.component.ts
```

---

## users.component.ts

```typescript
@Component({

 providers:[
   UsersService
 ]

})
export class UsersComponent {}
```

---

## user-card.component.ts

```typescript
constructor(
 private usersService:
 UsersService
){}
```

---

Result:

```text
UserCardComponent

Uses Parent's Service Instance
```

because Angular finds it in:

```text
UsersComponent Injector
```

---

# Multiple Services

Project:

```text
users/

├── users.service.ts

products/

├── products.service.ts
```

---

## dashboard.component.ts

```typescript
constructor(

 private usersService:
 UsersService,

 private productsService:
 ProductsService

){}
```

Angular injects both automatically.

---

# Interview Question

Can Angular inject multiple services?

Answer:

```text
YES
```

Through constructor injection.

---

# Service Lifetime

|Provider Location|Lifetime|
|---|---|
|providedIn:'root'|Entire App|
|Component providers|Component Lifetime|
|Lazy Loaded Feature|Feature Lifetime|

---

# Dependency Injection Benefits

---

# Loose Coupling

Bad:

```typescript
new UsersService()
```

---

Good:

```typescript
constructor(
 private usersService:
 UsersService
){}
```

---

# Easy Testing

Mock service can be injected.

Example:

```typescript
MockUsersService
```

instead of:

```typescript
UsersService
```

---

# Reusability

Same service used by:

```text
UsersComponent

DashboardComponent

ReportsComponent
```

---

# Real Interview Questions

---

## Q1

What is Dependency Injection?

Answer:

> Dependency Injection is a design pattern where Angular creates and provides dependencies to a class instead of the class creating them manually.

---

## Q2

What is a Dependency?

Answer:

A dependency is an object required by another class.

Example:

```typescript
UsersService
```

inside:

```typescript
UsersComponent
```

---

## Q3

What is an Injector?

Answer:

The Injector is responsible for creating, storing, and providing service instances.

---

## Q4

What is a Provider?

Answer:

A provider tells Angular how to create a dependency.

---

## Q5

What does providedIn:'root' mean?

Answer:

Register the service in the root injector and create a singleton instance for the entire application.

---

## Q6

What is a Singleton Service?

Answer:

A service with only one shared instance throughout the application.

---

## Q7

Difference Between

### Root Provider

```typescript
providedIn:'root'
```

and

### Component Provider

```typescript
providers:[
 UsersService
]
```

|Root|Component|
|---|---|
|One Instance|New Instance|
|Entire App|Component Scope|
|Singleton|Not Singleton|

---

## Q8

How does Angular find a service?

Answer:

Angular searches:

```text
Current Injector
       ↓
Parent Injector
       ↓
Root Injector
```

---

# Internal Angular DI Flow

```mermaid
flowchart TD

UsersComponent

--> Constructor

Constructor

--> Injector

Injector

--> UsersService

UsersService

--> Component
```

---

# Revision Notes

```text
Dependency
=
Required Object

--------------------------------

Injector
=
Creates And Provides Services

--------------------------------

Provider
=
Service Registration

--------------------------------

providedIn:'root'
=
Root Injector

Singleton Service

--------------------------------

providers:[]
=
Component Scoped Service

--------------------------------

Search Order

Current Injector

↓

Parent Injector

↓

Root Injector
```

# Next Chapter

## Services + HttpClient + API Calls

Using real project files:

```text
src/app/users/

users.component.ts
users.component.html
users.service.ts

src/app/core/

api.service.ts
```

We'll learn:

- HttpClient
    
- GET
    
- POST
    
- PUT
    
- DELETE
    
- PATCH
    
- Query Params
    
- Headers
    
- Observable Responses
    
- Error Handling
    
- Environment URLs
    
- Real Production API Structure
    

This is where Angular meets backend APIs and is asked in almost every interview.