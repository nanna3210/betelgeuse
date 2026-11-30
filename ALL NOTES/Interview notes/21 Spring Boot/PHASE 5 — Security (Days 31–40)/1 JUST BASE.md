---
notion_page_id: 3f5db6aa-17a8-8188-b473-f25feec19c84
---
You are absolutely correct. At its core, a Spring Boot web application is still a **Servlet-based** application. You cannot have a traditional Java web app without a Servlet handling the requests.

The reason it feels like you aren't using them is because Spring Boot **hides the "plumbing"** so you can focus on the business logic.

---

### 1. The Secret Hero: `DispatcherServlet`

In a Spring Boot app, there is actually only **one** main Servlet doing all the heavy lifting. It’s called the `DispatcherServlet`.

Instead of you writing 50 different Servlets for 50 different pages, Spring Boot sets up this one "Front Controller." Every single HTTP request hitting your app goes through this one Servlet.

+1

### 2. How the Flow Works

When a request comes in (e.g., `GET /home`):

1. **The Servlet Container:** (Embedded Tomcat) receives the request.
    
2. **The DispatcherServlet:** Takes the request and asks the **HandlerMapping**, _"Who handles '/home'?"_
    
3. **The Controller:** Your `@RestController` is identified. The `DispatcherServlet` calls your method.
    
4. **The Response:** Your method returns data, and the `DispatcherServlet` packages it back into an HTTP response for the browser.
    

### 3. "Where is my `web.xml`?"

If you’ve seen older Java web apps, you might remember the `web.xml` file where you had to manually register every Servlet.

- **Old Way:** Manual registration in XML.
    
- **Spring Boot Way:** It uses **Auto-Configuration**. When Spring Boot sees `spring-boot-starter-web` on your classpath, it automatically creates and registers the `DispatcherServlet` for you.
    

---

### 4. The One Exception: Spring WebFlux

There is actually **one way** to build a Spring Boot web app without Servlets, and that is using **Spring WebFlux**.

|**Feature**|**Standard Spring MVC**|**Spring WebFlux**|
|---|---|---|
|**Engine**|Servlet API (Tomcat/Jetty)|Netty (Non-Blocking)|
|**Model**|Thread-per-request|Event-loop (Reactive)|
|**Servlet Required?**|**Yes**|**No**|

If you are using the standard `@RestController` and `service` pattern you mentioned earlier, you are definitely using a Servlet under the hood!

### Why is this abstraction good?

By using the `DispatcherServlet` instead of raw Servlets, you get:

- **Automatic JSON conversion:** You return an Object, and Spring turns it into JSON.
    
- **Validation:** Using `@Valid` on your inputs.
    
- **Error Handling:** Using `@ControllerAdvice` to catch exceptions globally.
    

Would you like to see how to "peek" at the `DispatcherServlet` logs so you can actually see it working in your terminal when you make a request?

You are 100% correct about the specific tools being used! **Jackson** handles the JSON, and the **Bean Validation API (Hibernate Validator)** handles the `@Valid` logic.

The confusion usually stems from the difference between the **Engine** (the libraries) and the **Conductor** (the `DispatcherServlet`).

Think of the `DispatcherServlet` as the **Project Manager**. It doesn't do the coding, the testing, or the design itself—it knows exactly which specialized "Employee" to call to get those jobs done.

---

### How the `DispatcherServlet` Coordinates Them

When a request hits your Spring Boot app, the `DispatcherServlet` acts as the central hub. It uses a "Plugin" system to trigger Jackson and Bean Validation at exactly the right moment.

#### 1. Invoking Jackson (`HttpMessageConverters`)

The `DispatcherServlet` doesn't know how to read JSON. Instead, it has a list of `HttpMessageConverters`.

- When it sees a `@RequestBody`, it loops through its converters.
    
- It finds the **MappingJackson2HttpMessageConverter**.
    
- It hands the raw HTTP input stream to **Jackson**.
    
- Jackson returns a Java Object, which the `DispatcherServlet` then hands to your Controller method.
    

#### 2. Invoking Validation (`DataBinder`)

Before your Controller method actually runs, the `DispatcherServlet` uses a `DataBinder`.

- It sees the `@Valid` annotation.
    
- It calls the **LocalValidatorFactoryBean** (which is the Spring wrapper for the **Bean Validation API**).
    
- The Validator checks your constraints (like `@NotNull` or `@Min`).
    
- If there are errors, the `DispatcherServlet` stops the process and throws a `MethodArgumentNotValidException` before your code even executes.
    

---

### The "Chain of Command"

|**Step**|**Who is in Charge?**|**What happens?**|
|---|---|---|
|**1. Arrival**|**Tomcat**|Receives the raw TCP/HTTP packets.|
|**2. Routing**|**DispatcherServlet**|Decides which Controller should handle this.|
|**3. Translation**|**Jackson**|(Triggered by Dispatcher) Turns JSON text into a Java Object.|
|**4. Security**|**@Valid / Hibernate Validator**|(Triggered by Dispatcher) Checks if the Object is "legal."|
|**5. Logic**|**Your Controller**|Finally, your code runs with a clean, valid Object.|
|**6. Departure**|**Jackson**|(Triggered by Dispatcher) Turns your Return Object back into JSON.|

---

### Why we say it's "from" the DispatcherServlet

Even though Jackson and Bean Validation are separate libraries, they are **useless** in a web context without the `DispatcherServlet`.

If you didn't have the `DispatcherServlet`, you would have to manually write this in every single Servlet:

1. Open an `InputStream`.
    
2. Call `ObjectMapper.readValue()`.
    
3. Manually call `validator.validate()`.
    
4. Check the results.
    
5. Manually write the JSON string to the `OutputStream`.
    

**Spring Boot's "Magic"** is simply the `DispatcherServlet` pre-configuring all these tools so they work together the moment you start the app.

### A Fun Experiment

If you want to see this in action, try adding this to your `application.properties`:

`logging.level.org.springframework.web=DEBUG`

Then, send a "bad" JSON request to your app. You will see the `DispatcherServlet` in your terminal logs actively searching for a Converter and calling the Validator!

Would you like to see how to customize the **Jackson ObjectMapper** to change how dates or null values are handled globally?