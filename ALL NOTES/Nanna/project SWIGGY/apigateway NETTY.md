---
notion_page_id: 3f5db6aa-17a8-81db-a533-c8703063d6c9
---
**Spring Cloud Gateway** uses **Netty** as its default server because it is built on top of **Spring WebFlux**, a reactive programming framework. Netty is a high-performance, non-blocking, and event-driven network framework that fits perfectly with the reactive and asynchronous nature of WebFlux. Here's why **Netty** is chosen for the API Gateway:

---

### **1. Reactive Programming Model**

- **Spring Cloud Gateway** is built to handle high concurrency with low latency by leveraging a **reactive programming model**.
- Netty provides **non-blocking I/O** and asynchronous networking, which is ideal for the reactive streams paradigm used in **Spring WebFlux**.

---

### **2. High Performance**

- **Netty** is highly optimized for throughput and scalability, making it suitable for scenarios where the gateway handles large volumes of requests.
- It can efficiently manage many simultaneous connections with minimal resource usage.

---

### **3. Low-Level Control**

- Netty allows fine-grained control over the underlying network layers, enabling optimized handling of requests and responses, which is crucial for a gateway's performance.

---

### **4. Reactive Ecosystem Compatibility**

- **WebFlux** (used in Spring Cloud Gateway) is a reactive framework, and Netty is inherently designed for reactive programming.
- This compatibility ensures a seamless integration between the framework and the underlying server.

---

### **5. No Servlet Dependency**

- Unlike **Spring MVC** (which depends on servlet containers like Tomcat or Jetty), WebFlux does not use the servlet API.
- Netty provides a **non-blocking HTTP server** that does not require a servlet container, enabling greater flexibility and modern, lightweight architectures.

---

### **6. Asynchronous Connection Handling**

- In traditional servlet-based systems (like Tomcat), each request is handled by a thread. With Netty, requests are handled asynchronously, avoiding thread blocking and maximizing resource utilization.

---

### **7. Native HTTP/2 and WebSocket Support**

- Netty has **native support for HTTP/2 and WebSockets**, making it an excellent choice for modern API gateways that need to support real-time communication or advanced protocols.

---

### **8. Lightweight and Modular**

- Netty has a smaller memory footprint and better resource utilization compared to traditional servlet containers.
- It is highly modular, allowing Spring Cloud Gateway to customize it to specific needs.

---

### **Can Spring Cloud Gateway Use Other Servers?**

Yes, you can configure **Spring Cloud Gateway** to run on a servlet container like **Tomcat** instead of Netty, but this involves:

- Switching to Spring MVC instead of WebFlux.
- Losing some of the reactive programming benefits (e.g., scalability and resource efficiency).

To do this, you can include dependencies for Spring MVC and exclude Netty dependencies, but it is not recommended for reactive applications.

---

### **Why Stick to Netty for API Gateway?**

1. **Scalability:** Ideal for handling high traffic with minimal threads.
2. **Reactive Support:** Tight integration with WebFlux and reactive streams.
3. **Modern Protocols:** HTTP/2 and WebSocket support out of the box.
4. **Performance:** Optimized for high-performance, non-blocking scenarios.

Would you like further guidance on configuring Netty or exploring alternatives?