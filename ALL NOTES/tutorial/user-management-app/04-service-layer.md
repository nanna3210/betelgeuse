---
notion_page_id: 3f5db6aa-17a8-8138-ba4e-fd2bc9557de9
---
# Service Layer

Goal: keep business logic out of controllers and repositories.

Files:
- `C:\Users\Sai\Desktop\WORK\nanna studying\coding\user-management-springboot\src\main\java\com\nanna\usermanagement\user\UserService.java`
- `C:\Users\Sai\Desktop\WORK\nanna studying\coding\user-management-springboot\src\main\java\com\nanna\usermanagement\common\PasswordHasher.java`

UserService.java explanation:
- `@Service` makes it a Spring bean.
- `@Transactional` controls database transaction scope.
- `create` checks unique email, hashes password, saves user.
- `getById` throws `NotFoundException` if user does not exist.
- `list` returns all users (we will add pagination later).
- `update` applies changes if fields are present.
- `delete` removes a user by id.

PasswordHasher.java explanation:
- Uses SHA-256 for a simple, deterministic hash.
- This is for learning only. We will replace it with proper password hashing later (BCrypt).
