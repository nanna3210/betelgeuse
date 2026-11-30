---
notion_page_id: 3f5db6aa-17a8-8136-bfc0-dd141da310a4
---
# debezium docker 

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

That `connect` service block you pasted is the **Debezium Kafka Connect container**. Let me break down what it is and why you’d add it:

## 🔎 What Debezium Connect Does

- It’s a **Kafka Connect runtime** with Debezium connectors pre‑installed.
    
- Its job is to **run connectors** (like the Postgres CDC connector) that read changes from your database and publish them into Kafka topics.
    
- Without this container, you only have Kafka itself — but no process that knows how to talk to Postgres WAL and push events into Kafka.
    

## ✅ Explanation of the config

- `image: debezium/connect:2.7` → Debezium’s official Kafka Connect image.
    
- `ports: "8083:8083"` → Exposes the Kafka Connect REST API (used to register connectors).
    
- `BOOTSTRAP_SERVERS: kafka:29092` → Tells Connect where Kafka is running.
    
- `GROUP_ID: 1` → Connect cluster group ID (used for distributed mode).
    
- `CONFIG_STORAGE_TOPIC`, `OFFSET_STORAGE_TOPIC`, `STATUS_STORAGE_TOPIC` → Internal Kafka topics Connect uses to store connector configs, offsets, and status.
    
- `CONFIG_STORAGE_REPLICATION_FACTOR`, etc. → Replication factor for those internal topics (set to 1 for single‑broker dev setups).
    
- `depends_on: kafka, order-db` → Ensures Kafka and Postgres start before Connect.
    

## 🎯 Why you need it

- **Kafka alone** doesn’t know how to read Postgres WAL.
    
- **Debezium Connect** runs the connector that attaches to Postgres, reads WAL changes, and publishes them into Kafka.
    
- You then register a connector (via REST API on port 8083) with details like DB host, port, user, password, and replication slot.
    

## 📊 Big Picture

1. **Postgres** → WAL changes (with `wal_level=logical`).
    
2. **Debezium Connect** → Reads WAL via replication slot.
    
3. **Kafka** → Receives events in topics.
    
4. **Microservices** → Consume those topics.
    

So yes, you **do need to add this container** if you want CDC with Debezium. It’s the runtime that actually executes the connector logic.

Would you like me to show you a **full Docker Compose snippet** (Debezium + Kafka + Postgres stack) so you can see how all three services (Postgres, Kafka, Connect) fit together in one working CDC setup?

Great set of questions, Nav — let’s untangle them step by step:

## 🔎 What is **Kafka Connect**

- Kafka Connect is a **framework inside Apache Kafka** for moving data in and out of Kafka.
    
- Instead of writing custom producers/consumers, you configure **connectors** (plugins) that know how to talk to external systems (databases, cloud storage, search engines, etc.).
    
- It runs as a separate process (or container) and exposes a **REST API on port 8083** for managing connectors.
    

## 🔎 What is **Debezium’s Kafka Connect**

- Debezium ships its own **Kafka Connect image** (`debezium/connect:2.7`).
    
- This is just Kafka Connect, but pre‑bundled with Debezium’s CDC connectors (Postgres, MySQL, MongoDB, SQL Server, etc.).
    
- Instead of manually installing Debezium JARs into Kafka Connect, you use this image and get everything ready to go.
    

## 🔎 Registering a Connector (REST API on 8083)

- Once the container is running, you **POST a JSON config** to `http://localhost:8083/connectors`.
    
- Example: registering a Postgres connector:
    
    json
    
    ```
    {
      "name": "order-connector",
      "config": {
        "connector.class": "io.debezium.connector.postgresql.PostgresConnector",
        "database.hostname": "order-db",
        "database.port": "5432",
        "database.user": "order_user",
        "database.password": "secret",
        "database.dbname": "order_db",
        "slot.name": "order_slot",
        "plugin.name": "pgoutput",
        "topic.prefix": "order"
      }
    }
    ```
    
- This tells Debezium how to connect to Postgres and which replication slot to use.
    
- After registration, Debezium starts streaming changes into Kafka topics automatically.
    

## 🔎 Internal Kafka Topics

Kafka Connect itself needs **internal topics** to track its state:

- **CONFIG_STORAGE_TOPIC** → stores connector configurations.
    
- **OFFSET_STORAGE_TOPIC** → stores offsets (how far each connector has read).
    
- **STATUS_STORAGE_TOPIC** → stores connector/task status.
    

👉 These topics are **not created by default in Kafka**. Kafka Connect creates them automatically when it starts, if they don’t exist.

- In dev setups, replication factor = 1 (single broker).
    
- In production, you’d set replication factor ≥ 3 for durability.
    

## 🎯 Key Takeaway

- **Kafka Connect** = framework for connectors.
    
- **Debezium Connect image** = Kafka Connect + Debezium CDC connectors bundled.
    
- You register connectors via REST API (port 8083).
    
- Internal topics (`connect_configs`, `connect_offsets`, `connect_statuses`) are auto‑created by Kafka Connect to manage its own state.
    

Would you like me to show you a **visual diagram** (Kafka Connect + Debezium + Postgres) so you can see how Postgres WAL → Debezium Connector → Kafka Topics → Microservices all tie together?

You’ve got the right mental picture, Nav — the flow is:

Code

```
Kafka Connect
     |
     └── Debezium Connector (Postgres, MySQL, MongoDB, etc.)
                 |
                 ↓
             Database (e.g., order-db)
```

## 🔎 Kafka Connect vs Debezium

- **Kafka Connect** → a generic framework for integrating external systems with Kafka. It doesn’t care if the source is a DB, file system, or cloud storage.
    
- **Debezium** → a set of specialized connectors built on top of Kafka Connect, focused on **Change Data Capture (CDC)**.
    

So Debezium isn’t Postgres‑specific — it supports multiple databases:

- **Postgres** (via WAL logical decoding)
    
- **MySQL** (via binlog)
    
- **SQL Server** (via transaction log)
    
- **MongoDB** (via oplog)
    
- **Oracle, Db2, Cassandra, Vitess**, and more
    

Each connector knows how to read that database’s transaction log and turn changes into Kafka events.

## 🔎 Connector Registration (REST API on 8083)

When you POST JSON to Kafka Connect’s REST API, you’re telling it:

- Which connector class to use (e.g., `io.debezium.connector.postgresql.PostgresConnector`).
    
- Connection details (host, port, user, password, dbname).
    
- Replication slot name (for Postgres).
    
- Topic prefix (where to publish events).
    

That JSON is the **connector configuration**. Once registered, Kafka Connect runs the connector continuously.

## 🔎 Internal Topics

Kafka Connect needs internal topics to track its own state:

- **connect_configs** → stores connector configs.
    
- **connect_offsets** → stores how far each connector has read.
    
- **connect_statuses** → stores connector/task health.
    

That curl output is actually a **good sign** — it means your Kafka Connect worker (the Debezium Connect container) is up and running, and responding on port 8083.

## 🔎 What you’re seeing

json

```
{"version":"3.8.0","commit":"771b9576b00ecf5b","kafka_cluster_id":"nweirExyRtK_mehJq3r3qA"}
```

- **version: 3.8.0** → This is the Kafka Connect runtime version bundled in the Debezium image you pulled.
    
- **commit** → The Git commit hash of the Kafka Connect build.
    
- **kafka_cluster_id** → The unique ID of the Kafka cluster your Connect worker is attached to (`nweirExyRtK_mehJq3r3qA` in your case).
    

This is the default response when you hit the root endpoint (`/`) of Kafka Connect’s REST API — it’s basically saying _“I’m alive and connected to Kafka.”_

## ✅ Next step

Now that Connect is running, you can:

- **List connectors** (currently none):
    
    bash
    
    ```
    curl http://localhost:8083/connectors
    ```
    
- **Register a new connector** (e.g., Postgres CDC) by POSTing JSON config:
    
    bash
    
    ```
    curl -X POST -H "Content-Type: application/json" \
      --data '{
        "name": "order-connector",
        "config": {
          "connector.class": "io.debezium.connector.postgresql.PostgresConnector",
          "database.hostname": "order-db",
          "database.port": "5432",
          "database.user": "order_user",
          "database.password": "secret",
          "database.dbname": "order_db",
          "slot.name": "order_slot",
          "plugin.name": "pgoutput",
          "topic.prefix": "order"
        }
      }' \
      http://localhost:8083/connectors
    ```
    
- After this, Debezium will start streaming changes from Postgres into Kafka topics.
    

curl http://localhost:8083/connectors []
That `[]` response from

bash

```
curl http://localhost:8083/connectors
```

is perfectly normal — it just means **no connectors are registered yet** in your Kafka Connect cluster.

## 🔎 What’s happening

- Kafka Connect is running (you confirmed with the `/` endpoint).
    
- The `/connectors` endpoint lists all active connectors.
    
- Since you haven’t POSTed any connector configs yet, the list is empty (`[]`).
    

## ✅ Next step: Register a connector

You need to **POST a JSON config** to the Connect REST API. For example, to register a Debezium Postgres connector:

bash

```
curl -X POST -H "Content-Type: application/json" \
  --data '{
    "name": "order-connector",
    "config": {
      "connector.class": "io.debezium.connector.postgresql.PostgresConnector",
      "database.hostname": "order-db",
      "database.port": "5432",
      "database.user": "order_user",
      "database.password": "secret",
      "database.dbname": "order_db",
      "slot.name": "order_slot",
      "plugin.name": "pgoutput",
      "topic.prefix": "order"
    }
  }' \
  http://localhost:8083/connectors
```

- `name` → logical name of the connector.
    
- `connector.class` → which Debezium connector to use (Postgres in this case).
    
- `database.hostname` → service name in Docker (`order-db`).
    
- `database.port` → internal port (`5432`).
    
- `slot.name` → replication slot Debezium will create in Postgres.
    
- `topic.prefix` → prefix for Kafka topics where changes will be published.
    
