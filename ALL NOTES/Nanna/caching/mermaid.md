---
notion_page_id: 3f5db6aa-17a8-816b-b5f1-d24da0caf153
---
```mermaid
%%{init: {'theme': 'base', 'themeVariables': { 'primaryColor': '#ffd700', 'primaryTextColor': '#000', 'primaryBorderColor': '#000', 'lineColor': '#000', 'secondaryColor': '#f0f0f0', 'tertiaryColor': '#fff'}}}%%
graph TB
    %% Main Title
    TITLE["<b>SPRING BOOT CACHING TUTORIAL</b>"]
    
    %% Section 1: Introduction
    subgraph INTRO["📚 INTRODUCTION TO CACHING"]
        A1["<b>What is Caching?</b><br/>━━━━━━━━━━━━━━━━━━<br/>• Temporary storage of data<br/>• Reduces database load<br/>• Improves performance<br/>• Reduces response time"]
        A2["<b>Benefits</b><br/>━━━━━━━━━━━━━━━━━━<br/>⚡ Faster response times<br/>💰 Reduced infrastructure costs<br/>🔄 Less network bandwidth<br/>🎯 Better user experience"]
    end
    
    %% Section 2: Key Annotations
    subgraph ANNOTATIONS["🔑 CORE ANNOTATIONS"]
        B1["<b>@EnableCaching</b><br/>Enables caching support"]
        B2["<b>@Cacheable</b><br/>Caches method results"]
        B3["<b>@CachePut</b><br/>Updates cache"]
        B4["<b>@CacheEvict</b><br/>Removes cache entries"]
        B5["<b>@Caching</b><br/>Groups operations"]
        B6["<b>@CacheConfig</b><br/>Default settings"]
    end
    
    %% Section 3: Cache Managers
    subgraph MANAGERS["🗄️ CACHE MANAGERS"]
        C1["<b>ConcurrentMap</b><br/>Default, in-memory"]
        C2["<b>EhCache</b><br/>JCache implementation"]
        C3["<b>Caffeine</b><br/>High-performance"]
        C4["<b>Redis</b><br/>Distributed"]
        C5["<b>Hazelcast</b><br/>In-memory data grid"]
    end
    
    %% Section 4: Setup
    subgraph SETUP["⚙️ SETUP & CONFIGURATION"]
        D1["<b>Step 1: Add Dependency</b><br/>spring-boot-starter-cache"]
        D2["<b>Step 2: Enable Caching</b><br/>@EnableCaching"]
        D3["<b>Step 3: Configure</b><br/>CacheManager Bean"]
        D4["<b>Step 4: Use Annotations</b><br/>In Service Layer"]
        D1 --> D2 --> D3 --> D4
    end
    
    %% Section 5: @Cacheable Details
    subgraph CACHEABLE["💾 @CACHEABLE"]
        E1["<b>Basic Usage</b><br/>━━━━━━━━━━━━━━━━<br/>@Cacheable(value = 'users',<br/>           key = '#id')<br/>public User getById(Long id)"]
        E2["<b>Conditional Caching</b><br/>━━━━━━━━━━━━━━━━<br/>condition = '#id &gt; 100'<br/>unless = '#result == null'"]
        E3["<b>Custom Keys</b><br/>━━━━━━━━━━━━━━━━<br/>key = '#root.methodName + _ + #id'<br/>keyGenerator = 'customKeyGen'"]
        E4["<b>Synchronization</b><br/>━━━━━━━━━━━━━━━━<br/>sync = true<br/>Prevents cache stampede"]
    end
    
    %% Section 6: @CachePut
    subgraph CACHEPUT["✏️ @CACHEPUT"]
        F1["<b>Update Cache</b><br/>━━━━━━━━━━━━━━<br/>Always executes method<br/>Updates cache with result"]
        F2["<b>Example</b><br/>━━━━━━━━━━━━━━<br/>@CachePut(value = 'users',<br/>           key = '#user.id')<br/>public User update(User user)"]
    end
    
    %% Section 7: @CacheEvict
    subgraph CACHEEVICT["🗑️ @CACHEEVICT"]
        G1["<b>Single Entry</b><br/>━━━━━━━━━━━━━━<br/>@CacheEvict(value = 'users',<br/>             key = '#id')<br/>public void delete(id)"]
        G2["<b>All Entries</b><br/>━━━━━━━━━━━━━━<br/>allEntries = true<br/>Clears entire cache"]
        G3["<b>Before/After</b><br/>━━━━━━━━━━━━━━<br/>beforeInvocation = true<br/>Clears before method runs"]
    end
    
    %% Section 8: @Caching
    subgraph CACHING["🔗 @CACHING"]
        H1["<b>Multiple Operations</b><br/>━━━━━━━━━━━━━━━━<br/>@Caching(<br/>  evict = {@CacheEvict(...)},<br/>  put = {@CachePut(...)}<br/>)"]
    end
    
    %% Section 9: TTL Configuration
    subgraph TTL["⏱️ TTL CONFIGURATION"]
        I1["<b>Caffeine</b><br/>━━━━━━━━━━━━━━<br/>expireAfterWrite(10, MINUTES)<br/>maximumSize(1000)"]
        I2["<b>Redis</b><br/>━━━━━━━━━━━━━━<br/>entryTtl(Duration.ofMinutes(10))<br/>disableCachingNullValues()"]
        I3["<b>Time-Based</b><br/>━━━━━━━━━━━━━━<br/>TTL (Time To Live)<br/>TTI (Time To Idle)"]
        I4["<b>Space-Based</b><br/>━━━━━━━━━━━━━━<br/>Maximum size<br/>Memory pressure"]
    end
    
    %% Section 10: Best Practices
    subgraph PRACTICES["✅ BEST PRACTICES"]
        J1["<b>Naming Convention</b><br/>Use plural, descriptive names"]
        J2["<b>Key Design</b><br/>Meaningful keys<br/>Avoid complex objects"]
        J3["<b>Size Management</b><br/>Set max sizes<br/>Monitor hit/miss ratios"]
        J4["<b>Error Handling</b><br/>Handle null values<br/>Return Optional"]
        J5["<b>Testing</b><br/>Test caching behavior<br/>Verify statistics"]
    end
    
    %% Section 11: Pitfalls
    subgraph PITFALLS["⚠️ COMMON PITFALLS"]
        K1["<b>Self-Invocation</b><br/>Internal calls bypass proxy<br/>Use self-injection"]
        K2["<b>Mutable Objects</b><br/>Modifying object mutates cache<br/>Return defensive copies"]
        K3["<b>Null Values</b><br/>Don't cache nulls<br/>Use unless attribute"]
        K4["<b>Cache Stampede</b><br/>Multiple threads compete<br/>Use sync=true"]
        K5["<b>Memory Leaks</b><br/>Unlimited growth<br/>Set maximum sizes"]
        K6["<b>Stale Data</b><br/>Implement proper TTL<br/>Eviction strategies"]
    end
    
    %% Section 12: Monitoring
    subgraph MONITORING["📊 MONITORING"]
        L1["<b>Enable Statistics</b><br/>Caffeine.newBuilder()<br/>.recordStats()"]
        L2["<b>Access Stats</b><br/>CacheStats stats<br/>hitRatio(), missCount()"]
        L3["<b>Tools</b><br/>Spring Boot Actuator<br/>Micrometer Prometheus Grafana"]
    end
    
    %% Section 13: Real-World Example
    subgraph EXAMPLE["💼 REAL-WORLD EXAMPLE"]
        M1["<b>ProductService</b><br/>━━━━━━━━━━━━━━━━━━<br/>@CacheConfig('products')<br/><br/>@Cacheable(key='#id')<br/>getProductById(id)<br/><br/>@CachePut(key='#product.id')<br/>saveProduct(product)<br/><br/>@CacheEvict(key='#id')<br/>deleteProduct(id)<br/><br/>@CacheEvict(allEntries=true)<br/>clearAllProducts()"]
    end
    
    %% Section 14: Quick Reference
    subgraph QUICK["📋 QUICK REFERENCE"]
        N1["<b>Annotations</b><br/>━━━━━━━━━━━━━━<br/>@EnableCaching<br/>@Cacheable<br/>@CachePut<br/>@CacheEvict<br/>@Caching<br/>@CacheConfig"]
        N2["<b>SpEL Examples</b><br/>━━━━━━━━━━━━━━<br/>#id<br/>#result<br/>#root.methodName<br/>#root.targetClass<br/>#root.args[0]"]
        N3["<b>Patterns</b><br/>━━━━━━━━━━━━━━<br/>Read: @Cacheable<br/>Update: @CachePut<br/>Delete: @CacheEvict<br/>Bulk: @Caching<br/>Config: @CacheConfig"]
    end
    
    %% Section 15: Flow
    subgraph FLOW["🔄 CACHING WORKFLOW"]
        O1["<b>1. Request</b><br/>Client makes request"]
        O2["<b>2. Check Cache</b><br/>Is data in cache?"]
        O3["<b>3a. Cache Hit</b><br/>Return cached data"]
        O4["<b>3b. Cache Miss</b><br/>Query database"]
        O5["<b>4. Store</b><br/>Save in cache"]
        O6["<b>5. Return</b><br/>Data to client"]
        
        O1 --> O2
        O2 -->|Yes| O3
        O2 -->|No| O4
        O4 --> O5
        O5 --> O6
        O3 --> O6
    end
    
    %% Connections between sections
    INTRO --> ANNOTATIONS
    ANNOTATIONS --> SETUP
    SETUP --> CACHEABLE
    CACHEABLE --> CACHEPUT
    CACHEPUT --> CACHEEVICT
    CACHEEVICT --> CACHING
    CACHING --> TTL
    TTL --> PRACTICES
    PRACTICES --> PITFALLS
    PITFALLS --> MONITORING
    MONITORING --> EXAMPLE
    EXAMPLE --> QUICK
    QUICK --> FLOW
    
    %% Style definitions
    classDef title fill:#ffd700,stroke:#000,stroke-width:2px,color:#000,font-size:20px
    classDef section fill:#e3f2fd,stroke:#1976d2,stroke-width:2px,color:#000
    classDef card fill:#f5f5f5,stroke:#666,stroke-width:1px,color:#000
    classDef note fill:#fff3e0,stroke:#e65100,stroke-width:2px,color:#000
    classDef warning fill:#ffebee,stroke:#c62828,stroke-width:2px,color:#000
    classDef success fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px,color:#000
    
    class TITLE title
    style INTRO fill:#e3f2fd,stroke:#1976d2,stroke-width:2px,color:#000
    style ANNOTATIONS fill:#e3f2fd,stroke:#1976d2,stroke-width:2px,color:#000
    style MANAGERS fill:#e3f2fd,stroke:#1976d2,stroke-width:2px,color:#000
    style SETUP fill:#e3f2fd,stroke:#1976d2,stroke-width:2px,color:#000
    style CACHEABLE fill:#e3f2fd,stroke:#1976d2,stroke-width:2px,color:#000
    style CACHEPUT fill:#e3f2fd,stroke:#1976d2,stroke-width:2px,color:#000
    style CACHEEVICT fill:#e3f2fd,stroke:#1976d2,stroke-width:2px,color:#000
    style CACHING fill:#e3f2fd,stroke:#1976d2,stroke-width:2px,color:#000
    style TTL fill:#e3f2fd,stroke:#1976d2,stroke-width:2px,color:#000
    style PRACTICES fill:#e3f2fd,stroke:#1976d2,stroke-width:2px,color:#000
    style PITFALLS fill:#e3f2fd,stroke:#1976d2,stroke-width:2px,color:#000
    style MONITORING fill:#e3f2fd,stroke:#1976d2,stroke-width:2px,color:#000
    style EXAMPLE fill:#e3f2fd,stroke:#1976d2,stroke-width:2px,color:#000
    style QUICK fill:#e3f2fd,stroke:#1976d2,stroke-width:2px,color:#000
    style FLOW fill:#e3f2fd,stroke:#1976d2,stroke-width:2px,color:#000
    class A1,A2,B1,B2,B3,B4,B5,B6,C1,C2,C3,C4,C5,D1,D2,D3,D4,E1,E2,E3,E4,F1,F2,G1,G2,G3,H1,I1,I2,I3,I4,J1,J2,J3,J4,J5,K1,K2,K3,K4,K5,K6,L1,L2,L3,M1,N1,N2,N3,O1,O2,O3,O4,O5,O6 card
    class K1,K2,K3,K4,K5,K6 warning
    class J1,J2,J3,J4,J5 success
    class I1,I2,I3,I4 note
```