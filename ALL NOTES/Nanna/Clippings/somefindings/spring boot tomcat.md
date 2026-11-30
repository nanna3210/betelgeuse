---
notion_page_id: 3f5db6aa-17a8-8114-8ab7-ed22c94d5293
---
Yes, exactly! 🔥

If you're **not using Spring Boot**, but just using **classic Spring (like Spring MVC, Spring Core, etc.)**, then:

---

### ✅ You **must install** a separate servlet container like **Apache Tomcat**, Jetty, or any other server **yourself**.

---

### 🔍 Why?

Because **classic Spring apps are usually packaged as `.war` files**, which need to be **deployed into an application server** like Tomcat to run.

Unlike Spring Boot, which embeds the server and runs standalone, regular Spring apps are:

- Not standalone
    
- Dependent on an external servlet container to run the app
    

---

### 🛠️ Example: Dockerfile for classic Spring (non-Boot) app

Assume you built a `.war` file named `myapp.war` using Maven or Gradle.

```Dockerfile
FROM tomcat:9.0

COPY target/myapp.war /usr/local/tomcat/webapps/

EXPOSE 8080
```

This setup:

- Uses the official `tomcat` Docker image
    
- Copies the WAR into `webapps/`, which Tomcat auto-deploys
    
- Starts Tomcat and runs your app
    

---


```dockerfile
FROM tomcat:9.0  
COPY target/myapp.war /usr/local/tomcat/webapps/  
EXPOSE 8080
```
  is the **traditional Java EE / WAR deployment model**, while **Spring Boot** usually follows a different approach.

## 1. Traditional WAR Deployment

### Build

```text
mvn package
Produces:
target/  
└── myapp.war  
```


### Deployment

You deploy the WAR into an **external Tomcat**:

```dockerfile
FROM tomcat:9.0  
COPY target/myapp.war /usr/local/tomcat/webapps/
```
### Runtime Flow

```
Application  
|  
v  
myapp.war  
|  
v  
External Tomcat  
|  
v  
Docker Container
```
Tomcat already exists and loads your application.

---

## 2. Spring Boot Deployment

Spring Boot typically uses an **embedded Tomcat**.

### Build
```text
mvn package
Produces:
target/  
└── myapp.jar
```

### Dockerfile

```dockerfile
FROM eclipse-temurin:17  
COPY target/myapp.jar app.jar  
ENTRYPOINT ["java","-jar","app.jar"]
```

### Runtime Flow

```
Application  
|  
v  
myapp.jar  
|  
+--> Embedded Tomcat  
|  
v  
Docker Container
```

The Tomcat server is packaged **inside the JAR**.

---

# Key Differences

|Feature|Traditional WAR|Spring Boot JAR|
|---|---|---|
|Tomcat location|Separate/external|Embedded|
|Artifact|`.war`|`.jar`|
|Deployment|Copy to Tomcat|Run `java -jar`|
|Docker image|Needs Tomcat image|Only JDK image|
|Startup|Tomcat starts app|App starts Tomcat|
|Port config|Tomcat config|`server.port`|
|Simplicity|More setup|Much simpler|

---

# What's Inside a Spring Boot JAR?

A Spring Boot executable JAR contains:

```
myapp.jar  
├── classes  
├── dependencies  
├── embedded tomcat  
└── Spring Boot launcher
Running:
java -jar myapp.jar
automatically:
1. Starts Spring Boot
2. Starts embedded Tomcat
3. Deploys your application
4. Opens port 8080
No separate Tomcat installation is required.
```

---



# Why is Embedded Tomcat Popular in Microservices?

```
For each service:
Service A -> app.jar  
Service B -> app.jar  
Service C -> app.jar
Each service is self-contained.
```

Benefits:

- Easier Dockerization
- Easier Kubernetes deployment
- No shared application server
- Version isolation
- Simpler CI/CD pipelines

```dockerfile
FROM eclipse-temurin:17  
COPY target/myapp.jar app.jar  
ENTRYPOINT ["java","-jar","app.jar"]
```
  
Let's break it down line by line.

### 1. `FROM eclipse-temurin:17`

FROM eclipse-temurin:17  
This means:
> Start with a base Docker image that already has Java 17 installed.
Equivalent to:
Linux OS  
+  
Java 17
Without this line, Docker would have no JVM to run your Spring Boot application.

---

### 2. `COPY target/myapp.jar app.jar`

COPY target/myapp.jar app.jar
Suppose Maven built:
target/  
└── myapp.jar
Docker copies that JAR into the container:
Container  
├── app.jar  
└── Java 17
So your application now exists inside the Docker image.

---

### 3. `ENTRYPOINT ["java","-jar","app.jar"]`

ENTRYPOINT ["java","-jar","app.jar"]
This is the command automatically executed when the container starts.
Equivalent to running:
java -jar app.jar
Spring Boot then:
1. Starts the JVM
2. Loads the Spring Boot application
3. Starts embedded Tomcat
4. Opens port 8080
5. Starts accepting HTTP requests

---

## What happens internally?

When you run:
docker run myapp
Docker performs:
Start Container  
|  
v  
java -jar app.jar  
|  
v  
Spring Boot Starts  
|  
v  
Embedded Tomcat Starts  
|  
v  
Listening on :8080

---

## Compare with your WAR example

### Traditional Tomcat

FROM tomcat:9.0  
COPY target/myapp.war /usr/local/tomcat/webapps/
Flow:
Container  
|  
+--> Tomcat installed already  
|  
+--> Deploy myapp.war

Tomcat starts first and then loads your application.

---

### Spring Boot

```dockerfile
FROM eclipse-temurin:17  
COPY target/myapp.jar app.jar  
ENTRYPOINT ["java","-jar","app.jar"]
```
Flow:
Container  
|  
+--> Java  
|  
+--> Spring Boot JAR  
|  
+--> Embedded Tomcat

Your application itself starts Tomcat.

---



For a **single application running in Docker**, the difference may seem very small.

### WAR approach

```dockerfile
FROM tomcat:9.0  
COPY myapp.war /usr/local/tomcat/webapps/
```

### Spring Boot JAR approach

```dockerfile
FROM eclipse-temurin:17  
COPY myapp.jar app.jar  
ENTRYPOINT ["java","-jar","app.jar"]
```

From a Docker user's perspective, both are:
Build image  
Run container  
Application starts
So you can argue:
> "Both are equally easy."
And for a small project, that's mostly true.

---

## Where Spring Boot gains an advantage

Imagine 10 microservices.

### WAR deployment

Service A -> Tomcat 9  
Service B -> Tomcat 9  
Service C -> Tomcat 9  
...
Every service depends on a Tomcat installation.
If tomorrow:
Tomcat 9 → Tomcat 10
you need to ensure compatibility.

---

### Spring Boot JAR

service-a.jar  
service-b.jar  
service-c.jar
Each application carries its own embedded Tomcat version.
service-a  
└── Tomcat 9.0.82  
service-b  
└── Tomcat 10  
service-c  
└── Netty
No shared dependency exists.
This isolation is very useful in microservice environments.

---

## Another advantage: Local development

### Traditional WAR

You often need:
Build WAR  
Deploy to Tomcat  
Start Tomcat
### Spring Boot
mvn spring-boot:run
or
java -jar app.jar
That's it.
No separate server installation.

---

## Why companies used WAR historically

Back in the day, organizations had huge servers:
Tomcat  
├── HR.war  
├── Payroll.war  
├── Inventory.war  
└── Sales.war
A single Tomcat hosted many applications.
This saved hardware resources when servers were expensive.

---

## Why modern systems prefer JAR

With Docker and Kubernetes:
Container 1 -> Service A  
Container 2 -> Service B  
Container 3 -> Service C
Each container runs exactly one application.
So the old benefit of sharing a Tomcat server largely disappears.
That's why Spring Boot's embedded server model became popular.

---
LEGACY 

```mermaid
flowchart TD  
Dev[Developer]  
Maven[Maven/Gradle Build]  
War[myapp.war]  
DockerImage[Tomcat Docker Image]  
Tomcat[External Tomcat]  
Request[HTTP Request]  
App[Spring MVC Application]  
Response[HTTP Response]  
Dev --> Maven  
Maven --> War  
War --> DockerImage  
DockerImage --> Tomcat  
Request --> Tomcat  
Tomcat --> App  
App --> Tomcat  
Tomcat --> Response
```

Spring Boot JAR + Embedded Tomcat
________________________________________
+++++++++++++++++++++++

```mermaid  

flowchart TD  

User[Browser Client]  

  

subgraph Docker Container  

JVM[Java 17 JVM]  

App[Spring Boot App]  

Tomcat[Embedded Tomcat]  

end  

  

User -->|HTTP Request| Tomcat  

Tomcat --> App  

App --> Tomcat  

Tomcat -->|HTTP Response| User  

  

JVM --> App  

```

COMPARISON _____________



```mermaid
flowchart LR  

  

subgraph Traditional  

A1[myapp.war]  

A2[External Tomcat]  

A3[Application Runs]  

  

A1 --> A2 --> A3  

end  

  

subgraph SpringBoot  

B1[myapp.jar]  

B2[Embedded Tomcat Inside JAR]  

B3[Application Runs]  

  

B1 --> B2 --> B3  

end
```