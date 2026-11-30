Spring mein `@ConditionalOnProperty` annotation ka use beans ko **conditionally** create karne ke liye hota hai, jab ek specific property ka value match karta hai ya property exist karti hai. Yeh annotation Spring Boot mein bahut useful hai kyunki isse aap configuration-based bean creation control kar sakte hain, jaise environment-specific ya feature-specific beans. Hindi mein samajhte hain, English font mein, aur aapke previous context (circular dependency, `@Value`, payment services) ke saath ek practical example dete hain.

### `@ConditionalOnProperty` Kya Hai?
- **Definition**: `@ConditionalOnProperty` ek Spring annotation hai jo bean ko tabhi create karta hai jab `application.properties` ya kisi aur configuration source mein specified property ka value match karta hai ya property exist karti hai.
- **Attributes**:
  - `name`: Property ka naam (e.g., `feature.payment.enabled`).
  - `havingValue`: Property ka expected value (e.g., `true`, `false`, ya koi string). Agar specify nahi kiya, toh property ka exist karna kaafi hai.
  - `matchIfMissing`: Agar property missing hai, toh kya bean create hona chahiye (default: `false`).
- **Kaise Kaam Karta Hai**: Spring context load hone ke waqt property check karta hai. Agar condition satisfy hoti hai, tabhi bean create hota hai, warna woh context mein nahi aata.

### Practical Use Cases
1. **Feature Toggling**: Specific features ko enable/disable karna (e.g., payment service ya analytics feature).
2. **Environment-Specific Beans**: Production, development, ya test environment ke liye alag-alag beans load karna.
3. **Optional Dependencies**: Jab koi external service ya library optional hai, uske beans ko conditionally load karna.
4. **Resource Optimization**: Heavy beans (jaise database connections) ko tabhi load karna jab zarurat ho.
5. **Microservices**: Different microservices ke liye configuration-based customization.

### Practical Example
Aapke previous context ke hisaab se, hum ek example banayenge jahan `CardPaymentService` aur `PayPalPaymentService` beans ko `@ConditionalOnProperty` ke saath conditionally load karenge, based on `application.properties` mein properties. Yeh `PaymentController` mein integrate hoga, aur circular dependency ke context ko bhi dhyan mein rakhenge.

#### Code Example
```java
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Service;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RestController;
import java.util.Optional;

// PaymentService Interface
public interface PaymentService {
    String processPayment();
}

// CardPaymentService Implementation
@Service
@ConditionalOnProperty(name = "payment.card.enabled", havingValue = "true", matchIfMissing = true)
public class CardPaymentService implements PaymentService {
    @Override
    public String processPayment() {
        return "card payment Service";
    }
}

// PayPalPaymentService Implementation
@Service
@ConditionalOnProperty(name = "payment.paypal.enabled", havingValue = "true")
public class PayPalPaymentService implements PaymentService {
    @Override
    public String processPayment() {
        return "paypal payment service";
    }
}

// PaymentController
@RestController
public class PaymentController {
    private final Optional<CardPaymentService> cardPaymentService;
    private final Optional<PayPalPaymentService> payPalPaymentService;

    @Autowired
    public PaymentController(
            Optional<CardPaymentService> cardPaymentService,
            Optional<PayPalPaymentService> payPalPaymentService) {
        this.cardPaymentService = cardPaymentService;
        this.payPalPaymentService = payPalPaymentService;
    }

    @PostMapping("pay/{paymentType}")
    public String doPayment(@PathVariable String paymentType) {
        if (paymentType.equals("card")) {
            return cardPaymentService
                    .map(PaymentService::processPayment)
                    .orElseThrow(() -> new IllegalArgumentException("Card payment service not available"));
        } else if (paymentType.equals("paypal")) {
            return payPalPaymentService
                    .map(PaymentService::processPayment)
                    .orElseThrow(() -> new IllegalArgumentException("PayPal payment service not available"));
        }
        throw new IllegalArgumentException("not valid");
    }
}
```

#### Configuration (`application.properties`)

payment.card.enabled=true
payment.paypal.enabled=false


### Kaise Kaam Karta Hai?
1. **@ConditionalOnProperty**:
   - `CardPaymentService`:
     - `@ConditionalOnProperty(name = "payment.card.enabled", havingValue = "true", matchIfMissing = true)` ka matlab hai ki yeh bean tab create hoga jab `payment.card.enabled=true` ho ya property missing ho.
     - Default behavior (`matchIfMissing = true`) ensure karta hai ki agar property nahi hai, toh bhi bean load ho.
   - `PayPalPaymentService`:
     - `@ConditionalOnProperty(name = "payment.paypal.enabled", havingValue = "true")` ka matlab hai ki yeh bean sirf tab create hoga jab `payment.paypal.enabled=true` ho.
     - Agar property missing hai ya `false` hai, toh bean context mein nahi aayega.

2. **PaymentController**:
   - `Optional<CardPaymentService>` aur `Optional<PayPalPaymentService>` ka use kiya gaya hai kyunki beans conditionally load hote hain aur ho sakta hai ki koi bean available na ho.
   - `doPayment` method `paymentType` ke basis par check karta hai ki kaunsa service available hai:
     - Agar `card` select kiya aur `CardPaymentService` available hai, toh uska `processPayment` call hota hai.
     - Agar `paypal` select kiya aur `PayPalPaymentService` available nahi hai, toh exception throw hota hai.

3. **application.properties**:
   - `payment.card.enabled=true`: `CardPaymentService` load hoga.
   - `payment.paypal.enabled=false`: `PayPalPaymentService` load nahi hoga.
   - Agar aap `payment.paypal.enabled=true` set karte hain, toh dono services load honge.

### Output Example
- **Case 1: `payment.card.enabled=true`, `payment.paypal.enabled=false`**:
  - `POST /pay/card` → `"card payment Service"`
  - `POST /pay/paypal` → `IllegalArgumentException: PayPal payment service not available`
- **Case 2: `payment.card.enabled=true`, `payment.paypal.enabled=true`**:
  - `POST /pay/card` → `"card payment Service"`
  - `POST /pay/paypal` → `"paypal payment service"`
- **Case 3: `payment.card.enabled=false`, `payment.paypal.enabled=true`**:
  - `POST /pay/card` → `IllegalArgumentException: Card payment service not available`
  - `POST /pay/paypal` → `"paypal payment service"`

### Circular Dependency Context
Aapke pichle sawal mein `Order` aur `Invoice` ke beech circular dependency thi. Agar `CardPaymentService` ya `PayPalPaymentService` circular dependency ka hissa hain, toh `@Lazy` ka use kar sakte hain:
```java
@Service
@ConditionalOnProperty(name = "payment.card.enabled", havingValue = "true", matchIfMissing = true)
public class CardPaymentService implements PaymentService {
    private final Invoice invoice;

    @Autowired
    public CardPaymentService(@Lazy Invoice invoice) {
        this.invoice = invoice;
    }

    @Override
    public String processPayment() {
        return "card payment Service";
    }
}
```
Yeh circular dependency ko break karega aur `@ConditionalOnProperty` ke saath conditionally load bhi hoga.

### Practical Use Cases of `@ConditionalOnProperty`
1. **Feature Toggling**:
   - Example: Analytics feature ko enable/disable karna.
     ```java
     @Service
     @ConditionalOnProperty(name = "feature.analytics.enabled", havingValue = "true")
     public class AnalyticsService {
         // Analytics logic
     }
     ```
     `application.properties`:
     ```
     feature.analytics.enabled=true
     ```
2. **Environment-Specific Configuration**:
   - Example: Production mein database-based cache, development mein in-memory cache.
     ```java
     @Service
     @ConditionalOnProperty(name = "spring.profiles.active", havingValue = "prod")
     public class DatabaseCacheService implements CacheService {
         // Database cache logic
     }

     @Service
     @ConditionalOnProperty(name = "spring.profiles.active", havingValue = "dev")
     public class InMemoryCacheService implements CacheService {
         // In-memory cache logic
     }
     ```
3. **Optional Dependencies**:
   - Example: AWS S3 client bean sirf tab load ho jab AWS integration enabled ho.
     ```java
     @Bean
     @ConditionalOnProperty(name = "aws.s3.enabled", havingValue = "true")
     public AmazonS3 amazonS3Client() {
         return AmazonS3ClientBuilder.standard().build();
     }
     ```

### Fayde
- **Configuration-Driven**: Properties ke basis par beans load hote hain, jo environment-specific customization deta hai.
- **Flexibility**: Features ko toggle karna asaan hai bina code change kiye.
- **Resource Optimization**: Sirf required beans load hote hain, unnecessary beans nahi.
- **Integration with `@Value`**: `@Value` ke saath combine karke dynamic configuration banayi ja sakti hai.

### Dhyan Rakhne Wali Baatein
- **Optional Injection**: Jab beans conditionally load hote hain, `Optional` ya null checks use karo (jaise upar example mein) taaki `NoSuchBeanDefinitionException` avoid ho.
- **Property Precedence**: `application.properties`, `application.yml`, ya environment variables mein properties set karo, aur ensure karo ki property names unique hain.
- **Testing**: Test cases likhte waqt alag-alag property combinations test karo (e.g., `payment.card.enabled=true/false`).
- **Circular Dependency**: Agar beans circular dependency ka hissa hain, toh `@Lazy` ke saath combine karo.

### Connection to Your Previous Question
Aapne `@Value` ke saath `isCardPayment` property ka use kiya tha. `@ConditionalOnProperty` isse ek step aage le jata hai kyunki yeh pura bean conditionally load karta hai, jabki `@Value` sirf runtime decision ke liye use hota hai. Upar ka example dono approaches ko combine karta hai:
- `@ConditionalOnProperty` beans ko load karne ke liye.
- `Optional` injection aur controller logic `paymentType` ke basis par dynamic behavior ke liye.

Agar aapko koi specific tweak chahiye (jaise factory pattern ke saath `@ConditionalOnProperty` integrate karna, ya testing code), ya koi aur clarification chahiye, toh batayein!