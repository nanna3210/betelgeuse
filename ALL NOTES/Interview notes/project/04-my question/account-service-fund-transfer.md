---
notion_page_id: 3f5db6aa-17a8-81dc-b84a-f875eb5b7df0
---
# Account Service — Fund Transfer Technology Notes

**Current implementation (Spring Boot / Java 17, `account-service` module)**  
- Business logic lives in `TransferFundsUseCase`, which ties into `Account` aggregates and persists `FundTransfer` entities via `FundTransferRepository`.  
- Transfers are implemented purely as internal ledger adjustments inside our own boundaries; we debit the source account, credit the destination account, and record a `FundTransfer` row with `FundTransferStatus`. There is *no direct dependency* on card networks, ACH/NEFT rails, or hardware because the service currently manages balances entirely on our database state.
- Because the service is internal-facing, we can call it from different channels (web portal, mobile app, third-party API) and still use the same ledger logic. Each channel simply calls `/api/v1/accounts/transfer` with `fromAccountId`, `toAccountId`, and `amount`; the service treats them uniformly.

**Platform/technology candidates for future channel integrations**  
- **Card / Debit network:** Could be implemented by adding a connector that publishes a `FundTransferInitiated` event and waits for a switch (Visa/Mastercard/PayNet) to confirm settlement before marking the transfer `COMPLETED`.  
- **Net banking & UPI:** Treated as two flavours of a real-time payment channel; they would call the same use case but might trigger additional checks (2FA, channel-specific limits) before invoking the service.  
- **Cash deposit:** Modeled as a different entry point that would call the fund-transfer API after a teller or ATM confirms cash in the source branch; only the metadata changes (source would be `CASH_DEPOSIT` instead of a user account).  
- **Notifications / auditing:** Our design makes it easy to plug Kafka or messaging later (topic already exists under `services/infra`). The handler that writes to `FundTransfer` can publish the transfer details so downstream settlement/notification services can consume it.

**Why this approach**  
- Keeps all of the transactional semantics in one place, making unit/integration testing straightforward (see `TransferFundsUseCaseTest` and `AccountController`).  
- Enables us to support new payment rails or channels by reusing the same ledger logic and only adding channel-specific validation, without touching the core transfer service.

**Channel-aware handling**  
- Introduced `ChannelType` (`ATM`, `UPI`, `NET_BANKING`, `CASH_DEPOSIT`) so every transfer records which channel initiated it (`FundTransfer.channel` column).  
- Added a `FundTransferChannelStrategy` interface with concrete validators per channel (e.g., ATM capped at ₹50k, UPI ₹1L) and wired them into `TransferFundsUseCase`. The use case resolves the strategy for the requested channel before mutating balances.  
- The strategy pattern keeps channel-specific rules isolated (limits, logging, channel metadata) while the core ledger logic stays the same; this also sets us up to plug in different downstream processors for each channel later.

**Integration coverage & error mapping**  
- Added `AccountExceptionHandler` so `ChannelValidationException` returns a `400 Bad Request` with code `CHANNEL_LIMIT_REACHED`, making it easier to reason about limits from the API surface.  
- Created `FundTransferControllerIntegrationTest` that boots the real controller/rest stack with an in-memory H2 database, hits `/api/v1/accounts/transfers`, asserts channel persistence, and verifies the ATM limit is enforced.
- The integration test now also covers the daily channel limit: it fires repeated ATM transfers until the daily cap is reached and observes the same `CHANNEL_LIMIT_REACHED` response, proving the `DailyChannelLimitService` sum check works.
