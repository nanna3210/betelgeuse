---
notion_page_id: 3f5db6aa-17a8-81c8-96ff-c6faad5b9b63
---
# 01 User Service Foundation Diagram Step 1

## Request to DB flow

```mermaid
sequenceDiagram
    autonumber
    participant C as Client/Postman
    participant CTR as UserProfileController
    participant UC as CreateUserProfileUseCase
    participant PORT as UserProfileRepository (Domain Port)
    participant AD as JpaUserProfileRepositoryAdapter
    participant SDR as SpringDataUserProfileRepository
    participant DB as MySQL(user_profile)

    C->>CTR: POST /api/v1/users/profiles
    CTR->>UC: execute(CreateUserProfileCommand)
    UC->>PORT: existsByUserId(userId)
    PORT->>AD: existsByUserId(userId)
    AD->>SDR: existsByUserId(userId)
    SDR->>DB: select count(*) ...
    DB-->>SDR: 0 / 1
    SDR-->>AD: boolean
    AD-->>PORT: boolean
    PORT-->>UC: boolean

    alt already exists
        UC-->>CTR: UserProfileAlreadyExistsException
        CTR-->>C: 409 USER_PROFILE_EXISTS
    else not exists
        UC->>PORT: save(UserProfile domain)
        PORT->>AD: save(domain)
        AD->>SDR: save(UserProfileJpaEntity)
        SDR->>DB: insert into user_profile
        DB-->>SDR: persisted row
        SDR-->>AD: UserProfileJpaEntity
        AD-->>PORT: UserProfile domain
        PORT-->>UC: UserProfile domain
        UC-->>CTR: UserProfileResult
        CTR-->>C: 201 UserProfileResponse
    end
```

## Read flow

```mermaid
sequenceDiagram
    autonumber
    participant C as Client/Postman
    participant CTR as UserProfileController
    participant UC as GetUserProfileUseCase
    participant PORT as UserProfileRepository
    participant AD as JpaUserProfileRepositoryAdapter
    participant SDR as SpringDataUserProfileRepository
    participant DB as MySQL

    C->>CTR: GET /api/v1/users/profiles/{userId}
    CTR->>UC: execute(userId)
    UC->>PORT: findByUserId(userId)
    PORT->>AD: findByUserId(userId)
    AD->>SDR: findByUserId(userId)
    SDR->>DB: select ... from user_profile where user_id=?
    DB-->>SDR: row / empty
    SDR-->>AD: Optional<UserProfileJpaEntity>
    AD-->>PORT: Optional<UserProfile>
    PORT-->>UC: Optional<UserProfile>

    alt found
        UC-->>CTR: UserProfileResult
        CTR-->>C: 200 UserProfileResponse
    else not found
        UC-->>CTR: UserProfileNotFoundException
        CTR-->>C: 404 USER_PROFILE_NOT_FOUND
    end
```
