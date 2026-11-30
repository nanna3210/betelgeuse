---
notion_page_id: 3f5db6aa-17a8-81fd-b291-c8ff558bdf38
---
- Master Apache Kafka fundamentals: topics, partitions, offsets, and consumer groups
    
- Build event-driven microservices with Spring Boot and Spring Cloud Stream
    
- Develop Kafka producers, consumers, and processors using real-world patterns
    
- Scale applications with consumer groups, partitioning, and rebalancing
    
- Implement message ordering, keys, and offset management correctly
    
- Apply parallel and batch processing for high-throughput systems
    
- Design content-based and dynamic event routing
    
- Handle failures with retries, DLQ (Dead Letter Queue), and error strategies
    
- Implement Kafka transactions and exactly-once processing concepts
    
- Configure and run a multi-broker Kafka cluster with Docker
    
- Secure Kafka with SASL and SSL authentication
    
- Write integration tests using Testcontainers and TestBinder
    
- Build a complete production-style event-driven system (Netflux project)
19 sections • 190 lectures • 13h 26m total length

- The Need For Event-Driven Architecture12:11
    

- Kafka Docker Images2:28
    
- *** Resources ***0:13
    
- Launching the Kafka Container1:50
    
- Exploring Kafka CLI Tools & Properties3:47
    

- Kafka Core Concepts5:02
    
- Cluster Overview: Node Roles8:50
    
- Cluster Mechanics: Leader & Follower5:32
    
- Bootstrap Server3:38
    
- Demo: Kafka Topics5:13
    
- Demo: Console Producer2:40
    
- Demo: Console Consumer3:55
    
- Console Producer Timeout Configuration4:23
    
- Tuning Producer: linger.ms vs batch.size3:36
    
- Tuning Consumer: max.poll.records3:35
    
- Message Serialization & Deserialization2:43
    
- Log Retention Policies1:29
    
- Offset Fundamentals2:24
    
- Demo: Offsets in Action3:22
    
- Demo: Print Timestamp1:01
    
- Demo: Multiple Consumers2:24
    
- Consumer Group4:02
    
- Demo: Consumer Group5:45
    
- Demo: Listing Consumer Groups0:35
    
- Anonymous Consumer Groups2:34
    
- Why Message Ordering Matters3:37
    
- Partitions and Message Keys6:23
    
- Understanding Partition Assignment1:14
    
- Demo: Multi-Partition Topics5:37
    
- Demo: Consumer Groups with 2 Partitions5:54
    
- Partition Rebalancing5:21
    
- Consumer Group Scaling Scenarios2:41
    
- Modifying Partitions Count6:52
    
- Demo: Handling Null Keys2:59
    
- Offset Tracking Deep Dive1:56
    
- Demo: Tracking Consumer Offsets10:00
    
- Clarification: Tracking Consumer Offsets - From-Beginning Option1:49
    
- Resetting Consumer Offsets5:44
    
- Assignment
    
- Section Summary & Key Takeaways5:55
    
- Kafka Fundamentals
    

- Introduction to Spring Cloud Stream7:02
    
- Architecture: Binders vs. Bindings4:12
    
- Configuration Property Hierarchy7:12
    
- *** Resource: Spring Cloud Stream Configuration ***0:03
    
- The Playground Project4:09
    
- Setting Up The Playground Project6:41
    
- Implementing Your First Functional Consumer1:45
    
- Demo: Simple Consumer in Action5:23
    
- Configuration: Auto Offset Reset2:05
    
- Configuration: Consumer Group Name2:42
    
- Demo: Consuming from Multiple Topics3:03
    
- Best Practices: Multi-Topic Consumption2:31
    
- Optional: Building Reactive Consumers5:47
    
- Optional: Functions with Multiple Inputs2:20
    
- Section Summary & Key Takeaways3:22
    

- Spring Cloud Stream Poller Configuration2:52
    
- Creating a Simple Producer1:37
    
- Demo: Producer In Action4:55
    
- Kafka Message Attributes & Message Builder2:35
    
- Demo: Producing Messages With Keys7:09
    
- Understanding Key Serialization5:13
    
- Demo: Producing Messages With Keys With Serializer4:14
    
- Limitation Of Poller Based Supplier2:23
    
- StreamBridge: Producing Messages Dynamically3:35
    
- Demo: StreamBridge4:56
    
- Optional: Creating a Reactive Producer4:36
    
- Section Summary & Key Takeaways4:44
    

- Goal: Scaling Consumers with Consumer Groups2:30
    
- Multiple Consumers: Project Setup2:53
    
- Demo: Scaling & Partition Rebalancing6:17
    
- Demo Clarification1:42
    

- Introduction to the Processor Patterns2:38
    
- Transformation: 1-to-1 Mapping Processor8:31
    
- Filtering: Conditional Message Processing3:15
    
- Splitting: 1-to-Many Message Transformation4:38
    
- Optional: Building Reactive Processors2:07
    
- Section Summary & Key Takeaways1:59
    

- Content-Based Routing3:21
    
- Implementation Strategies in Spring Cloud Stream4:00
    
- Routing Project Setup6:05
    
- Demo: Content-Based Routing2:22
    
- Dynamic Routing2:23
    
- Dynamic Routing Project Setup3:11
    
- Demo: Dynamic Routing2:23
    
- Section Summary & Key Takeaways1:08
    

- Cluster Overview: Replication Factor & Partition Distribution9:01
    
- Networking: Understanding Kafka Listeners (Internal vs. External)3:14
    
- Cluster Configuration Properties - Part 15:59
    
- Cluster Configuration Properties - Part 28:24
    
- How to Override Broker-Level Properties1:28
    
- Multi-Node Cluster: Docker Compose Setup2:36
    
- Demo: Inspecting a Multi-Broker Cluster7:20
    
- Demo: High Availability & Fault Tolerance in Action5:36
    
- Section Summary & Key Takeaways1:23
    

- Producer-Side Batching: Efficiency & Throughput4:59
    
- Consumer-Side Batching: Processing List Payloads5:54
    
- Batch Project Setup3:18
    
- Demo: End-to-End Batch Production & Consumption1:41
    
- Extracting Metadata: Accessing Keys & Headers in Batches3:23
    

- Performance Goals: Scaling Beyond Multiple Consumers2:13
    
- Framework Concurrency: Scaling via Consumer Threads4:23
    
- Concurrency Project Setup6:49
    
- Demo: Thread-to-Partition Assignment2:53
    
- Demo: Processing with a Single Thread2:52
    
- Performance Demo: Scaling with Framework Concurrency4:13
    
- Beyond the Framework: Why Application-Level Concurrency?4:54
    
- Walkthrough: Implementing Unordered Parallel Processing5:02
    
- Demo: Unordered Concurrency in Action3:04
    
- Walkthrough: Maintaining Sequence with Ordered Concurrency3:57
    
- Demo: Ordered Concurrency in Action3:08
    
- Section Summary & Key Takeaways1:40
    

- Introduction to Message Acknowledgement3:11
    
- Architecture: How Offsets and Acks Work Together3:57
    
- What Happens if Messages Are Not Acknowledged?1:25
    
- Manual Acknowledgement (Ack) vs. Negative Ack (Nack)4:59
    
- Project Setup for Manual Acknowledgement3:33
    
- Demo: Implementing Manual Ack and Nack5:30
    
- Manual Acknowledgement in Batch Mode2:29
    
- Section Summary & Key Takeaways2:39
    

- Resilience and Developer Expectations4:50
    
- Error Handling Project Setup3:12
    
- Demo: Fixed Delay Retry Strategy8:10
    
- Note: Spring Cloud Stream Documentation Issue0:56
    
- Demo: Exponential Backoff Retry Strategy2:55
    
- Demo: Retryable vs. Non-Retryable Exceptions3:09
    
- Demo: Dead Letter Queues (DLQ)5:47
    
- Deserialization Failures1:28
    
- Advanced Pattern: Dynamic Pausing and Resuming2:34
    
- Pause/Resume Project Setup4:32
    
- Demo: Controlling Consumer State at Runtime1:23
    
- Section Summary & Key Takeaways2:53
    

- The Business Case for Atomic Transactions4:18
    
- How Kafka Transaction Works5:42
    
- Consumer Isolation Levels2:49
    
- Transactional Project Setup10:08
    
- Demo: Successful Atomic Commits5:17
    
- Demo: Handling Transactional Rollbacks (Abort)2:57
    
- Demo: Testing Random Success & Failures1:22
    
- Exactly-Once Processing: Myth vs. Reality2:20
    

- Test Binder vs. Testcontainers3:42
    
- Integration Test Project Setup2:38
    
- Understanding Test Binder: Input vs. Output Destinations2:22
    
- Test Binder: Testing Consumer Applications7:38
    
- Test Binder: Testing Producer Applications7:26
    
- Test Binder: Testing Processor Applications
    
- Testcontainers: Testing Consumer Applications8:38
    
- Testcontainers: Testing Producer Applications10:43
    
- Catching Serialization Issues with Testcontainers1:43
    
- Testcontainers: Testing Processor Applications
    
- Section Summary & Key Takeaways2:41
    

- Overview: Kafka Security Protocols (SSL & SASL)3:03
    
- Authentication via SASL/PLAIN3:11
    
- Demo: SASL Plaintext9:20
    
- Demo: SASL SSL4:57
    

- Netflux Overview: Building a Real-Time Recommendation Engine2:42
    
- Services API & Event-Driven Architecture Discussion4:59
    
- Project Setup4:20
    
- Customer Service: Architecture & Project Structure4:20
    
- Customer Service: Implementation9:04
    
- Customer Service: REST API Integration Test10:32
    
- Customer Service: Test Binder Integration Test4:41
    
- Customer Service: Testcontainers Integration Test3:34
    
- Movie Service: Architecture & Project Structure5:23
    
- Movie Service: Implementation4:46
    
- Movie Service: Data Initialization5:14
    
- Movie Service: REST API Integration Test3:59
    
- Movie Service: Test Binder Integration Test5:42
    
- Movie Service: Testcontainers Integration Test2:02
    
- Recommendation Service: Event-Driven Design Discussion5:58
    
- Recommendation Service: Consuming Events5:16
    
- Recommendation Service: Movie Recommendation Logic3:50
    
- Recommendation Service: Publishing Domain Events5:49
    
- Reactive Architecture: Sinks vs. Flux6:13
    
- Implementing Real-Time Recommendations using Flux10:20
    
- Recommendation Service: Exposing Endpoints1:59
    
- Recommendation Service: Spring Cloud Stream Binding Configuration1:17
    
- Recommendation Service: API Integration Test4:45
    
- Recommendation Service: Server-Sent Events (SSE) Integration Test9:46
    
- Recommendation Service: Consumer Test Binder Test3:55
    
- Recommendation Service: Consumer Testcontainers Test6:18
    
- Netflux Final Demo: Environment Setup2:52
    
- Netflux Final Demo5:15
    

- Producer acks6:01
    
- min.insync.replica3:26
    
- Idempotent Producer3:30
    
- Producing Duplicate Messages1:39
    
- Idempotent Consumer3:39
    
- Compression3:31
    
- How Many Topics Should I Create?2:02
    
- How Many Partitions Should I Create?4:17
    
- How Many Replication Factor Should I Have?2:19
    
- Summary3:06
- 