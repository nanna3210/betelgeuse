---
notion_page_id: 3f5db6aa-17a8-81ac-915c-e11af2000e31
---
Great question 👍 You’ve hit on the **two main ways Jib builds container images**:

---

### 🔹 1. `mvn compile jib:build`

- **Where the image goes:** Pushes your built image **directly to a remote container registry** (like Docker Hub, GCR, ECR, or any registry you configured).
    
- **Requires:** Access (credentials) to that registry.
    
- **Use case:**
    
    - When you want to deploy to Kubernetes, cloud services, or share your image with others.
        
    - CI/CD pipelines (Jenkins, GitHub Actions, etc.) typically use this.
        

Example:

```bash
mvn compile jib:build -Dimage=nannadash/my-app:s1
```

👉 After this, the image will be available in the registry (`docker pull nannadash/my-app:s1`).

---

### 🔹 2. `mvn compile jib:dockerBuild`

- **Where the image goes:** Builds the image and loads it into your **local Docker daemon**.
    
- **Requires:** Docker installed and running, accessible via `docker` CLI.
    
- **Use case:**
    
    - When you want to run the container **locally** with `docker run ...`.
        
    - Great for local testing without pushing to a registry.
        

Example:

```bash
mvn compile jib:dockerBuild -Dimage=my-app:s1
docker run -p 8080:8080 my-app:s1
```

---

### 🔑 Key Difference

- `jib:build` → **pushes to remote registry** (no Docker daemon needed).
    
- `jib:dockerBuild` → **loads into local Docker** (must have Docker installed).
    

---

⚡ Pro tip: Jib is smart — it avoids a big `docker build` by directly building layers and pushing them. That’s why your **subsequent builds are much faster** than the first one.

👉 Do you want me to give you a comparison with a **Dockerfile-based build** too, so you see why Jib is considered more efficient?

Exactly ✅

When you use **`mvn compile jib:build`**:

- Jib builds your container image in **pure Java**, without using Docker.
    
- It then **pushes the image directly to your container registry** (Docker Hub, GCR, ECR, ACR, etc.).
    
- So, you **do not need Docker installed locally** at all.
    

That’s one of the biggest advantages of Jib 🚀 — especially in CI/CD environments (like Jenkins, GitHub Actions, GitLab CI) where you may not want to install Docker or deal with Docker-in-Docker.

---

On the other hand:

- **`mvn compile jib:dockerBuild`** → does need Docker, because it pushes the image into your **local Docker daemon** so you can run `docker run ...`.
    

---

👉 Quick summary:

- **`jib:build`** → No local Docker required, pushes to remote registry.
    
- **`jib:dockerBuild`** → Requires local Docker, loads into local Docker daemon.
    

	Do you want me to also show you **how to configure your Maven `pom.xml`** so that `jib:build` knows _which registry_ to push to (e.g., Docker Hub vs private registry)?