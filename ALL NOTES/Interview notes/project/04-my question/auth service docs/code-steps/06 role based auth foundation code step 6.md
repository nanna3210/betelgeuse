---
notion_page_id: 3f5db6aa-17a8-810a-b751-e0a8bb7c71cd
---
# 06 Role Based Auth Foundation Code Step 6

This step implements roles in DB + token claims + admin authorization.

## 1) Flyway migrations

### `V4__create_role.sql`

```sql
CREATE TABLE IF NOT EXISTS auth_role (
    id VARCHAR(36) PRIMARY KEY,
    code VARCHAR(30) NOT NULL,
    name VARCHAR(100) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_auth_role_code UNIQUE (code)
);

INSERT INTO auth_role (id, code, name)
SELECT 'b6fd3409-9702-4ba8-8bd4-a5e3f38fb9db', 'USER', 'Standard User'
WHERE NOT EXISTS (SELECT 1 FROM auth_role WHERE code = 'USER');

INSERT INTO auth_role (id, code, name)
SELECT '7f9447d3-4cc3-402d-b507-1edfd6d70117', 'ADMIN', 'Administrator'
WHERE NOT EXISTS (SELECT 1 FROM auth_role WHERE code = 'ADMIN');
```

### `V5__create_user_role.sql`

```sql
CREATE TABLE IF NOT EXISTS user_role (
    user_id VARCHAR(36) NOT NULL,
    role_id VARCHAR(36) NOT NULL,
    assigned_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, role_id),
    CONSTRAINT fk_user_role_user FOREIGN KEY (user_id) REFERENCES auth_user (id),
    CONSTRAINT fk_user_role_role FOREIGN KEY (role_id) REFERENCES auth_role (id)
);

INSERT INTO user_role (user_id, role_id, assigned_at)
SELECT u.id, r.id, CURRENT_TIMESTAMP
FROM auth_user u
JOIN auth_role r ON r.code = 'USER'
WHERE NOT EXISTS (
    SELECT 1
    FROM user_role ur
    WHERE ur.user_id = u.id
      AND ur.role_id = r.id
);
```

## 2) Repository contract updates

### `AuthUserRepository.java`

```java
List<String> findRoleCodesByUserId(String userId);
void assignRole(String userId, String roleCode);
```

### `SpringDataAuthUserRepository.java`

```java
@Query(value = """
        SELECT r.code
        FROM auth_role r
        JOIN user_role ur ON ur.role_id = r.id
        WHERE ur.user_id = :userId
        """, nativeQuery = true)
List<String> findRoleCodesByUserId(@Param("userId") String userId);

@Modifying
@Query(value = """
        INSERT INTO user_role (user_id, role_id, assigned_at)
        SELECT :userId, r.id, CURRENT_TIMESTAMP
        FROM auth_role r
        WHERE r.code = :roleCode
        AND NOT EXISTS (
            SELECT 1
            FROM user_role ur
            WHERE ur.user_id = :userId AND ur.role_id = r.id
        )
        """, nativeQuery = true)
void assignRoleByCode(@Param("userId") String userId, @Param("roleCode") String roleCode);
```

### `JpaAuthUserRepositoryAdapter.java`

```java
@Override
public List<String> findRoleCodesByUserId(String userId) {
    return springDataAuthUserRepository.findRoleCodesByUserId(userId);
}

@Override
@Transactional
public void assignRole(String userId, String roleCode) {
    springDataAuthUserRepository.assignRoleByCode(userId, roleCode);
}
```

## 3) Register flow default role assignment

### `RegisterUseCase.java`

```java
AuthUser savedUser = authUserRepository.save(AuthUser.create(command.username(), command.email(), passwordHash));
authUserRepository.assignRole(savedUser.getId(), "USER");
return authTokenIssueService.issueForUser(savedUser);
```

## 4) Access token role claims

### `AuthTokenIssueService.java`

```java
List<String> roleCodes = authUserRepository.findRoleCodesByUserId(user.getId());
String accessToken = jwtTokenProvider.createAccessToken(user.getId(), roleCodes);
```

### `JwtTokenProvider.java` additions

```java
public String createAccessToken(String subject, List<String> roles) {
    return createToken(subject, accessTokenExpirationSeconds, Map.of("roles", roles));
}

public List<String> extractRoles(String token) { ... }
```

## 5) Authorities from JWT roles in filter

### `JwtAuthenticationFilter.java`

```java
List<SimpleGrantedAuthority> authorities = jwtTokenProvider.extractRoles(token).stream()
        .map(role -> new SimpleGrantedAuthority("ROLE_" + role))
        .collect(Collectors.toList());

UsernamePasswordAuthenticationToken authenticationToken =
        new UsernamePasswordAuthenticationToken(subject, null, authorities);
```

## 6) Admin route authorization

### `SecurityConfig.java`

```java
.requestMatchers("/api/v1/auth/admin/**").hasRole("ADMIN")
.requestMatchers("/api/v1/auth/me").authenticated()
```

### `AuthController.java`

```java
@GetMapping("/admin/ping")
@ResponseStatus(HttpStatus.OK)
public Map<String, String> adminPing() {
    return Map.of("status", "OK", "message", "admin access granted");
}
```

## 7) Postman additions

- Added `GET /api/v1/auth/admin/ping` with `Authorization: Bearer {{accessToken}}`
- Existing non-admin users should receive `403 AUTH_FORBIDDEN`.

## 8) Promote a user to ADMIN for testing

Run in MySQL (replace username):

```sql
INSERT INTO user_role (user_id, role_id, assigned_at)
SELECT u.id, r.id, CURRENT_TIMESTAMP
FROM auth_user u
JOIN auth_role r ON r.code = 'ADMIN'
WHERE u.username = 'sai'
AND NOT EXISTS (
    SELECT 1
    FROM user_role ur
    WHERE ur.user_id = u.id
      AND ur.role_id = r.id
);
```
