---
notion_page_id: 3f5db6aa-17a8-8158-906d-d127f5d3817d
---
```java
package com.hunger.saviour.portal.restaurant.service.entities;  
  
  
  
import jakarta.persistence.*;  
import lombok.AllArgsConstructor;  
import lombok.Data;  
import lombok.NoArgsConstructor;  
  
@Entity  
@Data  
@AllArgsConstructor  
@NoArgsConstructor  
@Table(name = "restaurant_menu")  
public class RestaurantMenuEntity {  
    @Id  
    @GeneratedValue(strategy = GenerationType.AUTO)  
    @Column(name = "restaurant_menu_id")  
    private Integer restaurantMenuId;  
    @Column(name = "menu_item")  
    private String  menuItem;  
    @Column(name = "desription")  
    private String  description ;  
    @Column(name = "menu_image_url")  
    private String  menuImageUrl;  
    @Column(name = "menu_type")  
    private String menuType;  
    @Column(name = "menu_item_price")  
    private Double  menuItemPrice;  
    @ManyToOne  
    @JoinColumn(name = "restaurant_id")  
    private RestaurantEntity restaurant;  
  
		}
```

```java 

package com.hunger.saviour.portal.restaurant.service.entities;  
  
import jakarta.persistence.*;  
import lombok.AllArgsConstructor;  
import lombok.Data;  
import lombok.NoArgsConstructor;  
  
import java.util.List;  
  
@Entity  
@Table(name = "resturants")  
@Data  
@AllArgsConstructor  
@NoArgsConstructor  
public class RestaurantEntity {  
  
       @Id  
       @GeneratedValue(strategy = GenerationType.SEQUENCE, generator = "rest_seq")  
       @SequenceGenerator ( name = "rest_seq", sequenceName = "restaurant_sequence", initialValue = 20100,  
             allocationSize = 1)  
       @Column(name = "restaurant_id")  
       private Integer restaurantId;  
       @Column(name = "restaurant_name")  
       private String restaurantName;  
       @Column(name = "rating")  
       private String rating ;  
       @Column(name = "image_url")  
       private String imageUrl;  
       @Column(name = "location")  
       private String location;  
       @ElementCollection  
       @CollectionTable(  
             name = "restaurant_menutypes",  
             joinColumns = @JoinColumn(name = "restaurant_id")  
       )    private List < String > menutypes;  
       @OneToMany(mappedBy = "restaurant")  
    private List < RestaurantMenuEntity > menuItems;  
      
  
  
}
```
Here’s a breakdown of the **5 tables** created from your `RestaurantEntity` and `RestaurantMenuEntity` classes, explaining **which line** of the code is responsible and the **relationships** between the tables:

---

### **1. Table: `restaurants`**

**Source**: `RestaurantEntity` class  
**Relevant Lines**:

```java
@Entity
@Table(name = "resturants")
public class RestaurantEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.SEQUENCE, generator = "rest_seq")
    @SequenceGenerator(name = "rest_seq", sequenceName = "restaurant_sequence", initialValue = 20100, allocationSize = 1)
    @Column(name = "restaurant_id")
    private Integer restaurantId;
    @Column(name = "restaurant_name")
    private String restaurantName;
    @Column(name = "rating")
    private String rating;
    @Column(name = "image_url")
    private String imageUrl;
    @Column(name = "location")
    private String location;
}
```

**Fields**:

- `restaurant_id` (Primary Key, generated using `restaurant_sequence`).
- `restaurant_name`.
- `rating`.
- `image_url`.
- `location`.

**Explanation**: This table corresponds to the main `RestaurantEntity` class. It is created because of the `@Entity` and `@Table(name = "resturants")` annotations.

---

### **2. Table: `restaurant_entity_menutypes`**

**Source**: `RestaurantEntity` class  
**Relevant Lines**:

```java
@ElementCollection
private List<String> menutypes;
```

**Fields**:

- `restaurant_id` (Foreign Key to `restaurants`).
- `menutypes` (A single column for storing the list of menu types as multiple rows).

**Explanation**: This table is created because of the `@ElementCollection` annotation on the `menutypes` field. Hibernate generates a separate table to store the list of `String` values for each restaurant. The default table name is derived from the entity name and the field name (`restaurant_entity_menutypes`).

---

### **3. Table: `restaurant_menu`**

**Source**: `RestaurantMenuEntity` class  
**Relevant Lines**:

```java
@Entity
@Table(name = "restaurant_menu")
public class RestaurantMenuEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.AUTO)
    @Column(name = "restaurant_menu_id")
    private Integer restaurantMenuId;
    @ManyToOne
    @JoinColumn(name = "restaurant_id")
    private RestaurantEntity restaurant;
}
```

**Fields**:

- `restaurant_menu_id` (Primary Key, generated using `GenerationType.AUTO`).
- `menu_item`.
- `description`.
- `menu_image_url`.
- `menu_type`.
- `menu_item_price`.
- `restaurant_id` (Foreign Key to `restaurants`).

**Explanation**: This table corresponds to the `RestaurantMenuEntity` class. The `@ManyToOne` annotation on the `restaurant` field creates a foreign key relationship with the `restaurants` table.

---

### **4. Table: `restaurant_sequence`**

**Source**: `RestaurantEntity` class  
**Relevant Lines**:

```java
@SequenceGenerator(name = "rest_seq", sequenceName = "restaurant_sequence", initialValue = 20100, allocationSize = 1)
```

**Fields**:

- `next_val` (Stores the next value in the sequence).

**Explanation**: This table is created because of the `@SequenceGenerator` annotation. Since MySQL does not support native sequences, Hibernate simulates them using this table.

---

### **5. Table: `restaurant_menu_seq`**

**Source**: `RestaurantMenuEntity` class  
**Relevant Lines**:

```java
@Id
@GeneratedValue(strategy = GenerationType.AUTO)
private Integer restaurantMenuId;
```

**Fields**:

- `next_val` (Stores the next value for the `restaurant_menu_id` field).

**Explanation**: This table is created because of the `GenerationType.AUTO` strategy for the `restaurantMenuId` field. Hibernate uses a sequence-like table to handle ID generation.

---

### **Relationships**

1. **`restaurants` ↔ `restaurant_entity_menutypes`**:
    
    - **One-to-Many**: A single restaurant can have multiple menu types.
    - Relationship created via `@ElementCollection`.
2. **`restaurants` ↔ `restaurant_menu`**:
    
    - **One-to-Many**: A single restaurant can have multiple menu items.
    - Relationship created via `@OneToMany` in `RestaurantEntity` and `@ManyToOne` in `RestaurantMenuEntity`.
3. **`restaurant_sequence`**:
    
    - Used to generate IDs for the `restaurants` table (`restaurant_id`).
4. **`restaurant_menu_seq`**:
    
    - Used to generate IDs for the `restaurant_menu` table (`restaurant_menu_id`).

---

### **Diagram Overview**

```plaintext
restaurants
---------------------------------
| restaurant_id (PK)           |
| restaurant_name              |
| rating                       |
| image_url                    |
| location                     |
---------------------------------

restaurant_entity_menutypes
---------------------------------
| restaurant_id (FK to restaurants) |
| menutypes                          |
---------------------------------

restaurant_menu
---------------------------------
| restaurant_menu_id (PK)        |
| restaurant_id (FK to restaurants) |
| menu_item                      |
| description                    |
| menu_image_url                 |
| menu_type                      |
| menu_item_price                |
---------------------------------

restaurant_sequence
---------------------------------
| next_val                        |
---------------------------------

restaurant_menu_seq
---------------------------------
| next_val                        |
---------------------------------
```

This structure explains how the tables are created and the relationships between them.