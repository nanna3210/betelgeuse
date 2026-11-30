---
notion_page_id: 3f5db6aa-17a8-8144-aa5a-d53681ccdbb5
---
Excellent! Now we're going to follow the **Sender Thread**, which is arguably the most important thread inside the Kafka producer.

This lesson will connect everything you've learned so far and explain why Kafka is both **fast** and **reliable**.

---

# The Complete Producer Architecture

Let's redraw the architecture with what we know.

```text
                    Spring Boot Thread
                            │
                            ▼
                  kafkaTemplate.send()
                            │
                            ▼
                     KafkaTemplate
                            │
                            ▼
                     KafkaProducer
                            │
        ┌───────────────────┴───────────────────┐
        │                                       │
        ▼                                       ▼
  RecordAccumulator                     Sender Thread
 (Stores Messages)                  (Runs Forever)
```

Notice something interesting.

**Your application thread and the Sender thread are different threads.**

---

# Let's Trace One Message

Suppose your REST API receives:

```http
POST /deposit
```

```json
{
   "customerId":"customer-101",
   "amount":500
}
```

Your controller executes

```java
producer.send(
    "banking-transactions",
    "customer-101",
    "Deposit ₹500"
);
```

Now let's follow the message.

---

## Step 1

Application Thread

```text
Application Thread

↓

KafkaTemplate.send()
```

---

## Step 2

KafkaProducer

```text
KafkaProducer

↓

Create ProducerRecord
```

Internally

```java
ProducerRecord

Topic

banking-transactions

Key

customer-101

Value

Deposit ₹500
```

---

## Step 3

Serialization

```text
customer-101

↓

byte[]
```

```text
Deposit ₹500

↓

byte[]
```

---

## Step 4

Partition Selection

Kafka calculates

```text
hash(customer-101)

↓

Partition 0
```

Now the record knows

```text
Destination

Partition 0
```

---

## Step 5

RecordAccumulator

```text
Partition0 Batch

----------------

Deposit ₹500
```

Notice

**The broker still hasn't received anything.**

---

## Step 6

`send()` Returns

This surprises many developers.

Your code continues immediately.

```java
producer.send(...);

System.out.println("Done");
```

Output

```text
Done
```

even though Kafka may still be preparing to send the message.

Why?

Because the Sender thread is responsible for the network I/O.

---

# Meanwhile...

The Sender thread is always running.

Think of it like this:

```java
while(true){

   check RecordAccumulator

   if(batchReady){

       sendToBroker();

   }

}
```

This thread never stops while the producer is alive.

---

# Sender Thread Looks Inside the Buffer

Suppose

```text
Partition0

Deposit ₹500

Withdraw ₹100

Deposit ₹800
```

Partition1

```text
Deposit ₹900
```

Partition2

```text
(empty)
```

The Sender sees

```text
Partition0

Ready

↓

Send
```

Partition1

```text
Still Filling

↓

Wait
```

Partition2

```text
Nothing
```

Only ready batches are sent.

---

# How Does the Sender Know Where to Send?

Remember

your topic

```text
banking-transactions
```

has

```text
Partition0

Leader

Broker1
```

Kafka already has cluster metadata.

```text
Metadata

Topic

banking-transactions

↓

Partition0

Leader Broker1

↓

Address

localhost:9092
```

The Sender doesn't guess. It uses this metadata cache.

---

# The Produce Request

The Sender constructs a binary request called a **Produce Request**.

Conceptually it contains:

```text
ProduceRequest

Topic

banking-transactions

Partition

0

Messages

Deposit ₹500

Withdraw ₹100

Deposit ₹800
```

It's not JSON or XML—it's Kafka's compact binary protocol.

---

# TCP Connection

The Sender opens (or reuses) a TCP connection:

```text
Sender Thread

↓

TCP Socket

↓

localhost:9092
```

Kafka keeps these connections open and reuses them, which avoids the overhead of reconnecting for every batch.

---

# Broker Receives the Request

Now we enter the Kafka broker.

```text
Broker

↓

Receive ProduceRequest
```

The broker looks at the request.

```text
Topic

banking-transactions

Partition

0
```

It locates the correct partition log.

---

# Append to the Log

This is the core of Kafka.

Kafka stores messages in an append-only log.

Before:

```text
Partition0

Offset

0

hello kafka

1

Transferred ₹5000

2

Deposit ₹100

3

Withdraw ₹50
```

New batch arrives:

```text
Deposit ₹500

Withdraw ₹100

Deposit ₹800
```

After appending:

```text
Offset

0

hello kafka

1

Transferred ₹5000

2

Deposit ₹100

3

Withdraw ₹50

4

Deposit ₹500

5

Withdraw ₹100

6

Deposit ₹800
```

Notice something.

Kafka **never inserts** messages in the middle.

It **always appends**.

This design makes Kafka extremely fast.

---

# Broker Sends ACK

After successfully appending the batch, the broker responds.

```text
Broker

↓

ProduceResponse

↓

ACK
```

This ACK includes useful information such as:

```text
Partition

0

Base Offset

4
```

The producer now knows the batch was stored.

---

# Future Completion

Remember:

```java
CompletableFuture<SendResult<String,String>> future =
        kafkaTemplate.send(...);
```

That `CompletableFuture` is completed when the ACK arrives.

This is why you can do:

```java
future.whenComplete((result, ex) -> {

    if (ex == null) {
        System.out.println(result.getRecordMetadata().offset());
    }

});
```

The callback runs only after Kafka confirms the write.

---

# What If the Broker Doesn't Respond?

This is where Kafka's timeout settings come into play.

Imagine:

```text
Sender

↓

Send Request

↓

Broker
```

But the broker crashes.

```text
Broker

❌
```

No ACK comes back.

Now the producer waits only for a configured amount of time.

---

# `request.timeout.ms`

This controls how long the producer waits for a **single request** to receive a response from the broker.

Example:

```properties
request.timeout.ms=30000
```

Meaning:

```text
Sender

↓

Send Batch

↓

Wait

30 Seconds

↓

No ACK

↓

Request Timed Out
```

---

# What Happens Next?

If retries are enabled (they are by default in modern Kafka), the producer can retry sending the batch.

Conceptually:

```text
Attempt 1

↓

No Response

↓

Retry

↓

Attempt 2

↓

ACK Received

↓

Success
```

We'll dive deeper into retries shortly.

---

# Why `delivery.timeout.ms` Exists

You asked about this before, so now it will make sense.

A message's life looks like this:

```text
Application

↓

RecordAccumulator

↓

Wait for Batch

↓

Sender Thread

↓

Network

↓

Broker

↓

ACK
```

`delivery.timeout.ms` measures the **entire journey**.

It includes:

- Time waiting in the RecordAccumulator.
    
- Time waiting because of `linger.ms`.
    
- Time spent on retries.
    
- Time spent waiting for ACKs.
    

So:

```text
delivery.timeout.ms

>

linger.ms

+

request.timeout.ms

+

retry time
```

If `delivery.timeout.ms` were smaller than those combined delays, the producer could give up before it had a fair chance to complete the send.

---

# The Complete Journey

```text
                    Spring Boot Thread
                           │
                           ▼
                  kafkaTemplate.send()
                           │
                           ▼
                    ProducerRecord
                           │
                           ▼
                     Serialization
                           │
                           ▼
                     Partitioner
                           │
                           ▼
                  RecordAccumulator
                           │
            (Application Returns Here)
──────────────────────────────────────────────────────
                     Sender Thread
                           │
                           ▼
                  Produce Request
                           │
                           ▼
                    TCP Connection
                           │
                           ▼
                     Kafka Broker
                           │
                           ▼
                 Append to Partition Log
                           │
                           ▼
                          ACK
                           │
                           ▼
               CompletableFuture Completes
```

## Next Lesson: `acks=0`, `acks=1`, and `acks=all`

Now that you know how the producer sends a batch and waits for a response, we can answer one of Kafka's most important reliability questions:

- What exactly does the broker acknowledge?
    
- What changes when `acks=0`, `acks=1`, or `acks=all`?
    
- How do replicas participate in acknowledgments?
    
- Why does `acks=all` work together with `min.insync.replicas`?
    
- What happens if the leader crashes before followers replicate the data?
    

Those settings are fundamental to building reliable Kafka applications, especially in financial systems like banking.