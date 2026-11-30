---
notion_page_id: 3f5db6aa-17a8-81e8-9015-ccc1e7ca2767
---
```java
package com.hunger.saviour.portal.restaurant.service.dtos;  
  
import com.fasterxml.jackson.annotation.JsonInclude;  
import lombok.AllArgsConstructor;  
import lombok.Builder;  
import lombok.Data;  
import lombok.NoArgsConstructor;  
  
import java.time.LocalDateTime;  
import java.util.List;  


@Data
@AllArgsConstructor  
@NoArgsConstructor  
@Builder  
@JsonInclude ( JsonInclude.Include.NON_NULL )  
public class ResponseDto {  
    private List < String > error_message; // jakarata validation message  
    private String          exception_message;  // exception occuring in our application we need to send this  
    private String          statusCodeDescription;  
    private LocalDateTime   timestamp;  
    private RestaurantDto   restaurantDto;  
    }
```

### Explanation of the `ResponseDto` Class

The `ResponseDto` class is a **Data Transfer Object (DTO)** used to encapsulate the response sent from the backend to the client. It contains various fields to handle success or error scenarios comprehensively. Below is an explanation of each part of the class:

---

### **Annotations**

1. **`@Data`**
    
    - Automatically generates getters, setters, `toString()`, `equals()`, and `hashCode()` methods.
    - Reduces boilerplate code.
2. **`@AllArgsConstructor`**
    
    - Generates a constructor with parameters for all fields.
3. **`@NoArgsConstructor`**
    
    - Generates a no-argument constructor.
4. **`@Builder`**
    
    - Allows the use of a builder pattern for creating instances of `ResponseDto`.
5. **`@JsonInclude(JsonInclude.Include.NON_NULL)`**
    
    - Ensures that fields with `null` values are excluded from the JSON response.
    - Keeps the API response clean and concise.

---

### **Fields**

1. **`private List<String> error_message;`**
    
    - Contains validation error messages, typically from **Jakarta Bean Validation**.
    - Used when input validation fails (e.g., missing required fields, invalid formats).
2. **`private String exception_message;`**
    
    - Stores the message of an exception that occurs in the application.
    - Helps in debugging or informing the client about unexpected server-side errors.
3. **`private String statusCodeDescription;`**
    
    - Provides a human-readable description of the HTTP status code (e.g., "OK", "Bad Request", "Internal Server Error").
4. **`private LocalDateTime timestamp;`**
    
    - Records the timestamp when the response is generated.
    - Useful for tracking and debugging API responses.
5. **`private RestaurantDto restaurantDto;`**
    
    - Contains details about a specific restaurant.
    - This is another DTO used to encapsulate restaurant-related data.

---

### **Usage**

- **Error Responses**:
    
    - When validation fails or an exception occurs, `error_message` and `exception_message` are populated to convey what went wrong.
    - Example:
        
        ```json
        {
            "error_message": ["Restaurant name must not be blank"],
            "exception_message": null,
            "statusCodeDescription": "Bad Request",
            "timestamp": "2024-11-21T10:00:00",
            "restaurantDto": null
        }
        ```
        
- **Success Responses**:
    
    - When a request succeeds, `restaurantDto` is populated with the relevant data, and error-related fields are left `null`.
    - Example:
        
        ```json
        {
            "error_message": null,
            "exception_message": null,
            "statusCodeDescription": "OK",
            "timestamp": "2024-11-21T10:00:00",
            "restaurantDto": {
                "restaurantId": 20101,
                "restaurantName": "The Spice House",
                "rating": "4.5",
                "location": "Downtown",
                "menutypes": ["Indian", "Chinese"],
                "menuItems": []
            }
        }
        ```
        

---

### **Key Benefits**

- **Centralized Response Handling**: Combines error and success information in one object.
- **Readable JSON Output**: Thanks to `@JsonInclude`, only relevant fields are sent to the client.
- **Flexible**: The `Builder` pattern allows creating instances with only the required fields, making it adaptable to various use cases.
The `@JsonInclude` annotation from the Jackson library is used to control how properties are included in JSON serialization. The `JsonInclude.Include` enum offers several options for customizing which properties are included in the JSON output. Here are the available options:

### 1. **`JsonInclude.Include.ALWAYS`**

- **Description**: Includes all properties, regardless of their value (including `null` values).
    
- **Example**:
    
    ```json
    {
      "name": "John",
      "age": null
    }
    ```
    
- **Usage**: If you want to ensure that every property in your class is included in the JSON output, even if it is `null`, use this option.
    

### 2. **`JsonInclude.Include.NON_NULL`**

- **Description**: Only includes properties that are **non-null**. `null` values are excluded from the JSON.
    
- **Example**:
    
    ```json
    {
      "name": "John"
    }
    ```
    
    `age` is omitted if it is `null`.
    
- **Usage**: This is commonly used to avoid sending unnecessary `null` values in API responses, which helps keep the response smaller and cleaner.
    

### 3. **`JsonInclude.Include.NON_DEFAULT`**

- **Description**: Includes only properties whose value is **not** the default value for their type (e.g., `0` for integers, `false` for booleans, `null` for objects).
    
- **Example**:
    
    ```json
    {
      "name": "John",
      "age": 0
    }
    ```
    
    If `age` has a default value like `0`, it will not be included in the output. However, `name` will be included because it's not the default value (`null` or empty for strings).
    
- **Usage**: Useful when you want to exclude properties that haven't been modified and retain only meaningful values in your JSON response.
    

### 4. **`JsonInclude.Include.NON_EMPTY`**

- **Description**: Includes properties that are **non-empty**. This works for `Collection`, `Map`, `String`, and arrays, where the property is not empty (e.g., a non-empty list or string).
    
- **Example**:
    
    ```json
    {
      "name": "John"
    }
    ```
    
    If a `List` or `String` is empty, it won't be included in the output.
    
- **Usage**: This is commonly used when you want to exclude empty collections or strings in the JSON response. For example, if a `List<String>` is empty, you might not want to include it in the JSON.
    

### 5. **`JsonInclude.Include.NON_ABSENT`** (Available in `jackson-module-parameter-names` module)

- **Description**: Includes properties that are not **absent**. This is especially useful for `Optional` properties, where the absence of a value is represented by `Optional.empty()` instead of `null`.
    
- **Example**:
    
    ```json
    {
      "name": "John"
    }
    ```
    
    If the property is of type `Optional` and it is empty (`Optional.empty()`), it will not be included in the JSON.
    
- **Usage**: This is useful for classes that use `Optional` to represent optional values, and you want to exclude those properties when they are not present.
    

---

### Summary of Options:

|Option|Behavior|
|---|---|
|`ALWAYS`|Always include the property, including `null` values.|
|`NON_NULL`|Exclude `null` values, include non-null values.|
|`NON_DEFAULT`|Exclude properties with default values (e.g., `0`, `false`, `null`).|
|`NON_EMPTY`|Exclude empty collections, maps, and strings.|
|`NON_ABSENT`|Exclude absent values (e.g., `Optional.empty()`).|

### Example Usage

```java
@Data
@JsonInclude(JsonInclude.Include.NON_EMPTY)
public class Person {
    private String name;
    private Integer age;
    private List<String> hobbies;  // Will be excluded if empty
}
```

In this example, if `hobbies` is an empty list, it won't appear in the JSON output, but the `name` and `age` fields will be included even if `age` is `null`.

---

These options allow fine-grained control over what data is serialized, which is especially useful for optimizing API responses or when dealing with sensitive or unnecessary data.




#_____________________________________ 
Both `@JsonInclude` and `@JsonIgnore` are annotations from the Jackson library, used for controlling how Java objects are serialized (converted to JSON) and deserialized (converted from JSON). They serve different purposes in this context:

### 1. **`@JsonInclude`**

- **Purpose**: Controls which properties of a Java object are included in the JSON output based on certain conditions (e.g., non-null, non-empty).
    
- **Description**: By default, Jackson serializes all properties of a Java object, including those with `null` values. You can use `@JsonInclude` to specify that only certain properties should be included in the serialized JSON, based on their values.
    
- **Common Use Cases**:
    
    - Exclude `null` values from the JSON output.
    - Exclude empty collections or arrays.
    - Exclude default values (e.g., `0`, `false`, `null`).
- **Syntax**:
    
    ```java
    @JsonInclude(JsonInclude.Include.NON_NULL)  // Excludes null properties
    public class MyClass {
        private String name;
        private Integer age;
    }
    ```
    
- **Example**:
    
    ```java
    @Data
    @JsonInclude(JsonInclude.Include.NON_NULL)  // Excludes null values in JSON output
    public class User {
        private String name;
        private String email;
        private Integer age;
    }
    ```
    
    If the `email` or `age` is `null`, they won't be included in the serialized JSON.
    
- **Values for `JsonInclude.Include`**:
    
    - `ALWAYS`: Always include the property (even if it's `null`).
    - `NON_NULL`: Exclude `null` properties.
    - `NON_DEFAULT`: Exclude properties that are set to their default value (e.g., `0` for `int`, `false` for `boolean`).
    - `NON_EMPTY`: Exclude empty collections, maps, and strings.
    - `NON_ABSENT`: Exclude absent values, useful for `Optional`.

### 2. **`@JsonIgnore`**

- **Purpose**: Prevents a property from being included in the JSON serialization and deserialization process altogether.
    
- **Description**: `@JsonIgnore` is used to indicate that a specific field or property should be ignored by Jackson during serialization (i.e., it will not appear in the resulting JSON) and deserialization (i.e., it will not be populated when converting from JSON to Java).
    
- **Common Use Cases**:
    
    - Exclude sensitive or unwanted fields (e.g., passwords, internal metadata).
    - Prevent circular references (e.g., in bidirectional relationships).
    - Exclude fields that don't need to be serialized or deserialized.
- **Syntax**:
    
    ```java
    @JsonIgnore
    private String password;
    ```
    
- **Example**:
    
    ```java
    @Data
    public class User {
        private String name;
        private String email;
        @JsonIgnore
        private String password;  // This field will be ignored during serialization/deserialization
    }
    ```
    
    The `password` field will not appear in the JSON output, and it will not be populated when deserializing JSON into a `User` object.
    

---

### Summary of Differences

|Feature|`@JsonInclude`|`@JsonIgnore`|
|---|---|---|
|**Purpose**|Controls **inclusion** of properties in JSON based on their values (e.g., `null`, `empty`, `default`).|**Excludes** a field from both serialization and deserialization.|
|**Usage**|Useful for fine-grained control over which properties are serialized, based on their state.|Useful for completely ignoring a property during serialization and deserialization.|
|**Effect**|Can include properties depending on specific conditions (e.g., non-null, non-empty).|Completely ignores the property during both JSON serialization and deserialization.|
|**Example**|`@JsonInclude(JsonInclude.Include.NON_NULL)` to exclude `null` values.|`@JsonIgnore` to completely ignore a property like `password`.|

---

### Example Combining Both Annotations:

```java
@Data
public class User {
    private String name;
    private String email;
    
    @JsonInclude(JsonInclude.Include.NON_NULL)
    private String phoneNumber;  // Only included if not null
    
    @JsonIgnore
    private String password;  // Will never appear in JSON
}
```

In this example:

- The `phoneNumber` field will only be included in the JSON if it is **not null**.
- The `password` field will be completely ignored during serialization and deserialization. It will not appear in the JSON output nor be populated when parsing a JSON input.

---

### Conclusion:

- Use **`@JsonInclude`** when you need to **control** the inclusion of properties based on their values (e.g., non-null, non-empty).
- Use **`@JsonIgnore`** when you need to **exclude** a property from both serialization and deserialization, regardless of its value.
#_____________________________________ 
Circular references occur when two or more entities reference each other in a way that forms a loop. For example, in bidirectional relationships (such as a `OneToMany` or `ManyToMany` relationship), each entity might hold a reference to the other, causing a circular dependency that can lead to infinite recursion during JSON serialization.

### Example: Prevent Circular References in Bidirectional Relationships

Let’s consider a scenario where we have two entities: `Author` and `Book`. An `Author` can have many `Books`, and each `Book` has one `Author`. Without handling the circular reference, serializing these objects will cause an infinite loop because `Author` references `Book`, and `Book` references `Author`.

#### Entities Without Circular Reference Handling

```java
import com.fasterxml.jackson.annotation.JsonBackReference;
import com.fasterxml.jackson.annotation.JsonManagedReference;
import lombok.Data;

import javax.persistence.*;
import java.util.List;

@Entity
@Data
public class Author {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    private String name;

    @OneToMany(mappedBy = "author")
    @JsonManagedReference  // This annotation handles the forward part of the reference
    private List<Book> books;
}

@Entity
@Data
public class Book {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    private String title;

    @ManyToOne
    @JoinColumn(name = "author_id")
    @JsonBackReference  // This annotation handles the backward part of the reference (prevents infinite recursion)
    private Author author;
}
```

#### Explanation of Annotations:

- **`@JsonManagedReference`**: This annotation is used on the **"forward" side** of the relationship (the side that can be serialized), which is the `Author` entity's `books` list in this case. It tells Jackson to serialize the `books` field of an `Author`.
    
- **`@JsonBackReference`**: This annotation is used on the **"backward" side** of the relationship (the `Book` entity’s reference to `Author`). It tells Jackson to **not** serialize the `author` field in the `Book` entity, thus preventing the infinite recursion that would occur if both sides were serialized.
    

### Resulting JSON (with Circular Reference Prevented)

When the `Author` and `Book` entities are serialized into JSON, only the `Author` object’s `books` field will be serialized, but the `author` field in the `Book` will not:

```json
{
  "id": 1,
  "name": "J.K. Rowling",
  "books": [
    {
      "id": 1,
      "title": "Harry Potter and the Sorcerer's Stone"
    },
    {
      "id": 2,
      "title": "Harry Potter and the Chamber of Secrets"
    }
  ]
}
```

Notice that the `author` field is missing in each `Book` object because of the `@JsonBackReference` annotation, thus preventing the circular reference.

### Summary of Jackson Annotations for Circular References:

- **`@JsonManagedReference`**: Placed on the **forward** side of the relationship (the side you want to serialize).
- **`@JsonBackReference`**: Placed on the **backward** side of the relationship (the side you want to ignore to avoid infinite recursion).

By using these annotations, Jackson can serialize the entities in a way that prevents infinite recursion, even in complex bidirectional relationships.

#_____________________________________ 
When you apply the `@JsonBackReference` annotation on the `author` field of the `Book` class and the `@JsonManagedReference` annotation on the `books` field in the `Author` class, the resulting JSON for the `Book` entity will **exclude** the `author` field to avoid the circular reference.

Here’s what the `Book` JSON would look like:

### `Book` JSON (after serialization)

```json
{
  "id": 1,
  "title": "Harry Potter and the Sorcerer's Stone",
  "menuImageUrl": "http://example.com/harry_potter_image.jpg",
  "menuType": "Fantasy",
  "menuItemPrice": 29.99
}
```

### Key Points:

1. **No `author` field**: The `author` field in the `Book` entity is **not included** in the JSON because of the `@JsonBackReference` annotation. This prevents the circular reference from being serialized.
    
2. **Basic `Book` fields**: The fields of the `Book` object like `id`, `title`, and others are included in the serialized JSON as usual.
    

### For reference, here's how the `Author` JSON would look:

```json
{
  "id": 1,
  "name": "J.K. Rowling",
  "books": [
    {
      "id": 1,
      "title": "Harry Potter and the Sorcerer's Stone"
    },
    {
      "id": 2,
      "title": "Harry Potter and the Chamber of Secrets"
    }
  ]
}
```

In the `Author` JSON, the `books` field is serialized, showing a list of books associated with the author. The `author` field inside each `Book` is not included, thanks to `@JsonBackReference`.

### How `@JsonManagedReference` and `@JsonBackReference` work together:

- **`@JsonManagedReference`**: Ensures the `books` list inside `Author` is serialized normally.
- **`@JsonBackReference`**: Ensures the `author` field inside `Book` is **not** serialized, preventing circular references.

This way, you can avoid infinite recursion and ensure that your JSON responses are clean and non-repetitive.