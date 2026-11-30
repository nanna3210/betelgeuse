---
notion_page_id: 3f5db6aa-17a8-81a5-b99d-f5db69fefee3
---
### Round Robin Algorithm in Load Balancer

Round Robin (RR) is one of the simplest and most commonly used load balancing algorithms. It distributes incoming requests sequentially across a group of servers in a cyclic manner, like dealing cards in a circle. Each server gets an equal share of requests, regardless of its current load or performance. This algorithm is stateless, meaning it doesn't consider factors like server response time or CPU usage—it just rotates through the list of servers evenly. It's often implemented in software load balancers like NGINX, HAProxy, or cloud services such as AWS Elastic Load Balancing (ELB) or Google Cloud Load Balancing.

#### How Round Robin Works
1. **Server List**: The load balancer maintains a list of available servers (e.g., Server A, B, C).
2. **Sequential Distribution**: Requests are assigned to servers in order, starting from the first server, then the next, and looping back to the first when the list ends.
3. **No Intelligence**: It assumes all servers are equal; if a server is down, some implementations skip it via health checks, but basic RR doesn't.
4. **Persistence (Optional)**: In some variants (e.g., weighted RR), servers can be assigned weights for uneven distribution, but standard RR is equal.

This ensures fair distribution over time, making it ideal for homogeneous server environments where all servers have similar capabilities.

#### Advantages of Round Robin
- **Simplicity**: Easy to implement and understand—no complex calculations needed. It's lightweight and doesn't require monitoring server metrics.
- **Even Distribution**: Over a large number of requests, load is evenly spread, preventing any single server from being overloaded in balanced environments.
- **Predictability**: The rotation is deterministic, making it easy to debug and test.
- **Low Overhead**: Minimal computational cost compared to dynamic algorithms like Least Connections.
- **Fault Tolerance with Health Checks**: When combined with server monitoring, it automatically skips unhealthy servers.

#### Disadvantages of Round Robin
- **Ignores Server Load**: Doesn't account for varying server capacities or current loads. A slow server might receive requests it can't handle quickly, leading to bottlenecks.
- **Inefficient for Heterogeneous Servers**: If servers have different specs (e.g., one is slower), it can lead to uneven performance.
- **No Session Persistence**: Without sticky sessions, stateful apps (e.g., shopping carts) might lose user data across requests.
- **Potential for Overload**: In bursty traffic, a server might get consecutive heavy requests before rotation.
- **Limited in Dynamic Environments**: Not ideal for cloud setups with auto-scaling, where server counts change frequently.

#### Example with 10 Incoming Requests
Assume we have a load balancer with 3 servers: Server A, Server B, and Server C. Requests arrive sequentially (Request 1 to 10). Using Round Robin:

- Request 1 → Server A
- Request 2 → Server B
- Request 3 → Server C
- Request 4 → Server A (loops back)
- Request 5 → Server B
- Request 6 → Server C
- Request 7 → Server A
- Request 8 → Server B
- Request 9 → Server C
- Request 10 → Server A

**Outcome**: Server A gets Requests 1,4,7,10 (4 requests); Server B gets 2,5,8 (3 requests); Server C gets 3,6,9 (3 requests). Over time, it balances evenly. If Server B is slow, Requests 2,5,8 might delay, but the algorithm doesn't adjust.

In a real scenario (e.g., web app): 10 users hit a login endpoint. The LB cycles through servers, ensuring no single server handles all logins, reducing overload risk.

#### Mermaid Diagram
The diagram below shows the Round Robin flow with 3 servers and incoming requests. Arrows represent the cyclic distribution.

```mermaid
graph TD
    LB[Load Balancer Round Robin]
    
    subgraph Servers
        A[Server A]
        B[Server B]
        C[Server C]
    end

    subgraph Incoming_Requests
        R1[Request 1] --> LB
        R2[Request 2] --> LB
        R3[Request 3] --> LB
        R4[Request 4] --> LB
        R5[Request 5] --> LB
        R6[Request 6] --> LB
        R7[Request 7] --> LB
        R8[Request 8] --> LB
        R9[Request 9] --> LB
        R10[Request 10] --> LB
    end

    LB -->|1,4,7,10| A
    LB -->|2,5,8| B
    LB -->|3,6,9| C

    style LB fill:#f9f,stroke:#333,stroke-width:2px
    style A fill:#bbf,stroke:#333
    style B fill:#bbf,stroke:#333
    style C fill:#bbf,stroke:#333
```

**Diagram Explanation**:
- **Load Balancer**: Central node using Round Robin to distribute requests.
- **Incoming Requests**: 10 requests arriving sequentially.
- **Servers**: Receive requests in a cyclic order (A → B → C → A → ...).
- This visualizes even distribution; in practice, health checks could skip a failed server (e.g., if C is down, requests go to A and B alternately).