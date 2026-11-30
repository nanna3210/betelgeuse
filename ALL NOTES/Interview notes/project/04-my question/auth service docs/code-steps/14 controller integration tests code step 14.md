---
notion_page_id: 3f5db6aa-17a8-81dd-9217-dfd8a7c63236
---
# 14 Controller Integration Tests Code Step 14

This step adds controller-level HTTP contract integration tests with real MySQL (Testcontainers).

## New test class

- `src/test/java/com/sribank/authservice/integration/AuthHttpContractIntegrationTest.java`

## Stack used

- `@SpringBootTest`
- `@AutoConfigureMockMvc`
- `@Testcontainers` + `MySQLContainer`
- `@DynamicPropertySource` to bind datasource at runtime

## Covered scenarios

1. `register -> /me` contract
- `POST /api/v1/auth/register` returns `201` + token pair
- `GET /api/v1/auth/me` with bearer token returns `200` and user data

2. admin authorization contract
- `GET /api/v1/auth/admin/ping` with USER token returns `403 AUTH_FORBIDDEN`

3. lockout contract
- with test config `max-failed-attempts=3`
- third failed login returns `429`

## Why this is important

- Unit tests validate business logic.
- These tests validate real HTTP behavior, security filter chain, JSON contract, and DB integration together.
