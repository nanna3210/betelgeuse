---
notion_page_id: 3f5db6aa-17a8-816c-b38a-f6f83321455d
---
Excellent! This is the point where most Kafka tutorials stop ("use `KafkaTemplate.send()`"), but this is where Kafka actually becomes fascinating.

We're going to follow **one single message** from your Java code until it is physically stored on the Kafka broker.

---

# Our Goal

Suppose your application executes:

```java
kafkaTemplate.send(
    "banking-transactions",
    "customer-101",
    "Deposit ₹100"
);
```

We want to know **every object that touches this message**.

Here's the complete journey:

```text
Your Code
    │
    ▼
KafkaTemplate
    │
    ▼
ProducerFactory
    │
    ▼
KafkaProducer
    │
    ▼
ProducerRecord
    │
    ▼
Serializer
    │
    ▼
Partitioner
    │
    ▼
RecordAccumulator
    │
    ▼
Sender Thread
    │
    ▼
TCP Socket
    │
    ▼
Kafka Broker
    │
    ▼
Topic Partition Log
```

We'll study each component.

---

# Step 1: Your Code

You wrote:

```java
kafkaTemplate.send(
        "banking-transactions",
        "customer-101",
        "Deposit ₹100");
```

This looks simple.

But notice something.

You never created a socket.

You never connected to Kafka.

You never serialized JSON.

You never chose a partition.

So who does all that?

The answer begins with **KafkaTemplate**.

---

# Step 2: KafkaTemplate

Think of `KafkaTemplate` as a Spring wrapper around Kafka's producer.

```text
Your Code

↓

KafkaTemplate

↓

KafkaProducer
```

It doesn't send data directly.

Instead, it delegates to Kafka's official Java client.

Internally:

```java
public class KafkaTemplate<K,V> {

    private ProducerFactory<K,V> producerFactory;

}
```

Notice

there isn't even a KafkaProducer inside it.

Instead it asks the ProducerFactory.

---

# Step 3: ProducerFactory

This is where Spring creates the actual Kafka producer.

```text
KafkaTemplate

↓

ProducerFactory

↓

KafkaProducer
```

Why?

Because creating a KafkaProducer is expensive.

It has to

- allocate buffers
    
- start background threads
    
- establish network connections
    
- load metadata
    

So Spring usually creates one producer and reuses it.

---

# Step 4: KafkaProducer

This is Kafka's official producer class.

```java
KafkaProducer<String,String>
```

This class contains almost all of Kafka's producer logic.

Internally it owns things like:

```text
KafkaProducer

├── Metadata
├── RecordAccumulator
├── Sender Thread
├── NetworkClient
├── Serializer
└── Partitioner
```

Every message passes through these components.

---

# Step 5: ProducerRecord

Your method call becomes an object.

```java
ProducerRecord<String,String>
```

Internally it looks like:

```java
ProducerRecord(
    topic = "banking-transactions",
    key = "customer-101",
    value = "Deposit ₹100",
    partition = null,
    timestamp = null
)
```

Nothing has been sent yet.

This object simply represents your message.

---

# Step 6: Serializer

Kafka cannot send Java Strings over the network.

It only understands bytes.

So Kafka executes:

```text
customer-101

↓

StringSerializer

↓

byte[]
```

Likewise:

```text
Deposit ₹100

↓

StringSerializer

↓

byte[]
```

Now Kafka has raw bytes.

Everything in Kafka is ultimately bytes.

---

# Step 7: Partitioner

Now Kafka asks:

> Which partition should receive this message?

Since you supplied a key:

```text
customer-101
```

Kafka computes:

```text
hash(customer-101)
```

Then:

```text
hash % 3
```

Result:

```text
Partition 0
```

Now the message knows where it belongs.

```text
ProducerRecord

↓

Partition = 0
```

---

# Here's the Interesting Part

Most beginners think Kafka immediately sends the message.

It **doesn't**.

This is one of Kafka's biggest performance optimizations.

---

# Step 8: RecordAccumulator

Instead of immediately writing to the network...

Kafka stores your message in memory.

```text
KafkaProducer

↓

RecordAccumulator

↓

Memory Buffer
```

Imagine this buffer:

```text
Partition 0

+----------------------------+
| Deposit ₹100               |
| Withdraw ₹50               |
| Transfer ₹500              |
+----------------------------+
```

Kafka waits.

Why?

Because sending one TCP packet for every message would be inefficient.

---

## Analogy

Imagine mailing letters.

### Bad approach

```text
Write letter

↓

Go to Post Office

↓

Come back

↓

Write next letter

↓

Go again
```

Very slow.

---

### Kafka's approach

```text
Write letter

↓

Put in box

↓

Write another

↓

Put in box

↓

Write another

↓

Put in box

↓

Truck collects all together
```

Much faster.

That's exactly what the RecordAccumulator does.

---

# Why `send()` Returns Immediately

Consider:

```java
kafkaTemplate.send(...);
System.out.println("Done");
```

You might expect:

```text
send()

↓

Broker stores message

↓

Return
```

But Kafka actually does:

```text
send()

↓

RecordAccumulator

↓

Return immediately
```

The broker hasn't even received the message yet!

That's why `send()` is **asynchronous**.

---

# Step 9: Sender Thread

Who actually sends the buffered messages?

Kafka creates a dedicated background thread called the **Sender**.

```text
Application Thread

↓

RecordAccumulator

↓

Sender Thread

↓

Kafka Broker
```

Your application thread is free to continue handling requests while the Sender thread communicates with Kafka.

---

# Sender Thread Loop

The Sender thread continuously does something like:

```text
while(true){

    Check buffer

    Any messages?

       Yes

↓

Create Batch

↓

Compress

↓

Send to Broker

↓

Wait for ACK

}
```

This thread exists for the lifetime of the producer.

---

# Why This Architecture?

Imagine a REST API receiving:

```text
5000 requests/second
```

Without buffering:

```text
Request

↓

Network

↓

Wait

↓

Next Request
```

The API would spend most of its time waiting on network I/O.

With Kafka:

```text
Request

↓

Memory

↓

Return immediately
```

A background thread handles the slower network work.

This separation is a key reason Kafka producers achieve such high throughput.

---

# Current Architecture

Here's everything we've covered:

```text
┌─────────────────────────────────────────────┐
│          Your Spring Boot Thread            │
└─────────────────────────────────────────────┘
                    │
                    ▼
          kafkaTemplate.send()
                    │
                    ▼
            KafkaTemplate
                    │
                    ▼
           ProducerFactory
                    │
                    ▼
            KafkaProducer
                    │
                    ▼
            ProducerRecord
                    │
                    ▼
              Serializer
                    │
                    ▼
             Partitioner
                    │
                    ▼
         RecordAccumulator (RAM)
                    │
          (returns immediately)
                    │
──────────────────────────────────────────────
           Background Sender Thread
                    │
                    ▼
             NetworkClient
                    │
                    ▼
              Kafka Broker
                    │
                    ▼
      Partition 0 Log (Offset Assigned)
```

---

# Next Lesson: The RecordAccumulator

This component deserves its own deep dive because it explains several Kafka producer settings that you've asked about before, including:

- `batch.size`
    
- `linger.ms`
    
- Compression (`gzip`, `snappy`, `lz4`, `zstd`)
    
- `delivery.timeout.ms`
    
- `request.timeout.ms`
    
- Why Kafka can send **100 messages in a single network request**.
    

Understanding the RecordAccumulator is the key to understanding why Kafka producers are so fast and how to tune them for high throughput.