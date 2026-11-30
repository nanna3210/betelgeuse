Spring mein **bean scope** ka matlab hai ki ek bean (object) ka lifecycle aur uski availability kaise manage hoti hai application context mein. Yani, yeh define karta hai ki bean kab create hoga, kitni der tak exist karega, aur kitne instances honge. Spring mein kuch standard bean scopes hote hain, jinhen hum Hindi mein samajhte hain, lekin English font mein likh rahe hain.

### Spring Bean Scopes (Hindi mein explanation)
1. **Singleton** (Default Scope)
   - **Kya hai**: Ek application context mein sirf ek hi instance (object) banta hai aur wahi instance baar-baar use hota hai.
   - **Kab use hota hai**: Jab aapko pura application mein ek hi shared object chahiye, jaise database connection pool ya configuration object.
   - **Kaise define karte hain**:
     ```java
     @Component
     @Scope("singleton")
     public class MyBean {
         // Code
     }
     ```
   - **Example**: Ek `DatabaseConfig` bean jo pura application share karta hai. Agar do services isse use karti hain, toh dono ko wahi ek instance milega.
   - **Fayda**: Memory save hoti hai kyunki sirf ek object banta hai.
   - **Dhyan rakhne wali baat**: Multithreaded environment mein thread-safety ka khyal rakhna padta hai.

2. **Prototype**
   - **Kya hai**: Har baar jab bean request hota hai, ek naya instance create hota hai.
   - **Kab use hota hai**: Jab aapko har request ke liye alag-alag object chahiye, jaise user-specific data ya temporary objects.
   - **Kaise define karte hain**:
     ```java
     @Component
     @Scope("prototype")
     public class UserSession {
         // Code
     }
     ```
   - **Example**: Ek `UserSession` bean jo har user ke liye alag hona chahiye. Har baar jab `@Autowired` ya `getBean()` call hota hai, naya instance milta hai.
   - **Fayda**: Har request ke liye fresh object milta hai, jo independent hota hai.
   - **Dhyan rakhne wali baat**: Spring prototype beans ko destroy nahi karta, toh memory management developer ko karna padta hai.

3. **Request** (Web-specific)
   - **Kya hai**: Ek HTTP request ke liye ek bean instance banta hai. Yani, har request ke liye alag bean hota hai, lekin us request ke andar wahi instance use hota hai.
   - **Kab use hota hai**: Web applications mein jab aapko request-specific data store karna ho, jaise current user ka data.
   - **Kaise define karte hain**:
     ```java
     @Component
     @Scope(value = "request", proxyMode = ScopedProxyMode.TARGET_CLASS)
     public class RequestData {
         // Code
     }
     ```
   - **Example**: Ek `RequestData` bean jo current HTTP request ke user ka session ID store karta hai.
   - **Fayda**: Request ke lifecycle ke saath bean ka lifecycle bandha hota hai.
   - **Dhyan rakhne wali baat**: Yeh scope sirf Spring web applications (jaise Spring MVC) mein kaam karta hai.

4. **Session** (Web-specific)
   - **Kya hai**: Ek HTTP session ke liye ek bean instance banta hai. Yani, jab tak user ka session chal raha hai, wahi bean instance use hota hai.
   - **Kab use hota hai**: Jab aapko user ke session ke dauraan data persist karna ho, jaise shopping cart ya login details.
   - **Kaise define karte hain**:
     ```java
     @Component
     @Scope(value = "session", proxyMode = ScopedProxyMode.TARGET_CLASS)
     public class UserCart {
         // Code
     }
     ```
   - **Example**: Ek `UserCart` bean jo user ke shopping cart ko session ke dauraan track karta hai.
   - **Fayda**: Session ke saath data maintain hota hai, jaise user ke preferences.
   - **Dhyan rakhne wali baat**: Session khatam hone par bean destroy ho jata hai.

5. **Application** (Web-specific)
   - **Kya hai**: Ek ServletContext ke liye ek bean instance banta hai, yani pura web application ke lifecycle ke liye ek hi bean hota hai.
   - **Kab use hota hai**: Jab aapko pura application ke liye ek shared object chahiye, jo ServletContext ke saath bandha ho.
   - **Kaise define karte hain**:
     ```java
     @Component
     @Scope(value = "application", proxyMode = ScopedProxyMode.TARGET_CLASS)
     public class AppConfig {
         // Code
     }
     ```
   - **Example**: Ek `AppConfig` bean jo web application ke global settings store karta hai.
   - **Fayda**: Application-wide data ko efficiently manage karta hai.
   - **Dhyan rakhne wali baat**: Singleton se similar, lekin ServletContext ke lifecycle ke saath tied hota hai.

6. **WebSocket** (Web-specific)
   - **Kya hai**: Ek WebSocket session ke liye ek bean instance banta hai. Yani, har WebSocket connection ke liye alag bean hota hai.
   - **Kab use hota hai**: Real-time applications mein, jaise chat apps, jab aapko WebSocket connection-specific data chahiye.
   - **Kaise define karte hain**:
     ```java
     @Component
     @Scope(value = "websocket", proxyMode = ScopedProxyMode.TARGET_CLASS)
     public class WebSocketSessionData {
         // Code
     }
     ```
   - **Example**: Ek `WebSocketSessionData` bean jo chat session ke messages track karta hai.
   - **Fayda**: WebSocket ke lifecycle ke saath data manage hota hai.
   - **Dhyan rakhne wali baat**: Sirf Spring WebSocket applications mein kaam karta hai.

### Circular Dependency aur Scope ka Connection
Aapke pichle sawal mein `Order` aur `Invoice` ke beech circular dependency thi. Scope is problem ko affect kar sakta hai:
- **Singleton Scope**: Circular dependency zyada common hoti hai kyunki singleton beans ek hi instance share karte hain. `@Lazy` ya refactoring se solve hota hai.
- **Prototype Scope**: Circular dependency prototype beans ke saath bhi ho sakti hai, lekin har request ke liye naya instance banta hai, toh `@Lazy` ya setter injection ka use karna padta hai.
- **Request/Session Scope**: Agar `Order` aur `Invoice` request ya session scope mein hain, toh circular dependency ko proxy ke saath handle karna padta hai (using `proxyMode = ScopedProxyMode.TARGET_CLASS`).

### Kaise Choose Kare Scope?
- **Singleton**: Default choice jab shared resource chahiye.
- **Prototype**: Jab har request ke liye naya object chahiye.
- **Request/Session**: Web apps mein user-specific ya request-specific data ke liye.
- **Application**: Global web app settings ke liye.
- **WebSocket**: Real-time apps ke liye.

### Example (Hindi mein context)
```java
@Component
@Scope("prototype") // Har baar naya instance banega
public class UserProfile {
    private String userId;

    public void setUserId(String userId) {
        this.userId = userId;
    }
}
```
Yeh `UserProfile` bean har user ke liye alag hoga, kyunki prototype scope mein hai. Agar isse singleton banaya, toh sab users ek hi instance share karenge, jo galat hoga.

### Dhyan Rakhne Wali Baatein
- **Default Scope**: Agar aap `@Scope` nahi lagate, toh Spring singleton scope use karta hai.
- **Proxy Mode**: Request, session, ya websocket scope ke liye `proxyMode` ka use karna padta hai jab yeh beans singleton beans ke saath inject hote hain.
- **Thread Safety**: Singleton beans multithreaded environment mein shared hote hain, toh thread-safe code likhna zaroori hai.
- **Memory Management**: Prototype beans ko Spring destroy nahi karta, toh developer ko cleanup ka dhyan rakhna chahiye.

Agar aapko kisi specific scope ke baare mein aur details chahiye ya circular dependency ke context mein scope kaise kaam karta hai, toh batayein! Ya agar koi code example chahiye, toh woh bhi provide kar sakta hoon.