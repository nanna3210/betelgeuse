---
notion_page_id: 3f5db6aa-17a8-816c-9a9a-fe03b7187a7d
---
# Angular Interview Mastery - Chapter 11

# Routing & Navigation Deep Dive

Routing is what makes Angular a **Single Page Application (SPA)**.

Without Routing:

```text
Home Page
Users Page
Products Page
```

would require:

```text
Full Browser Refresh
```

every time.

With Angular Routing:

```text
URL Changes
      ↓
Component Changes
      ↓
No Full Refresh
```

---

# Project Structure

We'll use this project throughout the chapter.

```text
src/
└── app/

    ├── home/
    │    ├── home.component.ts
    │    └── home.component.html
    │
    ├── users/
    │    ├── users.component.ts
    │    └── users.component.html
    │
    ├── user-details/
    │    ├── user-details.component.ts
    │    └── user-details.component.html
    │
    ├── app.routes.ts
    └── app.component.html
```

---

# What is Routing?

Routing maps:

```text
URL
 ↓
Component
```

Example:

|URL|Component|
|---|---|
|/home|HomeComponent|
|/users|UsersComponent|
|/users/101|UserDetailsComponent|

---

# Route Configuration

## app.routes.ts

```typescript
import { Routes }
from '@angular/router';

import {
 HomeComponent
}
from './home/home.component';

import {
 UsersComponent
}
from './users/users.component';

export const routes: Routes = [

 {
   path:'home',
   component:HomeComponent
 },

 {
   path:'users',
   component:UsersComponent
 }

];
```

---

# Application Bootstrap

## app.config.ts

```typescript
import {
 provideRouter
}
from '@angular/router';

import {
 routes
}
from './app.routes';

export const appConfig = {

 providers:[
   provideRouter(routes)
 ]

};
```

---

# Router Outlet

Most important routing concept.

---

# app.component.html

```html
<h1>

 Employee Portal

</h1>

<router-outlet>

</router-outlet>
```

---

# What Does router-outlet Do?

Think of it as:

```text
Placeholder
```

Angular loads route components here.

---

# Flow

User visits:

```text
/users
```

Angular does:

```text
users.component.ts
       ↓
users.component.html
       ↓
router-outlet
```

---

# Visual Flow

```text
app.component.html

<router-outlet>
       │
       ▼
UsersComponent
```

---

# routerLink

Used for navigation.

---

# app.component.html

```html
<nav>

 <a routerLink="/home">

   Home

 </a>

 <a routerLink="/users">

   Users

 </a>

</nav>

<router-outlet>
</router-outlet>
```

---

# Result

Click:

```text
Home
```

Navigate:

```text
/home
```

No browser refresh.

---

# routerLinkActive

Highlight active menu.

---

# app.component.html

```html
<a

 routerLink="/users"

 routerLinkActive="active">

 Users

</a>
```

---

# app.component.css

```css
.active{

 color:green;

 font-weight:bold;

}
```

---

# Programmatic Navigation

Navigate using TypeScript.

---

# users.component.ts

```typescript
import {
 Router
}
from '@angular/router';

export class UsersComponent {

 constructor(
  private router:Router
 ){}

}
```

---

```typescript
goToUsers(){

 this.router.navigate(
   ['/users']
 );

}
```

---

# users.component.html

```html
<button

 (click)="goToUsers()">

 Navigate

</button>
```

---

# Route Parameters

Very important interview topic.

---

# Requirement

Navigate to:

```text
/users/101
```

where:

```text
101 = User ID
```

---

# app.routes.ts

```typescript
{
 path:'users/:id',

 component:
 UserDetailsComponent
}
```

---

# Navigation

## users.component.html

```html
<button

 [routerLink]="[
 '/users',
 101
 ]">

 View User

</button>
```

---

# URL

```text
/users/101
```

---

# Reading Route Params

## user-details.component.ts

```typescript
import {
 ActivatedRoute
}
from '@angular/router';

export class UserDetailsComponent {

 constructor(

  private route:
  ActivatedRoute

 ){}

}
```

---

```typescript
ngOnInit(){

 const id =

 this.route
     .snapshot
     .paramMap
     .get('id');

 console.log(id);

}
```

---

# Output

```text
101
```

---

# Full Flow

```text
users.component.html
       │
       ▼
[routerLink]="['/users',101]"
       │
       ▼
URL

/users/101
       │
       ▼
user-details.component.ts
       │
       ▼
ActivatedRoute
       │
       ▼
id = 101
```

---

# Query Parameters

Another favorite interview topic.

---

# URL

```text
/users?page=1&size=10
```

---

# users.component.ts

```typescript
goToUsers(){

 this.router.navigate(

 ['/users'],

 {

  queryParams:{

   page:1,

   size:10

  }

 }

 );

}
```

---

# Result URL

```text
/users?page=1&size=10
```

---

# Reading Query Params

## users.component.ts

```typescript
ngOnInit(){

 this.route
     .queryParams

     .subscribe(params=>{

        console.log(
         params['page']
        );

     });

}
```

---

# Difference

|Route Param|Query Param|
|---|---|
|/users/101|?page=1|
|Mandatory Resource|Optional Filter|
|paramMap|queryParams|

---

# Nested Routes

Real enterprise projects use this heavily.

---

# Requirement

```text
/dashboard

/dashboard/users

/dashboard/reports
```

---

# app.routes.ts

```typescript
{
 path:'dashboard',

 component:
 DashboardComponent,

 children:[

   {

     path:'users',

     component:
     UsersComponent

   },

   {

     path:'reports',

     component:
     ReportsComponent

   }

 ]
}
```

---

# dashboard.component.html

```html
<h2>

 Dashboard

</h2>

<router-outlet>

</router-outlet>
```

---

# Flow

```text
DashboardComponent
       │
       ▼
router-outlet
       │
       ▼
UsersComponent
```

---

# Lazy Loading

Extremely important interview topic.

---

# Problem

Large application.

```text
100 Components

50 Modules

20 MB Bundle
```

Everything loads at startup.

Slow.

---

# Solution

Lazy Loading.

Load only when needed.

---

# app.routes.ts

```typescript
{
 path:'users',

 loadComponent:() =>

 import(

 './users/users.component'

 )

 .then(

   m => m.UsersComponent

 )

}
```

---

# Flow

```text
Application Starts
        │
        ▼
Users Component
NOT Loaded

        │
User Visits /users

        ▼

Users Component Loaded
```

---

# Benefits

```text
Smaller Bundle

Faster Startup

Better Performance
```

---

# Route Guards

Very frequently asked.

---

# Requirement

Only logged-in users can access:

```text
/admin
```

---

# auth.guard.ts

```typescript
import {
 CanActivateFn
}
from '@angular/router';

export const authGuard:
CanActivateFn = ()=>{

 const loggedIn = true;

 return loggedIn;

};
```

---

# app.routes.ts

```typescript
{
 path:'admin',

 component:
 AdminComponent,

 canActivate:[
  authGuard
 ]
}
```

---

# Flow

```text
User Navigates
      ↓
Guard Executes
      ↓
true
      ↓
Allow Access

false
      ↓
Block Access
```

---

# Common Guards

|Guard|Purpose|
|---|---|
|CanActivate|Enter Route|
|CanDeactivate|Leave Route|
|Resolve|Load Data First|
|CanMatch|Route Matching|

---

# CanDeactivate Example

---

# edit-user.component.ts

```typescript
export class EditUserComponent {

 hasUnsavedChanges =
 true;

}
```

---

# can-deactivate.guard.ts

```typescript
export const canDeactivateGuard =

(component:any)=>{

 return confirm(

  'Leave page?'

 );

};
```

---

# Result

User tries to leave:

```text
Prompt Appears
```

---

# Resolver

Senior-level topic.

---

# Problem

Page loads first.

Data loads later.

User sees empty screen.

---

# Solution

Resolver.

Load data before component.

---

# user.resolver.ts

```typescript
export const userResolver =

 ()=>{

   return inject(
     UsersService
   )

   .getUsers();

 };
```

---

# app.routes.ts

```typescript
{
 path:'users',

 component:
 UsersComponent,

 resolve:{

  users:
  userResolver

 }

}
```

---

# users.component.ts

```typescript
ngOnInit(){

 this.users =

 this.route
     .snapshot
     .data['users'];

}
```

---

# Router Events

Useful for loaders.

---

# app.component.ts

```typescript
import {

 Router,

 NavigationStart,

 NavigationEnd

}

from '@angular/router';
```

---

```typescript
constructor(

 private router:Router

){

 this.router.events

 .subscribe(event=>{

   if(

    event instanceof
    NavigationStart

   ){

      console.log(
       'Loading'
      );

   }

   if(

    event instanceof
    NavigationEnd

   ){

      console.log(
       'Loaded'
      );

   }

 });

}
```

---

# Navigation Extras

---

## users.component.ts

```typescript
this.router.navigate(

 ['/users'],

 {

  queryParams:{

   page:1

  },

  fragment:'top'

 }

);
```

---

Generated URL:

```text
/users?page=1#top
```

---

# Interview Questions

## Q1

What is router-outlet?

Answer:

A placeholder where Angular dynamically loads routed components.

---

## Q2

Difference between routerLink and navigate()?

|routerLink|navigate()|
|---|---|
|Template|TypeScript|
|HTML Navigation|Programmatic Navigation|

---

## Q3

Difference between Route Param and Query Param?

Route Param:

```text
/users/101
```

Query Param:

```text
/users?page=1
```

---

## Q4

Why Lazy Loading?

Answer:

```text
Smaller Initial Bundle

Faster Startup

Better Performance
```

---

## Q5

Difference between CanActivate and CanDeactivate?

CanActivate:

```text
Before Entering Route
```

CanDeactivate:

```text
Before Leaving Route
```

---

## Q6

What is Resolver?

Answer:

Preloads route data before the component is created.

---

## Q7

How do you read route parameters?

```typescript
this.route
    .snapshot
    .paramMap
    .get('id');
```

---

## Q8

How do you read query parameters?

```typescript
this.route
    .queryParams
    .subscribe();
```

---

# Revision Notes

```text
Routing
=
URL → Component

--------------------------------

router-outlet
=
Placeholder

--------------------------------

routerLink
=
Template Navigation

--------------------------------

router.navigate()
=
Programmatic Navigation

--------------------------------

Route Params

/users/101

paramMap

--------------------------------

Query Params

?page=1

queryParams

--------------------------------

Lazy Loading

loadComponent()

--------------------------------

Guards

CanActivate
CanDeactivate

--------------------------------

Resolver

Preload Data

--------------------------------

Router Events

NavigationStart
NavigationEnd
```

# Next Chapter (Extremely Important)

## Reactive Forms Deep Dive

Real files:

```text
src/app/user-form/

user-form.component.ts
user-form.component.html

validators/

email.validator.ts
password.validator.ts
```

We'll cover:

- FormControl
    
- FormGroup
    
- FormArray
    
- Validators
    
- Custom Validators
    
- Dynamic Forms
    
- Cross Field Validation
    
- setValue vs patchValue
    
- updateValueAndValidity
    
- valueChanges
    
- statusChanges
    
- Interview Questions
    

Reactive Forms are one of the most frequently asked Angular interview topics, especially for 2–8 years experience roles.