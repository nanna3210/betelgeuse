---
notion_page_id: 3f5db6aa-17a8-81bf-9490-c24dc8ebbe3c
---
# Lecture 8 — PostgreSQL WAL + Debezium CDC

Excellent. Now we're reaching the **core of the Outbox + CDC architecture**.

So far we have:

```text
Order Service
     |
     ↓
PostgreSQL
     |
     ├── orders
     │
     └── outbox_event
```

Both are written atomically.

But right now:

```text
outbox_event
     ↓
     X
   Kafka
```

Nothing moves the event to Kafka yet.

Today we're going to build:

```text
PostgreSQL
     ↓
    WAL
     ↓
 Debezium
     ↓
 Kafka
     ↓
Payment Service
```

And we'll do it **on your existing Docker setup**.

---

# Part 1 — What exactly is CDC?

CDC means:

> **Change Data Capture**

Instead of our application saying:

```java
kafkaTemplate.send(...)
```

we have another system watching database changes.

The flow becomes:

```text
Order Service
     |
     ↓
PostgreSQL
     |
     ↓
   WAL
     |
     ↓
Debezium
     |
     ↓
Kafka
```

The important thing is:

> **Debezium does not repeatedly query your `outbox_event` table looking for new rows.**

For PostgreSQL, Debezium reads the database's **write-ahead log (WAL)** using logical decoding.

---

# Part 2 — What is WAL?

Before we configure Debezium, understand this.

When PostgreSQL executes:

```sql
INSERT INTO outbox_event ...
```

PostgreSQL doesn't simply write the final table data and forget about the operation.

It maintains a **Write-Ahead Log**.

Conceptually:

```text
Application
     |
     ↓
INSERT
     |
     ↓
PostgreSQL
     |
     ├────────→ Table
     │
     └────────→ WAL
```

The WAL records changes that PostgreSQL can use for recovery and replication.

So if we have:

```sql
INSERT INTO outbox_event
```

PostgreSQL generates a corresponding change in the WAL.

---

# Part 3 — Why WAL is useful for CDC

Imagine our outbox table:

```text
outbox_event

event-1
event-2
event-3
```

We could implement CDC by constantly asking:

```sql
SELECT *
FROM outbox_event
WHERE created_at > ?
```

That's **polling**.

But Debezium can instead consume the database's change stream:

```text
PostgreSQL
     |
     ↓
    WAL
     |
     ↓
Logical Decoding
     |
     ↓
Debezium
```

That's much closer to the database's actual change stream.

---

# Part 4 — Our complete architecture

We're going to add **Kafka Connect + Debezium**.

Your architecture will become:

```text
                         ┌─────────────────┐
                         │  Order Service  │
                         └────────┬────────┘
                                  │
                                  ↓
                            PostgreSQL
                           /          \
                          ↓            ↓
                       orders       outbox_event
                                        │
                                        ↓
                                       WAL
                                        │
                                        ↓
                                   Debezium
                                        │
                                        ↓
                                  Kafka Connect
                                        │
                                        ↓
                                      Kafka
                                        │
                                        ↓
                                Payment Service
```

One terminology clarification:

**Debezium is a CDC platform/connector ecosystem, while Kafka Connect is the runtime that runs the Debezium PostgreSQL connector.**

So practically:

```text
Debezium PostgreSQL Connector
             ↓
        Kafka Connect
             ↓
           Kafka
```

---

# Part 5 — First change: PostgreSQL configuration

Your current PostgreSQL container is:

```yaml
order-db:
  image: postgres:16
```

We need to configure PostgreSQL for logical replication.

Change your `order-db` service to:

```yaml
order-db:
  image: postgres:16
  container_name: order-db
  ports:
    - "5432:5432"

  environment:
    POSTGRES_DB: order_db
    POSTGRES_USER: order_user
    POSTGRES_PASSWORD: order_password

  command:
    - postgres
    - -c
    - wal_level=logical
    - -c
    - max_wal_senders=10
    - -c
    - max_replication_slots=10

  volumes:
    - order-db-data:/var/lib/postgresql/data

  restart: unless-stopped
```

The important additions are:

```text
wal_level=logical
max_wal_senders=10
max_replication_slots=10
```

---

# Part 6 — Why `wal_level=logical`?

PostgreSQL supports different levels of WAL information.

For Debezium's PostgreSQL connector, we need **logical replication**.

Conceptually:

```text
wal_level
    |
    ├── minimal
    ├── replica
    └── logical  ← we need this
```

Logical decoding lets a consumer interpret database changes at a logical level rather than merely physical storage changes.

---

# Part 7 — Restart PostgreSQL

Because we're changing PostgreSQL's server configuration, recreate the container.

Run:

```bash
docker compose down
```

Then:

```bash
docker compose up -d
```

Check:

```bash
docker ps
```

Make sure:

```text
order-db
kafka
zookeeper
kafdrop
```

are running.

---

# ⚠️ Don't delete your volume

Do **not** run:

```bash
docker compose down -v
```

because that deletes your database volume.

We want to keep:

```text
order-db-data
```

for now.

---

# Part 8 — Verify PostgreSQL WAL configuration

Run:

```bash
docker exec -it order-db psql \
-U order_user \
-d order_db \
-c "SHOW wal_level;"
```

You should get:

```text
 wal_level
-----------
 logical
```

Then:

```bash
docker exec -it order-db psql \
-U order_user \
-d order_db \
-c "SHOW max_replication_slots;"
```

You should get:

```text
10
```

And:

```bash
docker exec -it order-db psql \
-U order_user \
-d order_db \
-c "SHOW max_wal_senders;"
```

Should also show:

```text
10
```

---

# Part 9 — Now add Kafka Connect

Your current Docker architecture:

```text
Zookeeper
    ↓
Kafka
    ↓
Kafdrop
```

becomes:

```text
                 Zookeeper
                     |
                     ↓
                   Kafka
                  /     \
                 ↓       ↓
             Kafdrop   Kafka Connect
                           |
                           ↓
                        Debezium
                           |
                           ↓
                      PostgreSQL
```

Add this service to your Compose.

```yaml
connect:
  image: debezium/connect:2.7
  container_name: connect

  ports:
    - "8083:8083"

  environment:
    BOOTSTRAP_SERVERS: kafka:29092

    GROUP_ID: 1

    CONFIG_STORAGE_TOPIC: connect_configs
    OFFSET_STORAGE_TOPIC: connect_offsets
    STATUS_STORAGE_TOPIC: connect_statuses

    CONFIG_STORAGE_REPLICATION_FACTOR: 1
    OFFSET_STORAGE_REPLICATION_FACTOR: 1
    STATUS_STORAGE_REPLICATION_FACTOR: 1

  depends_on:
    - kafka
    - order-db
```

So your services are now:

```text
zookeeper
kafka
kafdrop
order-db
connect
```

---

# Part 10 — Why Kafka Connect?

Kafka Connect is basically the runtime that manages connectors.

We will tell Kafka Connect:

> "Use the Debezium PostgreSQL connector and monitor this database."

Conceptually:

```text
Kafka Connect
     |
     └── Debezium PostgreSQL Connector
                 |
                 ↓
             order-db
```

The connector contains the CDC logic.

---

# Part 11 — Start everything

Run:

```bash
docker compose up -d
```

Check:

```bash
docker ps
```

You should now have:

```text
zookeeper
kafka
kafdrop
order-db
connect
```

---

# Part 12 — Check Kafka Connect

Open:

```text
http://localhost:8083
```

You should get a response from Kafka Connect.

You can also use:

```bash
curl http://localhost:8083/
```

You should see information about the Kafka Connect worker.

---

# Part 13 — Register the Debezium connector

Now comes the important part.

Create a file:

```text
register-connector.json
```

Put:

```json
{
  "name": "order-db-connector",
  "config": {
    "connector.class": "io.debezium.connector.postgresql.PostgresConnector",

    "database.hostname": "order-db",
    "database.port": "5432",
    "database.user": "order_user",
    "database.password": "order_password",
    "database.dbname": "order_db",

    "topic.prefix": "orderdb",

    "plugin.name": "pgoutput",

    "slot.name": "orderdb_slot",

    "publication.name": "orderdb_publication",
    "publication.autocreate.mode": "filtered",

    "table.include.list": "public.outbox_event",

    "snapshot.mode": "initial"
  }
}
```

This configuration is extremely important, so let's understand it.

---

# Part 14 — `connector.class`

```json
"connector.class":
"io.debezium.connector.postgresql.PostgresConnector"
```

This tells Kafka Connect:

> Use Debezium's PostgreSQL connector.

---

# Part 15 — Database connection

```json
"database.hostname": "order-db"
```

Notice:

**Not:**

```text
localhost
```

Because Debezium is running inside Docker.

Inside Docker:

```text
connect
   |
   ↓
order-db
```

Docker DNS resolves:

```text
order-db
```

---

# Part 16 — `topic.prefix`

We use:

```json
"topic.prefix": "orderdb"
```

Debezium uses this as part of the Kafka topic naming.

You'll eventually see something like:

```text
orderdb.public.outbox_event
```

depending on the connector configuration/version.

This is extremely useful because:

```text
orderdb.public.outbox_event
```

means:

```text
database = orderdb
schema   = public
table    = outbox_event
```

---

# Part 17 — `plugin.name`

```json
"plugin.name": "pgoutput"
```

This uses PostgreSQL's native logical replication output plugin.

Modern PostgreSQL + Debezium setups commonly use:

```text
pgoutput
```

---

# Part 18 — Replication slot

```json
"slot.name": "orderdb_slot"
```

This is very important.

The replication slot allows PostgreSQL to track how far the CDC consumer has read the WAL stream.

Conceptually:

```text
PostgreSQL WAL

A → B → C → D → E → F → G
              ↑
              │
        Debezium position
```

If Debezium temporarily stops, PostgreSQL can retain the necessary WAL information associated with the replication slot.

This is why replication slots need operational monitoring in real production systems.

---

# Part 19 — Most important setting for us

```json
"table.include.list":
"public.outbox_event"
```

We're telling Debezium:

> **Only capture changes from the outbox table.**

This is very important.

We do **not** want:

```text
orders
outbox_event
some_internal_table
...
```

all going into Kafka.

Our architecture is:

```text
orders
   ↓
normal application data

outbox_event
   ↓
event stream
   ↓
Kafka
```

---

# Part 20 — Register the connector

Run:

```bash
curl -X POST \
  http://localhost:8083/connectors \
  -H "Content-Type: application/json" \
  -d @register-connector.json
```

If you're using Windows PowerShell and the Linux-style command gives trouble, use:

```powershell
Invoke-RestMethod `
  -Method Post `
  -Uri "http://localhost:8083/connectors" `
  -ContentType "application/json" `
  -InFile "register-connector.json"
```

---

# Part 21 — Check the connector

Run:

```bash
curl http://localhost:8083/connectors
```

You should see:

```text
["order-db-connector"]
```

Then:

```bash
curl http://localhost:8083/connectors/order-db-connector/status
```

We want:

```text
"state": "RUNNING"
```

There will be three relevant states:

```text
RUNNING
PAUSED
FAILED
```

We want:

```text
RUNNING
```

---

# Part 22 — Now comes the exciting part

Create a new order.

Remember:

```text
POST /orders
```

Your application executes:

```text
BEGIN
   ↓
INSERT orders
   ↓
INSERT outbox_event
   ↓
COMMIT
```

Then:

```text
PostgreSQL
     ↓
WAL
     ↓
Debezium
     ↓
Kafka
```

---

# Part 23 — Check Kafka

Go to:

```text
http://localhost:9000
```

That's your Kafdrop.

You should now see a new Debezium topic.

Something along the lines of:

```text
orderdb.public.outbox_event
```

**Don't worry if the exact topic name differs slightly depending on the Debezium configuration/version.**

---

# Part 24 — Here's the critical observation

Before CDC:

```text
Order
  ↓
PostgreSQL
  ↓
outbox_event
```

and Payment Service received nothing.

After CDC:

```text
Order
  ↓
PostgreSQL
  ↓
outbox_event
  ↓
WAL
  ↓
Debezium
  ↓
Kafka
```

Now the Payment Service can receive the database change.

---

# But there is one more problem

If you simply consume the raw Debezium event, the Kafka message doesn't necessarily look like our original:

```json
{
  "orderId": "...",
  "customerId": "...",
  "amount": 1500
}
```

Instead, Debezium's raw change event contains metadata and a structure describing the database change.

Conceptually:

```json
{
  "before": null,
  "after": {
    "id": "...",
    "aggregate_type": "Order",
    "aggregate_id": "...",
    "event_type": "OrderCreated",
    "payload": "{...}"
  },
  "source": {
    ...
  },
  "op": "c"
}
```

That's useful for generic CDC.

But for an **Outbox Pattern**, we want:

```text
outbox row
      ↓
extract payload
      ↓
Kafka event
```

That's where the **Debezium Outbox Event Router SMT** comes in.

---

# 🔥 Next Lecture — Outbox Event Router

This is where our architecture becomes much cleaner:

```text
                         PostgreSQL
                              |
                              ↓
                         outbox_event
                              |
                              ↓
                             WAL
                              |
                              ↓
                           Debezium
                              |
                              ↓
                    Outbox Event Router
                              |
                              ↓
                            Kafka
                              |
                              ↓
                    OrderCreatedEvent
                              |
                              ↓
                      Payment Service
```

Instead of Payment Service understanding:

```text
Debezium
before
after
source
lsn
txId
op
...
```

it can receive our actual business event:

```json
{
  "orderId": "...",
  "customerId": "...",
  "amount": 1500
}
```

And **that is the point where the Outbox + CDC pattern becomes a proper event-driven architecture.**

---

## Your Lecture 8 checklist

Don't move ahead until these work:

-  PostgreSQL `wal_level = logical`
    
-  `max_replication_slots = 10`
    
-  Kafka Connect starts
    
-  `http://localhost:8083` works
    
-  Debezium connector registered
    
-  Connector status = `RUNNING`
    
-  `orderdb.public.outbox_event` (or equivalent) topic appears
    
-  Creating an order creates an outbox row
    
-  Debezium captures the row
    
-  Kafka receives the Debezium change event
    
-  Payment Service can see the CDC-generated Kafka message
    

**Don't configure the Outbox Event Router yet.** First get the raw CDC event working. That separation is important because you'll understand what Debezium is actually producing before we transform it.

Once this works, we'll do **Lecture 9 — Debezium Outbox Event Router + clean `OrderCreatedEvent` → Kafka → Payment Service**.