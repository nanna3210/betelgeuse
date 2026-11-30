# Sri Bank Account Service - Database Schema Documentation

## Overview

The Account Service database consists of **11 tables** organized into 4 main functional areas:

1. **Core Banking** - Branches and Accounts
2. **Transactions** - Fund Transfers and Categories
3. **Customer Features** - Beneficiaries and Scheduled Transfers
4. **Governance** - Transaction Limits and Audit Logs

---

## Table of Contents

1. [Core Tables](#core-tables)
2. [Transaction Tables](#transaction-tables)
3. [Feature Tables](#feature-tables)
4. [Governance Tables](#governance-tables)
5. [Relationships](#relationships)
6. [Entity Relationship Diagrams](#entity-relationship-diagrams)

---

## Core Tables

### 1. branch

**Purpose**: Store bank branch information

| Column    | Type         | Constraints | Description                                |
| --------- | ------------ | ----------- | ------------------------------------------ |
| id        | BINARY(16)   | PRIMARY KEY | Unique branch identifier (UUID)            |
| tenant_id | VARCHAR(64)  | NOT NULL    | Multi-tenancy support                      |
| name      | VARCHAR(128) | NOT NULL    | Branch name (e.g., "Main Branch - Mumbai") |
| ifsc_code | VARCHAR(16)  | NOT NULL    | Indian Financial System Code               |

**Indexes**: PRIMARY KEY on id

**Sample Data**:

```
550e8400-e29b-41d4-a716-446655440010 | Main Branch - Mumbai | SRIB0001234
550e8400-e29b-41d4-a716-446655440011 | Bangalore Branch     | SRIB0001235
```

---

### 2. account

**Purpose**: Store customer bank accounts

| Column              | Type          | Constraints      | Description                              |
| ------------------- | ------------- | ---------------- | ---------------------------------------- |
| id                  | BINARY(16)    | PRIMARY KEY      | Internal account ID (UUID)               |
| account_number      | VARCHAR(64)   | UNIQUE, NOT NULL | Customer-facing account number           |
| user_id             | BINARY(16)    | NOT NULL         | Reference to user in User Service        |
| branch_id           | BINARY(16)    | FK → branch.id   | Home branch                              |
| account_type        | ENUM          | NOT NULL         | SAVINGS_RESIDENT, CURRENT_BUSINESS, etc. |
| status              | ENUM          | NOT NULL         | ACTIVE, SUSPENDED, FROZEN, etc.          |
| current_balance     | DECIMAL(19,4) | NOT NULL         | Current account balance                  |
| version             | BIGINT        | NOT NULL         | Optimistic locking version               |
| risk_level          | ENUM          | NOT NULL         | LOW, MEDIUM, HIGH                        |
| created_by          | VARCHAR(64)   | NOT NULL         | Who created the account                  |
| created_at          | DATETIME(6)   | NOT NULL         | Creation timestamp                       |
| updated_at          | DATETIME(6)   | NOT NULL         | Last update timestamp                    |
| user_email          | VARCHAR(255)  | NOT NULL         | Cached user email                        |
| user_full_name      | VARCHAR(200)  | NULL             | Cached user full name                    |
| account_nickname    | VARCHAR(100)  | NULL             | User-defined nickname                    |
| last_transaction_at | DATETIME(6)   | NULL             | Last transaction timestamp               |
| last_login_at       | DATETIME(6)   | NULL             | Last login timestamp                     |
| deleted_at          | DATETIME(6)   | NULL             | Soft delete timestamp                    |
| deleted_by          | VARCHAR(200)  | NULL             | Who deleted the account                  |

**Indexes**:

- PRIMARY KEY on id
- UNIQUE on account_number
- INDEX on branch_id (FK)
- INDEX on user_full_name
- INDEX on deleted_at
- INDEX on last_transaction_at

**Account Types**:

- SAVINGS_RESIDENT
- SAVINGS_SALARY
- CURRENT_BUSINESS
- TERM_FIXED_DEPOSIT
- TERM_RECURRING_DEPOSIT
- LOAN

**Account Status**:

- ACTIVE
- SUSPENDED
- FROZEN
- PENDING_KYC
- CLOSED

**Risk Levels**:

- LOW
- MEDIUM
- HIGH

---

### 3. account_authorized_signatory

**Purpose**: Many-to-many relationship for authorized signatories

| Column     | Type       | Constraints         | Description       |
| ---------- | ---------- | ------------------- | ----------------- |
| account_id | BINARY(16) | PK, FK → account.id | Account reference |
| user_id    | BINARY(16) | PK                  | User who can sign |

**Indexes**: Composite PRIMARY KEY on (account_id, user_id)

---

### 4. account_status_history

**Purpose**: Audit trail for account status changes

| Column     | Type        | Constraints     | Description         |
| ---------- | ----------- | --------------- | ------------------- |
| id         | BINARY(16)  | PRIMARY KEY     | History record ID   |
| account_id | BINARY(16)  | FK → account.id | Account reference   |
| old_status | VARCHAR(16) | NULL            | Previous status     |
| new_status | VARCHAR(16) | NOT NULL        | New status          |
| changed_at | TIMESTAMP   | NOT NULL        | When status changed |

**Indexes**:

- PRIMARY KEY on id
- INDEX on account_id (FK)

---

## Transaction Tables

### 5. transaction_category

**Purpose**: Categorize transactions for better tracking

| Column      | Type         | Constraints      | Description                |
| ----------- | ------------ | ---------------- | -------------------------- |
| id          | BINARY(16)   | PRIMARY KEY      | Category ID                |
| name        | VARCHAR(50)  | UNIQUE, NOT NULL | Category name (e.g., RENT) |
| description | VARCHAR(200) | NULL             | Category description       |
| icon        | VARCHAR(50)  | NULL             | Icon name for UI           |
| color       | VARCHAR(20)  | NULL             | Color code for UI          |
| is_system   | BOOLEAN      | NOT NULL         | System vs custom category  |
| created_at  | DATETIME(6)  | NOT NULL         | Creation timestamp         |

**Indexes**:

- PRIMARY KEY on id
- UNIQUE on name

**Built-in Categories** (15 total):

```
SALARY, RENT, UTILITIES, GROCERIES, ENTERTAINMENT
HEALTHCARE, EDUCATION, TRANSPORT, INVESTMENT
LOAN_PAYMENT, INSURANCE, SHOPPING, DINING, TRAVEL, OTHER
```

---

### 6. fund_transfer

**Purpose**: Record all money transfers between accounts

| Column            | Type          | Constraints                  | Description           |
| ----------------- | ------------- | ---------------------------- | --------------------- |
| id                | BINARY(16)    | PRIMARY KEY                  | Transfer ID           |
| from_account_id   | BINARY(16)    | NOT NULL                     | Source account        |
| to_account_id     | BINARY(16)    | NOT NULL                     | Destination account   |
| amount            | DECIMAL(19,4) | NOT NULL                     | Transfer amount       |
| reference         | VARCHAR(128)  | NULL                         | Transfer reference    |
| category_id       | BINARY(16)    | FK → transaction_category.id | Transaction category  |
| notes             | VARCHAR(500)  | NULL                         | Additional notes      |
| initiated_by      | VARCHAR(64)   | NULL                         | Who initiated (email) |
| initiated_by_name | VARCHAR(200)  | NULL                         | Cached initiator name |
| channel           | ENUM          | NOT NULL                     | Transfer channel      |
| status            | ENUM          | NOT NULL                     | Transfer status       |
| created_at        | DATETIME(6)   | NOT NULL                     | Transfer timestamp    |

**Indexes**:

- PRIMARY KEY on id
- INDEX on category_id (FK)

**Channel Types**:

- ATM
- UPI
- NET_BANKING
- CASH_DEPOSIT

**Transfer Status**:

- PENDING
- COMPLETED
- FAILED

---

## Feature Tables

### 7. beneficiary

**Purpose**: Store frequently used transfer recipients

| Column                     | Type         | Constraints     | Description           |
| -------------------------- | ------------ | --------------- | --------------------- |
| id                         | BINARY(16)   | PRIMARY KEY     | Beneficiary ID        |
| account_id                 | BINARY(16)   | FK → account.id | Owner account         |
| beneficiary_name           | VARCHAR(200) | NOT NULL        | Beneficiary full name |
| beneficiary_account_number | VARCHAR(64)  | NOT NULL        | Beneficiary account   |
| beneficiary_ifsc_code      | VARCHAR(16)  | NULL            | Beneficiary IFSC      |
| beneficiary_bank_name      | VARCHAR(200) | NULL            | Beneficiary bank      |
| nickname                   | VARCHAR(100) | NULL            | Friendly nickname     |
| is_active                  | BOOLEAN      | NOT NULL        | Active status         |
| created_at                 | DATETIME(6)  | NOT NULL        | Creation timestamp    |
| updated_at                 | DATETIME(6)  | NOT NULL        | Last update           |
| deleted_at                 | DATETIME(6)  | NULL            | Soft delete timestamp |
| deleted_by                 | VARCHAR(200) | NULL            | Who deleted           |

**Indexes**:

- PRIMARY KEY on id
- INDEX on (account_id, is_active)
- INDEX on beneficiary_account_number
- INDEX on deleted_at

---

### 8. scheduled_transfer

**Purpose**: Recurring automatic transfers

| Column              | Type          | Constraints                  | Description          |
| ------------------- | ------------- | ---------------------------- | -------------------- |
| id                  | BINARY(16)    | PRIMARY KEY                  | Schedule ID          |
| from_account_id     | BINARY(16)    | FK → account.id              | Source account       |
| to_account_id       | BINARY(16)    | FK → account.id              | Destination account  |
| amount              | DECIMAL(19,4) | NOT NULL                     | Transfer amount      |
| reference           | VARCHAR(128)  | NULL                         | Transfer reference   |
| category_id         | BINARY(16)    | FK → transaction_category.id | Category             |
| notes               | VARCHAR(500)  | NULL                         | Additional notes     |
| channel_type        | ENUM          | NOT NULL                     | Transfer channel     |
| frequency           | ENUM          | NOT NULL                     | Recurrence frequency |
| start_date          | DATE          | NOT NULL                     | Start date           |
| end_date            | DATE          | NULL                         | End date (optional)  |
| next_execution_date | DATE          | NOT NULL                     | Next run date        |
| last_execution_date | DATE          | NULL                         | Last run date        |
| execution_count     | INT           | NOT NULL                     | Times executed       |
| status              | ENUM          | NOT NULL                     | Schedule status      |
| created_by          | VARCHAR(200)  | NOT NULL                     | Creator              |
| created_at          | DATETIME(6)   | NOT NULL                     | Creation timestamp   |
| updated_at          | DATETIME(6)   | NOT NULL                     | Last update          |

**Indexes**:

- PRIMARY KEY on id
- INDEX on (status, next_execution_date)
- INDEX on (from_account_id, status)

**Frequency Types**:

- ONCE
- DAILY
- WEEKLY
- MONTHLY
- YEARLY

**Schedule Status**:

- ACTIVE
- PAUSED
- COMPLETED
- CANCELLED

---

## Governance Tables

### 9. transaction_limit

**Purpose**: Set transfer limits per account and channel

| Column                | Type          | Constraints     | Description           |
| --------------------- | ------------- | --------------- | --------------------- |
| id                    | BINARY(16)    | PRIMARY KEY     | Limit ID              |
| account_id            | BINARY(16)    | FK → account.id | Account reference     |
| channel_type          | ENUM          | NOT NULL        | Channel type          |
| daily_limit           | DECIMAL(19,4) | NOT NULL        | Daily limit           |
| per_transaction_limit | DECIMAL(19,4) | NOT NULL        | Per-transaction limit |
| monthly_limit         | DECIMAL(19,4) | NULL            | Monthly limit         |
| is_active             | BOOLEAN       | NOT NULL        | Active status         |
| created_at            | DATETIME(6)   | NOT NULL        | Creation timestamp    |
| updated_at            | DATETIME(6)   | NOT NULL        | Last update           |

**Indexes**:

- PRIMARY KEY on id
- UNIQUE on (account_id, channel_type)
- INDEX on (account_id, is_active)

**Default Limits**:

```
Savings Account:
  NET_BANKING: ₹50K/txn, ₹100K/day, ₹10L/month
  UPI: ₹100K/txn, ₹100K/day, ₹10L/month
  ATM: ₹10K/txn, ₹25K/day, ₹2.5L/month

Business Account:
  NET_BANKING: ₹200K/txn, ₹500K/day, ₹50L/month
  UPI: ₹100K/txn, ₹100K/day, ₹10L/month
  ATM: ₹10K/txn, ₹25K/day, ₹2.5L/month
```

---

### 10. audit_log

**Purpose**: Comprehensive audit trail for all changes

| Column          | Type         | Constraints | Description                           |
| --------------- | ------------ | ----------- | ------------------------------------- |
| id              | BINARY(16)   | PRIMARY KEY | Log entry ID                          |
| entity_type     | VARCHAR(50)  | NOT NULL    | Entity type (ACCOUNT, TRANSFER, etc.) |
| entity_id       | BINARY(16)   | NOT NULL    | Entity ID                             |
| action          | VARCHAR(50)  | NOT NULL    | Action performed                      |
| performed_by    | VARCHAR(200) | NOT NULL    | Who performed                         |
| performed_by_id | BINARY(16)   | NULL        | User ID                               |
| old_values      | JSON         | NULL        | Previous values                       |
| new_values      | JSON         | NULL        | New values                            |
| ip_address      | VARCHAR(45)  | NULL        | IP address                            |
| user_agent      | VARCHAR(500) | NULL        | User agent                            |
| created_at      | DATETIME(6)  | NOT NULL    | Timestamp                             |

**Indexes**:

- PRIMARY KEY on id
- INDEX on (entity_type, entity_id)
- INDEX on performed_by_id
- INDEX on created_at
- INDEX on action

---

### 11. flyway_schema_history

**Purpose**: Track database migrations (managed by Flyway)

| Column         | Type          | Description           |
| -------------- | ------------- | --------------------- |
| installed_rank | INT           | Migration order       |
| version        | VARCHAR(50)   | Migration version     |
| description    | VARCHAR(200)  | Migration description |
| type           | VARCHAR(20)   | Migration type        |
| script         | VARCHAR(1000) | Script name           |
| checksum       | INT           | Script checksum       |
| installed_by   | VARCHAR(100)  | Who ran migration     |
| installed_on   | TIMESTAMP     | When ran              |
| execution_time | INT           | Execution time (ms)   |
| success        | BOOLEAN       | Success status        |

---

## Relationships

### One-to-Many Relationships

1. **branch → account**

   - One branch has many accounts
   - FK: account.branch_id → branch.id

2. **account → account_status_history**

   - One account has many status changes
   - FK: account_status_history.account_id → account.id

3. **account → beneficiary**

   - One account has many beneficiaries
   - FK: beneficiary.account_id → account.id

4. **account → transaction_limit**

   - One account has multiple limits (per channel)
   - FK: transaction_limit.account_id → account.id

5. **account → scheduled_transfer (from)**

   - One account can have many scheduled transfers
   - FK: scheduled_transfer.from_account_id → account.id

6. **account → scheduled_transfer (to)**

   - One account can receive many scheduled transfers
   - FK: scheduled_transfer.to_account_id → account.id

7. **transaction_category → fund_transfer**

   - One category has many transfers
   - FK: fund_transfer.category_id → transaction_category.id

8. **transaction_category → scheduled_transfer**
   - One category has many scheduled transfers
   - FK: scheduled_transfer.category_id → transaction_category.id

### Many-to-Many Relationships

1. **account ↔ user (authorized signatories)**
   - Many accounts can have many authorized users
   - Junction table: account_authorized_signatory

### Self-Referencing Relationships

1. **account → account (fund transfers)**
   - Accounts transfer to other accounts
   - fund_transfer.from_account_id → account.id
   - fund_transfer.to_account_id → account.id

---

## Data Flow Examples

### Example 1: Creating an Account

```
1. User Service creates user → user_id
2. Account Service receives request with user_id
3. Insert into branch (if new)
4. Insert into account with branch_id and user_id
5. Auto-create transaction_limit records (3 per account)
6. Insert into audit_log
```

### Example 2: Fund Transfer

```
1. Validate from_account exists and is ACTIVE
2. Validate to_account exists
3. Check transaction_limit for channel
4. Check current_balance >= amount
5. Insert into fund_transfer
6. Update account.current_balance (both accounts)
7. Update account.last_transaction_at
8. Insert into audit_log
```

### Example 3: Scheduled Transfer Execution

```
1. Query scheduled_transfer WHERE status='ACTIVE' AND next_execution_date=TODAY
2. For each schedule:
   a. Create fund_transfer
   b. Update execution_count
   c. Update last_execution_date
   d. Calculate and set next_execution_date
   e. Insert into audit_log
```

---

## Entity Relationship Diagrams

### Complete ER Diagram (All Tables)

```mermaid
erDiagram
    branch ||--o{ account : "has"
    account ||--o{ account_status_history : "tracks"
    account ||--o{ account_authorized_signatory : "has"
    account ||--o{ beneficiary : "owns"
    account ||--o{ transaction_limit : "has"
    account ||--o{ scheduled_transfer : "initiates"
    account ||--o{ scheduled_transfer : "receives"
    account ||--o{ fund_transfer : "sends"
    account ||--o{ fund_transfer : "receives"
    transaction_category ||--o{ fund_transfer : "categorizes"
    transaction_category ||--o{ scheduled_transfer : "categorizes"

    branch {
        BINARY(16) id PK
        VARCHAR(64) tenant_id
        VARCHAR(128) name
        VARCHAR(16) ifsc_code
    }

    account {
        BINARY(16) id PK
        VARCHAR(64) account_number UK
        BINARY(16) user_id
        BINARY(16) branch_id FK
        ENUM account_type
        ENUM status
        DECIMAL(19,4) current_balance
        BIGINT version
        ENUM risk_level
        VARCHAR(64) created_by
        DATETIME(6) created_at
        DATETIME(6) updated_at
        VARCHAR(255) user_email
        VARCHAR(200) user_full_name
        VARCHAR(100) account_nickname
        DATETIME(6) last_transaction_at
        DATETIME(6) last_login_at
        DATETIME(6) deleted_at
        VARCHAR(200) deleted_by
    }

    account_status_history {
        BINARY(16) id PK
        BINARY(16) account_id FK
        VARCHAR(16) old_status
        VARCHAR(16) new_status
        TIMESTAMP changed_at
    }

    account_authorized_signatory {
        BINARY(16) account_id PK,FK
        BINARY(16) user_id PK
    }

    beneficiary {
        BINARY(16) id PK
        BINARY(16) account_id FK
        VARCHAR(200) beneficiary_name
        VARCHAR(64) beneficiary_account_number
        VARCHAR(16) beneficiary_ifsc_code
        VARCHAR(200) beneficiary_bank_name
        VARCHAR(100) nickname
        BOOLEAN is_active
        DATETIME(6) created_at
        DATETIME(6) updated_at
        DATETIME(6) deleted_at
        VARCHAR(200) deleted_by
    }

    transaction_category {
        BINARY(16) id PK
        VARCHAR(50) name UK
        VARCHAR(200) description
        VARCHAR(50) icon
        VARCHAR(20) color
        BOOLEAN is_system
        DATETIME(6) created_at
    }

    fund_transfer {
        BINARY(16) id PK
        BINARY(16) from_account_id
        BINARY(16) to_account_id
        DECIMAL(19,4) amount
        VARCHAR(128) reference
        BINARY(16) category_id FK
        VARCHAR(500) notes
        VARCHAR(64) initiated_by
        VARCHAR(200) initiated_by_name
        ENUM channel
        ENUM status
        DATETIME(6) created_at
    }

    scheduled_transfer {
        BINARY(16) id PK
        BINARY(16) from_account_id FK
        BINARY(16) to_account_id FK
        DECIMAL(19,4) amount
        VARCHAR(128) reference
        BINARY(16) category_id FK
        VARCHAR(500) notes
        ENUM channel_type
        ENUM frequency
        DATE start_date
        DATE end_date
        DATE next_execution_date
        DATE last_execution_date
        INT execution_count
        ENUM status
        VARCHAR(200) created_by
        DATETIME(6) created_at
        DATETIME(6) updated_at
    }

    transaction_limit {
        BINARY(16) id PK
        BINARY(16) account_id FK
        ENUM channel_type
        DECIMAL(19,4) daily_limit
        DECIMAL(19,4) per_transaction_limit
        DECIMAL(19,4) monthly_limit
        BOOLEAN is_active
        DATETIME(6) created_at
        DATETIME(6) updated_at
    }
```

---

### Core Banking Structure

```mermaid
erDiagram
    branch ||--o{ account : "home_branch"
    account ||--o{ account_status_history : "status_changes"
    account ||--o{ account_authorized_signatory : "signatories"

    branch {
        BINARY(16) id PK "Branch UUID"
        VARCHAR(64) tenant_id "Multi-tenancy"
        VARCHAR(128) name "Branch Name"
        VARCHAR(16) ifsc_code "IFSC Code"
    }

    account {
        BINARY(16) id PK "Internal UUID"
        VARCHAR(64) account_number UK "Customer-facing"
        BINARY(16) user_id "User Service ref"
        BINARY(16) branch_id FK "Home branch"
        ENUM account_type "Account type"
        ENUM status "ACTIVE/SUSPENDED"
        DECIMAL current_balance "Balance"
        VARCHAR user_full_name "Cached name"
        VARCHAR account_nickname "User nickname"
    }

    account_status_history {
        BINARY(16) id PK
        BINARY(16) account_id FK
        VARCHAR old_status
        VARCHAR new_status
        TIMESTAMP changed_at
    }

    account_authorized_signatory {
        BINARY(16) account_id PK,FK
        BINARY(16) user_id PK
    }
```

---

### Transaction Flow

```mermaid
erDiagram
    account ||--o{ fund_transfer : "sends_from"
    account ||--o{ fund_transfer : "receives_to"
    transaction_category ||--o{ fund_transfer : "categorizes"

    account {
        BINARY(16) id PK
        VARCHAR account_number
        DECIMAL current_balance
        VARCHAR user_full_name
    }

    fund_transfer {
        BINARY(16) id PK
        BINARY(16) from_account_id "Source"
        BINARY(16) to_account_id "Destination"
        DECIMAL amount "Transfer amount"
        BINARY(16) category_id FK "Category"
        VARCHAR reference "Reference"
        VARCHAR notes "Notes"
        ENUM channel "NET_BANKING/UPI/ATM"
        ENUM status "COMPLETED/PENDING"
        VARCHAR initiated_by_name "Who initiated"
        DATETIME created_at "When"
    }

    transaction_category {
        BINARY(16) id PK
        VARCHAR name UK "RENT/GROCERIES"
        VARCHAR icon "UI icon"
        VARCHAR color "UI color"
        BOOLEAN is_system "System category"
    }
```

---

### Customer Features

```mermaid
erDiagram
    account ||--o{ beneficiary : "has_beneficiaries"
    account ||--o{ scheduled_transfer : "schedules_from"
    account ||--o{ scheduled_transfer : "schedules_to"
    transaction_category ||--o{ scheduled_transfer : "categorizes"

    account {
        BINARY(16) id PK
        VARCHAR account_number
        VARCHAR user_full_name
    }

    beneficiary {
        BINARY(16) id PK
        BINARY(16) account_id FK "Owner"
        VARCHAR beneficiary_name "Name"
        VARCHAR beneficiary_account_number "Account"
        VARCHAR beneficiary_ifsc_code "IFSC"
        VARCHAR nickname "Friendly name"
        BOOLEAN is_active "Active"
        DATETIME deleted_at "Soft delete"
    }

    scheduled_transfer {
        BINARY(16) id PK
        BINARY(16) from_account_id FK "Source"
        BINARY(16) to_account_id FK "Destination"
        DECIMAL amount "Amount"
        BINARY(16) category_id FK "Category"
        ENUM frequency "DAILY/WEEKLY/MONTHLY"
        DATE next_execution_date "Next run"
        INT execution_count "Times run"
        ENUM status "ACTIVE/PAUSED"
    }

    transaction_category {
        BINARY(16) id PK
        VARCHAR name "Category name"
    }
```

---

### Governance & Limits

```mermaid
erDiagram
    account ||--o{ transaction_limit : "has_limits"

    account {
        BINARY(16) id PK
        VARCHAR account_number
        ENUM account_type
        VARCHAR user_full_name
    }

    transaction_limit {
        BINARY(16) id PK
        BINARY(16) account_id FK
        ENUM channel_type "NET_BANKING/UPI/ATM"
        DECIMAL daily_limit "Daily max"
        DECIMAL per_transaction_limit "Per txn max"
        DECIMAL monthly_limit "Monthly max"
        BOOLEAN is_active "Active"
    }
```

---

### Audit Trail

```mermaid
erDiagram
    audit_log {
        BINARY(16) id PK
        VARCHAR entity_type "ACCOUNT/TRANSFER"
        BINARY(16) entity_id "Entity UUID"
        VARCHAR action "CREATE/UPDATE/DELETE"
        VARCHAR performed_by "Who"
        BINARY(16) performed_by_id "User UUID"
        JSON old_values "Before"
        JSON new_values "After"
        VARCHAR ip_address "IP"
        VARCHAR user_agent "Browser"
        DATETIME created_at "When"
    }
```

---

## Data Flow Diagrams

### Fund Transfer Flow

```mermaid
flowchart TD
    A[User initiates transfer] --> B{Check from_account}
    B -->|Not found| C[Error: Account not found]
    B -->|Found| D{Check status}
    D -->|Not ACTIVE| E[Error: Account not active]
    D -->|ACTIVE| F{Check balance}
    F -->|Insufficient| G[Error: Insufficient funds]
    F -->|Sufficient| H{Check limits}
    H -->|Exceeds| I[Error: Limit exceeded]
    H -->|Within limits| J[Create fund_transfer]
    J --> K[Update from_account balance]
    K --> L[Update to_account balance]
    L --> M[Update last_transaction_at]
    M --> N[Create audit_log]
    N --> O[Return success]
```

---

### Scheduled Transfer Execution

```mermaid
flowchart TD
    A[Cron job runs daily] --> B[Query scheduled_transfer]
    B --> C{status=ACTIVE AND next_execution_date=TODAY}
    C -->|No records| D[End]
    C -->|Found records| E[For each schedule]
    E --> F{Check from_account balance}
    F -->|Insufficient| G[Mark as FAILED]
    F -->|Sufficient| H[Create fund_transfer]
    H --> I[Update balances]
    I --> J[Increment execution_count]
    J --> K[Update last_execution_date]
    K --> L{Calculate next_execution_date}
    L -->|DAILY| M[+1 day]
    L -->|WEEKLY| N[+7 days]
    L -->|MONTHLY| O[+1 month]
    M --> P[Create audit_log]
    N --> P
    O --> P
    P --> Q{More schedules?}
    Q -->|Yes| E
    Q -->|No| D
```

---

### Account Creation Flow

```mermaid
flowchart TD
    A[User Service creates user] --> B[Returns user_id]
    B --> C[Account Service receives request]
    C --> D{Branch exists?}
    D -->|No| E[Create branch]
    D -->|Yes| F[Use existing branch]
    E --> F
    F --> G[Generate account_number]
    G --> H[Create account record]
    H --> I[Create transaction_limit NET_BANKING]
    I --> J[Create transaction_limit UPI]
    J --> K[Create transaction_limit ATM]
    K --> L[Create audit_log]
    L --> M[Return account details]
```

---

## Database Views

### v_account_display

**Purpose**: Show accounts with readable UUIDs and joined data

```sql
SELECT
    format_uuid(a.id) as account_id,
    a.account_number,
    a.account_nickname,
    format_uuid(a.user_id) as user_id,
    a.user_email,
    a.user_full_name,
    format_uuid(a.branch_id) as branch_id,
    b.name as branch_name,
    b.ifsc_code,
    a.account_type,
    a.status,
    a.current_balance,
    a.risk_level,
    a.created_at,
    a.updated_at
FROM account a
LEFT JOIN branch b ON a.branch_id = b.id
```

---

### v_fund_transfer_display

**Purpose**: Show transfers with user names and categories

```sql
SELECT
    format_uuid(ft.id) as transfer_id,
    format_uuid(ft.from_account_id) as from_account_id,
    fa.account_number as from_account_number,
    fa.user_full_name as from_user_name,
    format_uuid(ft.to_account_id) as to_account_id,
    ta.account_number as to_account_number,
    ta.user_full_name as to_user_name,
    ft.amount,
    ft.reference,
    tc.name as category_name,
    tc.icon as category_icon,
    tc.color as category_color,
    ft.notes,
    ft.initiated_by,
    ft.initiated_by_name,
    ft.channel as channel_type,
    ft.status,
    ft.created_at
FROM fund_transfer ft
LEFT JOIN account fa ON ft.from_account_id = fa.id
LEFT JOIN account ta ON ft.to_account_id = ta.id
LEFT JOIN transaction_category tc ON ft.category_id = tc.id
```

---

## Key Design Decisions

### 1. UUID vs BIGINT

**Decision**: Use BINARY(16) UUID  
**Reason**: Microservices architecture, distributed ID generation, security

### 2. Dual Identifiers

**Decision**: UUID (id) + VARCHAR (account_number)  
**Reason**: Internal UUID for system, readable account_number for customers

### 3. Cached User Data

**Decision**: Store user_full_name and user_email in account table  
**Reason**: Avoid cross-service calls for display, eventual consistency acceptable

### 4. Soft Delete

**Decision**: Use deleted_at timestamp instead of hard delete  
**Reason**: Audit compliance, data recovery, regulatory requirements

### 5. Optimistic Locking

**Decision**: Use version column in account table  
**Reason**: Prevent concurrent balance updates, ensure data consistency

### 6. ENUM vs VARCHAR

**Decision**: Use ENUM for fixed values (status, account_type, channel)  
**Reason**: Data integrity, smaller storage, better performance

### 7. Transaction Categories

**Decision**: Separate table with system and custom categories  
**Reason**: Extensibility, UI customization, reporting flexibility

### 8. Transaction Limits

**Decision**: Per-account, per-channel limits  
**Reason**: Regulatory compliance, fraud prevention, risk management

---

## Performance Considerations

### Indexes Strategy

1. **Primary Keys**: All tables have UUID primary keys
2. **Foreign Keys**: All FK columns are indexed
3. **Search Columns**: user_full_name, account_number, created_at
4. **Composite Indexes**: (account_id, is_active), (status, next_execution_date)

### Query Optimization

1. **Use Views**: For display queries with JOINs
2. **Use Raw Tables**: For bulk operations and updates
3. **Pagination**: Always use LIMIT and OFFSET for large result sets
4. **Date Ranges**: Always include date filters for transaction queries

### Caching Strategy

1. **User Names**: Cached in account table (updated via events)
2. **Branch Data**: Rarely changes, can be cached in application
3. **Categories**: Static data, cache in application memory
4. **Limits**: Cache per account, invalidate on update

---

## Security Considerations

### 1. Non-Enumerable IDs

- UUIDs prevent account enumeration attacks
- Cannot guess next account ID

### 2. Soft Delete

- Deleted accounts remain in database
- Can be recovered if needed
- Audit trail preserved

### 3. Audit Logging

- All changes tracked with who, what, when
- IP address and user agent recorded
- Old and new values stored in JSON

### 4. Transaction Limits

- Prevent unauthorized large transfers
- Per-channel limits for granular control
- Can be adjusted per account

### 5. Optimistic Locking

- Prevents race conditions on balance updates
- Version column ensures consistency

---

## Maintenance Queries

### Check Database Health

```sql
-- Table sizes
SELECT
    table_name,
    ROUND(((data_length + index_length) / 1024 / 1024), 2) AS size_mb
FROM information_schema.TABLES
WHERE table_schema = 'sribank_account'
ORDER BY (data_length + index_length) DESC;

-- Record counts
SELECT 'accounts' as table_name, COUNT(*) as count FROM account
UNION ALL SELECT 'transfers', COUNT(*) FROM fund_transfer
UNION ALL SELECT 'beneficiaries', COUNT(*) FROM beneficiary
UNION ALL SELECT 'scheduled', COUNT(*) FROM scheduled_transfer
UNION ALL SELECT 'limits', COUNT(*) FROM transaction_limit
UNION ALL SELECT 'audit_logs', COUNT(*) FROM audit_log;
```

### Find Inactive Accounts

```sql
SELECT
    account_number,
    user_full_name,
    last_transaction_at,
    DATEDIFF(NOW(), last_transaction_at) as days_inactive
FROM account
WHERE deleted_at IS NULL
AND last_transaction_at < DATE_SUB(NOW(), INTERVAL 90 DAY)
ORDER BY last_transaction_at;
```

### Monitor Transfer Volume

```sql
SELECT
    DATE(created_at) as date,
    channel,
    COUNT(*) as transfer_count,
    SUM(amount) as total_amount
FROM fund_transfer
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
GROUP BY DATE(created_at), channel
ORDER BY date DESC, channel;
```

---

## Conclusion

This database schema is designed for:

- ✅ **Scalability**: UUID-based, microservices-ready
- ✅ **Security**: Non-enumerable IDs, audit trails, limits
- ✅ **Flexibility**: Categories, beneficiaries, scheduled transfers
- ✅ **Compliance**: Audit logs, soft deletes, transaction history
- ✅ **Performance**: Proper indexes, views, caching strategy
- ✅ **Maintainability**: Clear relationships, documentation, helper views

**Total Tables**: 11  
**Total Views**: 6  
**Total Indexes**: 25+  
**Migration Version**: V6

---

_Last Updated: March 6, 2026_  
_Database Version: 6_  
_Schema: sribank_account_
