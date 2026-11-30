---
notion_page_id: 3f5db6aa-17a8-81fd-b9dd-facf5346ca7d
---
- Master Microservices architecture with Spring boot and Spring cloud stack
    
- Develop Event-driven microservices with Apache Kafka
    
- Understand Containerization of microservices with Docker and Docker compose
    
- Learn Basics of Kafka brokers, topics, partitions, producers, consumers, admin client, avro messaging, zookeper and schema registry
    
- Learn Basics of Elasticsearch, index api and query api
    
- Implement Kafka based messaging applications with Spring Kafka
    
- Understand Elasticsearch indexing and queries with Spring Data Elasticsearch
    
- Implement CQRS pattern with Kafka and Elasticsearch
    
- Implement Externalize configuration pattern with Spring Cloud Config
    
- Develop Rest API
    
- Implement Api versioning for versioning of Rest APIs
    
- Implement Spring Data JPA with PostgreSQL
    
- Understand Service Registration and Discovery with Netflix Eureka and Spring cloud
    
- Implement Client side load balancing with Spring Cloud Load Balancer
    
- Understand Api Gateway pattern with Spring Cloud Gateway
    
- Implement Circuit Breaker pattern with Spring Cloud Gateway and Resilience4j
    
- Implement Rate Limiting with Spring Cloud Gateway and Redis
    
- Understand Authentication and Authorization with Spring Security Oauth 2.0 and OpenID connect protocols with Keycloak using JWT
    
- Implement Monitoring of microservices with Spring Boot Actuator, Micrometer, Prometheus and Grafana
    
- Understand Log aggregation patterns and visualization with ELK stack - Elasticsearch, Logstash and Kibana
    
- Understand using Hateoas in Rest APIs with Spring Hateoas
    
- Implement Open Api v3 for Restful API documentation with Swagger v3
    
- Use Thymeleaf and Bootstrap for a basic front-end
    
- Understand Reactive development and asynchronous flow by querying Elasticsearch reactively with Reactive Spring, WebFlux, WebClient and Reactive Thymeleaf
    
- Learn Distributed tracing with Slf4J MDC, Spring Cloud Sleuth and Zipkin
    
- Understand Database per Service pattern
    
- Understand using Kafka streams with state store
    
- Learn streaming tweets from Twitter using Twitter4J
    
- Learn to create tweet content using Gen AI and Spring AI
-
20 sections • 121 lectures • 16h 12m total length

- [NEW] Introduction to microservices architecture14:04
    
- [NEW] Implementation details for each microservice12:23
    
- [NEW] Project overview & Introduction to Event-driven architecture9:35
    
- Microservices description
    
- Understanding microservices
    

- [NEW] Setting up the environment6:29
    
- Code Repository0:13
    

- [NEW] Generative AI with Spring AI3:20
    
- [NEW] Generative AI and Large Language Models (LLM)3:21
    
- [NEW] Choosing a Model in LLM1:19
    
- [NEW] Prompt Engineering: Techniques for optimizing interactions with LLMs20:46
    
- [NEW] Spring AI: Integrating AI with Spring Boot for Seamless Development2:42
    

- [NEW] Introduction to Spring boot5:29
    
- [NEW] Creating the base Spring boot project12:58
    
- spring-boot-maven-plugin usage
    
- [NEW] The very first microservice - PART-1 - AI Generated Tweet To Kafka Service14:59
    
- [NEW] The very first microservice - PART-2 - AI Generated Tweet To Kafka Service9:29
    
- Log levels
    
- Favoring constructor injection
    
- [NEW] Getting API Keys for Open AI, Google Vertex AI and DeepSeek10:59
    
- [NEW] Creating Skeleton Service: The command component in CQRS & Event sourcing21:11
    
- Spring bean annotations
    
- [NEW] Generate Tweet data using Open AI API using direct Http request - PART-113:24
    
- [NEW] Generate Tweet data using Open AI API using direct Http request - PART-212:42
    
- [NEW] Generate Tweet data using Open AI Java SDK10:01
    
- [NEW] Generate Tweet data using Google Vertex AI10:53
    
- [NEW] Generate Tweet data using Spring AI and Open AI16:21
    
- [NEW] Generate Tweet data using Spring AI and DeepSeek6:30
    
- [NEW] Generate Tweet data using Spring AI, Ollama and DeepSeek locally7:21
    
- Understanding how to use Gen AI and Spring AI to create text content
    
- [OLD] Introduction to Spring boot4:28
    
- [OLD] Creating the base Spring boot project10:40
    
- [OLD] The very first microservice15:54
    
- [OLD] Streaming tweets with Twitter4j: The command part in CQRS & Event sourcing14:50
    
- [OLD] Streaming tweets with Twitter Api V218:14
    
- [OLD] Adding mock twitter stream as an alternative15:59
    

- Introducing Apache Kafka:Event sourcing, topics, partitions, producer & consumer15:49
    
- Kafka consumers
    
- Adding common config module6:22
    
- Running Apache Kafka cluster with docker: Kafka, Zookeeper and Schema Registry9:43
    
- Creating kafka-model module3:05
    
- Creating kafka-admin module - Part 1: Configuration and dependencies10:39
    
- Creating kafka-admin module - Part 2: Creating Kafka topics programmatically13:56
    
- Creating kafka-producer module: Configuration of Kafka producer5:43
    
- Kafka producer configuration
    
- Creating kafka-producer module: Produce events to store in Kafka event store7:02
    
- Kafka producer implementation
    
- Integrate Kafka modules with Microservice: Use Kafka as event store for service8:53
    
- Containerization of microservice with docker image: Run all with docker compose7:55
    
- Understanding Kafka Architecture and Kafka Producers
    

- Creating Config Server Repository3:00
    
- Creating Spring Cloud Config Server as a Microservice6:55
    
- Enable Config Server
    
- Using a common logback file for all microservices3:40
    
- Changing twitter-to-kafka-service to work with config server3:53
    
- Using remote GitHub repository5:29
    
- Adding security to config server and encrypt passwords2:30
    
- Using Jasypt to encrypt sensitive data8:04
    
- Using JCE to encrypt sensitive data6:11
    
- JCE vs Jasypt9:10
    
- JCE and PBKDF2
    
- Containerization of config server by creating the docker image9:27
    
- Understanding externalizing configuration with spring cloud config server
    

- Introduction to Kafka Consumer: Reading data events from Kafka using messaging5:40
    
- Adding kafka-consumer module10:02
    
- Kafka consumer properties
    
- Kafka consumer properties
    
- Creating the microservice: kafka-to-elastic-service7:50
    
- Adding initialization check1:57
    
- Introducing Elasticsearch2:54
    
- Running elastic search with docker5:33
    
- Creating elastic-model module5:04
    
- Elasticsearch Field annotation
    
- Creating elastic-config module3:08
    
- Creating elastic-index-client module5:55
    
- Using Elasticsearch repositories for indexing6:15
    
- ElasticsearchOperations vs ElasticsearchRepository
    
- Integrating elastic modules with microservice7:48
    
- Containerization of microservice with docker image: Run all with docker compose6:18
    
- Understanding separation of read and write parts with events
    

- Introduction to Elastic Query Api10:18
    
- Elasticsearch query types
    
- Creating elastic-query-client module12:04
    
- Using spring data elasticsearch repository for querying7:50
    
- Elasticsearch client
    
- Elastic query microservice: The query component in CQRS & Event sourcing6:17
    
- Creating web controller18:52
    
- Creating business layer to return elastic data in controller6:22
    
- Creating validation and controller advice7:06
    
- Introduction to Hateoas (Hypermedia as the Engine of Application State)2:24
    
- Adding Hateoas capability to Rest API with Spring Hateoas5:53
    
- Introduction to Api versioning of Rest API6:07
    
- Api versioning
    
- Implementing Api versioning for elastic query service Rest API8:57
    
- Enabling Open Api v3 for documentation of RESTful API with Swagger v38:04
    
- Containerization of microservice by creating the docker image2:07
    

- Introduction to Web clients1:28
    
- Starting to implement elastic-query-web-client6:20
    
- Creating Thymeleaf templates with Bootstrap4:50
    
- Creating Rest API controller8:30
    
- Controller with thymeleaf
    
- Creating configurations for web client and security7:19
    
- Creating Webclient implementation9:08
    
- Adding client side load balancer with Spring Cloud Load Balancer9:02
    
- Client Side Load Balancer
    
- Containerization of microservice by creating the docker image2:23
    

- Creating common service and web client modules to re-use them with DRY principle6:24
    
- Creating reactive elastic query service: Reactive Spring and Flux reactive type12:32
    
- Reactive Rest API controller method
    
- Creating reactive elastic web client: Reactive Spring, WebFlux and WebClient9:35
    

- Introduction to Oauth and Keycloak authorization server7:22
    
- Oauth 2.0 protocol flows
    
- Run and configure Keycloak authorization server with OIDC for authentication11:26
    
- Understanding Spring security with Spring Security OAuth 2.0 resource server2:36
    
- Configuring query service with Spring security Oauth 2.0, OpenId Connect and JWT12:39
    
- Adding user permissions with Spring security by reading from database14:15
    
- Configuring web client security with Spring boot security Oauth2, OIDC and JWT8:01
    
- Implementing SSO with Keycloak7:42
    

- Introduction to Kafka streams1:49
    
- Kafka streams microservice base project4:31
    
- Completing the Kafka streams microservice9:02
    
- Kafka streams
    
- Creating an endpoint for Kafka state store3:22
    
- Calling the Kafka State Store from Query Service10:20
    

- Analytics microservice configuration with Spring Boot Data JPA and PostgreSQL4:01
    
- Completing the Analytics microservice with Spring Data JPA and PostgreSQL6:01
    
- Creating an Rest API endpoint for analytics data1:52
    
- Calling the analytics Rest API from query service4:44
    
- Inserting data in batches
    

- Introduction to service registry and service discovery with Spring Eureka1:27
    
- Integrating Spring eureka discovery service with microservices6:31
    
- Service registration and discovery
    

- Introduction to Api Gateway: Resilience4J Circuit Breaker and Redis Rate Limiter5:13
    
- Implementing Api Gateway with Springcloud gateway, Redis and Resilience4J8:52
    
- Integrate Spring Cloud Api Gateway Circuit Breaker & Rate limiting with services6:21
    
- Understanding Api Gateway
    

- Configure microservices with Spring boot actuator, Prometheues and Micrometer1:46
    
- Adding monitoring and creating dashboards with Grafana4:59
    
- Understanding monitoring microservices
    

- Configuring microservices to work with Logstash4:57
    
- Adding Logstash and Kibana into application: Complete ELK stack2:50
    
- Making gateway and config server high available and improve log file naming3:21
    

- Introducing Spring Cloud Sleuth and Zipkin4:29
    
- Integrating Spring Cloud Sleuth and Zipkin11:29
    
- Understanding Spring Cloud Sleuth and Zipkin
    

- Update to spring boot 2.5.015:50
    
- Update to spring boot 2.5.3 & Update other dependencies and docker images20:31
    
- Update to spring boot 2.5.67:11
    
- Update to spring boot 2.6.39:27
    
- Update to spring boot 2.7.010:55
    
- Update to spring boot 2.7.57:19
    
- Update to spring boot 3.1.226:56