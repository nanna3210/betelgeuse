![pasted image 20260711100516.png](.assets/obsidian-1796022676920/kafka-vault-full-Pasted-image-20260711100516.png)

![kafka_broker_partition_distribution.png](.assets/obsidian-1796022676920/kafka-vault-full-kafka_broker_partition_distribution.png)


![kafka_broker_partition_distribution.svg](.assets/obsidian-1796022676920/kafka-vault-full-kafka_broker_partition_distribution.svg)
Here's how a Kafka cluster spreads a topic's partitions across brokers.

**The core idea:** each partition has one **leader** (handles all reads and writes for that partition) and one or more **replicas** (in-sync copies that stand by). Kafka spreads leaders across brokers so no single machine carries all the traffic, and it never puts a partition's leader and replica on the same broker — that would defeat the point of replication.

In the example above:

- **Broker 101** leads Topic-A P0 and Topic-B P1, while holding a backup copy of Topic-B P0.
- **Broker 102** leads Topic-A P1, and backs up the other two partitions.
- **Broker 103** leads Topic-B P0 and backs up Topic-A P1.

If Broker 101 goes down, Kafka just promotes the replica of Topic-A P0 or Topic-B P1 on another broker to become the new leader — clients barely notice. That's the whole reason for spreading leadership and replicas out this way: load balancing during normal operation, and automatic failover when a broker dies.