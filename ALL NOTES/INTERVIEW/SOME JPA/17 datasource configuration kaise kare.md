---
notion_page_id: 3f5db6aa-17a8-81a4-95ab-eabfdc4e10c5
---
Spring Boot mein by default, jab aap `application.properties` ya `application.yml` mein database properties (jaise `spring.datasource.url`, `spring.datasource.username`, etc.) define karte hain, to Spring Boot automatically ek `DataSource` object create aur configure karta hai, using HikariCP as the default connection pool. Lekin agar aap is `DataSource` ko explicitly ek configuration file (Java class) mein define karna chahte hain, to aap Spring Boot ke auto-configuration ko override karke apna custom `DataSource` bean bana sakte hain.

Niche main detail mein batata hoon ki Spring Boot mein `DataSource` object kaise create karenge configuration file mein, aur saath hi default behavior aur best practices bhi cover karta hoon.

---

### **Default DataSource Behavior in Spring Boot**
Spring Boot mein jab aap `spring-boot-starter-data-jpa` dependency add karte hain aur `application.properties` mein database properties define karte hain, to Spring Boot automatically:
1. HikariCP ko default connection pool ke roop mein use karta hai.
2. Ek `DataSource` bean create karta hai based on properties like:
   ```properties
   spring.datasource.url=jdbc:mysql://localhost:3306/your_database
   spring.datasource.username=root
   spring.datasource.password=your_password
   spring.datasource.driver-class-name=com.mysql.cj.jdbc.Driver
   spring.jpa.hibernate.ddl-auto=update
   ```
3. Ye `DataSource` bean Spring context mein available hota hai aur JPA, JDBC, ya kisi aur database-related component ke saath use hota hai.

**Note**: Is default behavior ke liye aapko koi Java configuration class banane ki zarurat nahi hoti, jab tak aap default settings ke saath kaam kar rahe hain.

---

### **Custom DataSource Configuration File Mein Kaise Banaye**
Agar aap default `DataSource` ko override karna chahte hain ya explicitly configuration file mein `DataSource` define karna chahte hain, to aap ek Java configuration class bana sakte hain aur usme `DataSource` bean define kar sakte hain. Ye approach tab useful hota hai jab:
- Aapko HikariCP ke specific properties (jaise pool size, timeout) programmatically set karna hai.
- Aap multiple data sources configure karna chahte hain.
- Aap properties file ke bajaye Java-based configuration prefer karte hain.

Niche step-by-step process hai:

#### **Step 1: Dependencies Add Karen**
POM.xml mein ensure karen ki `spring-boot-starter-data-jpa` aur database driver (jaise MySQL) add hai:
```xml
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
</dependencies>
```

#### **Step 2: Configuration Class Banaye**
Ek Java configuration class banaye `@Configuration` annotation ke saath, aur usme `DataSource` bean define karen using HikariCP.

**Example (HikariCP DataSource Configuration)**:
```java
import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class DataSourceConfig {

    @Bean
    public DataSource dataSource() {
        HikariConfig config = new HikariConfig();
        config.setJdbcUrl("jdbc:mysql://localhost:3306/your_database");
        config.setUsername("root");
        config.setPassword("your_password");
        config.setDriverClassName("com.mysql.cj.jdbc.Driver");

        // Optional: HikariCP specific settings
        config.setMaximumPoolSize(10);
        config.setMinimumIdle(5);
        config.setIdleTimeout(30000); // 30 seconds
        config.setMaxLifetime(1800000); // 30 minutes
        config.setConnectionTimeout(30000); // 30 seconds

        return new HikariDataSource(config);
    }
}
```

**Explanation**:
- `@Configuration`: Ye class Spring ko batata hai ki ye configuration ke liye hai.
- `@Bean`: Ye method ek `DataSource` bean return karta hai jo Spring context mein register hota hai.
- `HikariConfig`: HikariCP ke properties set karne ke liye use hota hai.
- `HikariDataSource`: HikariCP ka DataSource implementation hai jo pool manage karta hai.
- Properties jaise `jdbcUrl`, `username`, `password`, aur `driverClassName` database connection ke liye zaroori hain.
- Optional settings jaise `maximumPoolSize`, `minimumIdle`, etc., pool ke behavior ko customize karte hain.

#### **Step 3: Application Properties (Optional)**
Agar aap properties file ke saath configuration combine karna chahte hain, to `application.properties` mein properties define kar sakte hain aur unhe Java configuration mein inject kar sakte hain using `@Value` ya `Environment`.

**Example (Using application.properties with Java Config)**:
```properties
# application.properties
spring.datasource.url=jdbc:mysql://localhost:3306/your_database
spring.datasource.username=root
spring.datasource.password=your_password
spring.datasource.driver-class-name=com.mysql.cj.jdbc.Driver
spring.datasource.hikari.maximum-pool-size=10
spring.datasource.hikari.minimum-idle=5
spring.datasource.hikari.idle-timeout=30000
spring.datasource.hikari.max-lifetime=1800000
spring.datasource.hikari.connection-timeout=30000
```

**Java Config with Properties**:
```java
import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import javax.sql.DataSource;

@Configuration
public class DataSourceConfig {

    @Value("${spring.datasource.url}")
    private String jdbcUrl;

    @Value("${spring.datasource.username}")
    private String username;

    @Value("${spring.datasource.password}")
    private String password;

    @Value("${spring.datasource.driver-class-name}")
    private String driverClassName;

    @Value("${spring.datasource.hikari.maximum-pool-size}")
    private int maxPoolSize;

    @Value("${spring.datasource.hikari.minimum-idle}")
    private int minIdle;

    @Value("${spring.datasource.hikari.idle-timeout}")
    private long idleTimeout;

    @Value("${spring.datasource.hikari.max-lifetime}")
    private long maxLifetime;

    @Value("${spring.datasource.hikari.connection-timeout}")
    private long connectionTimeout;

    @Bean
    public DataSource dataSource() {
        HikariConfig config = new HikariConfig();
        config.setJdbcUrl(jdbcUrl);
        config.setUsername(username);
        config.setPassword(password);
        config.setDriverClassName(driverClassName);
        config.setMaximumPoolSize(maxPoolSize);
        config.setMinimumIdle(minIdle);
        config.setIdleTimeout(idleTimeout);
        config.setMaxLifetime(maxLifetime);
        config.setConnectionTimeout(connectionTimeout);

        return new HikariDataSource(config);
    }
}
```

**Explanation**:
- `@Value`: Properties file se values inject karta hai.
- Ye approach flexible hai kyunki aap properties file mein changes karke configuration update kar sakte hain bina code change kiye.

#### **Step 4: Auto-Configuration Disable Karna (Optional)**
Agar aap custom `DataSource` bean define karte hain, to Spring Boot ka default `DataSource` auto-configuration abhi bhi run ho sakta hai. Ise disable karne ke liye, aap `@SpringBootApplication` mein exclude kar sakte hain:

```java
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.autoconfigure.jdbc.DataSourceAutoConfiguration;

@SpringBootApplication(exclude = {DataSourceAutoConfiguration.class})
public class Application {
    public static void main(String[] args) {
        SpringApplication.run(Application.class, args);
    }
}
```

**Note**: Agar aap `application.properties` mein `spring.datasource.*` properties define karte hain aur ek custom `DataSource` bean bhi banate hain, to Spring Boot apke custom bean ko priority deta hai, isliye exclude karna optional hai jab tak conflict na ho.

#### **Step 5: Testing**
- Application run karen aur check karen ki `DataSource` bean sahi se initialize ho raha hai.
- Ek simple `@Autowired` test karen:
  ```java
  import org.springframework.beans.factory.annotation.Autowired;
  import org.springframework.web.bind.annotation.GetMapping;
  import org.springframework.web.bind.annotation.RestController;

  import javax.sql.DataSource;
  import java.sql.Connection;
  import java.sql.SQLException;

  @RestController
  public class TestController {

      @Autowired
      private DataSource dataSource;

      @GetMapping("/test-datasource")
      public String testDataSource() {
          try (Connection conn = dataSource.getConnection()) {
              return "Connection successful: " + conn.getMetaData().getDatabaseProductName();
          } catch (SQLException e) {
              return "Error: " + e.getMessage();
          }
      }
  }
  ```
- Browser ya Postman se `/test-datasource` endpoint call karen.

---

### **Multiple DataSources (Optional)**
Agar aap multiple databases ke saath kaam karna chahte hain, to aap multiple `DataSource` beans define kar sakte hain:

**Example**:
```java
@Configuration
public class DataSourceConfig {

    @Bean(name = "primaryDataSource")
    public DataSource primaryDataSource() {
        HikariConfig config = new HikariConfig();
        config.setJdbcUrl("jdbc:mysql://localhost:3306/db1");
        config.setUsername("root");
        config.setPassword("password");
        config.setDriverClassName("com.mysql.cj.jdbc.Driver");
        return new HikariDataSource(config);
    }

    @Bean(name = "secondaryDataSource")
    public DataSource secondaryDataSource() {
        HikariConfig config = new HikariConfig();
        config.setJdbcUrl("jdbc:postgresql://localhost:5432/db2");
        config.setUsername("postgres");
        config.setPassword("password");
        config.setDriverClassName("org.postgresql.Driver");
        return new HikariDataSource(config);
    }
}
```

**Note**: Multiple data sources ke liye aapko EntityManagerFactory aur JpaTransactionManager bhi configure karna hoga, jo thodi complex process hai.

---

### **Best Practices**
1. **Use Properties File for Flexibility**: Java config mein hard-coded values ke bajaye `application.properties` se values inject karen.
2. **Optimize HikariCP Settings**: Pool size, timeouts, aur leak detection ke liye workload ke hisab se settings tune karen.
3. **Monitor Pool**: JMX monitoring enable karen (`spring.datasource.hikari.register-mbeans=true`) taaki pool stats track kar sakein.
4. **Avoid Conflicts**: Agar custom `DataSource` use kar rahe hain, to ensure karen ki `application.properties` mein conflicting properties na ho.
5. **Test Connections**: Startup par connection test karen taaki database connectivity issues early pata chalein.

---

### **Conclusion**
Spring Boot mein default `DataSource` `application.properties` se auto-configure hota hai, lekin agar aap configuration file mein explicitly define karna chahte hain, to `@Configuration` class mein `HikariDataSource` bean bana sakte hain. Aap properties file se values inject kar sakte hain ya hard-coded configurations use kar sakte hain. Agar multiple data sources ya specific HikariCP tuning ki zarurat hai, to Java-based config zyada flexible hota hai.

Agar aapko koi specific part (jaise multiple data sources ya HikariCP tuning) ke baare mein aur detail chahiye, ya koi example code chahiye, to bataye!