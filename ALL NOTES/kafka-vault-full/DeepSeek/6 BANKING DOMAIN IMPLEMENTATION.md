# 📚 **MODULE 6: BANKING DOMAIN IMPLEMENTATION**

---

## 🎯 **Module 6 Learning Objectives**

By the end of this module, you'll understand:
- Real-world banking use cases with Kafka
- Complete transaction processing pipeline
- Fraud detection system implementation
- Account balance updates with eventual consistency
- Notification service architecture
- Audit and compliance logging
- Event sourcing patterns in banking
- **Complete end-to-end banking system**

---

## 🏦 **6.1 BANKING DOMAIN OVERVIEW**

### Banking System Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                        BANKING MICROSERVICES ARCHITECTURE                  │
│                                                                             │
│  ┌───────────────────────────────────────────────────────────────────────┐ │
│  │                     API GATEWAY / REST CONTROLLERS                    │ │
│  └───────────────────────────────────────────────────────────────────────┘ │
│                                    │                                        │
│                                    ▼                                        │
│  ┌───────────────────────────────────────────────────────────────────────┐ │
│  │                         KAFKA EVENT BUS                              │ │
│  │                                                                       │ │
│  │  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐  │ │
│  │  │ transactions     │  │   accounts       │  │   fraud          │  │ │
│  │  │ .transfers       │  │   .created       │  │   .suspected     │  │ │
│  │  │ .deposits        │  │   .updated       │  │   .confirmed     │  │ │
│  │  │ .withdrawals     │  │   .closed        │  │   .cleared       │  │ │
│  │  └──────────────────┘  └──────────────────┘  └──────────────────┘  │ │
│  │                                                                       │ │
│  │  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐  │ │
│  │  │   notifications  │  │      audit       │  │   reporting      │  │ │
│  │  │   .email         │  │   .transactions  │  │   .daily         │  │ │
│  │  │   .sms           │  │   .logins        │  │   .monthly       │  │ │
│  │  │   .push          │  │   .profile       │  │   .analytics     │  │ │
│  │  └──────────────────┘  └──────────────────┘  └──────────────────┘  │ │
│  └───────────────────────────────────────────────────────────────────────┘ │
│                                    │                                        │
│         ┌──────────────────────────┼──────────────────────────┐            │
│         ▼                          ▼                          ▼            │
│  ┌──────────────┐          ┌──────────────┐          ┌──────────────┐    │
│  │ Transaction  │          │   Account    │          │    Fraud     │    │
│  │   Service    │          │   Service    │          │   Service    │    │
│  └──────────────┘          └──────────────┘          └──────────────┘    │
│         │                          │                          │            │
│         ▼                          ▼                          ▼            │
│  ┌──────────────┐          ┌──────────────┐          ┌──────────────┐    │
│  │ Notification │          │    Audit     │          │  Reporting   │    │
│  │   Service    │          │   Service    │          │   Service    │    │
│  └──────────────┘          └──────────────┘          └──────────────┘    │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Banking Event Flow

```
Customer Initiates Transfer
         │
         ▼
┌─────────────────────────────────────────────────────────────────────────┐
│ 1. TRANSACTION SERVICE                                                 │
│    - Validate transaction                                              │
│    - Check limits                                                      │
│    - Publish: TransactionInitiatedEvent                                │
└─────────────────────────────────────────────────────────────────────────┘
         │
         ▼
┌─────────────────────────────────────────────────────────────────────────┐
│ 2. KAFKA TOPIC: transactions.transfers                                │
│    - Partitioned by customerId                                         │
│    - Retained for 7 years                                              │
│    - Replication factor: 3                                             │
└─────────────────────────────────────────────────────────────────────────┘
         │
         ├──────────────────┬──────────────────┬──────────────────┐
         ▼                  ▼                  ▼                  ▼
┌──────────────┐   ┌──────────────┐   ┌──────────────┐   ┌──────────────┐
│   Account    │   │    Fraud     │   │ Notification │   │    Audit     │
│   Service    │   │   Service    │   │   Service    │   │   Service    │
│              │   │              │   │              │   │              │
│ Update       │   │ Detect       │   │ Send Email/  │   │ Log Event    │
│ Balances     │   │ Suspicious   │   │ SMS          │   │ Immutable    │
│              │   │ Patterns     │   │              │   │ Record       │
└──────────────┘   └──────────────┘   └──────────────┘   └──────────────┘
         │                  │                  │                  │
         └──────────────────┴──────────────────┴──────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│ 3. COMPENSATING TRANSACTIONS (If needed)                               │
│    - Fraud detected → Reverse transaction                              │
│    - Insufficient funds → Rollback                                     │
│    - Network error → Retry/Schedule                                    │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📊 **6.2 EVENT MODELS & SCHEMAS**

### Transaction Event Model

```java
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@JsonIgnoreProperties(ignoreUnknown = true)
public class TransactionEvent implements Serializable {
    
    private static final long serialVersionUID = 1L;
    
    // ========== CORE FIELDS ==========
    @NotNull
    private String transactionId;
    
    @NotNull
    private String customerId;
    
    @NotNull
    private String accountId;
    
    @NotNull
    private TransactionType type;
    
    @NotNull
    @DecimalMin("0.01")
    private BigDecimal amount;
    
    @NotNull
    private String currency;
    
    @NotNull
    private String fromAccount;
    
    @NotNull
    private String toAccount;
    
    @NotNull
    private Instant timestamp;
    
    // ========== ENRICHMENT FIELDS ==========
    private String description;
    private String reference;
    private String category;
    private String merchant;
    private String location;
    private String ipAddress;
    private String deviceId;
    private String sessionId;
    
    // ========== STATUS & METADATA ==========
    private TransactionStatus status;
    private TransactionSource source;
    private String sourceSystem;
    private String correlationId;
    private String traceId;
    
    // ========== CUSTOMER CONTEXT ==========
    private CustomerTier customerTier;
    private String customerType;
    private String region;
    private String branchCode;
    
    // ========== RISK & COMPLIANCE ==========
    private RiskScore riskScore;
    private String complianceFlag;
    private List<String> tags;
    private Map<String, Object> metadata;
    
    // ========== VERSIONING ==========
    private String schemaVersion;
    private Integer eventVersion;
    
    // ========== ENUMS ==========
    public enum TransactionType {
        TRANSFER, DEPOSIT, WITHDRAWAL, PAYMENT, 
        FOREIGN_EXCHANGE, INTRABANK, INTERBANK
    }
    
    public enum TransactionStatus {
        PENDING, PROCESSING, COMPLETED, FAILED, 
        REVERSED, CANCELLED, SUSPENDED
    }
    
    public enum TransactionSource {
        MOBILE_APP, WEB, ATM, BRANCH, API, 
        POS, SCHEDULED, EXTERNAL
    }
    
    public enum CustomerTier {
        STANDARD, PREMIUM, GOLD, PLATINUM, CORPORATE
    }
    
    public enum RiskScore {
        LOW(1), MEDIUM(2), HIGH(3), CRITICAL(4);
        
        private final int value;
        RiskScore(int value) { this.value = value; }
        public int getValue() { return value; }
    }
}
```

### Account Event Model

```java
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AccountEvent implements Serializable {
    
    private static final long serialVersionUID = 1L;
    
    // ========== ACCOUNT INFORMATION ==========
    @NotNull
    private String accountId;
    
    @NotNull
    private String customerId;
    
    @NotNull
    private AccountType type;
    
    @NotNull
    private String accountNumber;
    
    @NotNull
    private String currency;
    
    @NotNull
    private BigDecimal balance;
    
    @NotNull
    private BigDecimal availableBalance;
    
    @NotNull
    private AccountStatus status;
    
    // ========== ACCOUNT DETAILS ==========
    private String accountName;
    private String branchCode;
    private String swiftCode;
    private String iban;
    private LocalDate openingDate;
    private LocalDate closingDate;
    
    // ========== LIMITS ==========
    private BigDecimal dailyLimit;
    private BigDecimal monthlyLimit;
    private BigDecimal transactionLimit;
    private BigDecimal overdraftLimit;
    
    // ========== METADATA ==========
    private List<String> authorizedSignatories;
    private Map<String, Object> attributes;
    private Instant timestamp;
    private String eventType;
    
    // ========== ENUMS ==========
    public enum AccountType {
        SAVINGS, CURRENT, FIXED_DEPOSIT, 
        MONEY_MARKET, INVESTMENT, LOAN
    }
    
    public enum AccountStatus {
        ACTIVE, INACTIVE, FROZEN, CLOSED, 
        DORMANT, BLOCKED, IN_REVIEW
    }
}
```

### Fraud Event Model

```java
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class FraudEvent implements Serializable {
    
    private static final long serialVersionUID = 1L;
    
    // ========== FRAUD DETECTION ==========
    @NotNull
    private String fraudId;
    
    @NotNull
    private String transactionId;
    
    @NotNull
    private String customerId;
    
    @NotNull
    private String accountId;
    
    @NotNull
    private FraudType type;
    
    @NotNull
    private FraudStatus status;
    
    @NotNull
    private RiskScore riskScore;
    
    // ========== FRAUD DETAILS ==========
    private String description;
    private String ruleId;
    private String ruleName;
    private String category;
    private List<String> indicators;
    private String source;
    
    // ========== TRANSACTION CONTEXT ==========
    private BigDecimal amount;
    private String currency;
    private String location;
    private String deviceId;
    private String ipAddress;
    private String userAgent;
    
    // ========== ACTIONS ==========
    private String actionTaken;
    private String actionBy;
    private String actionReason;
    private Instant actionTimestamp;
    
    // ========== TIMESTAMPS ==========
    @NotNull
    private Instant detectionTime;
    private Instant resolutionTime;
    private Instant timestamp;
    
    // ========== ENUMS ==========
    public enum FraudType {
        UNAUTHORIZED_ACCESS, PHISHING, CARD_FRAUD, 
        ACCOUNT_TAKEOVER, MONEY_LAUNDERING, TERRORIST_FINANCING,
        UNUSUAL_PATTERN, LOCATION_ANOMALY, HIGH_VOLUME
    }
    
    public enum FraudStatus {
        DETECTED, INVESTIGATING, CONFIRMED, 
        FALSE_POSITIVE, RESOLVED, ESCALATED
    }
}
```

### Notification Event Model

```java
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class NotificationEvent implements Serializable {
    
    private static final long serialVersionUID = 1L;
    
    // ========== NOTIFICATION INFORMATION ==========
    @NotNull
    private String notificationId;
    
    @NotNull
    private String customerId;
    
    @NotNull
    private String transactionId;
    
    @NotNull
    private NotificationType type;
    
    @NotNull
    private NotificationChannel channel;
    
    @NotNull
    private NotificationStatus status;
    
    // ========== CONTENT ==========
    private String subject;
    private String body;
    private String template;
    private Map<String, Object> templateData;
    private List<String> attachments;
    
    // ========== RECIPIENTS ==========
    private String email;
    private String phoneNumber;
    private String deviceId;
    private String pushToken;
    
    // ========== TIMESTAMPS ==========
    private Instant sentTimestamp;
    private Instant deliveredTimestamp;
    private Instant readTimestamp;
    private Instant timestamp;
    
    // ========== METADATA ==========
    private String correlationId;
    private String source;
    private Integer retryCount;
    private String errorMessage;
    
    // ========== ENUMS ==========
    public enum NotificationType {
        TRANSACTION_ALERT, FRAUD_ALERT, ACCOUNT_UPDATE,
        PROMOTIONAL, SECURITY_ALERT, SYSTEM_NOTIFICATION,
        OTP, PASSWORD_RESET, REGISTRATION
    }
    
    public enum NotificationChannel {
        EMAIL, SMS, PUSH_NOTIFICATION, WHATSAPP, 
        IN_APP, WEBHOOK
    }
    
    public enum NotificationStatus {
        PENDING, SENT, DELIVERED, READ, 
        FAILED, CANCELLED, RETRY
    }
}
```

---

## 🏦 **6.3 TRANSACTION PROCESSING PIPELINE**

### Complete Transaction Service

```java
@Service
@Slf4j
@Transactional
public class TransactionProcessingService {
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    @Autowired
    private AccountService accountService;
    
    @Autowired
    private FraudDetectionService fraudService;
    
    @Autowired
    private NotificationService notificationService;
    
    @Autowired
    private AuditService auditService;
    
    @Autowired
    private TransactionRepository transactionRepository;
    
    @Autowired
    private ObjectMapper objectMapper;
    
    @Value("${kafka.topics.transaction}")
    private String transactionTopic;
    
    @Value("${kafka.topics.fraud}")
    private String fraudTopic;
    
    @Value("${kafka.topics.notification}")
    private String notificationTopic;
    
    // ========== INITIATE TRANSACTION ==========
    
    public TransactionResult initiateTransaction(TransactionRequest request) {
        // 1. Generate transaction ID
        String transactionId = generateTransactionId();
        
        // 2. Create transaction event
        TransactionEvent event = TransactionEvent.builder()
            .transactionId(transactionId)
            .customerId(request.getCustomerId())
            .accountId(request.getAccountId())
            .type(TransactionType.TRANSFER)
            .amount(request.getAmount())
            .currency(request.getCurrency())
            .fromAccount(request.getFromAccount())
            .toAccount(request.getToAccount())
            .timestamp(Instant.now())
            .source(request.getSource())
            .customerTier(getCustomerTier(request.getCustomerId()))
            .region(getCustomerRegion(request.getCustomerId()))
            .ipAddress(request.getIpAddress())
            .deviceId(request.getDeviceId())
            .status(TransactionStatus.PENDING)
            .schemaVersion("1.0")
            .eventVersion(1)
            .build();
        
        // 3. Validate transaction
        validateTransaction(event);
        
        // 4. Publish to Kafka
        publishTransaction(event);
        
        // 5. Store in local database (for audit)
        TransactionRecord record = TransactionRecord.builder()
            .transactionId(transactionId)
            .customerId(request.getCustomerId())
            .amount(request.getAmount())
            .status("PENDING")
            .createdAt(Instant.now())
            .payload(objectMapper.writeValueAsString(event))
            .build();
        transactionRepository.save(record);
        
        log.info("Transaction initiated: {}", transactionId);
        
        return TransactionResult.builder()
            .transactionId(transactionId)
            .status("PENDING")
            .message("Transaction initiated successfully")
            .timestamp(Instant.now())
            .build();
    }
    
    // ========== PUBLISH TRANSACTION ==========
    
    private void publishTransaction(TransactionEvent event) {
        try {
            // 1. Create producer record
            ProducerRecord<String, Object> record = new ProducerRecord<>(
                transactionTopic,
                event.getCustomerId(), // Partition key for ordering
                event
            );
            
            // 2. Add headers
            record.headers()
                .add("event-type", "TRANSACTION".getBytes())
                .add("version", "1.0".getBytes())
                .add("transactionId", event.getTransactionId().getBytes())
                .add("timestamp", Instant.now().toString().getBytes())
                .add("source", "transaction-service".getBytes());
            
            // 3. Send asynchronously
            kafkaTemplate.send(record)
                .addCallback(
                    result -> {
                        log.info("Transaction published: {}", 
                                 event.getTransactionId());
                        // Update local DB status
                        updateTransactionStatus(event.getTransactionId(), 
                                               "PUBLISHED");
                    },
                    failure -> {
                        log.error("Failed to publish transaction: {}", 
                                  event.getTransactionId(), failure);
                        // Handle failure (retry or DLQ)
                        handlePublishFailure(event, failure);
                    }
                );
                
        } catch (Exception e) {
            log.error("Error publishing transaction", e);
            throw new TransactionException("Failed to publish transaction", e);
        }
    }
    
    // ========== PROCESS TRANSACTION (CONSUMER) ==========
    
    @KafkaListener(
        topics = "${kafka.topics.transaction}",
        groupId = "transaction-processor",
        containerFactory = "kafkaListenerContainerFactory"
    )
    public void processTransaction(
            @Payload TransactionEvent event,
            Acknowledgment acknowledgment) {
        
        log.info("Processing transaction: {}", event.getTransactionId());
        
        try {
            // 1. Validate again (idempotency check)
            if (isAlreadyProcessed(event.getTransactionId())) {
                log.warn("Transaction already processed: {}", 
                         event.getTransactionId());
                acknowledgment.acknowledge();
                return;
            }
            
            // 2. Check account balance
            BalanceCheckResult balanceCheck = accountService
                .checkBalance(event.getFromAccount(), event.getAmount());
            
            if (!balanceCheck.isSufficient()) {
                // 3. Insufficient funds - Fail transaction
                handleInsufficientFunds(event);
                acknowledgment.acknowledge();
                return;
            }
            
            // 4. Reserve funds
            accountService.reserveFunds(event.getFromAccount(), 
                                       event.getAmount());
            
            // 5. Check fraud (sync call - fast path)
            FraudCheckResult fraudCheck = fraudService
                .quickCheck(event);
            
            if (fraudCheck.isSuspicious()) {
                // 6. Flag for deep fraud analysis
                handleSuspiciousTransaction(event, fraudCheck);
                acknowledgment.acknowledge();
                return;
            }
            
            // 7. Process transaction (debit/credit)
            TransactionResult result = executeTransaction(event);
            
            // 8. Update transaction status
            event.setStatus(TransactionStatus.COMPLETED);
            
            // 9. Publish completion event
            publishCompletionEvent(event, result);
            
            // 10. Commit offset
            acknowledgment.acknowledge();
            
            // 11. Send notification
            sendTransactionNotification(event, result);
            
            log.info("Transaction processed successfully: {}", 
                     event.getTransactionId());
                     
        } catch (Exception e) {
            log.error("Failed to process transaction: {}", 
                      event.getTransactionId(), e);
            handleProcessingError(event, e, acknowledgment);
        }
    }
    
    // ========== EXECUTE TRANSACTION ==========
    
    private TransactionResult executeTransaction(TransactionEvent event) {
        // 1. Debit from account
        accountService.debitAccount(
            event.getFromAccount(),
            event.getAmount(),
            event.getTransactionId()
        );
        
        // 2. Credit to account
        accountService.creditAccount(
            event.getToAccount(),
            event.getAmount(),
            event.getTransactionId()
        );
        
        // 3. Release reservation
        accountService.releaseReservation(
            event.getFromAccount(),
            event.getTransactionId()
        );
        
        // 4. Create transaction record
        TransactionResult result = TransactionResult.builder()
            .transactionId(event.getTransactionId())
            .status("COMPLETED")
            .fromAccountBalance(getBalance(event.getFromAccount()))
            .toAccountBalance(getBalance(event.getToAccount()))
            .timestamp(Instant.now())
            .build();
        
        // 5. Store in database
        storeCompletedTransaction(event, result);
        
        return result;
    }
    
    // ========== ERROR HANDLING ==========
    
    private void handleInsufficientFunds(TransactionEvent event) {
        log.warn("Insufficient funds: {}", event.getTransactionId());
        
        // 1. Update event status
        event.setStatus(TransactionStatus.FAILED);
        
        // 2. Publish failure event
        publishTransactionFailure(event, "INSUFFICIENT_FUNDS");
        
        // 3. Send notification
        notificationService.sendInsufficientFundsNotification(event);
        
        // 4. Update local DB
        updateTransactionStatus(event.getTransactionId(), "FAILED");
    }
    
    private void handleSuspiciousTransaction(TransactionEvent event, 
                                            FraudCheckResult fraudCheck) {
        log.warn("Suspicious transaction: {}", event.getTransactionId());
        
        // 1. Update event status
        event.setStatus(TransactionStatus.SUSPENDED);
        event.setRiskScore(RiskScore.HIGH);
        
        // 2. Publish fraud event
        FraudEvent fraudEvent = createFraudEvent(event, fraudCheck);
        publishFraudEvent(fraudEvent);
        
        // 3. Send notification
        notificationService.sendFraudAlertNotification(event);
        
        // 4. Update local DB
        updateTransactionStatus(event.getTransactionId(), "SUSPENDED");
    }
    
    private void handleProcessingError(TransactionEvent event, 
                                      Exception e,
                                      Acknowledgment acknowledgment) {
        
        if (isRetryable(e)) {
            // Retryable error - Don't commit
            log.warn("Retryable error, will retry: {}", 
                     event.getTransactionId(), e);
            throw new RuntimeException(e);
        } else {
            // Non-retryable error - Send to DLQ
            event.setStatus(TransactionStatus.FAILED);
            sendToDeadLetterQueue(event, e);
            acknowledgment.acknowledge();
            
            // Critical alert
            alertService.alertTransactionError(event, e);
        }
    }
}
```

---

## 🔍 **6.4 FRAUD DETECTION SYSTEM**

### Complete Fraud Detection Service

```java
@Service
@Slf4j
public class FraudDetectionService {
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    @Autowired
    private FraudRuleRepository ruleRepository;
    
    @Autowired
    private FraudAlertRepository alertRepository;
    
    @Autowired
    private CustomerProfileService profileService;
    
    @Autowired
    private LocationService locationService;
    
    @Autowired
    private MachineLearningService mlService;
    
    @Value("${kafka.topics.fraud}")
    private String fraudTopic;
    
    private final Cache<String, CustomerProfile> profileCache = 
        Caffeine.newBuilder()
            .maximumSize(10000)
            .expireAfterWrite(1, TimeUnit.HOURS)
            .build();
    
    // ========== QUICK FRAUD CHECK (Sync) ==========
    
    public FraudCheckResult quickCheck(TransactionEvent event) {
        FraudCheckResult result = FraudCheckResult.builder()
            .transactionId(event.getTransactionId())
            .timestamp(Instant.now())
            .suspicious(false)
            .build();
        
        // 1. Check amount limits
        if (event.getAmount().compareTo(getDailyLimit(event.getCustomerId())) > 0) {
            result.setSuspicious(true);
            result.addIndicator("EXCEEDS_DAILY_LIMIT");
        }
        
        // 2. Check unusual location
        if (!isUsualLocation(event.getCustomerId(), event.getLocation())) {
            result.setSuspicious(true);
            result.addIndicator("UNUSUAL_LOCATION");
        }
        
        // 3. Check velocity
        if (isVelocityHigh(event.getCustomerId())) {
            result.setSuspicious(true);
            result.addIndicator("HIGH_VELOCITY");
        }
        
        // 4. Check device fingerprint
        if (!isKnownDevice(event.getCustomerId(), event.getDeviceId())) {
            result.setSuspicious(true);
            result.addIndicator("UNKNOWN_DEVICE");
        }
        
        return result;
    }
    
    // ========== DEEP FRAUD ANALYSIS (Async) ==========
    
    @KafkaListener(
        topics = "${kafka.topics.transaction}",
        groupId = "fraud-detection-processor",
        containerFactory = "kafkaListenerContainerFactory"
    )
    public void deepFraudAnalysis(
            @Payload TransactionEvent event,
            Acknowledgment acknowledgment) {
        
        log.info("Performing deep fraud analysis: {}", 
                 event.getTransactionId());
        
        try {
            // 1. Get customer profile
            CustomerProfile profile = getCustomerProfile(event.getCustomerId());
            
            // 2. Apply fraud rules
            List<FraudRule> rules = ruleRepository.findActiveRules();
            List<FraudIndicator> indicators = new ArrayList<>();
            
            for (FraudRule rule : rules) {
                if (rule.matches(event, profile)) {
                    indicators.add(rule.getIndicator());
                }
            }
            
            // 3. Machine learning prediction
            MLPrediction mlPrediction = mlService.predictFraud(event, profile);
            
            // 4. Calculate risk score
            RiskScore riskScore = calculateRiskScore(indicators, mlPrediction);
            
            // 5. If suspicious, create fraud event
            if (riskScore.getValue() >= RiskScore.HIGH.getValue()) {
                FraudEvent fraudEvent = createFraudEvent(event, 
                                                        indicators, 
                                                        mlPrediction, 
                                                        riskScore);
                publishFraudEvent(fraudEvent);
            }
            
            // 6. Update customer profile
            updateCustomerProfile(event, mlPrediction);
            
            // 7. Commit offset
            acknowledgment.acknowledge();
            
            log.info("Fraud analysis completed: {}, risk: {}", 
                     event.getTransactionId(), riskScore);
                     
        } catch (Exception e) {
            log.error("Fraud analysis failed: {}", 
                      event.getTransactionId(), e);
            // Don't commit - retry
            throw new RuntimeException(e);
        }
    }
    
    // ========== FRAUD EVENT PROCESSING ==========
    
    @KafkaListener(
        topics = "${kafka.topics.fraud}",
        groupId = "fraud-processor",
        containerFactory = "kafkaListenerContainerFactory"
    )
    public void processFraudEvent(
            @Payload FraudEvent fraudEvent,
            Acknowledgment acknowledgment) {
        
        log.info("Processing fraud event: {}", fraudEvent.getFraudId());
        
        try {
            // 1. Store fraud alert
            FraudAlert alert = FraudAlert.builder()
                .fraudId(fraudEvent.getFraudId())
                .transactionId(fraudEvent.getTransactionId())
                .customerId(fraudEvent.getCustomerId())
                .fraudType(fraudEvent.getType())
                .riskScore(fraudEvent.getRiskScore())
                .description(fraudEvent.getDescription())
                .indicators(fraudEvent.getIndicators())
                .detectionTime(fraudEvent.getDetectionTime())
                .status(FraudStatus.INVESTIGATING)
                .build();
            alertRepository.save(alert);
            
            // 2. Take immediate action if critical
            if (fraudEvent.getRiskScore() == RiskScore.CRITICAL) {
                takeImmediateAction(fraudEvent);
            }
            
            // 3. Send notification
            notificationService.sendFraudAlert(fraudEvent);
            
            // 4. Block account if necessary
            if (fraudEvent.getRiskScore().getValue() >= RiskScore.HIGH.getValue()) {
                accountService.blockAccount(fraudEvent.getAccountId(), 
                                           "FRAUD_SUSPICION");
            }
            
            // 5. Publish to audit
            auditService.logFraudEvent(fraudEvent);
            
            // 6. Commit offset
            acknowledgment.acknowledge();
            
            log.info("Fraud event processed: {}", fraudEvent.getFraudId());
            
        } catch (Exception e) {
            log.error("Fraud event processing failed", e);
            acknowledgment.acknowledge(); // Don't retry for fraud (manual review)
            alertService.alertFraudProcessingError(fraudEvent, e);
        }
    }
    
    // ========== FRAUD RULES ENGINE ==========
    
    @Component
    public static class FraudRuleEngine {
        
        @Rule
        public boolean checkUnusualAmount(TransactionEvent event, 
                                         CustomerProfile profile) {
            BigDecimal avgAmount = profile.getAverageTransactionAmount();
            BigDecimal stdDev = profile.getAmountStandardDeviation();
            
            // Flag if amount > 3 standard deviations from mean
            return event.getAmount()
                .compareTo(avgAmount.add(stdDev.multiply(BigDecimal.valueOf(3)))) > 0;
        }
        
        @Rule
        public boolean checkVelocity(TransactionEvent event,
                                    CustomerProfile profile) {
            // Check if number of transactions in last hour exceeds threshold
            int recentTxCount = getRecentTransactionCount(
                event.getCustomerId(), 
                event.getTimestamp().minus(1, ChronoUnit.HOURS)
            );
            
            int velocityLimit = profile.getVelocityLimit();
            return recentTxCount > velocityLimit;
        }
        
        @Rule
        public boolean checkLocationAnomaly(TransactionEvent event,
                                           CustomerProfile profile) {
            // Check if location is new and far from usual locations
            Set<String> usualLocations = profile.getUsualLocations();
            if (usualLocations.contains(event.getLocation())) {
                return false;
            }
            
            // Check distance from last transaction location
            String lastLocation = getLastTransactionLocation(
                event.getCustomerId()
            );
            
            if (lastLocation != null) {
                double distance = calculateDistance(
                    lastLocation, 
                    event.getLocation()
                );
                
                // Flag if distance > 500km and time < 1 hour
                if (distance > 500) {
                    Instant lastTxTime = getLastTransactionTime(
                        event.getCustomerId()
                    );
                    
                    if (Duration.between(lastTxTime, event.getTimestamp())
                                .toHours() < 1) {
                        return true;
                    }
                }
            }
            
            return false;
        }
    }
    
    // ========== FRAUD MITIGATION ==========
    
    private void takeImmediateAction(FraudEvent fraudEvent) {
        log.warn("CRITICAL FRAUD: Taking immediate action: {}", 
                 fraudEvent.getFraudId());
        
        // 1. Freeze all accounts
        accountService.freezeAllAccounts(fraudEvent.getCustomerId());
        
        // 2. Revoke all sessions
        sessionService.revokeAllSessions(fraudEvent.getCustomerId());
        
        // 3. Alert security team
        alertService.alertSecurityTeam(fraudEvent);
        
        // 4. Reverse any pending transactions
        transactionService.reversePendingTransactions(
            fraudEvent.getCustomerId()
        );
        
        // 5. Log all actions
        auditService.logSecurityAction(fraudEvent);
    }
}
```

---

## 💰 **6.5 ACCOUNT BALANCE UPDATES**

### Account Service Implementation

```java
@Service
@Slf4j
@Transactional
public class AccountService {
    
    @Autowired
    private AccountRepository accountRepository;
    
    @Autowired
    private TransactionRepository transactionRepository;
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    @Autowired
    private CacheManager cacheManager;
    
    @Value("${kafka.topics.account}")
    private String accountTopic;
    
    private final Cache<String, BigDecimal> balanceCache = 
        Caffeine.newBuilder()
            .maximumSize(50000)
            .expireAfterWrite(5, TimeUnit.MINUTES)
            .build();
    
    // ========== UPDATE BALANCE ==========
    
    @Async
    public CompletableFuture<BalanceUpdateResult> updateBalance(
            String accountId, 
            BigDecimal amount, 
            String transactionId,
            TransactionType type) {
        
        return CompletableFuture.supplyAsync(() -> {
            try {
                // 1. Get account with lock
                Account account = accountRepository
                    .findByIdWithLock(accountId)
                    .orElseThrow(() -> new AccountNotFoundException(accountId));
                
                // 2. Validate balance
                if (type == TransactionType.WITHDRAWAL || 
                    type == TransactionType.TRANSFER) {
                    if (account.getBalance().compareTo(amount) < 0) {
                        throw new InsufficientBalanceException(
                            "Insufficient balance: " + accountId
                        );
                    }
                }
                
                // 3. Update balance
                if (type == TransactionType.DEPOSIT || 
                    type == TransactionType.TRANSFER) {
                    account.setBalance(account.getBalance().add(amount));
                } else {
                    account.setBalance(account.getBalance().subtract(amount));
                }
                
                // 4. Update available balance
                account.setAvailableBalance(calculateAvailableBalance(account));
                
                // 5. Save account
                account = accountRepository.save(account);
                
                // 6. Update cache
                balanceCache.put(accountId, account.getBalance());
                
                // 7. Publish account update event
                publishAccountUpdateEvent(account, transactionId);
                
                // 8. Return result
                return BalanceUpdateResult.builder()
                    .accountId(accountId)
                    .newBalance(account.getBalance())
                    .availableBalance(account.getAvailableBalance())
                    .success(true)
                    .transactionId(transactionId)
                    .timestamp(Instant.now())
                    .build();
                    
            } catch (Exception e) {
                log.error("Balance update failed for account: {}", 
                          accountId, e);
                return BalanceUpdateResult.builder()
                    .accountId(accountId)
                    .success(false)
                    .errorMessage(e.getMessage())
                    .transactionId(transactionId)
                    .timestamp(Instant.now())
                    .build();
            }
        });
    }
    
    // ========== RESERVE FUNDS ==========
    
    @Transactional
    public void reserveFunds(String accountId, BigDecimal amount) {
        // 1. Get account
        Account account = accountRepository.findByIdWithLock(accountId)
            .orElseThrow(() -> new AccountNotFoundException(accountId));
        
        // 2. Check balance
        if (account.getAvailableBalance().compareTo(amount) < 0) {
            throw new InsufficientBalanceException(
                "Insufficient balance: " + accountId
            );
        }
        
        // 3. Reserve funds
        account.setAvailableBalance(
            account.getAvailableBalance().subtract(amount)
        );
        
        // 4. Create reservation record
        Reservation reservation = Reservation.builder()
            .accountId(accountId)
            .amount(amount)
            .status(ReservationStatus.PENDING)
            .createdAt(Instant.now())
            .build();
        reservationRepository.save(reservation);
        
        // 5. Save account
        accountRepository.save(account);
        
        log.info("Reserved {} for account {}", amount, accountId);
    }
    
    // ========== RELEASE RESERVATION ==========
    
    @Transactional
    public void releaseReservation(String accountId, String transactionId) {
        // 1. Find reservation
        Reservation reservation = reservationRepository
            .findByTransactionId(transactionId)
            .orElseThrow(() -> new ReservationNotFoundException(transactionId));
        
        if (reservation.getStatus() == ReservationStatus.RELEASED) {
            return; // Already released
        }
        
        // 2. Get account
        Account account = accountRepository.findByIdWithLock(accountId)
            .orElseThrow(() -> new AccountNotFoundException(accountId));
        
        // 3. Release funds        account.setAvailableBalance(
            account.getAvailableBalance().add(reservation.getAmount())
        );
        
        // 4. Update reservation
        reservation.setStatus(ReservationStatus.RELEASED);
        reservation.setReleasedAt(Instant.now());
        reservationRepository.save(reservation);
        
        // 5. Save account
        accountRepository.save(account);
        
        log.info("Released reservation for account {}", accountId);
    }
    
    // ========== ACCOUNT EVENT CONSUMER ==========
    
    @KafkaListener(
        topics = "${kafka.topics.transaction}",
        groupId = "account-balance-processor"
    )
    public void processTransactionForBalance(
            @Payload TransactionEvent event,
            Acknowledgment acknowledgment) {
        
        log.info("Processing balance update: {}", event.getTransactionId());
        
        try {
            // 1. Process debit
            if (event.getFromAccount() != null) {
                updateBalance(
                    event.getFromAccount(),
                    event.getAmount(),
                    event.getTransactionId(),
                    TransactionType.WITHDRAWAL
                );
            }
            
            // 2. Process credit
            if (event.getToAccount() != null) {
                updateBalance(
                    event.getToAccount(),
                    event.getAmount(),
                    event.getTransactionId(),
                    TransactionType.DEPOSIT
                );
            }
            
            // 3. Commit offset
            acknowledgment.acknowledge();
            
            log.info("Balance updated for transaction: {}", 
                     event.getTransactionId());
                     
        } catch (Exception e) {
            log.error("Balance update failed for transaction: {}", 
                      event.getTransactionId(), e);
            
            // Send to DLQ
            dlqService.sendToDLQ(event, e);
            acknowledgment.acknowledge();
        }
    }
    
    // ========== CACHE MANAGEMENT ==========
    
    public BigDecimal getCachedBalance(String accountId) {
        return balanceCache.get(accountId, key -> {
            Account account = accountRepository.findById(accountId)
                .orElseThrow(() -> new AccountNotFoundException(accountId));
            return account.getBalance();
        });
    }
    
    public void invalidateCache(String accountId) {
        balanceCache.invalidate(accountId);
    }
}
```

---

## 📧 **6.6 NOTIFICATION SERVICE**

### Complete Notification Service

```java
@Service
@Slf4j
public class NotificationService {
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    @Autowired
    private EmailService emailService;
    
    @Autowired
    private SmsService smsService;
    
    @Autowired
    private PushNotificationService pushService;
    
    @Autowired
    private CustomerPreferenceRepository preferenceRepository;
    
    @Autowired
    private TemplateEngine templateEngine;
    
    @Value("${kafka.topics.notification}")
    private String notificationTopic;
    
    // ========== SEND NOTIFICATION ==========
    
    public NotificationResult sendNotification(NotificationEvent event) {
        log.info("Sending notification: {}", event.getNotificationId());
        
        try {
            // 1. Get customer preferences
            CustomerPreferences preferences = preferenceRepository
                .findByCustomerId(event.getCustomerId())
                .orElse(CustomerPreferences.defaults());
            
            // 2. Check if customer wants this notification
            if (!shouldSendNotification(event, preferences)) {
                log.info("Customer opted out of notification: {}", 
                         event.getCustomerId());
                return NotificationResult.optedOut();
            }
            
            // 3. Choose channel
            NotificationChannel channel = determineChannel(event, preferences);
            
            // 4. Send via channel
            NotificationResult result = sendViaChannel(event, channel);
            
            // 5. Store notification record
            storeNotification(event, result);
            
            // 6. Publish result event
            publishNotificationResult(event, result);
            
            return result;
            
        } catch (Exception e) {
            log.error("Notification failed: {}", 
                      event.getNotificationId(), e);
            return NotificationResult.failed(e.getMessage());
        }
    }
    
    // ========== NOTIFICATION CONSUMER ==========
    
    @KafkaListener(
        topics = "${kafka.topics.notification}",
        groupId = "notification-processor"
    )
    public void consumeNotification(
            @Payload NotificationEvent event,
            Acknowledgment acknowledgment) {
        
        log.info("Processing notification: {}", event.getNotificationId());
        
        try {
            // 1. Send notification
            NotificationResult result = sendNotification(event);
            
            // 2. Handle retry if failed
            if (!result.isSuccess() && event.getRetryCount() < 3) {
                event.setRetryCount(event.getRetryCount() + 1);
                scheduleRetry(event);
            }
            
            // 3. Commit offset
            acknowledgment.acknowledge();
            
            log.info("Notification processed: {}", event.getNotificationId());
            
        } catch (Exception e) {
            log.error("Notification processing failed", e);
            
            // Send to DLQ after retries
            if (event.getRetryCount() >= 3) {
                dlqService.sendToDLQ(event, e);
                acknowledgment.acknowledge();
            } else {
                throw new RuntimeException(e);
            }
        }
    }
    
    // ========== CHANNEL SPECIFIC SENDERS ==========
    
    private NotificationResult sendViaChannel(NotificationEvent event,
                                             NotificationChannel channel) {
        switch (channel) {
            case EMAIL:
                return sendEmail(event);
            case SMS:
                return sendSms(event);
            case PUSH_NOTIFICATION:
                return sendPush(event);
            case WHATSAPP:
                return sendWhatsApp(event);
            case IN_APP:
                return sendInApp(event);
            default:
                return NotificationResult.failed("Unknown channel");
        }
    }
    
    private NotificationResult sendEmail(NotificationEvent event) {
        try {
            // 1. Render template
            String html = templateEngine.render(
                event.getTemplate(),
                event.getTemplateData()
            );
            
            // 2. Send email
            EmailResult result = emailService.send(
                event.getEmail(),
                event.getSubject(),
                html
            );
            
            return NotificationResult.success(NotificationChannel.EMAIL, 
                                             result.getMessageId());
                                             
        } catch (Exception e) {
            log.error("Email send failed", e);
            return NotificationResult.failed(e.getMessage());
        }
    }
    
    private NotificationResult sendSms(NotificationEvent event) {
        try {
            // 1. Render SMS template
            String text = templateEngine.renderText(
                event.getTemplate(),
                event.getTemplateData()
            );
            
            // 2. Send SMS
            SmsResult result = smsService.send(
                event.getPhoneNumber(),
                text
            );
            
            return NotificationResult.success(NotificationChannel.SMS, 
                                             result.getMessageId());
                                             
        } catch (Exception e) {
            log.error("SMS send failed", e);
            return NotificationResult.failed(e.getMessage());
        }
    }
    
    // ========== TEMPLATE MANAGEMENT ==========
    
    private String renderTemplate(String templateName, 
                                 Map<String, Object> data) {
        // Example templates
        Map<String, String> templates = Map.of(
            "transaction_alert", 
            """
            Dear ${customerName},
            
            A transaction of ${amount} ${currency} has been processed.
            
            Transaction ID: ${transactionId}
            Date: ${timestamp}
            From: ${fromAccount}
            To: ${toAccount}
            
            Thank you for banking with us.
            """,
            
            "fraud_alert",
            """
            Dear ${customerName},
            
            We have detected suspicious activity on your account.
            
            Transaction ID: ${transactionId}
            Amount: ${amount} ${currency}
            Location: ${location}
            
            Please contact us immediately if this was not you.
            """,
            
            "balance_update",
            """
            Dear ${customerName},
            
            Your account balance has been updated.
            
            Account: ${accountId}
            New Balance: ${balance} ${currency}
            
            View your account online for more details.
            """
        );
        
        // Get template
        String template = templates.getOrDefault(templateName, 
                                                templates.get("transaction_alert"));
        
        // Replace variables
        for (Map.Entry<String, Object> entry : data.entrySet()) {
            String placeholder = "${" + entry.getKey() + "}";
            template = template.replace(placeholder, 
                                       entry.getValue().toString());
        }
        
        return template;
    }
}
```

---

## 📋 **6.7 AUDIT & COMPLIANCE LOGGING**

### Complete Audit Service

```java
@Service
@Slf4j
public class AuditService {
    
    @Autowired
    private AuditRepository auditRepository;
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    @Value("${kafka.topics.audit}")
    private String auditTopic;
    
    private final String ALL_TOPICS = ".*";
    
    // ========== AUDIT EVERYTHING ==========
    
    @KafkaListener(
        topics = ALL_TOPICS,
        groupId = "audit-processor",
        containerFactory = "kafkaListenerContainerFactory"
    )
    public void auditAllEvents(
            @Payload Object event,
            @Headers Map<String, Object> headers,
            Acknowledgment acknowledgment) {
        
        try {
            // 1. Create audit record
            AuditRecord audit = AuditRecord.builder()
                .id(UUID.randomUUID().toString())
                .eventType(getEventType(event))
                .eventPayload(serializeEvent(event))
                .topic(getTopic(headers))
                .partition(getPartition(headers))
                .offset(getOffset(headers))
                .timestamp(Instant.now())
                .headers(serializeHeaders(headers))
                .build();
            
            // 2. Store in audit repository (immutable)
            auditRepository.save(audit);
            
            // 3. Publish to audit topic for downstream
            kafkaTemplate.send(auditTopic, audit);
            
            // 4. Commit offset
            acknowledgment.acknowledge();
            
            log.debug("Audited event: {}", audit.getId());
            
        } catch (Exception e) {
            log.error("Audit processing failed", e);
            // Critical - don't lose audit
            saveToFile(event, headers);
            acknowledgment.acknowledge();
        }
    }
    
    // ========== REGULATORY COMPLIANCE ==========
    
    @Component
    public class RegulatoryCompliance {
        
        @EventListener
        public void checkCompliance(TransactionEvent event) {
            // 1. Check AML (Anti-Money Laundering)
            if (isAMLSuspicious(event)) {
                generateAMLReport(event);
                notifyFinCEN(event);
            }
            
            // 2. Check KYC (Know Your Customer)
            if (isKYCViolation(event)) {
                flagKYCViolation(event);
            }
            
            // 3. Check sanctions list
            if (isSanctionedCountry(event.getLocation())) {
                blockTransaction(event);
                notifyOFAC(event);
            }
            
            // 4. Check large transactions
            if (event.getAmount().compareTo(BigDecimal.valueOf(1000000)) > 0) {
                generateLargeTransactionReport(event);
                notifyCentralBank(event);
            }
        }
        
        // ========== AML RULES ==========
        
        private boolean isAMLSuspicious(TransactionEvent event) {
            // Check for money laundering patterns
            
            // 1. Structured transactions (smurfing)
            List<TransactionEvent> recent = getRecentTransactions(
                event.getCustomerId(),
                24, // hours
                10  // limit
            );
            
            if (recent.size() >= 10) {
                BigDecimal total = recent.stream()
                    .map(TransactionEvent::getAmount)
                    .reduce(BigDecimal.ZERO, BigDecimal::add);
                
                if (total.compareTo(BigDecimal.valueOf(100000)) > 0) {
                    return true;
                }
            }
            
            // 2. Round numbers (money laundering indicator)
            if (event.getAmount().remainder(BigDecimal.ONE).compareTo(BigDecimal.ZERO) == 0) {
                return true;
            }
            
            return false;
        }
        
        // ========== AUDIT REPORTS ==========
        
        @Scheduled(cron = "0 0 2 * * ?") // 2 AM daily
        public void generateDailyAuditReport() {
            log.info("Generating daily audit report");
            
            // 1. Get all transactions from yesterday
            LocalDate yesterday = LocalDate.now().minusDays(1);
            List<AuditRecord> dailyTransactions = auditRepository
                .findByDate(yesterday);
            
            // 2. Generate report
            AuditReport report = AuditReport.builder()
                .date(yesterday)
                .totalTransactions(dailyTransactions.size())
                .totalAmount(calculateTotalAmount(dailyTransactions))
                .byType(groupByTransactionType(dailyTransactions))
                .byCustomer(groupByCustomer(dailyTransactions))
                .suspiciousTransactions(findSuspicious(dailyTransactions))
                .build();
            
            // 3. Store report
            reportRepository.save(report);
            
            // 4. Send to stakeholders
            sendAuditReport(report);
        }
        
        @Scheduled(cron = "0 0 3 1 * ?") // 3 AM on 1st of month
        public void generateMonthlyAuditReport() {
            log.info("Generating monthly audit report");
            
            // Generate comprehensive monthly report
            Month currentMonth = LocalDate.now().getMonth();
            List<AuditRecord> monthlyTransactions = auditRepository
                .findByMonth(currentMonth);
            
            // Generate detailed report for compliance
            MonthlyReport report = createMonthlyReport(monthlyTransactions);
            
            // Send to regulators
            sendToRegulators(report);
        }
    }
    
    // ========== AUDIT STORAGE ==========
    
    @Entity
    @Table(name = "audit_records", indexes = {
        @Index(name = "idx_timestamp", columnList = "timestamp"),
        @Index(name = "idx_event_type", columnList = "eventType"),
        @Index(name = "idx_customer_id", columnList = "customerId")
    })
    @Data
    public static class AuditRecord {
        @Id
        private String id;
        private String eventType;
        @Column(columnDefinition = "jsonb")
        private String eventPayload;
        private String topic;
        private Integer partition;
        private Long offset;
        private Instant timestamp;
        @Column(columnDefinition = "jsonb")
        private String headers;
        private String customerId;
        private String transactionId;
        @Column(columnDefinition = "jsonb")
        private String metadata;
    }
}
```

---

## 📊 **6.8 EVENT SOURCING PATTERN**

### Event Sourcing Implementation

```java
@Service
@Slf4j
public class EventSourcingService {
    
    @Autowired
    private EventStoreRepository eventStoreRepository;
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    @Autowired
    private ObjectMapper objectMapper;
    
    // ========== EVENT STORE ==========
    
    @Entity
    @Table(name = "event_store", indexes = {
        @Index(name = "idx_aggregate_id", columnList = "aggregateId"),
        @Index(name = "idx_sequence_number", columnList = "sequenceNumber")
    })
    @Data
    public static class EventStore {
        @Id
        private String id;
        private String aggregateId;
        private String aggregateType;
        private Integer sequenceNumber;
        private String eventType;
        @Column(columnDefinition = "jsonb")
        private String eventData;
        @Column(columnDefinition = "jsonb")
        private String metadata;
        private Instant timestamp;
        private String userId;
        private String transactionId;
    }
    
    // ========== APPEND EVENT ==========
    
    @Transactional
    public void appendEvent(String aggregateId, 
                           String aggregateType,
                           Object event,
                           Map<String, Object> metadata) {
        
        // 1. Get last sequence number
        int lastSequence = getLastSequenceNumber(aggregateId);
        int sequenceNumber = lastSequence + 1;
        
        // 2. Create event store entry
        EventStore eventStore = EventStore.builder()
            .id(UUID.randomUUID().toString())
            .aggregateId(aggregateId)
            .aggregateType(aggregateType)
            .sequenceNumber(sequenceNumber)
            .eventType(event.getClass().getSimpleName())
            .eventData(toJson(event))
            .metadata(toJson(metadata))
            .timestamp(Instant.now())
            .transactionId(getCurrentTransactionId())
            .userId(getCurrentUserId())
            .build();
        
        // 3. Save to event store
        eventStoreRepository.save(eventStore);
        
        // 4. Publish event to Kafka
        publishEvent(aggregateId, event, metadata);
        
        log.info("Event appended: aggregate={}, sequence={}, event={}",
                 aggregateId, sequenceNumber, event.getClass().getSimpleName());
    }
    
    // ========== REBUILD STATE ==========
    
    public <T> T rebuildState(String aggregateId, 
                              Class<T> aggregateClass,
                              Supplier<T> initialState) {
        
        // 1. Get all events for this aggregate
        List<EventStore> events = eventStoreRepository
            .findByAggregateIdOrderBySequenceNumber(aggregateId);
        
        if (events.isEmpty()) {
            return null;
        }
        
        // 2. Start with initial state
        T state = initialState.get();
        
        // 3. Apply all events in order
        for (EventStore eventStore : events) {
            try {
                Object event = fromJson(eventStore.getEventData());
                applyEvent(state, event);
            } catch (Exception e) {
                log.error("Failed to rebuild state: {}", aggregateId, e);
                throw new EventSourcingException("Rebuild failed", e);
            }
        }
        
        return state;
    }
    
    // ========== SNAPSHOT MANAGEMENT ==========
    
    @Entity
    @Table(name = "snapshots")
    @Data
    public static class Snapshot {
        @Id
        private String aggregateId;
        private String aggregateType;
        private Integer sequenceNumber;
        @Column(columnDefinition = "jsonb")
        private String state;
        private Instant timestamp;
    }
    
    public void createSnapshot(String aggregateId, Object state) {
        // 1. Get current sequence number
        int currentSequence = getLastSequenceNumber(aggregateId);
        
        // 2. Only create snapshot every 100 events
        if (currentSequence % 100 != 0) {
            return;
        }
        
        // 3. Save snapshot
        Snapshot snapshot = Snapshot.builder()
            .aggregateId(aggregateId)
            .aggregateType(state.getClass().getSimpleName())
            .sequenceNumber(currentSequence)
            .state(toJson(state))
            .timestamp(Instant.now())
            .build();
        
        snapshotRepository.save(snapshot);
        
        log.info("Snapshot created: aggregate={}, sequence={}",
                 aggregateId, currentSequence);
    }
    
    public <T> T loadFromSnapshot(String aggregateId, Class<T> stateClass) {
        // 1. Find latest snapshot
        Snapshot snapshot = snapshotRepository
            .findTopByAggregateIdOrderBySequenceNumberDesc(aggregateId)
            .orElse(null);
        
        if (snapshot == null) {
            return null;
        }
        
        try {
            // 2. Rebuild from snapshot
            T state = fromJson(snapshot.getState(), stateClass);
            
            // 3. Apply events after snapshot
            List<EventStore> events = eventStoreRepository
                .findByAggregateIdAndSequenceNumberGreaterThan(
                    aggregateId, 
                    snapshot.getSequenceNumber()
                );
            
            for (EventStore eventStore : events) {
                Object event = fromJson(eventStore.getEventData());
                applyEvent(state, event);
            }
            
            return state;
            
        } catch (Exception e) {
            log.error("Failed to load from snapshot: {}", aggregateId, e);
            return null;
        }
    }
    
    // ========== BANKING ACCOUNT STATE REBUILD ==========
    
    public AccountState rebuildAccountState(String accountId) {
        // 1. Try snapshot first
        AccountState state = loadFromSnapshot(accountId, AccountState.class);
        
        if (state == null) {
            // 2. Build from scratch
            state = EventSourcingService.<AccountState>rebuildState(
                accountId,
                AccountState.class,
                AccountState::new
            );
            
            if (state != null) {
                // 3. Create snapshot
                createSnapshot(accountId, state);
            }
        }
        
        return state;
    }
}
```

---

## 📝 **6.9 PRACTICE EXERCISES**

### Exercise 1: Transaction Pipeline Design

<details>
<summary><b>Design a complete transaction pipeline</b></summary>

**Requirements**:
- Handle 10,000 TPS
- Exactly-once processing
- Fraud detection within 100ms
- Balance updates within 1 second

**Solution Architecture**:
```
1. Transaction Initiation → REST API
2. Validation → Fast path (100ms)
3. Publish to Kafka → Partitioned by customer ID
4. Parallel Processing:
   - Balance Update (Consumer Group A)
   - Fraud Detection (Consumer Group B)
   - Notification (Consumer Group C)
   - Audit (Consumer Group D)
5. Event Sourcing → Complete audit trail
6. Monitoring → Real-time dashboards
```
</details>

### Exercise 2: Fraud Detection Rules

<details>
<summary><b>Implement custom fraud detection rules</b></summary>

**Rules to implement**:
1. Amount exceeds 3 standard deviations from mean
2. Multiple transactions in short time
3. Unusual location
4. New device fingerprint
5. Round-number transactions

**Implementation**:
```java
@Component
public class CustomFraudRules {
    
    @Rule
    public boolean checkUnusualAmount(TransactionEvent event) {
        // Implementation
    }
    
    @Rule
    public boolean checkVelocity(TransactionEvent event) {
        // Implementation
    }
    
    @Rule
    public boolean checkLocation(TransactionEvent event) {
        // Implementation
    }
}
```
</details>

### Exercise 3: Event Sourcing Implementation

<details>
<summary><b>Implement event sourcing for account</b></summary>

**Events to implement**:
1. AccountCreatedEvent
2. MoneyDepositedEvent
3. MoneyWithdrawnEvent
4. AccountFrozenEvent
5. AccountClosedEvent

**State to rebuild**:
- Balance
- Status
- Transaction history

**Implementation**:
```java
public class AccountEventSourcing {
    
    @EventHandler
    public void handle(AccountCreatedEvent event) {
        // Create account
    }
    
    @EventHandler
    public void handle(MoneyDepositedEvent event) {
        // Update balance
    }
    
    @EventHandler
    public void handle(MoneyWithdrawnEvent event) {
        // Update balance
    }
}
```
</details>

---

## 🎯 **MODULE 6 COMPLETE!**

### Key Takeaways:
1. ✅ **Complete banking domain** with event-driven architecture
2. ✅ **Transaction processing pipeline** with exactly-once semantics
3. ✅ **Fraud detection system** with real-time and deep analysis
4. ✅ **Account balance management** with eventual consistency
5. ✅ **Notification service** with multiple channels
6. ✅ **Audit and compliance** with immutable logging
7. ✅ **Event sourcing** for complete audit trail

---

## 📚 **NEXT: MODULE 7 - PRODUCTION & OPERATIONS**

In Module 7, we'll cover:
- Performance tuning for banking workloads
- Monitoring and observability
- Error handling and recovery
- Security configuration
- Deployment strategies
- Disaster recovery

**Ready to proceed to Module 7, or do you have questions about this module?** 🤔