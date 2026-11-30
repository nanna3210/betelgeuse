---
notion_page_id: 3f5db6aa-17a8-8147-8200-c0094575d0fd
---
You want to build an **expiry-based dynamic discount system** — that’s a classic use case in retail, e-commerce, food delivery, or inventory management where products approaching their expiry date are automatically given higher discounts to encourage faster sales.

Let’s break it down step by step 👇

---

## 1. Core Idea

- **Goal**: Sell items before expiry by dynamically adjusting discounts as the expiry date nears.
    
- **Approach**: The closer the expiry, the higher the discount (within defined rules).
    
- **Outcome**: Reduce waste, maximize revenue, keep stock fresh.
    

---

## 2. Components of the System

1. **Product Metadata**
    
    - Product ID
        
    - Expiry Date
        
    - Base Price
        
    - Minimum Sell Price (to avoid losses)
        
    - Current Discount %
        
2. **Discount Rules / Algorithm**
    
    - Time-based (fixed slabs, e.g. 7 days left → 10%, 3 days left → 30%, 1 day left → 60%)
        
    - Demand-based (if stock is high and expiry is near, increase discount more aggressively)
        
    - Hybrid (time + demand + inventory turnover)
        
3. **Scheduler / Trigger**
    
    - A cron job, Kafka stream, or event-based trigger to check expiry daily/hourly.
        
    - Update discounts in database or pricing engine.
        
4. **Integration**
    
    - E-commerce platform (so customers see updated prices)
        
    - POS system (if retail store)
        
    - Notifications to customers (“Buy now! 40% off, only 2 days left before expiry”).
        

---

## 3. Discount Calculation Strategies

### **A. Slab-based (simple & predictable)**

```text
Days before expiry → Discount
>10 days → 0%
7–10 days → 10%
4–6 days → 20%
2–3 days → 40%
1 day → 60%
Expired → Unsellable
```

### **B. Formula-based (flexible & automatic)**

Discount % = min( (expiry_factor × 100), max_discount )

Where:

- expiry_factor = (1 − days_left / total_shelf_life)
    
- max_discount = business-defined cap (e.g., 70%)
    

### **C. Demand & Inventory Driven**

If stock > threshold AND expiry < X days → increase discount.  
If stock < threshold → apply lower discount (scarcity pricing).

---

## 4. Example Workflow

1. Product “Milk” has expiry in 5 days, base price ₹50.
    
2. Rule says: 4–6 days left → 20% discount.
    
    - New price = ₹40.
        
3. Tomorrow (4 days left), system re-evaluates → still 20%.
    
4. Day before expiry → discount jumps to 60% (₹20).
    
5. If unsold after expiry → automatically mark as **unsellable**.
    

---

## 5. Implementation Options

- **Backend (Java, Spring Boot, Node.js, Python)**
    
    - Use a scheduled task (Quartz, cron, Spring @Scheduled) to update discounts.
        
    - Store discount rules in DB (configurable).
        
    - Apply rules daily/hourly.
        
- **Database Trigger Approach**
    
    - Keep expiry date in DB.
        
    - Scheduled stored procedure updates discount column daily.
        
- **Event-driven**
    
    - Kafka/Redis event every midnight triggers recalculation of discounts.
        

---

## 6. Advanced Enhancements

- **Machine Learning**: Predict optimal discounts based on sales velocity.
    
- **Customer Personalization**: Send special offers to loyal customers when expiry is near.
    
- **Dashboard**: Show expiring products + current discounts to managers.
    
- **Auto-repricing API**: Integrate with platforms like Shopify, WooCommerce, or your POS system.
    

---

👉 Nanna, do you want me to **draft a sample Java/Spring Boot service** (since I know you use that) for automatically adjusting discounts based on expiry? That way you can directly plug it into your project.