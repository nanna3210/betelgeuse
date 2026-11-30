---
notion_page_id: 3f5db6aa-17a8-8129-9ad7-c7ac83b3deb0
---
# Repository

Goal: create a data access layer for users.

File:
- `C:\Users\Sai\Desktop\WORK\nanna studying\coding\user-management-springboot\src\main\java\com\nanna\usermanagement\user\UserRepository.java`

UserRepository.java explanation:
- Extends `JpaRepository<UserEntity, UUID>` which gives CRUD methods automatically.
- `findByEmail` and `existsByEmail` are derived queries Spring Data builds for us.
