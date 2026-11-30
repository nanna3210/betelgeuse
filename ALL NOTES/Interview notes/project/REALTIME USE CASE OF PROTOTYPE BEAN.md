---
notion_page_id: 3f5db6aa-17a8-8101-a1d1-d55c2423466f
---
# Real-World Use Case: Spring Prototype Bean Scope

Let me give you a **practical e-commerce application example** where prototype beans are essential.

## **Use Case: Shopping Cart in an E-Commerce Application**

When multiple users are shopping simultaneously, each user needs their own independent shopping cart instance. This is a perfect scenario for **prototype scope**.

### **Implementation:**

```java
// 1. Shopping Cart Bean (Prototype Scope)
@Component
@Scope("prototype")
public class ShoppingCart {
    
    private List<CartItem> items = new ArrayList<>();
    private String sessionId;
    private LocalDateTime createdAt;
    
    public ShoppingCart() {
        this.sessionId = UUID.randomUUID().toString();
        this.createdAt = LocalDateTime.now();
        System.out.println("New ShoppingCart instance created: " + sessionId);
    }
    
    public void addItem(CartItem item) {
        items.add(item);
    }
    
    public void removeItem(String productId) {
        items.removeIf(item -> item.getProductId().equals(productId));
    }
    
    public double calculateTotal() {
        return items.stream()
                    .mapToDouble(item -> item.getPrice() * item.getQuantity())
                    .sum();
    }
    
    public List<CartItem> getItems() {
        return items;
    }
    
    public String getSessionId() {
        return sessionId;
    }
}
```

```java
// 2. Cart Item Model
public class CartItem {
    private String productId;
    private String productName;
    private double price;
    private int quantity;
    
    // Constructor, getters, setters
    public CartItem(String productId, String productName, 
                    double price, int quantity) {
        this.productId = productId;
        this.productName = productName;
        this.price = price;
        this.quantity = quantity;
    }
    
    // Getters...
}
```

```java
// 3. Service Layer
@Service
public class ShoppingService {
    
    private final ObjectProvider<ShoppingCart> cartProvider;
    
    public ShoppingService(ObjectProvider<ShoppingCart> cartProvider) {
        this.cartProvider = cartProvider;
    }
    
    // Get a new cart instance for each user/session
    public ShoppingCart createNewCart() {
        return cartProvider.getObject(); // Creates NEW instance each time
    }
    
    public void addProductToCart(ShoppingCart cart, String productId, 
                                  String productName, double price) {
        cart.addItem(new CartItem(productId, productName, price, 1));
    }
    
    public double getCartTotal(ShoppingCart cart) {
        return cart.calculateTotal();
    }
}
```

```java
// 4. REST Controller
@RestController
@RequestMapping("/api/cart")
public class CartController {
    
    private final ShoppingService shoppingService;
    
    public CartController(ShoppingService shoppingService) {
        this.shoppingService = shoppingService;
    }
    
    // Simulate user sessions with a simple map (in real apps, use session management)
    private static Map<String, ShoppingCart> userCarts = new ConcurrentHashMap<>();
    
    @PostMapping("/create")
    public ResponseEntity<Map<String, String>> createCart() {
        ShoppingCart newCart = shoppingService.createNewCart();
        userCarts.put(newCart.getSessionId(), newCart);
        
        return ResponseEntity.ok(Map.of(
            "sessionId", newCart.getSessionId(),
            "message", "New cart created"
        ));
    }
    
    @PostMapping("/add-item")
    public ResponseEntity<Map<String, Object>> addItem(
            @RequestParam String sessionId,
            @RequestBody CartItem item) {
        
        ShoppingCart cart = userCarts.get(sessionId);
        if (cart == null) {
            return ResponseEntity.badRequest()
                    .body(Map.of("error", "Cart not found"));
        }
        
        shoppingService.addProductToCart(cart, 
                item.getProductId(), 
                item.getProductName(), 
                item.getPrice());
        
        return ResponseEntity.ok(Map.of(
            "message", "Item added",
            "cartTotal", shoppingService.getCartTotal(cart),
            "itemCount", cart.getItems().size()
        ));
    }
    
    @GetMapping("/view")
    public ResponseEntity<Map<String, Object>> viewCart(
            @RequestParam String sessionId) {
        
        ShoppingCart cart = userCarts.get(sessionId);
        if (cart == null) {
            return ResponseEntity.badRequest()
                    .body(Map.of("error", "Cart not found"));
        }
        
        return ResponseEntity.ok(Map.of(
            "sessionId", sessionId,
            "items", cart.getItems(),
            "total", shoppingService.getCartTotal(cart),
            "createdAt", cart.getSessionId()
        ));
    }
}
```

### **API Usage Example:**

```bash
# 1. User A creates a cart
curl -X POST http://localhost:8080/api/cart/create
# Response: {"sessionId": "abc-123", "message": "New cart created"}

# 2. User B creates a different cart (NEW INSTANCE)
curl -X POST http://localhost:8080/api/cart/create
# Response: {"sessionId": "xyz-789", "message": "New cart created"}

# 3. User A adds items to their cart
curl -X POST http://localhost:8080/api/cart/add-item \
  -H "Content-Type: application/json" \
  -d '{"productId":"P1", "productName":"Laptop", "price":999.99, "quantity":1}' \
  -G -d "sessionId=abc-123"

# 4. User B adds different items to their own cart
curl -X POST http://localhost:8080/api/cart/add-item \
  -H "Content-Type: application/json" \
  -d '{"productId":"P2", "productName":"Mouse", "price":29.99, "quantity":2}' \
  -G -d "sessionId=xyz-789"
```

## **Why Prototype Scope Here?**

|Aspect|Explanation|
|---|---|
|**Multiple Instances**|Each user session needs an independent cart instance|
|**Isolation**|User A's cart modifications don't affect User B's cart|
|**Memory Efficiency**|Carts are garbage collected when sessions end|
|**State Management**|Each cart maintains its own items list independently|
|**Thread Safety**|ConcurrentHashMap ensures multiple concurrent users work safely|

## **Key Benefits:**

✅ **No data leakage** between users ✅ **True independence** - changes in one cart don't affect others ✅ **Realistic session handling** - mimics real e-commerce behavior ✅ **Scalable** - works with thousands of concurrent users

This is the **real-world pattern** used in production applications like Amazon, Flipkart, and Shopify!