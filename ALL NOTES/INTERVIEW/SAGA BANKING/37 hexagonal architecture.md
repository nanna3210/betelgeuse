---
notion_page_id: 3f5db6aa-17a8-81c1-b965-d1b879fcc33e
---
**Hexagonal Architecture**, also known as **Ports and Adapters**, is a design pattern that aims to create a loosely coupled application by isolating the core business logic from external concerns like databases, user interfaces, or third-party services.

The name "Hexagonal" comes from the visual representation of the application as a hexagon, where each side represents a different way the application can interact with the outside world.

---

### Core Concept: Inside vs. Outside

The most important rule in this architecture is the **Dependency Rule**: Dependencies always point inward. The business logic at the center knows nothing about the technical details (like SQL, REST, or AWS) happening on the outside.

---

### 1. The Core (The "Inside")

This is the heart of your application. It contains your **Domain Entities** and **Use Cases** (Business Logic). It doesn't care if it's being called by a website, a mobile app, or a CLI tool.

### 2. Ports (The Interfaces)

Ports act as the gateway to the application. They are **interfaces** that define _how_ the outside world can talk to the core, or how the core can talk to the outside world.

- **Inbound (Driving) Ports:** These define the "entrance" to your application. For example, a `PlaceOrder` interface.
    
- **Outbound (Driven) Ports:** These define the "exit" points. For example, an `OrderRepository` interface that the core uses to save data.
    

### 3. Adapters (The "Outside")

Adapters are the **implementations** of those ports. They handle the technical "translation" between the external world and your domain.

- **Inbound (Driving) Adapters:** They take a request (like a REST call or a message from a RabbitMQ queue) and translate it into a call to an Inbound Port.
    
- **Outbound (Driven) Adapters:** They implement the Outbound Port interfaces. For example, a `SqlOrderRepository` class that uses JPA/Hibernate to save data to a Postgres database.
    

---

### Why use it?

|**Feature**|**Benefit**|
|---|---|
|**Testability**|You can test your business logic in isolation without needing a database or a web server by using "mock" adapters.|
|**Flexibility**|You can swap a SQL database for a NoSQL one, or change your web framework, without touching a single line of business logic.|
|**Maintainability**|The clear boundaries prevent "spaghetti code" where business rules are accidentally mixed with database queries or UI logic.|

### Comparison: Hexagonal vs. Traditional Layered

In a **Traditional Layered Architecture**, the layers are stacked (UI -> Service -> Data). If the database changes, the ripple effect often flows upwards through all layers.

In **Hexagonal Architecture**, the "Data Access" is just another adapter on the outside. The core is the boss; it defines the interface (Port), and the infrastructure (Adapter) must follow that contract.

Are you considering migrating an existing layered project, like your banking app, to a hexagonal structure?