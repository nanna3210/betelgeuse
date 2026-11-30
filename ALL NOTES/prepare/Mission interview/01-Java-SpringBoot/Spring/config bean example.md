Aapne mention kiya ki ek **complex configuration bean** jo sirf specific feature ke liye use hota hai, aur sirf production environment mein chahiye, usse **lazily initialize** kar sakte hain. Yeh scenario Spring mein common hai jab hum startup time optimize karna chahte hain ya resources bachana chahte hain. Hindi mein samajhte hain, English font mein, aur ek practical example dete hain jo production environment ke liye lazily initialized ho.

### Problem Context
- **Complex Configuration Bean**: Yeh ek aisa bean hai jo heavy initialization karta hai, jaise database configuration, external API client setup, ya large configuration file load karna.
- **Specific Feature**: Yeh bean sirf tab use hota hai jab koi specific feature (jaise reporting ya analytics) activate ho.
- **Production Environment**: Bean sirf production mein chahiye, development ya testing mein nahi.
- **Lazy Initialization**: Bean tabhi create ho jab uski real mein zarurat pade, taaki application startup fast ho aur resources waste na hon.

### Solution: Lazy Initialization with `@Lazy` and `@Profile`
Spring mein `@Lazy` aur `@Profile` annotations ka use karke hum ek bean ko lazily initialize kar sakte hain aur ensure kar sakte hain ki yeh sirf production environment mein create ho. `@ConditionalOnProperty` bhi use kar sakte hain agar bean specific property ke basis par load hona chahiye.

#### Example Code
Yahan ek `ComplexConfigBean` banate hain jo production mein lazily initialize hoga aur ek specific feature (e.g., analytics configuration) ke liye use hoga.

```java
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Lazy;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

import javax.annotation.PostConstruct;

// Complex Configuration Bean
@Component
@Lazy // Bean lazily initialize hoga
@Profile("prod") // Sirf production environment mein load hoga
public class ComplexConfigBean {
    public ComplexConfigBean() {
        // Simulate heavy initialization
        System.out.println("Initializing ComplexConfigBean (heavy operation)");
    }

    @PostConstruct
    public void init() {
        // Additional initialization logic, e.g., load config from external source
        System.out.println("ComplexConfigBean PostConstruct: Loading configuration...");
    }

    public void performComplexOperation() {
        System.out.println("Performing complex operation for analytics feature");
    }
}

// Another bean jo ComplexConfigBean use karta hai
@Component
public class FeatureService {
    private final ComplexConfigBean complexConfigBean;

    // @Lazy injection point par bhi use kar sakte hain
    public FeatureService(@Lazy ComplexConfigBean complexConfigBean) {
        this.complexConfigBean = complexConfigBean;
    }

    public void executeFeature() {
        // Yeh call actual bean initialization trigger karega
        complexConfigBean.performComplexOperation();
    }
}

// Spring Boot Application
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class Application {
    public static void main(String[] args) {
        SpringApplication.run(Application.class, args);
    }
}
```

#### Configuration (application.properties)
Production environment ke liye profile set karna:
```
spring.profiles.active=prod
```

Ya, agar `@ConditionalOnProperty` use karna chahte hain:
```java
@Component
@Lazy
@ConditionalOnProperty(name = "feature.analytics.enabled", havingValue = "true")
public class ComplexConfigBean {
    // Same code as above
}
```
Aur `application.properties` mein:
```
feature.analytics.enabled=true
```

### Kaise Kaam Karta Hai?
1. **@Lazy**:
   - `ComplexConfigBean` par `@Lazy` lagane se yeh bean tabhi create hota hai jab:
     - Koi doosra bean isse inject karta hai aur uska method call hota hai.
     - Ya explicitly `ApplicationContext.getBean(ComplexConfigBean.class)` call kiya jata hai.
   - Isse application startup ke waqt `ComplexConfigBean` create nahi hota, jisse startup time kam hota hai.

2. **@Profile("prod")**:
   - Yeh ensure karta hai ki `ComplexConfigBean` sirf production environment mein load ho.
   - Agar `spring.profiles.active=dev` ya koi aur profile hai, toh yeh bean context mein nahi aayega.

3. **@ConditionalOnProperty** (alternative):
   - Agar aap profile ke bajaye property-based condition chahte hain, toh `feature.analytics.enabled=true` set karne se bean load hoga.
   - Yeh flexibility deta hai kyunki property dynamically change ki ja sakti hai.

4. **Injection**:
   - `FeatureService` mein `ComplexConfigBean` ko `@Lazy` ke saath inject kiya gaya hai, jisse proxy object inject hota hai.
   - Jab `FeatureService.executeFeature()` call hota hai, tab `ComplexConfigBean` ka actual instance create hota hai.

### Output Example
Agar aap application run karte hain aur `FeatureService.executeFeature()` call karte hain:
```
# Application start hota hai, ComplexConfigBean abhi create nahi hota
# Jab executeFeature() call hota hai:
Initializing ComplexConfigBean (heavy operation)
ComplexConfigBean PostConstruct: Loading configuration...
Performing complex operation for analytics feature
```

Agar `spring.profiles.active=dev` set hai, toh `ComplexConfigBean` load hi nahi hoga, aur koi error nahi aayega kyunki bean context mein nahi hai.

### Circular Dependency Context
Aapke pichle sawal mein `Order` aur `Invoice` ke beech circular dependency thi. Agar `ComplexConfigBean` bhi aise hi kisi circular dependency ka hissa hai, toh `@Lazy` injection point par bhi use karna pad sakta hai. Example:
```java
@Component
@Lazy
@Profile("prod")
public class ComplexConfigBean {
    private final Order order;

    public ComplexConfigBean(@Lazy Order order) {
        this.order = order;
    }
}
```
Yeh circular dependency ko break karega aur ensure karega ki `ComplexConfigBean` sirf production mein aur lazily initialize ho.

### Fayde
- **Startup Time**: Application jaldi start hoti hai kyunki `ComplexConfigBean` tabhi create hota hai jab feature use hota hai.
- **Resource Efficiency**: Heavy initialization (jaise database ya API calls) tabhi hoti hai jab zarurat ho.
- **Environment-Specific**: `@Profile` ya `@ConditionalOnProperty` se bean sirf production mein load hota hai.
- **Circular Dependency**: `@Lazy` se circular dependency issues solve ho jate hain.

### Dhyan Rakhne Wali Baatein
- **Runtime Errors**: Lazy initialization ke wajah se errors runtime mein dikh sakte hain (e.g., agar external resource unavailable ho).
- **Testing**: Production profile ke saath tests likho taaki `ComplexConfigBean` sahi se initialize ho.
- **Proxy Overhead**: `@Lazy` proxy create karta hai, jo thodi performance cost add karta hai, lekin usually negligible hoti hai.
- **Profile Management**: Ensure karo ki `spring.profiles.active=prod` sahi se set hai production environment mein.

### Alternative: Manual Bean Definition
Agar aap `@Configuration` class use karna chahte hain:
```java
@Configuration
public class AppConfig {
    @Bean
    @Lazy
    @Profile("prod")
    public ComplexConfigBean complexConfigBean() {
        return new ComplexConfigBean();
    }
}
```
Yeh same behavior deta hai, lekin manual control deta hai.

Agar aapko is example mein koi specific modification chahiye (jaise specific feature ka code, ya circular dependency ke saath integration), ya koi aur clarification chahiye, toh batayein!