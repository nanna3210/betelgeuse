---
notion_page_id: 3f5db6aa-17a8-8143-ad7f-de96ba3da4a7
---
# Angular Interview Mastery - Chapter 9

# Services + HttpClient + API Calls

This is one of the most practical Angular topics.

Almost every Angular application does:

```text
Frontend
    ↓
API Call
    ↓
Backend
    ↓
Database
```

Interviewers commonly ask:

- How do you call APIs in Angular?
    
- Why does HttpClient return Observables?
    
- GET vs POST vs PUT vs PATCH?
    
- Where should API calls be written?
    
- How do you handle errors?
    
- How do you pass headers and query params?
    

---

# Project Structure

We'll use a realistic project structure.

```text
src/
└── app/

    ├── users/
    │    ├── users.component.ts
    │    ├── users.component.html
    │    └── users.service.ts
    │
    ├── core/
    │    └── api.service.ts
    │
    └── models/
         └── user.model.ts

src/
└── environments/

    ├── environment.ts
    └── environment.prod.ts
```

---

# Why Use Services For API Calls?

Bad Practice:

## users.component.ts

```typescript
export class UsersComponent {

  constructor(
    private http: HttpClient
  ){}

  ngOnInit(){

    this.http.get('/users')
      .subscribe();

  }

}
```

---

Problems:

```text
Component becomes large

API logic scattered

Hard to test

Not reusable
```

---

# Better Approach

```text
users.component.ts
       ↓
users.service.ts
       ↓
HttpClient
       ↓
Backend
```

---

# Step 1: Import HttpClient

## app.config.ts

(Standalone Angular)

```typescript
import {
 provideHttpClient
}
from '@angular/common/http';

export const appConfig = {

 providers:[
   provideHttpClient()
 ]

};
```

---

# Traditional Module Version

## app.module.ts

```typescript
imports:[
 HttpClientModule
]
```

---

# Create Service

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

}
```

---

# GET Request

Most common API call.

---

Backend Endpoint:

```http
GET /api/users
```

---

# users.service.ts

```typescript
import {
 HttpClient
}
from '@angular/common/http';

@Injectable({
 providedIn:'root'
})
export class UsersService {

 constructor(
  private http: HttpClient
 ){}

 getUsers(){

   return this.http.get(
     '/api/users'
   );

 }

}
```

---

# users.component.ts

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

export class UsersComponent
implements OnInit {

 users:any[]=[];

 constructor(
  private usersService:
  UsersService
 ){}

 ngOnInit(){

   this.usersService
       .getUsers()
       .subscribe(response => {

          this.users = response as any[];

       });

 }

}
```

---

# Flow

```text
users.component.ts
       ↓
users.service.ts
       ↓
HttpClient
       ↓
Backend API
       ↓
Response
       ↓
Component
```

---

# Why subscribe()?

Interview favorite.

---

# users.service.ts

```typescript
return this.http.get(
 '/api/users'
);
```

Returns:

```typescript
Observable
```

NOT actual data.

---

Data arrives later.

So:

```typescript
.subscribe(...)
```

is needed.

---

# Visual Flow

```text
Observable Created
       ↓
subscribe()
       ↓
API Request Sent
       ↓
Response Received
       ↓
Callback Executes
```

---

# POST Request

Used to create data.

---

Backend:

```http
POST /api/users
```

---

# users.service.ts

```typescript
addUser(user:any){

 return this.http.post(

   '/api/users',

   user

 );

}
```

---

# users.component.ts

```typescript
saveUser(){

 const user = {

   name:'Nanna',

   age:28

 };

 this.usersService
     .addUser(user)
     .subscribe();

}
```

---

# Request Body

```json
{
 "name":"Nanna",
 "age":28
}
```

---

# PUT Request

Used for complete update.

---

Backend:

```http
PUT /api/users/101
```

---

# users.service.ts

```typescript
updateUser(
 id:number,
 user:any
){

 return this.http.put(

   `/api/users/${id}`,

   user

 );

}
```

---

# PATCH Request

Partial update.

---

Backend:

```http
PATCH /api/users/101
```

---

# users.service.ts

```typescript
updateUserName(
 id:number,
 name:string
){

 return this.http.patch(

   `/api/users/${id}`,

   {
     name:name
   }

 );

}
```

---

# Difference

PUT

```json
{
 "id":101,
 "name":"Nanna",
 "age":28
}
```

Entire object.

---

PATCH

```json
{
 "name":"Nanna"
}
```

Only changed fields.

---

# DELETE Request

---

Backend:

```http
DELETE /api/users/101
```

---

# users.service.ts

```typescript
deleteUser(
 id:number
){

 return this.http.delete(

   `/api/users/${id}`

 );

}
```

---

# Query Parameters

Very common.

---

Backend:

```http
GET /api/users?page=1&size=10
```

---

# users.service.ts

```typescript
import {
 HttpParams
}
from '@angular/common/http';

getUsers(){

 const params =
 new HttpParams()

 .set('page','1')

 .set('size','10');

 return this.http.get(

  '/api/users',

  { params }

 );

}
```

---

# Actual URL

```http
/api/users?page=1&size=10
```

---

# Request Headers

Used for:

```text
Authorization

Language

Custom Headers
```

---

# users.service.ts

```typescript
import {
 HttpHeaders
}
from '@angular/common/http';
```

---

```typescript
const headers =
new HttpHeaders({

 Authorization:
 'Bearer token123'

});
```

---

```typescript
return this.http.get(

 '/api/users',

 { headers }

);
```

---

# Environment Variables

Never hardcode URLs.

Bad:

```typescript
'/api/users'
```

or

```typescript
'https://myserver.com/api/users'
```

everywhere.

---

# environment.ts

```typescript
export const environment = {

 apiUrl:

 'https://dev-api.com'

};
```

---

# environment.prod.ts

```typescript
export const environment = {

 apiUrl:

 'https://prod-api.com'

};
```

---

# users.service.ts

```typescript
import {
 environment
}
from '../../environments/environment';
```

---

```typescript
return this.http.get(

 `${environment.apiUrl}/users`

);
```

---

# Real Production Example

## users.service.ts

```typescript
getUsers(){

 return this.http.get(

 `${environment.apiUrl}/users`

 );

}
```

---

Dev:

```text
https://dev-api.com/users
```

---

Prod:

```text
https://prod-api.com/users
```

---

# Error Handling

Extremely important.

---

# users.service.ts

```typescript
getUsers(){

 return this.http.get(

   '/api/users'

 );

}
```

---

# users.component.ts

```typescript
ngOnInit(){

 this.usersService
     .getUsers()

     .subscribe({

       next:(response)=>{

         this.users =
         response as any[];

       },

       error:(error)=>{

         console.log(error);

       }

     });

}
```

---

# Better Error Handling

Using RxJS operators.

---

# users.service.ts

```typescript
import {
 catchError,
 throwError
}
from 'rxjs';
```

---

```typescript
getUsers(){

 return this.http.get(

   '/api/users'

 ).pipe(

   catchError(error => {

      console.log(error);

      return throwError(
        ()=>error
      );

   })

 );

}
```

---

# Interview Question

Why handle errors in service?

Because:

```text
Reusable

Centralized

Cleaner Components
```

---

# Strong Typing

Never use:

```typescript
any
```

in production.

---

# models/user.model.ts

```typescript
export interface User {

 id:number;

 name:string;

 email:string;

}
```

---

# users.service.ts

```typescript
getUsers(){

 return this.http.get<User[]>(

   '/api/users'

 );

}
```

---

# users.component.ts

```typescript
users:User[]=[];
```

---

Benefits:

```text
Autocomplete

Compile-time Errors

Type Safety
```

---

# Observable vs Promise

Huge interview question.

---

# HttpClient Returns

```typescript
Observable
```

---

Why Angular chose Observables?

```text
Cancellation

Multiple Values

RxJS Operators

Reactive Programming
```

---

# Interview Answer

### Why HttpClient returns Observable instead of Promise?

Because Observables provide cancellation, lazy execution, operators like map/switchMap, and better support for reactive programming.

---

# Real Interview Questions

### Q1

Where should API calls be written?

Answer:

```text
Service Layer
```

not directly inside components.

---

### Q2

Why does HttpClient return Observable?

Answer:

```text
Lazy Execution

Cancellation

RxJS Integration
```

---

### Q3

Difference Between PUT and PATCH?

PUT:

```text
Complete Update
```

PATCH:

```text
Partial Update
```

---

### Q4

Difference Between GET and POST?

GET:

```text
Fetch Data
```

POST:

```text
Create Data
```

---

### Q5

How do you send Query Parameters?

Using:

```typescript
HttpParams
```

---

### Q6

How do you send Headers?

Using:

```typescript
HttpHeaders
```

---

### Q7

Where should Base URL be stored?

```typescript
environment.ts
```

---

# Complete Production Flow

```mermaid
flowchart TD

A[users.component.ts]

--> B[users.service.ts]

B --> C[HttpClient]

C --> D[Backend API]

D --> E[Database]

E --> D

D --> C

C --> B

B --> A
```

---

# Revision Notes

```text
HttpClient

GET
POST
PUT
PATCH
DELETE

-------------------

Query Params

HttpParams

-------------------

Headers

HttpHeaders

-------------------

Error Handling

catchError()

-------------------

Base URL

environment.ts

-------------------

HttpClient Returns

Observable

-------------------

Best Practice

Component
   ↓
Service
   ↓
HttpClient
   ↓
Backend
```

# Next Chapter (Most Important for Interviews)

## RxJS Deep Dive

Using real files:

```text
users.component.ts
users.component.html

users.service.ts

search.component.ts
search.component.html
```

We'll cover:

- Observable
    
- Observer
    
- Subscription
    
- Subject
    
- BehaviorSubject
    
- ReplaySubject
    
- AsyncSubject
    
- map
    
- filter
    
- debounceTime
    
- distinctUntilChanged
    
- switchMap
    
- mergeMap
    
- concatMap
    
- exhaustMap
    
- forkJoin
    
- combineLatest
    
- Memory Leaks
    
- Async Pipe
    
- Real Angular Interview Questions
    

For Angular interviews, **RxJS is one of the highest ROI topics**, especially for 3+ years experience roles.