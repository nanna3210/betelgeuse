---
notion_page_id: 3f5db6aa-17a8-819d-8d3a-e3323484215b
---
Theek hai, main Hindi mein jawab doonga aur font English mein rakhoonga. Aapne poocha ki **WebRequest** kya hai aur iska use kya hai, khaas kar Spring Boot ke context mein. Main isey simple aur clear tareeke se explain karta hoon, sath hi code examples aur practical use cases bhi doonga.

### WebRequest Kya Hai?
`WebRequest` Spring Framework ka ek interface hai (package: `org.springframework.web.context.request`), jo HTTP request ke details ko access aur manipulate karne ke liye use hota hai. Yeh ek abstraction hai jo HTTP request ke underlying details (jaise headers, parameters, session attributes, etc.) ko handle karta hai, chahe request Servlet-based ho (Spring MVC) ya reactive environment mein ho (Spring WebFlux).

**Key Points**:
- `WebRequest` ek high-level interface hai jo `HttpServletRequest` (Servlet) aur `ServerWebExchange` (WebFlux) ke upar abstraction provide karta hai.
- Yeh request ke metadata (parameters, headers, attributes) aur session-related data ko access karne ke liye use hota hai.
- Spring Boot mein iska use controllers, services, ya interceptors mein hota hai jab aapko request ke context ke saath kaam karna ho.

### WebRequest ke Main Components
`WebRequest` interface ke kuch important methods hain:
- **getParameter(String name)**: Request parameters (query string ya form data) ko fetch karta hai.
- **getParameterValues(String name)**: Multiple values wale parameters ke liye.
- **getHeader(String name)**: HTTP headers ko access karta hai.
- **getSessionAttribute(String name)**: Session attributes ko get/set karta hai.
- **getAttribute(String name, int scope)**: Request ya session scope ke attributes fetch karta hai.
- **getRemoteUser()**: Authenticated user ka name deta hai (agar authentication enabled ho).
- **getContextPath()**: Application ka context path return karta hai.

### WebRequest ka Use
`WebRequest` ka use Spring applications mein kai scenarios mein hota hai. Niche main common use cases aur examples deta hoon:

#### 1. **Request Parameters aur Headers Access Karna**
Agar aapko controller mein query parameters ya headers ko read karna ho, toh `WebRequest` ka use kar sakte hain.

**Example**:
```java
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.context.request.WebRequest;

@RestController
public class UserController {

    @GetMapping("/user")
    public String getUserDetails(WebRequest webRequest) {
        String userId = webRequest.getParameter("userId"); // Query param: ?userId=123
        String authHeader = webRequest.getHeader("Authorization"); // Header value

        return "User ID: " + userId + ", Auth: " + authHeader;
    }
}
```

**Use Case**: Banking system mein, agar ek API call mein client `accountId` query parameter ya `API-Token` header bhejta hai, toh `WebRequest` se yeh values fetch kar sakte hain.

#### 2. **Session Management**
`WebRequest` session attributes ko manage karne ke liye use hota hai, jaise user ka session data store karna.

**Example**:
```java
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.context.request.WebRequest;

@RestController
public class SessionController {

    @PostMapping("/login")
    public String login(WebRequest webRequest) {
        webRequest.setAttribute("userId", "12345", WebRequest.SCOPE_SESSION); // Session mein store
        return "User logged in";
    }

    @GetMapping("/session")
    public String getSessionData(WebRequest webRequest) {
        String userId = (String) webRequest.getAttribute("userId", WebRequest.SCOPE_SESSION);
        return "Session User ID: " + userId;
    }
}
```

**Use Case**: Banking application mein, user ke login session ko track karne ke liye `WebRequest` se session attributes set aur retrieve kar sakte hain.

#### 3. **Cross-Environment Compatibility**
`WebRequest` ka bada fayda yeh hai ki yeh Servlet-based (Spring MVC) aur reactive (Spring WebFlux) dono environments mein kaam karta hai. Isse code portable banta hai.

**Example**:
```java
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.context.request.WebRequest;

@RestController
public class GenericController {

    @GetMapping("/info")
    public String getRequestInfo(WebRequest webRequest) {
        String contextPath = webRequest.getContextPath();
        String remoteAddr = webRequest.getRemoteAddr();
        return "Context Path: " + contextPath + ", Client IP: " + remoteAddr;
    }
}
```

**Use Case**: Ek banking system mein, aap client ka IP address ya context path fetch kar sakte hain, chahe application MVC ya WebFlux par ho.

#### 4. **Interceptors mein Use**
Spring ke interceptors mein `WebRequest` ka use hota hai request ko preprocess ya postprocess karne ke liye.

**Example**:
```java
import org.springframework.web.context.request.WebRequestInterceptor;
import org.springframework.web.context.request.WebRequest;

public class LoggingInterceptor implements WebRequestInterceptor {

    @Override
    public void preHandle(WebRequest request) throws Exception {
        String userAgent = request.getHeader("User-Agent");
        System.out.println("Request from User-Agent: " + userAgent);
    }

    @Override
    public void postHandle(WebRequest request, ModelAndView modelAndView) throws Exception {
        // Post-processing logic
    }

    @Override
    public void afterCompletion(WebRequest request, Exception ex) throws Exception {
        // Completion logic
    }
}
```

**Configuration**:
```java
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
public class WebConfig implements WebMvcConfigurer {
    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addWebRequestInterceptor(new LoggingInterceptor());
    }
}
```

**Use Case**: Banking system mein, har request ke headers (jaise API token ya User-Agent) ko log karna ya validate karna.

#### 5. **Error Handling aur Debugging**
`WebRequest` ka use exception handlers mein hota hai request ke context ko debug karne ke liye.

**Example**:
```java
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.context.request.WebRequest;

@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(Exception.class)
    public String handleException(Exception ex, WebRequest webRequest) {
        String requestUri = webRequest.getDescription(false);
        return "Error occurred at: " + requestUri + ", Message: " + ex.getMessage();
    }
}
```

**Use Case**: Agar banking API mein koi error aata hai, toh `WebRequest` se request ka URI ya parameters fetch karke error log mein add kar sakte hain.

### WebRequest ke Advantages
- **Abstraction**: Servlet aur WebFlux dono ke liye ek unified interface.
- **Flexibility**: Parameters, headers, session, aur attributes ko easily access karta hai.
- **Lightweight**: Directly `HttpServletRequest` se kaam karne se zyada clean hai.
- **Portability**: Code ko different environments mein reuse karna asaan hai.

### WebRequest ke Limitations
- **Limited Scope**: Yeh sirf request context ke liye hai; response manipulation ke liye nahi.
- **No Direct Body Access**: Request body (JSON, XML) ko read karne ke liye `@RequestBody` ya `HttpServletRequest` use karna padta hai.
- **Complexity in Reactive**: WebFlux mein kuch methods ka behavior alag ho sakta hai.
- **Not for Complex Logic**: Agar request processing complex hai, toh `HttpServletRequest` ya `ServerWebExchange` directly use karna better ho sakta hai.

### Best Practices
- **Use Sparingly**: Simple tasks (headers, parameters) ke liye `WebRequest` ka use karen; complex tasks ke liye `HttpServletRequest`.
- **Combine with Annotations**: `@RequestParam`, `@RequestHeader`, ya `@SessionAttribute` ka use kar sakte hain jab specific data chahiye.
- **Security**: Sensitive data (jaise headers mein API keys) ko log karte waqt mask karen.
- **Transactional Context**: Session attributes ke liye `@Transactional` use karen agar database operations involved hain.
- **Testing**: Mock `WebRequest` ka use Spring MockMvc ya WebTestClient mein karen for unit testing.

### Banking System mein WebRequest ka Practical Use
Ek enterprise-level banking system mein, `WebRequest` ka use cases:
- **Authentication**: `Authorization` header se JWT token fetch karna aur validate karna.
- **Audit Logging**: Har request ke client IP, User-Agent, ya timestamp ko log karna.
- **Session Management**: User ke login session ko track karna (jaise account number ya user ID store karna).
- **Dynamic Routing**: Context path ya parameters ke basis par different branches ke APIs route karna.

**Example for Banking**:
```java
@RestController
@RequestMapping("/api/banking")
public class BankingController {

    @Autowired
    private AccountService accountService;

    @GetMapping("/account")
    public Account getAccountDetails(WebRequest webRequest) {
        String accountId = webRequest.getParameter("accountId");
        String authToken = webRequest.getHeader("Authorization");

        // Validate token (pseudo-code)
        if (!isValidToken(authToken)) {
            throw new SecurityException("Invalid token");
        }

        // Fetch account
        return accountService.findByAccountId(accountId);
    }

    private boolean isValidToken(String token) {
        // Token validation logic
        return token != null && token.startsWith("Bearer ");
    }
}
```

### Testing WebRequest
Test case banane ke liye `MockMvc` use karen:
```java
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.MockMvc;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
public class UserControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Test
    public void testGetUserDetails() throws Exception {
        mockMvc.perform(get("/user")
                .param("userId", "123")
                .header("Authorization", "Bearer token123"))
                .andExpect(status().isOk());
    }
}
```

### Summary
- `WebRequest` ek powerful interface hai jo request-related data ko access karne ke liye use hota hai.
- Yeh banking systems mein authentication, logging, aur session management ke liye kaam aata hai.
- Simple tasks ke liye ideal hai, lekin complex scenarios mein `HttpServletRequest` ya `@RequestBody` better ho sakte hain.

Kya aapko kisi specific use case (jaise banking system ke account number validation mein `WebRequest`) ke liye aur details chahiye? Ya koi particular code example chahiye? Batayein, main aur customize kar sakta hoon!