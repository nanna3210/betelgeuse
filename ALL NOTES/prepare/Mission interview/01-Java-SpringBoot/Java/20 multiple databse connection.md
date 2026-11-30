---
notion_page_id: 3f5db6aa-17a8-81aa-a04a-dd2dec6fc0f1
---
Spring Boot ke modern approach mein **multiple databases** ko configure aur use karna **without XML** (jaise persistence.xml) bilkul possible hai aur Spring ke conventions ke saath align hota hai. Isme hum **Java-based configuration** aur **Spring Data JPA** ka use karte hain, jahan har database ke liye alag-alag DataSource, EntityManagerFactory, aur JpaRepository define kiye jate hain. Main isko detail mein Hindi mein, lekin English font mein, step-by-step explain karta hoon ki multiple databases ko kaise configure aur use karenge, aur **kab**, **kaise**, **kyun**, aur **konsi cases** mein ye approach useful hai.

---

### **Spring Boot Mein Multiple Databases: Modern Approach**

Spring Boot ke modern approach mein multiple databases ko handle karne ke liye hum **Java-based configuration** ka use karte hain, aur application.properties ya application.yml se configurations inject karte hain. Ye approach XML-based persistence.xml se zyada clean, maintainable, aur Spring Boot ke philosophy ke anuroop hai. Niche step-by-step process hai ek example ke saath jisme do databases hain: ek **MySQL** (users ke liye) aur doosra **PostgreSQL** (products ke liye).

---

### **Step-by-Step Implementation**

#### **Step 1: Dependencies Add Karen**

POM.xml mein spring-boot-starter-data-jpa aur dono databases ke drivers add karen.

**POM.xml Example**:

```java 
<project xmlns="http://maven.apache.org/POM/4.0.0" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <groupId>com.example</groupId>
    <artifactId>multi-database-demo</artifactId>
    <version>0.0.1-SNAPSHOT</version>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.3.2</version>
        <relativePath/>
    </parent>
    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-jpa</artifactId>
        </dependency>
        <dependency>
            <groupId>mysql</groupId>
            <artifactId>mysql-connector-java</artifactId>
            <scope>runtime</scope>
        </dependency>
        <dependency>
            <groupId>org.postgresql</groupId>
            <artifactId>postgresql</artifactId>
            <scope>runtime</scope>
        </dependency>
    </dependencies>
</project>
```

- spring-boot-starter-data-jpa: JPA aur Hibernate ke liye.
- mysql-connector-java: MySQL database driver.
- postgresql: PostgreSQL database driver.

#### **Step 2: Application Properties Configure Karen**

application.properties ya application.yml mein dono databases ke configurations define karen. Har database ke liye alag prefix use karen taaki clarity rahe.

**application.properties Example**:
```java
# MySQL Database (Primary)
spring.datasource.primary.url=jdbc:mysql://localhost:3306/user_db
spring.datasource.primary.username=root
spring.datasource.primary.password=your_password
spring.datasource.primary.driver-class-name=com.mysql.cj.jdbc.Driver
spring.jpa.primary.properties.hibernate.dialect=org.hibernate.dialect.MySQL8Dialect
spring.jpa.primary.hibernate.ddl-auto=update

# PostgreSQL Database (Secondary)
spring.datasource.secondary.url=jdbc:postgresql://localhost:5432/product_db
spring.datasource.secondary.username=postgres
spring.datasource.secondary.password=your_password
spring.datasource.secondary.driver-class-name=org.postgresql.Driver
spring.jpa.secondary.properties.hibernate.dialect=org.hibernate.dialect.PostgreSQLDialect
spring.jpa.secondary.hibernate.ddl-auto=update
```

```java
spring:
  datasource:
    primary:
      url: jdbc:mysql://localhost:3306/user_db
      username: root
      password: your_password
      driver-class-name: com.mysql.cj.jdbc.Driver
    secondary:
      url: jdbc:postgresql://localhost:5432/product_db
      username: postgres
      password: your_password
      driver-class-name: org.postgresql.Driver
  jpa:
    primary:
      properties:
        hibernate:
          dialect: org.hibernate.dialect.MySQL8Dialect
      hibernate:
        ddl-auto: update
    secondary:
      properties:
        hibernate:
          dialect: org.hibernate.dialect.PostgreSQLDialect
      hibernate:
        ddl-auto: update
```
**Explanation**:

- spring.datasource.primary.*: MySQL database ke liye configurations.
- spring.datasource.secondary.*: PostgreSQL database ke liye configurations.
- spring.jpa.primary.* aur spring.jpa.secondary.*: Har database ke liye JPA-specific settings (jaise dialect, ddl-auto).

#### **Step 3: Entity Classes Banaye**

Har database ke liye alag-alag entity classes banaye, aur unko alag packages mein rakhein taaki Spring Boot unko sahi se scan kar sake.

**User Entity (MySQL)**:
```java
package com.example.entity.primary;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;

@Entity
public class User {
    @Id
    private Long id;
    private String name;

    // Getters and Setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
}
```
Product Entity (PostgreSQL):
```java
package com.example.entity.secondary;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;

@Entity
public class Product {
    @Id
    private Long id;
    private String productName;

    // Getters and Setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getProductName() { return productName; }
    public void setProductName(String productName) { this.productName = productName; }
}
```

- com.example.entity.primary: MySQL database ke entities ke liye package.
- com.example.entity.secondary: PostgreSQL database ke entities ke liye package.

#### **Step 4: Configuration Classes Banaye**

Har database ke liye alag-alag configuration classes banaye, jisme DataSource, EntityManagerFactory, aur TransactionManager define honge.

**Primary (MySQL) Configuration**:

```java
package com.example.config;

import com.zaxxer.hikari.HikariDataSource;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.boot.jdbc.DataSourceBuilder;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Primary;
import org.springframework.data.jpa.repository.config.EnableJpaRepositories;
import org.springframework.orm.jpa.JpaTransactionManager;
import org.springframework.orm.jpa.LocalContainerEntityManagerFactoryBean;
import org.springframework.orm.jpa.vendor.HibernateJpaVendorAdapter;

import javax.sql.DataSource;

@Configuration
@EnableJpaRepositories(
    basePackages = "com.example.repository.primary",
    entityManagerFactoryRef = "primaryEntityManagerFactory",
    transactionManagerRef = "primaryTransactionManager"
)
public class PrimaryDataSourceConfig {

    @Bean
    @Primary
    @ConfigurationProperties(prefix = "spring.datasource.primary")
    public DataSource primaryDataSource() {
        return DataSourceBuilder.create().type(HikariDataSource.class).build();
    }

    @Bean
    @Primary
    public LocalContainerEntityManagerFactoryBean primaryEntityManagerFactory(
            @Qualifier("primaryDataSource") DataSource primaryDataSource) {
        LocalContainerEntityManagerFactoryBean emf = new LocalContainerEntityManagerFactoryBean();
        emf.setDataSource(primaryDataSource);
        emf.setPackagesToScan("com.example.entity.primary");
        emf.setJpaVendorAdapter(new HibernateJpaVendorAdapter());
        emf.getJpaPropertyMap().put("hibernate.dialect", "org.hibernate.dialect.MySQL8Dialect");
        emf.getJpaPropertyMap().put("hibernate.hbm2ddl.auto", "update");
        return emf;
    }

    @Bean
    @Primary
    public JpaTransactionManager primaryTransactionManager(
            @Qualifier("primaryEntityManagerFactory") LocalContainerEntityManagerFactoryBean primaryEntityManagerFactory) {
        return new JpaTransactionManager(primaryEntityManagerFactory.getObject());
    }
}
```

Secondary (PostgreSQL) Configuration:
```java
package com.example.config;

import com.zaxxer.hikari.HikariDataSource;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.boot.jdbc.DataSourceBuilder;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.data.jpa.repository.config.EnableJpaRepositories;
import org.springframework.orm.jpa.JpaTransactionManager;
import org.springframework.orm.jpa.LocalContainerEntityManagerFactoryBean;
import org.springframework.orm.jpa.vendor.HibernateJpaVendorAdapter;

import javax.sql.DataSource;

@Configuration
@EnableJpaRepositories(
    basePackages = "com.example.repository.secondary",
    entityManagerFactoryRef = "secondaryEntityManagerFactory",
    transactionManagerRef = "secondaryTransactionManager"
)
public class SecondaryDataSourceConfig {

    @Bean
    @ConfigurationProperties(prefix = "spring.datasource.secondary")
    public DataSource secondaryDataSource() {
        return DataSourceBuilder.create().type(HikariDataSource.class).build();
    }

    @Bean
    public LocalContainerEntityManagerFactoryBean secondaryEntityManagerFactory(
            @Qualifier("secondaryDataSource") DataSource secondaryDataSource) {
        LocalContainerEntityManagerFactoryBean emf = new LocalContainerEntityManagerFactoryBean();
        emf.setDataSource(secondaryDataSource);
        emf.setPackagesToScan("com.example.entity.secondary");
        emf.setJpaVendorAdapter(new HibernateJpaVendorAdapter());
        emf.getJpaPropertyMap().put("hibernate.dialect", "org.hibernate.dialect.PostgreSQLDialect");
        emf.getJpaPropertyMap().put("hibernate.hbm2ddl.auto", "update");
        return emf;
    }

    @Bean
    public JpaTransactionManager secondaryTransactionManager(
            @Qualifier("secondaryEntityManagerFactory") LocalContainerEntityManagerFactoryBean secondaryEntityManagerFactory) {
        return new JpaTransactionManager(secondaryEntityManagerFactory.getObject());
    }
}
```

**Explanation**:

- @Configuration: Class ko Spring configuration ke roop mein mark karta hai.
- @EnableJpaRepositories: Specific repositories aur EntityManagerFactory ko bind karta hai.
    - basePackages: Repository classes ka package.
    - entityManagerFactoryRef: Corresponding EntityManagerFactory bean.
    - transactionManagerRef: Corresponding TransactionManager bean.
- @Primary: Primary database ke beans ko default bana deta hai (agar koi ambiguity ho).
- @ConfigurationProperties: Properties file se configurations inject karta hai.
- setPackagesToScan: Entity classes ke package specify karta hai.
- JpaTransactionManager: Transactions ko manage karta hai.

#### **Step 5: Repository Interfaces Banaye**

Har database ke liye alag-alag repository interfaces banaye.

**Primary Repository (MySQL)**:

```java
package com.example.repository.primary;

import com.example.entity.primary.User;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UserRepository extends JpaRepository<User, Long> {
    List<User> findByName(String name);
}
```

Secondary Repository (PostgreSQL):

```java
package com.example.repository.secondary;

import com.example.entity.secondary.Product;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ProductRepository extends JpaRepository<Product, Long> {
    List<Product> findByProductName(String productName);
}
```

- Har repository apne corresponding database ke entities ke saath kaam karta hai.

#### **Step 6: Service Layer**

Service classes banaye jo repositories ka use karen.

**Example**:
```java
package com.example.service;

import com.example.entity.primary.User;
import com.example.repository.primary.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class UserService {

    @Autowired
    private UserRepository userRepository;

    @Transactional(transactionManager = "primaryTransactionManager")
    public User saveUser(User user) {
        return userRepository.save(user);
    }

    @Transactional(transactionManager = "primaryTransactionManager")
    public List<User> findUsersByName(String name) {
        return userRepository.findByName(name);
    }
}
```

```java
package com.example.service;

import com.example.entity.secondary.Product;
import com.example.repository.secondary.ProductRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ProductService {

    @Autowired
    private ProductRepository productRepository;

    @Transactional(transactionManager = "secondaryTransactionManager")
    public Product saveProduct(Product product) {
        return productRepository.save(product);
    }

    @Transactional(transactionManager = "secondaryTransactionManager")
    public List<Product> findProductsByName(String productName) {
        return productRepository.findByProductName(productName);
    }
}
```

- @Transactional(transactionManager = "..."): Specific TransactionManager ko specify karta hai taaki sahi database ke saath transaction ho.

#### **Step 7: Controller (Optional)**

REST endpoints banaye jo services ka use karen.

**Example**:

```java
package com.example.controller;

import com.example.entity.primary.User;
import com.example.entity.secondary.Product;
import com.example.service.UserService;
import com.example.service.ProductService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
public class AppController {

    @Autowired
    private UserService userService;

    @Autowired
    private ProductService productService;

    @PostMapping("/users")
    public User createUser(@RequestBody User user) {
        return userService.saveUser(user);
    }

    @GetMapping("/users/name/{name}")
    public List<User> getUsersByName(@PathVariable String name) {
        return userService.findUsersByName(name);
    }

    @PostMapping("/products")
    public Product createProduct(@RequestBody Product product) {
        return productService.saveProduct(product);
    }

    @GetMapping("/products/name/{name}")
    public List<Product> getProductsByName(@PathVariable String name) {
        return productService.findProductsByName(name);
    }
}
```
#### **Step 8: Main Application**

Main application mein ensure karen ki auto-configuration enabled hai.

**Example**:
```java
package com.example;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class Application {
    public static void main(String[] args) {
        SpringApplication.run(Application.class, args);
    }
}
```

- @SpringBootApplication sabhi configurations aur beans ko scan karta hai.

#### **Step 9: Testing**

- Application run karen.
- MySQL aur PostgreSQL databases ko set up karen (user_db aur product_db).
- Postman ya browser se endpoints test karen:
    - POST /api/users (MySQL ke liye).
    - GET /api/users/name/{name}.
    - POST /api/products (PostgreSQL ke liye).
    - GET /api/products/name/{name}.

---

### **Kab Use Hota Hai?**

Multiple databases ka configuration Spring Boot mein tab use hota hai jab:

- **Different Data Domains**: Alag-alag business domains ke liye alag databases hain, jaise users ek database mein aur products doosre mein.
- **Legacy Systems**: Purane systems ke saath integrate karna ho jahan multiple databases already exist.
- **Microservices**: Ek microservice multiple databases se data fetch karta hai.
- **Specialized Databases**: Ek database transactional (OLTP) ke liye (jaise MySQL) aur doosra analytical (OLAP) ke liye (jaise PostgreSQL).
- **Compliance Requirements**: Data segregation ke liye alag databases chahiye (jaise GDPR compliance).

---

### **Kaise Kaam Karta Hai?**

1. **DataSource Separation**: Har database ke liye alag DataSource banaya jata hai, jo HikariCP ke through manage hota hai.
2. **EntityManagerFactory**: Har DataSource ke liye alag EntityManagerFactory banaya jata hai, jo specific entities aur database ko handle karta hai.
3. **Repositories**: @EnableJpaRepositories se repositories ko specific EntityManagerFactory aur TransactionManager ke saath bind kiya jata hai.
4. **Transactions**: @Transactional ke saath specific TransactionManager specify karke ensure kiya jata hai ki sahi database ke saath operation ho.
5. **No XML**: Sab kuch Java config aur properties file se hota hai, jisse code clean aur maintainable rahta hai.

---

### **Kyun Use Kiya Jata Hai?**

1. **No XML**: persistence.xml ke complexity se bachne ke liye, jo verbose aur error-prone hai.
2. **Spring Boot Integration**: Auto-configuration aur annotations ke saath seamless integration.
3. **Flexibility**: Java config se har database ke settings ko fine-tune kar sakte hain.
4. **Maintainability**: Alag packages (entities, repositories) se code organized rahta hai.
5. **Scalability**: Multiple databases ke saath large-scale applications ke liye suitable.

---

### **Konsi Cases Mein Use Hota Hai?**

- **Multi-Tenant Applications**: Alag tenants ke data alag databases mein store karna.
- **Hybrid Databases**: Ek database SQL (MySQL) aur doosra NoSQL (MongoDB, lekin JPA ke case mein doosra SQL database jaise PostgreSQL).
- **Data Segregation**: Security ya performance ke liye data ko alag databases mein rakha jata hai.
- **Cross-Database Queries**: Agar aapko ek application mein multiple databases se data combine karna ho (lekin isme manual transaction management ki zarurat pad sakti hai).

---

### **Best Practices**

1. **Separate Packages**: Entities aur repositories ko alag packages mein rakhein taaki scanning clear ho.
2. **Use @Primary**: Ek database ko primary mark karen taaki default behavior unambiguous ho.
3. **Transaction Management**: Har operation ke liye sahi TransactionManager specify karen.
4. **Monitor Connections**: HikariCP ke metrics (JMX) enable karen taaki pool performance track ho.
5. **Test Thoroughly**: Dono databases ke operations test karen taaki conflicts na ho.
6. **Avoid Cross-Database Transactions**: Agar possible ho, to ek transaction mein multiple databases ke operations avoid karen (use XA transactions agar zaroori ho, lekin complex hai).

---

### **Conclusion**

Spring Boot ke modern approach mein multiple databases ko configure karna **Java-based configuration** aur **properties file** ke through asaan hai. Har database ke liye alag DataSource, EntityManagerFactory, aur TransactionManager banaye jate hain, aur @EnableJpaRepositories se repositories ko bind kiya jata hai. Ye approach persistence.xml se zyada clean, flexible, aur Spring Boot ke conventions ke saath aligned hai. Upar diye examples se aap MySQL aur PostgreSQL ke saath ek multi-database application bana sakte hain.

Agar aapko koi specific part (jaise cross-database queries ya additional database) ke baare mein aur detail chahiye, ya koi aur example code chahiye, to bataye!