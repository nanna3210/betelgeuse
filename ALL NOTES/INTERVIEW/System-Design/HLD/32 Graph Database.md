---
notion_page_id: 3f5db6aa-17a8-818b-ae4a-c8ed4e0972d0
---
Great question 👍 Let’s go step by step.

---

## 📌 How a Graph Database Stores Data

- **Nodes** → Entities (like users, products, movies).
    
- **Edges** → Relationships (like _friend of_, _purchased_, _liked_).
    
- **Properties** → Both nodes and edges can have attributes (like name, age, timestamp).
    

---

## 🧑‍🤝‍🧑 Example: Social Network

- **Nodes**:
    
    - User A → {name: "Alice", age: 25}
        
    - User B → {name: "Bob", age: 30}
        
    - Movie X → {title: "Inception", year: 2010}
        
- **Edges**:
    
    - Alice → FRIEND → Bob
        
    - Alice → LIKES → Inception
        

---

## 🔗 Mermaid Diagram (Graph DB style)

```mermaid
graph LR
    A[User: Alice<br/>age=25] ---|FRIEND| B[User: Bob<br/>age=30]
    A ---|LIKES| M[Movie: Inception<br/>year=2010]
```

---

✅ This diagram shows:

- **Two user nodes** (`Alice`, `Bob`).
    
- **One movie node** (`Inception`).
    
- **Edges** (`FRIEND`, `LIKES`) connecting them.
    

---

Would you like me to also **contrast this with how the same data looks in SQL (tables + joins)** vs Graph DB (nodes + edges)? That way you’ll clearly see why graph DBs are better for relationship-heavy data.