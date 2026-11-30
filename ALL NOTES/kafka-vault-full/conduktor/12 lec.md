---
notion_page_id: 3f5db6aa-17a8-81d2-a9f8-c0836c798ce1
---
Based on your three new screenshots, here is an explanation of **Kafka KRaft** (Kafka Raft) - the revolutionary architecture that removes Zookeeper from Kafka.

---
![screenshot 2026-07-30 205327.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-07-30-205327.png)

![screenshot 2026-07-30 205402.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-07-30-205402.png)

![screenshot 2026-07-30 205423.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-07-30-205423.png)
## 1. Why Remove Zookeeper? (The Problem)

According to your first screenshot, the Kafka community started working on removing Zookeeper in **2020** (KIP-500) for several critical reasons:

| Issue | Impact |
|-------|--------|
| **Scaling limitations** | Zookeeper struggles when Kafka clusters have **> 100,000 partitions** |
| **Complex setup** | Running two separate systems (Kafka + Zookeeper) is difficult to maintain |
| **Two security models** | Zookeeper and Kafka have different security mechanisms |
| **Slow recovery** | Controller shutdown and recovery times are lengthy |

---

## 2. The Solution: KRaft (Kafka Raft)

**Kafka 3.X** now implements the **Raft consensus protocol** to replace Zookeeper entirely. This brings massive benefits:

- ✅ **Scale to millions of partitions** (no more 100k limit)
- ✅ **Easier setup and maintenance** (single system to manage)
- ✅ **Improved stability** and easier monitoring
- ✅ **Unified security model** across the entire system
- ✅ **Single process** to start (just Kafka, no separate Zookeeper)
- ✅ **Faster controller shutdown and recovery time**

---

## 3. Architecture Comparison

Your second screenshot shows the architectural shift:

| With Zookeeper (Old)                                   | With Quorum Controller (KRaft - New)                |
| ------------------------------------------------------ | --------------------------------------------------- |
| Kafka brokers depend on an external Zookeeper ensemble | Kafka brokers use an internal **Quorum Controller** |
| Separate leader election in Zookeeper                  | Raft-based leader election built into Kafka         |
| Two systems to manage                                  | One unified system                                  |

The **Quorum Leader** in KRaft is essentially the "controller" that replaces Zookeeper's role, but it's now built directly into Kafka using the Raft protocol.

---

## 4. Performance Improvements (The Real Impact)

Your third screenshot shows **dramatic performance gains** when testing with **2 million partitions**:

| Operation | With Zookeeper | With Quorum Controller (KRaft) | Improvement |
|-----------|---------------|-------------------------------|-------------|
| **Controlled Shutdown Time** | ~600 seconds | ~200 seconds | **3x faster** |
| **Recovery Time after Uncontrolled Shutdown** | ~600 seconds | ~200 seconds | **3x faster** |

> **Key Takeaway:** KRaft reduces shutdown and recovery times by approximately **66%** in clusters with 2 million partitions. This means:
> - Less downtime during maintenance
> - Faster recovery from crashes
> - Better overall cluster stability

---

## Summary Timeline

| Kafka Version | Zookeeper Status |
|---------------|------------------|
| **Kafka 2.x** | **Required** (cannot work without it) |
| **Kafka 3.x** | **Optional** (can use KRaft instead) |
| **Kafka 4.x** | **Removed entirely** (KRaft only) |

---

### Bottom Line

> **KRaft is the future of Kafka.** It removes the scaling bottleneck (Zookeeper), simplifies operations, and delivers **3x faster recovery** times. If you're starting a new Kafka project today, you should consider using KRaft mode in Kafka 3.x to future-proof your architecture for Kafka 4.x.


The **Quorum Controller** is one of the most important concepts introduced with **Kafka's KRaft (Kafka Raft Metadata mode)**. It replaces **ZooKeeper**.

Think of it as **the brain of the Kafka cluster**.

---

# Before Kafka (ZooKeeper Mode)

Earlier, Kafka relied on ZooKeeper for cluster management.

```text
                ZooKeeper
                    │
      ┌─────────────┼─────────────┐
      │             │             │
      ▼             ▼             ▼
 Broker101      Broker102     Broker103
```

ZooKeeper handled:

- Broker registration
    
- Leader election
    
- Topic metadata
    
- Partition metadata
    
- ISR information
    
- Controller election
    

---

# After Kafka (KRaft Mode)

ZooKeeper is removed.

Kafka itself manages metadata.

```text
             Quorum Controllers
        ┌────────┬────────┬────────┐
        │        │        │
        ▼        ▼        ▼
     C1       C2       C3
        │
        │
        ▼
    Kafka Brokers
```

Instead of ZooKeeper, Kafka uses a **Controller Quorum**.

---

# What is a Quorum?

A **quorum** simply means:

> **A majority of nodes agree before a decision is accepted.**

Example:

Suppose there are **3 controllers**.

```text
Controller 1
Controller 2
Controller 3
```

Majority =

```text
2 out of 3
```

If two controllers agree,

the decision is accepted.

---

Suppose there are **5 controllers**.

```text
C1
C2
C3
C4
C5
```

Majority is

```text
3
```

At least three controllers must agree.

---

# Why do we need multiple controllers?

Suppose there is only one controller.

```text
Controller

↓

Power failure
```

Entire cluster loses metadata management.

Kafka becomes unavailable.

---

Instead, Kafka uses multiple controllers.

```text
Controller 1
Controller 2
Controller 3
```

If one fails,

the remaining two still form a majority.

Cluster continues working.

---

# What does a Quorum Controller do?

The controller is responsible for **metadata**, not message data.

It manages:

- Topic creation
    
- Topic deletion
    
- Partition assignment
    
- Leader election
    
- ISR changes
    
- Broker registration
    
- Broker failures
    

It **does not store your application messages**.

Messages remain on Kafka brokers.

---

# Example

Suppose you execute

```bash
kafka-topics.sh \
--create \
--topic banking-transactions
```

Request flow

```text
Admin Client

↓

Broker

↓

Quorum Controller

↓

Metadata Updated

↓

Broker
```

Controller stores

```text
Topic = banking-transactions

Partitions = 6

Replication = 3
```

---

# Leader Election Example

Suppose

```text
Partition 0

Leader = Broker101

Followers

Broker102

Broker103
```

Broker101 crashes.

Who chooses the new leader?

Earlier

```text
ZooKeeper
```

Now

```text
Quorum Controller
```

The controller elects

```text
Broker102
```

as the new leader.

---

# Broker Registration

Suppose a new broker starts.

```text
Broker104 starts
```

It registers with

```text
Quorum Controller
```

Controller updates metadata.

Now everyone knows Broker104 exists.

---

# How do Controllers Agree?

Kafka uses the **Raft Consensus Algorithm**.

Suppose

```text
Controller1

Controller2

Controller3
```

One controller becomes the **Leader Controller**.

```text
Leader Controller

Followers
```

Whenever metadata changes:

```text
Create Topic

↓

Leader Controller

↓

Replicate metadata

↓

Follower Controller

↓

Majority agrees

↓

Metadata committed
```

Exactly like Kafka replicates messages,

controllers replicate **metadata**.

---

# Banking Example

Imagine a bank has

- Mumbai
    
- Delhi
    
- Bangalore
    

controller nodes.

A new topic is created.

```text
loan-transactions
```

Leader controller says

```text
Create Topic
```

Followers also record it.

When

```text
2 of 3
```

controllers confirm,

the topic officially exists.

---

# Data vs Metadata

Many beginners confuse these.

## Brokers store data

```text
Deposit ₹100

Withdraw ₹500

Transfer ₹200
```

These are your Kafka messages.

---

## Controllers store metadata

```text
Topic Name

Partition Count

Replication Factor

Leader Broker

ISR List

Broker Information
```

Controllers **never store your business messages**.

---

# Architecture

```text
                Producer
                    │
                    ▼
              Kafka Broker
                    │
             Stores Messages
                    │
                    ▼

      ┌────────────────────────┐
      │   Quorum Controllers   │
      │                        │
      │ Topic Metadata         │
      │ Leader Election        │
      │ Broker Registration    │
      │ ISR Information        │
      └────────────────────────┘
```

---

# ZooKeeper vs Quorum Controller

|ZooKeeper|Quorum Controller|
|---|---|
|External system|Built into Kafka|
|Uses ZooKeeper protocol|Uses Raft protocol|
|Stores cluster metadata|Stores cluster metadata|
|Handles controller election|Handles controller election|
|Separate cluster to manage|No extra service required|
|Removed in Kafka 4.x|Default in Kafka 4.x|

---

# Interview Notes

### What is a Quorum Controller?

A **Quorum Controller** is Kafka's built-in metadata management system introduced with **KRaft**. It replaces ZooKeeper by managing cluster metadata using the **Raft consensus algorithm**.

### Responsibilities

- Broker registration
    
- Topic creation/deletion
    
- Partition assignment
    
- Leader election
    
- ISR management
    
- Cluster metadata replication
    

### Why is it called "Quorum"?

Because metadata changes are committed **only after a majority (quorum) of controller nodes agree**.

For example:

- 3 controllers → at least **2** must agree.
    
- 5 controllers → at least **3** must agree.
    

This ensures the cluster remains consistent even if some controllers fail.

### Memory Trick

Think of a company:

- **Brokers** are the **employees** doing the actual work (storing and serving messages).
    
- **Quorum Controllers** are the **management team** maintaining the organizational chart, assigning responsibilities, and deciding who takes over if a manager leaves. They coordinate the system but don't do the day-to-day work of storing business data.