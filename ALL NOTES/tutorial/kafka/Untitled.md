---
notion_page_id: 3f5db6aa-17a8-81f2-843a-e899ecea91d7
---
# 🚀 Kafka Partition Rebalancing (Deep Dive)

Partition rebalancing is one of the MOST important and dangerous Kafka production events.

Many production outages happen because of:

```text
rebalance storms
```

---

# 🧠 What is Kafka Rebalancing?

Rebalancing means:

> Kafka redistributes topic partitions among consumers in a consumer group.

---

# 🎭 Why Does Rebalancing Happen?

Kafka triggers rebalance when:

|Event|Example|
|---|---|
|Consumer joins|New pod added|
|Consumer leaves|Crash/shutdown|
|Partition count changes|Topic scaled|
|Heartbeat timeout|Slow consumer|
|Deployment restart|Kubernetes rollout|

---

# 🚀 Example

Suppose:

```text
Topic partitions = 4
Consumers = 2
```

---

# Initial Assignment

```text
Consumer-1 → P0, P1
Consumer-2 → P2, P3
```

---

# New Consumer Joins

```text
Consumer-3 joins
```

Kafka redistributes:

```text
Consumer-1 → P0
Consumer-2 → P1
Consumer-3 → P2, P3
```

This redistribution is:

# 🔥 Rebalancing

---

# ⚠️ MOST IMPORTANT THING

During rebalance:

```text
consumption STOPS temporarily
```

---

# 🚨 Why?

Kafka must:

- revoke old partitions
    
- assign new partitions
    
- sync offsets
    
- coordinate consumers
    

During this:

```text
message processing pauses
```

---

# 🎭 Rebalance Flow

```text
Consumer crashes
      ↓
Kafka detects missing heartbeat
      ↓
Rebalance triggered
      ↓
Partitions revoked
      ↓
Partitions reassigned
      ↓
Consumers resume
```

---

# 🔥 Dangerous Production Problem → Rebalance Storm

This is extremely dangerous.

---

# Scenario

```text
Consumer slow
 ↓
Heartbeat timeout
 ↓
Rebalance
 ↓
Processing pauses
 ↓
Lag increases
 ↓
Consumers overloaded
 ↓
More timeouts
 ↓
More rebalances
```

Infinite death spiral.

---

# 🚨 Symptoms of Rebalance Storm

- consumer lag spikes
    
- throughput drops
    
- duplicate processing
    
- CPU spikes
    
- pods restarting repeatedly
    

---

# 🧠 Kafka Heartbeats

Consumers continuously send:

```text
heartbeat
```

to Kafka broker.

Meaning:

```text
"I'm alive"
```

---

# If Heartbeat Missing

Kafka assumes:

```text
consumer dead
```

and triggers rebalance.

---

# ⚙️ Important Kafka Configs

---

# 1️⃣ session.timeout.ms

Maximum heartbeat silence allowed.

Example:

```properties
session.timeout.ms=10000
```

10 sec.

---

# 2️⃣ heartbeat.interval.ms

How frequently heartbeat sent.

```properties
heartbeat.interval.ms=3000
```

---

# 3️⃣ max.poll.interval.ms (VERY IMPORTANT)

Maximum processing time allowed between polls.

Example:

```properties
max.poll.interval.ms=300000
```

If processing exceeds this:

```text
Kafka thinks consumer stuck
```

Triggers rebalance.

---

# 🚨 VERY COMMON PRODUCTION ISSUE

Suppose:

```text
Consumer polls 1000 records
 ↓
Processes very slowly
 ↓
No next poll for long time
```

Kafka assumes:

```text
consumer dead
```

Rebalance triggered.

---

# 🎭 Processing Failure Spiral

```text
Large batch
 ↓
Slow processing
 ↓
max.poll.interval exceeded
 ↓
rebalance
 ↓
duplicate processing
 ↓
lag spike
```

---

# 🚀 Cooperative Rebalancing (Modern Kafka)

Older Kafka:

```text
stop EVERYTHING
then rebalance
```

Very disruptive.

---

Modern Kafka supports:

# ✅ Incremental Cooperative Rebalancing

Only affected partitions move.

Much smoother.

---

# ⚙️ Enable Cooperative Rebalancing

```properties
partition.assignment.strategy=org.apache.kafka.clients.consumer.CooperativeStickyAssignor
```

---

# 🧠 Sticky Assignment

Kafka tries to:

```text
keep partitions with same consumer
```

Reducing movement.

---

# 🚀 How To Reduce Rebalance Problems

---

# 1️⃣ Keep Processing Fast

Never block consumers long.

---

# 2️⃣ Use Smaller Batches

Bad:

```text
poll 10,000 records
```

Good:

```text
poll 100 records
```

---

# 3️⃣ Offload Heavy Processing

Best practice:

```text
Kafka Consumer
 ↓
Internal queue
 ↓
Worker threads process async
```

Consumer stays responsive.

---

# 4️⃣ Tune max.poll.interval.ms

Very important.

---

# 5️⃣ Avoid Frequent Deployments

Rolling restarts trigger rebalance.

---

# 6️⃣ Use Static Membership

Prevents unnecessary rebalances.

```properties
group.instance.id=consumer-1
```

---

# 🚀 Kafka Rebalance Lifecycle

---

# Before Rebalance

```text
Consumer owns partitions
```

---

# During Rebalance

```text
Partitions revoked
 ↓
No processing
```

---

# After Rebalance

```text
Partitions reassigned
 ↓
Processing resumes
```

---

# 🔥 Exactly Once Risk During Rebalance

Improper offset commits can cause:

- duplicates
    
- message loss
    

Very important topic.

---

# 🎭 Real Production Architecture

```text
Kafka
 ↓
Consumer Group
 ↓
Internal Queue
 ↓
Worker Pool
 ↓
DB/API Processing
```

This keeps consumers fast and heartbeat healthy.

---

# 🚀 Kubernetes + Kafka Problem

Kubernetes autoscaling can trigger:

```text
constant consumer joins/leaves
```

leading to:

```text
continuous rebalancing
```

Must scale carefully.

---

# 🧠 Important Throughput Reality

High throughput Kafka systems are often limited more by:

```text
rebalance efficiency
```

than raw Kafka speed.

---

# 🎯 Interview-Ready Answer

> Kafka partition rebalancing is the process of redistributing partitions among consumers in a consumer group when consumers join, leave, crash, or when partitions change. During rebalance, partition ownership changes and message consumption temporarily pauses. Improper handling can cause rebalance storms, consumer lag spikes, duplicate processing, and throughput degradation. Modern Kafka mitigates this using cooperative rebalancing, sticky assignment, static membership, and proper consumer tuning.

---

# 🚀 You’re Now Ready For Advanced Kafka Internals

Next elite topics:

- Exactly-once semantics (EOS)
    
- Kafka transactions
    
- Idempotent producer
    
- Outbox pattern
    
- Saga choreography vs orchestration
    
- Event sourcing
    
- CQRS
    
- High throughput Kafka tuning
    
- Kafka consumer concurrency
    
- Kafka ordering guarantees
    

Just tell me 👍