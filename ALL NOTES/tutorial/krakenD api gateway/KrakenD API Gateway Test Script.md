---
notion_page_id: 3f5db6aa-17a8-8170-beda-d7179ba60f80
---
```bash
#!/bin/bash

  

# KrakenD API Gateway Test Script

# This script tests all endpoints exposed through KrakenD

  

echo "====================================="

echo "KrakenD API Gateway Test Script"

echo "====================================="

echo ""

  

GATEWAY_URL="http://localhost:8080"

GATEWAY_HOST="localhost:8080"

  

# Colors for output

RED='\033[0;31m'

GREEN='\033[0;32m'

YELLOW='\033[1;33m'

NC='\033[0m' # No Color

  

# Function to test an endpoint

test_endpoint() {

    local method=$1

    local endpoint=$2

    local description=$3

    local data=$4

    echo -e "${YELLOW}Testing: ${description}${NC}"

    echo "Method: ${method} ${endpoint}"

    if [ -z "$data" ]; then

        response=$(curl -s -w "\nHTTP_STATUS:%{http_code}" -X ${method} "${GATEWAY_URL}${endpoint}")

    else

        response=$(curl -s -w "\nHTTP_STATUS:%{http_code}" -X ${method} \

            -H "Content-Type: application/json" \

            -d "${data}" \

            "${GATEWAY_URL}${endpoint}")

    fi

    http_status=$(echo "$response" | grep "HTTP_STATUS" | cut -d':' -f2)

    body=$(echo "$response" | sed '/HTTP_STATUS/d')

    if [ "$http_status" -ge 200 ] && [ "$http_status" -lt 300 ]; then

        echo -e "${GREEN}✓ Success (${http_status})${NC}"

        echo "Response: ${body}"

    else

        echo -e "${RED}✗ Failed (${http_status})${NC}"

        echo "Response: ${body}"

    fi

    echo ""

    echo "-----------------------------------"

    echo ""

}

  

# Wait for services to be ready

echo "Waiting for services to be ready..."

sleep 5

  

# Test 1: Health Check

test_endpoint "GET" "/health" "Gateway Health Check Aggregation"

  

# Test 2: Get User by ID

test_endpoint "GET" "/api/users/1" "Get User by ID (1)"

  

# Test 3: Get All Users

test_endpoint "GET" "/api/users" "Get All Users"

  

# Test 4: Create User

USER_DATA='{

  "id": 999,

  "name": "Test User",

  "email": "test@example.com",

  "role": "user"

}'

test_endpoint "POST" "/api/users" "Create New User" "${USER_DATA}"

  

# Test 5: Get Orders by ID

test_endpoint "GET" "/api/orders/1" "Get Order by ID (1)"

  

# Test 6: Get All Orders

test_endpoint "GET" "/api/orders" "Get All Orders"

  

# Test 7: Create Order

ORDER_DATA='{

  "id": 999,

  "userId": 1,

  "product": "Test Product",

  "quantity": 5,

  "totalPrice": 100.00

}'

test_endpoint "POST" "/api/orders" "Create New Order" "${ORDER_DATA}"

  

# Test 8: Get All Products

test_endpoint "GET" "/api/products" "Get All Products"

  

# Test 9: Get Product by ID

test_endpoint "GET" "/api/products/1" "Get Product by ID (1)"

  

# Test 10: User Profile (Aggregated endpoint)

test_endpoint "GET" "/api/user-profile/1" "Get User Profile with Orders (Aggregated)"

  

# Test 11: Rate Limiting Test

echo -e "${YELLOW}Testing Rate Limiting (sending 15 requests rapidly)${NC}"

for i in {1..15}; do

    http_code=$(curl -s -o /dev/null -w "%{http_code}" "${GATEWAY_URL}/api/users/1")

    if [ "$http_code" -eq 429 ]; then

        echo -e "${GREEN}✓ Rate limiting working (received 429 on request $i)${NC}"

        break

    fi

done

echo ""

echo "-----------------------------------"

echo ""

  

# Metrics Test

echo -e "${YELLOW}Checking KrakenD Metrics Endpoint${NC}"

metrics_response=$(curl -s -w "\nHTTP_STATUS:%{http_code}" "http://localhost:8090/metrics")

metrics_status=$(echo "$metrics_response" | grep "HTTP_STATUS" | cut -d':' -f2)

  

if [ "$metrics_status" -eq 200 ]; then

    echo -e "${GREEN}✓ Metrics endpoint accessible${NC}"

else

    echo -e "${RED}✗ Metrics endpoint not accessible${NC}"

fi

echo ""

  

echo "====================================="

echo "Test Suite Completed"

echo "====================================="
```