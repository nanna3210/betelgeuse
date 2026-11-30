---
notion_page_id: 3f5db6aa-17a8-81c8-abaf-f98f9b80642d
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

### 🚀 Summary

|Use Case|Needs Separate Tomcat?|Output File|Deployment Style|
|---|---|---|---|
|Spring Boot|❌ No|`.jar`|Self-contained, embedded|
|Spring (non-Boot)|✅ Yes|`.war`|Deployed into Tomcat|

---

Want me to show you how to generate the WAR file with Maven too?