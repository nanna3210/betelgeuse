---
notion_page_id: 3f5db6aa-17a8-81e7-ae09-fbd501d2af16
---
Nice 👍 let’s do an **E-Commerce example** with the **Decorator Pattern**.

---

## 🔹 The Problem

In an **e-commerce platform**, you want to calculate the **final price** of an order.

- A base product has a base price.
    
- Then, depending on business rules, you may need to add responsibilities such as:
    
    - **Discounts** (percentage or flat)
        
    - **Gift wrapping**
        
    - **Express shipping charges**
        
    - **Taxes**
        

If you solve this with **inheritance**, you’d end up with:

- `DiscountedProduct`
    
- `GiftWrappedProduct`
    
- `DiscountedGiftWrappedProduct`
    
- `DiscountedGiftWrappedWithExpressShippingProduct`
    
- … and so on (class explosion 🚨).
    

👉 Clearly not scalable.

---

## 🔹 The Solution: Decorator Pattern

We use **composition** to wrap the product and dynamically add features (discount, shipping, tax, etc.).

---

### 1. Component Interface

```java
interface Product {
    double getPrice();
    String getDescription();
}
```

### 2. Concrete Component

```java
class BasicProduct implements Product {
    private String name;
    private double price;

    public BasicProduct(String name, double price) {
        this.name = name;
        this.price = price;
    }

    public double getPrice() {
        return price;
    }

    public String getDescription() {
        return name;
    }
}
```

### 3. Base Decorator

```java
abstract class ProductDecorator implements Product {
    protected Product decoratedProduct;

    public ProductDecorator(Product product) {
        this.decoratedProduct = product;
    }

    public double getPrice() {
        return decoratedProduct.getPrice();
    }

    public String getDescription() {
        return decoratedProduct.getDescription();
    }
}
```

### 4. Concrete Decorators

```java
class DiscountDecorator extends ProductDecorator {
    private double discount; // in percentage

    public DiscountDecorator(Product product, double discount) {
        super(product);
        this.discount = discount;
    }

    @Override
    public double getPrice() {
        return super.getPrice() * (1 - discount / 100);
    }

    @Override
    public String getDescription() {
        return super.getDescription() + " + " + discount + "% discount";
    }
}

class GiftWrapDecorator extends ProductDecorator {
    private double wrapCost = 5.0;

    public GiftWrapDecorator(Product product) {
        super(product);
    }

    @Override
    public double getPrice() {
        return super.getPrice() + wrapCost;
    }

    @Override
    public String getDescription() {
        return super.getDescription() + " + Gift Wrap";
    }
}

class ExpressShippingDecorator extends ProductDecorator {
    private double shippingCost = 15.0;

    public ExpressShippingDecorator(Product product) {
        super(product);
    }

    @Override
    public double getPrice() {
        return super.getPrice() + shippingCost;
    }

    @Override
    public String getDescription() {
        return super.getDescription() + " + Express Shipping";
    }
}
```

### 5. Client

```java
public class Main {
    public static void main(String[] args) {
        Product product = new BasicProduct("Laptop", 1000);

        // Add discount
        product = new DiscountDecorator(product, 10);

        // Add gift wrap
        product = new GiftWrapDecorator(product);

        // Add express shipping
        product = new ExpressShippingDecorator(product);

        System.out.println("Order: " + product.getDescription());
        System.out.println("Final Price: $" + product.getPrice());
    }
}
```

---

## 🔵 Output

```
Order: Laptop + 10.0% discount + Gift Wrap + Express Shipping
Final Price: $920.0
```

---

## ✅ Recap

- Instead of subclassing `Product` for each feature, we **wrap** the product dynamically.
    
- New responsibilities (discount, wrapping, shipping) can be **layered at runtime**, in any combination.
    
- This keeps the design **flexible and scalable**.
    

---

👉 Would you like me to also show how this could be extended with **Taxes** and **Promo Codes** as decorators, to make it even closer to a real e-commerce checkout system?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

