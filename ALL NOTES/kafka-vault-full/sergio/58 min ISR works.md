---
notion_page_id: 3f5db6aa-17a8-81ec-b3ab-c68100e4351b
---
This is one of the most important Kafka concepts because **`min.insync.replicas` (min ISR)** is what protects you from acknowledging writes that are not sufficiently replicated.

Many people confuse it with **replication.factor**, but they are completely different.

---

# Replication Factor vs min.insync.replicas

Suppose you create a topic:

```properties
replication.factor=3
min.insync.replicas=2
```

That means:

- **Replication Factor = 3**
    
    - Every partition has **3 copies**.
        
    - 1 Leader + 2 Followers.
        
- **min.insync.replicas = 2**
    
    - At least **2 replicas (including the leader)** must be in the ISR (In-Sync Replica set) before the leader will acknowledge a write when the producer uses `acks=all`.
        

---

# Initial State

Suppose we have one partition.

```text
Topic: banking-transactions

Replication Factor = 3
min.insync.replicas = 2

                  ISR
                  │
                  ▼
          ┌──────────────────┐
          │ Broker 101 Leader│
          └──────────────────┘
                   │
          Replicate│
                   ▼
          ┌──────────────────┐
          │ Broker 102       │
          └──────────────────┘
                   │
          Replicate│
                   ▼
          ┌──────────────────┐
          │ Broker 103       │
          └──────────────────┘

ISR = {101,102,103}
```

Everything is healthy.

---

# Producer Writes

Producer configuration:

```properties
acks=all
```

Producer sends

```java
kafkaTemplate.send(topic,key,message);
```

Flow:

```text
Producer
    │
    ▼
Leader (101)
    │
    ├────────►102
    │
    └────────►103
```

Both followers acknowledge.

Leader now replies

```text
ACK SUCCESS
```

because

```text
ISR = 3

minISR = 2

3 >= 2

SUCCESS
```

---

# Broker 103 Goes Down

```text
Broker101 (Leader)

↓

Broker102

↓

Broker103 ❌ DOWN
```

Now

```text
ISR = {101,102}
```

Still okay.

```text
Current ISR = 2

Required = 2
```

Producer writes again.

```text
Producer

↓

Leader

↓

Replica 102

↓

ACK
```

Success.

---

# Broker 102 Also Goes Down

Now

```text
Broker101 Leader

Broker102 ❌

Broker103 ❌
```

ISR becomes

```text
ISR={101}
```

Only one replica remains synchronized.

---

Now producer sends

```java
kafkaTemplate.send(...)
```

Leader checks

```text
Current ISR = 1

Required = 2
```

Not enough replicas.

Leader refuses the write.

---

# What Error Does the Producer Get?

Kafka throws

```text
org.apache.kafka.common.errors.NotEnoughReplicasException
```

or

```text
org.apache.kafka.common.errors.NotEnoughReplicasAfterAppendException
```

depending on **when** the failure occurs.

---

## 1. NotEnoughReplicasException

This happens **before** Kafka writes the record.

Leader immediately sees

```text
ISR = 1

Need = 2
```

and rejects the request.

```text
Producer
      │
      ▼
Leader

Checks ISR

1 < 2

↓

Reject
```

Exception

```text
NotEnoughReplicasException
```

---

## 2. NotEnoughReplicasAfterAppendException

This one is more interesting.

Suppose

Initially

```text
ISR

101
102
103
```

Producer sends a message.

Leader writes locally.

While waiting for followers...

Broker102 suddenly crashes.

Broker103 suddenly crashes.

Now

```text
ISR

101
```

Kafka already appended the message locally but could not satisfy `acks=all` because the ISR dropped below `min.insync.replicas` before enough acknowledgments arrived.

The producer receives:

```text
NotEnoughReplicasAfterAppendException
```

Meaning:

> "I appended the record on the leader, but I couldn't replicate it to enough in-sync replicas to satisfy your durability requirement."

---

# Why Doesn't Kafka Just Accept the Write?

Imagine a banking transaction.

```
Transfer ₹10,000
```

Leader stores it.

Immediately after

Leader crashes.

Followers never received it.

Transaction is gone forever.

That would be data loss.

So Kafka prefers to reject the write instead of risking acknowledged-but-lost data.

---

# Timeline

## Healthy Cluster

```text
Producer

↓

Leader

↓

Follower1

↓

Follower2

↓

ACK
```

---

## One Broker Down

```text
Producer

↓

Leader

↓

Follower1

↓

ACK
```

Still okay because

```
ISR=2

minISR=2
```

---

## Two Brokers Down

```text
Producer

↓

Leader

↓

Checks ISR

ISR=1

↓

Reject
```

Exception

```text
NotEnoughReplicasException
```

---

# Important Requirement

This protection **only works when**

```properties
acks=all
```

If you use

```properties
acks=1
```

then

```text
Producer

↓

Leader

↓

ACK
```

The leader acknowledges immediately after writing locally, without waiting for followers. In that case, **`min.insync.replicas` is effectively ignored for write acknowledgments**, so you can lose acknowledged messages if the leader fails before followers catch up.

---

# Real Banking Example

Suppose your topic is configured as:

```properties
replication.factor=3
min.insync.replicas=2
```

Producer:

```properties
acks=all
enable.idempotence=true
```

Cluster status:

|Broker|Status|
|---|---|
|Broker 101|✅ Leader|
|Broker 102|❌ Down|
|Broker 103|❌ Down|

Current ISR:

```
{101}
```

Producer calls:

```java
kafkaTemplate.send(
    "banking-transactions",
    "ACC1001",
    transferEvent
);
```

The leader checks:

```
Current ISR = 1
Required ISR = 2
```

Since the requirement isn't met, the write is rejected and the producer eventually sees a failure such as:

```text
org.apache.kafka.common.errors.NotEnoughReplicasException:
Messages are rejected since there are fewer in-sync replicas than required.
```

This is Kafka choosing **availability vs. durability** in favor of durability. Rather than acknowledging a banking transaction that only exists on one broker and could be lost, Kafka refuses the write until enough replicas are back in sync. This behavior is one of the key reasons Kafka is trusted for systems where data loss is unacceptable.