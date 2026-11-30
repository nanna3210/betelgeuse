---
notion_page_id: 3f5db6aa-17a8-8128-b855-cdffa2c7f8b0
---
# Abstract Class vs Interface - Questions

Add questions in this format:

- Q:
- Short answer:
- Deep answer:
- Example:
- Related code path:

## Seed questions

- Q: Why not use interface for `BaseEntity`?
- Short answer: because entity base needs shared fields and lifecycle behavior.
- Deep answer: interface cannot be used as a mapped superclass with shared persistent fields in the same way a base abstract class can.
- Example: abstract `BaseEntity` with `id`, timestamps, and optimistic lock version.
- Related code path: to be added.

- Q: Can abstract class implement interface?
- Short answer: yes.
- Deep answer: abstract classes often implement interfaces partially and let subclasses complete the remaining behavior.
- Example: `AbstractPaymentProcessor implements PaymentProcessor`.
- Related code path: to be added.
