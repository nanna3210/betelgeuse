---
notion_page_id: 3f5db6aa-17a8-81df-aa16-fe755070fbc2
---
# now we can 

```json
{
   "schema": {
      "type": "struct",
      "fields": [
         {
            "type": "struct",
            "fields": [
               {
                  "type": "string",
                  "optional": false,
                  "name": "io.debezium.data.Uuid",
                  "version": 1,
                  "field": "id"
               },
               {
                  "type": "string",
                  "optional": false,
                  "name": "io.debezium.data.Uuid",
                  "version": 1,
                  "field": "aggregate_id"
               },
               {
                  "type": "string",
                  "optional": false,
                  "field": "aggregate_type"
               },
               {
                  "type": "string",
                  "optional": false,
                  "name": "io.debezium.time.ZonedTimestamp",
                  "version": 1,
                  "field": "created_at"
               },
               {
                  "type": "string",
                  "optional": false,
                  "field": "event_type"
               },
               {
                  "type": "string",
                  "optional": false,
                  "field": "payload"
               }
            ],
            "optional": true,
            "name": "orderdb.public.outbox_event.Value",
            "field": "before"
         },
         {
            "type": "struct",
            "fields": [
               {
                  "type": "string",
                  "optional": false,
                  "name": "io.debezium.data.Uuid",
                  "version": 1,
                  "field": "id"
               },
               {
                  "type": "string",
                  "optional": false,
                  "name": "io.debezium.data.Uuid",
                  "version": 1,
                  "field": "aggregate_id"
               },
               {
                  "type": "string",
                  "optional": false,
                  "field": "aggregate_type"
               },
               {
                  "type": "string",
                  "optional": false,
                  "name": "io.debezium.time.ZonedTimestamp",
                  "version": 1,
                  "field": "created_at"
               },
               {
                  "type": "string",
                  "optional": false,
                  "field": "event_type"
               },
               {
                  "type": "string",
                  "optional": false,
                  "field": "payload"
               }
            ],
            "optional": true,
            "name": "orderdb.public.outbox_event.Value",
            "field": "after"
         },
         {
            "type": "struct",
            "fields": [
               {
                  "type": "string",
                  "optional": false,
                  "field": "version"
               },
               {
                  "type": "string",
                  "optional": false,
                  "field": "connector"
               },
               {
                  "type": "string",
                  "optional": false,
                  "field": "name"
               },
               {
                  "type": "int64",
                  "optional": false,
                  "field": "ts_ms"
               },
               {
                  "type": "string",
                  "optional": true,
                  "name": "io.debezium.data.Enum",
                  "version": 1,
                  "parameters": {
                     "allowed": "true,last,false,incremental"
                  },
                  "default": "false",
                  "field": "snapshot"
               },
               {
                  "type": "string",
                  "optional": false,
                  "field": "db"
               },
               {
                  "type": "string",
                  "optional": true,
                  "field": "sequence"
               },
               {
                  "type": "int64",
                  "optional": true,
                  "field": "ts_us"
               },
               {
                  "type": "int64",
                  "optional": true,
                  "field": "ts_ns"
               },
               {
                  "type": "string",
                  "optional": false,
                  "field": "schema"
               },
               {
                  "type": "string",
                  "optional": false,
                  "field": "table"
               },
               {
                  "type": "int64",
                  "optional": true,
                  "field": "txId"
               },
               {
                  "type": "int64",
                  "optional": true,
                  "field": "lsn"
               },
               {
                  "type": "int64",
                  "optional": true,
                  "field": "xmin"
               }
            ],
            "optional": false,
            "name": "io.debezium.connector.postgresql.Source",
            "field": "source"
         },
         {
            "type": "struct",
            "fields": [
               {
                  "type": "string",
                  "optional": false,
                  "field": "id"
               },
               {
                  "type": "int64",
                  "optional": false,
                  "field": "total_order"
               },
               {
                  "type": "int64",
                  "optional": false,
                  "field": "data_collection_order"
               }
            ],
            "optional": true,
            "name": "event.block",
            "version": 1,
            "field": "transaction"
         },
         {
            "type": "string",
            "optional": false,
            "field": "op"
         },
         {
            "type": "int64",
            "optional": true,
            "field": "ts_ms"
         },
         {
            "type": "int64",
            "optional": true,
            "field": "ts_us"
         },
         {
            "type": "int64",
            "optional": true,
            "field": "ts_ns"
         }
      ],
      "optional": false,
      "name": "orderdb.public.outbox_event.Envelope",
      "version": 2
   },
   "payload": {
      "before": null,
      "after": {
         "id": "7c6977b2-26a6-4000-800d-df9e8772a8d5",
         "aggregate_id": "2f4a4690-20cd-40f6-9cde-6d2c1afcdbec",
         "aggregate_type": "Order",
         "created_at": "2026-08-26T22:29:53.054398Z",
         "event_type": "OrderCreated",
         "payload": "{\"orderId\":\"2f4a4690-20cd-40f6-9cde-6d2c1afcdbec\",\"customerId\":\"123e4567-e89b-12d3-a455-555614176210\",\"amount\":5500.00}"
      },
      "source": {
         "version": "3.0.0.Final",
         "connector": "postgresql",
         "name": "orderdb",
         "ts_ms": 1787783393098,
         "snapshot": "false",
         "db": "order_db",
         "sequence": "[null,\"27135232\"]",
         "ts_us": 1787783393098385,
         "ts_ns": 1787783393098385000,
         "schema": "public",
         "table": "outbox_event",
         "txId": 764,
         "lsn": 27135232,
         "xmin": null
      },
      "transaction": null,
      "op": "c",
      "ts_ms": 1787783393279,
      "ts_us": 1787783393279554,
      "ts_ns": 1787783393279554600
   }
}



```
That long JSON message you’re seeing is the **actual CDC event payload** Debezium published into Kafka. It looks verbose because Debezium wraps each change in a structured “envelope” with schema + payload. Let me break it down:

## 🔎 Structure of the message

- **schema** → Describes the structure of the event (types, fields, optionality).
    
- **payload** → The actual data change.
    

Inside `payload` you’ll see:

- **before** → Row state before the change (null for inserts).
    
- **after** → Row state after the change (your new row values).
    
- **source** → Metadata about where the change came from (connector version, db, schema, table, WAL position, txId).
    
- **transaction** → Transaction metadata (often null unless you enable transaction metadata).
    
- **op** → Operation type:
    
    - `"c"` = create (insert)
        
    - `"u"` = update
        
    - `"d"` = delete
        
    - `"r"` = snapshot row (initial snapshot)
        
- **ts_ms / ts_us / ts_ns** → Timestamps when the change was captured.
    

## ✅ Example from your message

json

```
"op": "c"
```

→ This means an **insert** happened.

json

```
"after": {
  "id": "7c6977b2-26a6-4000-800d-df9e8772a8d5",
  "aggregate_id": "2f4a4690-20cd-40f6-9cde-6d2c1afcdbec",
  "aggregate_type": "Order",
  "created_at": "2026-08-26T22:29:53.054398Z",
  "event_type": "OrderCreated",
  "payload": "{\"orderId\":\"2f4a4690-20cd-40f6-9cde-6d2c1afcdbec\",\"customerId\":\"123e4567-e89b-12d3-a455-555614176210\",\"amount\":5500.00}"
}
```

→ This is the **new row** inserted into `public.outbox_event`.

## 🎯 Why it looks “long”

Debezium includes:

- **Schema info** → so consumers can deserialize consistently.
    
- **Before/after states** → so you know exactly what changed.
    
- **Source metadata** → so you can trace back to DB transaction/WAL position.
    

This makes the event self‑contained and reliable for downstream consumers.

