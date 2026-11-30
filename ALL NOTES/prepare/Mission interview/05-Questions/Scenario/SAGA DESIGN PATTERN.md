---
notion_page_id: 3f5db6aa-17a8-8101-8eb1-ee9da1b8b548
---
The Saga design pattern is a way to manage data consistency across microservices in distributed transaction scenarios. A saga is a sequence of transactions that updates each service and publishes a message or event to trigger the next transaction step. If a transaction fails, the saga executes a series of compensating transactions that undo the changes that were made by the previous transactions.

For example, suppose you want to create an order in an e-commerce application that involves four microservices: Order, Payment, Inventory, and Delivery. Each microservice has its own database and performs a local transaction. The Saga pattern can coordinate the transactions across these microservices as follows:

- The Order service creates an order and publishes an OrderCreated event.
- The Payment service listens to the OrderCreated event and processes the payment. If the payment is successful, it publishes a PaymentProcessed event. If the payment fails, it publishes a PaymentFailed event and the saga ends.
- The Inventory service listens to the PaymentProcessed event and updates the inventory. If the inventory update is successful, it publishes an InventoryUpdated event. If the inventory update fails, it publishes an InventoryUpdateFailed event and triggers a compensating transaction to refund the payment.
- The Delivery service listens to the InventoryUpdated event and schedules the delivery. If the delivery is scheduled successfully, it publishes a DeliveryScheduled event and the saga ends. If the delivery scheduling fails, it publishes a DeliveryScheduleFailed event and triggers a compensating transaction to revert the inventory update and refund the payment.

You can learn more about the Saga pattern from these sources: 
1- https://dzone.com/articles/microservices-using-saga-pattern , 
2- https://www.geeksforgeeks.org/saga-design-pattern/, 3- https://www.baeldung.com/cs/saga-pattern-microservices

![screenshot 2023-12-12 123130.png](.assets/obsidian-1796022676920/prepare-microservice-files-Screenshot-2023-12-12-123130.png)
## Challenges of Distributed Transaction
**The first challenge is maintaining ACID.** To ensure the correctness of a transaction, it must be Atomic, Consistent, Isolated and Durable (ACID).The _atomicity_ ensures that all or none of the steps of a transaction should complete. _Consistency_ takes data from one valid state to another valid state. _Isolation_ guarantees that concurrent transactions should produce the same result that sequentially transactions would have produced. Lastly, _durability_ means that committed transactions remain committed irrespective of any type of system failure. **In a distributed transaction scenario, as the transaction spans several services, ensuring ACID always remains key.**
**The second challenge is managing the transaction isolation level.** It specifies the amount of data that is visible in a transaction when the other services access the same data simultaneously. In other words, if one object in one of the microservices is persisted in the database while another request reads the data, should the service return the old or new data?
![screenshot 2023-12-12 123501.png](.assets/obsidian-1796022676920/prepare-microservice-files-Screenshot-2023-12-12-123501.png)

### The Saga Execution Coordinator

The **Saga Execution Coordinator is the central component to implement a Saga flow.** It contains a Saga log that captures the sequence of events of a distributed transaction.

For any failure, the SEC component inspects the Saga log to identify the impacted components and the sequence in which the compensating transactions should run.

For any failure in the SEC component, it can read the Saga log once it’s coming back up.

It can then identify the transactions successfully rolled back, which ones are pending, and can take appropriate actions:
![saga-execution.jpeg](.assets/obsidian-1796022676920/prepare-microservice-files-saga-execution.jpeg)

In the Saga Choreography pattern, **each microservice that is part of the transaction publishes an event that is processed by the next microservice.**

To use this pattern, we need to decide if the microservice will be part of the Saga. Accordingly, the microservice needs to use the appropriate framework to implement Saga. In this pattern, the Saga Execution Coordinator is either embedded within the microservice or can be a standalone component.

In the Saga, choreography flow is successful if all the microservices complete their local transaction, and none of the microservices reported any failure.

The following diagram demonstrates the successful Saga flow for the online order processing application:
![saga-coreography-768x943.jpeg](.assets/obsidian-1796022676920/prepare-saga-coreography-768x943.jpeg)
In the event of a failure, **the microservice reports the failure to SEC, and it is the SEC’s responsibility to invoke the relevant compensation transactions**:

In this example, the Payment microservice reports a failure, and the SEC invokes the compensating transaction to unblock the seat. If the call to the compensating transaction fails, it is the SEC’s responsibility to retry it until it is successfully completed. Recall that in Saga, a compensating transaction must be _idempotent_ and _retryable_.

The Choreography pattern **works for greenfield microservice application development.** Also, this pattern is suitable when there are fewer participants in the transaction.

Here are a few frameworks available to implement the choreography pattern:

- [Axon Saga](https://docs.axoniq.io/reference-guide/v/3.1/part-ii-domain-logic/sagas) – a lightweight framework and widely used with Spring Boot-based microservices
- [Eclipse MicroProfile LRA](https://github.com/eclipse/microprofile-lra) – implementation of distributed transactions in Saga for HTTP transport based on REST principles
- [Eventuate Tram Saga](https://eventuate.io/docs/manual/eventuate-tram/latest/getting-started-eventuate-tram-sagas.html) – Saga orchestration framework for Spring Boot and Micronaut-based microservices
- [Seata](http://seata.io/en-us/docs/dev/mode/saga-mode.html) – open-source distributed transaction framework with high-performance and easy-to-use distributed transaction services
### Implementing Saga Orchestration Pattern[](https://www.baeldung.com/cs/saga-pattern-microservices#4-implementing-saga-orchestration-pattern)

In the Orchestration pattern, **a single orchestrator is responsible for managing the overall transaction status.**

If any of the microservices encounter a failure, the orchestrator is responsible for invoking the necessary compensating transactions:
![saga-orchestration.jpeg](.assets/obsidian-1796022676920/prepare-saga-orchestration.jpeg)

The Saga orchestration pattern is **useful for brownfield microservice application development architecture.** In other words, this pattern works when we already have a set of microservices and would like to implement the Saga pattern in the application. We need to define the appropriate compensating transactions to proceed with this pattern.

Here are a few frameworks available to implement the orchestrator pattern:

- [Camunda](https://camunda.com/) is a Java-based framework that supports Business Process Model and Notation (BPMN) standard for workflow and process automation.
- [Apache Camel](https://camel.apache.org/components/latest/eips/saga-eip.html) provides the implementation for Saga Enterprise Integration Pattern (EIP).

## 8. Conclusion
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

