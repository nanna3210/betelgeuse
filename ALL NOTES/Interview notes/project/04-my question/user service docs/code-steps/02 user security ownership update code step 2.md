# 02 User Security Ownership Update Code Step 2

## Goal

Secure user profile APIs and enforce authorization rule:
- user can access own profile only
- admin can access any profile
- add profile update endpoint

## Exact files changed

- `sri bank/services/user-service/pom.xml`
- `sri bank/services/user-service/src/main/resources/application.yml`
- `sri bank/services/user-service/.env.example`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/config/SecurityConfig.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/infrastructure/security/JwtTokenProvider.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/infrastructure/security/JwtAuthenticationFilter.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/domain/model/UserProfile.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/application/command/UpdateUserProfileCommand.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/application/usecase/UpdateUserProfileUseCase.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/interfaces/rest/request/UpdateUserProfileRequest.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/interfaces/rest/controller/UserProfileController.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/interfaces/rest/GlobalExceptionHandler.java`
- `sri bank/services/user-service/src/test/java/com/sribank/userservice/application/usecase/UpdateUserProfileUseCaseTest.java`
- `sri bank/services/user-service/src/test/java/com/sribank/userservice/interfaces/rest/controller/UserProfileControllerSecurityTest.java`
- `sri bank/services/user-service/README.md`
- `Interview notes/project/99-postman-collections/Sri-Bank-User-Service-Day1.postman_collection.json`

## Security config (exact core)

```java
.authorizeHttpRequests(auth -> auth
        .requestMatchers("/api/v1/health/**", "/actuator/health", "/actuator/info").permitAll()
        .requestMatchers("/api/v1/users/**").authenticated()
        .anyRequest().authenticated()
)
```

## Ownership enforcement (exact core)

```java
private void ensureCanAccessUser(Authentication authentication, String targetUserId) {
    if (authentication == null || authentication.getName() == null) {
        throw new AccessDeniedException("Authentication required");
    }

    boolean isAdmin = authentication.getAuthorities().stream()
            .anyMatch(auth -> "ROLE_ADMIN".equals(auth.getAuthority()));
    boolean isSelf = targetUserId.equals(authentication.getName());

    if (!isAdmin && !isSelf) {
        throw new AccessDeniedException("You can only access your own profile");
    }
}
```

## New endpoint

- `PUT /api/v1/users/profiles/{userId}`

Request body:

```json
{
  "firstName": "Sai Updated",
  "lastName": "K Updated",
  "phoneNumber": "+91 9000000000"
}
```

## Update use case (exact core)

```java
public UserProfileResult execute(UpdateUserProfileCommand command) {
    UserProfile existing = userProfileRepository.findByUserId(command.userId())
            .orElseThrow(() -> new UserProfileNotFoundException(
                    "User profile not found for userId: " + command.userId()));

    UserProfile updated = userProfileRepository.save(existing.withUpdatedDetails(
            command.firstName(),
            command.lastName(),
            command.phoneNumber()
    ));

    return new UserProfileResult(
            updated.getUserId(),
            updated.getFirstName(),
            updated.getLastName(),
            updated.getPhoneNumber()
    );
}
```

## Config note

`user-service` now validates JWT using:

```yaml
security:
  jwt:
    secret: ${USER_JWT_SECRET:${AUTH_JWT_SECRET:defaultSecretKeyAtLeast32CharactersLong123}}
```

Use same JWT secret as `auth-service`.

## Tests added

- Use case unit test:
  - `UpdateUserProfileUseCaseTest`
- Security/controller test:
  - `UserProfileControllerSecurityTest`
  - covers `401`, self-access success, non-admin forbidden, admin allowed, update authorization
