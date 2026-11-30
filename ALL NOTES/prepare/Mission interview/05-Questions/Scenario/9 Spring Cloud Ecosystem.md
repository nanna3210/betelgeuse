---
notion_page_id: 3f5db6aa-17a8-81bf-b567-f44fc62af601
---
# Spring Cloud Ecosystem: Comprehensive Guide with Diagrams

## Table of Contents
1. [Service Discovery](#service-discovery)
2. [Routing & API Gateway](#api-gateway)
3. [Configuration Management](#config-management)
4. [Resilience & Fault Tolerance](#resilience)
5. [Distributed Messaging](#messaging)
6. [Distributed Tracing](#tracing)
7. [Security](#security)
8. [Data Flow & Orchestration](#data-flow)
9. [Cloud Platform Integrations](#cloud-integrations)

## 1. Service Discovery <a name="service-discovery"></a>

### Overview
Service Discovery enables microservices to find and communicate with each other dynamically without hardcoding hostnames and ports.

### Architecture Diagram

```mermaid
graph TB
    subgraph "Service Registry"
        Eureka[Eureka Server]
        Consul[Consul Server]
        Zookeeper[Zookeeper Ensemble]
    end
    
    subgraph "Service Providers"
        ServiceA[Service A]
        ServiceB[Service B]
        ServiceC[Service C]
    end
    
    subgraph "Service Consumers"
        Client1[Client App 1]
        Client2[Client App 2]
        Gateway[API Gateway]
    end
    
    ServiceA --> Eureka
    ServiceB --> Eureka
    ServiceC --> Consul
    
    Eureka --> Client1
    Eureka --> Gateway
    Consul --> Client2
    
    Client1 --> ServiceA
    Client1 --> ServiceB
    Gateway --> ServiceA
    Gateway --> ServiceC
    Client2 --> ServiceC
```

### Spring Cloud Netflix Eureka

**Implementation:**
```java
// Eureka Server
@SpringBootApplication
@EnableEurekaServer
public class EurekaServerApplication {
    public static void main(String[] args) {
        SpringApplication.run(EurekaServerApplication.class, args);
    }
}

// Eureka Client (Service Provider)
@SpringBootApplication
@EnableEurekaClient
public class ProductServiceApplication {
    public static void main(String[] args) {
        SpringApplication.run(ProductServiceApplication.class, args);
    }
}

// Service Discovery Client
@Service
public class OrderService {
    @Autowired
    private DiscoveryClient discoveryClient;
    
    public void processOrder() {
        List<ServiceInstance> instances = discoveryClient.getInstances("PRODUCT-SERVICE");
        ServiceInstance instance = instances.get(0);
        String url = "http://" + instance.getHost() + ":" + instance.getPort() + "/products";
        // Make REST call
    }
}
```

**Configuration:**
```yaml
# Eureka Server
server:
  port: 8761
eureka:
  client:
    register-with-eureka: false
    fetch-registry: false

# Eureka Client
eureka:
  client:
    service-url:
      defaultZone: http://localhost:8761/eureka/
  instance:
    instance-id: ${spring.application.name}:${random.value}
    prefer-ip-address: true
```

### Spring Cloud Consul

**Implementation:**
```java
@SpringBootApplication
@EnableDiscoveryClient
public class ConsulServiceApplication {
    public static void main(String[] args) {
        SpringApplication.run(ConsulServiceApplication.class, args);
    }
}

// Using Consul for Key-Value storage
@Component
public class ConsulConfig {
    @Autowired
    private ConsulClient consulClient;
    
    public String getConfig(String key) {
        Response<GetValue> response = consulClient.getKVValue(key);
        return response.getValue().getDecodedValue();
    }
}
```

**Configuration:**
```yaml
spring:
  cloud:
    consul:
      host: localhost
      port: 8500
      discovery:
        prefer-ip-address: true
        instance-id: ${spring.application.name}:${spring.application.instance_id:${random.value}}
```

### Comparison Table

| Feature | Eureka | Consul | Zookeeper |
|---------|--------|--------|-----------|
| **CAP Theorem** | AP (Availability, Partition Tolerance) | CP (Consistency, Partition Tolerance) | CP |
| **Health Checks** | Client-based | Extensive checks | Session-based |
| **KV Store** | No | Yes | Yes |
| **Service Discovery** | Yes | Yes | Yes |
| **Configuration** | Limited | Excellent | Good |

## 2. Routing & API Gateway <a name="api-gateway"></a>

### Overview
API Gateway acts as a single entry point for all client requests, handling routing, security, and cross-cutting concerns.

### Architecture Diagram

```mermaid
graph TB
    Client[Client] --> Gateway[Spring Cloud Gateway]
    
    subgraph "Gateway Filters"
        Auth[Authentication]
        RateLimit[Rate Limiting]
        Logging[Logging]
        CircuitBreaker[Circuit Breaker]
    end
    
    Gateway --> Auth
    Gateway --> RateLimit
    Gateway --> Logging
    Gateway --> CircuitBreaker
    
    subgraph "Microservices"
        AuthService[Auth Service]
        OrderService[Order Service]
        ProductService[Product Service]
        PaymentService[Payment Service]
    end
    
    Auth --> AuthService
    RateLimit --> OrderService
    Logging --> ProductService
    CircuitBreaker --> PaymentService
```

### Spring Cloud Gateway

**Implementation:**
```java
@SpringBootApplication
public class GatewayApplication {
    public static void main(String[] args) {
        SpringApplication.run(GatewayApplication.class, args);
    }
}

// Custom Filter
@Component
public class AuthenticationFilter implements GlobalFilter {
    @Override
    public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
        String authHeader = exchange.getRequest().getHeaders().getFirst("Authorization");
        if (authHeader != null && authHeader.startsWith("Bearer ")) {
            return chain.filter(exchange);
        }
        exchange.getResponse().setStatusCode(HttpStatus.UNAUTHORIZED);
        return exchange.getResponse().setComplete();
    }
}

// Route Configuration
@Configuration
public class GatewayConfig {
    @Bean
    public RouteLocator customRouteLocator(RouteLocatorBuilder builder) {
        return builder.routes()
            .route("product_service", r -> r.path("/api/products/**")
                .filters(f -> f.addRequestHeader("X-API-Key", "secret")
                              .circuitBreaker(config -> config.setName("productCircuitBreaker")))
                .uri("lb://PRODUCT-SERVICE"))
            .route("order_service", r -> r.path("/api/orders/**")
                .uri("lb://ORDER-SERVICE"))
            .build();
    }
}
```

**Configuration:**
```yaml
spring:
  cloud:
    gateway:
      routes:
      - id: user_service
        uri: lb://USER-SERVICE
        predicates:
        - Path=/api/users/**
        filters:
        - name: RequestRateLimiter
          args:
            redis-rate-limiter.replenishRate: 10
            redis-rate-limiter.burstCapacity: 20
        - name: CircuitBreaker
          args:
            name: userServiceCircuitBreaker
            fallbackUri: forward:/fallback/userService
      
      discovery:
        locator:
          enabled: true  # Auto-register services from Eureka
```

### Key Features Comparison

| Feature | Spring Cloud Gateway | Zuul |
|---------|---------------------|------|
| **Performance** | WebFlux (Non-blocking) | Servlet (Blocking) |
| **Filter Types** | Pre, Post, Route | Pre, Route, Post |
| **WebSocket** | Yes | Limited |
| **Java DSL** | Yes | No |
| **Actuator Endpoints** | Yes | Limited |

## 3. Configuration Management <a name="config-management"></a>

### Overview
Centralized configuration management for microservices, supporting multiple backends and dynamic refresh.

### Architecture Diagram

```mermaid
graph TB
    subgraph "Configuration Sources"
        Git[Git Repository]
        Vault[HashiCorp Vault]
        ConsulKV[Consul KV Store]
        JDBC[JDBC Database]
    end
    
    subgraph "Config Server"
        ConfigServer[Spring Cloud Config Server]
        Encryption[Encryption/Decryption]
        Refresh[Refresh Mechanism]
    end
    
    subgraph "Client Applications"
        App1[Service A]
        App2[Service B]
        App3[Service C]
    end
    
    subgraph "Message Bus"
        Bus[Spring Cloud Bus]
        Rabbit[RabbitMQ]
        Kafka[Apache Kafka]
    end
    
    Git --> ConfigServer
    Vault --> ConfigServer
    ConsulKV --> ConfigServer
    JDBC --> ConfigServer
    
    ConfigServer --> App1
    ConfigServer --> App2
    ConfigServer --> App3
    
    ConfigServer --> Bus
    Bus --> Rabbit
    Bus --> Kafka
    Bus --> App1
    Bus --> App2
    Bus --> App3
```

### Spring Cloud Config

**Server Implementation:**
```java
@SpringBootApplication
@EnableConfigServer
public class ConfigServerApplication {
    public static void main(String[] args) {
        SpringApplication.run(ConfigServerApplication.class, args);
    }
}

// Custom Environment Repository
@Component
public class CustomEnvironmentRepository implements EnvironmentRepository {
    @Override
    public Environment findOne(String application, String profile, String label) {
        Environment environment = new Environment(application, profile);
        // Custom logic to load configuration
        return environment;
    }
}
```

**Client Implementation:**
```java
@SpringBootApplication
@RefreshScope
public class ConfigClientApplication {
    public static void main(String[] args) {
        SpringApplication.run(ConfigClientApplication.class, args);
    }
}

@RestController
@RefreshScope
public class ConfigController {
    @Value("${app.feature.toggle:false}")
    private boolean featureToggle;
    
    @Value("${app.database.url}")
    private String databaseUrl;
    
    @GetMapping("/config")
    public Map<String, Object> getConfig() {
        return Map.of(
            "featureToggle", featureToggle,
            "databaseUrl", databaseUrl
        );
    }
}
```

**Configuration:**
```yaml
# Config Server
spring:
  cloud:
    config:
      server:
        git:
          uri: https://github.com/myorg/config-repo
          search-paths: 
            - '{application}'
            - '{profile}'
            - 'shared'
        vault:
          host: 127.0.0.1
          port: 8200
          token: ${VAULT_TOKEN}

# Config Client
spring:
  application:
    name: product-service
  cloud:
    config:
      uri: http://config-server:8888
      fail-fast: true
      label: main
  profiles:
    active: dev
```

### Spring Cloud Vault Integration

```java
@Configuration
public class VaultConfig {
    @Value("${spring.cloud.vault.token}")
    private String vaultToken;
    
    @Bean
    public VaultTemplate vaultTemplate() {
        VaultEndpoint endpoint = VaultEndpoint.create("localhost", 8200);
        HttpClient httpClient = HttpClients.createDefault();
        VaultHttpClient vaultHttpClient = new RestTemplateVaultHttpClient(
            new RestTemplateBuilder().build(), endpoint);
        
        return new VaultTemplate(endpoint, vaultHttpClient);
    }
}

@Service
public class SecretService {
    @Autowired
    private VaultTemplate vaultTemplate;
    
    public String getDatabasePassword() {
        VaultResponse response = vaultTemplate.read("secret/database");
        return response.getData().get("password");
    }
}
```

## 4. Resilience & Fault Tolerance <a name="resilience"></a>

### Overview
Patterns and tools to handle failures gracefully in distributed systems.

### Architecture Diagram

```mermaid
graph TB
    Client[Client] --> Gateway[API Gateway]
    
    subgraph "Resilience Patterns"
        CB[Circuit Breaker]
        BL[Bulkhead]
        RL[Rate Limiter]
        RT[Retry]
        TL[Time Limiter]
        FC[Fallback]
    end
    
    Gateway --> CB
    Gateway --> BL
    Gateway --> RL
    Gateway --> RT
    Gateway --> TL
    Gateway --> FC
    
    subgraph "Microservices"
        ServiceA[Service A]
        ServiceB[Service B]
        ServiceC[Service C]
    end
    
    CB --> ServiceA
    BL --> ServiceB
    RL --> ServiceC
    FC --> FallbackService[Fallback Service]
```

### Spring Cloud Circuit Breaker

**Implementation with Resilience4j:**
```java
@Service
public class ProductService {
    private final CircuitBreaker circuitBreaker;
    private final RestTemplate restTemplate;
    
    public ProductService(CircuitBreakerRegistry circuitBreakerRegistry) {
        this.circuitBreaker = circuitBreakerRegistry.circuitBreaker("productService");
        
        CircuitBreakerConfig config = CircuitBreakerConfig.custom()
            .failureRateThreshold(50)
            .waitDurationInOpenState(Duration.ofMillis(1000))
            .slidingWindowSize(2)
            .build();
    }
    
    @CircuitBreaker(name = "productService", fallbackMethod = "fallbackGetProduct")
    public Product getProduct(String id) {
        return restTemplate.getForObject("http://product-service/products/" + id, Product.class);
    }
    
    public Product fallbackGetProduct(String id, Exception e) {
        return new Product("default", "Default Product", 0.0);
    }
}
```

### Spring Cloud LoadBalancer

**Implementation:**
```java
@Configuration
@LoadBalancerClient(name = "product-service", configuration = LoadBalancerConfig.class)
public class LoadBalancerConfig {
    @Bean
    @LoadBalanced
    public RestTemplate restTemplate() {
        return new RestTemplate();
    }
    
    @Bean
    public ReactorLoadBalancer<ServiceInstance> randomLoadBalancer(
        Environment environment, LoadBalancerClientFactory factory) {
        String name = environment.getProperty(LoadBalancerClientFactory.PROPERTY_NAME);
        return new RandomLoadBalancer(
            factory.getLazyProvider(name, ServiceInstanceListSupplier.class), name);
    }
}

@Service
public class OrderService {
    @Autowired
    private RestTemplate restTemplate;
    
    public Product getProductForOrder(String productId) {
        // LoadBalancer will choose from available instances
        return restTemplate.getForObject(
            "http://product-service/products/" + productId, Product.class);
    }
}
```

### Resilience Patterns Implementation

```java
@Configuration
public class ResilienceConfig {
    @Bean
    public CircuitBreakerConfig circuitBreakerConfig() {
        return CircuitBreakerConfig.custom()
            .failureRateThreshold(50)
            .waitDurationInOpenState(Duration.ofSeconds(30))
            .slidingWindowType(CircuitBreakerConfig.SlidingWindowType.COUNT_BASED)
            .slidingWindowSize(10)
            .minimumNumberOfCalls(5)
            .build();
    }
    
    @Bean
    public TimeLimiterConfig timeLimiterConfig() {
        return TimeLimiterConfig.custom()
            .timeoutDuration(Duration.ofSeconds(5))
            .build();
    }
    
    @Bean
    public BulkheadConfig bulkheadConfig() {
        return BulkheadConfig.custom()
            .maxConcurrentCalls(5)
            .maxWaitDuration(Duration.ofSeconds(1))
            .build();
    }
}

@Service
public class ResilientService {
    @Autowired
    private CircuitBreaker circuitBreaker;
    @Autowired
    private TimeLimiter timeLimiter;
    @Autowired
    private Bulkhead bulkhead;
    
    @Bulkhead(name = "productService", type = Bulkhead.Type.THREADPOOL)
    @TimeLimiter(name = "productService")
    @CircuitBreaker(name = "productService", fallbackMethod = "fallback")
    public CompletableFuture<String> getProduct(String id) {
        return CompletableFuture.supplyAsync(() -> {
            // Simulate remote call
            return "Product " + id;
        });
    }
    
    public CompletableFuture<String> fallback(String id, Exception e) {
        return CompletableFuture.completedFuture("Fallback product");
    }
}
```

## 5. Distributed Messaging & Streaming <a name="messaging"></a>

### Overview
Event-driven communication between microservices using message brokers.

### Architecture Diagram

```mermaid
graph TB
    subgraph "Message Brokers"
        Kafka[Apache Kafka]
        Rabbit[RabbitMQ]
        Redis[Redis Streams]
    end
    
    subgraph "Spring Cloud Stream"
        BinderK[Kafka Binder]
        BinderR[RabbitMQ Binder]
        BinderJ[JMS Binder]
    end
    
    subgraph "Producers"
        ServiceA[Service A]
        ServiceB[Service B]
    end
    
    subgraph "Consumers"
        ServiceC[Service C]
        ServiceD[Service D]
        ServiceE[Service E]
    end
    
    ServiceA --> BinderK
    ServiceB --> BinderR
    BinderK --> Kafka
    BinderR --> Rabbit
    Kafka --> BinderK
    Rabbit --> BinderR
    BinderK --> ServiceC
    BinderR --> ServiceD
    BinderR --> ServiceE
```

### Spring Cloud Stream

**Implementation:**
```java
// Producer
@Service
public class OrderEventProducer {
    @Autowired
    private StreamBridge streamBridge;
    
    public void sendOrderCreated(Order order) {
        Message<Order> message = MessageBuilder.withPayload(order)
            .setHeader("eventType", "ORDER_CREATED")
            .build();
        streamBridge.send("orderCreated-out-0", message);
    }
}

// Consumer
@Component
public class OrderEventConsumer {
    @Bean
    public Consumer<Message<Order>> orderCreated() {
        return message -> {
            Order order = message.getPayload();
            String eventType = message.getHeaders().get("eventType", String.class);
            System.out.println("Received order: " + order.getId());
            // Process the order
        };
    }
}

// Functional Programming Model
@Configuration
public class StreamConfig {
    @Bean
    public Function<String, String> uppercase() {
        return value -> value.toUpperCase();
    }
    
    @Bean
    public Function<Flux<String>, Flux<String>> reverse() {
        return flux -> flux.map(value -> new StringBuilder(value).reverse().toString());
    }
}
```

**Configuration:**
```yaml
spring:
  cloud:
    stream:
      bindings:
        orderCreated-out-0:
          destination: orders
          content-type: application/json
        orderCreated-in-0:
          destination: orders
          group: order-processor
          content-type: application/json
      
      kafka:
        binder:
          brokers: localhost:9092
          auto-create-topics: true
        bindings:
          orderCreated-out-0:
            producer:
              configuration:
                key.serializer: org.apache.kafka.common.serialization.StringSerializer
                value.serializer: org.springframework.kafka.support.serializer.JsonSerializer
```

### Spring Cloud Bus

**Implementation:**
```java
@RestController
public class BusRefreshController {
    @Autowired
    private BusRefreshEndpoint busRefreshEndpoint;
    
    @PostMapping("/bus-refresh")
    public void refresh() {
        busRefreshEndpoint.busRefresh();
    }
}

// Custom Bus Event Listener
@Component
public class CustomBusEventListener {
    @EventListener
    public void handleRefreshEvent(RefreshRemoteApplicationEvent event) {
        System.out.println("Received refresh event from: " + event.getOriginService());
        // Refresh configuration
    }
}
```

**Configuration:**
```yaml
spring:
  cloud:
    bus:
      enabled: true
      refresh:
        enabled: true
      ack:
        enabled: true
    
  rabbitmq:
    host: localhost
    port: 5672
    username: guest
    password: guest

management:
  endpoints:
    web:
      exposure:
        include: busrefresh
```

## 6. Distributed Tracing & Observability <a name="tracing"></a>

### Overview
Monitor and trace requests as they flow through multiple microservices.

### Architecture Diagram

```mermaid
graph TB
    subgraph "Client Applications"
        WebApp[Web Application]
        Mobile[Mobile App]
        API[API Client]
    end
    
    subgraph "Microservices with Sleuth"
        Gateway[API Gateway]
        Auth[Auth Service]
        Order[Order Service]
        Product[Product Service]
        Payment[Payment Service]
    end
    
    subgraph "Tracing Backend"
        Zipkin[Zipkin Server]
        Jaeger[Jaeger]
        Wavefront[Wavefront]
    end
    
    subgraph "Monitoring"
        Prometheus[Prometheus]
        Grafana[Grafana]
        ELK[ELK Stack]
    end
    
    WebApp --> Gateway
    Mobile --> Gateway
    API --> Gateway
    
    Gateway --> Auth
    Gateway --> Order
    Order --> Product
    Order --> Payment
    
    Auth --> Zipkin
    Order --> Zipkin
    Product --> Zipkin
    Payment --> Zipkin
    
    Zipkin --> Prometheus
    Zipkin --> Grafana
    Zipkin --> ELK
```

### Spring Cloud Sleuth with Zipkin

**Implementation:**
```java
@SpringBootApplication
public class TracingApplication {
    public static void main(String[] args) {
        SpringApplication.run(TracingApplication.class, args);
    }
}

// Custom tracing configuration
@Configuration
public class TracingConfig {
    @Bean
    public Sampler alwaysSampler() {
        return Sampler.ALWAYS_SAMPLE;
    }
    
    @Bean
    public CurrentTraceContext currentTraceContext() {
        return CurrentTraceContext.defaultFactory();
    }
}

// Manual tracing
@Service
public class OrderService {
    private final Tracer tracer;
    private final CurrentTraceContext currentTraceContext;
    
    public OrderService(Tracer tracer, CurrentTraceContext currentTraceContext) {
        this.tracer = tracer;
        this.currentTraceContext = currentTraceContext;
    }
    
    public void processOrder(Order order) {
        Span orderSpan = tracer.nextSpan().name("processOrder").start();
        try (Tracer.SpanInScope ws = tracer.withSpanInScope(orderSpan)) {
            orderSpan.tag("order.id", order.getId());
            // Process order
            processPayment(order);
        } finally {
            orderSpan.finish();
        }
    }
    
    private void processPayment(Order order) {
        Span paymentSpan = tracer.nextSpan().name("processPayment").start();
        try (Tracer.SpanInScope ws = tracer.withSpanInScope(paymentSpan)) {
            // Process payment
        } finally {
            paymentSpan.finish();
        }
    }
}
```

**Configuration:**
```yaml
spring:
  zipkin:
    base-url: http://localhost:9411
    sender:
      type: web
  sleuth:
    sampler:
      probability: 1.0  # Sample 100% of traces
    web:
      enabled: true
    async:
      enabled: true
    rxjava:
      enabled: true
    redis:
      enabled: true
    jdbc:
      enabled: true

# Logging correlation IDs
logging:
  pattern:
    level: "%5p [${spring.application.name:},%X{traceId:-},%X{spanId:-}]"
```

### Integration with Monitoring Tools

```java
@Configuration
public class MonitoringConfig {
    @Bean
    public MeterRegistryCustomizer<MeterRegistry> metricsCommonTags() {
        return registry -> registry.config().commonTags(
            "application", "order-service",
            "environment", "production"
        );
    }
    
    @Bean
    public TimedAspect timedAspect(MeterRegistry registry) {
        return new TimedAspect(registry);
    }
}

@Service
public class MonitoringService {
    private final Counter orderCounter;
    private final Timer orderProcessingTimer;
    
    public MonitoringService(MeterRegistry registry) {
        this.orderCounter = Counter.builder("orders.created")
            .description("Number of orders created")
            .register(registry);
            
        this.orderProcessingTimer = Timer.builder("orders.processing.time")
            .description("Time taken to process orders")
            .register(registry);
    }
    
    public void recordOrderCreation() {
        orderCounter.increment();
    }
    
    public void recordOrderProcessingTime(Runnable operation) {
        orderProcessingTimer.record(operation);
    }
}
```

## 7. Security <a name="security"></a>

### Overview
Secure microservices communication with authentication, authorization, and token management.

### Architecture Diagram

```mermaid
graph TB
    User[User] --> Gateway[API Gateway]
    
    subgraph "Security Layer"
        AuthZ[Authorization]
        AuthN[Authentication]
        Token[Token Relay]
        OAuth[OAuth2 Server]
        SSO[SSO Provider]
    end
    
    Gateway --> AuthZ
    Gateway --> AuthN
    Gateway --> Token
    Gateway --> OAuth
    Gateway --> SSO
    
    subgraph "Microservices"
        AuthService[Auth Service]
        ResourceService[Resource Service]
        APIservice[API Service]
    end
    
    AuthZ --> AuthService
    AuthN --> AuthService
    Token --> ResourceService
    OAuth --> APIservice
    SSO --> AuthService
```

### Spring Cloud Security

**OAuth2 Implementation:**
```java
// Authorization Server
@Configuration
@EnableAuthorizationServer
public class AuthorizationServerConfig extends AuthorizationServerConfigurerAdapter {
    @Autowired
    private AuthenticationManager authenticationManager;
    
    @Override
    public void configure(ClientDetailsServiceConfigurer clients) throws Exception {
        clients.inMemory()
            .withClient("clientapp")
            .secret("{noop}clientsecret")
            .authorizedGrantTypes("password", "refresh_token")
            .scopes("read", "write")
            .accessTokenValiditySeconds(3600);
    }
    
    @Override
    public void configure(AuthorizationServerEndpointsConfigurer endpoints) {
        endpoints.authenticationManager(authenticationManager);
    }
}

// Resource Server
@Configuration
@EnableResourceServer
public class ResourceServerConfig extends ResourceServerConfigurerAdapter {
    @Override
    public void configure(HttpSecurity http) throws Exception {
        http.authorizeRequests()
            .antMatchers("/api/public/**").permitAll()
            .antMatchers("/api/admin/**").hasRole("ADMIN")
            .anyRequest().authenticated();
    }
}

// OAuth2 Client
@Configuration
@EnableOAuth2Client
public class OAuth2ClientConfig {
    @Bean
    public OAuth2RestTemplate oauth2RestTemplate(OAuth2ClientContext oauth2ClientContext,
                                                OAuth2ProtectedResourceDetails details) {
        return new OAuth2RestTemplate(details, oauth2ClientContext);
    }
}
```

### Spring Cloud Gateway Security

**Implementation:**
```java
@Configuration
public class GatewaySecurityConfig {
    @Bean
    public RouteLocator secureRoutes(RouteLocatorBuilder builder) {
        return builder.routes()
            .route("auth_route", r -> r.path("/auth/**")
                .filters(f -> f.tokenRelay()
                    .removeRequestHeader("Cookie"))
                .uri("lb://AUTH-SERVICE"))
            .route("api_route", r -> r.path("/api/**")
                .filters(f -> f.prefixPath("/v1")
                    .addRequestHeader("X-API-Version", "1.0"))
                .uri("lb://API-SERVICE"))
            .build();
    }
    
    @Bean
    public GlobalFilter customGlobalFilter() {
        return (exchange, chain) -> {
            exchange.getRequest().mutate()
                .header("X-Global-Filter", "applied")
                .build();
            return chain.filter(exchange);
        };
    }
}
```

**JWT Token Configuration:**
```java
@Component
public class JwtTokenFilter implements GlobalFilter {
    private final JwtTokenProvider tokenProvider;
    
    public JwtTokenFilter(JwtTokenProvider tokenProvider) {
        this.tokenProvider = tokenProvider;
    }
    
    @Override
    public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
        String token = resolveToken(exchange.getRequest());
        if (token != null && tokenProvider.validateToken(token)) {
            Authentication auth = tokenProvider.getAuthentication(token);
            exchange.getAttributes().put("user", auth);
        }
        return chain.filter(exchange);
    }
    
    private String resolveToken(ServerHttpRequest request) {
        String bearerToken = request.getHeaders().getFirst("Authorization");
        if (StringUtils.hasText(bearerToken) && bearerToken.startsWith("Bearer ")) {
            return bearerToken.substring(7);
        }
        return null;
    }
}
```

## 8. Data Flow & Orchestration <a name="data-flow"></a>

### Overview
Orchestrate data processing pipelines and batch jobs across microservices.

### Architecture Diagram

```mermaid
graph TB
    subgraph "Data Sources"
        DB[(Database)]
        File[File System]
        Queue[Message Queue]
        API[External API]
    end
    
    subgraph "Spring Cloud Data Flow"
        SCDF[Data Flow Server]
        Shell[Shell Interface]
        Dashboard[Dashboard UI]
        REST[REST API]
    end
    
    subgraph "Stream Processing"
        Source[Source App]
        Processor[Processor App]
        Sink[Sink App]
    end
    
    subgraph "Batch Processing"
        Task[Task App]
        Job[Batch Job]
        Scheduler[Scheduler]
    end
    
    DB --> Source
    File --> Source
    Queue --> Source
    API --> Source
    
    Source --> Processor
    Processor --> Sink
    Sink --> DB
    Sink --> File
    
    SCDF --> Source
    SCDF --> Processor
    SCDF --> Sink
    SCDF --> Task
    SCDF --> Job
    
    Shell --> SCDF
    Dashboard --> SCDF
    REST --> SCDF
```

### Spring Cloud Data Flow

**Stream Definition:**
```bash
# Create a stream: HTTP Source -> Transformer -> File Sink
stream create --name httpStream --definition "http --port=9000 | transformer --expression=payload.toUpperCase() | file --directory=/tmp/output"

# Deploy the stream
stream deploy --name httpStream

# List streams
stream list

# View stream status
stream status httpStream
```

**Task Definition:**
```bash
# Create a task
task create --name myTask --definition "timestampTask"

# Launch a task
task launch --name myTask

# List task executions
task execution list
```

### Spring Cloud Task

**Implementation:**
```java
@SpringBootApplication
@EnableTask
public class TaskApplication {
    public static void main(String[] args) {
        SpringApplication.run(TaskApplication.class, args);
    }
}

@Component
public class TimestampTask {
    @Autowired
    private JdbcTemplate jdbcTemplate;
    
    @Bean
    public CommandLineRunner commandLineRunner() {
        return args -> {
            System.out.println("Task execution started at: " + new Date());
            jdbcTemplate.update("INSERT INTO timestamps (timestamp) VALUES (?)", new Date());
            System.out.println("Task execution completed at: " + new Date());
        };
    }
}

// Task with partitioning
@Configuration
public class PartitionedTaskConfig {
    @Bean
    public DeployerPartitionHandler partitionHandler() {
        TaskLauncherPartitionHandler partitionHandler = new TaskLauncherPartitionHandler();
        partitionHandler.setStepName("masterStep");
        partitionHandler.setGridSize(5);
        return partitionHandler;
    }
}
```

### Batch Job Orchestration

```java
@Configuration
@EnableBatchProcessing
public class BatchJobConfig {
    @Autowired
    private JobBuilderFactory jobBuilderFactory;
    
    @Autowired
    private StepBuilderFactory stepBuilderFactory;
    
    @Bean
    public Job processFileJob() {
        return jobBuilderFactory.get("processFileJob")
            .incrementer(new RunIdIncrementer())
            .start(step1())
            .next(step2())
            .build();
    }
    
    @Bean
    public Step step1() {
        return stepBuilderFactory.get("step1")
            .<String, String>chunk(10)
            .reader(reader())
            .processor(processor())
            .writer(writer())
            .build();
    }
}
```

## 9. Cloud Platform Integrations <a name="cloud-integrations"></a>

### Overview
Integration with cloud providers for seamless deployment and management.

### Architecture Diagram

```mermaid
graph TB
    subgraph "Cloud Providers"
        AWS[Amazon Web Services]
        GCP[Google Cloud Platform]
        Azure[Microsoft Azure]
        K8s[Kubernetes]
    end
    
    subgraph "Spring Cloud Integrations"
        SpringAWS[Spring Cloud AWS]
        SpringGCP[Spring Cloud GCP]
        SpringAzure[Spring Cloud Azure]
        SpringK8s[Spring Cloud Kubernetes]
    end
    
    subgraph "Cloud Services"
        S3[Amazon S3]
        SQS[Amazon SQS]
        RDS[Amazon RDS]
        PubSub[Google Pub/Sub]
        BigQuery[Google BigQuery]
        ServiceBus[Azure Service Bus]
        CosmosDB[Azure Cosmos DB]
    end
    
    AWS --> SpringAWS
    GCP --> SpringGCP
    Azure --> SpringAzure
    K8s --> SpringK8s
    
    SpringAWS --> S3
    SpringAWS --> SQS
    SpringAWS --> RDS
    SpringGCP --> PubSub
    SpringGCP --> BigQuery
    SpringAzure --> ServiceBus
    SpringAzure --> CosmosDB
```

### Spring Cloud AWS

**Implementation:**
```java
@SpringBootApplication
@EnableContextInstanceData
public class AwsApplication {
    public static void main(String[] args) {
        SpringApplication.run(AwsApplication.class, args);
    }
}

// S3 Integration
@Service
public class S3Service {
    @Autowired
    private AmazonS3 amazonS3;
    
    public void uploadFile(String bucketName, String key, File file) {
        amazonS3.putObject(bucketName, key, file);
    }
    
    public String getFileUrl(String bucketName, String key) {
        return amazonS3.getUrl(bucketName, key).toString();
    }
}

// SQS Integration
@SqsListener("my-queue")
public void receiveMessage(String message) {
    System.out.println("Received message: " + message);
}

// RDS Integration
@Configuration
public class RdsConfig {
    @Bean
    @ConfigurationProperties("spring.datasource")
    public DataSource dataSource() {
        return DataSourceBuilder.create().build();
    }
}
```

### Spring Cloud Kubernetes

**Implementation:**
```java
@SpringBootApplication
@EnableDiscoveryClient
public class KubernetesApplication {
    public static void main(String[] args) {
        SpringApplication.run(KubernetesApplication.class, args);
    }
}

// Kubernetes ConfigMap Integration
@Configuration
@ConfigurationProperties(prefix = "app")
@Data
public class AppConfig {
    private String featureToggle;
    private int maxConnections;
}

// Service Discovery
@Service
public class KubernetesService {
    @Autowired
    private KubernetesClient kubernetesClient;
    
    public List<Pod> getPodsForService(String serviceName) {
        return kubernetesClient.pods()
            .inNamespace("default")
            .withLabel("app", serviceName)
            .list()
            .getItems();
    }
}

// Probes for Kubernetes
@Component
public class CustomHealthIndicator implements HealthIndicator {
    @Override
    public Health health() {
        // Custom health check logic
        return Health.up()
            .withDetail("service", "running")
            .build();
    }
}
```

### Configuration for Cloud Platforms

**AWS Configuration:**
```yaml
cloud:
  aws:
    region:
      static: us-east-1
    stack:
      auto: false
    credentials:
      access-key: ${AWS_ACCESS_KEY}
      secret-key: ${AWS_SECRET_KEY}

spring:
  cloud:
    aws:
      s3:
        bucket: my-bucket
      sqs:
        enabled: true
```

**Kubernetes Configuration:**
```yaml
spring:
  cloud:
    kubernetes:
      config:
        name: myapp-config
        namespace: default
      discovery:
        all-namespaces: true
        enabled: true

management:
  endpoint:
    health:
      probes:
        enabled: true
  health:
    livenessState:
      enabled: true
    readinessState:
      enabled: true
```

This comprehensive guide covers the entire Spring Cloud ecosystem with detailed implementations, configurations, and architectural diagrams for each component.
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

