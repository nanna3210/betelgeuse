---
notion_page_id: 3f5db6aa-17a8-815f-b18d-fe30d873c9fd
---
Perfect 👍 Let’s design a **Spring Boot microservice** that automatically adjusts product discounts based on expiry.

---

# 🏗 Expiry-based Dynamic Discount System in Spring Boot

## 1. Entity

```java
import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDate;

@Entity
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Product {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name;

    private double basePrice;

    private double currentPrice;

    private double discountPercentage;

    private LocalDate expiryDate;

    private int shelfLifeDays; // Total shelf life (used in formula-based discount)
}
```

---

## 2. Repository

```java
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDate;
import java.util.List;

public interface ProductRepository extends JpaRepository<Product, Long> {
    List<Product> findByExpiryDateAfter(LocalDate today);
}
```

---

## 3. Discount Service

```java
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.List;

@Service
public class DiscountService {

    private final ProductRepository productRepository;

    public DiscountService(ProductRepository productRepository) {
        this.productRepository = productRepository;
    }

    @Transactional
    public void applyExpiryBasedDiscounts() {
        LocalDate today = LocalDate.now();
        List<Product> products = productRepository.findByExpiryDateAfter(today);

        for (Product product : products) {
            long daysLeft = ChronoUnit.DAYS.between(today, product.getExpiryDate());

            double discount = calculateDiscount(daysLeft, product.getShelfLifeDays());

            product.setDiscountPercentage(discount);
            product.setCurrentPrice(product.getBasePrice() * (1 - discount / 100));

            productRepository.save(product);
        }
    }

    private double calculateDiscount(long daysLeft, int shelfLifeDays) {
        // Example: Formula-based approach
        if (daysLeft <= 0) {
            return 100; // expired → unsellable
        }

        double expiryFactor = 1 - ((double) daysLeft / shelfLifeDays);
        double discount = expiryFactor * 100;

        // Cap discount (e.g., 70%)
        return Math.min(discount, 70);
    }
}
```

---

## 4. Scheduled Task

```java
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
public class DiscountScheduler {

    private final DiscountService discountService;

    public DiscountScheduler(DiscountService discountService) {
        this.discountService = discountService;
    }

    // Run every midnight
    @Scheduled(cron = "0 0 0 * * *")
    public void updateDiscounts() {
        discountService.applyExpiryBasedDiscounts();
    }
}
```

---

## 5. Configuration

Enable scheduling in your Spring Boot main class:

```java
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
public class DiscountApplication {
    public static void main(String[] args) {
        SpringApplication.run(DiscountApplication.class, args);
    }
}
```

---

## 6. Example Flow

- Product "Milk"
    
    - Base Price = ₹50
        
    - Expiry Date = 5 days left
        
    - Shelf Life = 10 days
        

➡ Discount = `(1 - 5/10) × 100 = 50%`  
➡ Current Price = ₹25

Tomorrow → 4 days left → 60% discount → Price ₹20

---

This gives you a **fully working backend service**:

- Runs daily
    
- Checks products & expiry
    
- Updates discount & price automatically
    

---

👉 Do you want me to also show you how to expose a **REST API** so that your frontend (Angular) can fetch the dynamically discounted products?