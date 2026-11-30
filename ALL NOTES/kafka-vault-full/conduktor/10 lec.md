---
notion_page_id: 3f5db6aa-17a8-81a1-9fc5-d83aece5fbbd
---
These two slides cover **two of the most important Kafka concepts**:

1. **Replica Fetching (Kafka 2.4+)**
    
2. **Producer Acknowledgements (acks)**
    

I'll explain them from scratch and then give you interview-ready notes.

---
![screenshot 2026-07-30 181759.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-07-30-181759.png)
# 1. Kafka Replica Fetching (Kafka 2.4+)

## Before Kafka 2.4

Suppose we have:

```text
Topic-A
Partitions = 1
Replication Factor = 2
```

```
               Producer
                   │
                   ▼
        Broker 101 (US)
    Partition 0 (Leader)
             │
             │ Replication
             ▼
        Broker 102 (EU)
   Partition 0 (Follower)
```

Suppose the consumer is in Europe.

```
Europe Consumer
        │
        ▼
Must read from
Leader (US)
```

Although Europe already has a replica, the consumer still had to contact the **leader**.

### Why?

Kafka guarantees that the leader always has the latest committed data.

### Problem

Every read travels:

```
Europe
   │
   ▼
USA
   ▲
   │
Europe
```

Result:

- High latency
    
- Cross-region network traffic
    
- Higher cloud costs
    

---

# Kafka 2.4 Solution: Replica Fetching

Kafka introduced the ability for consumers to read from the **closest in-sync replica (ISR)**.

```
Producer
    │
    ▼
Leader (US)
    │
Replication
    ▼
Follower (EU)

Consumer
    │
Reads directly
from EU replica
```

Instead of:

```
Europe → USA
```

the consumer reads locally:

```
Europe → Europe
```

Much faster.

---

## Does Producer still write to follower?

**No.**

Producer **always writes to the leader**.

```
Producer
    │
    ▼
Leader
    │
Replication
    ▼
Follower
```

Only the **consumer** may read from a nearby follower (if configured).

---

## Important

Replica fetching is **optional**.

Default Kafka behavior is still:

```
Consumer
      │
      ▼
Leader
```

You have to configure Kafka appropriately to use follower fetching.

---

# Flow

```
Producer

      │
      ▼

Leader

      │
Replication

      ▼

Follower

      ▲
      │

Consumer (nearest replica)
```

---

# Why use Replica Fetching?

Advantages:

- Lower latency
    
- Lower cloud bandwidth cost
    
- Better multi-region performance
    
- Faster analytics consumers
    

---

# Banking Example

Imagine

```
Mumbai Data Center

Leader
```

and

```
London Data Center

Follower
```

London customers don't need to fetch every transaction from Mumbai.

They can read from the London replica.

---

# 2. Producer Acknowledgements (acks)

Now let's understand the second slide.

---

Suppose

```
Replication Factor = 3
```

```
Broker101
Leader

Broker102
Follower

Broker103
Follower
```

Producer sends

```
Deposit ₹500
```

Question:

**When should Kafka tell the producer "Message stored successfully"?**

This is controlled by:

```
acks
```

---

# acks = 0

Producer sends message

```
Producer

     Send

Leader
```

Producer **doesn't wait** for any response.

```
Producer
     │
     ▼
"I'm done."
```

Even if the leader crashes immediately...

Producer doesn't know.

### Fastest

### Highest risk

---

Example

```
Producer

Deposit ₹1000

↓

Leader crashes before writing

↓

Money transaction lost
```

---

# acks = 1

Producer waits until the **leader** writes the message.

```
Producer

     │

Leader
Writes

ACK

Producer
```

Followers may still not have copied it.

If leader crashes immediately...

```
Leader

Message stored

↓

Leader crashes

↓

Followers didn't replicate
```

Data may still be lost.

---

## Timeline

```
Producer

↓

Leader writes

↓

Leader sends ACK

↓

Leader crashes

↓

Followers never copied
```

---

# acks = all

Producer waits until

- Leader writes
    
- Required replicas write
    

Only then:

```
Producer

↓

Leader

↓

Follower

↓

Follower

↓

ACK
```

Now data exists on multiple brokers.

Even if the leader crashes,

Kafka elects another leader.

No committed data is lost (assuming `min.insync.replicas` is satisfied).

---

# Timeline

```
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

Safest option.

---

# Comparison

|acks|Waits For|Speed|Risk|
|---|---|---|---|
|0|Nobody|Fastest|Highest|
|1|Leader|Fast|Medium|
|all|Leader + ISR replicas|Slowest|Lowest|

---

# How `acks=all` works with ISR

Suppose:

```
Replication Factor = 3
```

```
Leader

Follower1

Follower2
```

Suppose

Follower2 becomes slow.

ISR becomes

```
Leader

Follower1
```

If

```
min.insync.replicas = 2
```

Leader waits for

```
Leader

Follower1
```

ACK is sent.

Follower2 is ignored because it isn't in the ISR.

---

# Banking Recommendation

For financial transactions

```
acks = all
enable.idempotence = true
min.insync.replicas = 2
```

This combination provides strong durability and helps avoid duplicate writes.

---

# Complete Flow

```
Producer

      │

      ▼

Leader

      │

Replicate

      ▼

Followers

      │

All replicas stored?

      │

Yes

      ▼

ACK returned

      │

Consumer reads
(from Leader or nearest ISR if configured)
```

---

# Interview Notes

## Replica Fetching (Kafka 2.4+)

- Producer always writes to the **leader**.
    
- Followers replicate data from the leader.
    
- Traditionally, consumers read only from the leader.
    
- Kafka 2.4 introduced **closest replica fetching**, allowing consumers to read from a nearby in-sync replica in supported deployments and configurations.
    
- Benefits:
    
    - Reduced latency
        
    - Lower cross-region bandwidth costs
        
    - Improved multi-region read performance
        

---

## Producer Acknowledgements (`acks`)

- `acks=0`
    
    - Producer does not wait for any acknowledgment.
        
    - Highest throughput, highest risk of data loss.
        
- `acks=1`
    
    - Producer waits only for the leader's acknowledgment.
        
    - Good performance, but data can be lost if the leader fails before replication.
        
- `acks=all` (or `acks=-1`)
    
    - Producer waits until the leader and the required in-sync replicas have persisted the record.
        
    - Highest durability and recommended for critical systems such as banking.
        

### Memory Trick

Think of sending an important courier:

- **`acks=0`** → You drop the package in a mailbox and leave. You don't know if anyone picked it up.
    
- **`acks=1`** → The post office clerk receives it and says, "Got it."
    
- **`acks=all`** → The clerk confirms not only receipt, but also that copies have been safely stored in the required backup locations before confirming success.