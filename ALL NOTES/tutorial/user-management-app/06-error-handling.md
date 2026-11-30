---
notion_page_id: 3f5db6aa-17a8-817e-a8f3-d8059d4b9578
---
# Error Handling

Goal: return clean API errors for common failures.

Files:
- `C:\Users\Sai\Desktop\WORK\nanna studying\coding\user-management-springboot\src\main\java\com\nanna\usermanagement\common\ApiError.java`
- `C:\Users\Sai\Desktop\WORK\nanna studying\coding\user-management-springboot\src\main\java\com\nanna\usermanagement\common\BadRequestException.java`
- `C:\Users\Sai\Desktop\WORK\nanna studying\coding\user-management-springboot\src\main\java\com\nanna\usermanagement\common\NotFoundException.java`
- `C:\Users\Sai\Desktop\WORK\nanna studying\coding\user-management-springboot\src\main\java\com\nanna\usermanagement\common\GlobalExceptionHandler.java`

ApiError.java explanation:
- Simple response body with status, message, and timestamp.

BadRequestException / NotFoundException explanation:
- Custom runtime exceptions for 400 and 404 cases.

GlobalExceptionHandler.java explanation:
- `@RestControllerAdvice` catches exceptions and returns JSON.
- Maps `NotFoundException` to 404.
- Maps `BadRequestException` and validation errors to 400.
