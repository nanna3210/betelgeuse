---
notion_page_id: 3f5db6aa-17a8-8175-9cdc-ef894fdbaa2f
---

Perfect. Now let's build the **consumer**. We'll keep it in the **same Spring Boot application** for now.

---

# Step 1 - Add Consumer Properties

Add these to your `application.properties`.

```properties
#########################
# Kafka Consumer
#########################

spring.kafka.consumer.bootstrap-servers=localhost:9092
spring.kafka.consumer.group-id=wikimedia-group
spring.kafka.consumer.auto-offset-reset=earliest

spring.kafka.consumer.key-deserializer=org.apache.kafka.common.serialization.StringDeserializer
spring.kafka.consumer.value-deserializer=org.apache.kafka.common.serialization.StringDeserializer
```

---

# Step 2 - Create `KafkaConsumerConfig`

Create a new class.

```java
package com.nanna.kafDemo.config;

import org.apache.kafka.clients.consumer.ConsumerConfig;
import org.apache.kafka.common.serialization.StringDeserializer;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.kafka.config.ConcurrentKafkaListenerContainerFactory;
import org.springframework.kafka.core.ConsumerFactory;
import org.springframework.kafka.core.DefaultKafkaConsumerFactory;

import java.util.HashMap;
import java.util.Map;

@Configuration
public class KafkaConsumerConfig {

    @Value("${spring.kafka.consumer.bootstrap-servers}")
    private String bootstrapServers;

    @Value("${spring.kafka.consumer.group-id}")
    private String groupId;

    @Value("${spring.kafka.consumer.auto-offset-reset}")
    private String autoOffsetReset;

    @Bean
    ConsumerFactory<String, String> consumerFactory() {

        Map<String, Object> config = new HashMap<>();

        config.put(
                ConsumerConfig.BOOTSTRAP_SERVERS_CONFIG,
                bootstrapServers);

        config.put(
                ConsumerConfig.GROUP_ID_CONFIG,
                groupId);

        config.put(
                ConsumerConfig.AUTO_OFFSET_RESET_CONFIG,
                autoOffsetReset);

        config.put(
                ConsumerConfig.KEY_DESERIALIZER_CLASS_CONFIG,
                StringDeserializer.class);

        config.put(
                ConsumerConfig.VALUE_DESERIALIZER_CLASS_CONFIG,
                StringDeserializer.class);

        return new DefaultKafkaConsumerFactory<>(config);
    }

    @Bean
    ConcurrentKafkaListenerContainerFactory<String, String>
    kafkaListenerContainerFactory(
            ConsumerFactory<String, String> consumerFactory) {

        ConcurrentKafkaListenerContainerFactory<String, String> factory =
                new ConcurrentKafkaListenerContainerFactory<>();

        factory.setConsumerFactory(consumerFactory);

        return factory;
    }
}
```

---

# Step 3 - Create Consumer

```java
package com.nanna.kafDemo.consumer;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Service;

@Service
public class WikimediaConsumer {

    private static final Logger LOGGER =
            LoggerFactory.getLogger(WikimediaConsumer.class);

    @KafkaListener(
            topics = "wikimedia-stream-topic",
            groupId = "wikimedia-group"
    )
    public void consume(String message) {

        LOGGER.info("Received Message");

        LOGGER.info(message);

    }

}
```

---

# Step 4 - Enable Kafka

In your main application class:

```java
@SpringBootApplication
@EnableKafka
public class KafkaDemoApplication {

    public static void main(String[] args) {
        SpringApplication.run(KafkaDemoApplication.class, args);
    }

}
```

---

# Step 5 - Test

1. Start the application.
    
2. Call
    

```
GET http://localhost:8317/wikimedia/start
```

3. Watch the console.
    

You should see something like

```
Received Message

{"$schema":"/mediawiki/recentchange/1.0.0",...}
```

continuously.

---

# If it doesn't work...

Tell me:

- Does the application start?
    
- Any exception?
    
- Does `wikimedia-stream-topic` have messages?
    
- Does `@KafkaListener` print anything?
    

---

# One thing I expect will happen

Your consumer will start consuming **all the old messages** because of

```properties
spring.kafka.consumer.auto-offset-reset=earliest
```

That's intentional for learning.

Once we verify everything works, we'll change it to

```properties
spring.kafka.consumer.auto-offset-reset=latest
```

so it consumes only **new** messages.

---

## One request before you run it

**Do not copy-paste blindly.**

Create the classes exactly as above, run the application, and if you get even a single error, paste the **entire stack trace**. We'll fix it together before moving to JSON deserialization and consuming `ProductCreatedEvent`s.

Awesome! Now we connect your **consumer application** to OpenSearch using **Spring Data OpenSearch**.

---

# Step 1 - Add Dependency

## If you're using Maven

Add this dependency.

```xml
<dependency>
    <groupId>org.opensearch.client</groupId>
    <artifactId>spring-data-opensearch-starter</artifactId>
    <version>1.8.1</version>
</dependency>
```

> **First tell me your Spring Boot version.**
> 
> Is it **Spring Boot 3.5.x** or **4.0.x**?
> 
> I want to give you the correct compatible version because Spring Data OpenSearch versions must match your Spring Boot version.

---

# Step 2 - application.properties

Add

```properties
#############################
# OpenSearch
#############################

spring.opensearch.uris=http://localhost:9200
```

---

# Step 3 - Create Document

Create

```
document
    WikimediaData.java
```

```java
package com.nanna.consumer.document;

import org.springframework.data.annotation.Id;
import org.springframework.data.opensearch.annotations.Document;

@Document(indexName = "wikimedia")
public class WikimediaData {

    @Id
    private String id;

    private String data;

    public WikimediaData() {
    }

    public WikimediaData(String data) {
        this.data = data;
    }

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getData() {
        return data;
    }

    public void setData(String data) {
        this.data = data;
    }
}
```

---

# Step 4 - Repository

```
repository
    WikimediaRepository.java
```

```java
package com.nanna.consumer.repository;

import com.nanna.consumer.document.WikimediaData;
import org.springframework.data.opensearch.repository.OpenSearchRepository;

public interface WikimediaRepository
        extends OpenSearchRepository<WikimediaData, String> {
}
```

---

# Step 5 - Service

```
service
    WikimediaSearchService.java
```

```java
package com.nanna.consumer.service;

import com.nanna.consumer.document.WikimediaData;
import com.nanna.consumer.repository.WikimediaRepository;
import org.springframework.stereotype.Service;

@Service
public class WikimediaSearchService {

    private final WikimediaRepository repository;

    public WikimediaSearchService(WikimediaRepository repository) {
        this.repository = repository;
    }

    public void save(String message) {

        WikimediaData data = new WikimediaData();

        data.setData(message);

        repository.save(data);
    }
}
```

---

# Step 6 - Modify Kafka Listener

Your listener becomes

```java
@Service
public class WikimediaConsumer {

    private final WikimediaSearchService searchService;

    public WikimediaConsumer(
            WikimediaSearchService searchService) {

        this.searchService = searchService;
    }

    @KafkaListener(
            topics = "wikimedia-stream-topic",
            groupId = "wikimedia-group"
    )
    public void consume(String message) {

        System.out.println("Received");

        searchService.save(message);

    }

}
```

---

# Step 7 - Run

1. Start OpenSearch.
    
2. Start Producer.
    
3. Start Consumer.
    
4. Call
    

```
GET /wikimedia/start
```

---

# Step 8 - Verify

Open

```
http://localhost:5601
```

Go to

```
Dev Tools
```

Run

```http
GET wikimedia/_search
```

Expected

```json
{
  "hits": {
    "hits": [
      {
        "_source": {
          "data": "{...wikimedia json...}"
        }
      }
    ]
}
```

---

# ⚠️ Before you write any code

### I need one thing from you.

**Tell me your Spring Boot version.**

Open your `pom.xml` and paste only this part:

```xml
<parent>
...
</parent>
```

or if you're using Gradle:

```gradle
plugins {
    id 'org.springframework.boot' version '...'
}
```

The `spring-data-opensearch-starter` version must match your Spring Boot version. If we use the wrong version, you'll get dependency conflicts. Once you tell me the Spring Boot version, I'll give you the exact dependency version to use.