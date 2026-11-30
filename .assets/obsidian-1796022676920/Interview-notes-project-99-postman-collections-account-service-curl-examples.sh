#!/bin/bash
# Sri Bank Account Service - cURL Examples
# Base URL
BASE_URL="http://localhost:8080/api/v1/accounts"

echo "=== Sri Bank Account Service API Examples ==="
echo ""

# 1. Create a Savings Account
echo "1. Creating a Savings Account..."
curl -X POST "$BASE_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "userId": "550e8400-e29b-41d4-a716-446655440001",
    "branchId": "550e8400-e29b-41d4-a716-446655440010",
    "accountType": "SAVINGS_RESIDENT",
    "initialDeposit": 5000.00,
    "userEmail": "john.doe@example.com",
    "riskLevel": "LOW",
    "createdBy": "admin",
    "authorizedSignatories": ["550e8400-e29b-41d4-a716-446655440001"]
  }'
echo -e "\n"

# 2. Create a Business Account
echo "2. Creating a Business Account..."
curl -X POST "$BASE_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "userId": "550e8400-e29b-41d4-a716-446655440002",
    "branchId": "550e8400-e29b-41d4-a716-446655440010",
    "accountType": "CURRENT_BUSINESS",
    "initialDeposit": 50000.00,
    "userEmail": "business@company.com",
    "riskLevel": "MEDIUM",
    "createdBy": "admin",
    "authorizedSignatories": [
      "550e8400-e29b-41d4-a716-446655440002",
      "550e8400-e29b-41d4-a716-446655440003"
    ]
  }'
echo -e "\n"

# 3. Get All Accounts
echo "3. Getting all accounts..."
curl -X GET "$BASE_URL"
echo -e "\n"

# 4. Get Account by ID (replace with actual ID)
echo "4. Getting account by ID..."
ACCOUNT_ID="550e8400-e29b-41d4-a716-446655440100"
curl -X GET "$BASE_URL/$ACCOUNT_ID"
echo -e "\n"

# 5. Search Accounts by User ID
echo "5. Searching accounts by user ID..."
curl -X GET "$BASE_URL?userId=550e8400-e29b-41d4-a716-446655440001"
echo -e "\n"

# 6. Search Accounts by Status
echo "6. Searching active accounts..."
curl -X GET "$BASE_URL?status=ACTIVE"
echo -e "\n"

# 7. Search Accounts by Type
echo "7. Searching savings accounts..."
curl -X GET "$BASE_URL?accountType=SAVINGS_RESIDENT"
echo -e "\n"

# 8. Change Account Status
echo "8. Changing account status to SUSPENDED..."
curl -X PUT "$BASE_URL/$ACCOUNT_ID/status" \
  -H "Content-Type: application/json" \
  -d '{
    "status": "SUSPENDED"
  }'
echo -e "\n"

# 9. Update Risk Level
echo "9. Updating risk level to HIGH..."
curl -X PUT "$BASE_URL/$ACCOUNT_ID/risk-level" \
  -H "Content-Type: application/json" \
  -d '{
    "riskLevel": "HIGH"
  }'
echo -e "\n"

# 10. Add Authorized Signatories
echo "10. Adding authorized signatories..."
curl -X PUT "$BASE_URL/$ACCOUNT_ID/authorized-signatories" \
  -H "Content-Type: application/json" \
  -d '{
    "authorizedSignatories": [
      "550e8400-e29b-41d4-a716-446655440005",
      "550e8400-e29b-41d4-a716-446655440006"
    ]
  }'
echo -e "\n"

# 11. Transfer Funds via NET_BANKING
echo "11. Transferring funds via NET_BANKING..."
curl -X POST "$BASE_URL/transfers" \
  -H "Content-Type: application/json" \
  -d '{
    "fromAccountId": "550e8400-e29b-41d4-a716-446655440100",
    "toAccountId": "550e8400-e29b-41d4-a716-446655440101",
    "amount": 1000.00,
    "initiatedBy": "john.doe@example.com",
    "reference": "Payment for invoice #12345",
    "channelType": "NET_BANKING"
  }'
echo -e "\n"

# 12. Transfer Funds via UPI
echo "12. Transferring funds via UPI..."
curl -X POST "$BASE_URL/transfers" \
  -H "Content-Type: application/json" \
  -d '{
    "fromAccountId": "550e8400-e29b-41d4-a716-446655440100",
    "toAccountId": "550e8400-e29b-41d4-a716-446655440101",
    "amount": 500.00,
    "initiatedBy": "john.doe@example.com",
    "reference": "Dinner split",
    "channelType": "UPI"
  }'
echo -e "\n"

# 13. Download Transaction History PDF
echo "13. Downloading transaction history PDF..."
curl -X GET "$BASE_URL/history/pdf?email=john.doe@example.com" \
  --output transaction-history.pdf
echo "PDF saved as transaction-history.pdf"
echo -e "\n"

# 14. Download Transaction History PDF with Date Range
echo "14. Downloading transaction history PDF with date range..."
curl -X GET "$BASE_URL/history/pdf?email=john.doe@example.com&from=2026-02-01T00:00:00Z&to=2026-03-05T23:59:59Z" \
  --output transaction-history-range.pdf
echo "PDF saved as transaction-history-range.pdf"
echo -e "\n"

# 15. Email Transaction History
echo "15. Sending transaction history via email..."
curl -X POST "$BASE_URL/history/email" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john.doe@example.com",
    "from": "2026-02-01T00:00:00Z",
    "to": "2026-03-05T23:59:59Z"
  }'
echo -e "\n"

echo "=== All examples completed ==="
