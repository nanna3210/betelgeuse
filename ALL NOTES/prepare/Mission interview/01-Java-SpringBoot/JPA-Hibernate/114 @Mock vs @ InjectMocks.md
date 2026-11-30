---
notion_page_id: 3f5db6aa-17a8-8168-ab9d-f386f500b7af
---
# @Mock vs @InjectMocks - Super Short

---

## @Mock

**Creates a fake/dummy object**

```java
@Mock
private UserRepository userRepository;  // Fake repository
```

Use for: **Dependencies you want to fake**

---

## @InjectMocks

**Creates real object and injects the mocks into it**

```java
@InjectMocks
private UserService userService;  // Real service with fake dependencies injected
```

Use for: **The class you're testing**

---

## Visual

```
@InjectMocks
UserService (REAL)
    ↓ (injects)
@Mock
UserRepository (FAKE)
```

---

## Example

```java
@Mock
private UserRepository userRepository;  // Fake

@InjectMocks
private UserService userService;  // Real, gets fake repo injected

@Test
void test() {
    when(userRepository.findById(1L)).thenReturn(...);  // Control fake
    
    userService.getUser(1L);  // Test real service with fake repo
}
```

---

**Simple:**

- `@Mock` = Fake dependency
- `@InjectMocks` = Real thing being tested (with fakes injected)