---
notion_page_id: 3f5db6aa-17a8-81b2-8acf-eb1841865f6b
---
# 01 User Service Foundation Code Step 1

## Goal

Create the first enterprise baseline for `user-service`:
- clean layering (domain/application/infrastructure/interfaces)
- flyway-managed table
- create and get profile APIs
- validation + global error mapping
- env-based config

## Exact files added/updated

- `sri bank/services/user-service/pom.xml`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/UserServiceApplication.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/domain/model/UserProfile.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/domain/repository/UserProfileRepository.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/domain/exception/UserProfileAlreadyExistsException.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/domain/exception/UserProfileNotFoundException.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/application/command/CreateUserProfileCommand.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/application/dto/UserProfileResult.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/application/usecase/CreateUserProfileUseCase.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/application/usecase/GetUserProfileUseCase.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/infrastructure/persistence/entity/UserProfileJpaEntity.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/infrastructure/persistence/repository/SpringDataUserProfileRepository.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/infrastructure/persistence/repository/JpaUserProfileRepositoryAdapter.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/interfaces/rest/request/CreateUserProfileRequest.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/interfaces/rest/response/UserProfileResponse.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/interfaces/rest/response/ApiErrorResponse.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/interfaces/rest/controller/HealthController.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/interfaces/rest/controller/UserProfileController.java`
- `sri bank/services/user-service/src/main/java/com/sribank/userservice/interfaces/rest/GlobalExceptionHandler.java`
- `sri bank/services/user-service/src/main/resources/application.yml`
- `sri bank/services/user-service/src/main/resources/db/migration/V1__init.sql`
- `sri bank/services/user-service/.env.example`
- `sri bank/services/user-service/README.md`
- `sri bank/services/user-service/src/test/java/com/sribank/userservice/application/usecase/CreateUserProfileUseCaseTest.java`
- `sri bank/services/user-service/src/test/java/com/sribank/userservice/application/usecase/GetUserProfileUseCaseTest.java`

## Key API code (exact)

```java
@RestController
@RequestMapping("/api/v1/users/profiles")
public class UserProfileController {

    private final CreateUserProfileUseCase createUserProfileUseCase;
    private final GetUserProfileUseCase getUserProfileUseCase;

    public UserProfileController(CreateUserProfileUseCase createUserProfileUseCase,
                                 GetUserProfileUseCase getUserProfileUseCase) {
        this.createUserProfileUseCase = createUserProfileUseCase;
        this.getUserProfileUseCase = getUserProfileUseCase;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public UserProfileResponse create(@Valid @RequestBody CreateUserProfileRequest request) {
        UserProfileResult result = createUserProfileUseCase.execute(new CreateUserProfileCommand(
                request.userId(),
                request.firstName(),
                request.lastName(),
                request.phoneNumber()
        ));
        return toResponse(result);
    }

    @GetMapping("/{userId}")
    @ResponseStatus(HttpStatus.OK)
    public UserProfileResponse getByUserId(@PathVariable String userId) {
        UserProfileResult result = getUserProfileUseCase.execute(userId);
        return toResponse(result);
    }
}
```

## Use case rule (exact)

```java
public UserProfileResult execute(CreateUserProfileCommand command) {
    if (userProfileRepository.existsByUserId(command.userId())) {
        throw new UserProfileAlreadyExistsException("User profile already exists for userId: " + command.userId());
    }

    UserProfile saved = userProfileRepository.save(UserProfile.create(
            command.userId(),
            command.firstName(),
            command.lastName(),
            command.phoneNumber()
    ));

    return new UserProfileResult(
            saved.getUserId(),
            saved.getFirstName(),
            saved.getLastName(),
            saved.getPhoneNumber()
    );
}
```

## Adapter pattern bridge (exact)

```java
@Repository
public class JpaUserProfileRepositoryAdapter implements UserProfileRepository {

    private final SpringDataUserProfileRepository springDataUserProfileRepository;

    @Override
    public UserProfile save(UserProfile userProfile) {
        UserProfileJpaEntity saved = springDataUserProfileRepository.save(toEntity(userProfile));
        return toDomain(saved);
    }

    @Override
    public Optional<UserProfile> findByUserId(String userId) {
        return springDataUserProfileRepository.findByUserId(userId).map(this::toDomain);
    }
}
```

## Flyway migration (exact)

```sql
CREATE TABLE IF NOT EXISTS user_profile (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_user_profile_user_id UNIQUE (user_id)
);

CREATE INDEX idx_user_profile_user_id ON user_profile (user_id);
```

## Endpoints in this step

- `GET /api/v1/health`
- `POST /api/v1/users/profiles`
- `GET /api/v1/users/profiles/{userId}`

## Why this design

- domain repository is interface only -> application layer is decoupled from JPA.
- adapter converts domain object <-> JPA entity -> persistence framework changes stay in infrastructure.
- use cases hold business rules -> controllers stay thin.
- flyway controls schema -> reproducible startup in all environments.

## Step result

User service is now ready as Phase-1 foundation and we can continue with:
- auth-to-user sync (create profile automatically after register event/API call)
- role-aware profile access rules
- update profile endpoint + optimistic locking
