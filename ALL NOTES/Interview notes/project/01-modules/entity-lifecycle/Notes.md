---
notion_page_id: 3f5db6aa-17a8-8102-8f88-ed22eec945d7
---
# Entity Lifecycle

## What

Entity lifecycle describes how a JPA entity transitions through states: transient, managed, detached, removed.

## In this project

`AuthUserJpaEntity` is the persistence entity mapped to `auth_user` table.

When saving via Spring Data repository:
- new object -> transient
- `save` -> managed/persisted
- loaded from DB -> managed

## Why this matters

- Prevents confusion about when SQL is executed.
- Helps avoid stale updates and unintended writes.
- Important for debugging transaction behavior.

## Rule

Keep JPA entities in infrastructure layer and map them to domain models.
