---
notion_page_id: 3f5db6aa-17a8-8165-9f16-ec731270585d
---
This is **the single most important concept in Kafka**. Once you understand **Topics, Partitions, Consumer Groups, Offsets, and Consumers**, Kafka becomes much easier.

Let's build it from the ground up.

---
![screenshot 2026-07-31 013815.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-07-31-013815.png)
# Step 1: Think of a Topic as a Newspaper

Imagine there is a newspaper called

```
Daily News
```

Every day, new articles are added.

```
Daily News

Article 1
Article 2
Article 3
Article 4
Article 5
```

In Kafka, this newspaper is called a **Topic**.

```
Topic = third_topic
```

Messages are appended continuously.

```
Offset 0 -> hello
Offset 1 -> hi
Offset 2 -> bye
Offset 3 -> kafka
Offset 4 -> spring
```

Notice:

**Kafka never removes messages because someone read them.**

This is very different from RabbitMQ or JMS.

---

# Step 2: Can multiple applications read the same topic?

Absolutely.

Suppose you have an online banking application.

One transaction happens.

```
Customer deposited ₹500
```

Who needs this information?

- Notification Service
    
- Fraud Detection
    
- Analytics
    
- Account Balance Service
    
- Audit Service
    
- Machine Learning Service
    

All of them need exactly the same event.

```
                    Banking Transactions Topic

Deposit ₹500
Withdraw ₹100
Transfer ₹900
```

Now,

```
Notification Service
```

reads it.

```
Fraud Detection
```

also reads it.

```
Analytics
```

also reads it.

Nobody interferes with each other.

This is why Kafka was designed.

---

# Step 3: Consumer Groups

Kafka doesn't track individual consumers.

It tracks **Consumer Groups**.

Imagine

```
third_topic
```

contains

```
0 Hello
1 Java
2 Spring
3 Kafka
```

Now suppose

```
Consumer Group A
```

reads the topic.

Kafka stores

```
Group A

Current Offset = 4
```

meaning

```
Everything until offset 3
has been consumed.
```

---

Another application starts.

```
Consumer Group B
```

Kafka stores

```
Group B

Current Offset = 0
```

or

```
Current Offset = latest
```

depending on configuration.

Notice

Kafka stores offsets **per group**, not globally.

---

# Step 4: Your Screenshot

You have

```
third_topic
```

and

```
my-first-application
my-second-application
```

These are **two different applications**.

Conduktor shows

```
Consumer Groups

my-first-application

my-second-application
```

Each one has its own bookmark.

```
third_topic

Offset

0
1
2
3
4
5
6
```

```
Group 1 bookmark
          ↓
          6
```

```
Group 2 bookmark
          ↓
          6
```

Both have consumed everything.

Neither affects the other.

---

# Step 5: Can one Topic have N Consumer Groups?

Yes.

In fact,

```
1 Topic
```

can have

```
100 Consumer Groups

1000 Consumer Groups

10000 Consumer Groups
```

Each group has its own offsets.

Example

```
orders

↓

Notification Group

↓

Fraud Group

↓

Billing Group

↓

Analytics Group

↓

Search Index Group

↓

Email Group

↓

Recommendation Group
```

Every one reads every message.

---

# Step 6: Why Consumer Groups exist

Imagine you own Amazon.

When someone places an order

```
Order #1001
```

Who needs it?

```
Inventory

Shipping

Payment

Recommendation

Analytics

Invoice

Customer Notification
```

Instead of

```
Inventory calling Shipping

Shipping calling Invoice

Invoice calling Analytics
```

Kafka lets everyone subscribe independently.

```
                  Orders Topic

                       |

-----------------------------------------------------

Inventory

Shipping

Analytics

Notification

Invoice

Recommendation
```

No service depends on another.

---

# Step 7: Consumers inside one Group

This is where things become interesting.

Suppose

```
Orders Topic
```

has

```
6 Partitions
```

```
P0

P1

P2

P3

P4

P5
```

Now suppose

Consumer Group

```
Payment Service
```

has

```
Consumer 1

Consumer 2

Consumer 3
```

Kafka distributes partitions.

```
Consumer 1

P0
P1
```

```
Consumer 2

P2
P3
```

```
Consumer 3

P4
P5
```

Each message is processed **only once within that consumer group**.

---

# Step 8: Why?

Because you don't want two Payment services charging the same customer.

If

```
Deposit ₹500
```

is processed by

Consumer 1

Consumer 2

Consumer 3

you would credit ₹1500.

Kafka prevents that.

Inside one group

```
One Partition

↓

One Consumer
```

---

# Step 9: Different Groups get everything

Now suppose

```
Payment Group
```

has

```
Consumer A
Consumer B
```

```
Analytics Group
```

has

```
Consumer X
Consumer Y
```

```
Notification Group
```

has

```
Consumer P
Consumer Q
```

Same topic

```
Orders
```

Each group gets all messages.

```
Orders Topic

          |

-----------------------------

Payment Group

Analytics Group

Notification Group
```

No interference.

---

# Step 10: Offsets

Kafka stores

```
Topic

Partition

Offset
```

per group.

Example

```
Group

my-first-application

Partition 0

Current Offset = 21
```

means

```
Messages

0

1

2

...

20

have already been processed.
```

Next message

```
21
```

will be read.

---

# Step 11: Lag

Your screenshot shows

```
Lag = 0
```

What is lag?

Suppose

Topic has

```
100 messages
```

Your consumer has processed

```
95
```

Then

```
Lag = 5
```

Meaning

```
5 messages are waiting.
```

If lag becomes

```
500000
```

your consumer cannot keep up.

---

# Step 12: Members

Your screenshot shows

```
my-first-application

Members = 2
```

This means

Inside this consumer group

there are

```
Consumer Instance 1

Consumer Instance 2
```

running simultaneously.

Kafka distributed partitions among them.

For

```
my-second-application

Members = 1
```

Only one consumer instance is running.

---

# Step 13: Stable

```
Stable
```

means

Partition assignment is complete.

Nobody joined.

Nobody left.

No rebalancing is occurring.

If a consumer crashes

```
Consumer 2 dies
```

Kafka performs

```
Rebalancing
```

Partitions move to remaining consumers.

---

# Step 14: The Complete Picture

```text
                        PRODUCERS
                            |
                +----------------------+
                |     third_topic      |
                +----------------------+
                  | P0 | P1 | P2 | P3 |
                  +-------------------+
                     |     |     |     
      -----------------------------------------------
      |                      |                       |
      |                      |                       |
+----------------+    +----------------+    +----------------+
| Consumer Group |    | Consumer Group |    | Consumer Group |
| my-first-app   |    | my-second-app  |    | analytics-app  |
+----------------+    +----------------+    +----------------+
| Consumer 1     |    | Consumer 1     |    | Consumer 1     |
| Consumer 2     |    |                |    | Consumer 2     |
+----------------+    +----------------+    +----------------+
      |                      |                       |
 Own offset storage    Own offset storage    Own offset storage
 Reads every message   Reads every message   Reads every message
 Independently         Independently         Independently
```

---

## Key rules to remember

|Concept|Rule|
|---|---|
|Topic|Stores messages. Reading does not remove them.|
|Partition|Splits a topic for scalability and parallelism.|
|Consumer Group|A logical application that consumes messages.|
|Consumer|A running instance within a consumer group.|
|Offset|A group's bookmark in a partition.|
|Multiple Consumer Groups|**Every group receives all messages independently.**|
|Multiple Consumers in Same Group|**Each message is processed by only one consumer in that group.**|
|Lag|Messages produced but not yet consumed by a group.|
|Stable|Consumer group is healthy and not rebalancing.|

Once you grasp these concepts, you'll understand why Kafka is so widely used for event-driven architectures and microservices. From there, advanced topics like partition assignment strategies, rebalancing, exactly-once semantics, and Kafka Streams become much easier to learn.