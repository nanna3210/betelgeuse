---
notion_page_id: 3f5db6aa-17a8-81fc-b8ab-da7394874d6a
---
```json
"transforms": "outbox",

"transforms.outbox.type":
  "io.debezium.transforms.outbox.EventRouter",

"transforms.outbox.route.by.field":
  "event_type",

"transforms.outbox.table.field.event.key":
  "aggregate_id",

"transforms.outbox.table.field.event.payload":
  "payload"
```

# The important configuration

Great — those extra settings you want to add are for Debezium’s **Outbox EventRouter SMT (Single Message Transform)**. This transform takes the verbose CDC envelope you saw earlier and reshapes it into a cleaner event message, routed by your `event_type` field.

## 🔎 How to add them

Since you’re updating the connector, you’ll put these inside the `config` **object** (not at the top level). Your `update-connector.json` should look like this:

json

```
{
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
  "snapshot.mode": "initial",

  "transforms": "outbox",
  "transforms.outbox.type": "io.debezium.transforms.outbox.EventRouter",
  "transforms.outbox.route.by.field": "event_type",
  "transforms.outbox.table.field.event.key": "aggregate_id",
  "transforms.outbox.table.field.event.payload": "payload"
}
```

## ✅ Update command (one line)

Once you save that file (say as `update-connector.json`), run:

bash

```
curl -X PUT -H "Content-Type: application/json" -d @update-connector.json http://localhost:8083/connectors/order-db-connector/config
```

## 🎯 What this does

- `transforms: outbox` → Enables the Outbox SMT.
    
- `EventRouter` → Converts CDC envelope into a clean event message.
    
- `route.by.field: event_type` → Routes events into topics based on the `event_type` column (e.g., `OrderCreated`, `OrderCancelled`).
    
- `event.key: aggregate_id` → Uses `aggregate_id` as the Kafka message key.
    
- `event.payload: payload` → Uses the `payload` column as the Kafka message body.
    

So instead of the long Debezium envelope, consumers will see a **simplified event message** in Kafka topics like `orderdb.OrderCreated`.

Would you like me to show you a **before vs after example** (Debezium Outbox EventRouter output) so you can see how the raw CDC envelope transforms into a clean business event?

 ***the reponse was 
 ```json 
 curl -X PUT -H "Content-Type: application/json" -d @update-connector.json http://localhost:8083/connectors/order-db-connector/config
{"name":"order-db-connector","config":{"connector.class":"io.debezium.connector.postgresql.PostgresConnector","database.hostname":"order-db","database.port":"5432","database.user":"order_user","database.password":"order_password","database.dbname":"order_db","topic.prefix":"orderdb","plugin.name":"pgoutput","slot.name":"orderdb_slot","publication.name":"orderdb_publication","publication.autocreate.mode":"filtered","table.include.list":"public.outbox_event","snapshot.mode":"initial","transforms":"outbox","transforms.outbox.type":"io.debezium.transforms.outbox.EventRouter","transforms.outbox.route.by.field":"event_type","transforms.outbox.table.field.event.key":"aggregate_id","transforms.outbox.table.field.event.payload":"payload","name":"order-db-connector"},"tasks":[],"type":"source"}
 ```
Perfect — that response JSON means your **update was accepted** and the connector config now includes the Outbox SMT settings.

## 🔎 Breaking down the response

json

```
{
  "name": "order-db-connector",
  "config": {
    ...
    "transforms": "outbox",
    "transforms.outbox.type": "io.debezium.transforms.outbox.EventRouter",
    "transforms.outbox.route.by.field": "event_type",
    "transforms.outbox.table.field.event.key": "aggregate_id",
    "transforms.outbox.table.field.event.payload": "payload",
    ...
  },
  "tasks": [],
  "type": "source"
}
```

- `tasks: []` → This is normal immediately after an update. Kafka Connect will restart the connector tasks in the background.
    
- **Outbox transform settings** → Now active, meaning Debezium will reshape CDC events into clean business events.
    

## ✅ What happens next

- Instead of the long Debezium envelope, you’ll start seeing **simplified messages** in Kafka topics.
    
- Example output after an insert in `outbox_event`:
    

json

```
{
  "aggregate_id": "2f4a4690-20cd-40f6-9cde-6d2c1afcdbec",
  "payload": {
    "orderId": "2f4a4690-20cd-40f6-9cde-6d2c1afcdbec",
    "customerId": "123e4567-e89b-12d3-a455-555614176210",
    "amount": 5500.00
  }
}
```

- Routed into topic: `orderdb.OrderCreated` (because `event_type = OrderCreated`).
    
- Keyed by: `aggregate_id`.
    

## 🎯 Key takeaway

- Your connector update worked.
    
- Outbox SMT is now active.
    
- Events will be routed into **business‑friendly topics** (`orderdb.OrderCreated`, `orderdb.OrderCancelled`, etc.) with clean payloads.
    

Would you like me to show you a **before vs after comparison** (Debezium Outbox EventRouter output example) so you can clearly see how the raw CDC envelope transforms into the simplified event message your microservices will consume?