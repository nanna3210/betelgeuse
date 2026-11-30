---
notion_page_id: 3f5db6aa-17a8-814d-bae5-c64900dbe260
---
SYLLABUS
Based on everything we've covered so far (Spring Boot, Kafka, Redis, Security, CQRS, DDD, Notification Platform, AOP, JPA, etc.), you're ready to move beyond individual topics and learn **how a real enterprise microservice system is designed, built, deployed, and maintained**.

I would structure it exactly the way senior engineers at companies like banks, fintechs, Amazon, Microsoft, or Walmart think about systems.

---

# Enterprise Spring Boot Microservices Master Roadmap

> **Goal:** Become capable of designing and building production-grade microservices from scratch.

This roadmap has **20 modules**. Every module builds on the previous one.

---

# PHASE 1 — Foundation of Microservices

## Module 1 — Why Microservices Exist

Topics

- Evolution of Software
    
- Monolithic Architecture
    
- Layered Architecture
    
- Modular Monolith
    
- SOA
    
- Microservices
    
- Why companies moved
    
- Conway's Law
    
- CAP theorem
    
- Distributed Computing
    
- Twelve Factor App
    
- Cloud Native Applications
    

Practical

Build

```
User Service
Product Service
Order Service

inside one application

↓

Split into three services.
```

---

# Module 2 — Designing Microservices

Topics

- Bounded Context
    
- Domain Driven Design
    
- Aggregates
    
- Entities
    
- Value Objects
    
- Repositories
    
- Application Services
    
- Domain Services
    

How to identify

```
Payment Service

Customer Service

Order Service

Notification Service

Inventory

Fraud

Reporting

Authentication
```

Real banking example.

---

# Module 3 — Project Structure

Enterprise folder organization

```
customer-service

src

config

controller

service

repository

entity

dto

mapper

client

event

config

security

exception

util

scheduler

batch

```

Difference between

```
entity

dto

record

projection

VO

POJO

```

---

# Module 4 — Communication Between Services

One of the most important modules.

Learn

Synchronous

```
REST

Feign

RestClient

WebClient

gRPC
```

Asynchronous

```
Kafka

RabbitMQ

ActiveMQ

Amazon SQS

SNS

```

Patterns

```
Request Reply

Fire and Forget

Publish Subscribe

Streaming

Fan-out

Event Driven
```

---

# Module 5 — API Gateway

Topics

Spring Cloud Gateway

Authentication

Authorization

JWT

Rate Limiting

Circuit Breaking

Load Balancing

Header forwarding

Logging

Tracing

Filters

Routing

---

# Module 6 — Service Discovery

Learn

```
Why discovery?

Eureka

Consul

Kubernetes DNS

Service Registry

Heartbeats

Registration

Load balancing
```

---

# Module 7 — Configuration Management

Spring Cloud Config

Git Config Server

Vault

Secrets

Environment Variables

Profiles

Feature Flags

Dynamic Configuration

Refresh Scope

---

# Module 8 — Databases in Microservices

One database per service

Polyglot Persistence

SQL

MongoDB

Redis

ElasticSearch

Event Store

Read Database

CQRS Database

Shared Database Problems

Distributed Transactions

---

# Module 9 — Inter-Service Data Consistency

One of the hardest topics.

Learn

Saga Pattern

Choreography

Orchestration

Outbox Pattern

CDC

Debezium

Inbox Pattern

Idempotency

Retries

Poison Messages

Compensation Transactions

Exactly Once

Eventually Consistent Systems

---

# Module 10 — Messaging

Kafka Deep Dive

Topics

Producer

Consumer

Partition

Replication

Consumer Group

Offset

Rebalance

Retention

Ordering

Transactions

Kafka Streams

Dead Letter Queue

Retry Topics

Schema Registry

Avro

Protobuf

JSON

---

# PHASE 2 — Enterprise Coding

---

# Module 11 — Security

OAuth2

JWT

Keycloak

OIDC

Spring Security

Role Based Access

Permission Based Access

Method Security

Authentication Flow

Authorization Flow

Refresh Tokens

Opaque Tokens

mTLS

API Keys

---

# Module 12 — Resilience

Circuit Breaker

Retry

Timeout

Bulkhead

Rate Limiter

Fallback

Resilience4j

Fail Fast

Graceful Degradation

Chaos Engineering

---

# Module 13 — Observability

Logging

SLF4J

Logback

ELK

Distributed Tracing

Zipkin

Jaeger

OpenTelemetry

Micrometer

Prometheus

Grafana

Correlation IDs

MDC

---

# Module 14 — Caching

Redis

Cache Aside

Write Through

Write Behind

TTL

Cache Eviction

Distributed Cache

Near Cache

Cache Stampede

Bloom Filter

---

# Module 15 — Scheduling and Batch

Spring Scheduler

Quartz

Spring Batch

Chunk Processing

Partitioning

Restartability

Job Repository

---

# Module 16 — File Processing

CSV

Excel

PDF

S3

Large File Upload

Streaming

Multipart

Virus Scanning

Image Processing

Document Storage

---

# Module 17 — Notifications

Email

SMS

Push

WhatsApp

In-App

Template Engine

Localization

Consent

Retry

Scheduling

Rate Limiting

Preference Management

(This is basically the enterprise notification platform we already started.)

---

# PHASE 3 — Production Engineering

---

# Module 18 — Testing

JUnit

Mockito

Integration Testing

TestContainers

WireMock

Contract Testing

Pact

Performance Testing

Chaos Testing

Load Testing

Gatling

JMeter

---

# Module 19 — Deployment

Docker

Docker Compose

Kubernetes

Helm

Ingress

ConfigMap

Secrets

Horizontal Scaling

Rolling Update

Blue Green

Canary

AWS ECS

EKS

Lambda

Azure

GCP

---

# Module 20 — CI/CD

GitHub Actions

Jenkins

SonarQube

Nexus

Artifact Registry

Pipeline

Quality Gates

Versioning

Semantic Release

Infrastructure as Code

Terraform

Ansible

Monitoring Deployment

Rollback

---

# PHASE 4 — Enterprise Design Patterns

These are what distinguish a senior engineer from a mid-level developer.

- Factory
    
- Builder
    
- Strategy
    
- Adapter
    
- Facade
    
- Decorator
    
- Observer
    
- Chain of Responsibility
    
- Template Method
    
- State
    
- Command
    
- Mediator
    
- Specification
    
- Repository
    
- Unit of Work
    
- Domain Events
    
- Event Sourcing
    
- CQRS
    
- Saga
    
- Outbox
    
- Circuit Breaker
    
- Bulkhead
    
- Retry
    
- API Gateway
    
- Sidecar
    
- Ambassador
    
- Backend for Frontend (BFF)
    
- Strangler Fig
    
- Anti-Corruption Layer
    

---

# PHASE 5 — Build a Complete Banking System

Instead of isolated examples, we'll build a production-style banking platform.

```text
                        Internet
                            │
                            ▼
                    API Gateway
                            │
      ┌─────────────────────┼─────────────────────┐
      ▼                     ▼                     ▼
 Authentication      Customer Service      Account Service
      │                     │                     │
      ├──────────────┐      │                     │
      ▼              ▼      ▼                     ▼
 Notification    Fraud Service           Transaction Service
      │              │                     │
      ▼              ▼                     ▼
 Email/SMS      Risk Engine          Payment Service
      │                                    │
      ├──────────────┐                     ▼
      ▼              ▼               Statement Service
 Audit Service   Reporting Service         │
      │              │                     ▼
      └──────────────┴────────────► Kafka Event Bus
                                   │
                                   ▼
                          Analytics & Monitoring
```

We'll implement:

- Customer onboarding
    
- Authentication and authorization
    
- Account management
    
- Money transfer
    
- Transaction history
    
- Fraud detection
    
- Notification service
    
- Statement generation
    
- Audit logging
    
- Reporting
    
- API Gateway
    
- Kafka event-driven communication
    
- Saga for distributed transactions
    
- Outbox pattern
    
- Redis caching
    
- Docker and Kubernetes deployment
    
- CI/CD pipeline
    
- Monitoring and tracing
    

---

# Learning Strategy

We won't just study theory. For **every module**, we'll follow this sequence:

1. **Fundamental concepts** – Why the technology or pattern exists.
    
2. **Internal working** – What happens behind the scenes.
    
3. **Real-world examples** – Banking and enterprise scenarios.
    
4. **Architecture diagrams** – Visualize the flow and interactions.
    
5. **Spring Boot implementation** – Production-quality code.
    
6. **Common interview questions** – What interviewers typically ask.
    
7. **Common mistakes and best practices** – Lessons from real projects.
    
8. **Hands-on project integration** – Add the concept to our banking microservices platform.
    

By the end, you'll have both the theoretical understanding and the practical experience needed to confidently design, implement, and explain enterprise Spring Boot microservices in interviews and on the job.