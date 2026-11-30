---
notion_page_id: 3f5db6aa-17a8-81af-9d22-e2af1853a1bf
---
Perfect — let’s take a **complex database operation** (a join with an aggregate) and show how it looks in **Hibernate/JPA**, **Spring Data JPA**, **JdbcTemplate**, **Statement**, and **PreparedStatement**.

---

## 🗂️ Example Scenario

We have two tables/entities:

- `Post(id, title, user_id)`
- `User(id, name)`

We want:  
👉 **For each user, count how many posts they have.**  
(SQL: join + aggregate)

```sql
SELECT u.name, COUNT(p.id) AS post_count
FROM users u
LEFT JOIN posts p ON u.id = p.user_id
GROUP BY u.name;
```

---

## 1. Hibernate / JPA (`EntityManager`)

```java
List<Object[]> results = entityManager.createQuery(
    "SELECT u.name, COUNT(p.id) " +
    "FROM User u LEFT JOIN u.posts p " +
    "GROUP BY u.name", Object[].class)
    .getResultList();

for (Object[] row : results) {
    String name = (String) row[0];
    Long postCount = (Long) row[1];
    System.out.println(name + " has " + postCount + " posts");
}
```

- Uses JPQL (object-oriented query language).
- Hibernate translates it into SQL.

---

## 2. Spring Data JPA (`JpaRepository`)

```java
public interface UserRepository extends JpaRepository<User, Long> {

    @Query("SELECT u.name, COUNT(p.id) " +
           "FROM User u LEFT JOIN u.posts p " +
           "GROUP BY u.name")
    List<Object[]> findUserPostCounts();
}
```

Usage:

```java
List<Object[]> results = userRepository.findUserPostCounts();
```

- Spring generates the implementation automatically.
- You just declare the query.

---

## 3. JdbcTemplate

```java
String sql = "SELECT u.name, COUNT(p.id) AS post_count " +
             "FROM users u LEFT JOIN posts p ON u.id = p.user_id " +
             "GROUP BY u.name";

List<Map<String, Object>> results = jdbcTemplate.queryForList(sql);

for (Map<String, Object> row : results) {
    String name = (String) row.get("name");
    Long postCount = ((Number) row.get("post_count")).longValue();
    System.out.println(name + " has " + postCount + " posts");
}
```

- Still SQL-based, but JdbcTemplate handles resource management and mapping.

---

## 4. Statement (raw JDBC)

```java
String sql = "SELECT u.name, COUNT(p.id) AS post_count " +
             "FROM users u LEFT JOIN posts p ON u.id = p.user_id " +
             "GROUP BY u.name";

Statement stmt = connection.createStatement();
ResultSet rs = stmt.executeQuery(sql);

while (rs.next()) {
    String name = rs.getString("name");
    int postCount = rs.getInt("post_count");
    System.out.println(name + " has " + postCount + " posts");
}
```

- Direct SQL execution.
- Must manually close `ResultSet`, `Statement`, and `Connection`.

---

## 5. PreparedStatement (raw JDBC, safer)

```java
String sql = "SELECT u.name, COUNT(p.id) AS post_count " +
             "FROM users u LEFT JOIN posts p ON u.id = p.user_id " +
             "WHERE u.name LIKE ? " +
             "GROUP BY u.name";

PreparedStatement ps = connection.prepareStatement(sql);
ps.setString(1, "A%"); // filter users whose name starts with 'A'
ResultSet rs = ps.executeQuery();

while (rs.next()) {
    String name = rs.getString("name");
    int postCount = rs.getInt("post_count");
    System.out.println(name + " has " + postCount + " posts");
}
```

- Safer than `Statement` because it uses parameter binding.
- Prevents SQL injection.

---

## 📊 Comparison

|Approach|Style|Boilerplate|Safety|Abstraction|
|---|---|---|---|---|
|Hibernate / JPA|JPQL (objects)|Medium|Safe|High|
|Spring Data JPA|Repository|Low|Safe|Very High|
|JdbcTemplate|SQL + mapping|Medium|Safe|Medium|
|Statement|Raw SQL|High|Risky|Low|
|PreparedStatement|Raw SQL + params|High|Safe|Low|

---

✅ Key takeaway:

- **Hibernate/JPA** → object-oriented queries.
- **Spring Data JPA** → minimal code, auto-implemented.
- **JdbcTemplate** → SQL with helper methods.
- **Statement** → raw SQL, unsafe.
- **PreparedStatement** → raw SQL, safe with parameters.

---

Would you like me to **extend this example** to show how you’d map the results into a **DTO class** (like `UserPostCountDTO`) in each approach, so you don’t have to deal with `Object[]` or `Map<String,Object>`? That’s the clean way professionals handle aggregates.


Perfect — let’s extend our **user–post count example** and show how to map results into a **DTO (Data Transfer Object)** in each approach. This way, instead of juggling `Object[]` or `Map<String,Object>`, you get a clean Java class.

---

## 📝 DTO Class

```java
public class UserPostCountDTO {
    private String userName;
    private Long postCount;

    public UserPostCountDTO(String userName, Long postCount) {
        this.userName = userName;
        this.postCount = postCount;
    }

    // getters
    public String getUserName() { return userName; }
    public Long getPostCount() { return postCount; }
}
```

---

## 1. Hibernate / JPA (`EntityManager`)

```java
List<UserPostCountDTO> results = entityManager.createQuery(
    "SELECT new com.example.UserPostCountDTO(u.name, COUNT(p.id)) " +
    "FROM User u LEFT JOIN u.posts p " +
    "GROUP BY u.name", UserPostCountDTO.class)
    .getResultList();

for (UserPostCountDTO dto : results) {
    System.out.println(dto.getUserName() + " has " + dto.getPostCount() + " posts");
}
```

👉 JPQL supports `SELECT new ...` to directly map into DTOs.

---

## 2. Spring Data JPA (`JpaRepository`)

```java
public interface UserRepository extends JpaRepository<User, Long> {

    @Query("SELECT new com.example.UserPostCountDTO(u.name, COUNT(p.id)) " +
           "FROM User u LEFT JOIN u.posts p " +
           "GROUP BY u.name")
    List<UserPostCountDTO> findUserPostCounts();
}
```

Usage:

```java
List<UserPostCountDTO> results = userRepository.findUserPostCounts();
```

👉 Spring Data JPA automatically maps query results into your DTO.

---

## 3. JdbcTemplate

```java
String sql = "SELECT u.name, COUNT(p.id) AS post_count " +
             "FROM users u LEFT JOIN posts p ON u.id = p.user_id " +
             "GROUP BY u.name";

List<UserPostCountDTO> results = jdbcTemplate.query(sql, (rs, rowNum) ->
    new UserPostCountDTO(
        rs.getString("name"),
        rs.getLong("post_count")
    )
);

for (UserPostCountDTO dto : results) {
    System.out.println(dto.getUserName() + " has " + dto.getPostCount() + " posts");
}
```

👉 You use a `RowMapper` to convert each row into a DTO.

---

## 4. Statement (raw JDBC)

```java
String sql = "SELECT u.name, COUNT(p.id) AS post_count " +
             "FROM users u LEFT JOIN posts p ON u.id = p.user_id " +
             "GROUP BY u.name";

Statement stmt = connection.createStatement();
ResultSet rs = stmt.executeQuery(sql);

List<UserPostCountDTO> results = new ArrayList<>();
while (rs.next()) {
    results.add(new UserPostCountDTO(
        rs.getString("name"),
        rs.getLong("post_count")
    ));
}
```

👉 You manually map each row into your DTO.

---

## 5. PreparedStatement (raw JDBC, safer)

```java
String sql = "SELECT u.name, COUNT(p.id) AS post_count " +
             "FROM users u LEFT JOIN posts p ON u.id = p.user_id " +
             "WHERE u.name LIKE ? " +
             "GROUP BY u.name";

PreparedStatement ps = connection.prepareStatement(sql);
ps.setString(1, "A%"); // filter users whose name starts with 'A'
ResultSet rs = ps.executeQuery();

List<UserPostCountDTO> results = new ArrayList<>();
while (rs.next()) {
    results.add(new UserPostCountDTO(
        rs.getString("name"),
        rs.getLong("post_count")
    ));
}
```

👉 Same as Statement, but safer with parameter binding.

---

## 📊 Comparison

|Approach|DTO Mapping Style|Boilerplate|Ease|
|---|---|---|---|
|Hibernate / JPA|`SELECT new DTO(...)` in JPQL|Low|Very easy|
|Spring Data JPA|`@Query` with DTO constructor|Low|Very easy|
|JdbcTemplate|`RowMapper` lambda|Medium|Clean|
|Statement|Manual mapping|High|Verbose|
|PreparedStatement|Manual mapping + params|High|Verbose but safe|

---

✅ Key takeaway:

- **Hibernate/JPA & Spring Data JPA** → cleanest DTO mapping using JPQL.
- **JdbcTemplate** → flexible, but you write a `RowMapper`.
- **Statement/PreparedStatement** → most manual, but gives full control.

---

Would you like me to now **add relationships** (like `@OneToMany` between `User` and `Post`) and show how the same query can be written using **object navigation in JPQL** instead of explicit joins? That’s the next big step in mastering JPA/Hibernate.