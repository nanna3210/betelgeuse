---
notion_page_id: 3f5db6aa-17a8-8152-ae0c-cd73dcf8c77f
---


### Client-Server Architecture mein Use Hone Wale Protocols

Client-Server architecture centralized hoti hai, jahan client request bhejta hai aur server response deta hai. Ye protocols communication ko define karte hain, jaise request-response model mein. Common protocols yeh hain (sources se verified):

1. **HTTP/HTTPS (HyperText Transfer Protocol/Secure)**:
    - Web browsing ke liye primary protocol. Client (browser) server se data mangta hai (GET, POST requests), server response bhejta hai (HTML, JSON etc.).
    - Advantages: Stateless, scalable with load balancers.
    - Udaaharan: Website load karna, API calls.
2. **FTP (File Transfer Protocol)**:
    - Files upload/download ke liye. Control aur data channels use karta hai.
    - Secure version: FTPS ya SFTP.
    - Udaaharan: Server par files transfer.
3. **SMTP (Simple Mail Transfer Protocol)**:
    - Emails bhejne ke liye. Related: POP3/IMAP emails receive karne ke liye.
    - Udaaharan: Gmail se email send.
4. **DNS (Domain Name System)**:
    - Domain names ko IP addresses mein convert karta hai.
    - Udaaharan: URL enter karne par IP resolve.
5. **SQL-based Protocols (jaise JDBC/ODBC for databases)**:
    - Database queries ke liye, jaise MySQL ya PostgreSQL servers se connect.
    - Udaaharan: App se database access.
6. **ICMP (Internet Control Message Protocol)**:
    - Network diagnostics ke liye, jaise ping commands.
    - Udaaharan: Error messages exchange.
7. **Other Protocols**:
    - SNMP: Network management.
    - SSH/Telnet: Remote access.
    - Underlying: TCP/IP sockets for reliable connection (C++ mein sockets use hote hain).

Ye protocols asymmetrical hote hain – client initiate karta hai, server wait karta hai. Client-Server mein security easy hoti hai kyunki server central hai, lekin bottleneck ban sakta hai.

### P2P (Peer-to-Peer) Architecture mein Use Hone Wale Protocols

P2P decentralized hoti hai, jahan har node client aur server dono hota hai. Resources directly share hote hain, bina central server ke. Common protocols (verified from sources):

1. **BitTorrent Protocol**:
    - File sharing ke liye. Files ko chunks mein divide karta hai, peers se download/upload.
    - Udaaharan: Torrents download.
2. **Gnutella**:
    - File searching aur sharing ke liye. Decentralized search.
    - Udaaharan: Old file-sharing networks.
3. **Kademlia (DHT - Distributed Hash Table)**:
    - Indexing aur lookup ke liye. Structured P2P mein use.
    - Udaaharan: Bitcoin ya IPFS mein.
4. **IPFS (InterPlanetary File System)**:
    - Content-addressed storage aur sharing.
    - Udaaharan: Decentralized web content.
5. **Bitcoin Protocol**:
    - Cryptocurrency transactions ke liye P2P network.
    - Udaaharan: Blockchain validation.
6. **WebRTC (Web Real-Time Communication)**:
    - Real-time audio/video/data sharing ke liye P2P protocol. Browser-based, plugin-free.
    - Kyun important: Interviewer shayad isliye poocha kyunki ye modern P2P ka prime example hai, specially video calls mein. Ye direct peer connection establish karta hai using ICE (STUN/TURN for NAT traversal), RTP/RTCP for media, SCTP for data, DTLS/SRTP for security.
    - Advantages: Low latency, secure (mandatory encryption), scalable for small groups.
    - Disadvantages: Signaling ke liye extra server (WebSocket) chahiye, large groups mein SFU/MCU hybrid use hota hai.
    - Udaaharan: Google Meet, Zoom ke backend mein WebRTC P2P use hota hai. Skype ke early versions bhi hybrid P2P the.
    - Internal Protocols: RTP (media transfer), RTCP (control), ICE (connectivity), etc.
7. **Other Protocols**:
    - Miracast/Bluetooth: Personal networks mein.
    - TLS/SSL: Secure communication ke liye.

P2P mein underlying TCP/UDP use hota hai, aur security challenging hoti hai kyunki decentralized.

### Client-Server vs P2P Protocols Comparison (Table)

|Aspect|Client-Server Protocols|P2P Protocols|
|---|---|---|
|Examples|HTTP/HTTPS, FTP, SMTP, DNS, SQL|BitTorrent, WebRTC, Gnutella, Kademlia, IPFS|
|Communication|Request-response, centralized|Direct peer-to-peer, decentralized|
|Use Cases|Web, Email, Databases|File sharing, Video calls, Blockchain|
|Advantages|Easy management, secure|Scalable, no single failure|
|Disadvantages|Server bottleneck|Security issues, complex setup|
|Security|Central authentication|Encryption like DTLS in WebRTC|