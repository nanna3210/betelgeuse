---
notion_page_id: 3f5db6aa-17a8-815f-abe4-d6a2693c0428
---
# kafka connect conectors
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

Perfect — that JSON you pasted is exactly the **connector registration payload** you’ll send to Kafka Connect’s REST API. Let me break it down so you know what each part means and how to use it:

## 🔎 How to create and use `register-connector.json`

1. **Create the file**
    
    - On your host machine, make a file called `register-connector.json`.
        
    - Paste the JSON you showed into it.
        
2. **Send it to Kafka Connect** Run this command:
    
    bash
    
    ```
    curl -X POST -H "Content-Type: application/json" \
      --data @register-connector.json \
      http://localhost:8083/connectors
    ```
    
    - `--data @register-connector.json` tells curl to send the contents of that file.
        
    - Kafka Connect will register the connector and start streaming changes.
        
3. **Verify**
    
    - List connectors:
        
        bash
        
        ```
        curl http://localhost:8083/connectors
        ```
        
        → Should now show `["order-db-connector"]`.
        
    - Check connector status:
        
        bash
        
        ```
        curl http://localhost:8083/connectors/order-db-connector/status
        ```
        

## ✅ What each field means

- `"name": "order-db-connector"` → Logical name of the connector.
    
- `"connector.class": "io.debezium.connector.postgresql.PostgresConnector"` → Tells Connect to use Debezium’s Postgres CDC connector.
    
- `"database.hostname": "order-db"` → Docker Compose service name (internal DNS).
    
- `"database.port": "5432"` → Internal Postgres port (not the host‑mapped 5433).
    
- `"database.user": "order_user"` / `"database.password": "order_password"` → Credentials.
    
- `"database.dbname": "order_db"` → Database name.
    
- `"topic.prefix": "orderdb"` → All Kafka topics created will start with this prefix (e.g., `orderdb.public.outbox_event`).
    
- `"plugin.name": "pgoutput"` → Logical decoding plugin for Postgres.
    
- `"slot.name": "orderdb_slot"` → Replication slot Debezium will create in Postgres.
    
- `"publication.name": "orderdb_publication"` → Logical replication publication.
    
- `"publication.autocreate.mode": "filtered"` → Debezium will auto‑create a publication including only the listed tables.
    
- `"table.include.list": "public.outbox_event"` → Only capture changes from this table.
    
- `"snapshot.mode": "initial"` → On first run, Debezium takes a snapshot of the table before streaming new changes.
    


    
Exactly, Nav — that’s the right command. You can collapse it into a single line like this:

bash

```
curl -X POST -H "Content-Type: application/json" -d @register-connector.json http://localhost:8083/connectors
```

## 🔎 Where to run it

- You need to run this in a terminal **from the directory where** `register-connector.json` **is saved**.
    
- The `@register-connector.json` part tells `curl` to read the file contents from the current working directory.
    
- If the file is in another folder, either:
    
    - `cd` into that folder first, or
        
    - give the full path, e.g.:
        
        bash
        
        ```
        curl -X POST -H "Content-Type: application/json" -d @C:/Users/Sai/Desktop/WORK/N/microservice/nanna/register-connector.json http://localhost:8083/connectors
        ```
        

## ✅ What happens after

- Kafka Connect will parse the JSON and register the connector.
    
- You can confirm with:
    
    bash
    
    ```
    curl http://localhost:8083/connectors
    ```
    
    → Should now show `["order-db-connector"]`.
    
- Then check its status:
    
    bash
    
    ```
    curl http://localhost:8083/connectors/order-db-connector/status
    ```
    
That output is exactly what you want to see — it means your **Debezium Postgres connector is registered and actively running** inside Kafka Connect.

## 🔎 Breaking down the status JSON

json

```
{
  "name": "order-db-connector",
  "connector": {
    "state": "RUNNING",
    "worker_id": "172.20.0.6:8083"
  },
  "tasks": [
    {
      "id": 0,
      "state": "RUNNING",
      "worker_id": "172.20.0.6:8083"
    }
  ],
  "type": "source"
}
```

- **name** → The connector you registered (`order-db-connector`).
    
- **connector.state: RUNNING** → The connector itself is healthy and active.
    
- **worker_id** → The Kafka Connect worker (your container) that’s running it.
    
- **tasks** → Each connector runs one or more tasks. Here, task `id:0` is also `RUNNING`.
    
- **type: source** → This is a source connector (reading from Postgres into Kafka).
    

## ✅ What this means

- Your connector is successfully attached to Postgres.
    
- It has created the **replication slot** (`orderdb_slot`) and **publication** (`orderdb_publication`) you defined.
    
- It’s now streaming changes from the `public.outbox_event` table into Kafka topics prefixed with `orderdb`.
    

## 📊 Next steps to verify CDC

1. **Check topics in Kafka**
    
    bash
    
    ```
    docker exec -it kafka kafka-topics --bootstrap-server kafka:29092 --list
    ```
    
    → You should see topics like `orderdb.public.outbox_event`.
    
2. **Produce a change in Postgres**
    
    sql
    
    ```
    INSERT INTO public.outbox_event (id, payload) VALUES (1, '{"event":"OrderCreated"}');
    ```
    
3. **Consume from Kafka**
    
    bash
    
    ```
    docker exec -it kafka kafka-console-consumer \
      --bootstrap-server kafka:29092 \
      --topic orderdb.public.outbox_event \
      --from-beginning
    ```
    
    → You’ll see the CDC event JSON Debezium published.
    

