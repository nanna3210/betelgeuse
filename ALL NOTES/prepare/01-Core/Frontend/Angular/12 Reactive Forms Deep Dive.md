---
notion_page_id: 3f5db6aa-17a8-81c6-9625-eebc8878f43f
---
# Angular Interview Mastery - Chapter 12

# Reactive Forms Deep Dive

This is one of the highest-frequency Angular interview topics.

Interviewers commonly ask:

- What is Reactive Forms?
    
- FormControl vs FormGroup?
    
- FormGroup vs FormArray?
    
- setValue vs patchValue?
    
- Custom Validators?
    
- valueChanges?
    
- Cross-field validation?
    
- Dynamic forms?
    

---

# Why Reactive Forms?

Imagine a Registration Form.

```text
First Name
Email
Password
Confirm Password
```

We need:

```text
Validation

Track Changes

Enable/Disable Controls

Dynamic Controls

Form Submission
```

Reactive Forms gives complete control from TypeScript.

---

# Project Structure

```text
src/
└── app/

    ├── user-form/
    │    ├── user-form.component.ts
    │    └── user-form.component.html
    │
    └── validators/
         ├── email.validator.ts
         └── password-match.validator.ts
```

---

# Enable Reactive Forms

## app.config.ts

```typescript
import {
 provideReactiveForms
}
from '@angular/forms';

export const appConfig = {

 providers:[
   provideReactiveForms()
 ]

};
```

---

# FormControl

Smallest building block.

Think:

```text
One Input Field
=
One FormControl
```

---

# user-form.component.ts

```typescript
import {
 Component
}
from '@angular/core';

import {
 FormControl
}
from '@angular/forms';

@Component({
 selector:'app-user-form',
 standalone:true,
 templateUrl:
 './user-form.component.html'
})
export class UserFormComponent {

 firstName =

 new FormControl('');

}
```

---

# user-form.component.html

```html
<input

 [formControl]="firstName">

<p>

{{ firstName.value }}

</p>
```

---

# Flow

```text
Input Field
      │
      ▼
FormControl
      │
      ▼
Component
```

---

# FormGroup

Most common form structure.

Think:

```text
Multiple FormControls

↓

FormGroup
```

---

# user-form.component.ts

```typescript
import {

 FormGroup,

 FormControl

}
from '@angular/forms';

export class UserFormComponent {

 userForm =

 new FormGroup({

   firstName:

   new FormControl(''),

   email:

   new FormControl('')

 });

}
```

---

# user-form.component.html

```html
<form

 [formGroup]="userForm">

 <input

  formControlName="firstName">

 <input

  formControlName="email">

</form>
```

---

# Form Structure

```text
userForm

├── firstName

└── email
```

---

# Accessing Values

## user-form.component.ts

```typescript
saveUser(){

 console.log(

  this.userForm.value

 );

}
```

Output:

```json
{
 "firstName":"Nanna",
 "email":"abc@gmail.com"
}
```

---

# Validators

Very important.

---

# user-form.component.ts

```typescript
import {

 Validators

}
from '@angular/forms';
```

---

```typescript
userForm =

 new FormGroup({

  firstName:

  new FormControl(

   '',

   [

    Validators.required

   ]

  )

 });
```

---

# user-form.component.html

```html
<input

 formControlName="firstName">

@if(

 userForm
 .get('firstName')
 ?.hasError('required')

){

 <p>

  First Name Required

 </p>

}
```

---

# Common Validators

```typescript
Validators.required

Validators.email

Validators.minLength(5)

Validators.maxLength(20)

Validators.pattern(...)
```

---

# Real Example

## user-form.component.ts

```typescript
email:

new FormControl(

 '',

 [

  Validators.required,

  Validators.email

 ]

)
```

---

# Form Status

Angular tracks status automatically.

---

# user-form.component.ts

```typescript
console.log(

 this.userForm.status

);
```

Possible values:

```text
VALID

INVALID

PENDING

DISABLED
```

---

# valueChanges

Very important interview topic.

---

# user-form.component.ts

```typescript
ngOnInit(){

 this.userForm
     .valueChanges

     .subscribe(value=>{

       console.log(value);

     });

}
```

---

Typing:

```text
N
Na
Nan
Nanna
```

Produces:

```text
Value Change Event
```

for every update.

---

# Flow

```text
User Types
      │
      ▼
FormControl Updates
      │
      ▼
valueChanges
      │
      ▼
Subscribe
```

---

# statusChanges

Observe validation status.

---

# user-form.component.ts

```typescript
ngOnInit(){

 this.userForm
     .statusChanges

     .subscribe(status=>{

       console.log(status);

     });

}
```

---

Output:

```text
INVALID

VALID
```

---

# setValue()

Interview favorite.

---

# user-form.component.ts

```typescript
this.userForm.setValue({

 firstName:'Nanna',

 email:'abc@gmail.com'

});
```

Works only if ALL controls exist.

---

# Example

Form:

```typescript
userForm =

new FormGroup({

 firstName:
 new FormControl(''),

 email:
 new FormControl('')

});
```

---

Wrong:

```typescript
this.userForm.setValue({

 firstName:'Nanna'

});
```

Error.

Because:

```text
email missing
```

---

# patchValue()

More flexible.

---

# user-form.component.ts

```typescript
this.userForm.patchValue({

 firstName:'Nanna'

});
```

Works.

Only updates specified fields.

---

# Interview Question

Difference between:

```typescript
setValue()
```

and

```typescript
patchValue()
```

|setValue|patchValue|
|---|---|
|All Fields Required|Partial Allowed|
|Strict|Flexible|

---

# Custom Validator

Very common interview topic.

---

# validators/email.validator.ts

```typescript
import {

 AbstractControl,

 ValidationErrors

}
from '@angular/forms';

export function
companyEmailValidator(

 control:
 AbstractControl

): ValidationErrors | null {

 const value =
 control.value;

 if(

  value &&
  !value.endsWith(
   '@company.com'
  )

 ){

  return {

   companyEmail:true

  };

 }

 return null;

}
```

---

# user-form.component.ts

```typescript
import {

 companyEmailValidator

}
from '../validators/email.validator';
```

---

```typescript
email:

new FormControl(

 '',

 [

  companyEmailValidator

 ]

)
```

---

# user-form.component.html

```html
@if(

 userForm
 .get('email')
 ?.hasError(
   'companyEmail'
 )

){

 <p>

  Use Company Email

 </p>

}
```

---

# Cross Field Validation

Senior interview topic.

---

Requirement:

```text
Password

Confirm Password

Must Match
```

---

# password-match.validator.ts

```typescript
import {

 AbstractControl

}
from '@angular/forms';

export function
passwordMatchValidator(

 control:
 AbstractControl

){

 const password =

 control.get(
  'password'
 )?.value;

 const confirmPassword =

 control.get(
  'confirmPassword'
 )?.value;

 return password ===
        confirmPassword

 ? null

 : {

   passwordMismatch:
   true

 };

}
```

---

# user-form.component.ts

```typescript
userForm =

new FormGroup(

 {

  password:
  new FormControl(''),

  confirmPassword:
  new FormControl('')

 },

 {

  validators:[
   passwordMatchValidator
  ]

 }

);
```

---

# user-form.component.html

```html
@if(

 userForm.hasError(
  'passwordMismatch'
 )

){

 <p>

  Passwords do not match

 </p>

}
```

---

# FormArray

One of the most asked advanced topics.

---

Requirement:

Add multiple skills dynamically.

```text
Angular

RxJS

TypeScript
```

---

# user-form.component.ts

```typescript
import {

 FormArray

}
from '@angular/forms';
```

---

```typescript
userForm =

new FormGroup({

 skills:

 new FormArray([])

});
```

---

# Getter

## user-form.component.ts

```typescript
get skills(){

 return this.userForm.get(

  'skills'

 ) as FormArray;

}
```

---

# Add Skill

## user-form.component.ts

```typescript
addSkill(){

 this.skills.push(

  new FormControl('')

 );

}
```

---

# user-form.component.html

```html
<button

 (click)="addSkill()">

 Add Skill

</button>
```

---

# Form Structure

```text
userForm

└── skills

    ├── Angular

    ├── RxJS

    └── TypeScript
```

---

# FormControl vs FormGroup vs FormArray

|Type|Usage|
|---|---|
|FormControl|Single Input|
|FormGroup|Fixed Structure|
|FormArray|Dynamic Structure|

---

# Disable Control

---

# user-form.component.ts

```typescript
this.userForm
    .get('email')
    ?.disable();
```

---

Enable:

```typescript
this.userForm
    .get('email')
    ?.enable();
```

---

# Reset Form

---

# user-form.component.ts

```typescript
this.userForm.reset();
```

---

# Mark Controls

Very common.

---

```typescript
this.userForm
    .markAllAsTouched();
```

Useful before submit.

---

# Submit Flow

## user-form.component.ts

```typescript
saveUser(){

 if(

  this.userForm.invalid

 ){

   this.userForm
       .markAllAsTouched();

   return;

 }

 console.log(
  this.userForm.value
 );

}
```

---

# Real Interview Questions

## Q1

Difference between Template Forms and Reactive Forms?

|Template|Reactive|
|---|---|
|HTML Driven|TS Driven|
|Less Scalable|More Scalable|
|Small Forms|Large Forms|

---

## Q2

Difference between FormControl and FormGroup?

FormControl:

```text
Single Field
```

FormGroup:

```text
Collection Of Controls
```

---

## Q3

Difference between FormGroup and FormArray?

FormGroup:

```text
Fixed Structure
```

FormArray:

```text
Dynamic Structure
```

---

## Q4

Difference between setValue and patchValue?

```text
setValue
```

requires all fields.

```text
patchValue
```

updates only specified fields.

---

## Q5

How do you listen for form changes?

```typescript
valueChanges
```

---

## Q6

How do you create custom validators?

Create a function that returns:

```typescript
ValidationErrors | null
```

---

## Q7

How do you validate two fields together?

Use:

```typescript
FormGroup Validator
```

(Cross-field validation)

---

## Q8

How do you dynamically add controls?

Use:

```typescript
FormArray
```

---

# Interview Scenario

Interviewer:

> Build Employee Form with multiple phone numbers.

Good Answer:

```text
Use FormArray

Each phone number
=
FormControl

Add/Remove Dynamically
```

---

# Revision Notes

```text
FormControl
=
Single Field

--------------------------------

FormGroup
=
Collection Of Controls

--------------------------------

FormArray
=
Dynamic Controls

--------------------------------

Validators

required

email

minLength

maxLength

pattern

--------------------------------

valueChanges

Listen To Value Changes

--------------------------------

statusChanges

Listen To Validation Status

--------------------------------

setValue

All Fields Required

--------------------------------

patchValue

Partial Update

--------------------------------

Custom Validator

ValidationErrors | null

--------------------------------

Cross Field Validator

FormGroup Level

--------------------------------

markAllAsTouched()

Show Validation Errors
```

# Next Chapter (Very Important)

## Change Detection Deep Dive

Real files:

```text
dashboard.component.ts
dashboard.component.html

user-card.component.ts
user-card.component.html

users.service.ts
```

We'll cover:

- How Angular detects changes
    
- Zone.js
    
- Default Strategy
    
- OnPush Strategy
    
- ChangeDetectorRef
    
- markForCheck()
    
- detectChanges()
    
- Async Pipe interaction
    
- Signals interaction
    
- Performance Optimization
    
- Most asked senior-level interview questions
    

This is one of the topics that separates mid-level and senior Angular developers in interviews.