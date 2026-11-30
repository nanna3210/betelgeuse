---
notion_page_id: 3f5db6aa-17a8-81e7-9f57-db64f7de4641
---
# Controller

Goal: expose REST endpoints for user management.

File:
- `C:\Users\Sai\Desktop\WORK\nanna studying\coding\user-management-springboot\src\main\java\com\nanna\usermanagement\user\UserController.java`

UserController.java explanation:
- `@RestController` returns JSON instead of views.
- `@RequestMapping("/api/users")` sets the base path.
- `@PostMapping` creates a user and returns 201.
- `@GetMapping` fetches one user by id.
- `@GetMapping` without id lists all users.
- `@PutMapping` updates a user.
- `@DeleteMapping` deletes a user and returns 204.
- `@Valid` triggers validation rules from the request DTOs.
