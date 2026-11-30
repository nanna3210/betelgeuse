---
notion_page_id: 3f5db6aa-17a8-81ac-af27-fb374d0e55ef
---
**Jawaab (Hindi mein, English font mein):**

Agar aap **bidirectional one-to-one mapping** chahte hain aur UserAddress entity mein composite key ke liye @EmbeddedId ka use karna chahte hain, to hum UserDetails aur UserAddress entities ke beech bidirectional relationship define karenge. Isme UserDetails aur UserAddress dono ek doosre ko refer karenge, aur UserAddress ka primary key composite hoga (jaise city aur pincode), jise @EmbeddedId ke saath manage kiya jayega. @JoinColumns ka use bhi hoga kyunki UserAddress ka composite key multiple columns (city, pincode) par based hai.

### **Bidirectional Mapping with @EmbeddedId**

**Key Points**:

- UserDetails entity mein UserAddress ka reference hoga, aur @JoinColumns ke saath foreign key columns (address_city, address_pincode) define honge jo UserAddress ke composite key ko refer karenge.
- UserAddress entity mein UserDetails ka reference hoga, aur @OneToOne(mappedBy = "address") ka use karke bidirectional relationship complete hoga.
- @EmbeddedId ka use UserAddress mein composite key (city, pincode) ko manage karne ke liye hoga.
- UserAddressId ek @Embeddable class hogi jo composite key ke fields ko hold karegi.

### **Code Example**
```java
import jakarta.persistence.*;

@Entity
public class UserDetails {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name;
    private String phone;

    @OneToOne(cascade = CascadeType.ALL)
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
public class UserAddress {
    @EmbeddedId
    private UserAddressId id;

    private String state;
    private String country;
    private String street;

    @OneToOne(mappedBy = "address")
    private UserDetails userDetails;

    // Getters and setters
    public UserAddressId getId() {
        return id;
    }

    public void setId(UserAddressId id) {
        this.id = id;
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

    public UserDetails getUserDetails() {
        return userDetails;
    }

    public void setUserDetails(UserDetails userDetails) {
        this.userDetails = userDetails;
    }
}

@Embeddable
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

### **Explanation**

1. **UserDetails Entity**:
    - @Id aur @GeneratedValue se id primary key hai jo auto-increment hota hai.
    - name aur phone normal fields hain.
    - @OneToOne(cascade = CascadeType.ALL) se UserAddress ke saath one-to-one relationship define hota hai, aur cascade ensure karta hai ki UserAddress bhi save/delete ho jab UserDetails save/delete hota hai.
    - @JoinColumns mein do @JoinColumn define kiye gaye hain:
        - name = "address_city", referencedColumnName = "city": UserDetails table mein address_city column UserAddress ke city column ko refer karega.
        - name = "address_pincode", referencedColumnName = "pincode": UserDetails table mein address_pincode column UserAddress ke pincode column ko refer karega.
2. **UserAddress Entity**:
    - @EmbeddedId se UserAddressId class ka use hota hai jo composite key (city, pincode) ko represent karta hai.
    - state, country, aur street normal fields hain.
    - @OneToOne(mappedBy = "address") se yeh define hota hai ki UserDetails entity relationship ka owner hai, aur UserAddress mein koi extra foreign key column nahi banega.
3. **UserAddressId Class**:
    - @Embeddable annotation se yeh class composite key ke liye use hoti hai.
    - city aur pincode fields composite key ke hisse hain.
    - equals aur hashCode methods override kiye gaye hain taaki composite key ki comparison sahi se ho.
4. **Database Schema**:
    - UserDetails table:
        - Columns: id (primary key), name, phone, address_city, address_pincode.
        - address_city aur address_pincode milke foreign key banate hain jo UserAddress ke composite key (city, pincode) ko refer karte hain.
    - UserAddress table:
        - Columns: city, pincode (composite primary key), state, country, street.
5. **Bidirectional Relationship**:
    - UserDetails se UserAddress ko access kar sakte hain (userDetails.getAddress()).
    - UserAddress se UserDetails ko access kar sakte hain (userAddress.getUserDetails()).
    - mappedBy = "address" ensure karta hai ki UserAddress table mein koi extra foreign key column nahi banega, aur relationship UserDetails table ke address_city aur address_pincode columns se manage hoga.

### **Usage Example**

```java
// Create UserAddress
UserAddressId addressId = new UserAddressId("Delhi", "110001");
UserAddress address = new UserAddress();
address.setId(addressId);
address.setState("Delhi");
address.setCountry("India");
address.setStreet("Main Road");

// Create UserDetails
UserDetails user = new UserDetails();
user.setName("Rahul");
user.setPhone("9876543210");
user.setAddress(address);

// Set bidirectional relationship
address.setUserDetails(user);

// Persist entities
entityManager.persist(user); // Cascade.ALL ki wajah se address bhi save hoga
```

**Output in Database**:

- UserDetails table
```sql
id | name  | phone       | address_city | address_pincode
1  | Rahul | 9876543210  | Delhi        | 110001
```

UserAddress table
```sql
city  | pincode | state | country | street
Delhi | 110001  | Delhi | India   | Main Road
```

### **Key Notes**

- **Cascade**: @OneToOne(cascade = CascadeType.ALL) se UserAddress automatically save ho jayega jab UserDetails save hota hai.
- **Bidirectional Sync**: Bidirectional mapping mein dono entities mein references set karna zaroori hai (user.setAddress(address) aur address.setUserDetails(user)) taaki object graph consistent rahe.
- **Composite Key with @EmbeddedId**: @EmbeddedId ka use @IdClass se zyada concise hai kyunki composite key ke fields ek hi class mein encapsulate hote hain.
- **Concurrency**: Agar multiple threads ya transactions mein entities save ho rahi hain, to composite key ke uniqueness aur foreign key constraints ka dhyan rakhein.

### **Conclusion**

- @EmbeddedId ke saath bidirectional one-to-one mapping mein UserDetails aur UserAddress ke beech relationship define kiya gaya, jisme UserAddress ka composite key (city, pincode) @JoinColumns ke through UserDetails table ke address_city aur address_pincode columns se map hota hai.
- mappedBy ka use UserAddress mein relationship ke ownership ko UserDetails ke address field se link karta hai.
- Yeh approach clean aur maintainable hai jab composite key ke saath bidirectional mapping chahiye.

**Kya aapke paas koi aur specific requirement hai, jaise koi aur field add karna ya koi specific operation implement karna? Ya koi clarification chahiye?**