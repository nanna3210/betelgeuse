---
notion_page_id: 3f5db6aa-17a8-81d6-a2fe-e5dc6bd5ff98
---
You’re on the right track 👍. Let me refine and clarify it a bit for you:

- **JPA (Java Persistence API)** is indeed a **specification** defined under the **Java Community Process (JCP)**.
    
- It defines a set of **interfaces, annotations, and rules** for how Java objects should be persisted in relational databases.
    
- Since JPA is only a specification, it doesn’t provide an implementation by itself.
    

### JPA Implementations (Providers)

Some common **JPA providers** that implement these interfaces are:

- **Hibernate**
    
- **EclipseLink** (the reference implementation of JPA)
    
- **Apache OpenJPA**
    

These providers **implement the JPA interfaces** (like `EntityManager`, `EntityTransaction`, etc.) and provide their own additional features.

### Hibernate and JPA

- Hibernate existed even before JPA and later adapted itself to become a JPA provider.
    
- Hibernate provides both:
    
    - **JPA implementation** (so you can use the standard JPA API).
        
    - **Its own proprietary API** (Hibernate API) that gives extra functionality beyond JPA.
        

### JDBC vs JPA

- Hibernate and other JPA providers ultimately use **JDBC (Java Database Connectivity)** under the hood to communicate with the database.
    
- JPA is an abstraction on top of JDBC, which removes boilerplate code and provides ORM (Object Relational Mapping).
    

✅ So a corrected statement could be:

> _JPA is a specification defined by the Java Community Process. It provides a set of interfaces and annotations for object-relational mapping. Providers like Hibernate, EclipseLink, and OpenJPA implement these interfaces. Hibernate internally uses JDBC to interact with the database, while exposing the JPA API (and its own API) to developers._

Do you want me to also **list the main JPA interfaces** (like `EntityManager`, `Query`, `EntityTransaction`, etc.) so you can clearly see which ones are implemented by Hibernate & others?