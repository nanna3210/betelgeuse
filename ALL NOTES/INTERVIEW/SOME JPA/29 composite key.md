---
notion_page_id: 3f5db6aa-17a8-81ce-a38f-d293198c68ed
---
Main previous context ko ignore kar raha hoon aur Hindi mein English font mein conversation karunga. Spring Data JPA mein composite key ko handle karne ke liye teen main tarike hain: 1. **@Embeddable and @EmbeddedId**: Ek alag class banakar composite key define karte hain. 2. **@IdClass**: Entity class ke sath ek alag class banakar composite key ke fields define karte hain. 3. **@Id with Multiple Fields**: Direct entity mein multiple fields ko @Id se mark karna (lekin ye less common hai). Main **@Embeddable and @EmbeddedId** approach ke sath example deta hoon kyunki yeh sabse clean aur widely used hai. 

Example: UserDetails Entity with Composite Key (name, address)Step 1: Composite Key ke liye Embeddable Class


```java
```java
import jakarta.persistence.Embeddable;
import java.io.Serializable;
import java.util.Objects;

@Embeddable
public class UserDetailsId implements Serializable {
    private String name;
    private String address;

    // Default constructor
    public UserDetailsId() {}

    // Parameterized constructor
    public UserDetailsId(String name, String address) {
        this.name = name;
        this.address = address;
    }

    // Getters and Setters
    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getAddress() {
        return address;
    }

    public void setAddress(String address) {
        this.address = address;
    }

    // equals() and hashCode() for composite key
    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        UserDetailsId that = (UserDetailsId) o;
        return Objects.equals(name, that.name) && Objects.equals(address, that.address);
    }

    @Override
    public int hashCode() {
        return Objects.hash(name, address);
    }
}
```

Step 2: UserDetails Entity

```java
import jakarta.persistence.EmbeddedId;
import jakarta.persistence.Entity;
import jakarta.persistence.Table;

@Entity
@Table(name = "user_details")
public class UserDetails {

    @EmbeddedId
    private UserDetailsId id;

    private String phone;

    // Default constructor
    public UserDetails() {}

    // Parameterized constructor
    public UserDetails(UserDetailsId id, String phone) {
        this.id = id;
        this.phone = phone;
    }

    // Getters and Setters
    public UserDetailsId getId() {
        return id;
    }

    public void setId(UserDetailsId id) {
        this.id = id;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }
}
```

Step 3: Repository Interface

```java
import org.springframework.data.jpa.repository.JpaRepository;

public interface UserDetailsRepository extends JpaRepository<UserDetails, UserDetailsId> {
}
```

Step 4: Usage Example

```java
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

@Component
public class UserDetailsService {

    @Autowired
    private UserDetailsRepository repository;

    public void saveUserDetails() {
        UserDetailsId id = new UserDetailsId("John Doe", "123 Main St");
        UserDetails userDetails = new UserDetails(id, "1234567890");
        repository.save(userDetails);
    }

    public UserDetails findUserDetails() {
        UserDetailsId id = new UserDetailsId("John Doe", "123 Main St");
        return repository.findById(id).orElse(null);
    }
}
```

Explanation

1. UserDetailsId: Yeh composite key class hai jo name aur address ko hold karti hai. @Embeddable annotation isko composite key ke roop mein mark karta hai. Serializable implement karna zaroori hai kyunki JPA primary key ke liye yeh expect karta hai.
2. UserDetails: Entity class mein @EmbeddedId se composite key ko include kiya gaya hai. phone field normal column hai.
3. Repository: JpaRepository mein composite key class (UserDetailsId) ko second parameter ke roop mein pass kiya jata hai.
4. Usage: save aur findById operations composite key ke through kaam karte hain.

Database TableDatabase mein table aise banega:

```sql
CREATE TABLE user_details (
    name VARCHAR(255),
    address VARCHAR(255),
    phone VARCHAR(20),
    PRIMARY KEY (name, address)
);
```

Alternative:

@IdClass

ApproachAgar @IdClass use karna hai, toh alag se ek class banani hogi aur entity mein @Id annotation har key field pe lagana hoga. Lekin @EmbeddedId zyada concise aur type-safe hai.Agar aur details ya doosre tarike ka example chahiye, toh batao!