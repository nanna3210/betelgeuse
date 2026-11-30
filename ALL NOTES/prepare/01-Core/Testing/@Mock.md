---
notion_page_id: 3f5db6aa-17a8-817e-8e09-c67e44aae0e2
---
### When to Use `@Mock`

- You should use `@Mock` when you're testing a service or class that interacts with a repository and you want to mock the behavior of the repository (or other dependencies).
- For unit tests where you're testing business logic in isolation and you don't want to rely on the actual database.

### When Not to Use `@Mock`

- In **repository tests** like the one you're doing, you're verifying the behavior of the repository with actual database operations, so mocking the repository (`@Mock`) would defeat the purpose of such tests.

In your case, you're doing a real interaction with the `CloudVendorRepo` repository and verifying its behavior with real data in the database, so **mocking the repository** would not be appropriate here.

Thus, no need to use `@Mock` in this class.