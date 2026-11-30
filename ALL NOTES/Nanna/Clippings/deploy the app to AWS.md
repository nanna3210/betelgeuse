---
notion_page_id: 3f5db6aa-17a8-81c2-8a8e-e2ac9e863074
---
You can deploy your Spring Boot application to an **AWS EC2 instance** using **Jenkins with SSH Agent** by following these steps:

---

## **1️⃣ Install and Configure SSH Agent Plugin in Jenkins**

1. Open **Jenkins Dashboard** → **Manage Jenkins** → **Manage Plugins**.
    
2. Go to the **Available Plugins** tab and search for **SSH Agent Plugin**.
    
3. Install it and restart Jenkins.
    

---

## **2️⃣ Add SSH Key to Jenkins Credentials**

1. Go to **Jenkins Dashboard** → **Manage Jenkins** → **Manage Credentials**.
    
2. Under **Global credentials**, click **Add Credentials**.
    
3. Select:
    
    - **Kind** → SSH Username with Private Key.
        
    - **ID** → `aws-ssh-key` (you will use this in your Jenkinsfile).
        
    - **Username** → Your EC2 user (default: `ec2-user` for Amazon Linux).
        
    - **Private Key** → Select **Enter Directly** and paste your private key (`~/.ssh/id_rsa` from your local machine).
        
4. Click **Save**.
    

---

## **3️⃣ Ensure EC2 Security Group Allows SSH**

1. Open **AWS EC2 Console** → **Security Groups**.
    
2. Edit inbound rules:
    
    - Add **port 22** with **source = Jenkins server’s IP**.
        
3. Click **Save**.
    

---

## **4️⃣ Create Jenkinsfile for SSH Deployment**

Modify your `Jenkinsfile` as follows:

```groovy
pipeline {
    agent any

    tools {
        maven 'M2_HOME'
        jdk 'JAVA_HOME'
    }

    environment {
        SONAR_HOST_URL = 'https://your-ngrok-url.ngrok-free.app'
        SONAR_LOGIN_TOKEN = credentials('sonar-token')
    }

    stages {
        stage('Checkout Source Code') {
            steps {
                git branch: 'main', url: 'https://github.com/nanna3210/demoAppSpring.git'
            }
        }

        stage('Build & Test') {
            steps {
                sh 'mvn clean package'
            }
        }

        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('SonarQube') {
                    sh "mvn sonar:sonar -Dsonar.projectKey=myproject -Dsonar.host.url=$SONAR_HOST_URL -Dsonar.login=$SONAR_LOGIN_TOKEN"
                }
            }
        }

        stage('Deploy to AWS EC2') {
            steps {
                sshagent(credentials: ['aws-ssh-key']) {
                    sh '''
                    scp -o StrictHostKeyChecking=no target/demoAppSpring.jar ec2-user@your-ec2-ip:/home/ec2-user/
                    ssh -o StrictHostKeyChecking=no ec2-user@your-ec2-ip "sudo nohup java -jar /home/ec2-user/demoAppSpring.jar > app.log 2>&1 &"
                    '''
                }
            }
        }
    }
}
```

---

## **5️⃣ Configure Jenkins Job**

1. Create a **Freestyle or Pipeline Job** in Jenkins.
    
2. Use the above **Jenkinsfile** if using a pipeline.
    
3. Click **Build Now** to trigger the pipeline.
    

---

## **6️⃣ Verify Deployment**

1. SSH into your EC2 instance:
    
    ```bash
    ssh ec2-user@your-ec2-ip
    ```
    
2. Check if the application is running:
    
    ```bash
    ps aux | grep java
    ```
    
3. View logs:
    
    ```bash
    tail -f app.log
    ```
    
4. Access the app via:
    
    ```bash
    http://your-ec2-ip:8080
    ```
    

---

## **💡 Troubleshooting**

- **Permission Denied?** Ensure Jenkins has access to the SSH key.
    
- **App Not Running?** Check logs using `tail -f app.log`.
    
- **Port 8080 Blocked?** Update EC2 **security group** to allow traffic on **port 8080**.
    

---

🚀 **Now your Spring Boot app is deployed on AWS EC2 using Jenkins with SSH Agent!** Let me know if you need help! 🎯

### **Deploy Spring Boot App to Dev & Test Environments on AWS EC2 using Jenkins SSH Agent**

Now, let’s enhance your **Jenkinsfile** to deploy your Spring Boot application to **two environments**:

- **Dev Environment** (`dev-ec2-ip`)
    
- **Test Environment** (`test-ec2-ip`)
    

---

## **📝 1. Update Jenkinsfile to Deploy to Dev & Test**

Modify your `Jenkinsfile` to include **conditional deployment** based on the selected environment.

```groovy
pipeline {
    agent any

    tools {
        maven 'M2_HOME'
        jdk 'JAVA_HOME'
    }

    environment {
        SONAR_HOST_URL = 'https://your-ngrok-url.ngrok-free.app'
        SONAR_LOGIN_TOKEN = credentials('sonar-token')
    }

    parameters {
        choice(name: 'DEPLOY_ENV', choices: ['dev', 'test'], description: 'Choose the environment to deploy')
    }

    stages {
        stage('Checkout Source Code') {
            steps {
                git branch: 'main', url: 'https://github.com/nanna3210/demoAppSpring.git'
            }
        }

        stage('Build & Test') {
            steps {
                sh 'mvn clean package'
            }
        }

        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('SonarQube') {
                    sh "mvn sonar:sonar -Dsonar.projectKey=myproject -Dsonar.host.url=$SONAR_HOST_URL -Dsonar.login=$SONAR_LOGIN_TOKEN"
                }
            }
        }

        stage('Deploy to Dev') {
            when { expression { params.DEPLOY_ENV == 'dev' } }
            steps {
                sshagent(credentials: ['aws-ssh-key']) {
                    sh '''
                    scp -o StrictHostKeyChecking=no target/demoAppSpring.jar ec2-user@dev-ec2-ip:/home/ec2-user/
                    ssh -o StrictHostKeyChecking=no ec2-user@dev-ec2-ip "sudo nohup java -jar /home/ec2-user/demoAppSpring.jar > app.log 2>&1 &"
                    '''
                }
            }
        }

        stage('Deploy to Test') {
            when { expression { params.DEPLOY_ENV == 'test' } }
            steps {
                sshagent(credentials: ['aws-ssh-key']) {
                    sh '''
                    scp -o StrictHostKeyChecking=no target/demoAppSpring.jar ec2-user@test-ec2-ip:/home/ec2-user/
                    ssh -o StrictHostKeyChecking=no ec2-user@test-ec2-ip "sudo nohup java -jar /home/ec2-user/demoAppSpring.jar > app.log 2>&1 &"
                    '''
                }
            }
        }
    }
}
```

---

## **🛠️ 2. Configure Jenkins Job**

1. **Create a new pipeline job** in Jenkins.
    
2. **Select "This project is parameterized"** and add a:
    
    - **Choice Parameter** named `DEPLOY_ENV`
        
    - **Options: `dev`, `test`**
        
3. **Paste the updated Jenkinsfile** in the pipeline script.
    
4. **Click "Build with Parameters"** and choose:
    
    - **`dev`** for Dev Deployment
        
    - **`test`** for Test Deployment
        

---

## **📌 3. Verify Deployment on EC2**

1. SSH into your **Dev EC2 instance**:
    
    ```bash
    ssh ec2-user@dev-ec2-ip
    tail -f /home/ec2-user/app.log
    ```
    
2. SSH into your **Test EC2 instance**:
    
    ```bash
    ssh ec2-user@test-ec2-ip
    tail -f /home/ec2-user/app.log
    ```
    
3. **Access the application in the browser**:
    
    ```
    http://dev-ec2-ip:8080
    http://test-ec2-ip:8080
    ```
    

---

### **🚀 Now you can deploy your Spring Boot app to Dev & Test environments using Jenkins!**

Let me know if you need any modifications! 🎯

### **How Can Dev & Test Environments Run on the Same Port (8080)?**

You **cannot** run two applications on the same port (8080) on the same EC2 instance. However, there are **three solutions** to handle this:

---

## **Solution 1️⃣: Use Different Ports (Recommended)**

Modify the `application.properties` (or `application.yml`) for each environment to use a **different port**.

### **Modify `application.properties` for Dev & Test**

In `src/main/resources/`, create separate environment-specific files:

- **Dev (`application-dev.properties`)**
    
    ```properties
    server.port=8081
    ```
    
- **Test (`application-test.properties`)**
    
    ```properties
    server.port=8082
    ```
    

### **Modify Jenkinsfile to Run with the Profile**

Update the **Jenkinsfile**:

```groovy
stage('Deploy to Dev') {
    when { expression { params.DEPLOY_ENV == 'dev' } }
    steps {
        sshagent(credentials: ['aws-ssh-key']) {
            sh '''
            scp -o StrictHostKeyChecking=no target/demoAppSpring.jar ec2-user@dev-ec2-ip:/home/ec2-user/
            ssh -o StrictHostKeyChecking=no ec2-user@dev-ec2-ip "sudo nohup java -jar /home/ec2-user/demoAppSpring.jar --spring.profiles.active=dev > app.log 2>&1 &"
            '''
        }
    }
}

stage('Deploy to Test') {
    when { expression { params.DEPLOY_ENV == 'test' } }
    steps {
        sshagent(credentials: ['aws-ssh-key']) {
            sh '''
            scp -o StrictHostKeyChecking=no target/demoAppSpring.jar ec2-user@test-ec2-ip:/home/ec2-user/
            ssh -o StrictHostKeyChecking=no ec2-user@test-ec2-ip "sudo nohup java -jar /home/ec2-user/demoAppSpring.jar --spring.profiles.active=test > app.log 2>&1 &"
            '''
        }
    }
}
```

**✅ Now:**

- Dev runs on `http://dev-ec2-ip:8081`
    
- Test runs on `http://test-ec2-ip:8082`
    

---

## **Solution 2️⃣: Run on Different EC2 Instances**

If you **must use port 8080**, you can deploy Dev and Test environments on **separate EC2 instances**.

1. **Provision two EC2 instances**:
    
    - Dev: `dev-ec2-ip`
        
    - Test: `test-ec2-ip`
        
2. Deploy each app **to its respective instance**.
    

**✅ Now:**

- Dev (`http://dev-ec2-ip:8080`)
    
- Test (`http://test-ec2-ip:8080`)
    

---

## **Solution 3️⃣: Use Docker with Different Containers**

If you **must** run both environments on the **same EC2 instance**, you can use Docker.

### **Modify Jenkinsfile to Use Docker**

```groovy
stage('Deploy to Dev') {
    when { expression { params.DEPLOY_ENV == 'dev' } }
    steps {
        sshagent(credentials: ['aws-ssh-key']) {
            sh '''
            scp -o StrictHostKeyChecking=no target/demoAppSpring.jar ec2-user@aws-ec2-ip:/home/ec2-user/
            ssh -o StrictHostKeyChecking=no ec2-user@aws-ec2-ip "docker run -d -p 8081:8080 --name dev-app demo-app"
            '''
        }
    }
}

stage('Deploy to Test') {
    when { expression { params.DEPLOY_ENV == 'test' } }
    steps {
        sshagent(credentials: ['aws-ssh-key']) {
            sh '''
            scp -o StrictHostKeyChecking=no target/demoAppSpring.jar ec2-user@aws-ec2-ip:/home/ec2-user/
            ssh -o StrictHostKeyChecking=no ec2-user@aws-ec2-ip "docker run -d -p 8082:8080 --name test-app demo-app"
            '''
        }
    }
}
```

Now, both apps run on:

- `http://aws-ec2-ip:8081` (Dev)
    
- `http://aws-ec2-ip:8082` (Test)
    

---

### **🔹 Which Option is Best?**

|Option|When to Use?|Pros|Cons|
|---|---|---|---|
|**Solution 1: Different Ports**|If modifying the application is okay|Easy, no extra costs|Requires port management|
|**Solution 2: Separate EC2 Instances**|If each environment needs its own machine|No conflicts, scalable|More expensive|
|**Solution 3: Docker**|If you prefer containerization|Efficient resource use|Requires Docker knowledge|

---

**✅ Recommended:**

- **Use different ports (`Solution 1`)** if modifying the app is acceptable.
    
- **Use separate EC2 instances (`Solution 2`)** if each environment needs isolation.
    

Let me know what works best for you! 🚀