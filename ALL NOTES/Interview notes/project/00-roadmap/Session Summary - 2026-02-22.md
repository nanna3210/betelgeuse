# Session Summary - 2026-02-22

## Objective
Kick off enterprise Spring Boot microservices journey with a real, trackable project setup and first working service.

## What We Completed

1. Read and converted `Sri bank.md` into an executable plan.
2. Created structured learning workspace under `Interview notes/project`:
   - roadmap
   - module tracker
   - daily log
   - reusable module note templates
3. Added architecture documentation:
   - monorepo folder architecture
   - per-service internal architecture
   - system diagrams (sync, async, deployment)
4. Scaffolded full monorepo in `sri bank`:
   - platform, services, infra, contracts, shared libs, test-suites
   - 13 business service skeletons
5. Made IntelliJ detect Maven project by adding root aggregator `sri bank/pom.xml`.
6. Implemented `auth-service` Day 1 APIs:
   - register
   - login
   - health
   - validation + global exception handling
   - JWT token provider (initial)
7. Fixed Java mismatch by setting service to Java 17.
8. Created persistent Postman collections folder and initial auth collection:
   - `Interview notes/project/99-postman-collections`
9. Migrated `auth-service` from in-memory storage to MySQL + JPA + Flyway:
   - JPA entity + repository adapter
   - SQL migration (`auth_user` table)
   - datasource/JPA/Flyway configuration
10. Added concept notes module-wise for:
   - abstract class vs interface
   - dependency injection basics
   - DTO vs entity
   - entity lifecycle
   - repository pattern

## Key Technical Decisions and Why

- Constructor injection over field injection:
  better testability and explicit dependencies.
- Domain repository interface + JPA adapter:
  keeps use-cases independent from persistence framework.
- Separate DTOs from domain model:
  cleaner API boundary and safer data exposure.
- Java 17 target:
  stable enterprise baseline for Spring Boot.

## Issues We Faced and Resolved

1. Maven not detected in IntelliJ:
   - Cause: no root `pom.xml`
   - Fix: created root aggregator `sri bank/pom.xml`

2. JVM target 21 mismatch:
   - Cause: project generated with Java 21
   - Fix: changed `auth-service` to Java 17

3. Flyway/JPA startup failure (`flywayInitializer`):
   - Cause: missing Flyway MySQL module with MySQL backend
   - Fix: added `org.flywaydb:flyway-mysql`

## Current State

- `auth-service` code is in place with MySQL persistence path configured.
- You are able to run the app and test with Postman.
- Learning notes are being captured continuously in module folders.

## Immediate Next Steps

1. Confirm `auth-service` startup after Flyway MySQL dependency update.
2. Validate register/login against DB-backed flow.
3. Add refresh token table + endpoint.
4. Start `user-service` skeleton implementation with same architecture standards.

## Notes Discipline (Agreed Rule)

For every new topic and decision:
- add/update module notes in `01-modules/<topic>/`
- keep decision log and Q&A
- save/update Postman collection in `99-postman-collections`
