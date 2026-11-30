Aspect-Oriented Programming (AOP) ek programming paradigm hai jo cross-cutting concerns (jaise logging, security, ya transaction management) ko modularize karne mein madad karta hai, taki code duplication kam ho aur maintainability badhe. Spring Framework mein AOP ka use bahut common hai, khaas kar Spring Boot applications mein, jahan iska implementation AspectJ ke saath hota hai. Is tutorial mein, hum Spring AOP ke basics, concepts, aur practical implementation ko cover karenge, Hindi mein, taaki aapko samajhne mein aasani ho.

### **AOP Kya Hai?**
AOP ka matlab hai code ko modularize karna, jahan aap business logic se unrelated concerns (cross-cutting concerns) ko alag rakhte hain. Cross-cutting concerns wo functionalities hote hain jo application ke multiple parts mein use hote hain, jaise:
- **Logging**: Har method call ko log karna.
- **Security**: Method invocation ke pehle authentication check karna.
- **Transaction Management**: Database operations ke liye transactions handle karna.
- **Rate Limiting**: API calls ko restrict karna (jaise aapke example mein).

AOP in concerns ko **aspects** ke roop mein define karta hai, jo alag se manage hote hain aur runtime par business logic ke saath integrate ho jate hain.

### **AOP ke Core Concepts**
1. **Aspect**: Ek module jo cross-cutting concern ko define karta hai. Yeh ek class hoti hai jisme aap logic likhte hain, jaise logging ya rate limiting. Spring mein, ispe `@Aspect` annotation lagta hai.
2. **Join Point**: Application ka wo point jahan aspect ka logic apply hota hai, jaise ek method ka execution.
3. **Advice**: Aspect ka actual logic jo join point par execute hota hai. Types of advice:
   - **@Before**: Method ke execution se pehle chalta hai.
   - **@After**: Method ke execution ke baad chalta hai (success ya failure dono mein).
   - **@AfterReturning**: Method successfully return hone ke baad chalta hai.
   - **@AfterThrowing**: Method exception throw karta hai to chalta hai.
   - **@Around**: Method ke execution ke pehle aur baad dono mein chalta hai, aur pura control deta hai.
4. **Pointcut**: Ek expression jo define karta hai ki advice kahan apply hoga (kaunse methods ya classes par).
5. **Target Object**: Wo object jisme aspect apply hota hai (jise advise kiya jata hai).
6. **Weaving**: Aspect ko application code ke saath integrate karne ka process, jo compile-time, load-time, ya runtime par ho sakta hai.

### **Spring AOP vs AspectJ**
- **Spring AOP**: Spring ka built-in AOP framework hai, jo runtime par proxy-based AOP provide karta hai. Yeh lightweight hai aur sirf Spring-managed beans par kaam karta hai.
- **AspectJ**: Ek full-fledged AOP framework hai jo compile-time ya load-time weaving support karta hai. Spring AOP ke comparison mein yeh zyada powerful hai lekin complex bhi.
- Spring Boot applications mein Spring AOP ka use zyada common hai kyunki yeh Spring ke ecosystem ke saath tightly integrated hai.

### **Spring AOP Setup**
Spring Boot mein AOP use karne ke liye, aapko `spring-boot-starter-aop` dependency add karni hoti hai. Maven ke liye:
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-aop</artifactId>
</dependency>
```

Yeh dependency Spring AOP aur AspectJ ke libraries ko include karta hai. `@EnableAspectJAutoProxy` annotation ko application class mein add karna optional hai kyunki Spring Boot isse automatically enable karta hai jab AOP dependency hoti hai.

### **Practical Example: Logging Aspect**
Chalo, ek simple example banate hain jisme hum ek logging aspect create karenge jo har method call ko log karega jo `PaymentController` ke methods par apply hoga.

#### **Step 1: Aspect Class Banaye**
```java
import org.aspectj.lang.JoinPoint;
import org.aspectj.lang.annotation.AfterReturning;
import org.aspectj.lang.annotation.Before;
import org.aspectj.lang.annotation.Aspect;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

@Aspect
@Component
public class LoggingAspect {
    private static final Logger logger = LoggerFactory.getLogger(LoggingAspect.class);

    // Pointcut: PaymentController ke sabhi public methods par apply hoga
    @Pointcut("execution(* com.example.controller.PaymentController.*(..))")
    public void paymentControllerMethods() {}

    // Before Advice: Method call se pehle log karega
    @Before("paymentControllerMethods()")
    public void logBeforeMethod(JoinPoint joinPoint) {
        logger.info("Executing method: {}", joinPoint.getSignature().getName());
    }

    // AfterReturning Advice: Method successfully return hone ke baad log karega
    @AfterReturning(pointcut = "paymentControllerMethods()", returning = "result")
    public void logAfterMethod(JoinPoint joinPoint, Object result) {
        logger.info("Method {} completed with result: {}", joinPoint.getSignature().getName(), result);
    }
}
```
**Explanation**:
- `@Aspect`: Is class ko ek aspect banata hai.
- `@Component`: Spring ke context mein isse register karta hai.
- `@Pointcut`: Define karta hai ki advice kahan apply hoga. Yahan `execution(* com.example.controller.PaymentController.*(..))` ka matlab hai ki `PaymentController` ke sabhi public methods par apply hoga.
- `@Before`: Method execution se pehle log karta hai.
- `@AfterReturning`: Method ke successful completion ke baad result ko log karta hai.

#### **Step 2: Application Configuration**
Ensure `spring-boot-starter-aop` dependency `pom.xml` mein hai. Agar nahi hai, to upar wali dependency add karein.

#### **Step 3: PaymentController (Aapka Existing Code)**
Aapka `PaymentController` already hai, to hum usi ko use karenge:
```java
import io.github.resilience4j.ratelimiter.RequestNotPermitted;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

@RestController
public class PaymentController {
    private final PaymentServiceFactory paymentServiceFactory;

    @Autowired
    public PaymentController(PaymentServiceFactory paymentServiceFactory) {
        this.paymentServiceFactory = paymentServiceFactory;
    }

    @PostMapping("/pay/{paymentType}")
    public String doPayment(@PathVariable String paymentType) {
        try {
            PaymentService paymentService = paymentServiceFactory.getPaymentService(paymentType);
            return paymentService.processPayment();
        } catch (RequestNotPermitted ex) {
            return "Rate limit exceeded. Please try again later.";
        }
    }
}
```

#### **Step 4: Application Run Kare**
- Application start karein (`mvn spring-boot:run` ya IDE se).
- `http://localhost:8080/pay/card` par POST request bhejein (Postman ya curl se).
- Logs mein dekhein:
  ```
  INFO  LoggingAspect - Executing method: doPayment
  INFO  LoggingAspect - Method doPayment completed with result: Card Payment processed via
  ```

#### **Step 5: Rate Limiter ke Saath Integration**
Aapke code mein `CardPaymentService` mein `@RateLimiter` annotation hai, jo Resilience4j ka part hai aur internally AOP use karta hai. Yeh aspect-based hai, jahan Resilience4j ka AOP interceptor rate limiting logic apply karta hai.

To verify rate limiter with AOP:
- Ek test script banayein jaisa maine pehle suggest kiya:
  ```bash
  for i in {1..5}; do
    curl -X POST http://localhost:8080/pay/card
    echo "Request $i completed"
  done
  ```
- Logs mein dekhein ki `RequestNotPermitted` exception ke liye "Rate limit exceeded" message aata hai ya nahi.

### **AOP ke Aur Examples**
1. **Exception Handling Aspect**:
```java
@Aspect
@Component
public class ExceptionHandlingAspect {
    private static final Logger logger = LoggerFactory.getLogger(ExceptionHandlingAspect.class);

    @AfterThrowing(pointcut = "execution(* com.example.controller..*.*(..))", throwing = "ex")
    public void logException(JoinPoint joinPoint, Throwable ex) {
        logger.error("Exception in method {}: {}", joinPoint.getSignature().getName(), ex.getMessage());
    }
}
```
- Yeh aspect `controller` package ke sabhi methods mein thrown exceptions ko log karega.

2. **Performance Monitoring Aspect**:
```java
@Aspect
@Component
public class PerformanceMonitoringAspect {
    private static final Logger logger = LoggerFactory.getLogger(PerformanceMonitoringAspect.class);

    @Around("execution(* com.example.controller.PaymentController.*(..))")
    public Object monitorPerformance(ProceedingJoinPoint joinPoint) throws Throwable {
        long startTime = System.nanoTime();
        Object result = joinPoint.proceed(); // Method ko execute kare
        long endTime = System.nanoTime();
        logger.info("Method {} took {} ms", joinPoint.getSignature().getName(), (endTime - startTime) / 1_000_000);
        return result;
    }
}
```
- `@Around` advice method ke execution time ko measure karta hai.

### **Common Pointcut Expressions**
- `execution(* com.example.service.*.*(..))`: `service` package ke sabhi methods.
- `within(com.example.controller.*)`: `controller` package ke sabhi classes.
- `@annotation(io.github.resilience4j.ratelimiter.annotation.RateLimiter)`: `@RateLimiter` annotation wale methods.
- `execution(public String com.example.controller.*.*(String))`: `controller` package ke public methods jo String return karte hain aur ek String parameter lete hain.

### **Rate Limiter Issue Debugging (Aapke Context Mein)**
Aapke case mein, rate limiter kaam nahi kar raha tha jab 5 requests bheje gaye. AOP ke perspective se, yeh issues ho sakte hain:
1. **AOP Proxy Not Applied**: `@RateLimiter` annotation ke liye Spring AOP proxy banata hai. Agar `CardPaymentService` direct call ho raha hai (Spring ke proxy ke bina), to rate limiter kaam nahi karega.
   - Fix: Ensure `PaymentServiceFactory` se `CardPaymentService` Spring ke context se milta hai.
   - Check: `@Autowired` aur `@Lazy Optional` ka use sahi hai, lekin confirm karein ki bean Spring-managed hai.
2. **Incorrect Pointcut**: Resilience4j ka `@RateLimiter` annotation public methods par kaam karta hai. Ensure `processPayment` method public hai.
3. **Configuration Loading**: `application.properties` file sahi location par hai aur load ho rahi hai.

**Debugging Tip**:
- Add logging to `CardPaymentService`:
  ```java
  @Service
  @ConditionalOnProperty(name = "payment.card.enabled", havingValue = "true", matchIfMissing = true)
  public class CardPaymentService implements PaymentService {
      private static final Logger logger = LoggerFactory.getLogger(CardPaymentService.class);
      private final RestTemplate restTemplate;
      private final String paymentApiUrl;

      @Autowired
      public CardPaymentService(RestTemplate restTemplate, @Qualifier("paymentApiUrl") String paymentApiUrl) {
          this.restTemplate = restTemplate;
          this.paymentApiUrl = paymentApiUrl;
      }

      @Override
      @RateLimiter(name = "cardPaymentRateLimiter")
      public String processPayment() {
          logger.info("Processing card payment");
          return "Card Payment processed via ";
      }
  }
  ```
- Enable Resilience4j debug logs:
  ```properties
  logging.level.io.github.resilience4j=DEBUG
  ```
- Check logs for rate limiter enforcement.

### **Best Practices for Spring AOP**
1. **Use Specific Pointcuts**: Broad pointcuts (jaise `execution(* *.*(..))`) se performance issues ho sakte hain.
2. **Keep Aspects Lightweight**: Heavy logic in advice methods se performance impact ho sakta hai.
3. **Test Aspects**: Unit tests likhein jo aspects ke behavior ko verify karein.
4. **Avoid Overusing AOP**: Sirf cross-cutting concerns ke liye AOP use karein, business logic ke liye nahi.
5. **Monitor Performance**: `@Around` advice use karte waqt execution time monitor karein.

### **Resources for Further Learning**
- **Official Spring Documentation**: [Spring AOP](https://docs.spring.io/spring-framework/docs/current/reference/html/core.html#aop)
- **Resilience4j Documentation**: [Rate Limiter](https://resilience4j.readme.io/docs/ratelimiter)
- **AspectJ Documentation**: Agar aap AspectJ ke advanced features explore karna chahte hain.
- **Online Tutorials**: Baeldung aur DZone par Spring AOP ke detailed tutorials available hain.

### **Aapke Specific Case ke liye**
Agar aap chahte hain ki main aapke rate limiter issue ke liye ek specific debug plan ya test case banau, ya koi aur AOP-related functionality (jaise custom rate limiter aspect) implement karu, to batayein! Main aapke code ke context mein detailed example ya fix provide kar sakta hu.