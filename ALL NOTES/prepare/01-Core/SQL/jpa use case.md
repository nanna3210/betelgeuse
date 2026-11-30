---
notion_page_id: 3f5db6aa-17a8-81fb-8566-e2e354ba076a
---
Love this topic — **real-world JPA is all about complex queries** 💪  
Let’s build a **Spring Boot + JPA example** using a **multi-table join + aggregation + DTO projection**.

We’ll use your familiar **Orders + Customers + OrderDetails + Products** style domain.

---

## 🧱 Scenario

We want a report:

> 📊 **Customer Order Summary**

- Customer Name
    
- Total Orders
    
- Total Amount Spent
    
- Last Order Date
    

This requires:

- JOINs
    
- GROUP BY
    
- SUM aggregation
    
- COUNT
    
- MAX date
    
- DTO projection
    

---

## 🧩 Entities (Simplified)

### 🧍 Customer

```java
@Entity
public class Customer {
    @Id
    private Long id;
    private String company;

    @OneToMany(mappedBy = "customer")
    private List<Order> orders;
}
```

### 📦 Order

```java
@Entity
@Table(name = "orders")
public class Order {
    @Id
    private Long id;

    private LocalDateTime orderDate;

    @ManyToOne
    @JoinColumn(name = "customer_id")
    private Customer customer;

    @OneToMany(mappedBy = "order")
    private List<OrderDetail> orderDetails;
}
```

### 🧾 OrderDetail

```java
@Entity
public class OrderDetail {
    @Id
    private Long id;

    private BigDecimal unitPrice;
    private BigDecimal quantity;
    private BigDecimal discount;

    @ManyToOne
    @JoinColumn(name = "order_id")
    private Order order;
}
```

---

## 📦 DTO Projection (Important for complex queries)

```java
public class CustomerOrderSummaryDTO {

    private String customerName;
    private Long totalOrders;
    private BigDecimal totalSpent;
    private LocalDateTime lastOrderDate;

    public CustomerOrderSummaryDTO(String customerName, Long totalOrders,
                                   BigDecimal totalSpent, LocalDateTime lastOrderDate) {
        this.customerName = customerName;
        this.totalOrders = totalOrders;
        this.totalSpent = totalSpent;
        this.lastOrderDate = lastOrderDate;
    }
}
```

---

## 🧠 Complex JPQL Query

```java
@Repository
public interface OrderRepository extends JpaRepository<Order, Long> {

    @Query("""
        SELECT new com.example.dto.CustomerOrderSummaryDTO(
            c.company,
            COUNT(DISTINCT o.id),
            SUM(od.unitPrice * od.quantity * (1 - od.discount)),
            MAX(o.orderDate)
        )
        FROM Order o
        JOIN o.customer c
        JOIN o.orderDetails od
        GROUP BY c.company
        ORDER BY totalSpent DESC
    """)
    List<CustomerOrderSummaryDTO> getCustomerOrderSummary();
}
```

---

## 🔍 What Makes This Complex?

|Feature|Used|
|---|---|
|Multiple JOINs|`Order → Customer → OrderDetail`|
|Aggregation|`SUM`, `COUNT`, `MAX`|
|Expression math|price × qty × discount|
|DTO projection|`new com.example.dto...`|
|GROUP BY|customer|
|Sorting|by total spent|

---

## 🚀 Service Layer

```java
@Service
@RequiredArgsConstructor
public class ReportService {

    private final OrderRepository orderRepository;

    public List<CustomerOrderSummaryDTO> fetchCustomerSummary() {
        return orderRepository.getCustomerOrderSummary();
    }
}
```

---

## 🌐 Controller

```java
@RestController
@RequestMapping("/reports")
@RequiredArgsConstructor
public class ReportController {

    private final ReportService reportService;

    @GetMapping("/customer-summary")
    public List<CustomerOrderSummaryDTO> getSummary() {
        return reportService.fetchCustomerSummary();
    }
}
```

---

## 🧾 Example JSON Output

```json
[
  {
    "customerName": "Alpha Corp",
    "totalOrders": 12,
    "totalSpent": 14500.75,
    "lastOrderDate": "2024-12-10T14:32:00"
  }
]
```

---

## 🏆 Why This Is Interview-Level JPA

✔ Aggregation with math  
✔ DTO projection  
✔ Multi-table joins  
✔ Grouping  
✔ Sorting  
✔ Business report style

---

If you want next-level, I can show:  
🔹 Native SQL version  
🔹 Criteria API version  
🔹 Specification + dynamic filters  
🔹 Pagination on aggregated results