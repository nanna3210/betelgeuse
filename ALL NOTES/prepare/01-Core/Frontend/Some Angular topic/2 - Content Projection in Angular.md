---
notion_page_id: 3f5db6aa-17a8-816a-8c97-dee8d5f3cb8a
---
# Content Projection in Angular (`<ng-content>`)

Content Projection means:

> **A parent component sends HTML content into a child component and the child decides where to display it.**

Think of it like a **placeholder** inside the child component.

---

# Real Life Example

Suppose you have a reusable **User Card** component.

Instead of hardcoding everything inside the card, you allow the parent component to insert custom content.

---

## 1. Child Component

### user-card.component.html

```html
<div class="card">
    <h2>User Information</h2>

    <ng-content></ng-content>
</div>
```

### user-card.component.ts

```ts
@Component({
  selector: 'app-user-card',
  templateUrl: './user-card.component.html'
})
export class UserCardComponent {
}
```

---

## 2. Parent Component

### dashboard.component.html

```html
<app-user-card>

    <p>Name : Nanna</p>
    <p>Age : 28</p>
    <button>Edit Profile</button>

</app-user-card>
```

---

## Output

```html
---------------------
User Information

Name : Nanna
Age : 28

[Edit Profile]
---------------------
```

---

# What Actually Happens?

Angular sees:

### Parent

```html
<app-user-card>

    <p>Name : Nanna</p>
    <p>Age : 28</p>

</app-user-card>
```

and inserts that content into:

```html
<ng-content></ng-content>
```

inside the child.

Result:

```html
<div class="card">
    <h2>User Information</h2>

    <p>Name : Nanna</p>
    <p>Age : 28</p>
</div>
```

---

# Why Use Content Projection?

Without content projection:

### user-card.component.html

```html
<div class="card">
    <h2>User Information</h2>

    <p>Name : Nanna</p>
    <p>Age : 28</p>
</div>
```

Every card looks the same.

---

With content projection:

```html
<app-user-card>
    <p>Name : Ram</p>
</app-user-card>

<app-user-card>
    <p>Name : Shyam</p>
</app-user-card>

<app-user-card>
    <p>Name : Hari</p>
</app-user-card>
```

Same component, different content.

---

# Multiple Content Projection

Angular can project content into multiple locations.

---

## Child Component

### user-card.component.html

```html
<div class="card">

    <div class="header">
        <ng-content select="[header]"></ng-content>
    </div>

    <div class="body">
        <ng-content select="[body]"></ng-content>
    </div>

    <div class="footer">
        <ng-content select="[footer]"></ng-content>
    </div>

</div>
```

---

## Parent Component

### dashboard.component.html

```html
<app-user-card>

    <h2 header>User Profile</h2>

    <div body>
        Name : Nanna
        Age : 28
    </div>

    <button footer>Edit</button>

</app-user-card>
```

---

## Output

```html
----------------------
User Profile

Name : Nanna
Age : 28

[Edit]
----------------------
```

---

# How `select` Works

Child:

```html
<ng-content select="[header]"></ng-content>
```

Angular looks for:

```html
<h2 header>
```

and places it there.

---

Similarly:

```html
<ng-content select="[body]"></ng-content>
```

matches:

```html
<div body>
```

---

# Common Interview Question

## Can we put directives on `<ng-content>`?

❌ No

Wrong:

```html
<ng-content *ngIf="true"></ng-content>
```

Angular does not allow this.

---

# Common Interview Question

## Difference Between `@Input()` and Content Projection?

|@Input()|Content Projection|
|---|---|
|Pass data|Pass HTML/UI|
|String, Number, Object|Entire HTML block|
|Component controls UI|Parent controls UI|

---

## Using @Input()

### dashboard.component.html

```html
<app-user-card
    [userName]="'Nanna'">
</app-user-card>
```

### user-card.component.ts

```ts
@Input()
userName!: string;
```

Child receives data only.

---

## Using Content Projection

### dashboard.component.html

```html
<app-user-card>

    <h2>Nanna</h2>

    <button>Edit</button>

</app-user-card>
```

Parent sends complete HTML.

---

# Angular Material Example

Many Angular Material components use content projection.

Example:

### dashboard.component.html

```html
<mat-card>

    <mat-card-header>
        User Profile
    </mat-card-header>

    <mat-card-content>
        Name : Nanna
    </mat-card-content>

</mat-card>
```

Internally Angular Material uses:

```html
<ng-content></ng-content>
```

to place your content.

---

# Interview Definition (2 Lines)

> **Content Projection is an Angular feature that allows a parent component to pass HTML content into a child component using `<ng-content>`.**
> 
> **It is used to create reusable components while letting the parent control the displayed UI content.**

---

# Quick Memory Diagram

```text
dashboard.component.html
        |
        v

<app-user-card>

   <p>Name : Nanna</p>

</app-user-card>

        |
        v

user-card.component.html

<div class="card">

   <ng-content></ng-content>

</div>

        |
        v

Final Output

<div class="card">

   <p>Name : Nanna</p>

</div>
```

### Rule to Remember

```text
@Input()      => Pass DATA
<ng-content>  => Pass HTML
```

This is one of the most frequently asked Angular interview topics because it is used heavily when building reusable UI components and Angular Material-style components.