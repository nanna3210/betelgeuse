---
notion_page_id: 3f5db6aa-17a8-8121-a234-c9166fb4b82e
---
# Domain Model

Goal: model the core user data structure.

Files:
- `C:\Users\Sai\Desktop\WORK\nanna studying\coding\user-management-springboot\src\main\java\com\nanna\usermanagement\user\UserEntity.java`
- `C:\Users\Sai\Desktop\WORK\nanna studying\coding\user-management-springboot\src\main\java\com\nanna\usermanagement\user\UserStatus.java`

UserEntity.java explanation:
- `@Entity` marks this as a JPA entity managed by Hibernate.
- `@Table(name = "users")` maps to a table called `users`.
- `@Id` + `@GeneratedValue(strategy = GenerationType.UUID)` creates UUID primary keys.
- `@Column(...)` adds database constraints and lengths.
- `@Enumerated(EnumType.STRING)` stores the enum as text (e.g., ACTIVE).
- `@PrePersist` sets default timestamps and status on insert.
- `@PreUpdate` updates `updatedAt` every change.

UserStatus.java explanation:
- A small enum to represent user state.
