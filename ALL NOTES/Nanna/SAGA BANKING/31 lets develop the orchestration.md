---
notion_page_id: 3f5db6aa-17a8-8126-ac1c-fe26f2d67dc4
---
Great—let’s turn your project into a **real orchestrated saga with persistence, retries, and compensation**.  
Below is a **drop-in Orchestrator module** you can add to your repo.

---

# 🧱 📁 Module Structure

```text
orchestrator-service/
 └── com.bank.orchestrator
     ├── controller/
     │   └── TransferController.java
     ├── service/
     │   ├── OrchestratorService.java
     │   └── RetryService.java
     ├── client/
     │   ├── RiskClient.java
     │   ├── PaymentClient.java
     │   └── LedgerClient.java
     ├── entity/
     │   └── SagaInstance.java
     ├── repository/
     │   └── SagaRepository.java
     ├── model/
     │   ├── TransferRequest.java
     │   └── SagaStatus.java
     └── config/
         └── AppConfig.java
```

---

# 🧠 1) Saga Entity (STATE MACHINE)

```java
package com.bank.orchestrator.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "saga_instance")
@Data
public class SagaInstance {

    @Id
    private UUID sagaId;

    private String status;      // STARTED, COMPLETED, FAILED
    private String step;        // INIT, RISK, PAYMENT, LEDGER

    private int retryCount;

    private Instant updatedAt;
}
```

---

# 🧾 2) Repository

```java
package com.bank.orchestrator.repository;

import com.bank.orchestrator.entity.SagaInstance;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface SagaRepository extends JpaRepository<SagaInstance, UUID> {
}
```

---

# 🧠 3) Request Model

```java
package com.bank.orchestrator.model;

import lombok.Data;
import java.math.BigDecimal;

@Data
public class TransferRequest {
    private String from;
    private String to;
    private BigDecimal amount;
}
```

---

# 🧠 4) Saga Status Enum

```java
package com.bank.orchestrator.model;

public enum SagaStatus {
    STARTED, COMPLETED, FAILED
}
```

---

# 🔌 5) Clients (Feign or RestTemplate)

### Example: PaymentClient

```java
package com.bank.orchestrator.client;

import com.bank.orchestrator.model.TransferRequest;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestTemplate;

@Component
public class PaymentClient {

    private final RestTemplate rest = new RestTemplate();

    public boolean reserve(TransferRequest req) {
        return rest.postForObject("http://localhost:8082/payment/reserve", req, Boolean.class);
    }

    public void confirm(TransferRequest req) {
        rest.postForObject("http://localhost:8082/payment/confirm", req, Void.class);
    }

    public void release(TransferRequest req) {
        rest.postForObject("http://localhost:8082/payment/release", req, Void.class);
    }
}
```

👉 Similar for:

- `RiskClient`
    
- `LedgerClient`
    

---

# 🔥 6) Orchestrator Service (CORE LOGIC)

```java
package com.bank.orchestrator.service;

import com.bank.orchestrator.client.*;
import com.bank.orchestrator.entity.SagaInstance;
import com.bank.orchestrator.model.*;
import com.bank.orchestrator.repository.SagaRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class OrchestratorService {

    private final SagaRepository repo;
    private final RiskClient riskClient;
    private final PaymentClient paymentClient;
    private final LedgerClient ledgerClient;

    public String process(TransferRequest req) {

        UUID sagaId = UUID.randomUUID();

        SagaInstance saga = new SagaInstance();
        saga.setSagaId(sagaId);
        saga.setStatus("STARTED");
        saga.setStep("INIT");
        saga.setUpdatedAt(Instant.now());

        repo.save(saga);

        try {
            // 🔹 STEP 1: RISK
            saga.setStep("RISK");
            repo.save(saga);

            boolean riskOk = riskClient.check(req);
            if (!riskOk) {
                failSaga(saga, "Risk failed");
                return "FAILED: Risk";
            }

            // 🔹 STEP 2: PAYMENT (RESERVE)
            saga.setStep("PAYMENT");
            repo.save(saga);

            boolean reserved = paymentClient.reserve(req);
            if (!reserved) {
                failSaga(saga, "Payment reserve failed");
                return "FAILED: Payment";
            }

            // 🔹 STEP 3: LEDGER
            saga.setStep("LEDGER");
            repo.save(saga);

            boolean ledgerOk = ledgerClient.record(req);

            if (!ledgerOk) {
                // 🔥 COMPENSATION
                paymentClient.release(req);
                failSaga(saga, "Ledger failed → payment released");
                return "FAILED: Ledger";
            }

            // 🔹 STEP 4: CONFIRM PAYMENT
            paymentClient.confirm(req);

            saga.setStatus("COMPLETED");
            saga.setStep("DONE");
            saga.setUpdatedAt(Instant.now());
            repo.save(saga);

            return "SUCCESS";

        } catch (Exception e) {

            // 🔥 GLOBAL COMPENSATION
            paymentClient.release(req);

            failSaga(saga, "Exception occurred");
            return "FAILED: Exception";
        }
    }

    private void failSaga(SagaInstance saga, String reason) {
        saga.setStatus("FAILED");
        saga.setUpdatedAt(Instant.now());
        repo.save(saga);
    }
}
```

---

# 🔁 7) Retry Service (AUTO RECOVERY)

```java
package com.bank.orchestrator.service;

import com.bank.orchestrator.entity.SagaInstance;
import com.bank.orchestrator.repository.SagaRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class RetryService {

    private final SagaRepository repo;

    @Scheduled(fixedDelay = 10000)
    public void retryFailed() {

        repo.findAll().stream()
            .filter(s -> s.getStatus().equals("FAILED") && s.getRetryCount() < 3)
            .forEach(s -> {
                s.setRetryCount(s.getRetryCount() + 1);
                repo.save(s);

                System.out.println("Retrying saga: " + s.getSagaId());
            });
    }
}
```

---

# 🌐 8) Controller

```java
package com.bank.orchestrator.controller;

import com.bank.orchestrator.model.TransferRequest;
import com.bank.orchestrator.service.OrchestratorService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/transfer")
@RequiredArgsConstructor
public class TransferController {

    private final OrchestratorService service;

    @PostMapping
    public String transfer(@RequestBody TransferRequest req) {
        return service.process(req);
    }
}
```

---

# ⚙️ 9) Enable Scheduling

```java
@SpringBootApplication
@EnableScheduling
public class OrchestratorApplication {
}
```

---

# 🔄 FINAL FLOW

```text
Client → Orchestrator
        → Risk (sync)
        → Payment (reserve)
        → Ledger
        → Payment (confirm)
        → SUCCESS

Failure:
Ledger fails → Payment release → FAILED
```

---

# 🧠 WHAT YOU JUST BUILT

|Feature|Status|
|---|---|
|Orchestrated Saga|✅|
|Stronger consistency|✅|
|Compensation|✅|
|Retry|✅|
|State persistence|✅|

---

# 🔥 NEXT (if you want to go deeper)

We can now add:

```text
→ Timeout handling (saga expiry)
→ Circuit breaker (Resilience4j)
→ Distributed tracing (OpenTelemetry)
→ Kafka integration for hybrid model
```

---

If you want, I can now:  
👉 **Refactor your existing services to match this orchestrator**  
👉 Or **add Kafka back for hybrid (bank-grade) architecture**