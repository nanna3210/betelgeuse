---
notion_page_id: 3f5db6aa-17a8-8136-9eb3-d36bd0acd3de
---
In JavaScript, you cannot declare variables with `var`, `let`, or `const` directly inside a class body. Instead, you should declare them inside a method (e.g., the constructor) or as class properties. Here's the correct way to declare and initialize these variables within a class:
```javascript
class Nanna {
  x = 37;
  y = 42;
  z;

  constructor() {
    this.z = this.x + this.y;
    console.log(this.z);
  }
}

// Create an instance of the class to execute the constructor
new Nanna();

```