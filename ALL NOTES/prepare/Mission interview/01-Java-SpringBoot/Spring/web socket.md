WebSocket ek communication protocol hai jo web applications mein client (jaise browser) aur server ke beech **real-time**, **two-way** (bidirectional) data exchange ko enable karta hai. Yeh HTTP se alag hai kyunki yeh ek persistent connection banata hai, jisme client aur server ek doosre se continuously data bhej aur receive kar sakte hain bina baar-baar request-response cycle ke. Hindi mein samajhte hain, English font mein.

### WebSocket Kya Hai?
- **Definition**: WebSocket ek protocol hai jo TCP connection ke upar kaam karta hai. Yeh ek single, long-lived connection banata hai jisse client aur server real-time mein messages exchange kar sakte hain.
- **Kaise Kaam Karta Hai**:
  1. Client (browser ya app) server se ek HTTP request bhejta hai jise **WebSocket handshake** kehte hain (with `Upgrade: websocket` header).
  2. Server is request ko accept karta hai, aur connection WebSocket protocol mein upgrade ho jata hai.
  3. Ab dono taraf (client aur server) ek doosre ko messages bhej sakte hain jab tak connection open hai.
- **Main Features**:
  - **Full-duplex**: Client aur server dono ek saath data bhej aur receive kar sakte hain.
  - **Low Overhead**: HTTP ke comparison mein kam headers hote hain, toh data transfer fast hota hai.
  - **Persistent**: Connection ek baar establish hone ke baad band nahi hota jab tak explicitly close na kiya jaye.

### WebSocket Kab Use Hota Hai?
WebSocket ka use real-time applications mein hota hai jahan instant data updates zaroori hote hain:
- **Chat Applications**: Messages turant client tak pahunchte hain (jaise WhatsApp ya Slack).
- **Live Notifications**: Social media ya news apps mein instant alerts.
- **Online Gaming**: Real-time player actions sync karne ke liye.
- **Stock Market Dashboards**: Live price updates.
- **Collaborative Tools**: Google Docs jaisa real-time editing.

### WebSocket aur HTTP mein Difference
- **HTTP**: Request-response model hai; client request bhejta hai, server response deta hai, aur connection band ho jata hai. Real-time ke liye polling (baar-baar request) ya long-polling chahiye, jo inefficient hai.
- **WebSocket**: Ek baar connection banne ke baad, dono taraf se data flow hota hai bina connection tode.

### Spring mein WebSocket
Spring Framework WebSocket support deta hai, jisse aap real-time apps bana sakte hain. Spring mein `@Scope("websocket")` ka zikr aapke pichle sawal mein tha, jo WebSocket session-specific beans ke liye use hota hai.

#### Example (Spring WebSocket)
```java
@Configuration
@EnableWebSocket
public class WebSocketConfig implements WebSocketConfigurer {
    @Override
    public void registerWebSocketHandlers(WebSocketHandlerRegistry registry) {
        registry.addHandler(myHandler(), "/chat").setAllowedOrigins("*");
    }

    @Bean
    public WebSocketHandler myHandler() {
        return new MyWebSocketHandler();
    }
}

@Component
public class MyWebSocketHandler extends TextWebSocketHandler {
    @Override
    public void handleTextMessage(WebSocketSession session, TextMessage message) {
        // Client se message receive hua
        System.out.println("Received: " + message.getPayload());
        // Server se client ko message bhejo
        session.sendMessage(new TextMessage("Server: " + message.getPayload()));
    }
}
```
- **Explanation**:
  - `/chat` endpoint par WebSocket connection banta hai.
  - Jab client message bhejta hai, `handleTextMessage` usse process karta hai aur response bhejta hai.
  - Yeh ek simple chat app jaisa setup hai.

#### WebSocket Scope in Spring
- `@Scope("websocket")`: Yeh scope Spring mein ek bean ko WebSocket session ke lifecycle ke saath jodta hai. Har WebSocket connection ke liye ek alag bean instance banta hai.
- **Example**:
  ```java
  @Component
  @Scope(value = "websocket", proxyMode = ScopedProxyMode.TARGET_CLASS)
  public class WebSocketSessionData {
      private String sessionId;

      public void setSessionId(String sessionId) {
          this.sessionId = sessionId;
      }

      public String getSessionId() {
          return sessionId;
      }
  }
  ```
  - Har WebSocket connection ke liye alag `WebSocketSessionData` bean banta hai, jo us session ka data store karta hai.
  - `proxyMode` zaroori hai kyunki yeh bean singleton beans mein inject ho sakta hai.

### WebSocket ke Fayde
- **Real-time**: Data instantly transfer hota hai.
- **Efficient**: Kam bandwidth use hota hai kyunki connection persistent hai.
- **Scalable**: Spring ke saath STOMP (Simple Text-Oriented Messaging Protocol) ya message brokers (jaise RabbitMQ) ke saath scale kar sakta hai.

### WebSocket ke Challenges
- **Connection Management**: Agar connection toot jaye, toh reconnect logic likhna padta hai.
- **Scalability**: Bahut saare clients ke liye server ko optimize karna zaroori hai.
- **Security**: WebSocket connections ko secure karne ke liye `wss://` (WebSocket Secure) use karna chahiye.

### Circular Dependency Context
Aapke pichle sawal mein circular dependency (`Order` aur `Invoice`) ka zikr tha. Agar `Order` aur `Invoice` beans WebSocket scope mein hain, toh circular dependency ko `@Lazy` ya `proxyMode` ke saath handle karna padta hai, kyunki har WebSocket session ke liye alag instances bante hain. Example:
```java
@Component
@Scope(value = "websocket", proxyMode = ScopedProxyMode.TARGET_CLASS)
public class Order {
    private final Invoice invoice;

    @Autowired
    public Order(@Lazy Invoice invoice) {
        this.invoice = invoice;
    }
}

@Component
@Scope(value = "websocket", proxyMode = ScopedProxyMode.TARGET_CLASS)
public class Invoice {
    private final Order order;

    @Autowired
    public Invoice(@Lazy Order order) {
        this.order = order;
    }
}
```
- **Yahan `@Lazy` aur `proxyMode`**: Circular dependency ko break karte hain aur WebSocket session ke liye alag instances ensure karte hain.

### Simple Example (Client-Side)
Browser mein WebSocket connection:
```javascript
const socket = new WebSocket('ws://localhost:8080/chat');
socket.onopen = () => console.log('Connected to server');
socket.onmessage = (event) => console.log('Received: ' + event.data);
socket.send('Hello, Server!');
```

### Dhyan Rakhne Wali Baatein
- **Browser Support**: Modern browsers (Chrome, Firefox, Safari) WebSocket ko support karte hain.
- **Spring ke Tools**: Spring mein STOMP over WebSocket ka use karke structured messaging kar sakte hain.
- **Fallback**: Agar WebSocket support nahi hai, toh SockJS ka use fallback ke liye hota hai.

Agar aapko WebSocket ke specific implementation ya Spring ke saath code example chahiye, ya circular dependency ke context mein aur clarification chahiye, toh batayein!