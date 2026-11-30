---
notion_page_id: 3f5db6aa-17a8-81a1-94fd-fad84fd69ba3
---
Good catch 🚀 Let’s clarify how Jib handles the **`<to><image>...</image>`** target.

---

### Your config

```xml
<to>
    <image>eazybytes/${project.artifactId}:s7</image>
</to>
```

This means Jib will build an image called, for example:

```
eazybytes/accounts-service:s7
```

---

### Where does Jib push it?

That depends on **whether you configured a registry or not**:

1. **If you specify a full registry path**  
    Example:
    
    ```xml
    <image>gcr.io/my-project/accounts-service:s7</image>
    ```
    
    → Jib will build and push the image to **Google Container Registry**.
    
    Or:
    
    ```xml
    <image>docker.io/nanna/accounts-service:s7</image>
    ```
    
    → Jib will push to **Docker Hub** (under user `nanna`).
    
    Or:
    
    ```xml
    <image>registry.gitlab.com/mygroup/myapp:s7</image>
    ```
    
    → Jib will push to **GitLab registry**.
    

---

2. **If you only give a name without registry (your case: `eazybytes/...`)**
    
    - By default, Jib assumes it’s **Docker Hub**.
        
    - So your image is **tagged for Docker Hub repo `eazybytes/accounts-service:s7`**.
        
    - But ⚠️ it won’t actually succeed unless you’re logged in to Docker Hub (`docker login`) and that repo exists under your account/org.
        

---

3. **If you want it only in your local Docker daemon**  
    Instead of `jib:build`, you should run:
    
    ```bash
    mvn compile jib:dockerBuild
    ```
    
    That will build the image directly into your **local Docker engine** (no push to remote).  
    Then you’ll see it with:
    
    ```bash
    docker images
    ```
    
    Example output:
    
    ```
    REPOSITORY                TAG   IMAGE ID      CREATED          SIZE
    eazybytes/accounts-service  s7   123abc456def  About a minute ago  220MB
    ```
    

---

✅ **So in your case:**

- With `<image>eazybytes/${project.artifactId}:s7</image>` and `jib:build`, Jib tries to push to **Docker Hub under the `eazybytes` account**.
    
- With `jib:dockerBuild`, it just builds it locally under the same name.
    

---

👉 Do you want me to show you how to configure Jib so that it **always builds locally** (no push to Docker Hub) unless you explicitly set a registry?