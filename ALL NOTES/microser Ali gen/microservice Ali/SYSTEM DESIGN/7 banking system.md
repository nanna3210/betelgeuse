---
notion_page_id: 3f5db6aa-17a8-8110-899d-d3fec8ac52a8
---
Excellent choice! Banking is **the ultimate DDD challenge** - it has everything: complex invariants, regulatory compliance, high concurrency, audit trails, and real money. Let me apply my complete DDD thinking process to a **Banking System**.

---

# 🏦 COMPLETE DDD DESIGN: BANKING SYSTEM

---

## PART 1: Ubiquitous Language (Core Banking Glossary)

| Term | Definition |
|------|------------|
| **Account** | A financial container holding funds for a customer |
| **Account Holder** | The customer who owns the account(s) |
| **Account Number** | Unique identifier for an account (IBAN, etc.) |
| **Account Type** | Checking, Savings, Business, Joint, Trust |
| **Balance** | Current available funds in an account |
| **Ledger Balance** | Book balance including pending transactions |
| **Available Balance** | Ledger balance minus holds/debited pending |
| **Transaction** | A movement of money between accounts |
| **Transfer** | Movement between two accounts (same or different banks) |
| **Deposit** | Adding funds to an account |
| **Withdrawal** | Removing funds from an account |
| **Payment** | Sending money to a third party (bill, merchant, etc.) |
| **Hold** | Temporary reservation of funds |
| **Overdraft** | Negative balance (account going below zero) |
| **Overdraft Limit** | Maximum negative balance allowed |
| **Interest** | Earnings on savings or fee on overdraft |
| **Statement** | Periodic summary of all transactions |
| **Fraud Alert** | Suspicious transaction detected |
| **AML Check** | Anti-Money Laundering verification |
| **KYC** | Know Your Customer (identity verification) |
| **Transaction Status** | `PENDING`, `PROCESSING`, `COMPLETED`, `FAILED`, `REVERSED` |
| **Hold Status** | `ACTIVE`, `RELEASED`, `EXPIRED`, `CONVERTED` |

---

## PART 2: Bounded Contexts Discovery (Language Shift)

### Where Does "Account" Mean Different Things?

| Department | How They Say "Account" | My Interpretation |
|------------|----------------------|-------------------|
| **Customer Service** | "My account balance is $500" | **Account** = Balance + Transaction History |
| **Compliance** | "This account has KYC flags" | **Account** = Customer Identity + Risk Score |
| **Treasury** | "We need to fund the settlement account" | **Account** = Financial Position + Liquidity |
| **Fraud Team** | "This account shows suspicious activity" | **Account** = Transaction Patterns + Anomalies |
| **Credit Team** | "Account is 90 days past due" | **Account** = Loan + Payment History |
| **Operations** | "Account has a hold on it" | **Account** = Freeze Status + Legal Restrictions |
| **Marketing** | "Target high-balance accounts" | **Account** = Wealth Profile + Preferences |

### 🚨 **8 Bounded Contexts Emerge:**

```
1. Account Management Context     - Core account operations (balance, transactions)
2. Customer Identity Context      - KYC, AML, customer verification
3. Payment Processing Context     - Transfers, bill payments, merchant settlements
4. Fraud Detection Context        - Fraud rules, risk scoring, suspicious activity
5. Compliance Context             - Regulatory reporting, AML monitoring
6. Treasury/Liquidity Context     - Settlement, nostro accounts, interbank transfers
7. Credit/Loan Context           - Overdrafts, loans, interest calculations
8. Reporting Context             - Statements, analytics, regulatory reporting
```

---

## PART 3: Event Storming (The Banking Journey)

### Core Banking Events Flow:

```
AccountOpened
  ├─→ InitialDepositMade
  ├─→ DepositReceived (incoming funds)
  ├─→ WithdrawalRequested
  │   ├─→ WithdrawalApproved
  │   ├─→ WithdrawalFailed (insufficient funds)
  │   └─→ HoldPlaced
  ├─→ TransferRequested
  │   ├─→ TransferSourced (debit source account)
  │   ├─→ TransferDestination (credit target account)
  │   ├─→ TransferCompleted
  │   └─→ TransferRejected
  ├─→ PaymentScheduled
  │   ├─→ PaymentApproved
  │   ├─→ PaymentProcessed
  │   └─→ PaymentFailed
  ├─→ OverdraftTriggered
  │   ├─→ OverdraftLimitCheck
  │   ├─→ OverdraftFeeApplied
  │   └─→ OverdraftCleared
  ├─→ InterestCalculated (daily/monthly)
  ├─→ StatementGenerated (monthly)
  ├─→ AccountFrozen (fraud/compliance)
  ├─→ AccountClosed
  └─→ AccountArchived
```

### Failure/Exception Flows:

```
InsufficientFunds
  ├─→ TransactionRejected
  ├─→ FeeApplied (NSF fee)
  └─→ CustomerNotified

FraudDetected
  ├─→ TransactionHeld
  ├─→ AccountFrozen
  ├─→ FraudInvestigationStarted
  ├─→ If Confirmed: → TransactionReversed, AccountClosed
  └─→ If Cleared: → TransactionReleased

RegulatoryCheckFailed
  ├─→ TransactionHeld
  ├─→ ComplianceReportGenerated
  ├─→ AMLInvestigationStarted
  └─→ If Suspicious: → FundsFrozen, SARFiling (Suspicious Activity Report)

SystemOutage
  ├─→ TransactionQueued
  ├─→ RetryScheduled
  └─→ EventuallyProcessed
```

---

## PART 4: Aggregates Discovery

### Test #1: What Must Be Transactionally Consistent?

```
Scenario: Customer transfers $100 from checking to savings.

What must change atomically?
1. ✅ Debit $100 from checking
2. ✅ Credit $100 to savings
3. ✅ Update both balances
4. ✅ Create transaction record
5. ❌ NOT update interest (can happen later)
6. ❌ NOT update statement (can happen later)

→ Checking and Savings are DIFFERENT accounts!
→ Transfer needs a SAGA to ensure consistency!
```

### Test #2: Can This Be Updated Independently?

| Entity | Can it exist alone? | Is it an Aggregate? |
|--------|---------------------|---------------------|
| **Account** | Yes - has its own ID | ✅ **ROOT** |
| **Transaction** | Can't exist without account | ❌ Part of Account |
| **Hold** | Can exist independently | ✅ **ROOT** (temporary reservation) |
| **Customer** | Yes - has identity | ✅ **ROOT** |
| **Overdraft** | Can't exist without account | ❌ Part of Account |
| **Interest** | Can exist independently | ✅ **ROOT** (calculated daily) |
| **Statement** | Generated from transactions | ❌ Read Model |

### My Aggregates:

---

#### Aggregate 1: **Account** (ROOT)
**Contains:**
- `AccountNumber` (ID)
- `AccountType` (enum)
- `LedgerBalance` (Money)
- `AvailableBalance` (Money)
- `AccountStatus` (ACTIVE, FROZEN, CLOSED, DORMANT)
- `OverdraftLimit` (Money)
- `CustomerId` (reference to Customer aggregate)
- `List<Transaction>` (last N transactions - bounded)
- `List<Hold>` (active holds)
- `OpeningDate`, `ClosingDate`, `LastTransactionDate`

**Behaviors:**
```java
public class Account {
    public void credit(Money amount, TransactionReference ref) { ... }
    public void debit(Money amount, TransactionReference ref) { ... }
    public void placeHold(Money amount, HoldReason reason) { ... }
    public void releaseHold(HoldId id) { ... }
    public void freeze(FreezeReason reason) { ... }
    public void unfreeze() { ... }
    public void close(CloseReason reason) { ... }
    public void updateOverdraftLimit(Money newLimit) { ... }
    public Money calculateAvailableBalance() { ... }
}
```

**Invariants (15+ rules):**
1. Balance can never go below -overdraftLimit
2. Debit cannot be more than availableBalance + overdraftLimit
3. Cannot debit a FROZEN or CLOSED account
4. Hold cannot exceed availableBalance
5. Multiple holds can exist simultaneously, total holds ≤ availableBalance
6. Cannot place hold on DORMANT account
7. Dormant status after 12 months of inactivity
8. Account must have minimum opening balance ($100)
9. Withdrawal minimum $10 (or all funds)
10. Max daily withdrawal limit $5,000 (configurable per account type)
11. Max daily transfer limit $25,000 (configurable)
12. Interest not accrued on accounts with negative balance
13. Cannot close account with pending holds
14. Cannot close account with outstanding loans
15. Account number generation follows Luhn algorithm validation

---

#### Aggregate 2: **Transaction** (ROOT)
**Contains:**
- `TransactionId` (ID)
- `SourceAccountNumber` (reference)
- `TargetAccountNumber` (reference - if transfer)
- `Amount` (Money)
- `TransactionType` (DEPOSIT, WITHDRAWAL, TRANSFER, PAYMENT, FEE, INTEREST)
- `TransactionStatus` (PENDING, PROCESSING, COMPLETED, FAILED, REVERSED)
- `Description` (String)
- `Timestamp`
- `ReferenceNumber` (unique tracking ID)
- `AuthorizationCode` (from payment networks)
- `FailureReason` (if failed)

**Behaviors:**
```java
public class Transaction {
    public void approve() { ... }
    public void complete() { ... }
    public void fail(String reason) { ... }
    public void reverse(String reason) { ... }
    public void authorize(String authCode) { ... }
    public void settle() { ... }
    public void chargeback() { ... }
}
```

**Invariants (10+ rules):**
16. Transaction amount > 0
17. Source and target accounts cannot be the same (for transfers)
18. Transaction cannot be completed if account is FROZEN
19. PENDING transactions cannot exceed 7 days
20. Reversed transactions cannot be processed again
21. Authorization code required for card transactions
22. Transaction reference must be unique
23. Cannot reverse a transaction that's already reversed
24. Fee transactions cannot be reversed (must be refunded separately)
25. Interest transactions only on Savings accounts
26. Payment transactions require valid merchant ID
27. Same-day settlement for intra-bank transfers
28. 1-2 day settlement for inter-bank transfers
29. Chargeback must be initiated within 120 days
30. Transaction timestamp cannot be in future

---

#### Aggregate 3: **Hold** (ROOT)
**Contains:**
- `HoldId` (ID)
- `AccountNumber` (reference)
- `Amount` (Money)
- `HoldReason` (CHEQUE_DEPOSIT, PAYMENT_AUTHORIZATION, FRAUD_INVESTIGATION, LEGAL)
- `HoldStatus` (ACTIVE, RELEASED, EXPIRED, CONVERTED)
- `ExpiryTime` (LocalDateTime)
- `ReferenceTransactionId` (optional)

**Behaviors:**
```java
public class Hold {
    public void release() { ... }
    public void expire() { ... }
    public void convertToDebit() { ... }  // When hold becomes actual debit
    public void extend(Duration duration) { ... }
}
```

**Invariants:**
31. Hold amount cannot exceed account's available balance
32. Hold expires in 7 days unless specified
33. Cannot release hold that's already released
34. Converted hold creates a corresponding debit transaction
35. Multiple holds on same account tracked separately

---

#### Aggregate 4: **Customer** (ROOT)
**Contains:**
- `CustomerId` (ID)
- `FullName` (Value Object)
- `DateOfBirth`
- `TaxId` (SSN, SIN, etc.)
- `ContactDetails` (Email, Phone, Address)
- `KYCStatus` (PENDING, VERIFIED, FAILED, EXPIRED)
- `RiskProfile` (LOW, MEDIUM, HIGH)
- `CustomerStatus` (ACTIVE, SUSPENDED, CLOSED)
- `List<AccountId>` (owned accounts - references)
- `CustomerSegment` (RETAIL, PREMIUM, BUSINESS, PRIVATE)

**Behaviors:**
```java
public class Customer {
    public void verifyKYC(KYCVerificationData data) { ... }
    public void updateRiskProfile(RiskScore score) { ... }
    public void addAccount(AccountNumber account) { ... }
    public void removeAccount(AccountNumber account) { ... }
    public void suspend(SuspensionReason reason) { ... }
    public void reactivate() { ... }
    public void close() { ... }
    public void updateContactDetails(ContactDetails details) { ... }
}
```

**Invariants:**
36. Customer must be at least 18 years old
37. KYC verification required within 30 days of account opening
38. KYC expires every 3 years (needs renewal)
39. High risk customers have reduced transaction limits
40. Premium customers have higher limits
41. Cannot close customer with active accounts
42. Customer must have at least one contact method
43. Tax ID must be unique
44. Name must match official ID
45. PEP (Politically Exposed Person) flagged for enhanced due diligence

---

#### Aggregate 5: **Loan/Overdraft** (ROOT)
**Contains:**
- `LoanId` (ID)
- `AccountNumber` (reference)
- `Principal` (Money)
- `InterestRate` (percentage)
- `InterestType` (FIXED, VARIABLE)
- `Term` (Duration in months)
- `MonthlyPayment` (Money)
- `OutstandingBalance` (Money)
- `LoanStatus` (ACTIVE, PAID, DEFAULTED, WRITTEN_OFF)
- `PaymentSchedule` (list of due dates)
- `GracePeriod` (days)

**Behaviors:**
```java
public class Loan {
    public void disburse() { ... }
    public void makePayment(Money amount) { ... }
    public void applyInterest() { ... }
    public void defaultLoan() { ... }
    public void writeOff() { ... }
    public Money calculateOutstandingBalance() { ... }
    public Money calculateInterest(Money principal, int days) { ... }
}
```

**Invariants:**
46. Interest rate > 0 and ≤ legal maximum (e.g., 20%)
47. Monthly payment ≥ minimum payment (interest + some principal)
48. Loan term between 6 and 60 months
49. Cannot make payment if loan is WRITTEN_OFF
50. Payment must be at least minimum
51. Late payment incurs late fee (5% of payment)
52. 90 days delinquent → DEFAULT status
53. 120 days delinquent → WRITTEN_OFF
54. Interest calculated daily on outstanding balance
55. Overdraft interest rate higher than loan rate

---

## PART 5: Value Objects

| Value Object | Attributes | Why No ID? |
|-------------|-----------|-----------|
| `Money` | `BigDecimal amount`, `Currency currency` | Same amount+currency is interchangeable |
| `AccountNumber` | `String number` (validated by Luhn) | Identified by string pattern |
| `TransactionReference` | `String reference`, `LocalDateTime timestamp` | Generated from business logic |
| `Address` | `Street`, `City`, `PostalCode`, `Country` | Same address = identical |
| `ContactDetails` | `Email`, `PhoneNumber`, `Address` | Same contact info = identical |
| `KYCData` | `IdType`, `IdNumber`, `ExpiryDate`, `IssueDate` | Validated as a whole |
| `InterestRate` | `BigDecimal rate`, `RateType` (daily/monthly/yearly) | 2% is 2% always |
| `TransactionSummary` | `Count`, `TotalCredits`, `TotalDebits`, `NetChange` | Calculated, not stored |
| `RiskScore` | `Integer score`, `ScoringDate`, `Category` | Snapshot, not identity |

---

## PART 6: 55+ Business Invariants (Complete List)

### Account Invariants (1-18)
1. Balance ≥ -overdraftLimit
2. Only ACTIVE accounts accept transactions
3. Minimum opening balance: $100
4. Withdrawal minimum: $10 (or full balance)
5. Daily withdrawal limit: $5,000
6. Daily transfer limit: $25,000
7. Savings account: max 5 withdrawals/month
8. Checking account: no withdrawal limit
9. Dormant after 12 months of no activity
10. Fee for insufficient funds: $35 per occurrence
11. Overdraft interest: 18% APR
12. Savings interest: 2.5% APY (variable)
13. Account number generated with Luhn algorithm
14. Account number length: 12 digits (varies by country)
15. Joint accounts: all holders must approve transfers
16. Business accounts: have additional compliance checks
17. Trust accounts: require trustee approval for major transactions
18. Trust accounts: beneficiary notification required for distributions

### Transaction Invariants (19-35)
19. Amount must be > 0
20. Source ≠ Target (transfers)
21. Source must have sufficient balance
22. Cannot process transactions on FROZEN accounts
23. PENDING transactions auto-expire in 7 days
24. Reversed transactions cannot be processed again
25. Authorization code required for card payments
26. Same-day settlement for internal transfers
27. NEFT/RTGS transfers: settlement T+1, T+0 respectively
28. International transfers: requires SWIFT/BIC and IBAN
29. Foreign exchange rate locked for 24 hours
30. Payment transactions: merchant must be active
31. Payment transactions: merchant category code (MCC) validated
32. Tax withholding on interest payments > $10
33. Service fee on dormant accounts: $5/month
34. Minimum balance fee if balance < $1,000: $15/month
35. Card transactions: 3D Secure required for online purchases

### Hold Invariants (36-40)
36. Hold amount ≤ available balance
37. Hold expires in 7 days
38. Hold extended maximum 14 days (requires manager approval)
39. Legal holds: no expiry (court order)
40. Hold automatically converts to debit after 7 days for cheque deposits

### Customer/KYC Invariants (41-50)
41. Customer age ≥ 18
42. KYC verification within 30 days of account opening
43. KYC renewal every 3 years
44. KYC documents: government-issued ID + address proof required
45. Tax ID validation with government system
46. PEP screening required for all new customers
47. High-risk customers: transaction monitoring increased
48. Customers can be suspended for 90 days pending investigation
49. Customer must have at least one active account to remain active
50. Customer address must be verified within 60 days

### Loan/Overdraft Invariants (51-55)
51. Interest rate ≤ legal maximum (e.g., 20%)
52. Loan term between 6 and 60 months
53. Loan payment must cover interest + at least 1% of principal
54. 90 days delinquent → loan defaults
55. 120 days delinquent → loan written off (provisioned)
56. Total debt-to-income ratio ≤ 43% (regulatory)
57. Credit check required for loans > $10,000
58. Collateral required for loans > $100,000

---

## PART 7: Repository Interfaces

```java
// Account Repository
public interface AccountRepository {
    Account save(Account account);
    Optional<Account> findByAccountNumber(AccountNumber accountNumber);
    List<Account> findByCustomerId(CustomerId customerId);
    List<Account> findDormantAccounts(LocalDate cutoffDate);
    List<Account> findAccountsWithLowBalance(Money threshold);
    void updateBalance(AccountNumber accountNumber, Money newBalance);
}

// Transaction Repository
public interface TransactionRepository {
    Transaction save(Transaction transaction);
    Optional<Transaction> findByReference(TransactionReference reference);
    List<Transaction> findByAccountNumber(AccountNumber accountNumber, Pageable pageable);
    List<Transaction> findByAccountNumberAndDateRange(
        AccountNumber accountNumber, 
        LocalDateTime from, 
        LocalDateTime to
    );
    List<Transaction> findPendingTransactions(Duration olderThan);
}

// Hold Repository
public interface HoldRepository {
    Hold save(Hold hold);
    Optional<Hold> findById(HoldId holdId);
    List<Hold> findActiveHolds(AccountNumber accountNumber);
    List<Hold> findExpiredHolds();
}

// Customer Repository
public interface CustomerRepository {
    Customer save(Customer customer);
    Optional<Customer> findById(CustomerId customerId);
    Optional<Customer> findByTaxId(String taxId);
    Optional<Customer> findByEmail(String email);
    List<Customer> findCustomersWithExpiredKYC();
    List<Customer> findHighRiskCustomers();
}

// Loan Repository
public interface LoanRepository {
    Loan save(Loan loan);
    Optional<Loan> findById(LoanId loanId);
    List<Loan> findByAccountNumber(AccountNumber accountNumber);
    List<Loan> findActiveLoans();
    List<Loan> findDelinquentLoans(int daysPastDue);
}
```

---

## PART 8: Domain Services

### 1. TransferService (Cross-Aggregate Logic)
```java
public interface TransferService {
    TransferResult transfer(
        AccountNumber source,
        AccountNumber target,
        Money amount,
        TransferType type
    );
    
    TransferResult scheduleTransfer(
        AccountNumber source,
        AccountNumber target,
        Money amount,
        LocalDateTime scheduleTime,
        Frequency frequency
    );
}

public class TransferServiceImpl implements TransferService {
    @Override
    @Transactional
    public TransferResult transfer(AccountNumber source, AccountNumber target, Money amount, TransferType type) {
        // Load both accounts
        Account sourceAccount = accountRepo.findByAccountNumber(source)
            .orElseThrow(() -> new AccountNotFoundException(source));
        Account targetAccount = accountRepo.findByAccountNumber(target)
            .orElseThrow(() -> new AccountNotFoundException(target));
        
        // Check if source has sufficient balance
        if (sourceAccount.getAvailableBalance().isLessThan(amount)) {
            return TransferResult.insufficientFunds();
        }
        
        // Check if same bank or different bank
        if (isSameBank(source, target)) {
            return performInternalTransfer(sourceAccount, targetAccount, amount);
        } else {
            return performExternalTransfer(sourceAccount, targetAccount, amount);
        }
    }
    
    private TransferResult performInternalTransfer(Account source, Account target, Money amount) {
        // Atomic operation (both accounts in same database)
        source.debit(amount, TransactionReference.generate("INT-TRANSFER"));
        target.credit(amount, TransactionReference.generate("INT-TRANSFER"));
        
        accountRepo.save(source);
        accountRepo.save(target);
        
        return TransferResult.success(TransactionReference.generate());
    }
    
    private TransferResult performExternalTransfer(Account source, Account target, Money amount) {
        // Saga pattern for cross-bank transfers
        // Step 1: Source debit (local)
        source.debit(amount, TransactionReference.generate("EXT-DEBIT"));
        accountRepo.save(source);
        
        // Step 2: Call external API (might fail)
        try {
            externalTransferService.send(target, amount);
        } catch (ExternalTransferException e) {
            // Compensation: Revert source debit
            source.credit(amount, TransactionReference.generate("EXT-DEBIT-REVERSAL"));
            accountRepo.save(source);
            return TransferResult.failure(e.getMessage());
        }
        
        return TransferResult.success(TransactionReference.generate());
    }
}
```

### 2. InterestCalculationService
```java
public interface InterestCalculationService {
    void calculateDailyInterest();
    void applyMonthlyInterest();
}

@Service
public class InterestCalculationServiceImpl implements InterestCalculationService {
    @Override
    @Scheduled(cron = "0 0 0 * * ?") // Midnight daily
    public void calculateDailyInterest() {
        List<Account> savingsAccounts = accountRepo.findByAccountType(AccountType.SAVINGS);
        
        for (Account account : savingsAccounts) {
            if (account.getLedgerBalance().isGreaterThan(Money.ZERO)) {
                Money dailyInterest = account.getLedgerBalance()
                    .multiply(account.getInterestRate())
                    .divide(365);
                
                // Create interest transaction
                Transaction interestTx = new Transaction(
                    TransactionReference.generate("INT"),
                    account.getAccountNumber(),
                    null, // No target
                    dailyInterest,
                    TransactionType.INTEREST,
                    "Daily interest accrual",
                    LocalDateTime.now()
                );
                
                transactionRepo.save(interestTx);
                
                // Credit account
                account.credit(dailyInterest, interestTx.getReference());
                accountRepo.save(account);
            }
        }
    }
    
    @Override
    @Scheduled(cron = "0 0 0 1 * ?") // First of each month
    public void applyMonthlyInterest() {
        // Capitalize all accrued interest
        // Transaction already created daily, just "settle" them
    }
}
```

### 3. FraudDetectionService
```java
public interface FraudDetectionService {
    FraudResult analyzeTransaction(Transaction transaction, Account account);
    void handleSuspiciousTransaction(Transaction transaction, FraudResult result);
}

@Service
public class FraudDetectionServiceImpl implements FraudDetectionService {
    private final List<FraudRule> rules = Arrays.asList(
        new UnusualAmountRule(),
        new UnusualLocationRule(),
        new UnusualFrequencyRule(),
        new StructuringRule(),
        new KnownFraudAccountRule()
    );
    
    @Override
    public FraudResult analyzeTransaction(Transaction transaction, Account account) {
        FraudResult result = new FraudResult();
        
        for (FraudRule rule : rules) {
            if (rule.matches(transaction, account)) {
                result.addFlag(rule.getViolation());
                
                if (rule.getSeverity() == Severity.HIGH) {
                    result.setAction(FraudAction.HOLD_TRANSACTION);
                }
            }
        }
        
        // Check transaction velocity
        if (isTransactionVelocityExceeded(account, transaction)) {
            result.addFlag("Transaction velocity exceeded");
            result.setAction(FraudAction.HOLD_TRANSACTION);
        }
        
        return result;
    }
    
    @Override
    public void handleSuspiciousTransaction(Transaction transaction, FraudResult result) {
        // Place hold on transaction
        if (result.getAction() == FraudAction.HOLD_TRANSACTION) {
            Hold hold = new Hold(
                transaction.getAccountNumber(),
                transaction.getAmount(),
                HoldReason.FRAUD_INVESTIGATION,
                LocalDateTime.now().plusDays(3)
            );
            holdRepo.save(hold);
            
            // Notify fraud team
            fraudAlertService.sendAlert(transaction, result);
        }
        
        // Update customer risk profile
        if (result.getFlags().size() > 2) {
            Customer customer = customerRepo.findByAccountNumber(transaction.getAccountNumber());
            customer.updateRiskProfile(RiskScore.HIGH);
            customerRepo.save(customer);
        }
    }
}
```

### 4. ComplianceService
```java
public interface ComplianceService {
    void performKYCVerification(CustomerId customerId, KYCData data);
    void performAMLScan(Transaction transaction);
    void generateSuspiciousActivityReport(Transaction transaction);
    boolean checkAgainstPEPList(CustomerId customerId);
    boolean checkAgainstSanctionsList(AccountNumber accountNumber);
}

@Service
public class ComplianceServiceImpl implements ComplianceService {
    @Override
    public void performKYCVerification(CustomerId customerId, KYCData data) {
        // Validate ID authenticity (call government API)
        if (!identityVerificationService.verify(data)) {
            throw new KYCVerificationException("Invalid identity document");
        }
        
        // Check PEP list
        if (checkAgainstPEPList(customerId)) {
            customerRepo.findById(customerId).ifPresent(customer -> {
                customer.updateRiskProfile(RiskScore.HIGH);
                customerRepo.save(customer);
            });
            // Enhanced due diligence required
            complianceAuditService.flagPEP(customerId);
        }
        
        // Check sanctions list
        Customer customer = customerRepo.findById(customerId).orElseThrow();
        if (checkAgainstSanctionsList(customer.getAccountNumbers().get(0))) {
            throw new ComplianceException("Customer on sanctions list");
        }
        
        // Verify address
        if (!addressVerificationService.verify(data.getAddress())) {
            throw new KYCVerificationException("Address verification failed");
        }
        
        // Store KYC data
        Customer verifiedCustomer = customerRepo.findById(customerId).orElseThrow();
        verifiedCustomer.verifyKYC(data);
        verifiedCustomer.updateRiskProfile(RiskScore.LOW); // After successful verification
        customerRepo.save(verifiedCustomer);
    }
    
    @Override
    public void performAMLScan(Transaction transaction) {
        // Check amount thresholds
        if (transaction.getAmount().isGreaterThan(Money.of(10000))) {
            // CTR (Currency Transaction Report) required
            ctrService.generateReport(transaction);
        }
        
        // Check for structuring (multiple transactions just under threshold)
        if (isStructuringDetected(transaction)) {
            complianceAlertService.alertSuspiciousStructuring(transaction);
        }
        
        // Check against watchlist
        if (checkAgainstSanctionsList(transaction.getTargetAccountNumber())) {
            transaction.fail("Sanctions list match");
            transactionRepo.save(transaction);
            
            SuspiciousActivityReport sar = SuspiciousActivityReport.builder()
                .transaction(transaction)
                .reason("Sanctions list hit")
                .timestamp(LocalDateTime.now())
                .build();
            
            sarService.submit(sar);
        }
    }
}
```

---

## PART 9: Application Services (Use Cases)

### 1. AccountOpeningService
```java
@Service
@ApplicationService
public class AccountOpeningService {
    private final CustomerRepository customerRepo;
    private final AccountRepository accountRepo;
    private final ComplianceService complianceService;
    private final DomainEventPublisher eventPublisher;
    
    @Transactional
    public AccountNumber openAccount(OpenAccountCommand command) {
        // 1. Validate customer exists or create
        Customer customer = customerRepo.findById(command.getCustomerId())
            .orElseThrow(() -> new CustomerNotFoundException(command.getCustomerId()));
        
        // 2. Verify KYC is current
        if (customer.getKYCStatus() != KYCStatus.VERIFIED) {
            throw new KYCRequiredException("Customer KYC not verified");
        }
        
        // 3. Create account
        AccountNumber accountNumber = AccountNumberGenerator.generate();
        Account account = new Account(
            accountNumber,
            command.getAccountType(),
            customer.getId(),
            command.getInitialDeposit(),
            command.getOverdraftLimit()
        );
        
        // 4. Validate invariants
        account.validate();
        
        // 5. Save account
        accountRepo.save(account);
        
        // 6. Add account to customer
        customer.addAccount(accountNumber);
        customerRepo.save(customer);
        
        // 7. Record initial transaction
        if (command.getInitialDeposit().isGreaterThan(Money.ZERO)) {
            Transaction deposit = new Transaction(
                TransactionReference.generate("INIT"),
                accountNumber,
                null,
                command.getInitialDeposit(),
                TransactionType.DEPOSIT,
                "Initial deposit",
                LocalDateTime.now()
            );
            transactionRepo.save(deposit);
            
            account.credit(command.getInitialDeposit(), deposit.getReference());
            accountRepo.save(account);
        }
        
        // 8. Publish events
        eventPublisher.publish(new AccountOpenedEvent(
            accountNumber,
            customer.getId(),
            command.getAccountType(),
            command.getInitialDeposit()
        ));
        
        return accountNumber;
    }
}
```

### 2. PaymentProcessingService
```java
@Service
@ApplicationService
public class PaymentProcessingService {
    private final AccountRepository accountRepo;
    private final TransactionRepository transactionRepo;
    private final FraudDetectionService fraudService;
    private final ComplianceService complianceService;
    
    @Transactional
    public PaymentResult processPayment(ProcessPaymentCommand command) {
        // 1. Get source account
        Account account = accountRepo.findByAccountNumber(command.getAccountNumber())
            .orElseThrow(() -> new AccountNotFoundException(command.getAccountNumber()));
        
        // 2. Create transaction
        Transaction transaction = new Transaction(
            TransactionReference.generate("PAY"),
            command.getAccountNumber(),
            null, // Merchant account is external
            command.getAmount(),
            TransactionType.PAYMENT,
            command.getMerchantName() + " - " + command.getDescription(),
            LocalDateTime.now()
        );
        
        // 3. Fraud check
        FraudResult fraudResult = fraudService.analyzeTransaction(transaction, account);
        if (fraudResult.getAction() == FraudAction.HOLD_TRANSACTION) {
            transaction.hold();
            transactionRepo.save(transaction);
            fraudService.handleSuspiciousTransaction(transaction, fraudResult);
            return PaymentResult.held(transaction.getReference(), fraudResult.getFlags());
        }
        
        // 4. Compliance check
        complianceService.performAMLScan(transaction);
        
        // 5. Authorize transaction
        account.debit(command.getAmount(), transaction.getReference());
        accountRepo.save(account);
        
        transaction.authorize();
        transactionRepo.save(transaction);
        
        // 6. Process with merchant gateway (async)
        paymentGatewayService.processPayment(transaction);
        
        // 7. Publish event
        eventPublisher.publish(new PaymentProcessedEvent(
            transaction.getReference(),
            command.getAccountNumber(),
            command.getAmount(),
            command.getMerchantId()
        ));
        
        return PaymentResult.success(transaction.getReference());
    }
}
```

### 3. TransferService (Application Layer)
```java
@Service
@ApplicationService
public class TransferApplicationService {
    private final TransferDomainService transferDomainService;
    private final AccountRepository accountRepo;
    private final TransactionRepository transactionRepo;
    private final DomainEventPublisher eventPublisher;
    
    @Transactional
    public TransferResult transfer(TransferCommand command) {
        // Domain service handles the core logic
        TransferResult result = transferDomainService.transfer(
            command.getSourceAccount(),
            command.getTargetAccount(),
            command.getAmount(),
            command.getTransferType()
        );
        
        if (result.isSuccess()) {
            eventPublisher.publish(new TransferCompletedEvent(
                command.getSourceAccount(),
                command.getTargetAccount(),
                command.getAmount(),
                result.getTransactionReference()
            ));
        } else {
            eventPublisher.publish(new TransferFailedEvent(
                command.getSourceAccount(),
                command.getTargetAccount(),
                command.getAmount(),
                result.getFailureReason()
            ));
        }
        
        return result;
    }
}
```

---

## PART 10: Saga Orchestration

### Transfer Saga (Cross-Bank)
```java
@Saga
public class InterBankTransferSaga {
    @SagaStart
    @EventListener
    public void on(TransferInitiatedEvent event) {
        TransferContext context = new TransferContext(event);
        
        try {
            // Step 1: Debit source account
            debitSourceAccount(context);
            
            // Step 2: Check debit was successful
            if (context.isDebitFailed()) {
                compensateDebit(context);
                return;
            }
            
            // Step 3: Call external bank API
            callExternalBankAPI(context);
            
            // Step 4: Check external API response
            if (context.isExternalTransferFailed()) {
                compensateDebit(context);
                return;
            }
            
            // Step 5: Credit target account (external bank handles this)
            completeTransfer(context);
            
            // Step 6: Notify customer
            notifyCustomer(context);
            
        } catch (Exception e) {
            // Compensation
            compensateDebit(context);
            notifyFailure(context, e);
        }
    }
    
    private void debitSourceAccount(TransferContext context) {
        Account source = accountRepo.findByAccountNumber(context.getSource())
            .orElseThrow();
        
        try {
            source.debit(context.getAmount(), context.getReference());
            accountRepo.save(source);
            context.setDebitSuccessful(true);
            
            eventPublisher.publish(new SourceDebitedEvent(
                context.getSource(),
                context.getAmount(),
                context.getReference()
            ));
        } catch (InsufficientFundsException e) {
            context.setDebitFailed("Insufficient funds");
        }
    }
    
    @Compensation
    private void compensateDebit(TransferContext context) {
        if (context.isDebitSuccessful()) {
            Account source = accountRepo.findByAccountNumber(context.getSource())
                .orElseThrow();
            
            source.credit(context.getAmount(), TransactionReference.generate("COMPENSATION"));
            accountRepo.save(source);
            
            eventPublisher.publish(new TransferCompensatedEvent(
                context.getSource(),
                context.getAmount(),
                context.getReference(),
                context.getFailureReason()
            ));
        }
    }
    
    private void callExternalBankAPI(TransferContext context) {
        try {
            ExternalTransferResponse response = externalTransferService.send(
                context.getSource(),
                context.getTarget(),
                context.getAmount()
            );
            
            if (response.isSuccess()) {
                context.setExternalTransferSuccessful(true);
            } else {
                context.setExternalTransferFailed(response.getFailureReason());
            }
        } catch (Exception e) {
            context.setExternalTransferFailed(e.getMessage());
        }
    }
    
    private void completeTransfer(TransferContext context) {
        // Mark transaction as completed
        Transaction transaction = transactionRepo.findByReference(context.getReference())
            .orElseThrow();
        
        transaction.complete();
        transactionRepo.save(transaction);
        
        eventPublisher.publish(new TransferCompletedEvent(
            context.getSource(),
            context.getTarget(),
            context.getAmount(),
            context.getReference()
        ));
    }
}
```

### Account Freeze Saga (Fraud/Compliance)
```java
@Saga
public class AccountFreezeSaga {
    @SagaStart
    @EventListener
    public void on(FraudAlertEvent event) {
        try {
            // Step 1: Freeze account
            Account account = accountRepo.findByAccountNumber(event.getAccountNumber())
                .orElseThrow();
            account.freeze(FreezeReason.FRAUD_INVESTIGATION);
            accountRepo.save(account);
            
            // Step 2: Place holds on all pending transactions
            List<Transaction> pendingTxs = transactionRepo.findPendingByAccount(
                event.getAccountNumber()
            );
            pendingTxs.forEach(tx -> {
                Hold hold = new Hold(
                    tx.getAccountNumber(),
                    tx.getAmount(),
                    HoldReason.FRAUD_INVESTIGATION,
                    LocalDateTime.now().plusDays(7)
                );
                holdRepo.save(hold);
            });
            
            // Step 3: Notify fraud team
            fraudTeamService.sendAlert(event);
            
            // Step 4: Start investigation
            fraudInvestigationService.startInvestigation(event);
            
            // Step 5: If investigation clears
            if (investigationClears(event)) {
                unfreezeAccount(event);
            } else {
                // If fraud confirmed
                if (fraudConfirmed(event)) {
                    closeAccount(event);
                }
            }
            
        } catch (Exception e) {
            // Exception already logged, manual intervention required
            escalationService.escalate(event, e);
        }
    }
    
    @Compensation
    public void unfreezeAccount(FraudAlertEvent event) {
        Account account = accountRepo.findByAccountNumber(event.getAccountNumber())
            .orElseThrow();
        account.unfreeze();
        accountRepo.save(account);
        
        // Release holds
        List<Hold> holds = holdRepo.findActiveHolds(event.getAccountNumber());
        holds.forEach(Hold::release);
        holdRepo.saveAll(holds);
        
        eventPublisher.publish(new AccountUnfrozenEvent(event.getAccountNumber()));
    }
    
    private void closeAccount(FraudAlertEvent event) {
        Account account = accountRepo.findByAccountNumber(event.getAccountNumber())
            .orElseThrow();
        account.close(CloseReason.FRAUD);
        accountRepo.save(account);
        
        // Reverse all fraudulent transactions
        List<Transaction> fraudulentTxs = transactionRepo.findFraudulentByAccount(
            event.getAccountNumber()
        );
        fraudulentTxs.forEach(tx -> {
            tx.reverse("Fraud detected");
            transactionRepo.save(tx);
            
            // Refund money if possible
            refundService.initiateRefund(tx);
        });
        
        eventPublisher.publish(new AccountClosedEvent(
            event.getAccountNumber(),
            CloseReason.FRAUD
        ));
    }
}
```

---

## PART 11: Kafka Event Flow

### Event Topics & Schemas

```
BANKING-TOPICS:

ACCOUNT-TOPIC:
  AccountOpenedEvent       { accountNumber, customerId, accountType, initialBalance }
  AccountFrozenEvent       { accountNumber, reason, timestamp }
  AccountUnfrozenEvent     { accountNumber, timestamp }
  AccountClosedEvent       { accountNumber, reason, timestamp }
  BalanceUpdatedEvent      { accountNumber, newBalance, transactionRef }

TRANSACTION-TOPIC:
  TransactionCreatedEvent   { transactionRef, sourceAccount, amount, type }
  TransactionAuthorizedEvent { transactionRef, authCode }
  TransactionCompletedEvent  { transactionRef, settlementTime }
  TransactionFailedEvent     { transactionRef, failureReason }
  TransactionReversedEvent   { transactionRef, reversalReason }

TRANSFER-TOPIC:
  TransferInitiatedEvent   { source, target, amount, reference }
  SourceDebitedEvent       { source, amount, reference }
  TargetCreditedEvent      { target, amount, reference }
  TransferCompletedEvent   { source, target, amount, reference }
  TransferFailedEvent      { source, target, amount, reason }
  TransferCompensatedEvent { source, amount, reference, reason }

FRAUD-TOPIC:
  FraudAlertEvent          { accountNumber, transactionRef, flags, severity }
  FraudInvestigationStartedEvent { investigationId, accountNumber }
  FraudConfirmedEvent      { accountNumber, evidenceRef }
  FraudClearedEvent        { accountNumber, resolution }

COMPLIANCE-TOPIC:
  KYCVerificationEvent     { customerId, status, timestamp }
  PEPFlaggedEvent          { customerId, pepName }
  SARFiledEvent            { sarId, transactionRef, reason }
  AMLAlertEvent            { accountNumber, pattern, confidence }

INTEREST-TOPIC:
  InterestAccruedEvent     { accountNumber, amount, date }
  InterestAppliedEvent     { accountNumber, amount, month }
```

### Kafka Consumer Example
```java
@Component
public class FraudEventListener {
    private final FraudDetectionService fraudService;
    private final AccountRepository accountRepo;
    private final TransactionRepository transactionRepo;
    
    @KafkaListener(topics = "transaction-created", groupId = "fraud-group")
    public void onTransactionCreated(TransactionCreatedEvent event) {
        Account account = accountRepo.findByAccountNumber(event.getSourceAccount())
            .orElseThrow();
        
        Transaction transaction = transactionRepo.findByReference(event.getReference())
            .orElseThrow();
        
        // Analyze for fraud
        FraudResult result = fraudService.analyzeTransaction(transaction, account);
        
        if (result.getAction() == FraudAction.HOLD_TRANSACTION) {
            // Place hold and alert
            Hold hold = new Hold(
                account.getAccountNumber(),
                transaction.getAmount(),
                HoldReason.FRAUD_INVESTIGATION,
                LocalDateTime.now().plusDays(3)
            );
            holdRepo.save(hold);
            
            kafkaTemplate.send("fraud-alert", new FraudAlertEvent(
                account.getAccountNumber(),
                transaction.getReference(),
                result.getFlags(),
                result.getSeverity()
            ));
        }
    }
}
```

---

## PART 12: Multi-Module Maven Structure

```
banking-system/
├── pom.xml (parent)
│
├── account-management/
│   ├── pom.xml
│   └── src/main/java/com/bank/account/
│       ├── domain/
│       │   ├── model/
│       │   │   ├── Account.java
│       │   │   ├── AccountNumber.java (VO)
│       │   │   ├── AccountType.java (enum)
│       │   │   ├── AccountStatus.java (enum)
│       │   │   ├── Hold.java
│       │   │   ├── Money.java (VO)
│       │   │   └── TransactionReference.java (VO)
│       │   ├── repository/
│       │   │   ├── AccountRepository.java
│       │   │   └── HoldRepository.java
│       │   ├── event/
│       │   │   ├── AccountOpenedEvent.java
│       │   │   ├── AccountFrozenEvent.java
│       │   │   └── BalanceUpdatedEvent.java
│       │   └── service/
│       │       ├── InterestCalculationService.java
│       │       └── BalanceValidationService.java
│       ├── application/
│       │   ├── command/
│       │   │   ├── OpenAccountCommand.java
│       │   │   ├── CloseAccountCommand.java
│       │   │   └── FreezeAccountCommand.java
│       │   ├── query/
│       │   │   ├── GetAccountBalanceQuery.java
│       │   │   └── GetAccountHistoryQuery.java
│       │   └── AccountApplicationService.java
│       └── infrastructure/
│           ├── repository/
│           │   ├── JpaAccountRepository.java
│           │   └── RedisHoldRepository.java
│           ├── messaging/
│           │   └── KafkaAccountEventPublisher.java
│           └── config/
│
├── transaction-processing/
│   ├── pom.xml
│   └── src/main/java/com/bank/transaction/
│       ├── domain/
│       │   ├── model/
│       │   │   ├── Transaction.java
│       │   │   ├── TransactionStatus.java (enum)
│       │   │   └── TransactionType.java (enum)
│       │   ├── repository/
│       │   │   └── TransactionRepository.java
│       │   └── service/
│       │       ├── TransactionAuthorizationService.java
│       │       └── SettlementService.java
│       ├── application/
│       │   ├── command/
│       │   │   ├── ProcessPaymentCommand.java
│       │   │   ├── ReverseTransactionCommand.java
│       │   │   └── SettleTransactionCommand.java
│       │   └── PaymentProcessingService.java
│       └── infrastructure/
│
├── payment-transfer/
│   ├── pom.xml
│   └── src/main/java/com/bank/transfer/
│       ├── domain/
│       │   ├── model/
│       │   │   ├── Transfer.java
│       │   │   └── TransferType.java
│       │   └── service/
│       │       ├── TransferDomainService.java
│       │       └── InterBankTransferService.java
│       ├── application/
│       │   ├── command/
│       │   │   └── TransferCommand.java
│       │   └── TransferApplicationService.java
│       └── saga/
│           └── InterBankTransferSaga.java
│
├── customer-identity/
│   ├── pom.xml
│   └── src/main/java/com/bank/customer/
│       ├── domain/
│       │   ├── model/
│       │   │   ├── Customer.java
│       │   │   ├── CustomerId.java (VO)
│       │   │   ├── KYCStatus.java (enum)
│       │   │   └── RiskProfile.java
│       │   └── repository/
│       │       └── CustomerRepository.java
│       ├── application/
│       │   ├── command/
│       │   │   ├── RegisterCustomerCommand.java
│       │   │   └── VerifyKYCCommand.java
│       │   └── CustomerApplicationService.java
│       └── infrastructure/
│
├── fraud-detection/
│   ├── pom.xml
│   └── src/main/java/com/bank/fraud/
│       ├── domain/
│       │   ├── model/
│       │   │   ├── FraudAlert.java
│       │   │   ├── FraudSeverity.java
│       │   │   └── FraudAction.java
│       │   ├── rules/
│       │   │   ├── FraudRule.java
│       │   │   ├── UnusualAmountRule.java
│       │   │   ├── UnusualLocationRule.java
│       │   │   └── StructuringRule.java
│       │   └── service/
│       │       └── FraudDetectionService.java
│       └── application/
│           └── FraudMonitoringService.java
│
├── compliance/
│   ├── pom.xml
│   └── src/main/java/com/bank/compliance/
│       ├── domain/
│       │   ├── model/
│       │   │   ├── KYCVerification.java
│       │   │   ├── SuspiciousActivityReport.java
│       │   │   └── AMLAlert.java
│       │   └── service/
│       │       └── ComplianceService.java
│       └── application/
│           └── AMLMonitoringService.java
│
├── loan-management/
│   ├── pom.xml
│   └── src/main/java/com/bank/loan/
│       ├── domain/
│       │   ├── model/
│       │   │   ├── Loan.java
│       │   │   ├── LoanStatus.java
│       │   │   └── InterestRate.java (VO)
│       │   └── service/
│       │       ├── LoanCalculationService.java
│       │       └── CreditAssessmentService.java
│       ├── application/
│       │   ├── command/
│       │   │   ├── ApplyForLoanCommand.java
│       │   │   └── MakeLoanPaymentCommand.java
│       │   └── LoanApplicationService.java
│       └── saga/
│           └── LoanDisbursementSaga.java
│
├── saga-orchestrator/
│   ├── pom.xml
│   └── src/main/java/com/bank/saga/
│       ├── TransferSaga.java
│       ├── AccountFreezeSaga.java
│       └── LoanDisbursementSaga.java
│
├── reporting/
│   ├── pom.xml
│   └── src/main/java/com/bank/report/
│       ├── domain/
│       │   ├── model/
│       │   │   ├── Statement.java
│       │   │   └── StatementPeriod.java
│       │   └── service/
│       │       └── StatementGenerationService.java
│       └── application/
│           └── StatementApplicationService.java
│
├── common/
│   ├── pom.xml
│   └── src/main/java/com/bank/common/
│       ├── dto/
│       │   ├── Money.java
│       │   ├── Address.java
│       │   ├── ContactDetails.java
│       │   └── TransactionReference.java
│       ├── exception/
│       │   ├── DomainException.java
│       │   ├── InsufficientFundsException.java
│       │   ├── AccountNotFoundException.java
│       │   └── ComplianceException.java
│       ├── event/
│       │   └── DomainEvent.java
│       └── util/
│           ├── AccountNumberGenerator.java
│           └── LuhnAlgorithmValidator.java
│
└── api-gateway/
    ├── pom.xml
    └── src/main/java/com/bank/api/
        ├── controller/
        │   ├── AccountController.java
        │   ├── TransactionController.java
        │   ├── TransferController.java
        │   └── CustomerController.java
        ├── dto/
        │   ├── request/
        │   │   ├── OpenAccountRequest.java
        │   │   ├── TransferRequest.java
        │   │   └── PaymentRequest.java
        │   └── response/
        │       ├── AccountBalanceResponse.java
        │       ├── TransactionHistoryResponse.java
        │       └── TransferResponse.java
        └── config/
            ├── SwaggerConfig.java
            └── SecurityConfig.java
```

---

## PART 13: Sequence Diagrams

### Open Account Sequence
```
Customer   API Gateway   AccountAppSvc   CustomerRepo   Account   AccountRepo   Compliance
   │            │             │              │           │            │            │
   │─Open Req──▶│             │              │           │            │            │
   │            │─OpenAccount─▶              │           │            │            │
   │            │             │─FindCustomer─▶│           │            │            │
   │            │             │◀──Customer────│           │            │            │
   │            │             │              │           │            │            │
   │            │             │─Verify KYC───────────────────────────────────────▶│
   │            │             │◀─────────────────────────Verification────────────│
   │            │             │              │           │            │            │
   │            │             │─────Create───▶│           │            │            │
   │            │             │              │─────Save───│            │            │
   │            │             │◀─────────────│           │            │            │
   │            │             │              │           │            │            │
   │            │             │─Add Account───────────────────(to customer)──────│
   │            │             │─────Save───────────────────────▶│            │
   │            │             │              │           │            │            │
   │            │             │─Publish AccountOpenedEvent──▶ (Kafka)              │
   │            │             │              │           │            │            │
   │            │◀──Account─────────│           │            │            │
   │◀──Response─│             │              │           │            │            │
```

### Process Payment Sequence
```
Merchant   API Gateway   PaymentAppSvc   Account   Transaction   FraudSvc   PaymentGateway
   │            │             │            │          │           │           │
   │─Pay Req───▶│             │            │          │           │           │
   │            │─ProcessPay──▶            │          │           │           │
   │            │             │─FindAccount▶│          │           │           │
   │            │             │◀──Account───│          │           │           │
   │            │             │            │          │           │           │
   │            │             │─CreateTrans─│          │           │           │
   │            │             │◀────────────│          │           │           │
   │            │             │            │          │           │           │
   │            │             │─AnalyzeFraud─────────────────────▶│           │
   │            │             │◀───Clear─────────────────────────│           │
   │            │             │            │          │           │           │
   │            │             │─Debit──────▶│          │           │           │
   │            │             │◀──Success───│          │           │           │
   │            │             │            │          │           │           │
   │            │             │─Authorize───│          │           │           │
   │            │             │◀────────────│          │           │           │
   │            │             │            │          │           │           │
   │            │             │─Send To Gateway────────────────────────────▶│
   │            │             │◀───────────Success──────────────────────────│
   │            │             │            │          │           │           │
   │            │             │─Complete───│          │           │           │
   │            │             │◀────────────│          │           │           │
   │            │             │            │          │           │           │
   │            │◀──Success───│            │          │           │           │
   │◀──Response─│             │            │          │           │           │
```

### Cross-Bank Transfer Saga
```
Customer  API Gateway  TransferSvc  Account(Source)  Account(Target)  ExternalBank
   │          │            │             │                │                │
   │─Transfer▶│            │             │                │                │
   │          │─Transfer──▶│             │                │                │
   │          │            │─Debit──────▶│                │                │
   │          │            │◀──Success───│                │                │
   │          │            │             │                │                │
   │          │            │  [SAGA STEP 1: Source Debited]              │
   │          │            │             │                │                │
   │          │            │─Send External──────────────────────────────▶│
   │          │            │◀───────────API Success──────────────────────│
   │          │            │             │                │                │
   │          │            │  [SAGA STEP 2: External Processed]          │
   │          │            │             │                │                │
   │          │            │─Credit───────────────────────▶│                │
   │          │            │◀──────────────Success─────────│                │
   │          │            │             │                │                │
   │          │            │  [SAGA STEP 3: Target Credited]              │
   │          │            │             │                │                │
   │          │            │─Complete Transfer            │                │
   │          │            │             │                │                │
   │          │◀──Success──│             │                │                │
   │◀──Response│            │             │                │                │
   │          │            │             │                │                │
   
   [FAILURE SCENARIO - External Bank Fails]
   │          │            │─Debit──────▶│                │                │
   │          │            │◀──Success───│                │                │
   │          │            │─Send External──────────────────────────────▶│
   │          │            │◀───────────API Failure─────────────────────│
   │          │            │             │                │                │
   │          │            │  [COMPENSATION BEGINS]                     │
   │          │            │             │                │                │
   │          │            │─Credit Back─▶│ (Compensation)│                │
   │          │            │◀──Success───│                │                │
   │          │            │             │                │                │
   │          │            │─Publish Failure Event                       │
   │          │            │             │                │                │
   │          │◀──Failure──│             │                │                │
   │◀──Response│            │             │                │                │
```

---

## PART 14: Technology Stack & Production Considerations

### Recommended Stack

| Layer | Technology | Rationale |
|-------|------------|-----------|
| **Language** | Java 17+ | Enterprise-grade, strong typing, ecosystem |
| **Framework** | Spring Boot 3 | Production-ready, cloud-native |
| **ORM** | Spring Data JPA + Hibernate | Standard for relational data |
| **Database** | PostgreSQL | ACID compliance, banking-grade |
| **Caching** | Redis | High-speed real-time balance queries |
| **Messaging** | Apache Kafka | Event-driven architecture, replayability |
| **Saga** | Axon Framework or Spring State Machine | Orchestrated transactions |
| **CQRS** | Separate read DB (Elasticsearch) | Fast query performance |
| **Monitoring** | Prometheus + Grafana | Health metrics, business KPIs |
| **Logging** | ELK Stack | Audit trail compliance |
| **Security** | OAuth2 + JWT | Modern API security |
| **API** | REST + OpenAPI 3.0 | Standard, well-documented |

### Production Considerations

#### 1. Concurrency Management
```java
@Lock(LockModeType.PESSIMISTIC_WRITE) // Prevent double-spending
@Query("SELECT a FROM Account a WHERE a.accountNumber = :accountNumber")
Optional<Account> findAccountWithLock(AccountNumber accountNumber);

// Use optimistic lock with version
@Entity
public class Account {
    @Version
    private Long version; // Prevents concurrent updates
}
```

#### 2. Idempotency
```java
@Transactional
public void processTransaction(TransactionRequest request) {
    // Check if already processed
    if (transactionRepo.existsByClientReference(request.getClientReference())) {
        return; // Idempotent
    }
    // ... process
}
```

#### 3. Circuit Breakers
```java
@CircuitBreaker(name = "externalBank", fallbackMethod = "handleExternalBankFailure")
public ExternalTransferResponse sendToExternalBank(ExternalTransferRequest request) {
    // Call external API
}

public ExternalTransferResponse handleExternalBankFailure(Exception e) {
    // Compensation logic
    return ExternalTransferResponse.failure("Service unavailable");
}
```

#### 4. Monitoring Business KPIs
```java
@Component
public class BankingMetrics {
    private final MeterRegistry meterRegistry;
    
    public void recordTransaction(Transaction transaction) {
        Counter.builder("transactions")
            .tag("type", transaction.getType().name())
            .tag("status", transaction.getStatus().name())
            .register(meterRegistry)
            .increment();
        
        // Record amount
        DistributionSummary.builder("transaction.amount")
            .register(meterRegistry)
            .record(transaction.getAmount().getAmount().doubleValue());
    }
}
```

#### 5. Audit Trail
```java
@EntityListeners(AuditingEntityListener.class)
public class Account {
    @CreatedDate
    private LocalDateTime createdAt;
    
    @LastModifiedDate
    private LocalDateTime updatedAt;
    
    @CreatedBy
    private String createdBy; // User who created
    
    @LastModifiedBy
    private String updatedBy; // Last modifier
}
```

---

## 🎯 FINAL SUMMARY: Banking System DDD Design

### What We Achieved:
- ✅ **8 Bounded Contexts** with clear separation of concerns
- ✅ **5 Core Aggregates** with well-defined invariants
- ✅ **55+ Business Rules** encoded in domain model
- ✅ **Complete Event Storming** covering success and failure flows
- ✅ **Saga Patterns** for distributed transactions (transfers, fraud)
- ✅ **Kafka Event Flow** for eventual consistency
- ✅ **Multi-module Maven structure** for maintainability
- ✅ **Production-ready** with monitoring, security, and performance

### Key Banking-Specific Decisions:

| Decision | Why |
|----------|-----|
| Account and Transaction are separate aggregates | Transactions can be processed independently |
| Holds are an aggregate, not part of Account | Holds have lifecycle independent of account |
| Transfer is a Saga, not a transaction | Cross-bank transfers need compensation |
| Fraud detection is asynchronous | Real-time detection with eventual action |
| Compliance is a separate context | Regulatory changes should not impact core banking |
| CQRS for balances | Read models for fast balance queries |

---

## 📚 Learning Resources for Banking DDD

1. **"Banking Architecture Patterns"** - IBM Redbooks
2. **"ISO 20022"** - Financial messaging standard
3. **"Basel III"** - Banking regulations
4. **"PSD2"** - European payment services directive
5. **"SWIFT MT/MX Messages"** - Interbank communication

---

## 🏆 BONUS: Interview Question - "Why DDD for Banking?"

**Answer Template:**
> *"Banking is characterized by **complex regulations**, **high financial risk**, and **mission-critical correctness**. DDD helps us build a **ubiquitous language** that bridges business and IT. We can encapsulate **invariants** like 'balance can't go below overdraft limit' inside the Account aggregate, ensuring they're never violated. **Bounded Contexts** let us evolve our fraud detection independently from core banking operations. **Event-driven design** gives us an immutable audit trail - crucial for compliance. And **Sagas** handle distributed transactions across accounts without 2PC, maintaining performance and scalability. Essentially, DDD turns the bank's business model into executable, verifiable code."*

---

**That's a complete, production-ready Banking System designed with DDD principles!** 

Would you like me to:
1. **Dive deeper into any specific aggregate** (e.g., the Transaction aggregate with its state machine)?
2. **Show the actual code implementation** for one of the services?
3. **Design the database schema** for the Account aggregate?
4. **Apply this to another domain** (e.g., Healthcare, Insurance, E-commerce)?

Just let me know! 🏦🚀