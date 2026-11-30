---
notion_page_id: 3f5db6aa-17a8-81ba-a284-ea66cf8c68f5
---
# Dependency Injection Basics

## What

Dependency Injection (DI) means objects receive dependencies from outside instead of creating them internally.

## Why

- Reduces tight coupling.
- Makes testing easier.
- Enables swapping implementations without changing core business logic.

## In this project

In `auth-service`, `AuthController` receives `RegisterUseCase` and `LoginUseCase` via constructor injection.

Use cases receive dependencies like repository, password encoder, and token provider via constructor injection.

## Why constructor injection (and not field injection)

- Dependencies become explicit.
- Objects can be immutable (`final` fields).
- Easier unit testing without Spring context.
- Prevents partially initialized states.

## Rule

Prefer constructor injection across all services.
