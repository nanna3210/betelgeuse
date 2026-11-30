---
notion_page_id: 3f5db6aa-17a8-810a-87e7-cf1c7670a67c
---
Based on the three screenshots you provided, here is a comprehensive explanation of Zookeeper's role in Kafka, its architecture, and why you should avoid using it in modern Kafka development.
![screenshot 2026-07-30 182640.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-07-30-182640.png)

![screenshot 2026-07-30 182936.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-07-30-182936.png)

![screenshot 2026-07-30 182552.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-07-30-182552.png)
### 1. What Zookeeper Does for Kafka (The "Old Way")
According to your first screenshot, Zookeeper acts as the "controller" of the Kafka cluster. Its main jobs are:
- **Broker Management:** It keeps a live list of all the Kafka brokers in the cluster.
- **Leader Election:** For every partition in Kafka, one broker is the "leader" (handles all reads/writes) and the rest are "followers" (replicate data). Zookeeper handles the election process to choose these leaders, especially when a broker fails.
- **Notification System:** It sends alerts to Kafka regarding cluster changes (e.g., a new topic is created, a broker crashes, a broker comes back online, or a topic is deleted).

### 2. The Architecture (Cluster & Ensemble)
Your second screenshot illustrates how this setup looks physically:

- **Zookeeper Ensemble:** Zookeeper itself runs as a cluster (called an "ensemble"). Your screenshot shows 3 servers (1 Leader, 2 Followers). It *must* have an odd number of servers (1, 3, 5, 7) to maintain a quorum (majority vote) for decision-making.
- **The Leader (Server 2):** Handles all *write* requests from Kafka.
- **The Followers (Server 1 & 3):** Handle *read* requests and replicate data from the leader.
- **Kafka Brokers (1–5):** All 5 Kafka brokers connect to this Zookeeper ensemble to get their instructions and report their status.

**Important Note:** The screenshot also mentions that Zookeeper **does not** store consumer offsets for Kafka versions > 0.10. Offsets are now stored internally in a Kafka topic called `__consumer_offsets`.

---

### 3. The Migration Away from Zookeeper
Your screenshots clearly outline the timeline for removing Zookeeper:

- **Kafka 2.x:** **Requires** Zookeeper. It cannot start without it.
- **Kafka 3.x:** **Can work without** Zookeeper by using the new **Kafka Raft (KRaft)** protocol instead. (KIP-500)
- **Kafka 4.x:** **Will not have** Zookeeper at all. It will be removed entirely.

---

### 4. Should YOU use Zookeeper? (Crucial Advice for Developers)
According to your third screenshot, **as a Kafka developer, you should NEVER configure your Kafka clients or applications to connect directly to Zookeeper.** Here is why:

1.  **Clients use Brokers, not Zookeeper:** Since Kafka 0.10, consumers store offsets in Kafka brokers, not Zookeeper. Connecting your client to Zookeeper is deprecated.
2.  **Command Line Tools have changed:** Since Kafka 2.2, commands like `kafka-topics.sh` now point to the Kafka **Brokers** (using the `--bootstrap-server` flag) instead of Zookeeper (using the deprecated `--zookeeper` flag) for creating and deleting topics.
3.  **Future-Proofing:** All APIs are being migrated to use Kafka brokers directly. This ensures that when your cluster eventually upgrades to Kafka 4.x (without Zookeeper), your client applications won't break because they never depended on Zookeeper in the first place.
4.  **Security:** Zookeeper is less secure than Kafka. You should **only** open Zookeeper ports to allow traffic from the Kafka brokers themselves, and **never** open them to client applications or external users.

---

### Summary Rule for a "Modern-Day Kafka Developer"
- **For Brokers (Cluster Admins):** You are currently stuck with Zookeeper until you migrate to KRaft (Kafka 3.x) or wait for 4.0.
- **For Clients (Developers):** **Always** use the Kafka Broker address (`bootstrap.servers`) in your producer/consumer configuration. **Never** put a Zookeeper address in your client code.