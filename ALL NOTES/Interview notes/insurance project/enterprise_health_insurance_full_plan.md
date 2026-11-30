# Enterprise Health Insurance Platform - Complete 12-Month Project Plan

**Client:** Ohio Government Health Insurance  
**Duration:** 12 Months (26 Sprints)  
**Technology Stack:** Spring Boot 3.x, PostgreSQL, MongoDB, Redis, Kafka, Keycloak, Temporal, Elasticsearch  
**Microservices:** 17 Core Services + 5 Infrastructure Services = 22 Total  
**Target Users:** 500K+ Members, 50K+ Providers, 1000+ Administrators

---

## Table of Contents
1. [Project Overview & Goals](#project-overview--goals)
2. [Architecture Overview](#architecture-overview)
3. [Complete Microservices Catalog](#complete-microservices-catalog)
4. [Technology Stack Details](#technology-stack-details)
5. [12-Month Sprint Breakdown](#12-month-sprint-breakdown)
6. [Database Schemas & Entities](#database-schemas--entities)
7. [API Specifications](#api-specifications)
8. [Enterprise Features & Compliance](#enterprise-features--compliance)
9. [Integration Points](#integration-points)
10. [Testing & Quality Assurance](#testing--quality-assurance)
11. [Deployment & DevOps](#deployment--devops)
12. [Risk Management & Contingencies](#risk-management--contingencies)

---

## Project Overview & Goals

### Business Objectives
1. **Coverage:** Support 500,000+ members with real-time enrollment
2. **Provider Network:** Maintain 50,000+ credentialed providers
3. **Claims Processing:** Process 50,000+ claims monthly (99.5% automation rate)
4. **Compliance:** Full HIPAA, ACA, and state-level regulatory compliance
5. **Performance:** 99.9% uptime SLA with <200ms response times
6. **Cost Management:** Reduce claims processing time by 40%
7. **Member Experience:** Self-service for 90% of transactions

### Key Success Metrics
- **System Availability:** 99.9% uptime (max 43.2 minutes/month downtime)
- **Claims Processing Time:** <24 hours for 80% of claims
- **API Latency:** 95th percentile <200ms
- **Concurrent Users:** Support 10,000 simultaneous sessions
- **Data Accuracy:** 99.95% accuracy for benefit determinations
- **Member Satisfaction:** >85% NPS score

---

## Architecture Overview

### System Architecture Diagram
```
┌─────────────────────────────────────────────────────────────────────┐
│                         Client Applications                          │
│     ┌──────────────┐  ┌─────────────┐  ┌──────────────┐           │
│     │Member Portal │  │Provider App │  │Admin Portal  │           │
│     │(React SPA)   │  │(Mobile+Web) │  │(React+Ext.)  │           │
│     └──────────────┘  └─────────────┘  └──────────────┘           │
└─────────────────────────────────────────────────────────────────────┘
                              │
                    ┌─────────▼─────────┐
                    │   API Gateway     │
                    │  (Kong/Spring CG) │
                    │ • Rate Limiting   │
                    │ • Auth Enforcement│
                    │ • Request Logging │
                    └─────────────────┬─┘
                                      │
        ┌─────────────────────────────┼─────────────────────────────┐
        │                             │                             │
        ▼                             ▼                             ▼
    ┌────────────────┐           ┌────────────────┐          ┌──────────────┐
    │ INFRASTRUCTURE │           │ BUSINESS LOGIC │          │ INTEGRATION  │
    │   SERVICES     │           │    SERVICES    │          │  SERVICES    │
    └────────────────┘           └────────────────┘          └──────────────┘
        │                             │                             │
    ┌───┴───────────┐           ┌────┴─────────────┐         ┌──────┴──────┐
    │               │           │                  │         │             │
    ▼               ▼           ▼                  ▼         ▼             ▼
 KEYCLOAK      CONFIG SVC  MEMBER SVC        CLAIMS SVC   EDI SVC      HL7 SVC
 (Auth/OAuth)  (Props)     POLICY SVC        BILLING SVC  (X12)        (FHIR)
               CONSUL      PROVIDER SVC      UNDERWRITING PHARMACY
               (Discovery) ELIGIBILITY       QUALITY      CONNECTOR
               VAULT       AUTHORIZATION     RISK ADJUST
               (Secrets)   GRIEVANCE         ANALYTICS
                          ENROLLMENT         COMPLIANCE
                          NETWORK            AUDIT
                          SEARCH             DOCUMENT
                          CONSENT
                          PAYMENT
                          RECONCILIATION
        │                    │                         │
        └────────┬───────────┴─────────────────────────┘
                 │
    ┌────────────┴─────────────┐
    │   MESSAGE BROKER (Kafka) │
    │  - Event Topics:         │
    │    • member-events       │
    │    • claim-events        │
    │    • billing-events      │
    │    • provider-events     │
    │    • enrollment-events   │
    │    • authorization-events│
    │    • grievance-events    │
    │    • document-events     │
    └────────────┬─────────────┘
                 │
    ┌────────────┴─────────────────────────────────────┐
    │                                                   │
    ▼                    ▼                              ▼
 TEMPORAL SERVER    DATABASES               CACHING & STORAGE
 (Orchestration)    • PostgreSQL            • Redis Cluster
 • Workflows        • MongoDB               • Elasticsearch
 • Retries          • TimescaleDB           • S3/Cloud Storage
 • Scheduling                               • File Vault
    │
    └─► Service-to-Service Orchestration & Saga Pattern
```

---

## Complete Microservices Catalog

### INFRASTRUCTURE SERVICES (5 Services)

#### 1. **Auth/Identity Service (Keycloak + Custom)**
**Purpose:** OAuth2/OIDC authentication, MFA, user management, token validation

**Key Responsibilities:**
- User login/logout with JWT tokens
- Multi-factor authentication (TOTP, SMS, security questions)
- Token refresh and validation
- Password management and reset
- User provisioning and deprovisioning
- Session management with Redis

**Technology Stack:**
- Keycloak 21.x (user federation, realms, roles)
- Spring Security 6.x
- JWT (HS256/RS256)
- Redis for token blacklist

**Key Endpoints:**
```
POST   /auth/login
POST   /auth/login/mfa/initiate
POST   /auth/login/mfa/verify
POST   /auth/refresh
GET    /auth/validate
POST   /auth/logout
POST   /auth/password-reset
GET    /auth/user/profile
PUT    /auth/user/profile
POST   /auth/mfa/setup
POST   /auth/mfa/disable
```

**Database:** PostgreSQL (Keycloak + custom users_sessions table)

---

#### 2. **Service Registry & Discovery (Eureka/Consul)**
**Purpose:** Dynamic service registration, health checks, load balancing

**Key Responsibilities:**
- Service registration on startup
- Health check monitoring
- Dynamic endpoint discovery
- Circuit breaker patterns
- Load balancing

**Technology Stack:**
- Spring Cloud Eureka (primary)
- Consul (secondary for advanced features)
- Resilience4j for circuit breaking

---

#### 3. **Configuration Management Service**
**Purpose:** Centralized configuration, feature flags, environment variables

**Key Responsibilities:**
- Externalized configuration management
- Environment-specific properties
- Feature flag management
- Real-time config updates without restart
- Audit trail of configuration changes

**Technology Stack:**
- Spring Cloud Config
- Git repository for version control
- Redis for hot properties

**Key Endpoints:**
```
GET    /config/{service}/{profile}
POST   /config/refresh
GET    /feature-flags
POST   /feature-flags/{flag}
```

---

#### 4. **Audit & Compliance Service**
**Purpose:** HIPAA-compliant audit logging, compliance reporting, change tracking

**Key Responsibilities:**
- Log all data access and modifications
- User action tracking
- Sensitive data modification alerts
- Compliance report generation
- Retention policy enforcement
- PII masking in logs

**Technology Stack:**
- PostgreSQL for immutable audit logs
- ELK Stack for searchable logs
- Splunk for HIPAA-compliant aggregation

**Key Entities:**
```
AuditLog:
  - auditId (PK)
  - userId
  - action (READ, CREATE, UPDATE, DELETE)
  - entityType (Member, Claim, Provider)
  - entityId
  - oldValue (encrypted)
  - newValue (encrypted)
  - ipAddress
  - timestamp (immutable)
  - status (SUCCESS, FAILURE)
  - failureReason

ComplianceReport:
  - reportId (PK)
  - reportType (HIPAA, ACA, STATE_SPECIFIC)
  - generatedDate
  - generatedBy
  - status (DRAFT, FINAL)
  - content (JSON)
```

**Key Endpoints:**
```
GET    /audit/logs
POST   /audit/logs/search
GET    /compliance/reports
POST   /compliance/reports/generate
GET    /compliance/reports/{reportId}
```

---

#### 5. **Notification & Communication Service**
**Purpose:** Multi-channel notifications (Email, SMS, Push, Portal Alerts)

**Key Responsibilities:**
- Send notifications via multiple channels
- Template management
- Delivery tracking and retry logic
- Preference management
- Batch notification processing
- Do-not-contact list management

**Technology Stack:**
- Spring Boot + Spring Cloud Task
- SendGrid/AWS SES for Email
- Twilio for SMS
- Firebase Cloud Messaging for Push
- RabbitMQ/Kafka for async processing

**Key Entities:**
```
NotificationTemplate:
  - templateId (PK)
  - templateName
  - channel (EMAIL, SMS, PUSH, PORTAL)
  - subject
  - body (with placeholders)
  - requiredFields []

NotificationLog:
  - logId (PK)
  - recipientId
  - templateId
  - channel
  - status (QUEUED, SENT, FAILED, BOUNCED)
  - sentDate
  - retryCount
  - nextRetry

CommunicationPreference:
  - prefId (PK)
  - memberId
  - channel (EMAIL, SMS, PUSH)
  - enabled (boolean)
  - frequency (IMMEDIATE, DAILY, WEEKLY)
  - doNotContact (boolean)
```

**Key Endpoints:**
```
POST   /notifications/send
POST   /notifications/send-batch
GET    /notifications/status/{notificationId}
GET    /templates
POST   /templates
PUT    /templates/{templateId}
GET    /preferences/{memberId}
PUT    /preferences/{memberId}
POST   /do-not-contact/{memberId}
```

---

### BUSINESS LOGIC SERVICES (12 Services)

#### 1. **Member/Patient Service**
**Purpose:** Core member data management, enrollment, demographic info

**Key Entities (PostgreSQL):**
```
Member:
  - memberId (PK, UUID)
  - firstName, lastName, middleName
  - dateOfBirth (encrypted)
  - gender (M, F, Other, Unknown)
  - ssn (encrypted, indexed)
  - email (encrypted, indexed)
  - phone (encrypted)
  - status (ACTIVE, INACTIVE, TERMINATED, SUSPENDED, PENDING)
  - enrollmentDate
  - terminationDate
  - preferredLanguage
  - disabilityInd
  - createdAt, updatedAt
  - createdBy, updatedBy

MemberAddress:
  - addressId (PK)
  - memberId (FK)
  - addressType (HOME, MAILING, WORK)
  - streetAddress1, streetAddress2
  - city, state, zipCode
  - country
  - isPrimary
  - effectiveDate, endDate

MemberContact:
  - contactId (PK)
  - memberId (FK)
  - contactType (SPOUSE, CHILD, PARENT, EMERGENCY)
  - firstName, lastName
  - relationship
  - phone, email
  - isPrimary

MemberEligibility:
  - eligibilityId (PK)
  - memberId (FK)
  - planId (FK)
  - groupId
  - effectiveDate, endDate
  - status (ACTIVE, INACTIVE, PENDING, TERMINATED)
  - coverageType (SELF, FAMILY, DEPENDENT)
  - employerGroupNumber
  - employeeId
  - lastUpdated

MemberConsent:
  - consentId (PK)
  - memberId (FK)
  - consentType (MARKETING, RESEARCH, DATA_SHARING)
  - status (GRANTED, DENIED, EXPIRED)
  - grantedDate, expiryDate
  - consentedBy

MemberPlan:
  - planEnrollmentId (PK)
  - memberId (FK)
  - planId (FK)
  - effectiveDate, terminationDate
  - status (ACTIVE, PENDING, TERMINATED)
  - coveredDependents []
  - employerContribution
  - memberContribution
```

**Key Endpoints:**
```
POST   /members
GET    /members/{memberId}
PUT    /members/{memberId}
GET    /members/search (query: name, ssn, dob)
POST   /members/{memberId}/enroll
POST   /members/{memberId}/terminate
GET    /members/{memberId}/eligibility
GET    /members/{memberId}/plans
GET    /members/{memberId}/dependents
POST   /members/{memberId}/address
PUT    /members/{memberId}/address/{addressId}
DELETE /members/{memberId}/address/{addressId}
POST   /members/{memberId}/contact
PUT    /members/{memberId}/contact/{contactId}
GET    /members/{memberId}/consents
POST   /members/{memberId}/consents
PUT    /members/{memberId}/consents/{consentId}
```

---

#### 2. **Policy/Product Service**
**Purpose:** Insurance plan management, coverage rules, benefits, rates

**Key Entities (PostgreSQL):**
```
InsurancePlan:
  - planId (PK, UUID)
  - planName
  - planType (HMO, PPO, HDHP, POS, EPO)
  - planYear
  - status (ACTIVE, DRAFT, TERMINATED, COMING_SOON)
  - effectiveDate, endDate
  - description
  - marketingMaterials (JSONB)
  - coverageAreas (state, county, zipcode)
  - isQHP (Qualified Health Plan)
  - createdAt, updatedAt

PlanBenefit:
  - benefitId (PK)
  - planId (FK)
  - benefitType (OFFICE_VISIT, ER, INPATIENT, PRESCRIPTION, MENTAL_HEALTH, etc)
  - copay (decimal)
  - coinsurance (percentage)
  - deductible (decimal)
  - outOfPocketMax (decimal)
  - outOfNetworkCopay
  - outOfNetworkCoinsurance
  - preAuthRequired (boolean)
  - quantityLimit (if applicable)
  - frequencyLimit (annual, lifetime)
  - effectiveDate, endDate

PlanRate:
  - rateId (PK)
  - planId (FK)
  - effectiveDate, endDate
  - ageRating []  # Different rates by age band
  - familyTier (SELF, SELF_PLUS_1, SELF_PLUS_2, FAMILY)
  - monthlyPremium (decimal)
  - annualPremium (decimal)
  - lastUpdated

CoverageRule:
  - ruleId (PK)
  - planId (FK)
  - serviceType
  - condition (JSON - complex rules)
  - requiresAuth (boolean)
  - requiresReferral (boolean)
  - networkInd (IN_NETWORK, OUT_OF_NETWORK, EITHER)
  - coveragePercentage

ExclusionRule:
  - exclusionId (PK)
  - planId (FK)
  - serviceType
  - excludedDiagnosis []
  - excludedProcedure []
  - reason
  - effectiveDate, endDate

FormularyDrug:
  - drugId (PK)
  - planId (FK)
  - ndc (National Drug Code)
  - drugName
  - tier (GENERIC, PREFERRED, NON_PREFERRED, SPECIALTY)
  - copay
  - quantityLimit
  - daySupplyLimit
  - requiresAuth (boolean)
  - effectiveDate, endDate
```

**Key Endpoints:**
```
POST   /plans
GET    /plans/{planId}
PUT    /plans/{planId}
GET    /plans/search (query: planType, year, status)
GET    /plans/{planId}/benefits
POST   /plans/{planId}/benefits
PUT    /plans/{planId}/benefits/{benefitId}
GET    /plans/{planId}/rates
POST   /plans/{planId}/rates
GET    /plans/{planId}/coverage-rules
POST   /plans/{planId}/coverage-rules
GET    /plans/{planId}/formulary
POST   /plans/{planId}/formulary
PUT    /plans/{planId}/formulary/{drugId}
```

---

#### 3. **Provider/Network Service**
**Purpose:** Provider directory, credentialing, network management, contracts

**Key Entities (MongoDB - semi-structured, frequently changes):**
```
Provider:
  - providerId (PK, UUID)
  - providerType (INDIVIDUAL, FACILITY, BEHAVIORAL, PHARMACY, DENTAL)
  - npi (National Provider Identifier, unique)
  - firstName/organizationName
  - lastName (if individual)
  - licenseNumber
  - specialties []
  - credentials {
      - licenseState
      - licenseType
      - licenseIssueDate
      - licenseExpiryDate
      - status
    }
  - contact {
      - phone
      - email
      - website
      - socialMedia
    }
  - addresses [{
      - type (OFFICE, BILLING, MAILING)
      - street
      - city
      - state
      - zipcode
      - isPrimary
      - acceptsWalkIn
      - handicapAccessible
      - hours []
    }]
  - status (CREDENTIALED, PENDING_CREDENTIALS, SUSPENDED, TERMINATED)
  - networkStatus (IN_NETWORK, OUT_OF_NETWORK)
  - taxId (encrypted)
  - participatingPlans []
  - acceptingNewPatients (boolean)
  - languages []
  - qualityMetrics {
      - starRating (1-5)
      - patientSatisfaction
      - readmissionRate
      - averageWaitTime
      - lastUpdated
    }
  - createdAt, updatedAt

Credential:
  - credentialId (PK)
  - providerId (FK)
  - credentialType (LICENSE, CERTIFICATION, HOSPITAL_AFFILIATION)
  - status (ACTIVE, EXPIRED, SUSPENDED, REVOKED)
  - issuingAuthority
  - issueDate, expiryDate
  - verificationDate
  - verificationMethod
  - attachmentUrl

Contract:
  - contractId (PK)
  - providerId (FK)
  - planId (FK)
  - contractStatus (ACTIVE, PENDING, TERMINATED)
  - effectiveDate, endDate
  - feeSchedule (JSONB - service-level fees)
  - termsConditions (text)
  - reimbursementModel (FFS, CAPITATION, SHARED_SAVINGS)
  - capitationRate (if applicable)
  - qualityBonusPool

ProviderSpecialty:
  - specialtyId (PK)
  - providerId (FK)
  - specialty (CARDIOLOGY, ORTHOPEDICS, INTERNAL_MEDICINE, etc)
  - boardCertified (boolean)
  - yearsOfExperience
  - isPrimary (main specialty)

Facility:
  - facilityId (PK)
  - facilityName
  - npi
  - facilityType (HOSPITAL, URGENT_CARE, SURGERY_CENTER, LAB)
  - beds (if hospital)
  - accreditations []
  - services []
  - affiliatedProviders []
```

**Key Endpoints:**
```
POST   /providers
GET    /providers/{providerId}
PUT    /providers/{providerId}
GET    /providers/search (query: specialty, npi, name, location)
GET    /providers/directory (public search)
POST   /providers/{providerId}/credentials
GET    /providers/{providerId}/credentials
PUT    /providers/{providerId}/credentials/{credentialId}
POST   /providers/{providerId}/contracts
GET    /providers/{providerId}/contracts
PUT    /providers/{providerId}/contracts/{contractId}
GET    /providers/{providerId}/quality-metrics
POST   /providers/{providerId}/network-status
GET    /facilities/{facilityId}
GET    /facilities/search
```

---

#### 4. **Eligibility Verification Service**
**Purpose:** Real-time eligibility checks, benefit determinations, coverage verification

**Key Entities (PostgreSQL):**
```
EligibilityRequest:
  - requestId (PK)
  - memberId (FK)
  - providerId (FK)
  - requestDate
  - requestedBy (provider)
  - serviceType
  - status (SUBMITTED, PROCESSED, DENIED, PENDING_INFO)

EligibilityResponse:
  - responseId (PK)
  - requestId (FK)
  - memberId (FK)
  - isEligible (boolean)
  - eligibilityDate, ineligibilityDate
  - coverageStatus (ACTIVE, INACTIVE, SUSPENDED, PENDING)
  - planDetails {
      - planId
      - planName
      - planType
      - groupNumber
      - employerName
    }
  - benefits {
      - deductible {amount, metAmount, remaining}
      - outOfPocketMax {amount, metAmount, remaining}
      - copay
      - coinsurance
      - outOfPocketMet
    }
  - covered (boolean)
  - denialReason (if not eligible)
  - preAuthRequired (boolean)
  - requestInfo {required fields from provider}

RealTimeEligibilityCache:
  - cacheId (PK)
  - memberId (FK)
  - planId (FK)
  - cachedResponse (JSONB)
  - expiryTime (5-minute TTL)
  - hitCount
```

**Key Endpoints:**
```
POST   /eligibility/verify
GET    /eligibility/{memberId}/{planId}
POST   /eligibility/batch-verify
GET    /eligibility/{requestId}/status
POST   /eligibility/real-time-check
GET    /eligibility/{memberId}/benefits-summary
```

---

#### 5. **Authorization/Pre-Certification Service**
**Purpose:** Pre-authorization for procedures, referral management, medical necessity reviews

**Key Entities (PostgreSQL):**
```
Authorization:
  - authId (PK, unique auth number)
  - memberId (FK)
  - providerId (FK)
  - requestedDate
  - requestedBy (provider)
  - status (SUBMITTED, APPROVED, DENIED, EXPIRED, CANCELLED)
  - serviceType (SURGERY, IMAGING, SPECIALIST_VISIT, etc)
  - procedure (description)
  - icd10Codes []
  - cpt4Codes []
  - estimatedCost
  - medicalNecessityDocumentation (JSONB)
  - approvalDate, expiryDate
  - approvedBy
  - approvalReason
  - denialReason (if denied)
  - appealPeriod (30 days from denial)
  - numberOfVisitsApproved
  - validFrom, validTo

AuthorizationHistory:
  - historyId (PK)
  - authId (FK)
  - actionType (SUBMITTED, APPROVED, DENIED, APPEALED, EXPIRED)
  - notes
  - actionDate
  - actionBy

Referral:
  - referralId (PK)
  - memberId (FK)
  - primaryProviderId (FK)
  - specialistProviderId (FK)
  - referralType (SPECIALIST, DIAGNOSTIC, THERAPY)
  - status (ACTIVE, EXPIRED, REVOKED, USED)
  - issueDate, expiryDate
  - numberOfVisits
  - diagnosis
  - specialty

AppealRequest:
  - appealId (PK)
  - authId (FK) or ClaimId (FK)
  - memberId (FK)
  - appealType (STANDARD, EXPEDITED)
  - status (SUBMITTED, UNDER_REVIEW, APPROVED, DENIED)
  - submittedDate
  - submittedBy
  - appealReason
  - additionalDocumentation (JSONB)
  - decisionDate
  - decisionReason
  - decidedBy
```

**Key Endpoints:**
```
POST   /authorizations
GET    /authorizations/{authId}
GET    /authorizations/member/{memberId}
PUT    /authorizations/{authId}/cancel
POST   /authorizations/real-time-check
POST   /referrals
GET    /referrals/{referralId}
PUT    /referrals/{referralId}/revoke
POST   /appeals
GET    /appeals/{appealId}
PUT    /appeals/{appealId}/submit-evidence
GET    /appeals/member/{memberId}
```

---

#### 6. **Claims Service**
**Purpose:** Claim submission, adjudication, payments, denials, EDI/X12 processing

**Key Entities (PostgreSQL):**
```
Claim:
  - claimId (PK, unique claim number)
  - claimNumber (formatted: HI-YYYYMMDD-XXXXX)
  - memberId (FK)
  - providerId (FK)
  - facilityId (FK, if facility)
  - planId (FK)
  - claimType (PROFESSIONAL, INSTITUTIONAL, DENTAL, VISION, PHARMACY)
  - status (DRAFT, SUBMITTED, RECEIVED, UNDER_REVIEW, APPROVED, DENIED, PAID, APPEALED)
  - submissionDate
  - receivedDate
  - adjudicationDate
  - paymentDate
  - serviceFromDate, serviceToDate
  - dateOfBirth (denormalized for quick lookup)
  - relationshipCode (SELF, SPOUSE, CHILD, etc)
  - totalCharges (decimal)
  - allowedAmount (decimal)
  - denialAmount (decimal)
  - deductibleAmount (decimal)
  - coinsuranceAmount (decimal)
  - copayAmount (decimal)
  - memberResponsibility (decimal)
  - insurerPayment (decimal)
  - claimNotes
  - createdAt, updatedAt

ClaimLine:
  - lineId (PK)
  - claimId (FK)
  - lineNumber (sequence in claim)
  - serviceCode (CPT4, HCPCS, ICD10)
  - serviceDescription
  - unitsOfService (quantity)
  - chargePerUnit
  - totalChargeAmount
  - allowedAmount
  - denialCode (if denied - e.g., NOT_COVERED, FREQUENCY_LIMIT)
  - denialReason
  - approvedAmount
  - deductibleApplied
  - coinsuranceApplied
  - copayApplied
  - status (APPROVED, DENIED, PENDING)
  - lineStatementDate
  - lineFromDate, lineToDate

ClaimDiagnosis:
  - diagnosisId (PK)
  - claimId (FK)
  - icd10Code
  - diagnosisDescription
  - isPrimary (boolean)
  - poaIndicator (Present on Admission - for institutional)

ClaimAdjustment:
  - adjustmentId (PK)
  - claimId (FK)
  - adjustmentType (CORRECTION, REVERSAL, SUPPLEMENTAL)
  - adjustmentDate
  - previousAmount, adjustedAmount
  - reason
  - approvedBy

ClaimDenial:
  - denialId (PK)
  - claimId (FK)
  - denialCode (standardized codes)
  - denialReason (description)
  - denialDate
  - denialEffectiveDate
  - appealableInd (boolean)
  - appealDeadline

ClaimAttachment:
  - attachmentId (PK)
  - claimId (FK)
  - documentType (EOB, RECEIPT, PRESCRIPTION, MEDICAL_RECORDS)
  - documentUrl (S3)
  - uploadedDate
  - documentHash (for integrity)
```

**Claim Adjudication Rules (Temporal Workflow):**
- Receive claim → Validate format
- Check eligibility at service date
- Verify coverage for service type
- Apply deductible
- Apply copay
- Calculate coinsurance
- Apply frequency/quantity limits
- Check pre-authorization requirement
- Apply out-of-pocket maximum
- Generate EOB
- Queue for payment
- Create accounting entries

**Key Endpoints:**
```
POST   /claims/submit (EDI/API/Portal)
POST   /claims/batch-submit (X12 270 format)
GET    /claims/{claimId}
GET    /claims/member/{memberId}
GET    /claims/search (query: status, dateRange, amount)
PUT    /claims/{claimId}/appeal
POST   /claims/{claimId}/appeal
GET    /claims/{claimId}/adjudication-details
POST   /claims/{claimId}/attach-document
GET    /claims/{claimId}/eob
POST   /claims/reprocess (for corrections)
GET    /claims/provider/{providerId}/summary
POST   /claims/edi/receive (X12 837)
```

---

#### 7. **Billing & Payment Service**
**Purpose:** Premium invoicing, payment processing, payment reconciliation, accounts receivable

**Key Entities (PostgreSQL):**
```
Invoice:
  - invoiceId (PK)
  - invoiceNumber (formatted)
  - memberId (FK)
  - billingPeriodStart, billingPeriodEnd
  - invoiceDate
  - dueDate
  - status (DRAFT, SENT, RECEIVED, PARTIAL_PAID, FULLY_PAID, OVERDUE, WRITTEN_OFF)
  - totalAmount
  - paidAmount
  - outstandingAmount
  - lastPaymentDate
  - billingMethod (EMAIL, PRINT, PORTAL)
  - notes

InvoiceLineItem:
  - itemId (PK)
  - invoiceId (FK)
  - planId (FK)
  - memberContribution
  - employerContribution
  - totalPremium
  - effectiveDate
  - itemDescription

Payment:
  - paymentId (PK)
  - paymentNumber (formatted)
  - memberId (FK)
  - invoiceId (FK)
  - paymentDate
  - amount
  - paymentMethod (CREDIT_CARD, BANK_ACH, CHECK, CASH, AUTO_PAY)
  - status (PENDING, PROCESSED, FAILED, REVERSED)
  - transactionId (gateway reference)
  - gatewayResponse
  - processedDate
  - failureReason (if failed)
  - createdAt, updatedAt

AutoPaymentSchedule:
  - scheduleId (PK)
  - memberId (FK)
  - paymentMethod (ACH, CREDIT_CARD)
  - accountToken (tokenized)
  - amount
  - frequency (MONTHLY, QUARTERLY, ANNUAL)
  - nextPaymentDate
  - status (ACTIVE, PAUSED, CANCELLED)
  - createdDate
  - startDate, endDate

AccountReceivable:
  - arId (PK)
  - invoiceId (FK)
  - memberId (FK)
  - principalAmount
  - interestAmount (if applicable)
  - daysOverdue
  - collectionStatus (NOT_DUE, CURRENT, PAST_DUE, IN_COLLECTION, WRITTEN_OFF)
  - lastCollectionAttempt
  - collectionNotes

ReconciliationBatch:
  - batchId (PK)
  - paymentBatchId (from payment gateway)
  - batchDate
  - totalAmount
  - transactionCount
  - reconciliationStatus (PENDING, RECONCILED, EXCEPTION)
  - reconciliationDate
  - discrepancies []

RefundRequest:
  - refundId (PK)
  - paymentId (FK)
  - requestDate
  - requestReason
  - status (SUBMITTED, APPROVED, PROCESSED, DENIED)
  - approvalDate
  - refundAmount
  - originalPaymentAmount
  - refundDate
  - refundMethod
  - approvedBy
```

**Key Endpoints:**
```
POST   /invoices/generate
GET    /invoices/{invoiceId}
GET    /invoices/member/{memberId}
PUT    /invoices/{invoiceId}/send
POST   /payments
GET    /payments/{paymentId}
GET    /payments/member/{memberId}
POST   /payments/batch-process
POST   /autopay/schedule
GET    /autopay/{memberId}
PUT    /autopay/{scheduleId}
DELETE /autopay/{scheduleId}
GET    /accounts-receivable/report
POST   /reconciliation/process-batch
GET    /reconciliation/status/{batchId}
POST   /refunds
GET    /refunds/{refundId}
```

---

#### 8. **Underwriting Service**
**Purpose:** Risk assessment, enrollment decisions, coverage determination, premium calculation

**Key Entities (PostgreSQL):**
```
UnderwritingApplication:
  - applicationId (PK)
  - memberId (FK)
  - planId (FK)
  - applicationDate
  - status (SUBMITTED, UNDER_REVIEW, APPROVED, DENIED, APPROVED_WITH_CONDITIONS)
  - applicantName
  - dateOfBirth
  - medicalHistory (JSONB)
  - preexistingConditions []
  - healthQuestionnaire (JSONB - answers)
  - riskScore (calculated)
  - underwritingDecision
  - effectiveDate
  - decisionDate
  - decidedBy
  - denialReason (if denied)
  - conditionsApplied [] (if approved with conditions)

RiskFactor:
  - riskFactorId (PK)
  - applicationId (FK)
  - factorType (AGE, GENDER, SMOKING, BMI, PREEXISTING_CONDITION, OCCUPATION)
  - factorValue
  - riskScore (1-100)
  - weight (multiplier)
  - notes

UnderwritingRule:
  - ruleId (PK)
  - ruleType (AUTO_APPROVE, AUTO_DENY, MANUAL_REVIEW)
  - condition (JSON - boolean logic)
  - targetRiskScore
  - targetAge
  - targetConditions []
  - action (APPROVE, DENY, REFER_TO_UNDERWRITER)
  - createdDate
  - effectiveDate, endDate
  - isActive

ManualReviewQueue:
  - reviewId (PK)
  - applicationId (FK)
  - assignedUnderwriter
  - assignedDate
  - status (PENDING, IN_PROGRESS, COMPLETED)
  - notes
  - completionDate
  - recommendation (APPROVE, DENY, REFER_TO_MEDICAL)

ExternalVerification:
  - verificationId (PK)
  - applicationId (FK)
  - verificationType (MIB_REPORT, MOTOR_VEHICLE, CREDIT_CHECK, INCOME_VERIFICATION)
  - status (REQUESTED, RECEIVED, EXCEPTION)
  - requestDate
  - responseDate
  - resultSummary (JSONB)
  - verificationSource
  - cost
```

**Key Endpoints:**
```
POST   /underwriting/apply
GET    /underwriting/application/{applicationId}
PUT    /underwriting/application/{applicationId}
POST   /underwriting/submit-questionnaire
POST   /underwriting/external-verification
GET    /underwriting/manual-review-queue
PUT    /underwriting/manual-review/{reviewId}
GET    /underwriting/rules
POST   /underwriting/rules
PUT    /underwriting/rules/{ruleId}
POST   /underwriting/risk-assessment/{applicationId}
```

---

#### 9. **Quality & Network Management Service**
**Purpose:** Provider quality metrics, network analysis, performance tracking

**Key Entities (MongoDB):**
```
QualityMetric:
  - metricId (PK)
  - providerId (FK)
  - planId (FK)
  - metricType (STAR_RATING, PATIENT_SATISFACTION, READMISSION_RATE, 
              TIMELINESS, EFFECTIVENESS, CARE_COORDINATION)
  - metricValue (decimal)
  - numerator
  - denominator
  - measurementPeriod {start, end}
  - dataSource (CLAIMS, SURVEY, EXTERNAL)
  - benchmarkValue
  - trending {month: value} # 12-month history
  - lastUpdated

NetworkPerformance:
  - performanceId (PK)
  - planId (FK)
  - periodStart, periodEnd
  - averageWaitTime
  - patientVolume
  - denialRate
  - appealsRate
  - grievanceCount
  - memberSatisfactionScore (NPS)
  - providerRetention
  - newProviderAdditions
  - inNetworkUseRate

SurveyResponse:
  - surveyId (PK)
  - memberId (FK)
  - providerId (FK)
  - surveyType (PATIENT_SATISFACTION, CARE_QUALITY, PROVIDER_INTERACTION)
  - responseDate
  - responses [{
      - questionId
      - rating (1-5)
      - comments
    }]
  - overallSatisfaction (1-5)
  - recommendedToOthers (yes/no)
  - wouldReturnComment

ProviderPerformanceReview:
  - reviewId (PK)
  - providerId (FK)
  - reviewPeriod {start, end}
  - overallRating (1-5)
  - ratingComponents {
      - quality: rating
      - timeliness: rating
      - communication: rating
      - networks: [plan names and statuses]
    }
  - credentialingStatus (CURRENT, REQUIRES_RENEWAL, EXPIRED)
  - recommendations []
  - nextReviewDate
  - generatedDate
```

**Key Endpoints:**
```
GET    /quality-metrics/{providerId}
GET    /quality-metrics/plan/{planId}/summary
POST   /quality-metrics/import
GET    /network-performance/{planId}
POST   /surveys
GET    /surveys/{surveyId}
GET    /surveys/provider/{providerId}/results
GET    /provider-performance/{providerId}
POST   /provider-performance/report
GET    /benchmarking/comparison
```

---

#### 10. **Grievance & Appeal Service**
**Purpose:** Member complaints, grievances, appeals management, case tracking

**Key Entities (PostgreSQL):**
```
Grievance:
  - grievanceId (PK)
  - grievanceNumber (formatted)
  - memberId (FK)
  - providerId (FK, optional)
  - grievanceType (QUALITY_OF_CARE, PAYMENT_ISSUE, ACCESS_ISSUE, SERVICE_ISSUE)
  - status (RECEIVED, ACKNOWLEDGED, UNDER_INVESTIGATION, RESOLVED, CLOSED)
  - submittedDate
  - submittedVia (PORTAL, PHONE, EMAIL, MAIL, IN_PERSON)
  - description
  - relatedClaimId (if applicable)
  - severity (LOW, MEDIUM, HIGH, CRITICAL)
  - assignedTo
  - investigationFindings
  - resolution
  - resolvedDate
  - followUpRequired (boolean)
  - followUpDate
  - memberSatisfiedWithResolution

Appeal:
  - appealId (PK)
  - appealNumber (formatted)
  - memberId (FK)
  - relatedEntityId (ClaimId or AuthId)
  - relatedEntityType (CLAIM, AUTHORIZATION)
  - appealLevel (1ST_LEVEL, 2ND_LEVEL, EXTERNAL_REVIEW)
  - status (RECEIVED, ACKNOWLEDGED, UNDER_REVIEW, APPROVED, DENIED, WITHDRAWN)
  - appealReason
  - submittedDate
  - submittedBy (member, provider, attorney)
  - submittedVia (PORTAL, PHONE, EMAIL, MAIL)
  - assignedReviewer
  - reviewStartDate
  - decisionDate
  - decisionReason
  - decisionOutcome (APPEAL_APPROVED, ORIGINAL_DECISION_UPHELD, PARTIALLY_APPROVED)
  - nextAppealLevel (if denied at current level)
  - externalReviewRequired (boolean)
  - supportingDocuments []

AppealDocument:
  - docId (PK)
  - appealId (FK)
  - documentType (MEDICAL_RECORD, LAB_RESULT, LETTER_FROM_PROVIDER, MEMBER_STATEMENT)
  - documentUrl (S3)
  - uploadedDate
  - uploadedBy
  - description

ExternalReview:
  - reviewId (PK)
  - appealId (FK)
  - externalReviewCompany
  - submittedDate
  - reviewStatus (SUBMITTED, UNDER_REVIEW, COMPLETED)
  - completionDate
  - externalReviewDecision
  - externalReviewFindings
  - reportUrl

CaseNotes:
  - noteId (PK)
  - grievanceId or AppealId (FK)
  - noteType (INTERNAL, MEMBER_COMMUNICATION, PROVIDER_COMMUNICATION)
  - noteText
  - createdBy
  - createdDate
  - isVisibleToMember (boolean)

MemberSatisfactionSurvey:
  - surveyId (PK)
  - grievanceId or AppealId (FK)
  - surveyDate
  - wasSatisfiedWithProcess (1-5)
  - wasSatisfiedWithOutcome (1-5)
  - comments
  - responseDate
```

**Key Endpoints:**
```
POST   /grievances
GET    /grievances/{grievanceId}
GET    /grievances/member/{memberId}
PUT    /grievances/{grievanceId}
POST   /grievances/{grievanceId}/notes
GET    /grievances/{grievanceId}/history
POST   /appeals
GET    /appeals/{appealId}
GET    /appeals/member/{memberId}
PUT    /appeals/{appealId}
POST   /appeals/{appealId}/add-evidence
POST   /appeals/{appealId}/submit-external-review
GET    /appeals/{appealId}/status
GET    /appeals/{appealId}/timeline
POST   /satisfaction-survey
GET    /grievances/report
GET    /appeals/report
```

---

#### 11. **Analytics & Business Intelligence Service**
**Purpose:** Claims analytics, member insights, enrollment trends, operational dashboards

**Key Entities (TimescaleDB/PostgreSQL):**
```
ClaimsAnalytics:
  - analyticsId (PK)
  - periodDate
  - planId (FK)
  - providerId (FK)
  - memberCount
  - totalClaims
  - approvedClaims
  - deniedClaims
  - denialRate
  - averageClaimAmount
  - totalPayment
  - claimProcessingTime (average)
  - topServiceCodes []
  - topDiagnoses []
  - costTrend {month: total}

MemberAnalytics:
  - analyticsId (PK)
  - periodDate
  - totalMembers
  - activeMembers
  - inactiveMembers
  - newEnrollments
  - terminations
  - enrollmentByAge [{ageRange: count}]
  - enrollmentByRegion [{region: count}]
  - churnRate
  - memberRetention
  - premiumTrend
  - claimsPerMember

ProviderAnalytics:
  - analyticsId (PK)
  - periodDate
  - providerId (FK)
  - patientVolume
  - claimsCount
  - rejectRate
  - denialRate
  - averageClaimAmount
  - averageProcessingTime
  - qualityScore
  - memberSatisfaction
  - networkParticipation

FinancialAnalytics:
  - analyticsId (PK)
  - periodDate
  - totalPremiumCollected
  - totalClaimsExpensed
  - medicalLossRatio (MLR)
  - administrationExpense
  - profitMargin
  - cashFlowAnalysis {inflows, outflows}
  - outstandingReceivables
  - accountsPayable

EnrollmentAnalytics:
  - analyticsId (PK)
  - periodDate
  - planId (FK)
  - enrollmentSource (EMPLOYEE, MARKETPLACE, DIRECT)
  - enrollmentCount
  - conversionRate
  - abandonment Reasons []
  - daysToEnrollment (average)
  - renewalRate
  - seasonalTrends

OperationalDashboard:
  - dashboardId (PK)
  - dashboardType (EXECUTIVE, OPERATIONS, PROVIDER, MEMBER_SERVICE)
  - refreshFrequency (REAL_TIME, HOURLY, DAILY)
  - widgets []
  - lastRefreshTime
  - viewers []
```

**Key Endpoints:**
```
GET    /analytics/claims
GET    /analytics/members
GET    /analytics/providers/{providerId}
GET    /analytics/financial
GET    /analytics/enrollment
GET    /analytics/plan/{planId}/summary
POST   /analytics/custom-report
GET    /dashboards/{dashboardId}
POST   /dashboards
PUT    /dashboards/{dashboardId}
GET    /analytics/trends/{metric}
POST   /analytics/export (Excel/PDF)
```

---

#### 12. **Document Management & eCR Service**
**Purpose:** Electronic health record storage, document management, FHIR compliance

**Key Entities (MongoDB for documents, PostgreSQL for metadata):**
```
Document:
  - documentId (PK)
  - memberId (FK)
  - documentType (MEDICAL_RECORD, LAB_RESULT, PRESCRIPTION, EOB, CONSENT_FORM)
  - documentTitle
  - documentUrl (S3 secure URL)
  - documentHash (SHA-256 for integrity)
  - uploadedDate
  - uploadedBy
  - fileSize
  - mimeType
  - sourceProvider
  - confidentiality (PUBLIC, RESTRICTED, HIGHLY_RESTRICTED)
  - createdDate
  - lastAccessedDate
  - accessLog [{
      - userId
      - accessDate
      - accessType (READ, DOWNLOAD, SHARE)
      - reason
    }]
  - retentionDate
  - disposalDate

eClinicalRecord (FHIR-compliant):
  - recordId (PK)
  - memberId (FK)
  - recordType (CLINICAL_SUMMARY, VITAL_SIGNS, MEDICATIONS, ALLERGIES, DIAGNOSES, PROCEDURES)
  - fhirFormat (JSON-LD)
  - sourceProvider
  - clinicalContent (JSONB)
  - lastUpdatedDate
  - clinicalSignificance

DocumentPermission:
  - permissionId (PK)
  - documentId (FK)
  - grantedTo (Provider/Provider ID)
  - permission (READ, DOWNLOAD, SHARE)
  - grantedDate
  - expiryDate
  - grantedBy

DocumentSharing:
  - sharingId (PK)
  - documentId (FK)
  - sharedWith (email or userId)
  - shareDate
  - expiryDate
  - accessCount
  - lastAccessedDate
  - revokedDate

EHRIntegration:
  - integrationId (PK)
  - memberId (FK)
  - externalProvider (EXTERNAL_EHR_SYSTEM)
  - lastSyncDate
  - syncStatus (SUCCESS, PENDING, FAILED)
  - syncDirection (INBOUND, OUTBOUND, BIDIRECTIONAL)
  - failureReason
```

**Key Endpoints:**
```
POST   /documents/upload
GET    /documents/{documentId}
GET    /documents/member/{memberId}
PUT    /documents/{documentId}
DELETE /documents/{documentId}
POST   /documents/{documentId}/share
GET    /documents/{documentId}/access-log
POST   /ecr/clinical-record
GET    /ecr/member/{memberId}/summary
POST   /ecr/sync-external
GET    /documents/search
POST   /documents/permissions
PUT    /documents/{documentId}/permissions/{permissionId}
```

---

### INTEGRATION SERVICES (5 Services)

#### 1. **EDI/X12 Integration Service**
**Purpose:** Electronic Data Interchange for claims, eligibility, 270/271, 837 transactions

**Key Functionality:**
- Parse and validate X12 270 (Eligibility inquiry) → 271 (Response)
- Parse and validate X12 837 (Professional claims) → 997 (Functional acknowledgment)
- 835 (Remittance Advice) processing
- 834 (Enrollment) processing
- Generate EDI files for submission
- Error detection and correction
- EDI compliance testing (HIPAA)

**Technology:**
- Spring Integration for message routing
- EDI parsing libraries (smooks, OpenEDI)
- Kafka for asynchronous processing
- PostgreSQL for EDI audit logs

**Key Entities (PostgreSQL):**
```
EDIMessage:
  - messageId (PK)
  - messageType (270, 271, 837, 835, 834)
  - messageDate
  - senderId
  - receiverId
  - rawContent (text, encrypted)
  - parsedContent (JSONB)
  - status (RECEIVED, PARSED, PROCESSED, FAILED, REJECTED)
  - processingError (if failed)
  - relatedTransactionId (ClaimId, EligibilityRequestId)

EDIAuditLog:
  - auditId (PK)
  - messageId (FK)
  - action (RECEIVED, VALIDATED, TRANSFORMED, SENT)
  - actionDate
  - details
```

**Key Endpoints:**
```
POST   /edi/receive (secure endpoint for trading partners)
POST   /edi/send
GET    /edi/status/{messageId}
GET    /edi/audit-log
POST   /edi/compliance-test
GET    /edi/837-validation/{claimId}
```

---

#### 2. **HL7/FHIR Integration Service**
**Purpose:** Health Level 7 for clinical data exchange, FHIR API for health record sharing

**Key Functionality:**
- Parse HL7 v2 messages (ADT, ORU, ORM)
- FHIR REST API for clinical data
- Bi-directional clinical record sync
- Medication reconciliation
- Problem list management
- Allergy tracking

**Technology:**
- HAPI FHIR library
- Spring Boot REST
- Kafka for async processing
- MongoDB for FHIR resources

**Key FHIR Resources:**
- Patient (member demographics)
- AllergyIntolerance
- Medication
- MedicationStatement
- Condition (diagnoses)
- Procedure
- Observation (vital signs, lab results)
- DocumentReference (clinical documents)
- Encounter

**Key Endpoints:**
```
GET    /fhir/Patient/{patientId}
GET    /fhir/Patient/
GET    /fhir/Patient/{patientId}/AllergyIntolerance
GET    /fhir/Patient/{patientId}/Condition
GET    /fhir/Patient/{patientId}/MedicationStatement
GET    /fhir/Patient/{patientId}/Observation
POST   /hl7/receive
GET    /hl7/audit-log
```

---

#### 3. **Pharmacy/PBM Integration Service**
**Purpose:** Connect to Pharmacy Benefit Managers, manage drug formulary, prior authorization for medications

**Key Functionality:**
- Real-time drug eligibility checks
- Formulary lookup
- Prior authorization submission and tracking
- Medication therapy management integration
- Generic/brand substitution rules
- Pharmacy network management

**Key Entities (MongoDB):**
```
PharmacyNetwork:
  - pharmacyId (PK)
  - pharmacyName
  - npi
  - licenseNumber
  - ncpdpId
  - addresses []
  - contact {}
  - acceptedInsurance []
  - specialties (MAIL_ORDER, SPECIALTY, RETAIL, COMPOUNDING)
  - participatingPlans []
  - reimbursementModel
  - performanceMetrics {}

DrugFormulary:
  - formularyId (PK)
  - planId (FK)
  - effectiveDate, endDate
  - drugs [{
      - ndc
      - drugName
      - tier
      - genericAvailable
      - therapeuticAlternatives []
      - requiresAuth
      - quantityLimit
      - copay
      - coinsurance
    }]

PharmacyAuthorization:
  - authId (PK)
  - memberId (FK)
  - pharmacyId (FK)
  - prescriptionId
  - drugNdc
  - status (SUBMITTED, APPROVED, DENIED, EXPIRED)
  - submitDate
  - approvalDate
  - expiryDate
  - daysSupply
  - refills
  - denialReason

MedicationTherapyManagement:
  - mtmId (PK)
  - memberId (FK)
  - pharmacistId (FK)
  - programDate
  - medications []
  - issues []
  - recommendations []
  - followUpDate
```

**Key Endpoints:**
```
POST   /pharmacy/eligibility-check
GET    /pharmacy/formulary/{planId}
POST   /pharmacy/auth-request
GET    /pharmacy/auth/{authId}/status
GET    /pharmacy/network/{pharmacyId}
POST   /pharmacy/networks
POST   /pharmacy/mtm-referral
GET    /pharmacy/mtm/{mtmId}
```

---

#### 4. **Provider Data Management Service**
**Purpose:** Maintain provider databases, credentialing, licensing verification

**Key Functionality:**
- Import provider data from multiple sources
- License and credential verification
- Malpractice history checks
- Sanction list checks (OIG, NPDB, SAM)
- Provider deactivation workflows
- Bulk provider updates

**Key Integrations:**
- Medical board databases
- NPDB (National Practitioner Data Bank)
- OIG (Office of Inspector General) sanctions list
- SAM (System for Award Management)
- DEA registrations
- State licensing boards

**Key Endpoints:**
```
POST   /providers/import-bulk
GET    /providers/{providerId}/license-verification
POST   /providers/{providerId}/sanction-check
GET    /providers/{providerId}/malpractice-history
POST   /providers/bulk-update
GET    /providers/data-quality-report
POST   /providers/deactivation-workflow/{providerId}
```

---

#### 5. **External Systems Integration Service**
**Purpose:** Connect to state/federal systems, employer systems, external databases

**Key Integrations:**
- IRS verification (income verification)
- Social Security Administration (deceased records)
- Motor vehicle records
- Credit agencies (for underwriting)
- Employer group systems
- State benefit coordination
- Medicare/Medicaid coordination

**Key Endpoints:**
```
POST   /external/verify-identity
POST   /external/check-medicare-status
GET    /external/employment-verification
POST   /external/income-verification
GET    /external/deceased-status
POST   /external/coordination-of-benefits
```

---

## Database Schemas & Entities

### PostgreSQL (Primary OLTP Database)

**Core Tables:**
1. members
2. member_addresses
3. member_contacts
4. member_eligibility
5. member_plans
6. plans
7. plan_benefits
8. plan_rates
9. coverage_rules
10. providers
11. provider_credentials
12. provider_contracts
13. claims
14. claim_lines
15. claim_diagnoses
16. claims_adjudication
17. authorizations
18. referrals
19. appeals
20. grievances
21. invoices
22. payments
23. accounts_receivable
24. underwriting_applications
25. risk_factors
26. audit_logs
27. compliance_reports
28. edi_messages
29. users (Keycloak integration)

### MongoDB (Document Store)

**Collections:**
1. providers (full document with nested arrays)
2. quality_metrics
3. network_performance
4. survey_responses
5. documents
6. eclinical_records
7. pharmacy_network
8. formularies
9. external_verification_results
10. configuration_overrides

### Redis (Cache Layer)

**Cache Keys:**
```
- member:{memberId}:profile (TTL: 1 hour)
- member:{memberId}:eligibility (TTL: 5 minutes)
- provider:{providerId}:directory (TTL: 24 hours)
- plan:{planId}:benefits (TTL: 24 hours)
- authorization:{authId}:status (TTL: 30 days)
- claim:{claimId}:adjudication (TTL: 90 days)
- provider:quality:{providerId} (TTL: 7 days)
- auth:token:blacklist:{token} (TTL: token expiry + 1 hour)
- session:{sessionId} (TTL: 24 hours)
```

### Elasticsearch (Search & Analytics)

**Indices:**
1. members-search (fuzzy search on names, IDs)
2. providers-directory (provider search)
3. claims-analytics (claim data for BI)
4. documents-search (full-text search on documents)
5. audit-logs (searchable audit trail)

---

## API Specifications

### API Gateway Configuration

**Base URL:** `https://api.ohiohealth.gov`

**Versioning:** `/v1/`, `/v2/`

**Authentication:** JWT Bearer Token (from Keycloak)

**Rate Limiting:**
- Public endpoints: 100 req/min
- Authenticated endpoints: 1000 req/min
- Provider API: 5000 req/min
- Admin API: 10000 req/min

**Response Format:**
```json
{
  "status": "SUCCESS|ERROR|VALIDATION_ERROR",
  "code": "HTTP_STATUS_CODE",
  "message": "Human-readable message",
  "data": {},
  "errors": [{"field": "fieldName", "message": "error message"}],
  "timestamp": "ISO-8601",
  "requestId": "unique-request-id",
  "traceId": "for distributed tracing"
}
```

### Common Headers
```
Authorization: Bearer <JWT_TOKEN>
X-Request-ID: <UUID>
X-Correlation-ID: <UUID>
Accept-Language: en-US
X-API-Key: <optional for service-to-service>
```

---

## 12-Month Sprint Breakdown

### SPRINTS 1-2: Foundation & Infrastructure (Weeks 1-4)

**Goals:**
- Set up development environment and CI/CD
- Infrastructure setup (Keycloak, API Gateway, Service Discovery)
- Database schema design
- Common libraries and utilities

**Sprint 1 (Weeks 1-2):**

**Tasks:**
- [ ] GitHub repository setup with branch protection
  - Main branch: production-ready code
  - Develop branch: integration branch
  - Feature branches: feature/JIRA-XXX
  - Hotfix branches: hotfix/JIRA-XXX
- [ ] Maven multi-module project structure
  ```
  health-insurance-platform/
  ├── pom.xml (parent)
  ├── common-lib/
  ├── auth-service/
  ├── member-service/
  ├── policy-service/
  ├── claims-service/
  ├── provider-service/
  ├── eligibility-service/
  ├── authorization-service/
  ├── billing-service/
  ├── underwriting-service/
  ├── quality-service/
  ├── grievance-service/
  ├── analytics-service/
  ├── document-service/
  ├── notification-service/
  ├── edi-service/
  ├── pharmacy-service/
  ├── external-integration-service/
  ├── api-gateway/
  ├── config-service/
  ├── docker-compose.yml
  └── kubernetes/
  ```

- [ ] CI/CD Pipeline (Jenkins)
  - Build stage: Maven compile + test
  - Test stage: Unit tests (target: 80% coverage) + Integration tests
  - SAST: SonarQube analysis
  - Build Docker images
  - Push to Docker registry
  - Deploy to staging on success

- [ ] Local development environment (Docker Compose)
  ```yaml
  version: '3.8'
  services:
    postgres:
      image: postgres:15
      env: POSTGRES_PASSWORD=dev123
      ports: 5432:5432
      volumes: postgres_data:/var/lib/postgresql/data
    
    mongodb:
      image: mongo:6.0
      ports: 27017:27017
      volumes: mongo_data:/data/db
    
    redis:
      image: redis:7-alpine
      ports: 6379:6379
    
    kafka:
      image: confluentinc/cp-kafka:7.0.0
      ports: 9092:9092
    
    zookeeper:
      image: confluentinc/cp-zookeeper:7.0.0
      ports: 2181:2181
    
    keycloak:
      image: keycloak/keycloak:21.0.0
      env: KEYCLOAK_ADMIN=admin, KEYCLOAK_ADMIN_PASSWORD=admin
      ports: 8080:8080
  
  volumes:
    postgres_data:
    mongo_data:
  ```

- [ ] Keycloak setup and configuration
  - Realm: ohio-health-insurance
  - Users: admin (create users later)
  - Roles: MEMBER, PROVIDER, ADMIN, CLAIMS_PROCESSOR, UNDERWRITER, FINANCE, AUDITOR
  - OAuth2 Client: api-gateway-client (for API Gateway)
  - SMTP configuration (using AWS SES)
  - User federation: LDAP (optional, for government systems)

**Sprint 1 Deliverables:**
- ✅ GitHub repo with CI/CD pipeline
- ✅ Docker Compose environment running
- ✅ Keycloak configured with realms and roles
- ✅ All 17 microservices scaffolded with Spring Boot 3.x structure

---

**Sprint 2 (Weeks 3-4):**

**Tasks:**
- [ ] PostgreSQL setup and schema design
  - Create logical database schema
  - Design 30+ tables across 7 domains
  - Create Liquibase scripts for versioning
  - Create seed data (state codes, coverage types, service codes)
  
  ```sql
  -- Example Liquibase changelog
  <databaseChangeLog>
    <changeSet author="devteam" id="1-create-members-table">
      <createTable tableName="members">
        <column name="member_id" type="UUID" defaultValueComputed="gen_random_uuid()">
          <constraints primaryKey="true"/>
        </column>
        <column name="first_name" type="VARCHAR(100)">
          <constraints nullable="false"/>
        </column>
        ...
      </createTable>
      <createIndex tableName="members" indexName="idx_member_ssn">
        <column name="ssn_encrypted"/>
      </createIndex>
    </changeSet>
  </databaseChangeLog>
  ```

- [ ] MongoDB setup
  - Create replica set (for transactions)
  - Design 10 collections
  - Create indexes for performance
  - Configure backup strategies

- [ ] Redis setup
  - Cluster setup (3 primary nodes + 3 replica nodes)
  - Persistence configuration (RDB + AOF)
  - Memory eviction policy (allkeys-lru)
  - Monitoring setup

- [ ] Common library creation
  - JWT token utilities
  - Error/Exception handling framework
  - Logging utilities (with HIPAA masking)
  - Security utilities (encryption, hashing)
  - Validation framework
  - Mapper utilities (DTO ↔ Entity)
  - Audit interceptor
  - Rate limiter implementation
  
  **Example: Common Exception Handler**
  ```java
  @RestControllerAdvice
  public class GlobalExceptionHandler {
    
    @ExceptionHandler(DataIntegrityViolationException.class)
    public ResponseEntity<?> handleDataIntegrityViolation(DataIntegrityViolationException ex) {
      return ResponseEntity.status(CONFLICT)
        .body(new ApiErrorResponse("Data integrity violation"));
    }
    
    @ExceptionHandler(EntityNotFoundException.class)
    public ResponseEntity<?> handleEntityNotFound(EntityNotFoundException ex) {
      return ResponseEntity.status(NOT_FOUND)
        .body(new ApiErrorResponse(ex.getMessage()));
    }
    
    // Error response with encryption for PII
    private String maskPII(String value) {
      return value.replaceAll("(?<=.{2}).(?=.{2})", "*");
    }
  }
  ```

- [ ] Liquibase integration
  - Version control for database schemas
  - Auto-migration on application startup
  - Rollback capabilities
  - Audit trail of schema changes

- [ ] Monitoring & Logging setup
  - Prometheus configuration (metrics collection)
  - Grafana dashboards (initial dashboards for health)
  - ELK Stack deployment
    - Elasticsearch: for log storage
    - Logstash: for log processing
    - Kibana: for visualization
  - Splunk integration (HIPAA-compliant logging)
  - Jaeger setup (distributed tracing)

**Sprint 2 Deliverables:**
- ✅ PostgreSQL with 30+ tables and Liquibase versioning
- ✅ MongoDB replica set configured
- ✅ Redis cluster operational
- ✅ Common libraries (security, logging, validation)
- ✅ Full ELK stack and monitoring running
- ✅ All developers have local environment running

---

### SPRINTS 3-4: Auth & Member Service (Weeks 5-8)

**Goals:**
- Complete Auth/Identity Service with Keycloak integration
- Build Member/Patient Service with full CRUD operations
- Implement role-based access control (RBAC)
- Create member portal backend APIs

**Sprint 3 (Weeks 5-6) - Auth Service:**

**Auth Service Architecture:**
```
┌─────────────┐
│   Keycloak  │
│   Server    │
└─────────────┘
      │
      ├─ Token Generation (JWT)
      ├─ MFA Verification
      ├─ User Management
      └─ Role Assignment
      
┌──────────────────────────┐
│  Auth Service            │
├──────────────────────────┤
│ • LoginController        │
│ • TokenController        │
│ • MFAController          │
│ • PasswordController     │
│ • UserController         │
└──────────────────────────┘
      │
      ├─ PostgreSQL (token blacklist, session)
      ├─ Redis (session cache, token blacklist)
      └─ Keycloak (user data)
```

**Tasks:**
- [ ] Auth Service scaffolding
  ```java
  @RestController
  @RequestMapping("/v1/auth")
  public class AuthController {
    
    @PostMapping("/login")
    public ResponseEntity<LoginResponse> login(@RequestBody LoginRequest req) {
      // 1. Validate credentials via Keycloak
      // 2. Check if MFA required
      // 3. Generate JWT tokens (access + refresh)
      // 4. Create session in Redis
      // 5. Log attempt in audit table
      return ResponseEntity.ok(new LoginResponse(accessToken, refreshToken, mfaRequired));
    }
    
    @PostMapping("/login/mfa/initiate")
    public ResponseEntity<?> initiateMFA(@RequestBody MFAInitRequest req) {
      // 1. Verify user from temp token
      // 2. Generate TOTP secret or send SMS
      // 3. Return challenge
      return ResponseEntity.ok(new MFAInitResponse(challenge));
    }
    
    @PostMapping("/login/mfa/verify")
    public ResponseEntity<LoginResponse> verifyMFA(@RequestBody MFAVerifyRequest req) {
      // 1. Verify TOTP/SMS code
      // 2. If valid, generate full JWT
      // 3. Destroy temp token
      return ResponseEntity.ok(new LoginResponse(accessToken, refreshToken));
    }
    
    @PostMapping("/refresh")
    public ResponseEntity<TokenResponse> refresh(@RequestBody RefreshRequest req) {
      // 1. Validate refresh token
      // 2. Check if blacklisted
      // 3. Generate new access token
      return ResponseEntity.ok(new TokenResponse(newAccessToken));
    }
    
    @GetMapping("/validate")
    public ResponseEntity<TokenValidationResponse> validate(@RequestHeader String authorization) {
      // 1. Extract JWT from header
      // 2. Validate signature
      // 3. Check expiry
      // 4. Check blacklist
      return ResponseEntity.ok(new TokenValidationResponse(isValid, userId, roles));
    }
    
    @PostMapping("/logout")
    public ResponseEntity<?> logout(@RequestHeader String authorization) {
      // 1. Add token to blacklist in Redis
      // 2. Invalidate session
      // 3. Log logout event
      return ResponseEntity.ok(new ApiResponse("Logged out successfully"));
    }
    
    @PostMapping("/password-reset")
    public ResponseEntity<?> initiatePasswordReset(@RequestBody PasswordResetRequest req) {
      // 1. Find user by email
      // 2. Generate reset token
      // 3. Send email with reset link
      // 4. Save reset token in Redis (24-hour TTL)
      return ResponseEntity.ok(new ApiResponse("Reset link sent to email"));
    }
  }
  ```

- [ ] Keycloak integration libraries
  - RestTemplate client for Keycloak API
  - Token validation interceptor
  - MFA implementations (TOTP, SMS via Twilio)
  - Password policy enforcement

- [ ] JWT Token implementation
  - Custom claims (userId, roles, permissions)
  - Token signing with RS256
  - Token expiry (access: 15 min, refresh: 7 days)
  - Token rotation on each refresh

- [ ] Token Blacklist Service (Redis-backed)
  ```java
  @Service
  public class TokenBlacklistService {
    
    @Autowired
    private RedisTemplate<String, String> redisTemplate;
    
    public void blacklistToken(String token) {
      String jti = extractJTI(token);
      long expiryTime = extractExpiryTime(token);
      redisTemplate.opsForValue().set(
        "blacklist:" + jti, 
        "true",
        Duration.ofSeconds(expiryTime - System.currentTimeMillis()/1000)
      );
    }
    
    public boolean isBlacklisted(String token) {
      String jti = extractJTI(token);
      return redisTemplate.hasKey("blacklist:" + jti);
    }
  }
  ```

- [ ] MFA implementations
  - TOTP (Time-based One-Time Password) using Google Authenticator
  - SMS via Twilio (backup method)
  - Security questions (tertiary method)
  - Backup codes for account recovery

- [ ] Unit tests for Auth Service
  - Test login flow with valid credentials
  - Test login flow with invalid credentials
  - Test MFA flow
  - Test token refresh
  - Test token blacklisting
  - Test concurrent login attempts

**Sprint 3 Deliverables:**
- ✅ Auth Service with Keycloak integration
- ✅ JWT token generation and validation
- ✅ MFA implementation (TOTP + SMS)
- ✅ Token blacklist management
- ✅ Comprehensive authentication unit & integration tests

---

**Sprint 4 (Weeks 7-8) - Member Service:**

**Member Service Architecture:**
```
┌──────────────────────────┐
│  Member Service          │
├──────────────────────────┤
│ • MemberController       │
│ • EligibilityController  │
│ • EnrollmentController   │
│ • DependentController    │
│ • AddressController      │
│ • ConsentController      │
└──────────────────────────┘
      │
      ├─ PostgreSQL (member data)
      ├─ Redis (member cache)
      ├─ Kafka (member events)
      └─ Auth Service (authentication)
```

**Tasks:**
- [ ] Member entity and repository creation
  ```java
  @Entity
  @Table(name = "members", indexes = {
    @Index(name = "idx_ssn", columnList = "ssn_encrypted"),
    @Index(name = "idx_email", columnList = "email_encrypted"),
    @Index(name = "idx_status", columnList = "status")
  })
  public class Member {
    
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID memberId;
    
    @Column(nullable = false)
    private String firstName;
    
    @Column(nullable = false)
    private String lastName;
    
    @Column(nullable = false)
    @Temporal(TemporalType.DATE)
    private LocalDate dateOfBirth;
    
    @Encrypted
    @Column(nullable = false, unique = true)
    private String ssn;
    
    @Encrypted
    @Column(nullable = false)
    private String email;
    
    @Enumerated(EnumType.STRING)
    private MemberStatus status;
    
    @OneToMany(mappedBy = "member", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<MemberAddress> addresses = new ArrayList<>();
    
    @OneToMany(mappedBy = "member", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<MemberContact> contacts = new ArrayList<>();
    
    @OneToMany(mappedBy = "member", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<MemberEligibility> eligibilities = new ArrayList<>();
    
    @CreatedDate
    @Column(nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @LastModifiedDate
    @Column(nullable = false)
    private LocalDateTime updatedAt;
    
    // Getters and Setters
  }
  ```

- [ ] Member Service implementation
  ```java
  @Service
  @Transactional
  public class MemberService {
    
    @Autowired
    private MemberRepository memberRepository;
    
    @Autowired
    private RedisTemplate<String, Member> redisTemplate;
    
    @Autowired
    private KafkaTemplate<String, MemberEvent> kafkaTemplate;
    
    @Autowired
    private AuditService auditService;
    
    // Create new member
    public MemberDTO createMember(MemberCreateRequest request, String createdBy) {
      // 1. Validate request
      // 2. Check for duplicates (SSN, email)
      // 3. Encrypt PII fields
      // 4. Save to database
      // 5. Cache in Redis
      // 6. Publish event to Kafka
      // 7. Log audit trail
      
      Member member = new Member();
      member.setFirstName(request.getFirstName());
      member.setLastName(request.getLastName());
      member.setDateOfBirth(request.getDateOfBirth());
      member.setSsn(encryptionService.encrypt(request.getSsn()));
      member.setEmail(encryptionService.encrypt(request.getEmail()));
      member.setStatus(MemberStatus.ACTIVE);
      
      Member savedMember = memberRepository.save(member);
      
      // Cache
      redisTemplate.opsForValue().set(
        "member:" + savedMember.getMemberId(),
        savedMember,
        Duration.ofHours(1)
      );
      
      // Event
      kafkaTemplate.send("member-events", 
        new MemberEvent(savedMember.getMemberId(), EventType.MEMBER_CREATED, LocalDateTime.now()));
      
      // Audit
      auditService.logAction(AuditAction.CREATE, "Member", savedMember.getMemberId().toString(), null, savedMember, createdBy);
      
      return memberMapper.toDTO(savedMember);
    }
    
    // Get member with caching
    public MemberDTO getMember(UUID memberId) {
      // 1. Check Redis cache first
      // 2. If not found, fetch from database
      // 3. Update cache
      // 4. Decrypt PII before returning
      
      Member member = redisTemplate.opsForValue().get("member:" + memberId);
      if (member == null) {
        member = memberRepository.findById(memberId)
          .orElseThrow(() -> new EntityNotFoundException("Member not found"));
        redisTemplate.opsForValue().set(
          "member:" + memberId,
          member,
          Duration.ofHours(1)
        );
      }
      return memberMapper.toDTO(member);
    }
    
    // Search members
    public Page<MemberDTO> searchMembers(String query, Pageable pageable) {
      // Search by name, SSN, email
      // Use Elasticsearch for full-text search in larger dataset
      Page<Member> members = memberRepository.findByNameOrSSNOrEmail(query, pageable);
      return members.map(memberMapper::toDTO);
    }
    
    // Enroll member in plan
    public void enrollMember(UUID memberId, MemberEnrollmentRequest request) {
      Member member = memberRepository.findById(memberId)
        .orElseThrow(() -> new EntityNotFoundException("Member not found"));
      
      MemberPlan memberPlan = new MemberPlan();
      memberPlan.setMember(member);
      memberPlan.setPlans(request.getPlanIds());
      memberPlan.setEffectiveDate(request.getEffectiveDate());
      memberPlan.setStatus(EnrollmentStatus.ACTIVE);
      
      // ... save, cache, event, audit
      kafkaTemplate.send("enrollment-events", new EnrollmentEvent(...));
    }
    
    // Terminate membership
    public void terminateMember(UUID memberId, String reason) {
      Member member = memberRepository.findById(memberId)
        .orElseThrow(() -> new EntityNotFoundException("Member not found"));
      
      member.setStatus(MemberStatus.TERMINATED);
      member.setTerminationDate(LocalDate.now());
      
      memberRepository.save(member);
      // Invalidate cache
      redisTemplate.delete("member:" + memberId);
      // Publish event
      kafkaTemplate.send("member-events", 
        new MemberEvent(memberId, EventType.MEMBER_TERMINATED, LocalDateTime.now()));
    }
  }
  ```

- [ ] Member Controller with REST endpoints
  ```java
  @RestController
  @RequestMapping("/v1/members")
  @RequiredArgsConstructor
  public class MemberController {
    
    private final MemberService memberService;
    
    @PostMapping
    public ResponseEntity<MemberDTO> createMember(@RequestBody @Valid MemberCreateRequest request,
      @AuthenticationPrincipal JwtAuthenticationToken token) {
      MemberDTO member = memberService.createMember(request, token.getName());
      return ResponseEntity.status(HttpStatus.CREATED).body(member);
    }
    
    @GetMapping("/{memberId}")
    public ResponseEntity<MemberDTO> getMember(@PathVariable UUID memberId) {
      return ResponseEntity.ok(memberService.getMember(memberId));
    }
    
    @PutMapping("/{memberId}")
    public ResponseEntity<MemberDTO> updateMember(@PathVariable UUID memberId,
      @RequestBody @Valid MemberUpdateRequest request,
      @AuthenticationPrincipal JwtAuthenticationToken token) {
      MemberDTO member = memberService.updateMember(memberId, request, token.getName());
      return ResponseEntity.ok(member);
    }
    
    @GetMapping
    public ResponseEntity<Page<MemberDTO>> searchMembers(
      @RequestParam String query,
      @PageableDefault(size = 20) Pageable pageable) {
      Page<MemberDTO> members = memberService.searchMembers(query, pageable);
      return ResponseEntity.ok(members);
    }
    
    @PostMapping("/{memberId}/enroll")
    public ResponseEntity<?> enrollMember(@PathVariable UUID memberId,
      @RequestBody @Valid MemberEnrollmentRequest request,
      @AuthenticationPrincipal JwtAuthenticationToken token) {
      memberService.enrollMember(memberId, request);
      return ResponseEntity.ok(new ApiResponse("Member enrolled successfully"));
    }
    
    @PostMapping("/{memberId}/terminate")
    public ResponseEntity<?> terminateMember(@PathVariable UUID memberId,
      @RequestBody @Valid TerminationRequest request,
      @AuthenticationPrincipal JwtAuthenticationToken token) {
      memberService.terminateMember(memberId, request.getReason());
      return ResponseEntity.ok(new ApiResponse("Member terminated successfully"));
    }
  }
  ```

- [ ] Member Address and Contact management
- [ ] Member Eligibility endpoints
- [ ] Member Consent management
- [ ] Integration with Auth Service (JWT validation)
- [ ] Kafka event publishing (member-events topic)
- [ ] Comprehensive unit tests (target 80%+ coverage)
- [ ] Integration tests with database and Redis
- [ ] API documentation with Springdoc-OpenAPI

**Sprint 4 Deliverables:**
- ✅ Member Service fully operational
- ✅ All CRUD endpoints tested
- ✅ Caching strategy implemented
- ✅ Event publishing to Kafka
- ✅ Comprehensive test coverage (80%+)
- ✅ API documentation with Swagger/OpenAPI

---

### SPRINTS 5-6: Policy & Provider Services (Weeks 9-12)

**Goals:**
- Build Policy/Product Service with benefit management
- Build Provider/Network Service with directory and credentialing
- Implement provider search and filtering

**Sprint 5 (Weeks 9-10) - Policy Service:**

**Tasks:**
- [ ] Insurance Plan entity and repository
- [ ] Plan Benefit management
- [ ] Plan Rate management
- [ ] Coverage Rules engine
  ```java
  @Service
  public class CoverageRulesEngine {
    
    public boolean isCovered(UUID planId, String serviceCode, String diagnosis) {
      // 1. Get plan from cache/DB
      // 2. Find coverage rule matching serviceCode
      // 3. Check if diagnosis is in exclusion list
      // 4. Return coverage determination
      
      Plan plan = planRepository.findById(planId).orElseThrow();
      CoverageRule rule = plan.getCoverageRules().stream()
        .filter(r -> r.getServiceType().equals(serviceCode))
        .findFirst()
        .orElse(null);
      
      if (rule == null) return false;
      
      return !rule.getExcludedDiagnoses().contains(diagnosis);
    }
    
    public BenefitCalculation calculateBenefit(UUID planId, String serviceCode, 
      BigDecimal chargeAmount, boolean isInNetwork) {
      // 1. Get plan and benefit
      // 2. Calculate deductible impact
      // 3. Calculate copay vs coinsurance
      // 4. Check quantity/frequency limits
      // 5. Return calculation breakdown
      
      Plan plan = planRepository.findById(planId).orElseThrow();
      PlanBenefit benefit = plan.getBenefits().stream()
        .filter(b -> b.getBenefitType().equals(serviceCode))
        .findFirst()
        .orElseThrow();
      
      BenefitCalculation calc = new BenefitCalculation();
      
      // Network determination
      BigDecimal copay = isInNetwork ? benefit.getCopay() : benefit.getOutOfNetworkCopay();
      BigDecimal coinsurance = isInNetwork ? benefit.getCoinsurance() : benefit.getOutOfNetworkCoinsurance();
      
      // Deductible (simplified - would need member deductible tracking)
      BigDecimal deductible = chargeAmount.min(benefit.getDeductible());
      
      // Coinsurance
      BigDecimal afterDeductible = chargeAmount.subtract(deductible);
      BigDecimal coinsPortion = afterDeductible.multiply(coinsurance);
      
      // Total member responsibility
      BigDecimal memberCost = copay.add(deductible).add(coinsPortion);
      BigDecimal insurerCost = chargeAmount.subtract(memberCost);
      
      calc.setMemberCost(memberCost);
      calc.setInsurerCost(insurerCost);
      calc.setDeductibleApplied(deductible);
      calc.setCopayApplied(copay);
      calc.setCoinsuranceApplied(coinsPortion);
      
      return calc;
    }
  }
  ```

- [x] Formulary drug management
- [ ] Exclusion rules
- [ ] Policy Service REST endpoints
- [ ] Caching strategy for plans (24-hour TTL)
- [ ] Test coverage for all plan operations
- [ ] API documentation

**Sprint 5 Deliverables:**
- ✅ Policy Service with full plan management
- ✅ Coverage rules engine
- ✅ Formulary management
- ✅ Caching implementation
- ✅ Test coverage 80%+

---

**Sprint 6 (Weeks 11-12) - Provider Service:**

**Tasks:**
- [ ] Provider entity (MongoDB document)
  ```
  {
    "_id": ObjectId,
    "providerId": UUID,
    "npi": "1234567890",
    "firstName": "John",
    "lastName": "Smith",
    "providerType": "INDIVIDUAL",
    "specialties": ["CARDIOLOGY", "INTERNAL_MEDICINE"],
    "status": "CREDENTIALED",
    "credentials": [
      {
        "licenseNumber": "OH-123456",
        "licenseState": "OH",
        "licenseType": "MD",
        "issueDate": ISODate,
        "expiryDate": ISODate,
        "status": "ACTIVE"
      }
    ],
    "addresses": [
      {
        "type": "OFFICE",
        "street": "123 Main St",
        "city": "Columbus",
        "state": "OH",
        "zipcode": "43210",
        "isPrimary": true,
        "hours": [
          {
            "day": "MONDAY",
            "openTime": "08:00",
            "closeTime": "17:00"
          }
        ]
      }
    ],
    "qualityMetrics": {
      "starRating": 4.5,
      "patientSatisfaction": 92,
      "readmissionRate": 8.5,
      "lastUpdated": ISODate
    },
    "participatingPlans": ["PLAN-001", "PLAN-002"],
    "acceptingNewPatients": true,
    "languages": ["ENGLISH", "SPANISH"],
    "createdAt": ISODate,
    "updatedAt": ISODate
  }
  ```

- [ ] Provider credentialing workflow
  ```java
  @Service
  @Transactional
  public class CredentialingService {
    
    public void submitForCredentialing(UUID providerId, CredentialingRequest request) {
      // 1. Create credentialing application
      // 2. Request external verifications
      // 3. Start background checks
      // 4. Publish event
      
      CredentialingApplication app = new CredentialingApplication();
      app.setProviderId(providerId);
      app.setStatus(CredentialingStatus.SUBMITTED);
      app.setSubmissionDate(LocalDateTime.now());
      
      credentialingRepository.save(app);
      
      // Trigger verification tasks
      verificationService.verifyLicense(providerId, request.getLicenseNumber());
      verificationService.checkMalpracticeHistory(providerId);
      verificationService.checkSanctionsList(providerId);
      
      kafkaTemplate.send("provider-events", 
        new ProviderEvent(providerId, EventType.CREDENTIALING_STARTED));
    }
    
    public void updateCredentialingStatus(UUID providerId, CredentialingStatus status) {
      // Update status and notify
      CredentialingApplication app = credentialingRepository.findByProviderId(providerId);
      app.setStatus(status);
      credentialingRepository.save(app);
      
      if (status == CredentialingStatus.APPROVED) {
        providerService.updateProviderStatus(providerId, ProviderStatus.CREDENTIALED);
        kafkaTemplate.send("provider-events", 
          new ProviderEvent(providerId, EventType.CREDENTIALING_APPROVED));
      }
    }
  }
  ```

- [ ] Provider search with Elasticsearch
  ```java
  @Service
  public class ProviderSearchService {
    
    @Autowired
    private RestHighLevelClient elasticsearchClient;
    
    public List<ProviderDTO> searchProviders(ProviderSearchCriteria criteria) {
      BoolQuery.Builder boolQuery = QueryBuilders.boolQuery();
      
      if (criteria.getSpecialty() != null) {
        boolQuery.must(QueryBuilders.matchQuery("specialties", criteria.getSpecialty()));
      }
      
      if (criteria.getCity() != null) {
        boolQuery.must(QueryBuilders.nestedQuery("addresses",
          QueryBuilders.matchQuery("addresses.city", criteria.getCity())));
      }
      
      if (criteria.getAcceptingNewPatients()) {
        boolQuery.must(QueryBuilders.termQuery("acceptingNewPatients", true));
      }
      
      SearchRequest searchRequest = new SearchRequest("providers-directory");
      SearchSourceBuilder sourceBuilder = new SearchSourceBuilder()
        .query(boolQuery.build())
        .size(20)
        .from((criteria.getPage() - 1) * 20);
      
      searchRequest.source(sourceBuilder);
      
      SearchResponse response = elasticsearchClient.search(searchRequest);
      
      return Arrays.stream(response.getHits().getHits())
        .map(hit -> providerMapper.toDTO((Map) hit.getSourceAsMap()))
        .collect(Collectors.toList());
    }
  }
  ```

- [ ] Provider Directory API
  ```java
  @RestController
  @RequestMapping("/v1/providers")
  public class ProviderController {
    
    @GetMapping("/directory")
    public ResponseEntity<Page<ProviderDirectoryDTO>> searchDirectory(
      @RequestParam(required = false) String specialty,
      @RequestParam(required = false) String city,
      @RequestParam(required = false) Boolean acceptingNewPatients,
      @PageableDefault(size = 20) Pageable pageable) {
      
      ProviderSearchCriteria criteria = ProviderSearchCriteria.builder()
        .specialty(specialty)
        .city(city)
        .acceptingNewPatients(acceptingNewPatients)
        .page(pageable.getPageNumber() + 1)
        .build();
      
      Page<ProviderDirectoryDTO> providers = providerService.searchDirectory(criteria, pageable);
      return ResponseEntity.ok(providers);
    }
    
    @PostMapping
    public ResponseEntity<ProviderDTO> createProvider(@RequestBody @Valid ProviderCreateRequest request) {
      ProviderDTO provider = providerService.createProvider(request);
      return ResponseEntity.status(HttpStatus.CREATED).body(provider);
    }
    
    @GetMapping("/{providerId}")
    public ResponseEntity<ProviderDTO> getProvider(@PathVariable UUID providerId) {
      ProviderDTO provider = providerService.getProvider(providerId);
      return ResponseEntity.ok(provider);
    }
    
    @PostMapping("/{providerId}/credentials")
    public ResponseEntity<?> submitCredentialing(@PathVariable UUID providerId,
      @RequestBody @Valid CredentialingRequest request) {
      credentialingService.submitForCredentialing(providerId, request);
      return ResponseEntity.ok(new ApiResponse("Credentialing application submitted"));
    }
    
    @GetMapping("/{providerId}/credentials")
    public ResponseEntity<List<CredentialDTO>> getCredentials(@PathVariable UUID providerId) {
      List<CredentialDTO> credentials = providerService.getCredentials(providerId);
      return ResponseEntity.ok(credentials);
    }
    
    @PostMapping("/{providerId}/contracts")
    public ResponseEntity<?> createContract(@PathVariable UUID providerId,
      @RequestBody @Valid ContractRequest request) {
      providerService.createContract(providerId, request);
      return ResponseEntity.ok(new ApiResponse("Contract created successfully"));
    }
  }
  ```

- [ ] Provider contract management
- [ ] Provider credentialing integration with external systems
- [ ] Quality metrics integration
- [ ] Sync with external provider data sources
- [ ] Redis caching for provider directory
- [ ] Elasticsearch indexing

**Sprint 6 Deliverables:**
- ✅ Provider Service with MongoDB
- ✅ Credentialing workflow
- ✅ Provider search with Elasticsearch
- ✅ Quality metrics tracking
- ✅ Contract management
- ✅ Full test coverage

---

### SPRINTS 7-8: Eligibility & Claims Services (Weeks 13-16)

**Goals:**
- Build Eligibility Verification Service for real-time checks
- Build Claims Service with adjudication workflow
- Implement Temporal for claims processing orchestration

**Sprint 7 (Weeks 13-14) - Eligibility Service:**

**Tasks:**
- [ ] Eligibility Service architecture
  ```java
  @Service
  @Transactional
  public class EligibilityService {
    
    @Autowired
    private MemberRepository memberRepository;
    
    @Autowired
    private PlanRepository planRepository;
    
    @Autowired
    private RedisTemplate<String, EligibilityResponse> redisTemplate;
    
    @Autowired
    private AuditService auditService;
    
    public EligibilityResponse checkEligibility(EligibilityCheckRequest request) {
      // 1. Check Redis cache first (5-minute TTL)
      String cacheKey = generateCacheKey(request);
      EligibilityResponse cached = redisTemplate.opsForValue().get(cacheKey);
      if (cached != null) {
        return cached;
      }
      
      // 2. Validate member exists and is active
      Member member = memberRepository.findById(request.getMemberId())
        .orElseThrow(() -> new EntityNotFoundException("Member not found"));
      
      if (member.getStatus() != MemberStatus.ACTIVE) {
        return EligibilityResponse.notEligible("Member is not active");
      }
      
      // 3. Verify eligibility at service date
      MemberEligibility eligibility = member.getEligibilities().stream()
        .filter(e -> e.getPlanId().equals(request.getPlanId()))
        .filter(e -> isActiveOnDate(e, request.getServiceDate()))
        .findFirst()
        .orElse(null);
      
      if (eligibility == null) {
        return EligibilityResponse.notEligible("No active coverage for plan on service date");
      }
      
      // 4. Get plan benefits
      Plan plan = planRepository.findById(request.getPlanId()).orElseThrow();
      
      // 5. Build response with benefit details
      EligibilityResponse response = EligibilityResponse.builder()
        .isEligible(true)
        .memberId(request.getMemberId())
        .planId(request.getPlanId())
        .planName(plan.getPlanName())
        .benefits(getBenefitDetails(plan))
        .deductible(eligibility.getDeductibleRemaining())
        .outOfPocketMax(eligibility.getOopRemaining())
        .build();
      
      // 6. Cache response
      redisTemplate.opsForValue().set(cacheKey, response, Duration.ofMinutes(5));
      
      // 7. Audit
      auditService.logEligibilityCheck(request.getMemberId(), request.getProviderId(), 
        request.getServiceDate(), response.isEligible());
      
      return response;
    }
    
    private boolean isActiveOnDate(MemberEligibility e, LocalDate serviceDate) {
      return !serviceDate.isBefore(e.getEffectiveDate()) && 
             !serviceDate.isAfter(e.getEndDate());
    }
    
    private BenefitDetails getBenefitDetails(Plan plan) {
      return BenefitDetails.builder()
        .copay(plan.getPrimaryCareCopay())
        .coinsurance(plan.getCoinsurance())
        .deductible(plan.getDeductible())
        .outOfPocketMax(plan.getOutOfPocketMax())
        .build();
    }
  }
  ```

- [ ] Eligibility Request and Response entities
- [ ] Real-time eligibility check endpoint
  ```java
  @RestController
  @RequestMapping("/v1/eligibility")
  public class EligibilityController {
    
    @PostMapping("/verify")
    public ResponseEntity<EligibilityResponse> verify(@RequestBody @Valid EligibilityCheckRequest request) {
      EligibilityResponse response = eligibilityService.checkEligibility(request);
      return ResponseEntity.ok(response);
    }
    
    @GetMapping("/{memberId}/{planId}")
    public ResponseEntity<EligibilityResponse> getEligibility(
      @PathVariable UUID memberId,
      @PathVariable UUID planId,
      @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate serviceDate) {
      
      LocalDate checkDate = serviceDate != null ? serviceDate : LocalDate.now();
      EligibilityCheckRequest request = EligibilityCheckRequest.builder()
        .memberId(memberId)
        .planId(planId)
        .serviceDate(checkDate)
        .build();
      
      EligibilityResponse response = eligibilityService.checkEligibility(request);
      return ResponseEntity.ok(response);
    }
    
    @PostMapping("/batch-verify")
    public ResponseEntity<List<EligibilityResponse>> batchVerify(
      @RequestBody @Valid List<EligibilityCheckRequest> requests) {
      List<EligibilityResponse> responses = requests.parallelStream()
        .map(eligibilityService::checkEligibility)
        .collect(Collectors.toList());
      return ResponseEntity.ok(responses);
    }
  }
  ```

- [ ] Cache invalidation strategy (member updates clear eligibility cache)
- [ ] EDI 270/271 integration
- [ ] Benefit summary generation
- [ ] Eligibility change tracking
- [ ] Unit and integration tests

**Sprint 7 Deliverables:**
- ✅ Eligibility Service with real-time checks
- ✅ 5-minute cache for performance
- ✅ EDI 270/271 parsing
- ✅ Comprehensive test coverage

---

**Sprint 8 (Weeks 15-16) - Claims Service & Temporal Orchestration:**

**Claims Processing Workflow:**
```
┌─────────────────────────────────────────────────────┐
│          Claims Temporal Workflow                   │
├─────────────────────────────────────────────────────┤
│                                                     │
│  1. ReceiveClaimActivity                            │
│     ├─ Parse claim (EDI 837 or JSON)                │
│     ├─ Validate format                              │
│     └─ Create claim record                          │
│                    │                                │
│  2. ValidateEligibilityActivity                     │
│     ├─ Check member exists                          │
│     ├─ Check eligibility at service date            │
│     └─ Check coverage for service                   │
│                    │                                │
│  3. CheckAuthorizationActivity                      │
│     ├─ Determine if pre-auth required               │
│     └─ Verify authorization exists                  │
│                    │                                │
│  4. AdjudicateClaimActivity                         │
│     ├─ Apply deductible                             │
│     ├─ Apply copay                                  │
│     ├─ Calculate coinsurance                        │
│     ├─ Check frequency/quantity limits              │
│     └─ Determine approval/denial                    │
│                    │                                │
│  5. GenerateEOBActivity                             │
│     ├─ Create EOB document                          │
│     └─ Save to document store                       │
│                    │                                │
│  6. QueuePaymentActivity                            │
│     ├─ Create payment instruction                   │
│     └─ Send to billing service                      │
│                    │                                │
│  7. NotifyParties Activity                          │
│     ├─ Send EOB to member                           │
│     ├─ Send remittance to provider                  │
│     └─ Log completion                               │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Tasks:**
- [ ] Set up Temporal server (docker container)
  ```bash
  docker run -d -p 7233:7233 -p 8081:8081 \
    -e TEMPORAL_POSTGRES_HOST=postgres \
    temporalio/auto-setup:latest
  ```

- [ ] Claim entity and Temporal workflow
  ```java
  // Temporal Workflow Interface
  @WorkflowInterface
  public interface ClaimProcessingWorkflow {
    
    @WorkflowMethod
    ClaimProcessingResult processClaimWorkflow(ClaimProcessingRequest request);
  }
  
  // Temporal Workflow Implementation
  @WorkflowImpl
  public class ClaimProcessingWorkflowImpl implements ClaimProcessingWorkflow {
    
    private final ClaimProcessingActivities activities = 
      Workflow.newActivityStub(ClaimProcessingActivities.class);
    
    @Override
    public ClaimProcessingResult processClaimWorkflow(ClaimProcessingRequest request) {
      // Step 1: Receive and validate claim
      ClaimValidationResult validationResult = 
        activities.validateClaim(request.getClaimData());
      
      if (!validationResult.isValid()) {
        return ClaimProcessingResult.failed(validationResult.getErrors());
      }
      
      // Step 2: Check eligibility
      EligibilityResult eligibilityResult = 
        activities.checkEligibility(request.getMemberId(), request.getServiceDate());
      
      if (!eligibilityResult.isEligible()) {
        return ClaimProcessingResult.denied("Member not eligible");
      }
      
      // Step 3: Check authorization if required
      if (request.requiresPreAuth()) {
        AuthorizationResult authResult = 
          activities.verifyAuthorization(request.getAuthorizationId());
        
        if (!authResult.isAuthorized()) {
          return ClaimProcessingResult.denied("Pre-authorization not found or expired");
        }
      }
      
      // Step 4: Adjudicate claim
      AdjudicationResult adjudicationResult = 
        activities.adjudicateClaim(request.getClaimData());
      
      // Step 5: Generate EOB
      EOBResult eobResult = 
        activities.generateEOB(request.getClaimId(), adjudicationResult);
      
      // Step 6: Queue payment
      activities.queuePayment(request.getClaimId(), adjudicationResult);
      
      // Step 7: Notify parties
      activities.notifyParties(request.getMemberId(), request.getProviderId(), 
        request.getClaimId(), adjudicationResult);
      
      // Step 8: Complete claim
      activities.completeClaimProcessing(request.getClaimId());
      
      return ClaimProcessingResult.success(adjudicationResult);
    }
  }
  
  // Temporal Activities
  @ActivityInterface
  public interface ClaimProcessingActivities {
    
    ClaimValidationResult validateClaim(ClaimData claimData);
    
    EligibilityResult checkEligibility(UUID memberId, LocalDate serviceDate);
    
    AuthorizationResult verifyAuthorization(String authorizationId);
    
    AdjudicationResult adjudicateClaim(ClaimData claimData);
    
    EOBResult generateEOB(String claimId, AdjudicationResult adjudication);
    
    void queuePayment(String claimId, AdjudicationResult adjudication);
    
    void notifyParties(UUID memberId, UUID providerId, String claimId, 
      AdjudicationResult adjudication);
    
    void completeClaimProcessing(String claimId);
  }
  
  // Activity Implementation
  @Service
  public class ClaimProcessingActivitiesImpl implements ClaimProcessingActivities {
    
    @Autowired
    private ClaimRepository claimRepository;
    
    @Autowired
    private EligibilityService eligibilityService;
    
    @Autowired
    private CoverageRulesEngine coverageRulesEngine;
    
    @Autowired
    private KafkaTemplate<String, ClaimEvent> kafkaTemplate;
    
    @Override
    public ClaimValidationResult validateClaim(ClaimData claimData) {
      // Validate required fields, format, structure
      ClaimValidationResult result = new ClaimValidationResult();
      
      if (claimData.getMemberId() == null) {
        result.addError("Member ID is required");
      }
      if (claimData.getServiceLines() == null || claimData.getServiceLines().isEmpty()) {
        result.addError("At least one service line is required");
      }
      
      return result;
    }
    
    @Override
    public AdjudicationResult adjudicateClaim(ClaimData claimData) {
      AdjudicationResult result = new AdjudicationResult();
      
      BigDecimal totalCharges = BigDecimal.ZERO;
      BigDecimal totalAllowed = BigDecimal.ZERO;
      BigDecimal totalMemberResponsibility = BigDecimal.ZERO;
      BigDecimal totalInsurerPayment = BigDecimal.ZERO;
      
      // Process each service line
      for (ServiceLine line : claimData.getServiceLines()) {
        // Check coverage
        boolean isCovered = coverageRulesEngine.isCovered(claimData.getPlanId(),
          line.getServiceCode(), claimData.getPrimaryDiagnosis());
        
        if (!isCovered) {
          result.addDenialLine(line.getLineNumber(), "Service not covered");
          continue;
        }
        
        // Calculate benefit
        BenefitCalculation benefit = coverageRulesEngine.calculateBenefit(
          claimData.getPlanId(),
          line.getServiceCode(),
          line.getChargeAmount(),
          line.isInNetwork()
        );
        
        // Accumulate totals
        totalCharges = totalCharges.add(line.getChargeAmount());
        totalAllowed = totalAllowed.add(benefit.getAllowedAmount());
        totalMemberResponsibility = totalMemberResponsibility.add(benefit.getMemberCost());
        totalInsurerPayment = totalInsurerPayment.add(benefit.getInsurerCost());
        
        result.addApprovedLine(line.getLineNumber(), benefit);
      }
      
      // Build final result
      result.setTotalCharges(totalCharges);
      result.setTotalAllowed(totalAllowed);
      result.setMemberResponsibility(totalMemberResponsibility);
      result.setInsurerPayment(totalInsurerPayment);
      result.setStatus(result.getDenialLines().isEmpty() ? 
        ClaimStatus.APPROVED : ClaimStatus.APPROVED_WITH_DENIAL);
      
      return result;
    }
  }
  ```

- [ ] Claims REST controller
  ```java
  @RestController
  @RequestMapping("/v1/claims")
  @RequiredArgsConstructor
  public class ClaimController {
    
    private final ClaimService claimService;
    private final WorkflowClient workflowClient;
    
    @PostMapping("/submit")
    public ResponseEntity<ClaimSubmissionResponse> submitClaim(
      @RequestBody @Valid ClaimSubmissionRequest request) {
      
      // Create claim in DRAFT status
      Claim claim = claimService.createClaim(request);
      
      // Start Temporal workflow
      ClaimProcessingRequest workflowRequest = ClaimProcessingRequest.builder()
        .claimId(claim.getClaimId())
        .memberId(claim.getMemberId())
        .serviceDate(claim.getServiceFromDate())
        .requiresPreAuth(claim.isRequiresPreAuth())
        .claimData(request)
        .build();
      
      String workflowId = "claim-" + claim.getClaimId();
      WorkflowOptions options = WorkflowOptions.newBuilder()
        .setWorkflowId(workflowId)
        .setTaskQueue("claim-processing")
        .setWorkflowExecutionTimeout(Duration.ofHours(24))
        .build();
      
      ClaimProcessingWorkflow workflow = workflowClient.newWorkflowStub(
        ClaimProcessingWorkflow.class,
        options
      );
      
      WorkflowExecution execution = WorkflowClient.start(workflow::processClaimWorkflow, workflowRequest);
      
      return ResponseEntity.status(HttpStatus.ACCEPTED)
        .body(new ClaimSubmissionResponse(
          claim.getClaimId(),
          "Claim submitted for processing",
          execution.getWorkflowId()
        ));
    }
    
    @GetMapping("/{claimId}")
    public ResponseEntity<ClaimDTO> getClaim(@PathVariable String claimId) {
      ClaimDTO claim = claimService.getClaim(claimId);
      return ResponseEntity.ok(claim);
    }
    
    @GetMapping("/{claimId}/eob")
    public ResponseEntity<EOBResponse> getEOB(@PathVariable String claimId) {
      EOBResponse eob = claimService.getEOB(claimId);
      return ResponseEntity.ok(eob);
    }
    
    @PostMapping("/batch-submit")
    public ResponseEntity<?> batchSubmitClaims(@RequestBody List<ClaimSubmissionRequest> requests) {
      // Submit multiple claims in batch
      List<ClaimSubmissionResponse> responses = requests.stream()
        .map(this::submitClaim)
        .map(ResponseEntity::getBody)
        .collect(Collectors.toList());
      return ResponseEntity.ok(responses);
    }
    
    @GetMapping("/member/{memberId}")
    public ResponseEntity<Page<ClaimDTO>> getMemberClaims(
      @PathVariable UUID memberId,
      @RequestParam(required = false) ClaimStatus status,
      @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate fromDate,
      @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate toDate,
      @PageableDefault(size = 20) Pageable pageable) {
      
      Page<ClaimDTO> claims = claimService.searchClaims(
        ClaimSearchCriteria.builder()
          .memberId(memberId)
          .status(status)
          .fromDate(fromDate)
          .toDate(toDate)
          .build(),
        pageable
      );
      
      return ResponseEntity.ok(claims);
    }
  }
  ```

- [ ] EDI 837 parsing and integration
  ```java
  @Service
  public class EDI837ParsingService {
    
    public ClaimSubmissionRequest parseEDI837(String edi837Content) {
      // Parse X12 837 format
      // Extract: Member ID, Provider ID, Service Lines, Diagnoses, etc.
      // Convert to ClaimSubmissionRequest
      
      ClaimSubmissionRequest request = new ClaimSubmissionRequest();
      
      // Use EDI parser library (smooks, OpenEDI)
      // Parse segments: ISA, GS, ST, CLM, SVC, DTP, etc.
      
      return request;
    }
  }
  ```

- [ ] Claim adjudication rules and denials
- [ ] EOB generation and storage
- [ ] Claims analytics integration
- [ ] Kafka event publishing (claim-events topic)
- [ ] Comprehensive test coverage

**Sprint 8 Deliverables:**
- ✅ Claims Service fully operational
- ✅ Temporal workflows for claim processing
- ✅ EDI 837 integration
- ✅ EOB generation
- ✅ Claim status tracking
- ✅ Full test coverage with Temporal testing utilities

---

### SPRINTS 9-10: Authorization & Underwriting Services (Weeks 17-20)

**Sprint 9 (Weeks 17-18) - Authorization/Pre-Certification Service:**

**Tasks:**
- [ ] Authorization entity and workflow
  ```java
  @Service
  @Transactional
  public class AuthorizationService {
    
    public AuthorizationResponse requestAuthorization(AuthorizationRequest request) {
      // 1. Validate member and provider
      // 2. Check if pre-auth required for service
      // 3. Create authorization record
      // 4. Check medical necessity rules
      // 5. Auto-approve or send to manual review
      
      Member member = memberRepository.findById(request.getMemberId()).orElseThrow();
      Provider provider = providerRepository.findById(request.getProviderId()).orElseThrow();
      Plan plan = planRepository.findById(request.getPlanId()).orElseThrow();
      
      Authorization auth = new Authorization();
      auth.setAuthNumber(generateAuthNumber());
      auth.setMemberId(request.getMemberId());
      auth.setProviderId(request.getProviderId());
      auth.setPlanId(request.getPlanId());
      auth.setRequestedDate(LocalDateTime.now());
      auth.setStatus(AuthorizationStatus.SUBMITTED);
      auth.setServiceType(request.getServiceType());
      auth.setCptCodes(request.getCptCodes());
      auth.setIcd10Codes(request.getIcd10Codes());
      auth.setEstimatedCost(request.getEstimatedCost());
      
      // Check medical necessity rules
      MedicalNecessityResult mnResult = medicalNecessityEngine.evaluate(
        request.getIcd10Codes(),
        request.getCptCodes(),
        request.getServiceType()
      );
      
      if (mnResult.isAutoApproved()) {
        auth.setStatus(AuthorizationStatus.APPROVED);
        auth.setApprovalDate(LocalDateTime.now());
        auth.setApprovalReason("Auto-approved based on medical necessity rules");
      } else {
        auth.setStatus(AuthorizationStatus.PENDING_REVIEW);
        // Route to manual review queue
        authorizationRepository.save(auth);
        manualReviewQueueService.enqueue(auth);
        return AuthorizationResponse.pendingReview(auth.getAuthNumber());
      }
      
      authorizationRepository.save(auth);
      kafkaTemplate.send("authorization-events", 
        new AuthorizationEvent(auth.getAuthId(), EventType.AUTHORIZATION_APPROVED));
      
      return AuthorizationResponse.approved(auth.getAuthNumber(), auth.getApprovalDate());
    }
  }
  ```

- [ ] Pre-authorization endpoints
- [ ] Medical necessity rules engine
- [ ] Referral management
- [ ] Appeal workflow for denials
- [ ] Temporal workflows for appeals
- [ ] Manual review queue management
- [ ] Unit and integration tests

**Sprint 9 Deliverables:**
- ✅ Authorization Service
- ✅ Pre-authorization workflow
- ✅ Medical necessity engine
- ✅ Appeal management

---

**Sprint 10 (Weeks 19-20) - Underwriting Service:**

**Tasks:**
- [ ] Underwriting application entity
- [ ] Risk assessment engine
  ```java
  @Service
  public class RiskAssessmentEngine {
    
    public RiskScore assessRisk(UnderwritingApplication app) {
      RiskScore score = new RiskScore();
      score.setTotalScore(0);
      
      // Age-based risk
      int age = calculateAge(app.getDateOfBirth());
      int ageRisk = ageRiskTable.getRisk(age);
      score.addFactor("AGE", ageRisk, 0.25); // 25% weight
      
      // Smoking status
      if (app.getSmokingStatus() == SmokingStatus.CURRENT) {
        score.addFactor("SMOKING", 30, 0.30);
      }
      
      // BMI calculation
      double bmi = calculateBMI(app.getHeight(), app.getWeight());
      int bmiRisk = bmiRiskTable.getRisk(bmi);
      score.addFactor("BMI", bmiRisk, 0.20);
      
      // Pre-existing conditions
      int conditionRisk = assessPreexistingConditions(app.getConditions());
      score.addFactor("PREEXISTING_CONDITIONS", conditionRisk, 0.15);
      
      // Medical history
      int historyRisk = assessMedicalHistory(app.getMedicalHistory());
      score.addFactor("MEDICAL_HISTORY", historyRisk, 0.10);
      
      // Calculate final score (weighted average)
      int finalScore = score.calculateWeightedScore();
      
      // Determine underwriting decision
      if (finalScore < 40) {
        score.setDecision(UnderwritingDecision.AUTO_APPROVE);
      } else if (finalScore < 70) {
        score.setDecision(UnderwritingDecision.APPROVE_WITH_CONDITIONS);
      } else {
        score.setDecision(UnderwritingDecision.MANUAL_REVIEW);
      }
      
      return score;
    }
  }
  ```

- [ ] Underwriting workflow
- [ ] External verification integration
- [ ] Manual review queue
- [ ] Conditional approval handling
- [ ] Underwriting appeals
- [ ] Unit and integration tests

**Sprint 10 Deliverables:**
- ✅ Underwriting Service
- ✅ Risk assessment engine
- ✅ Conditional approval workflow
- ✅ Appeal handling

---

### SPRINTS 11-12: Billing, Analytics & Document Services (Weeks 21-24)

**Sprint 11 (Weeks 21-22) - Billing & Payment Service:**

**Tasks:**
- [ ] Invoice generation workflow
  ```java
  @Service
  public class InvoiceService {
    
    @Scheduled(cron = "0 0 1 * * *") // First day of month
    public void generateMonthlyInvoices() {
      // Get all active members with plans
      List<Member> activeMembers = memberRepository.findByStatus(MemberStatus.ACTIVE);
      
      LocalDate currentMonth = LocalDate.now();
      for (Member member : activeMembers) {
        for (MemberPlan memberPlan : member.getMemberPlans()) {
          if (memberPlan.isActive()) {
            Invoice invoice = new Invoice();
            invoice.setInvoiceNumber(generateInvoiceNumber());
            invoice.setMemberId(member.getMemberId());
            invoice.setBillingPeriodStart(currentMonth.withDayOfMonth(1));
            invoice.setBillingPeriodEnd(currentMonth.withDayOfMonth(currentMonth.lengthOfMonth()));
            invoice.setInvoiceDate(LocalDate.now());
            invoice.setDueDate(LocalDate.now().plusDays(15));
            
            // Get plan rates
            PlanRate rate = planRateRepository.findActiveRate(memberPlan.getPlanId(), currentMonth);
            
            // Calculate premium (member contribution)
            BigDecimal memberContribution = rate.getMonthlyPremium()
              .multiply(new BigDecimal(1.0 - memberPlan.getEmployerSubsidyPercentage()));
            
            InvoiceLineItem lineItem = new InvoiceLineItem();
            lineItem.setInvoice(invoice);
            lineItem.setMemberContribution(memberContribution);
            lineItem.setTotalPremium(rate.getMonthlyPremium());
            
            invoice.addLineItem(lineItem);
            invoice.setTotalAmount(memberContribution);
            invoice.setStatus(InvoiceStatus.DRAFT);
            
            invoiceRepository.save(invoice);
            
            // Queue for sending
            invoiceQueueService.queue(invoice);
          }
        }
      }
    }
  }
  ```

- [ ] Payment processing (credit card, ACH, check)
  ```java
  @Service
  public class PaymentProcessingService {
    
    public PaymentResponse processPayment(PaymentRequest request) {
      // 1. Validate payment
      validatePayment(request);
      
      // 2. Call payment gateway
      PaymentGatewayResponse gatewayResponse = paymentGateway.charge(
        request.getAmount(),
        request.getPaymentMethod(),
        request.getTokenizedAccount()
      );
      
      // 3. Record payment
      Payment payment = new Payment();
      payment.setPaymentNumber(generatePaymentNumber());
      payment.setMemberId(request.getMemberId());
      payment.setInvoiceId(request.getInvoiceId());
      payment.setPaymentDate(LocalDate.now());
      payment.setAmount(request.getAmount());
      payment.setPaymentMethod(request.getPaymentMethod());
      payment.setStatus(gatewayResponse.isSuccess() ? PaymentStatus.PROCESSED : PaymentStatus.FAILED);
      payment.setTransactionId(gatewayResponse.getTransactionId());
      payment.setGatewayResponse(gatewayResponse.getRawResponse());
      
      paymentRepository.save(payment);
      
      // 4. Update invoice
      if (gatewayResponse.isSuccess()) {
        Invoice invoice = invoiceRepository.findById(request.getInvoiceId()).orElseThrow();
        invoice.addPayment(payment);
        invoice.setStatus(invoice.isPaid() ? InvoiceStatus.PAID : InvoiceStatus.PARTIAL_PAID);
        invoiceRepository.save(invoice);
        
        // Publish event
        kafkaTemplate.send("billing-events", 
          new BillingEvent(invoice.getMemberId(), EventType.PAYMENT_RECEIVED, payment.getAmount()));
      }
      
      return PaymentResponse.from(payment);
    }
  }
  ```

- [ ] Auto-payment setup
- [ ] Payment reconciliation
- [ ] Accounts receivable tracking
- [ ] Dunning management
- [ ] Refund processing
- [ ] Payment gateway integration (Stripe, Authorize.net)
- [ ] PCI compliance

**Sprint 11 Deliverables:**
- ✅ Billing Service
- ✅ Invoice generation
- ✅ Payment processing
- ✅ Auto-pay management
- ✅ Reconciliation workflow

---

**Sprint 12 (Weeks 23-24) - Analytics & Document Services:**

**Tasks (Analytics):**
- [ ] Claims analytics aggregation
- [ ] Member analytics tracking
- [ ] Provider performance metrics
- [ ] Financial analytics
- [ ] Enrollment analytics
- [ ] Custom report generation
- [ ] Executive dashboards
- [ ] TimescaleDB for time-series data

**Tasks (Document Service):**
- [ ] Document upload and storage (S3)
- [ ] FHIR compliance for clinical records
- [ ] Document encryption
- [ ] eClinical Record (eCR) management
- [ ] Access logging and audit
- [ ] Document sharing with permissions
- [ ] Retention policies
- [ ] Full-text search on documents (Elasticsearch)

**Sprint 12 Deliverables:**
- ✅ Analytics Service with dashboards
- ✅ Document Management Service
- ✅ eCR capabilities
- ✅ Custom reporting

---

### SPRINTS 13-14: Quality & Grievance Services (Weeks 25-28)

**Sprint 13 (Weeks 25-26) - Quality & Network Management:**

**Tasks:**
- [ ] Quality metrics aggregation
- [ ] Provider performance scoring
- [ ] Network utilization analysis
- [ ] Member satisfaction surveys
- [ ] Benchmarking reports
- [ ] Quality improvement programs
- [ ] Provider incentive programs

**Sprint 13 Deliverables:**
- ✅ Quality Service
- ✅ Performance metrics
- ✅ Benchmarking

---

**Sprint 14 (Weeks 27-28) - Grievance & Appeal Service:**

**Tasks:**
- [ ] Grievance intake
- [ ] Case management workflow
- [ ] Investigation tracking
- [ ] Resolution management
- [ ] Member satisfaction surveys
- [ ] Appeal routing
- [ ] External review integration
- [ ] Reporting and analytics

**Sprint 14 Deliverables:**
- ✅ Grievance Service
- ✅ Appeal management
- ✅ Case tracking

---

### SPRINTS 15-16: Integration Services (Weeks 29-32)

**Sprint 15 (Weeks 29-30) - EDI & HL7/FHIR Integration:**

**Tasks:**
- [ ] X12 270/271 implementation (eligibility)
- [ ] X12 837 implementation (claims)
- [ ] X12 835 implementation (remittance advice)
- [ ] X12 834 implementation (enrollment)
- [ ] HL7 v2 message parsing
- [ ] FHIR REST API
- [ ] Secure FTP/SFTP for trading partners
- [ ] Trading partner management

**Sprint 15 Deliverables:**
- ✅ EDI Service
- ✅ HL7/FHIR Service
- ✅ Trading partner management

---

**Sprint 16 (Weeks 31-32) - External Systems & Pharmacy Integration:**

**Tasks:**
- [ ] Pharmacy/PBM connectivity
- [ ] Drug formulary management
- [ ] Prior authorization for medications
- [ ] Pharmacy network management
- [ ] MedD (eScribing) integration
- [ ] External provider data sync
- [ ] Medicare/Medicaid coordination
- [ ] IRS/SSA verification services

**Sprint 16 Deliverables:**
- ✅ Pharmacy Integration Service
- ✅ External Systems Service
- ✅ Provider data management

---

### SPRINTS 17-18: Portal & API Gateway (Weeks 33-36)

**Sprint 17 (Weeks 33-34) - API Gateway & Portal BFFs:**

**Tasks:**
- [ ] API Gateway configuration (Kong or Spring Cloud Gateway)
- [ ] Member Portal BFF (Backend for Frontend)
- [ ] Provider Portal BFF
- [ ] Admin Portal BFF
- [ ] Rate limiting and throttling
- [ ] Request/response transformation
- [ ] API versioning strategy
- [ ] Documentation generation

**Sprint 17 Deliverables:**
- ✅ API Gateway operational
- ✅ Portal BFFs deployed
- ✅ API documentation complete

---

**Sprint 18 (Weeks 35-36) - Portal Frontend & Mobile:**

**Tasks (Note: Frontend development assumed parallel)**
- [ ] Member Portal (React SPA)
  - Dashboard with claims and coverage
  - Find providers
  - Request authorization
  - Upload documents
  - File grievances and appeals
  - View EOBs
  - Manage preferences
  - Mobile app

- [ ] Provider Portal
  - Claim submission
  - Eligibility verification
  - Authorization management
  - Payment posting
  - Quality metrics
  - Contract details
  - Mobile app

- [ ] Admin Portal
  - Member management
  - Provider management
  - Claims administration
  - Financial reporting
  - Compliance monitoring
  - Configuration management

**Sprint 18 Deliverables:**
- ✅ All portal applications deployed
- ✅ Mobile apps in App Store/Google Play
- ✅ Fully functional user interfaces

---

### SPRINTS 19-20: Testing & Quality Assurance (Weeks 37-40)

**Sprint 19 (Weeks 37-38) - Comprehensive Testing:**

**Tasks:**
- [ ] Unit test completion (target 85%+ coverage)
- [ ] Integration test suites
- [ ] End-to-end testing (Selenium, Cypress)
- [ ] Performance testing (JMeter, Gatling)
  - Test 10,000 concurrent users
  - Verify <200ms response times
  - Test claims processing at 500 claims/hour peak load
- [ ] Security testing
  - SAST scanning (SonarQube)
  - DAST scanning (OWASP ZAP)
  - Penetration testing
  - Vulnerability scanning
- [ ] Load testing and capacity planning
- [ ] Failover testing
- [ ] Disaster recovery drills

**Sprint 19 Deliverables:**
- ✅ 85%+ code coverage
- ✅ All test suites passing
- ✅ Performance benchmarks met
- ✅ Security vulnerabilities resolved

---

**Sprint 20 (Weeks 39-40) - UAT & Final Quality:**

**Tasks:**
- [ ] User Acceptance Testing (UAT)
  - Member workflows
  - Provider workflows
  - Admin workflows
  - Claims processing scenarios
  - Eligibility scenarios
  - Authorization scenarios
- [ ] HIPAA compliance audit
- [ ] Accessibility testing (WCAG 2.1 AA)
- [ ] Usability testing
- [ ] Documentation finalization
- [ ] Training material creation

**Sprint 20 Deliverables:**
- ✅ UAT passed
- ✅ HIPAA compliance certified
- ✅ Accessibility verified
- ✅ All documentation complete

---

### SPRINTS 21-22: Deployment & Production Readiness (Weeks 41-44)

**Sprint 21 (Weeks 41-42) - Infrastructure & DevOps:**

**Tasks:**
- [ ] Kubernetes cluster setup (EKS, AKS, or on-premises)
- [ ] Helm charts for all 17 services
- [ ] CI/CD pipeline enhancement
  - Automated testing
  - Security scanning
  - Container registry
  - Image scanning
  - Helm deployment
- [ ] Database backup and recovery procedures
- [ ] Monitoring and alerting setup (Prometheus, Grafana, PagerDuty)
- [ ] Centralized logging (ELK/Splunk)
- [ ] Distributed tracing (Jaeger)
- [ ] Service mesh (Istio optional)
- [ ] SSL/TLS certificate management
- [ ] Secrets management (Vault)

**Sprint 21 Deliverables:**
- ✅ Kubernetes clusters operational (dev, staging, production)
- ✅ CI/CD pipeline fully automated
- ✅ Monitoring and alerting active
- ✅ Backup and recovery tested

---

**Sprint 22 (Weeks 43-44) - Production Deployment:**

**Tasks:**
- [ ] Staging environment validation
- [ ] Data migration scripts
- [ ] Rollback procedures
- [ ] Cutover planning
  - Big bang vs phased approach
  - Data cutoff dates
  - Communication plan
  - Training completion
- [ ] Production deployment
- [ ] Post-deployment verification
- [ ] Hotline staffing
- [ ] Performance monitoring

**Sprint 22 Deliverables:**
- ✅ System deployed to production
- ✅ All services healthy
- ✅ Initial member/provider data loaded
- ✅ Support team trained and ready

---

### SPRINTS 23-26: Enhancements & Stabilization (Weeks 45-52)

**Sprint 23-24: Production Stabilization (Weeks 45-48)**
- Bug fixes and optimizations
- Performance tuning
- Additional features (Phase 2)
- Member feedback integration

**Sprint 25-26: Advanced Features (Weeks 49-52)**
- AI/ML enhancements (fraud detection, cost prediction)
- Advanced analytics
- Member engagement features
- Provider incentive programs
- Interoperability expansions

---

## Enterprise Features & Compliance

### HIPAA Compliance
- Encryption at rest (AES-256) and in transit (TLS 1.3)
- Access controls and authentication
- Audit logging (immutable)
- Data breach notification procedures
- Business Associate Agreements (BAAs)
- Risk assessments and compliance reports
- De-identification procedures

### Accessibility (WCAG 2.1 AA)
- Keyboard navigation
- Screen reader compatibility
- Color contrast (4.5:1 minimum)
- Alternative text for images
- Caption videos
- Plain language documentation

### Integration & Interoperability
- EDI X12 (270/271, 837, 835, 834)
- HL7 v2 and v3
- FHIR API
- RESTful APIs
- OAuth2/OpenID Connect

### Analytics & Reporting
- Claims analytics dashboards
- Financial reporting
- Compliance reports (HIPAA, ACA, state-specific)
- Member analytics
- Provider performance metrics
- Quality metrics and benchmarking
- Executive dashboards

### Scalability & Performance
- Horizontal scaling with Kubernetes
- Database sharding (if needed)
- Caching strategy (Redis)
- Asynchronous processing (Kafka)
- API rate limiting
- Content delivery (CDN optional)

---

## Testing Strategy

### Unit Testing (85%+ coverage)
- Spring Boot Test
- JUnit 5
- Mockito for mocking
- AssertJ for assertions

### Integration Testing
- Test Containers (Docker-based)
- Spring Data Test
- Testify for database assertions
- Spring Cloud Contract Testing

### End-to-End Testing
- Selenium for web UI
- Cypress for modern UI
- REST Assured for API testing
- WireMock for external mocks

### Performance Testing
- Apache JMeter
- Gatling for stress testing
- Profiling with Java Flight Recorder

### Security Testing
- OWASP Top 10 scanning
- Dependency vulnerability scanning (OWASP Dependency-Check)
- Code analysis (SonarQube)
- Penetration testing (annual)

---

## Deployment & DevOps

### Container Strategy
- Docker for all services
- Alpine Linux for small footprint
- Multi-stage builds for optimization
- Image signing and verification

### Kubernetes Deployment
- Helm charts for package management
- Service meshes for traffic management (optional)
- Ingress for API Gateway
- ConfigMaps for configuration
- Secrets for sensitive data
- StatefulSets for stateful services
- Health checks and liveness probes

### CI/CD Pipeline
```
Push Code → Build → Test → SAST → Build Image → Push Registry 
→ Deploy Staging → Integration Tests → Deploy Production → Verify
```

### Backup & Disaster Recovery
- PostgreSQL: Daily backups, 7-day retention minimum
- MongoDB: Hourly snapshots, cross-region replication
- Redis: RDB snapshots, AOF persistence
- Documents: S3 with versioning and cross-region replication
- RPO (Recovery Point Objective): 1 hour
- RTO (Recovery Time Objective): 4 hours

---

## Risk Management & Contingencies

### High-Risk Areas
1. **Data Migration:** Risk of data loss or corruption
   - Mitigation: Dry runs, validation scripts, rollback plans
   
2. **Performance:** High load could cause system slowness
   - Mitigation: Load testing, capacity planning, auto-scaling
   
3. **Security:** Breaches could expose PII
   - Mitigation: Encryption, firewalls, intrusion detection, regular audits
   
4. **Vendor Delays:** Third-party integrations could delay launch
   - Mitigation: Early engagement, fallback plans, prioritization

5. **Scope Creep:** Additional requirements could delay project
   - Mitigation: Strict change control, Phase 2 planning

### Contingency Plans
- Parallel systems during transition
- Fallback to manual processes for critical functions
- Extended support team during stabilization
- Regular communication with stakeholders

---

## Success Criteria

### Functional Requirements Met
✅ All 17 microservices operational
✅ 500,000+ members supported
✅ 50,000+ providers credentialed
✅ 50,000+ claims processed monthly
✅ Eligibility checks <5 seconds
✅ Claims processed <24 hours (80%)

### Non-Functional Requirements Met
✅ 99.9% uptime achieved
✅ API latency <200ms (95th percentile)
✅ 10,000 concurrent users supported
✅ 85%+ code coverage
✅ All security tests passed

### Compliance Requirements Met
✅ HIPAA compliance certified
✅ ACA requirements met
✅ State regulations compliance
✅ Accessibility (WCAG 2.1 AA) verified
✅ SOC 2 Type II audit passed

### User Satisfaction
✅ Member NPS >85
✅ Provider satisfaction >80%
✅ Admin feedback positive
✅ Support tickets <2% of transactions

---

## Lessons Learned & Continuous Improvement

### Post-Launch Activities
- Sprint 25-26: Feature enhancements based on feedback
- Quarterly performance reviews
- Annual security audits
- Continuous compliance monitoring
- Member and provider feedback surveys
- Performance optimization
- Capacity planning for growth

### Future Enhancements (Phase 2+)
- Machine learning for fraud detection
- Predictive analytics for cost management
- AI-powered member engagement
- Advanced interoperability (Care Coordination)
- Blockchain for provider credentials
- Real-time claims adjudication (current 2-5 business days → <1 hour)
- Telehealth integration
- Home health monitoring integration
- Behavioral health enhancements

---

## Conclusion

This 12-month roadmap provides a comprehensive plan for building an enterprise-grade health insurance platform for Ohio Government. The phased approach with 26 sprints allows for iterative development, testing, and refinement. Each sprint has clear deliverables and success criteria.

**Key Success Factors:**
1. Strong project governance and executive support
2. Skilled development team (estimated 40-50 engineers)
3. Early vendor engagement (EDI partners, payment gateways, etc.)
4. Regular stakeholder communication
5. Risk mitigation and contingency planning
6. Quality assurance at every step
7. Security as a primary concern throughout
8. Scalability built into architecture from day one

**Total Estimated Cost:** $15-25M (dependent on cloud infrastructure, team location, and vendor pricing)

**Estimated Team Size:**
- Development: 30-35 engineers
- QA: 8-10 testers
- DevOps: 3-4 engineers
- Data Engineers: 2-3
- Architects: 2-3
- Project Management: 2-3
- Product/BA: 2-3

**Communication Plan:**
- Daily standups (15 min each service team)
- Weekly sprint reviews (Thursday, 2 hours)
- Bi-weekly sprint planning (2-3 hours)
- Monthly stakeholder updates
- Quarterly business reviews

---

## Appendix A: Technology Stack Summary

| Layer | Technology | Version | Purpose |
|-------|-----------|---------|---------|
| **Backend Framework** | Spring Boot | 3.x | REST APIs & Microservices |
| **Language** | Java | 21 | Primary development language |
| **Database (RDBMS)** | PostgreSQL | 15 | Transactional data |
| **Database (NoSQL)** | MongoDB | 6.0 | Document storage & PHI |
| **Database (TimeSeries)** | TimescaleDB | (PostgreSQL ext.) | Analytics & metrics |
| **Cache** | Redis | 7.0 | Session & distributed cache |
| **Search** | Elasticsearch | 8.x | Full-text search & logs |
| **Message Queue** | Apache Kafka | 3.x | Event streaming |
| **Orchestration** | Temporal | 1.x | Long-running workflows |
| **Authentication** | Keycloak | 21.x | OAuth2/OIDC |
| **API Gateway** | Kong or Spring CG | - | Request routing & throttling |
| **Service Discovery** | Eureka + Consul | - | Dynamic service registration |
| **Monitoring** | Prometheus | - | Metrics collection |
| **Logging** | ELK Stack + Splunk | - | Log aggregation |
| **Tracing** | Jaeger | - | Distributed tracing |
| **Container** | Docker | - | Application containerization |
| **Orchestration** | Kubernetes | - | Container management |
| **Configuration Mgmt** | Spring Cloud Config | - | Externalized configuration |
| **Secrets Mgmt** | HashiCorp Vault | - | Sensitive data management |
| **CI/CD** | Jenkins | - | Build & deployment automation |
| **Testing** | JUnit5, Mockito, TestContainers | - | Automated testing |
| **API Documentation** | Springdoc-OpenAPI | - | API documentation |

---

## Appendix B: Data Security

### Encryption Strategy
- **Data at Rest:** AES-256 encryption for databases
- **Data in Transit:** TLS 1.3 for all APIs and services
- **Tokenization:** PII fields encrypted with vault
- **Field-Level Encryption:** Sensitive fields (SSN, DOB, Email) encrypted in database

### Access Control
- Role-Based Access Control (RBAC)
- Attribute-Based Access Control (ABAC) for complex scenarios
- Multi-Factor Authentication (MFA)
- Session timeout (15 minutes default)
- IP whitelisting for admin functions

### Audit & Monitoring
- All data access logged (immutable)
- Suspicious activity alerts
- Compliance reports
- Automated breach detection

---

## Appendix C: Disaster Recovery Plan

### Backup Strategy
```
Database Backups:
├─ PostgreSQL
│  ├─ Hourly transaction log backups (1 week retention)
│  ├─ Daily full backups (1 month retention)
│  └─ Weekly offsite backups (1 year retention)
├─ MongoDB
│  ├─ Hourly snapshots (1 week retention)
│  ├─ Daily backups (1 month retention)
│  └─ Cross-region replication (real-time)
└─ File Storage (S3)
   ├─ Versioning enabled
   ├─ Cross-region replication
   └─ Lifecycle policies

Disaster Recovery Tiers:
├─ Tier 1 (RPO: 1 hour, RTO: 4 hours)
│  └─ Full recovery of all systems
├─ Tier 2 (RPO: 4 hours, RTO: 8 hours)
│  └─ Recovery of critical systems (claims, eligibility)
└─ Tier 3 (RPO: 24 hours, RTO: 24 hours)
   └─ Recovery of non-critical systems
```

### Failover Procedures
- Automated database failover (master-slave replication)
- API endpoints with health checks and automatic rerouting
- Message queue replication (Kafka replication factor: 3)
- Multi-region deployment (optional for highest availability)

---

**Document Version:** 1.0  
**Last Updated:** January 2024  
**Next Review:** Quarterly  
**Status:** Ready for Implementation
