# Account Service API Guide

## Base URL

```
http://localhost:8080/api/v1/accounts
```

## Available Endpoints

### 1. Account Management

#### Create Account

```http
POST /api/v1/accounts
Content-Type: application/json

{
  "userId": "550e8400-e29b-41d4-a716-446655440001",
  "branchId": "550e8400-e29b-41d4-a716-446655440010",
  "accountType": "SAVINGS_RESIDENT",
  "initialDeposit": 5000.00,
  "userEmail": "john.doe@example.com",
  "riskLevel": "LOW",
  "createdBy": "admin",
  "authorizedSignatories": ["550e8400-e29b-41d4-a716-446655440001"]
}
```

#### Get Account by ID

```http
GET /api/v1/accounts/{accountId}
```

#### Search Accounts

```http
GET /api/v1/accounts?userId={userId}&status={status}&accountType={type}
```

Query Parameters:

- `userId` (optional): Filter by user ID
- `branchId` (optional): Filter by branch ID
- `status` (optional): Filter by account status
- `accountType` (optional): Filter by account type
- `riskLevel` (optional): Filter by risk level
- `authorizedSignatoryId` (optional): Filter by authorized signatory

### 2. Account Updates

#### Change Account Status

```http
PUT /api/v1/accounts/{accountId}/status
Content-Type: application/json

{
  "status": "SUSPENDED"
}
```

#### Update Risk Level

```http
PUT /api/v1/accounts/{accountId}/risk-level
Content-Type: application/json

{
  "riskLevel": "HIGH"
}
```

#### Add Authorized Signatories

```http
PUT /api/v1/accounts/{accountId}/authorized-signatories
Content-Type: application/json

{
  "authorizedSignatories": [
    "550e8400-e29b-41d4-a716-446655440005",
    "550e8400-e29b-41d4-a716-446655440006"
  ]
}
```

### 3. Fund Transfers

#### Transfer Funds

```http
POST /api/v1/accounts/transfers
Content-Type: application/json

{
  "fromAccountId": "550e8400-e29b-41d4-a716-446655440100",
  "toAccountId": "550e8400-e29b-41d4-a716-446655440101",
  "amount": 1000.00,
  "initiatedBy": "john.doe@example.com",
  "reference": "Payment for invoice #12345",
  "channelType": "NET_BANKING"
}
```

### 4. Transaction History

#### Download Transaction History PDF

```http
GET /api/v1/accounts/history/pdf?email={email}&from={fromDate}&to={toDate}
```

Query Parameters:

- `email` (required): User email address
- `from` (optional): Start date in ISO 8601 format (default: 30 days ago)
- `to` (optional): End date in ISO 8601 format (default: now)

#### Email Transaction History

```http
POST /api/v1/accounts/history/email
Content-Type: application/json

{
  "email": "john.doe@example.com",
  "from": "2026-02-01T00:00:00Z",
  "to": "2026-03-05T23:59:59Z"
}
```

## Enum Values

### AccountType

- `SAVINGS_RESIDENT`
- `SAVINGS_SALARY`
- `CURRENT_BUSINESS`
- `TERM_FIXED_DEPOSIT`
- `TERM_RECURRING_DEPOSIT`
- `LOAN`

### AccountStatus

- `ACTIVE`
- `SUSPENDED`
- `FROZEN`
- `PENDING_KYC`
- `CLOSED`

### RiskLevel

- `LOW`
- `MEDIUM`
- `HIGH`

### ChannelType

- `ATM`
- `UPI`
- `NET_BANKING`
- `CASH_DEPOSIT`

## Sample UUIDs for Testing

### Users

- User 1: `550e8400-e29b-41d4-a716-446655440001`
- User 2: `550e8400-e29b-41d4-a716-446655440002`
- User 3: `550e8400-e29b-41d4-a716-446655440003`
- User 4: `550e8400-e29b-41d4-a716-446655440004`

### Branches

- Branch 1: `550e8400-e29b-41d4-a716-446655440010`
- Branch 2: `550e8400-e29b-41d4-a716-446655440011`

### Accounts (use after creation)

- Account 1: `550e8400-e29b-41d4-a716-446655440100`
- Account 2: `550e8400-e29b-41d4-a716-446655440101`

## Quick Start

1. **Import the Postman Collection**

   - Import `account-service-api-collection.json` into Postman or Thunder Client

2. **Run cURL Examples**

   ```bash
   # On Linux/Mac
   chmod +x account-service-curl-examples.sh
   ./account-service-curl-examples.sh

   # On Windows (Git Bash)
   bash account-service-curl-examples.sh
   ```

3. **Test Individual Endpoints**
   - Use the examples above
   - Replace UUIDs with actual values from your database
   - Update email addresses as needed

## Testing Workflow

1. **Create Branch** (if not exists in DB)
2. **Create Account** - Save the returned `accountId`
3. **Get Account** - Verify creation
4. **Update Account** - Change status, risk level, etc.
5. **Create Second Account** - For transfer testing
6. **Transfer Funds** - Test fund transfers
7. **Download History** - Get transaction PDF
8. **Email History** - Send history via email

## Notes

- All UUIDs must be valid UUID v4 format
- Amounts are in decimal format with 2-4 decimal places
- Dates must be in ISO 8601 format (e.g., `2026-03-05T21:30:00Z`)
- Email addresses must be valid format
- Initial deposit must be >= 0.00
