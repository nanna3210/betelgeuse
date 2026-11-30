---
notion_page_id: 3f5db6aa-17a8-81c9-a967-f35edee76908
---
Here’s the flow diagram you asked for — it shows how a **Spring Boot Notification Service** interacts with the `notification_template` table and then delivers messages through different channels.

You can see the![copilot_20260414_032111.png](.assets/obsidian-1796022676920/Interview-notes-Copilot_20260414_032111.png) sequence:

1. **User Action** (like password reset, payment success, fraud alert).
2. **Spring Boot Service** fetches the right template key, channel, and locale.
3. **Database Lookup** pulls the matching template (subject + body).
4. **Variables are filled** (like inserting a reset link or transaction ID).
5. **Notification is sent** via the chosen channel (Email, SMS, Push, WhatsApp, Voice).

This design makes it easy to support multiple use cases and delivery methods without hardcoding messages in your application.

Would you like me to also walk through a **real SQL query example** (e.g., fetching the active English email template for `"password_reset"`) so you can see how the lookup works in practice?