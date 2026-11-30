---
notion_page_id: 3f5db6aa-17a8-81fc-915a-c3adc80c61c3
---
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
       @GeneratedValue(strategy = GenerationType.SEQUENCE, generator = "restaurantIdGen")  
       @SequenceGenerator ( name = "restaurantIdGen", sequenceName = "restaurantId.seq", initialValue = 20100,  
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
    private List < String > menutypes;  
       @OneToMany  
    private List < RestaurantMenuEntity > menuItems;  
      
  
  
  
}
```
Based on the `RestaurantEntity` class and its JPA annotations, here’s how the database schema will look. This includes the `restaurants` table for the main entity, a table for the `menutypes` element collection, and another table for the `menuItems` relationship.

### Main Table: `restaurants`

```sql
CREATE TABLE restaurants (
    restaurant_id INT NOT NULL PRIMARY KEY,          -- Primary key with custom sequence
    restaurant_name VARCHAR(255),                   -- Name of the restaurant
    rating VARCHAR(255),                            -- Rating
    image_url VARCHAR(255),                         -- URL of the restaurant's image
    location VARCHAR(255)                           -- Restaurant's location
);
```

#### Sequence: `restaurantId.seq`

This sequence is defined to generate values starting at `20100` with an increment of `1`:

```sql
CREATE SEQUENCE restaurantId_seq
START WITH 20100
INCREMENT BY 1;
```

---

### Table for `menutypes` (Element Collection)

The `@ElementCollection` annotation creates a separate table to store the `menutypes` list.

```sql
CREATE TABLE restaurants_menutypes (
    restaurant_id INT NOT NULL,               -- Foreign key to restaurants
    menutypes VARCHAR(255),                   -- Each menu type (string)
    PRIMARY KEY (restaurant_id, menutypes),   -- Composite key
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id)
);
```

---

### Table for `menuItems` (One-to-Many Relationship)

The `@OneToMany` annotation implies a separate table to handle the `menuItems`. Assuming the `RestaurantMenuEntity` class has fields like `menuId`, `menuName`, and `price`, the table might look like this:

```sql
CREATE TABLE restaurant_menu (
    menu_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,  -- Primary key for the menu item
    restaurant_id INT NOT NULL,                       -- Foreign key to restaurants
    menu_name VARCHAR(255),                           -- Name of the menu item
    price DECIMAL(10, 2),                             -- Price of the menu item
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id)
);
```

---

### Complete Schema Overview

1. **`restaurants`**: Main entity table.
2. **`restaurantId.seq`**: Sequence for generating primary key IDs.
3. **`restaurants_menutypes`**: Table for storing the `menutypes` collection.
4. **`restaurant_menu`**: Table for storing the `menuItems` one-to-many relationship.

---

If you need more details about the `RestaurantMenuEntity` table structure or additional configuration, let me know!

#_____________________________________

Below is the **description of the tables** based on your `RestaurantEntity` class, assuming the database schema reflects the JPA annotations.

---

### 1. **`restaurants`**

This is the main table for the `RestaurantEntity`.

| Field           | Type          | Null | Key | Default | Extra               |
|------------------|---------------|------|-----|---------|---------------------|
| restaurant_id    | INT           | NO   | PRI | NULL    | Sequence-based      |
| restaurant_name  | VARCHAR(255)  | YES  |     | NULL    |                     |
| rating           | VARCHAR(255)  | YES  |     | NULL    |                     |
| image_url        | VARCHAR(255)  | YES  |     | NULL    |                     |
| location         | VARCHAR(255)  | YES  |     | NULL    |                     |


---

### 2. **`restaurants_menutypes`**

This table represents the `menutypes` element collection.

| Field          | Type         | Null | Key | Default | Extra                       |
|-----------------|--------------|------|-----|---------|-----------------------------|
| restaurant_id   | INT          | NO   | PRI | NULL    | Foreign key to restaurants  |
| menutypes       | VARCHAR(255) | NO   | PRI | NULL    |                             |

### 3. **`restaurant_menu`**

This table represents the `menuItems` one-to-many relationship. Fields are hypothetical based on `RestaurantMenuEntity`.

| Field           | Type          | Null | Key | Default | Extra                       |
|------------------|---------------|------|-----|---------|-----------------------------|
| menu_id          | INT           | NO   | PRI | NULL    | Auto Increment              |
| restaurant_id    | INT           | NO   |     | NULL    | Foreign key to restaurants  |
| menu_name        | VARCHAR(255)  | YES  |     | NULL    |                             |
| price            | DECIMAL(10,2) | YES  |     | NULL    |                             |


### 4. **Sequence: `restaurantId.seq`**

This is the sequence for generating the `restaurant_id` values in the `restaurants` table.

| Field | Type   | Null | Key | Default      | Extra       |
|-------|--------|------|-----|--------------|-------------|
| id    | BIGINT | NO   |     | START: 20100 | Increment: 1 |


If you have additional fields in the related entities or need further customization, let me know!