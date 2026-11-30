---
notion_page_id: 3f5db6aa-17a8-81c0-9c94-d2835bdd9e02
---
# Service Internal Folder Architecture (Template)

Apply this template to each service under `services/<service-name>`.

```text
<service-name>/
  README.md
  pom.xml
  Dockerfile
  .env.example
  src/
    main/
      java/com/sribank/<service>/
        <Service>Application.java
        config/
        bootstrap/
        domain/
          model/
          valueobject/
          event/
          exception/
          repository/
          service/
        application/
          dto/
          command/
          query/
          mapper/
          usecase/
        infrastructure/
          persistence/
            entity/
            repository/
            mapper/
          messaging/
            producer/
            consumer/
          client/
          security/
        interfaces/
          rest/
            controller/
            request/
            response/
          scheduler/
          listener/
      resources/
        application.yml
        db/migration/
          V1__init.sql
    test/
      java/com/sribank/<service>/
        unit/
        integration/
        contract/
```

## Layer intent

- `domain/`: business rules, no Spring framework dependency where possible.
- `application/`: orchestration of use-cases.
- `infrastructure/`: adapters to DB, Kafka, HTTP clients.
- `interfaces/`: external entry points such as REST and listeners.

## Naming standards

- Controller: `<Entity>Controller`
- Service(use-case): `<Action><Entity>UseCase`
- Repository interface (domain): `<Entity>Repository`
- JPA adapter: `Jpa<Entity>RepositoryAdapter`
- Events: `<Entity><Action>Event`

## Test minimum per feature

- 1 unit test for core business rule.
- 1 integration test for persistence/API.
- 1 contract test for external API/event schema when relevant.
