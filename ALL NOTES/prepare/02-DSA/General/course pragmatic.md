---
notion_page_id: 3f5db6aa-17a8-81eb-bb11-c5bab8072e66
---
- Apache Kafka and its Internals
    
- Build Enterprise Standard Kafka Client Applications using Spring Boot
    
- Writing Unit Tests using JUnit
    
- Writing Integration tests using JUnit and Embedded Kafka
    
- Build End to End application using Kafka Producer/Consumer and Spring Boot
  19 sections • 82 lectures • 8h 9m total length

- Course Introduction & Objectives2:02
    
- Pre-Requesities1:19
    

- Course Slides0:01
    

- Introduction to Kafka6:40
    
- Kafka Terminologies and Client APIs2:45
    

- Kafka Topics and Partitions - Theory5:00
    
- SetUp a Zookeeper/Kafka Broker in Local5:37
    
- Create Topic, Produce and Consume Messages using the CLI4:49
    
- Produce and Consume Messages with Key6:44
    
- Consumer Offsets4:14
    
- Consumer Groups10:12
    
- Commit Log and Retention Policy7:27
    
- Kafka as a Distributed Streaming System4:15
    
- Setting up a Kafka Cluster in Local with 3 Kafka Brokers6:37
    
- How Kafka Cluster distributes the Client Requests ? - Leader/Follower5:48
    
- How Kafka handles Data Loss ? - Replication and In-Sync-Replica(ISR)9:32
    
- Configuring min.insync.replicas5:22
    

- Overview of the application - Library Inventory2:53
    

- Source Code0:03
    

- Setting up the Base project for Library Event Kafka producer5:14
    
- Build the Library Event Domain5:59
    
- Create the POST endpoint "/libraryevent"5:49
    
- Introduction to Spring KafkaTemplate to Produce Messages6:57
    
- Configure KafkaTemplate using SpringBoot Profiles - application.yml6:57
    
- How Kafka SpringBoot AutoConfiguration Works? - Kafka Producer4:54
    
- AutoCreate TOPIC using KafkaAdmin7:10
    
- Build LibraryEvents Producer using KafkaTemplate - Approach1- Part19:34
    
- Build LibraryEvents Producer using KafkaTemplate - Approach1- Part25:11
    
- LibraryEvents Producer API - Behind the Scenes6:00
    
- Build LibraryEvents Producer using KafkaTemplate - Approach 25:05
    
- Build LibraryEvents Producer using KafkaTemplate - Approach33:48
    
- Sending KafkaRecord With Headers using KafkaTemplate3:27
    

- Introduction to Automates Tests2:07
    
- Integration Test for POST endpoint - "/v1/libraryevent" - Part 13:44
    
- Integration Test for POST endpoint - "/v1/libraryevent" - Part 28:53
    
- Embedded Kafka - Introduction , Configure and Integrate in JUnit6:12
    
- Integrate Kafka Consumer in JUnit and Consume the record9:06
    

- Introduction to Unit Testing1:32
    
- Unit Test POST "/libraryevent" endpoint using MockMVC9:44
    
- Adding Validations to the LibraryEvent Payload4:58
    
- Custom ErrorMessages using ControllerAdvice - Handling 4xx ClientErrors6:24
    

- Create the PUT endpoint - "/libraryEvent"6:24
    

- Kafka Producer - Important Configurations2:44
    
- Override the retry and retry.backoff.ms - Hands On2:37
    

- Set Up the Library Events Consumer Base project4:30
    
- Introducing Spring Kafka Consumer4:23
    
- Configure Kafka Consumer using SpringBoot Profiles - application.yml4:55
    
- Build Kafka Consumer using @KafkaListener Annotation7:35
    
- How Spring Boot AutoConfiguration Works ? - Kafka Consumer6:41
    

- Consumer Groups and Rebalance- Hands On5:57
    
- Default Consumer Offset Management in Spring Kafka - Hands On4:39
    
- Manual Consumer Offset Management - Hands On7:24
    
- Concurrent Consumers - Hands On2:57
    

- Configuring the H2 In-Memory DB4:57
    
- Create LibraryEvent and Book Entity8:56
    
- Build Service Layer to process LibraryEvent - ADD Event Type11:53
    
- Build Service Layer to process LibraryEvent - MODIFY Event Type7:28
    

- Configure Embedded Kafka for Integration Tests8:06
    
- Write the Integration test for posting a "NEW" LibraryEvent9:53
    
- Write the Integration test for posting a "UPDATE" LibraryEvent7:36
    
- Write the Integration test for posting an invalid UPDATE LibraryEvent3:54
    
- Integration Tests for Real Databases using TestContainers2:21
    

- Custom Error Handler and Custom Retry in Kafka Consumer4:54
    
- Add a RetryListener to monitor each Retry attempt3:59
    
- Retry SpecificExceptions using Custom RetryPolicy7:24
    
- Retry failed Records with ExponentialBackOff3:59
    
- Recovery in Kafka Consumer4:45
    
- Recovery : Publish the message to the Retry Topic10:41
    
- Build the RetryTopic Listener to reprocess the Message10:13
    
- Refactor the LibraryEventsConsumer Integration test7:29
    
- Recovery : Publish the message to the DeadLetter Topic8:56
    
- Recovery : Save the failed message to the DB15:18
    
- Recovery : Spring Scheduler to recover the failed message12:27
    

- Error Handling in Kafka Producer2:00
    
- Retry in Kafka Producer - Broker Not Available5:44
    
- Retry in Kafka Producer - Min.in.sync.replicas7:26
    
- Retain/Recover Failed Records in Kafka Producer2:24
    

- Why Kafka Security & How SSL works?8:11
    
- How Enterprises add/manage SSL Certificate ?3:10
    
- Set Up SSL Kafka Security in Local13:45
    

- Configuring Library Events Producer to access SSL secured Cluster7:23
    
- Configuring Library Events Consumer to access SSL secured Cluster3:27