---
notion_page_id: 3f5db6aa-17a8-81a5-9aef-feff13d78b63
---
Nice 🚀 You can absolutely **try this in Spring Boot with MySQL** and _see how indexes improve performance_. Let me guide you step by step:

---

# 🛠 Step 1: Setup Spring Boot + MySQL

Add dependencies in `pom.xml`:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>

<dependency>
    <groupId>mysql</groupId>
    <artifactId>mysql-connector-java</artifactId>
    <scope>runtime</scope>
</dependency>
```

---

# 🛠 Step 2: Configure `application.yml`

```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/demo_index?useSSL=false&serverTimezone=UTC
    username: root
    password: yourpassword
    driver-class-name: com.mysql.cj.jdbc.Driver
  jpa:
    hibernate:
      ddl-auto: update
    show-sql: true
    properties:
      hibernate:
        format_sql: true
```

---

# 🛠 Step 3: Define Entity

Add indexes using `@Table(indexes = …)`.

```java
import jakarta.persistence.*;

@Entity
@Table(
    name = "employee",
    indexes = {
        @Index(name = "idx_name", columnList = "name"),
        @Index(name = "idx_dept", columnList = "dept")
    }
)
public class Employee {
    @Id
    private Integer empId;

    private String name;
    private String dept;

    // getters & setters
}
```

👉 This tells Hibernate:

- Create **non-clustered index** on `name` and `dept`.
    
- `empId` automatically becomes the **clustered primary key index**.
    

---

# 🛠 Step 4: Repository

```java
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface EmployeeRepository extends JpaRepository<Employee, Integer> {
    List<Employee> findByName(String name);          // will use idx_name
    List<Employee> findByDept(String dept);          // will use idx_dept
    List<Employee> findByEmpIdBetween(int start, int end); // uses PK clustered index
}
```

---

# 🛠 Step 5: Service Example

```java
import org.springframework.stereotype.Service;
import java.util.List;

@Service
public class EmployeeService {
    private final EmployeeRepository repo;

    public EmployeeService(EmployeeRepository repo) {
        this.repo = repo;
    }

    public List<Employee> getEmployeesByName(String name) {
        return repo.findByName(name);
    }

    public List<Employee> getEmployeesByDept(String dept) {
        return repo.findByDept(dept);
    }

    public List<Employee> getEmployeesInRange(int start, int end) {
        return repo.findByEmpIdBetween(start, end);
    }
}
```

---

# 🛠 Step 6: Test Controller

```java
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/employees")
public class EmployeeController {
    private final EmployeeService service;

    public EmployeeController(EmployeeService service) {
        this.service = service;
    }

    @GetMapping("/name/{name}")
    public List<Employee> byName(@PathVariable String name) {
        return service.getEmployeesByName(name);
    }

    @GetMapping("/dept/{dept}")
    public List<Employee> byDept(@PathVariable String dept) {
        return service.getEmployeesByDept(dept);
    }

    @GetMapping("/range")
    public List<Employee> byRange(@RequestParam int start, @RequestParam int end) {
        return service.getEmployeesInRange(start, end);
    }
}
```

---

# 🧪 Step 7: Verify Index Usage

Run queries from Spring Boot endpoints:

- `/employees/name/Eve`
    
- `/employees/dept/HR`
    
- `/employees/range?start=7&end=25`
    

Then in MySQL console, run:

```sql
EXPLAIN SELECT * FROM employee WHERE name = 'Eve';
EXPLAIN SELECT * FROM employee WHERE emp_id BETWEEN 7 AND 25;
```

👉 You should see **`key = idx_name`** for the first query, and **`PRIMARY`** index for the second.

---

✅ This way, Spring Boot automatically benefits from the **B+ Tree indexes** you define via JPA annotations.

---

Do you want me to also show you how to **benchmark performance** in Spring Boot (like timing queries with and without index) so you can see the difference clearly?