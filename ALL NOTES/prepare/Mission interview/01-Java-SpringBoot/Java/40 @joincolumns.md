**Jawaab (Hindi mein, English font mein):**

`@JoinColumns` annotation JPA/Hibernate mein tab use hota hai jab aap **composite key** (multiple columns se banta primary key) wali entity ke saath relationship define karna chahte hain. Yani, agar do entities ke beech relationship banate waqt foreign key ek single column nahi, balki multiple columns se banta hai, to `@JoinColumns` ka use hota hai. Yeh annotation `@JoinColumn` annotations ka ek collection hota hai, jo multiple columns ko specify karta hai.

### **Kab Use Hota Hai?**
- Jab target entity (jaise `UserAddress`) ka primary key **composite key** ho (multiple columns se bana ho).
- Jab source entity (jaise `UserDetails`) mein foreign key bhi multiple columns se map hota ho, jo target entity ke composite key ko refer kare.
- Commonly one-to-one ya many-to-one relationships mein use hota hai jab foreign key multiple columns par depend karta hai.

### **Scenario**
Aapke diye example mein:
- **`UserDetails` entity**: Fields hain `name`, `phone`, `id` (primary key), aur ek reference field `UserAddress`.
- **`UserAddress` entity**: Fields hain `city`, `state`, `country`, `street`, `pincode`, aur iska primary key composite hai (man lete hain `city` aur `pincode` composite key ke roop mein hain).

Hum ek **one-to-one** mapping define karenge jisme `UserDetails` entity `UserAddress` entity ko refer karegi, aur `UserAddress` ka primary key composite hai (`city` aur `pincode`). `@JoinColumns` ka use karke hum `UserDetails` table mein do foreign key columns (`address_city`, `address_pincode`) define karenge jo `UserAddress` ke composite key ko refer karenge.

### **Code Example**

```java
@Entity
public class UserDetails {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name;
    private String phone;

    @OneToOne
    @JoinColumns({
        @JoinColumn(name = "address_city", referencedColumnName = "city"),
        @JoinColumn(name = "address_pincode", referencedColumnName = "pincode")
    })
    private UserAddress address;

    // Getters, setters
}

@Entity
@IdClass(UserAddressId.class)
public class UserAddress {
    @Id
    private String city;
    @Id
    private String pincode;

    private String state;
    private String country;
    private String street;

    // Getters, setters
}

// Composite key class for UserAddress
public class UserAddressId implements Serializable {
    private String city;
    private String pincode;

    // Getters, setters, equals, and hashCode
    public UserAddressId() {}

    public UserAddressId(String city, String pincode) {
        this.city = city;
        this.pincode = pincode;
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        UserAddressId that = (UserAddressId) o;
        return Objects.equals(city, that.city) && Objects.equals(pincode, that.pincode);
    }

    @Override
    public int hashCode() {
        return Objects.hash(city, pincode);
    }
}
```

### **Explanation**
1. **UserDetails Entity**:
   - `@Id` aur `@GeneratedValue` se `id` primary key hai jo auto-increment hota hai.
   - `name` aur `phone` normal fields hain.
   - `@OneToOne` annotation batata hai ki `UserDetails` ka `UserAddress` ke saath one-to-one relationship hai.
   - `@JoinColumns` mein do `@JoinColumn` define kiye gaye hain:
     - `name = "address_city"`: `UserDetails` table mein ek column `address_city` banega jo `UserAddress` ke `city` column ko refer karega.
     - `name = "address_pincode"`: `UserDetails` table mein ek column `address_pincode` banega jo `UserAddress` ke `pincode` column ko refer karega.
   - `referencedColumnName` batata hai ki target entity (`UserAddress`) ke kaunse columns se mapping ho raha hai.

2. **UserAddress Entity**:
   - `@IdClass(UserAddressId.class)` se specify kiya gaya hai ki `UserAddress` ka primary key composite hai, jo `UserAddressId` class mein define hai.
   - `city` aur `pincode` `@Id` se mark kiye gaye hain, yani yeh dono milke composite key banate hain.
   - `state`, `country`, aur `street` normal fields hain.

3. **UserAddressId Class**:
   - Yeh composite key ke liye ek serializable class hai jo `city` aur `pincode` fields ko hold karta hai.
   - `equals` aur `hashCode` methods override kiye gaye hain taaki composite key ki comparison sahi se ho sake.

4. **Database Schema**:
   - `UserDetails` table:
     - Columns: `id` (primary key), `name`, `phone`, `address_city`, `address_pincode`.
     - `address_city` aur `address_pincode` milke foreign key banate hain jo `UserAddress` table ke composite key (`city`, `pincode`) ko refer karte hain.
   - `UserAddress` table:
     - Columns: `city`, `pincode` (composite primary key), `state`, `country`, `street`.

### **Usage Example**
```java
UserDetails user = new UserDetails();
user.setName("Rahul");
user.setPhone("9876543210");

UserAddress address = new UserAddress();
address.setCity("Delhi");
address.setPincode("110001");
address.setState("Delhi");
address.setCountry("India");
address.setStreet("Main Road");

user.setAddress(address);

entityManager.persist(address); // Pehle address save karna zaroori hai
entityManager.persist(user);
```

**Note**:
- `UserAddress` ko pehle persist karna zaroori hai kyunki `UserDetails` mein foreign key (`address_city`, `address_pincode`) uske composite key par depend karta hai.
- Agar aap `@OneToOne(cascade = CascadeType.ALL)` use karte hain, to `user` ko persist karte waqt `address` bhi automatically save ho jayega.

### **Alternative: `@EmbeddedId` ke Saath**
Agar aap `@IdClass` ke bajay `@EmbeddedId` use karna chahte hain, to `UserAddress` entity aise hogi:

```java
@Entity
public class UserDetails {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name;
    private String phone;

    @OneToOne
    @JoinColumns({
        @JoinColumn(name = "address_city", referencedColumnName = "city"),
        @JoinColumn(name = "address_pincode", referencedColumnName = "pincode")
    })
    private UserAddress address;

    // Getters, setters
}

@Entity
public class UserAddress {
    @EmbeddedId
    private UserAddressId id;

    private String state;
    private String country;
    private String street;

    // Getters, setters
}

@Embeddable
public class UserAddressId implements Serializable {
    private String city;
    private String pincode;

    // Getters, setters, equals, and hashCode
}
```

**Difference**:
- `@EmbeddedId` mein composite key ke fields ek alag `@Embeddable` class (`UserAddressId`) mein define hote hain.
- `@JoinColumns` ka use same rahta hai, kyunki `UserDetails` table mein foreign key columns (`address_city`, `address_pincode`) abhi bhi `UserAddress` ke composite key ko refer karte hain.

### **Conclusion**
- `@JoinColumns` tab use hota hai jab aapko multiple columns ke saath foreign key mapping define karna ho, jaise composite key wali entity ke case mein.
- Upar diye example mein `UserDetails` aur `UserAddress` ke beech one-to-one mapping hai, jisme `UserAddress` ka composite key (`city`, `pincode`) `UserDetails` table ke `address_city` aur `address_pincode` columns se map hota hai.
- Aap `@IdClass` ya `@EmbeddedId` dono tarike se composite key define kar sakte hain.

**Kya aapke paas koi specific requirement hai, jaise bidirectional mapping ya koi aur customization? Ya koi aur clarification chahiye?**

```java
import jakarta.persistence.*;

@Entity
public class UserDetails {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name;
    private String phone;

    @OneToOne
    @JoinColumns({
        @JoinColumn(name = "address_city", referencedColumnName = "city"),
        @JoinColumn(name = "address_pincode", referencedColumnName = "pincode")
    })
    private UserAddress address;

    // Getters and setters
    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public UserAddress getAddress() {
        return address;
    }

    public void setAddress(UserAddress address) {
        this.address = address;
    }
}
```


```java

import jakarta.persistence.*;
import java.io.Serializable;
import java.util.Objects;

@Entity
@IdClass(UserAddressId.class)
public class UserAddress {
    @Id
    private String city;
    @Id
    private String pincode;

    private String state;
    private String country;
    private String street;

    // Getters and setters
    public String getCity() {
        return city;
    }

    public void setCity(String city) {
        this.city = city;
    }

    public String getPincode() {
        return pincode;
    }

    public void setPincode(String pincode) {
        this.pincode = pincode;
    }

    public String getState() {
        return state;
    }

    public void setState(String state) {
        this.state = state;
    }

    public String getCountry() {
        return country;
    }

    public void setCountry(String country) {
        this.country = country;
    }

    public String getStreet() {
        return street;
    }

    public void setStreet(String street) {
        this.street = street;
    }
}

class UserAddressId implements Serializable {
    private String city;
    private String pincode;

    public UserAddressId() {}

    public UserAddressId(String city, String pincode) {
        this.city = city;
        this.pincode = pincode;
    }

    // Getters and setters
    public String getCity() {
        return city;
    }

    public void setCity(String city) {
        this.city = city;
    }

    public String getPincode() {
        return pincode;
    }

    public void setPincode(String pincode) {
        this.pincode = pincode;
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        UserAddressId that = (UserAddressId) o;
        return Objects.equals(city, that.city) && Objects.equals(pincode, that.pincode);
    }

    @Override
    public int hashCode() {
        return Objects.hash(city, pincode);
    }
}
```