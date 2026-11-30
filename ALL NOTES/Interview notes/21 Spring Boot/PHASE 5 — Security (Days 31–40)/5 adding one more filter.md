---
notion_page_id: 3f5db6aa-17a8-819b-8b10-ccfb9c7fdd8a
---
Perfect 👏🔥  
Now you’re thinking like someone who wants to understand the engine, not just drive the car.

Let’s experiment with **multiple filters and ordering**.

---

# 🧠 Goal

We will:

1. Add **Filter A**
    
2. Add **Filter B**
    
3. See which runs first
    
4. Control the order
    

This is critical for understanding Spring Security later.

---

# 🏗 Step 1 — Create Two Filters

## 🟢 First Filter

`FirstFilter.java`

```java
package com.example.filterdemo.filter;

import jakarta.servlet.*;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;

import java.io.IOException;

@Component
@Order(1)
public class FirstFilter implements Filter {

    @Override
    public void doFilter(
            ServletRequest request,
            ServletResponse response,
            FilterChain chain)
            throws IOException, ServletException {

        System.out.println("FirstFilter - BEFORE");

        chain.doFilter(request, response);

        System.out.println("FirstFilter - AFTER");
    }
}
```

---

## 🟡 Second Filter

`SecondFilter.java`

```java
package com.example.filterdemo.filter;

import jakarta.servlet.*;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;

import java.io.IOException;

@Component
@Order(2)
public class SecondFilter implements Filter {

    @Override
    public void doFilter(
            ServletRequest request,
            ServletResponse response,
            FilterChain chain)
            throws IOException, ServletException {

        System.out.println("SecondFilter - BEFORE");

        chain.doFilter(request, response);

        System.out.println("SecondFilter - AFTER");
    }
}
```

---

# 🧪 Call Endpoint

```http
GET http://localhost:8080/hello
```

---

# 🖥 Console Output

```plaintext
FirstFilter - BEFORE
SecondFilter - BEFORE
Inside Controller
SecondFilter - AFTER
FirstFilter - AFTER
```

---

# 🧠 Why This Order?

Because of:

```java
@Order(1)
@Order(2)
```

Lower number = higher priority.

---

# 🏗 Visual Execution Flow

```mermaid
sequenceDiagram
    participant Client
    participant FirstFilter
    participant SecondFilter
    participant Controller

    Client->>FirstFilter: Request
    FirstFilter->>SecondFilter: chain.doFilter()
    SecondFilter->>Controller: chain.doFilter()
    Controller->>SecondFilter: Return
    SecondFilter->>FirstFilter: Return
    FirstFilter->>Client: Response
```

---

# 🧠 Very Important Insight

Filters behave like nested functions:

```java
First {
   Second {
      Controller
   }
}
```

That’s why AFTER prints reverse order.

---

# 🔥 Experiment: Reverse Order

Change:

```java
@Order(2) // FirstFilter
@Order(1) // SecondFilter
```

Now output becomes:

```plaintext
SecondFilter - BEFORE
FirstFilter - BEFORE
Inside Controller
FirstFilter - AFTER
SecondFilter - AFTER
```

Order changed.

---

# 🧠 What If No @Order?

Spring may:

- Register in random order
    
- Or registration order
    

Never rely on default.

Always use @Order.

---

# 🏗 Why This Matters for Spring Security

Spring Security filter chain contains:

- SecurityContextPersistenceFilter
    
- UsernamePasswordAuthenticationFilter
    
- AuthorizationFilter
    
- ExceptionTranslationFilter
    
- Your JWT filter
    

Order is CRITICAL.

If JWT filter runs too late → authentication fails.

That’s why we use:

```java
http.addFilterBefore(jwtFilter, UsernamePasswordAuthenticationFilter.class);
```

---

# 🧠 Key Rule

Lower @Order number = executed earlier.

Execution model:

```mermaid
flowchart TD
  Filter1 --> Filter2 --> Filter3 --> Controller
```

Response unwinds backward.

---

# 🚀 Now You Understand

- Filters are layered
    
- Order matters
    
- chain.doFilter controls flow
    
- Execution is nested
    
- Response travels backward
    

You now have the mental model needed for Spring Security.

---

# 🎯 Next Logical Step

Now we move to:

👉 Manually creating an Authentication object  
👉 Simulating a SecurityContext  
👉 Then mapping that to real Spring Security

Ready to go deeper?