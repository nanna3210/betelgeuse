---
notion_page_id: 3f5db6aa-17a8-8123-ba29-f955c7eb2fdd
---
Yes! You can **push a Docker image to JFrog Artifactory (Nexus Repository Manager)** just like you would with Docker Hub or AWS ECR. Here’s how you can do it:

---

## **🔹 Steps to Push a Docker Image to JFrog Artifactory (Nexus)**

### **1️⃣ Login to JFrog Artifactory**

First, you need to authenticate with your JFrog Artifactory using your username and password or an API key.

```bash
docker login <jfrog_url> -u <username> -p <password>
```

Or, if you are using an API key:

```bash
docker login <jfrog_url> -u <username> -p <your_api_key>
```

---

### **2️⃣ Tag the Docker Image**

Docker requires the image to be tagged with the repository URL before pushing it.

**🔹 Example for Artifactory:**

```bash
docker tag myapp:latest <jfrog_url>/docker-local/myapp:latest
```

If you’re using Nexus, the structure will be similar:

```bash
docker tag myapp:latest <nexus_url>/repository/docker-hosted/myapp:latest
```

---

### **3️⃣ Push the Docker Image**

Now, push the image to your repository.

For **JFrog Artifactory**:

```bash
docker push <jfrog_url>/docker-local/myapp:latest
```

For **Nexus Repository Manager**:

```bash
docker push <nexus_url>/repository/docker-hosted/myapp:latest
```

---

## **🔹 Automating with Jenkins**

If you want to **push Docker images to JFrog from a Jenkins pipeline**, modify your `Jenkinsfile` like this:

```groovy
pipeline {
    agent any
    environment {
        ARTIFACTORY_URL = 'https://your-artifactory-url'
        ARTIFACTORY_REPO = 'docker-local'
        DOCKER_IMAGE = 'myapp:latest'
    }
    stages {
        stage('Build Docker Image') {
            steps {
                sh 'docker build -t myapp:latest .'
            }
        }
        stage('Login to JFrog Artifactory') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'artifactory-credentials', usernameVariable: 'ARTIFACTORY_USER', passwordVariable: 'ARTIFACTORY_PASS')]) {
                    sh 'docker login $ARTIFACTORY_URL -u $ARTIFACTORY_USER -p $ARTIFACTORY_PASS'
                }
            }
        }
        stage('Push Docker Image') {
            steps {
                sh '''
                docker tag myapp:latest $ARTIFACTORY_URL/$ARTIFACTORY_REPO/myapp:latest
                docker push $ARTIFACTORY_URL/$ARTIFACTORY_REPO/myapp:latest
                '''
            }
        }
    }
}
```

---

## **🔹 Verify the Image in JFrog**

After pushing the image, go to **JFrog Artifactory → Docker Repository** and verify the image is there.

Let me know if you need help configuring JFrog or Nexus in more detail! 🚀