---
notion_page_id: 3f5db6aa-17a8-8164-99e2-cb28e93df433
---
# 11 Request IP User-Agent Tracing Code Step 11

This step extends request tracing beyond correlation ID by adding client IP and user-agent in logs.

## File changed

- `src/main/java/com/sribank/authservice/interfaces/rest/CorrelationIdFilter.java`

## What was added

1. Request summary log now includes:
- `clientIp`
- `userAgent`

2. Client IP resolution logic:
- Prefer `X-Forwarded-For` first IP (proxy/gateway friendly)
- Fallback to `request.getRemoteAddr()`

3. User-agent handling:
- Uses `User-Agent` header
- Defaults to `"unknown"` when absent
- Truncates very long values (>200 chars) to keep logs readable

## Why this helps

- Correlation ID traces a single request path.
- IP and user-agent add caller context for troubleshooting and security analysis.
