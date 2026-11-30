---
notion_page_id: 3f5db6aa-17a8-8120-ae95-eb81b29b552b
---
igh Contention Kya Hai?High contention tab hota hai jab multiple threads ek hi resource (jaise tumhara lock object) ko access karne ki koshish karte hain, lekin synchronized block ki wajah se sirf ek thread hi us resource ko use kar sakta hai. Baaki threads queue mein wait karte hain, jo delays aur slow performance ka kaaran banta hai.Tumhare code mein:

- synchronized (lock) block har request ko 5 seconds ke liye lock hold karne deta hai (Thread.sleep(5000) ki wajah se).
- Agar 10 threads ek saath aaye, toh pehla thread 5 seconds lega, doosra 10 seconds, teesra 15 seconds, aur aise hi. Yeh high contention hai.

---

Mermaid Sequence DiagramYeh diagram dikhayega kaise 3 clients (C1, C2, C3) /process endpoint pe requests bhejte hain, aur kaise threads lock contention ka saamna karte hain.

```mermaid
sequenceDiagram
    participant C1 as Client 1
    participant C2 as Client 2
    participant C3 as Client 3
    participant S as Spring Server
    participant T1 as Thread 1
    participant T2 as Thread 2
    participant T3 as Thread 3
    participant L as Lock

    C1->>S: GET /process
    C2->>S: GET /process
    C3->>S: GET /process

    S->>T1: Assign Thread 1
    S->>T2: Assign Thread 2
    S->>T3: Assign Thread 3

    T1->>L: Request Lock
    L-->>T1: Lock Acquired
    T1->>T1: Process (5s sleep)
    T2->>L: Request Lock
    L-->>T2: Wait (Blocked)
    T3->>L: Request Lock
    L-->>T3: Wait (Blocked)

    T1-->>L: Release Lock
    T1-->>S: Response: "Processed by T1"
    S-->>C1: Response

    T2->>L: Lock Acquired
    T2->>T2: Process (5s sleep)
    T2-->>L: Release Lock
    T2-->>S: Response: "Processed by T2"
    S-->>C2: Response

    T3->>L: Lock Acquired
    T3->>T3: Process (5s sleep)
    T3-->>L: Release Lock
    T3-->>S: Response: "Processed by T3"
    S-->>C3: Response
```
Diagram Explanation (Hindi Mein)Yeh sequence diagram high contention ko step-by-step dikhata hai:

1. Clients Requests Bhejte Hain:
    - Client 1 (C1), Client 2 (C2), aur Client 3 (C3) ek saath GET /process request bhejte hain Spring Server (S) ko.
2. Server Threads Assign Karta Hai:
    - Server har request ke liye ek thread assign karta hai: Thread 1 (T1), Thread 2 (T2), aur Thread 3 (T3).
3. Lock ke liye Competition:
    - T1 pehle lock ko request karta hai aur acquire kar leta hai (Lock Acquired).
    - T1 5 seconds ke liye process karta hai (Thread.sleep(5000)).
    - T2 aur T3 bhi lock ko request karte hain, lekin woh BLOCKED state mein chala jata hai kyunki T1 ne lock hold kiya hua hai.
4. Lock Release aur Sequential Processing:
    - 5 seconds baad, T1 lock release karta hai aur response bhejta hai (Processed by T1).
    - Ab T2 lock acquire karta hai, 5 seconds process karta hai, aur response bhejta hai.
    - Phir T3 lock acquire karta hai, aur yeh process repeat hota hai.
5. Contention ka Effect:
    - C1 ko response 5 seconds mein milta hai.
    - C2 ko response 10 seconds mein milta hai (5s T1 ke liye + 5s apne liye).
    - C3 ko response 15 seconds mein milta hai (5s T1 ke liye + 5s T2 ke liye + 5s apne liye).
    - Yeh sequential delay high contention ka result hai.

Visual Insight:

- Diagram mein dikhta hai kaise T2 aur T3 wait karte hain jab T1 lock hold karta hai.
- Yeh staircase pattern (5s, 10s, 15s) contention ka proof hai.
- High Contention ke Effects

- Slow Performance: Tumhare code mein 50 requests ke liye ~250 seconds (50 x 5s) lagenge kyunki har thread lock ke liye wait karta hai.
- Thread Blocking: Baaki threads BLOCKED state mein rehte hain, jo server ke resources waste karta hai.
- Scalability Issue: High load (jaise 1000 requests) pe server overload ho sakta hai.

---

High Contention ka Solution (Diagram ke Context Mein)Main pehle bataye solutions ko diagram ke saath map karta hoon:1. Synchronized Block Hatao

- Kya Hoga?: Agar synchronized (lock) hata do, toh T1, T2, aur T3 ek saath process karenge bina lock ke liye wait kiye.
```mermaid
sequenceDiagram
    participant C1 as Client 1
    participant C2 as Client 2
    participant C3 as Client 3
    participant S as Spring Server
    participant T1 as Thread 1
    participant T2 as Thread 2
    participant T3 as Thread 3

    C1->>S: GET /process
    C2->>S: GET /process
    C3->>S: GET /process

    S->>T1: Assign Thread 1
    S->>T2: Assign Thread 2
    S->>T3: Assign Thread 3

    T1->>T1: Process (5s sleep)
    T2->>T2: Process (5s sleep)
    T3->>T3: Process (5s sleep)

    T1-->>S: Response: "Processed by T1"
    S-->>C1: Response
    T2-->>S: Response: "Processed by T2"
    S-->>C2: Response
    T3-->>S: Response: "Processed by T3"
    S-->>C3: Response
```
- - Change: Koi lock nahi hai, toh sab threads parallel mein process karte hain.
    - Result: Sab requests ~5 seconds mein complete honge.

2. Asynchronous Processing (CompletableFuture)

- Kya Hoga?: Requests background threads mein chalenge, aur lock contention nahi hoga.
- New Diagram:
```mermaid
sequenceDiagram
    participant C1 as Client 1
    participant C2 as Client 2
    participant C3 as Client 3
    participant S as Spring Server
    participant T1 as Main Thread 1
    participant T2 as Main Thread 2
    participant T3 as Main Thread 3
    participant BT1 as Background Thread 1
    participant BT2 as Background Thread 2
    participant BT3 as Background Thread 3

    C1->>S: GET /process
    C2->>S: GET /process
    C3->>S: GET /process

    S->>T1: Assign Main Thread 1
    S->>T2: Assign Main Thread 2
    S->>T3: Assign Main Thread 3

    T1->>BT1: Delegate to Background Thread 1
    T2->>BT2: Delegate to Background Thread 2
    T3->>BT3: Delegate to Background Thread 3

    BT1->>BT1: Process (5s sleep)
    BT2->>BT2: Process (5s sleep)
    BT3->>BT3: Process (5s sleep)

    BT1-->>S: Response: "Processed by BT1"
    S-->>C1: Response
    BT2-->>S: Response: "Processed by BT2"
    S-->>C2: Response
    BT3-->>S: Response: "Processed by BT3"
    S-->>C3: Response
```

- - Change: CompletableFuture background threads (BT1, BT2, BT3) mein kaam karta hai, aur main threads block nahi hote.
    - Result: Sab requests ~5 seconds mein complete honge.

3. Fine-Grained Locking

- Kya Hoga?: Sirf critical section (jaise counter update) ko lock karo, baaki kaam lock ke bahar karo.
- New Diagram:
```mermaid
sequenceDiagram
    participant C1 as Client 1
    participant C2 as Client 2
    participant C3 as Client 3
    participant S as Spring Server
    participant T1 as Thread 1
    participant T2 as Thread 2
    participant T3 as Thread 3
    participant L as Lock

    C1->>S: GET /process
    C2->>S: GET /process
    C3->>S: GET /process

    S->>T1: Assign Thread 1
    S->>T2: Assign Thread 2
    S->>T3: Assign Thread 3

    T1->>L: Request Lock
    L-->>T1: Lock Acquired
    T1->>T1: Update Counter (0.01s)
    T1-->>L: Release Lock
    T1->>T1: Process (5s sleep)

    T2->>L: Request Lock
    L-->>T2: Lock Acquired
    T2->>T2: Update Counter (0.01s)
    T2-->>L: Release Lock
    T2->>T2: Process (5s sleep)

    T3->>L: Request Lock
    L-->>T3: Lock Acquired
    T3->>T3: Update Counter (0.01s)
    T3-->>L: Release Lock
    T3->>T3: Process (5s sleep)

    T1-->>S: Response: "Processed by T1"
    S-->>C1: Response
    T2-->>S: Response: "Processed by T2"
    S-->>C2: Response
    T3-->>S: Response: "Processed by T3"
    S-->>C3: Response
```

- Change: Lock sirf counter update ke liye hai, jo milliseconds mein complete hota hai. Thread.sleep lock ke bahar hai, toh threads parallel mein process karte hain.
- Result: Sab requests ~5 seconds mein complete honge.
Testing aur VisualizationHigh contention ko test aur visualize karne ke liye:

1. JMeter:
    - 10-50 threads ke saath test karo.
    - Response Time Graph mein staircase pattern (5s, 10s, 15s, ...) dikhega original code ke saath.
    - Async ya fine-grained locking ke saath flat response times (~5s) dikhenge.
2. VisualVM:
    - jvisualvm run karo.
    - Threads tab mein dekho kaise original code mein threads BLOCKED state mein wait karte hain, aur solutions ke saath yeh kam hota hai.
3. Logs:
    - Original code ke logs mein 5-second gaps dikhenge.
    - Async code ke logs mein parallel processing dikhega.

---

Kya Karo?

1. Async Code Try Karo:
    - Upar wala CompletableFuture wala code use karo.
    - PowerShell script se 10 requests bhejo aur dekho total time ~5 seconds hota hai.
2. Mermaid Diagram Dekho:
    - Upar wale Mermaid code ko [Mermaid Live Editor](https://mermaid.js.org/) pe paste karo aur visualize karo.
3. JMeter Setup Karo:
    - Simple test plan banao (10 threads, GET /process).
    - Response time graphs dekho.
4. Logs Check Karo:
    - Server logs mein contention ke gaps aur solutions ke parallel processing dekho.

Agar Samajh Na Aaye:

- Koi specific line ya part samajh nahi aa raha? Exact line batao.
- Environment details do (Windows/Linux, PowerShell version, Java version).
- Kya try karna chahte ho? Async code, JMeter, ya kuch aur?

Batao, main aur simple tareeke se guide karunga!