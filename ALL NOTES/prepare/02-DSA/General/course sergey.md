---
notion_page_id: 3f5db6aa-17a8-8154-aee7-d5db8c37ddca
---
- Apache Kafka for Microservices
    
- Create Event-Driven Microservices
    
- Work with Kafka CLI
    
- Work with Kafka Consumers in Java
    
- Run Multiple Kafka Servers in a cluster
    
- Work with Kafka Producers in Java
    
- Handle and recover from errors
    
- Perform Integration Testing of Kafka Producer and Consumer
    
- Implement Saga design pattern
    
- Configure Kafka Producer to be Idempotent
    
- Learn to work with Transactions in Apache Kafka
    
- Configure Kafka Consumer to be Idempotent
23 sections • 202 lectures • 14h 15m total length

- Introduction2:37
    
- Welcome from the Instructor1:16
    
- What is Microservice?2:55
    
- Microservice vs Monolithic application3:20
    
- Microservices Communication6:04
    
- Would you like an interview question? Topic: What is a Microservice?
    
- Event-Driven Architecture with Apache Kafka5:04
    
- Apache Kafka for Microservices7:47
    
- Apache Kafka for Microservices Quiz
    
- Messages and Events in Apache Kafka5:23
    
- Kafka Topic and Partitions6:14
    
- Ordering of Events in Apache Kafka5:37
    
- Quiz: Kafka Topics, Partitions and Messages
    
- Interview and overall review of the basics of Apache Kafka
    
- Java Development Environment & IntelliJ IDEA Ultimate Edition Licence0:31
    

- What is Apache Kafka broker?2:31
    
- Apache Kafka broker: Leader and Follower roles. Leadership balance.4:45
    
- Quiz: Kafka Broker
    
- Download Apache Kafka(MacOS)4:24
    
- Run Apache Kafka on Windows or in Docker0:12
    
- Start single Apache Kafka broker with KRaft6:20
    
- Multiple Kafka broker: Configuration Files11:42
    
- Multiple Kafka broker: Storage folders3:20
    
- Starting multiple Kafka broker with KRaft2:33
    
- Stopping Apache Kafka brokers3:59
    
- Would you like an interview question? Topic: Kafka Brokers
    

- Introduction to Kafka Topic CLI1:30
    
- Creating a new Kafka topic7:47
    
- List and describe Kafka topics3:04
    
- Deleting Kafka Topic2:01
    
- Apache Kafka Topic: Summary PDF document.0:06
    

- Introduction to Kafka Producer CLI1:21
    
- Producing Kafka Message without a Key4:29
    
- Sending Kafka Message as a Key:Value Pair2:52
    
- Apache Kafka CLI: Producer. Summary PDF document0:06
    

- Introduction to Kafka Consumer CLI1:16
    
- Consuming messages from Kafka topic from the beginning5:07
    
- Consuming new Kafka messages only2:00
    
- Consuming Key:Value pair messages from Kafka topic6:12
    
- Consuming Kafka messages in order5:43
    
- Apache Kafka CLI: Consumer. Summary PDF document0:06
    

- Source code0:04
    
- Introduction to Kafka Producer2:44
    
- Kafka Producer - Introduction to synchronous communication style4:13
    
- Kafka Producer - A use case for asynchronous communication style2:46
    
- Quiz: Kafka Producer.
    
- Creating a new Spring Boot project7:00
    
- Kafka Producer configuration properties6:48
    
- Creating Kafka Topic5:07
    
- Run Microservice to create a new Kafka topic3:08
    
- Creating Rest Controller5:24
    
- Creating a Service class4:38
    
- Creating an Event class4:00
    
- Kafka Producer: Send Message Asynchronously10:09
    
- Kafka Asynchronous Send. Trying how it works.5:40
    
- Kafka Producer: Send Message Synchronously4:50
    
- Kafka Producer: Handle Exception in Rest Controller5:16
    
- Kafka Producer: Logging Record Metadata Information2:22
    
- Kafka Synchronous Send. Trying how it works.2:45
    

- Source code0:04
    
- Kafka Producer Acknowledgement: Introduction6:12
    
- Kafka Producer Retries: Introduction8:17
    
- Configure Producer Acknowledgments in Spring Boot Microservice2:04
    
- The min.insync.replicas configuration5:40
    
- Trying how the min.insync.replicas works5:52
    
- Kafka Producer Retries1:47
    
- Trying how Kafka Producer Retries work3:52
    
- Kafka Producer Delivery & Request Timeout3:55
    
- Trying how Kafka Producer Delivery & Request Timeout works3:07
    
- Quiz: Kafka Producer Acknowledgements and Retries
    
- Kafka Producer Spring Bean Configuration8:24
    

- Source code0:04
    
- Introduction to Idempotent Kafka Producer5:51
    
- Enable Kafka Producer Idempotence in application.properties4:00
    
- Enable Kafka Producer Idempotence in Spring Bean7:59
    

- Source code0:04
    
- Introduction to Kafka Consumer4:00
    
- Creating a new Spring Boot project4:50
    
- Kafka Consumer Configuration Properties6:44
    
- Kafka Consumer with @KafkaEventListener and @KafkaHandler annotations4:44
    
- Creating the "core" module3:39
    
- Adding "core" project as a dependency4:46
    
- @KafkaHandler: Trying how it works2:30
    
- Kafka Consumer Spring Bean Configuration10:18
    
- Kafka Listener Container Factory2:37
    
- Trying if Kafka Consumer Bean Configuration works1:59
    
- Quiz: Apache Kafka Consumer.
    

- Source code0:04
    
- Introduction to Error Handling in Kafka Consumer2:09
    
- Causing the deserialization problem3:22
    
- Kafka Consumer ErrorHandlingDeserializer3:16
    
- Trying how ErrorHandlingDeserializer works3:26
    

- Source code0:04
    
- Introduction to Dead Letter Topic(DLT) in Kafka3:21
    
- Handle errors: The DefaultErrorHandler and DeadLetterPublishingRecoverer classes3:53
    
- Create and Configure KafkaTemplate object6:08
    
- Dead Letter Topic in Kafka: Trying how it works5:01
    
- Quiz: Dead Letter Topic in Kafka
    

- Source code0:04
    
- Introduction to Exception handling in Kafka consumer and retries2:47
    
- Creating retryable and not retryable exceptions in Kafka2:47
    
- Configure DefaultErrorHandler with a list of not retryable exceptions2:45
    
- Trying how not retryable exception works6:24
    
- Register RetryableException and define wait time interval2:27
    
- Throwing a RetryableException7:49
    
- Overview of a destination Microservice3:15
    
- Trying how retry works8:13
    

- Source code0:04
    
- Introduction to Kafka Consumer Groups3:01
    
- Rebalancing and Partition Assignment in Apache Kafka4:45
    
- Assigning Microservice to a consumer group in Kafka4:23
    
- Starting up more Microservices4:26
    
- Trying how partitions assignment works in Kafka5:00
    
- Multiple consumers consuming messages from Kafka topic4:22
    
- Quiz. Apache Kafka Consumer Groups
    

- Idempotent Consumer - Introduction9:44
    
- Include a unique id into message header4:26
    
- Reading a unique id from message header4:07
    
- Adding database-related dependencies3:34
    
- Configure database connection details2:43
    
- Creating JPA Entity6:16
    
- Create JPA Repository2:40
    
- Storing a unique message id in a database table6:06
    
- Check if Kafka message was processed earlier3:56
    
- Trying how it works11:42
    

- Introduction to Transactions in Apache Kafka6:40
    
- Demo Microservices and source code3:24
    
- Enable Kafka Transactions in application.properties5:24
    
- Enable Kafka Transactions in the @Bean method5:31
    
- Apache Kafka and @Transactional annotation4:45
    
- Rollback transaction for specific exception4:02
    
- Reading committed messages in Kafka Consumer5:05
    
- Excersize: Configure Consumer Microservice to read "committed" messages only0:08
    
- Trying how Kafka Transactions work12:25
    
- Apache Kafka local transactions with KafkaTemplate5:11
    

- Kafka & Database transactions - Introduction6:39
    
- Introduction to demo projects & Source Code2:40
    
- Creating Jpa Transaction Manager5:19
    
- Synchronized Transaction: Saving to database4:04
    
- Enable logging for Kafka and Jpa Transaction Managers3:00
    
- Trying how synchronized transactions work10:59
    

- Overview of the System Under Test3:04
    
- Test class annotations8:55
    
- Creating an empty test method3:02
    
- Different ways to execute test methods7:14
    
- Test method structure. Arrange, Act and Assert.1:00
    
- Implementing the Arrange and Act sections2:36
    
- Kafka Consumer Configuration in a Test Class8:49
    
- The setUp() and tearDown() methods5:59
    
- The Assert section4:30
    
- Verify Kafka Producer Configuration Properties - Introduction2:18
    
- Test Method for Idempotent Kafka Producer1:35
    

- Overview of the Method Under Test2:22
    
- Creating a new test class3:32
    
- The 'Arrange' section2:54
    
- Mocking objects9:20
    
- The 'Act' and 'Assert' sections7:39
    
- Testing Kafka Consumer - Trying how it works3:26
    

- Choreography-Based Saga5:51
    
- Orchestration-Based Saga4:28
    
- Saga design pattern - Quiz
    
- IntelliJ IDEA Ultimate edition licence0:29
    
- Reserve Product in Stock - Introduction1:43
    
- Source Code(Saga) + Base project overview5:46
    
- Publish OrderCreatedEvent11:18
    
- Publish OrderCreatedEvent - Trying how it works8:13
    
- Handle OrderCreatedEvent2:08
    
- Send ReserveProductCommand7:43
    
- Save order status to a History database table2:49
    
- Trying how it works5:25
    
- Handle ReserveProductCommand2:02
    
- Reserve Product in Stock - business logic3:16
    
- Publish the ProductReservedEvent6:40
    
- Publish ProductReservationFailedEvent3:07
    
- Trying how it works4:55
    
- Handle the ProductReservedEvent6:54
    
- Handle the ProcessPaymentCommand2:22
    
- Handle Process Payment Command - Business Logic4:59
    
- Publish Payment Processed and Payment Failed events8:32
    
- Handle PaymentProcessedEvent6:32
    
- Handle the ApproveOrderCommand6:23
    
- Handle the OrderApprovedEvent2:07
    
- Saga Happy Path. Trying how it works.4:01
    

- Introduction to Compensating Transactions in Saga4:51
    
- Source code(Saga compensating transactions) & Important note0:36
    
- Handle PaymentFailedEvent1:50
    
- Publish CancelProductReservationCommand2:35
    
- Handle CancelProductReservationCommand2:10
    
- Publish ProductReservationCancelledEvent2:26
    
- Handle ProductReservationCancelledEvent3:46
    
- Handle the RejectOrderCommand3:04
    
- Saga Compensating Transactions - Trying how it works7:54
    

- Introduction to Running Apache Kafka in a Docker Container0:15
    
- Download and Install Docker4:09
    
- Important note about the Docker image0:56
    
- Kafka Docker Compose: Initial Configuration5:38
    
- Apache Kafka KRaft Configuration6:01
    
- Apache Kafka Listeners Configuration8:47
    
- Kafka Docker Constainer: Volumes3:37
    
- Docker Compose and Environment File for Apache Kafka2:09
    
- Starting Single Kafka Server in Docker Container2:42
    
- Execute Apache Kafka CLI Scripts within Docker Container6:24
    
- Execute Apache Kafka CLI Commands in Docker from the Host Machine2:30
    
- Execute Apache Kafka CLI Commands on the Host Machine5:07
    
- Multiple Kafka Brokers in a Docker Compose File5:01
    
- Running multiple Kafka servers in Docker containers - Trying how it works4:23
    

- Install Apache Kafka on Windows. Article.0:29
    

- Introduction0:32
    
- Introduction to Kafka Connect4:01
    
- When and Why to use Kafka Connect?3:19
    
- Kafka Connect Core Components: Workers, Connectors, and Tasks4:25
    
- Kafka Connect Key Components: Transforms, Converters2:57
    
- Let's connect0:10