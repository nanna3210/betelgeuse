---
notion_page_id: 3f5db6aa-17a8-814f-b40c-e9fcff534c2f
---
Perfect. Your setup is already using **Confluent Kafka 8.0**, so adding **Kafka Connect + OpenSearch** is straightforward.

I would **not** use the Spring Data OpenSearch approach anymore. Since your goal is to learn Kafka, **Kafka Connect is the production-grade solution**.

We'll build this architecture:

```text
          Wikimedia SSE
                │
                ▼
        Producer Spring Boot
                │
                ▼
      wikimedia-stream-topic
                │
                ▼
        Kafka Connect Worker
                │
     Elasticsearch Sink Connector
                │
                ▼
          OpenSearch
                │
                ▼
     OpenSearch Dashboards
```

---

# Step 1 - Add OpenSearch

Append these services to your existing `docker-compose.yml`.

```yaml
  opensearch-node1:
    image: opensearchproject/opensearch:2.19.1
    container_name: opensearch-node1
    hostname: opensearch-node1

    environment:
      discovery.type: single-node
      bootstrap.memory_lock: "true"
      OPENSEARCH_JAVA_OPTS: "-Xms512m -Xmx512m"
      DISABLE_SECURITY_PLUGIN: "true"

    ulimits:
      memlock:
        soft: -1
        hard: -1

    ports:
      - "9200:9200"
      - "9600:9600"

    volumes:
      - opensearch-data:/usr/share/opensearch/data

  opensearch-dashboards:
    image: opensearchproject/opensearch-dashboards:2.19.1
    container_name: opensearch-dashboards

    ports:
      - "5601:5601"

    environment:
      OPENSEARCH_HOSTS: '["http://opensearch-node1:9200"]'
      DISABLE_SECURITY_DASHBOARDS_PLUGIN: "true"

    depends_on:
      - opensearch-node1
```

and under volumes

```yaml
volumes:
  pg_data: {}
  conduktor_data: {}
  opensearch-data: {}
```

---

# Step 2 - Add Kafka Connect

We'll use Confluent's Kafka Connect image.

```yaml
  kafka-connect:
    image: confluentinc/cp-kafka-connect:8.0.0

    container_name: kafka-connect

    depends_on:
      - kafka1

    ports:
      - "8083:8083"

    environment:

      CONNECT_BOOTSTRAP_SERVERS: kafka1:19092

      CONNECT_REST_PORT: 8083

      CONNECT_GROUP_ID: connect-cluster

      CONNECT_CONFIG_STORAGE_TOPIC: connect-configs

      CONNECT_OFFSET_STORAGE_TOPIC: connect-offsets

      CONNECT_STATUS_STORAGE_TOPIC: connect-status

      CONNECT_CONFIG_STORAGE_REPLICATION_FACTOR: 1

      CONNECT_OFFSET_STORAGE_REPLICATION_FACTOR: 1

      CONNECT_STATUS_STORAGE_REPLICATION_FACTOR: 1

      CONNECT_KEY_CONVERTER: org.apache.kafka.connect.storage.StringConverter

      CONNECT_VALUE_CONVERTER: org.apache.kafka.connect.storage.StringConverter

      CONNECT_PLUGIN_PATH: /usr/share/java,/usr/share/confluent-hub-components

    volumes:
      - ./plugins:/usr/share/confluent-hub-components
```

---

# Step 3

Restart everything

```bash
docker compose down

docker compose up -d
```

---

# Step 4

Verify

```
http://localhost:8083
```

Expected

```json
{
  "version":"..."
}
```

---

# STOP HERE

**Don't create the connector yet.**

---

## Because...

The **Confluent Kafka Connect image DOES NOT include the Elasticsearch Sink Connector**.

We must install it first.

There are two ways.

### Option 1 (Recommended)

Build our own Kafka Connect image.

```dockerfile
FROM confluentinc/cp-kafka-connect:8.0.0

RUN confluent-hub install --no-prompt \
    confluentinc/kafka-connect-elasticsearch:latest
```

This downloads the connector during image build.

---

### Option 2

Install manually inside the running container.

Not recommended because it disappears when the container is recreated.

---

# I recommend Option 1

We'll have:

```
docker-compose.yml

Dockerfile

plugins/

wikimedia-opensearch-sink.json
```

This is exactly how production teams package Kafka Connect.

---

## I suggest we do it properly.

In the **next message**, I'll give you:

- ✅ `Dockerfile`
    
- ✅ Updated `docker-compose.yml`
    
- ✅ Connector JSON
    
- ✅ `curl` command to register it
    
- ✅ Verify documents appear in OpenSearch
    

After that, **you can completely delete your consumer application** because Kafka Connect will consume from Kafka and write to OpenSearch automatically. This will demonstrate one of the biggest advantages of Kafka Connect: eliminating custom consumer code for standard data integration tasks.