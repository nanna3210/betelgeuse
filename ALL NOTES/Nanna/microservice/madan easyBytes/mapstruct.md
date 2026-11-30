---
notion_page_id: 3f5db6aa-17a8-8150-bca6-dd6f855b8da6
---
Absolutely! Let’s go **step by step** with a **comprehensive MapStruct tutorial**, including setup, usage, nested mapping, custom logic, and testing. I’ll provide a **production-ready example** in Java.

---

# **MapStruct Tutorial – Full Example**

## **1. What is MapStruct?**

- MapStruct is a **compile-time code generator** for mapping **Java objects (DTOs ↔ Entities)**.
    
- Generates **type-safe mapping code**, so **no runtime reflection** is needed.
    
- Faster and safer than runtime mappers like ModelMapper.
    

---

## **2. Project Setup**

### **Maven Dependency**

Add MapStruct dependencies to `pom.xml`:

```xml
<dependencies>
    <!-- MapStruct -->
    <dependency>
        <groupId>org.mapstruct</groupId>
        <artifactId>mapstruct</artifactId>
        <version>1.6.14.Final</version>
    </dependency>

    <!-- Optional: MapStruct Processor for annotation processing -->
    <dependency>
        <groupId>org.mapstruct</groupId>
        <artifactId>mapstruct-processor</artifactId>
        <version>1.6.14.Final</version>
        <scope>provided</scope>
    </dependency>
</dependencies>

<build>
    <plugins>
        <!-- Compiler plugin -->
        <plugin>
            <artifactId>maven-compiler-plugin</artifactId>
            <version>3.10.1</version>
            <configuration>
                <source>17</source>
                <target>17</target>
                <annotationProcessorPaths>
                    <path>
                        <groupId>org.mapstruct</groupId>
                        <artifactId>mapstruct-processor</artifactId>
                        <version>1.6.14.Final</version>
                    </path>
                </annotationProcessorPaths>
            </configuration>
        </plugin>
    </plugins>
</build>
```

---

## **3. Define Your Classes**

Suppose we have a **User entity** and a **UserDTO**.

```java
// Entity
public class User {
    private Long id;
    private String name;
    private String email;
    private Address address;
    // getters and setters
}

// Nested Entity
public class Address {
    private String street;
    private String city;
    private String zipCode;
    // getters and setters
}

// DTO
public class UserDTO {
    private String fullName;
    private String email;
    private String city;
    // getters and setters
}
```

---

## **4. Create a Mapper Interface**

```java
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.factory.Mappers;

@Mapper
public interface UserMapper {
    UserMapper INSTANCE = Mappers.getMapper(UserMapper.class);

    // Mapping entity to DTO
    @Mapping(source = "name", target = "fullName")
    @Mapping(source = "address.city", target = "city")
    UserDTO userToUserDTO(User user);

    // Mapping DTO to entity
    @Mapping(source = "fullName", target = "name")
    User userDTOToUser(UserDTO userDTO);
}
```

**Notes:**

- `@Mapping` allows mapping fields with **different names** or **nested properties**.
    
- `Mappers.getMapper()` creates a singleton instance.
    

---

## **5. Using the Mapper**

```java
public class MapStructDemo {
    public static void main(String[] args) {
        Address address = new Address();
        address.setStreet("MG Road");
        address.setCity("Bengaluru");
        address.setZipCode("560001");

        User user = new User();
        user.setId(1L);
        user.setName("Nanna Dash");
        user.setEmail("nanna@example.com");
        user.setAddress(address);

        // Convert Entity to DTO
        UserDTO dto = UserMapper.INSTANCE.userToUserDTO(user);
        System.out.println("DTO Name: " + dto.getFullName());
        System.out.println("DTO City: " + dto.getCity());

        // Convert DTO back to Entity
        User convertedUser = UserMapper.INSTANCE.userDTOToUser(dto);
        System.out.println("User Name: " + convertedUser.getName());
    }
}
```

---

## **6. Advanced Features**

### **6.1. Custom Mapping Logic**

```java
@Mapper
public interface UserMapper {
    UserMapper INSTANCE = Mappers.getMapper(UserMapper.class);

    @Mapping(source = "name", target = "fullName")
    @Mapping(source = "address.city", target = "city")
    @Mapping(target = "email", expression = "java(user.getEmail().toLowerCase())")
    UserDTO userToUserDTO(User user);
}
```

- `expression = "java(...)"` allows **custom logic** during mapping.
    

---

### **6.2. List Mapping**

```java
List<UserDTO> usersToUserDTOs(List<User> users);
```

MapStruct automatically maps **collections**.

---

### **6.3. Nested Mapping**

- Already handled with `@Mapping(source="address.city", target="city")`
    
- For complex objects, MapStruct can map **nested DTOs** automatically if mappers are defined for nested types.
    

---

## **7. Testing MapStruct**

```java
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class UserMapperTest {

    @Test
    void testUserToUserDTO() {
        Address address = new Address();
        address.setCity("Mumbai");

        User user = new User();
        user.setName("Alice");
        user.setEmail("alice@example.com");
        user.setAddress(address);

        UserDTO dto = UserMapper.INSTANCE.userToUserDTO(user);

        assertEquals("Alice", dto.getFullName());
        assertEquals("Mumbai", dto.getCity());
        assertEquals("alice@example.com", dto.getEmail());
    }
}
```

✅ MapStruct mappings are **type-safe**, so if fields are missing or mismatched, compilation fails.

---

## **8. Best Practices for Production**

1. **Always use MapStruct for compile-time safety** over reflection-based mappers.
    
2. **Use nested mappers for complex DTOs**.
    
3. **Keep mapper interfaces small and focused** (one mapper per entity/DTO pair).
    
4. **Write unit tests** for mapping, especially for nested objects and lists.
    
5. **Avoid mapping business logic** in mappers; they should be simple converters.
    
6. **Use `componentModel = "spring"`** if you want MapStruct mappers as Spring beans:
    

```java
@Mapper(componentModel = "spring")
public interface UserMapper { ... }
```

---

✅ **Summary**

- MapStruct is **safe, fast, and production-ready**.
    
- Type-safe, no reflection overhead.
    
- Works well with **nested objects, lists, and custom logic**.
    
- Preferable for **high-performance backend applications**.
    

---

If you want, I can also **give a full Spring Boot example with MapStruct, including DTOs, Entities, REST API, and service layer**—ready for production use.

Do you want me to do that?