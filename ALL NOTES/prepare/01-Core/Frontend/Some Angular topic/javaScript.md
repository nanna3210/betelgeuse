---
notion_page_id: 3f5db6aa-17a8-8147-9100-e1e7be930554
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