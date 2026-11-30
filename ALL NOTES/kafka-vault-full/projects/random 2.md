---
notion_page_id: 3f5db6aa-17a8-8176-88eb-d8adaad5b7af
---
Excellent. Now we're entering the **heart of Kafka Producer internals**.

If you truly understand the **RecordAccumulator**, you'll understand why Kafka can achieve **millions of messages per second**.

---

# Imagine Kafka Without RecordAccumulator

Suppose your application sends 5 messages.

```java
kafkaTemplate.send(topic, "Message-1");
kafkaTemplate.send(topic, "Message-2");
kafkaTemplate.send(topic, "Message-3");
kafkaTemplate.send(topic, "Message-4");
kafkaTemplate.send(topic, "Message-5");
```

Without buffering, Kafka would do:

```text
Message1
    │
    ▼
Network Request 1
    │
    ▼
Broker

Message2
    │
    ▼
Network Request 2
    │
    ▼
Broker

Message3
    │
    ▼
Network Request 3
```

That means **5 TCP requests**.

Network communication is expensive.

---

# Kafka's Solution

Kafka says:

> "Don't send immediately. Keep messages in memory first."

So the architecture becomes

```text
Application

        │
        ▼

RecordAccumulator

        │

Message1

Message2

Message3

Message4

Message5

        │

Sender Thread

        │

ONE Network Request

        │

Broker
```

Instead of **5 requests**, Kafka sends **1 request**.

---

# What Exactly Is RecordAccumulator?

Think of it as a huge RAM buffer.

```text
                 Kafka Producer

                 RecordAccumulator

+------------------------------------------------------+

Partition 0 Buffer

[]

Partition 1 Buffer

[]

Partition 2 Buffer

[]

+------------------------------------------------------+
```

Notice something.

Kafka **doesn't have one buffer**.

It has **one buffer per partition**.

---

# Why One Buffer Per Partition?

Remember your topic.

```text
banking-transactions

Partition 0

Partition 1

Partition 2
```

Suppose these messages arrive.

```text
customer-101

Deposit
```

Kafka hashes it.

```text
Partition 0
```

Buffer becomes

```text
Partition 0

-----------------------

Deposit ₹100

-----------------------
```

Next message

```text
customer-102
```

Hash

↓

Partition1

Now

```text
Partition0

Deposit ₹100

-------------------

Partition1

Deposit ₹200
```

Each partition has its own queue.

---

# Real Internal Picture

Inside KafkaProducer, imagine this.

```text
KafkaProducer

│

├── Metadata

├── NetworkClient

├── Sender Thread

└── RecordAccumulator

        │

        ├─────────────┐

        │             │

Partition0      Partition1

Batch A         Batch B

        │             │

        └─────────────┘

             Partition2

              Batch C
```

Each partition owns its own **batch**.

---

# What is a Batch?

A batch is simply a collection of records.

Instead of

```text
Network Request

↓

1 message
```

Kafka sends

```text
Network Request

↓

100 messages
```

Example

```text
Batch

--------------------------------

Deposit ₹100

Withdraw ₹50

Transfer ₹500

Deposit ₹200

Deposit ₹300

--------------------------------
```

One batch.

One request.

---

# How Big Can a Batch Be?

Controlled by

```properties
batch.size
```

Default

```text
16384 bytes

≈16KB
```

That means

Kafka keeps adding records until

```text
16KB reached
```

Then

```text
Send Batch
```

---

# Visual Example

Suppose

```properties
batch.size=16KB
```

Each message

```text
1KB
```

Kafka accumulates

```text
Batch

Message1

Message2

Message3

...

Message16
```

Exactly

```text
16KB
```

Now Sender Thread wakes up.

```text
Send Batch
```

---

# But What If Only One Message Comes?

Imagine

only one customer.

```java
send(...)
```

One message.

Kafka waits.

Why?

Maybe another message is coming.

This waiting time is controlled by

```properties
linger.ms
```

---

# linger.ms

Default

```properties
linger.ms=0
```

Meaning

Don't wait.

Send immediately.

---

Suppose

```properties
linger.ms=10
```

Kafka behaves like

```text
Message arrives

↓

Wait

10 milliseconds

↓

Any more messages?

↓

YES

↓

Add to Batch

↓

Send together
```

---

# Timeline

Imagine

```text
Time

0 ms

Message1

2 ms

Message2

5 ms

Message3

8 ms

Message4

10 ms

Sender Thread

↓

Send Batch
```

Instead of four requests

Kafka sends

ONE.

---

# Why Does This Matter?

Suppose

```text
1 million messages
```

Without batching

```text
1 million TCP requests
```

With batching

```text
5000 TCP requests
```

Huge difference.

---

# Compression Happens Here

After the batch is full

Kafka compresses the **entire batch**.

Not individual messages.

```text
Batch

Deposit ₹100

Deposit ₹200

Deposit ₹300

Withdraw ₹50

↓

Compression

↓

Compressed Batch

↓

Broker
```

This is why compression works so well.

Repeated words

```text
Deposit

Deposit

Deposit
```

compress extremely efficiently.

---

# Why Compress the Batch Instead of Each Message?

Suppose

five messages

```text
Deposit ₹100

Deposit ₹200

Deposit ₹300

Deposit ₹400

Deposit ₹500
```

Compress individually

```text
5 compression operations
```

Compress together

```text
One compression operation

↓

Much smaller output
```

This is significantly more efficient.

---

# What Does the Sender Thread Actually See?

It periodically checks the accumulator:

```text
RecordAccumulator

Partition0

Batch Ready ✅

Partition1

Still Filling

Partition2

Still Empty
```

The Sender thread says:

```text
Only send

Partition0 Batch
```

Later

```text
Partition1

Ready

↓

Send
```

This means each partition's batches are managed independently.

---

# Putting It All Together

Let's revisit your actual messages:

```
customer-101 -> Deposit ₹100
customer-101 -> Withdraw ₹50
customer-101 -> Transfer ₹5000
customer-102 -> Deposit ₹200
customer-102 -> Deposit ₹300
customer-103 -> Transfer ₹500
```

The partitioner routes them:

```text
Partition 0
-------------
Deposit ₹100
Withdraw ₹50
Transfer ₹5000

Partition 1
-------------
Deposit ₹200
Transfer ₹500
Deposit ₹300
```

The RecordAccumulator now looks conceptually like this:

```text
RecordAccumulator

┌────────────────────────────────────┐

Partition 0 Batch

Deposit ₹100

Withdraw ₹50

Transfer ₹5000

--------------------------

Partition 1 Batch

Deposit ₹200

Transfer ₹500

Deposit ₹300

--------------------------

Partition 2

Empty

└────────────────────────────────────┘
```

When the Sender thread wakes up:

- It sends the **Partition 0 batch** to the leader of Partition 0.
    
- It sends the **Partition 1 batch** to the leader of Partition 1.
    
- It skips Partition 2 because there's nothing to send.
    

---

# Important Clarification

Many people imagine there is **one giant batch for the whole topic**.

There isn't.

The model is:

```text
Topic
    │
    ├── Partition 0 → Batch
    ├── Partition 1 → Batch
    └── Partition 2 → Batch
```

Kafka batches **per partition**, because each partition is an independent ordered log with its own leader broker.

---

# Next Lesson: The Sender Thread and Acknowledgments

Now that you understand how messages are accumulated into batches, the next step is to follow a batch after it leaves memory.

We'll cover:

- How the **Sender thread** builds a Produce Request.
    
- How it maintains TCP connections to brokers.
    
- What happens when the broker receives the request.
    
- How the broker appends records to the partition log.
    
- What `acks=0`, `acks=1`, and `acks=all` really mean.
    
- Why settings like `request.timeout.ms` and `delivery.timeout.ms` exist.
    
- How retries work without breaking message ordering.
    

This is the part that connects directly to the Kafka producer configurations you've asked about previously.