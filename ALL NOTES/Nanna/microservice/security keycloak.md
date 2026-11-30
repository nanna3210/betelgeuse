---
notion_page_id: 3f5db6aa-17a8-81bd-b223-c8aea6a7e317
---
Yes — but it depends heavily on how you deploy it. Let me break this down properly.The most important mental model here is understanding **what actually hits Keycloak** vs what doesn't. Let me show the request flow:This is the key insight most people miss. Keycloak is only contacted at **login**, **logout**, and **token refresh**. Every other API call — which is the vast majority of traffic — validates the JWT locally at the gateway using the **public key** that was fetched once from Keycloak's JWK Set URI and then cached. Keycloak sees zero load from those millions of API calls per second.

---

### How banks actually deploy Keycloak at scale

**Clustered deployment** with 3–5 nodes behind a load balancer, each node stateless. Sessions are shared via Infinispan (Keycloak's built-in distributed cache) or externalized to Redis.

**Database** is the real bottleneck — a single PostgreSQL with Aurora read replicas, PgBouncer for connection pooling. The user table at 50M rows is nothing for PostgreSQL with proper indexing on `username` and `email`.

**Token lifetime tuning** matters enormously. If your access token expires every 60 seconds, every user hits Keycloak every 60 seconds for a refresh. If you set it to 15 minutes, that's 15× less load on Keycloak. Banks typically use:

```
access_token_lifespan  = 5–15 minutes
refresh_token_lifespan = 30 minutes (session length)
sso_session_max        = 8–10 hours (working day)
```

**Keycloak 22+ on Quarkus** (the modern version) is dramatically more efficient than the old Wildfly-based version — startup time dropped from ~30s to ~2s, memory footprint cut by ~50%, and throughput roughly doubled. If you're starting fresh, always use the Quarkus-based build.

---

### When banks move beyond Keycloak

At truly massive scale (think Paytm's 300M users or NPCI's UPI infrastructure), banks often build **custom identity platforms** on top of OAuth2 standards, or use managed services like **AWS Cognito**, **Azure AD B2C**, or **Okta** which handle the infrastructure scaling for you. But for anything up to 50–100M users with proper clustering, Keycloak is absolutely production-grade — it's used by Deutsche Telekom, Bosch, and many European banks in exactly this capacity.