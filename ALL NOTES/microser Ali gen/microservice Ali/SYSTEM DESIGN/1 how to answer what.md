---
notion_page_id: 3f5db6aa-17a8-81bd-ab2e-fee977998eae
---
Not necessarily — you don’t _have_ to design all those interview LLD problems strictly with **Domain‑Driven Design (DDD)**.

## 🎯 What Interviewers Expect

- For **LLD problems** (like Parking Lot, Splitwise, Chess, etc.), interviewers mainly want to see:
    
    - **Object‑oriented modeling** (classes, relationships, inheritance, composition).
        
    - **Design patterns** (Strategy, Observer, Factory, Singleton).
        
    - **Clean abstractions** (interfaces, separation of concerns).
        
    - **Extensibility** (how easily you can add new features).
        
- **DDD** is a more advanced architectural style. It’s great for **complex business domains** (e.g., e‑commerce, food delivery, banking), but it’s often overkill for small toy problems like Tic‑Tac‑Toe or ATM simulation.
    

## 🧩 When to Use DDD

- **Use DDD** for systems with rich business rules, multiple bounded contexts, and evolving complexity:
    
    - E‑Commerce System
        
    - Food Delivery App
        
    - BookMyShow System
        
    - Payment Gateway
        
- **Stick to OOP + patterns** for simpler interview problems:
    
    - Parking Lot
        
    - Elevator System
        
    - Chess Game
        
    - ATM System
        

## 📊 Comparison

|Problem Type|Approach|
|---|---|
|Small toy systems (games, ATM, parking lot)|OOP modeling + design patterns|
|Medium systems (Splitwise, Notification Service, Cache)|OOP + some abstractions (interfaces, strategies)|
|Large business systems (E‑commerce, Food Delivery, BookMyShow)|DDD (Aggregates, Entities, Value Objects, Domain Events, Ports & Adapters)|

## ✅ Summary

- You don’t need DDD for _every_ LLD interview problem.
    
- Use **DDD selectively** for complex, business‑heavy systems.
    
- For most interview questions, **clean OOP design + design patterns** is enough.
    
- If the interviewer hints at scalability or domain complexity, that’s when you can bring in DDD concepts to impress them.
    

Would you like me to prepare a **cheat sheet mapping each common LLD problem to the right approach (OOP vs DDD)** so you know exactly when to use which style in interviews?