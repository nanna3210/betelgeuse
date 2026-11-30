---
notion_page_id: 3f5db6aa-17a8-8142-bcf7-f340d6ebc7c3
---
Excellent question. This is one of the most common areas of confusion in Kafka interviews.

The short answer is:

> **No. Partition numbers are scoped to a topic, not globally across the Kafka cluster.**

Let's dive deeper.

---

# Think of each topic as its own independent world

Suppose you have two topics:

```
order-event
payment-event
```

Each topic has 50 partitions.

```
order-event

Partition0
Partition1
...
Partition49
```

```
payment-event

Partition0
Partition1
...
Partition49
```

Although both topics have a `Partition17`, they are **completely different partitions**.

They only share the same partition number.

---

# Example

Let's assume the cluster decides the following placement.

### order-event

```
Partition17 Leader → Broker18
```

### payment-event

```
Partition17 Leader → Broker72
```

Notice

```
order-event Partition17
            │
            ▼
         Broker18
```

but

```
payment-event Partition17
             │
             ▼
          Broker72
```

Same partition number.

Different topic.

Different leader.

---

# Why?

Because Kafka identifies a partition using:

```
(topic, partition)
```

NOT

```
partition number
```

Internally Kafka thinks like this:

```
(order-event,17)

(payment-event,17)

(notification-event,17)
```

These are three completely different objects.

---

# Let's use your example

Order Service publishes

```
OrderID=5501
```

Producer

```
hash(5501)

↓

17
```

Destination

```
(order-event,17)
```

Metadata says

```
Leader

Broker18
```

Producer sends

```
Broker18
```

---

Now Payment Service publishes

```
Payment5501
```

Again

```
hash(5501)

↓

17
```

Destination becomes

```
(payment-event,17)
```

Producer checks metadata.

Metadata says

```
(payment-event,17)

Leader

Broker72
```

So producer sends directly to

```
Broker72
```

Not Broker18.

---

# What if Broker18 is also the leader?

It can happen.

Example

```
order-event

Partition17

Leader → Broker18
```

and

```
payment-event

Partition17

Leader → Broker18
```

Now both topics live on Broker18.

That is perfectly valid.

---

## Broker18 stores lots of partitions

A broker doesn't store just one topic.

It may look like this:

```
Broker18

order-event
   Partition17

payment-event
   Partition17

customer-event
   Partition3

audit-event
   Partition42

notification-event
   Partition11
```

One broker can hold **thousands of partitions** from many topics.

---

# How does Kafka distinguish them?

Internally the log directories look conceptually like this:

```
Broker18

logs/

order-event-17/

payment-event-17/

customer-event-3/

audit-event-42/
```

Notice

```
order-event-17
```

and

```
payment-event-17
```

are different directories.

Even though both are Partition17.

---

# Then why hash to 17 for both topics?

The partition calculation is **per topic**.

Suppose both topics have 50 partitions.

```
5501 % 50 = 17
```

Result

```
order-event

Partition17
```

and

```
payment-event

Partition17
```

The producer then asks metadata

```
Who is leader of

(order-event,17)?
```

or

```
Who is leader of

(payment-event,17)?
```

The answers may be completely different.

---

# Real Banking Example

Imagine a banking system with these topics:

```
account-created

money-transfer

payment

loan

notification

fraud
```

Each has 100 partitions.

Customer

```
CustomerID=12345
```

might hash to partition 27 in every topic:

```
account-created
Partition27

→ Broker4
```

```
payment
Partition27

→ Broker66
```

```
fraud
Partition27

→ Broker91
```

```
notification
Partition27

→ Broker15
```

The **partition number is the same**, but each topic's partition can live on a different broker.

---

# The key concept to remember

Kafka does **not** identify a partition by just its number.

It always identifies it by the pair:

```
Topic + Partition Number
```

For example:

|Topic|Partition|Leader Broker|
|---|---|---|
|order-event|17|Broker18|
|payment-event|17|Broker72|
|fraud-event|17|Broker31|
|notification-event|17|Broker5|

These are **four different partitions**, even though they all have the number `17`.

This design gives Kafka the flexibility to distribute data evenly across brokers while keeping each topic independent.