---
notion_page_id: 3f5db6aa-17a8-816f-9767-e824e210686c
---
Perfect! Let’s make **two Mermaid diagrams** showing the **full flow for Scenario 1 (AppUser with extra fields)** and **Scenario 2 (SimpleUser with only username/password, no role field)**. Both diagrams will be **Obsidian-compatible**.

---

## **Scenario 1 — AppUser with extra fields**

```mermaid
flowchart TD
    A["User / Client"] -->|Submits Login Form| B["Authentication Manager"]
    B --> C["UserDetailsService: AppUserDetailsService"]
    C --> D["AppUser implements UserDetails"]
    D --> E["Authentication Provider"]
    E --> F["Authentication Success / Failure"]
    F --> G["SecurityContextHolder stores Authentication"]
    G --> H["DispatcherServlet → Controller → Service → Repository → Response"]
```

**Explanation:**

- `AppUser` contains extra fields like `email`, `phoneNumber`, `active`.
    
- `AppUserDetailsService` loads the entity from DB and returns it.
    
- Spring Security authenticates and stores it in `SecurityContextHolder`.
    
- The request flows to the Controller and back.
    

---

## **Scenario 2 — SimpleUser with only username/password (no role)**

```mermaid
flowchart TD
    A["User / Client"] -->|Submits Login Form| B["Authentication Manager"]
    B --> C["UserDetailsService: SimpleUserDetailsService"]
    C --> D["SimpleUser entity (username, password)"]
    D --> E["Spring Security User (UserDetails)"]
    E --> F["Authentication Provider"]
    F --> G["Authentication Success / Failure"]
    G --> H["SecurityContextHolder stores Authentication"]
    H --> I["DispatcherServlet → Controller → Service → Repository → Response"]
```

**Explanation:**

- `SimpleUser` only has `username` and `password`.
    
- `SimpleUserDetailsService` fetches `SimpleUser` from DB and converts it into **Spring Security `User`**.
    
- Spring Security continues authentication using `AuthenticationProvider`.
    
- Default role `"ROLE_USER"` is assigned in the service.
    

---

### ✅ Notes for Obsidian

- Paste each diagram into its own fenced block:
    
    ````
    ```mermaid
    (diagram code)
    ```
    ````
    
- No dots (`.`) outside quotes in node labels.
    
- Keep all node labels in **double quotes** if they contain spaces or `/`.
    

---

If you want, I can make a **single combined diagram** that visually shows **both Scenario 1 and Scenario 2 side by side** so you can compare them at a glance.

Do you want me to do that?